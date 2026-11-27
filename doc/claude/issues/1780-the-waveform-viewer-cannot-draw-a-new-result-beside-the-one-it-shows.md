# 1780 — the Waveform Viewer cannot draw a new result beside the one it shows

**STAMP:** `v1 claim=fixed tree=b047b77b3 stamped=2026-11-27 fix=taken open=3 by=driver-1780`

Asked for by the user on 2026-11-26 and built the same day: Alt-Shift-P in the Waveform
Viewer draws the result in view beside what each waveform shows, and Results > Select in
ASE-L no longer plots. An independent review found 32 defects, 24 of them distinct, a second
pass on the repaired code 18 more, 14 distinct, and a last check on the code that went to
the gate four more; they are listed under "The review" with what was done about each. The
user ruled the builder's fifth choice the same day: a Direct Plot leaves every waveform
where it is (section "The fifth choice, ruled"); a review of that change found nine things,
fixed or recorded under "The review of the fifth choice". That work was done in another
clone of this tree and brought here, where it was reviewed once more ("Brought into this
tree"). On 2026-11-27 the user ruled on every other choice and on the open questions, one
card each on a page made for it; what those rulings changed was built the same day and is
in "The rulings of 2026-11-27, built", which also says where the sections before it no
longer hold. That build was reviewed the same day and repaired: the findings, what was
done about each and the decisions the repairs took without a ruling are in "The review of
the rulings". The repairs were reviewed once more the same day and a third repair round
followed: "The second review and the third repair round", with the decisions of that
round as choices 47 to 56. That round was checked in its turn, and the driver repaired
eight of the check's findings directly: "The check of the third round", with choices 57
to 60. What is open is listed under "Open".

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
review and the repairs made here, measured on 2026-11-26; no figure is carried for the
build of 2026-11-27). The table says what each band holds now, the bands of that build
included. Since the review of the rulings (2026-11-27) it also names what the repairs
made after that review added: a sentence at the end of a band's cell, and band `OV38`.
Since the second review (2026-11-27) it names what the third repair round added, the
same way: one more sentence at the end of the cells of `OP5`, `OP6`, `OP10`, `OV26`,
`OV34`, `OV36` and `OV38`.

| band | what it holds |
|---|---|
| OP1 | the shades: the default list, an rc list, a list that is no list |
| OP2 | a trace's shade rides its colour token on the strip, and only a shade the engine reads |
| OP3 | which waveforms get a later version: one with every version kept; none when a version follows the result; the pin off when the kept data is the data loaded again; another analysis, a net the result lacks, an expression, a file of its own, ASE-L's own trace, the family numbers |
| OP4 | the later versions go when every version shows the same data; a trace left alone is an ordinary trace again; what is saved holds none |
| OP5 | the ending of a kept waveform's legend name: hours and minutes, with the day for another day; the seconds between two that would read the same, or by the setting `wviewer_legend_seconds`; a saved result's name; a file's name for a file loaded by hand. Since the review of the rulings: a file's name as an ending (`wviewer::file_end`), the session's own run told by the path it writes, off disk too (`wviewer::own_result`), the time of the run in the window for its digital result (`wviewer::run_when`), a kept name numbered over every window (`wviewer::held_number`). Since the second review: a name that ends in a time gains its seconds beside any other kept run on screen, and a name that ends in a file name only beside another state of that file (`wviewer::held_tell`); a digital result takes the time of the results file it was read with (`wviewer::run_when`); whose result a file is, as the load that read it noted (`wviewer::read_note`, `wviewer::read_noted`, `wviewer::own_result`); a kept name numbered over every window also where the file state is on record |
| OP6 | what the dialog chose last, while it is the session's selection; which gestures the dialog names; which file the plot button reads in place of the session's own (`ase::ui::plot_picked`), and what it says when that file is gone and when the session's own run failed. Since the review of the rulings: which file a Direct Plot and a difference read under a pick (`ase::ui::plot_picked_as`), whether the two keys read what the plot read (`ase::ui::plot_keys_read`), the sentences of a picked file, and the dialog's sentence for a picked file of another analysis. Since the second review: the digital clause as one sentence for the plot button and for the two plots sent from the schematic, what a refusal gains under a pick, the sentence for the session's own results file that gave nothing to read, and a plot button that reads nothing with no viewer up |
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
| OV19 | a file picked by path in the dialog is what the keys read, until the next run; the dialog names the plot button with the two keys (since 2026-11-27) |
| OV20 | the analysis the waveforms show decides how the result is read; the row the dialog chose; a saved transient under a session that plots AC |
| OV21 | a later version left alone; a pasted version; a finished run of another analysis |
| OV22 | a Direct Plot after another run leaves every waveform on its data (the ruling of the fifth choice); a load that keeps the versions alone (`wviewer::attach_raw`, the load of a finished run's plot under Append) leaves the versions on their data, also when it reads nothing, and a waveform with one version follows it |
| OV23 | the legend cue after a failed read; the read-out and the Delete dialog; a failed Ctrl-R with versions; a press that only read; the undo point; a file loaded beside the result; the scripting door |
| OV24 | a colour with no room towards white or black |
| OV25 | what the small window blames; its keyboard, Tab included; a trace with no data at a select |
| OV26 | `u` after a select round trip; the dialog's Loaded list; the Signal Browser; the viewer's Location bar after a select. Since the second review: a select and back in a run directory with a space in its name |
| OV27 | Ctrl-R, the key and the plot button read one analysis; the row the dialog chose against the analysis shown; a window that shows two; a saved result of another analysis |
| OV28 | a version in a tab that is not shown at a finished run under Replace; who is blamed after a Direct Plot; a saved copy of the kept run |
| OV29 | Ctrl-R when the file holds none of the analysis shown, and who loaded after it; the zoom and the ranges of ASE-L's strips across a finished run under Replace, for rows with versions and a row kept by a select; `u` after a reload between two selects; the kept name of a saved result kept twice; the Super key and AltGr on the small window |
| OP8 | (both arms) whether a plot sent from the schematic keeps the waveforms before it reads (`wviewer::plot_keep_wanted`), and the two procs' arguments |
| OV30 | the user's own scenario of the fifth choice: OUT and IN from run 1, Auto Plot off, run 2, a Direct Plot of VB; a zoom kept across it; the cue; one undo step, `u` and `U`; Alt-Shift-P; Ctrl-R; the viewer on the latest run already, after a select of the last run too; an empty viewer; a read that finds nothing; another analysis; no run yet, with nothing loaded (the trace queued, then brought to the run by the plot button) and with a file loaded by hand; the difference of two nets. Since 2026-11-27 every plot in it is one undo step, and the run before a Direct Plot into an empty viewer stays loaded for the waveforms the undo history holds |
| OV31 | the same by the real gesture: `src/cadence_style_rc`'s Ctrl-4 on the design canvas, a real click on a wire, ESC; a real `u` on the viewer |
| OP9 | (both arms) the pure halves of the review of the fifth choice and of the repairs made here: the analysis a read brings; a kept trace read as a trace of the data in view, also for a path the node grammar cannot carry; the view of a marked strip; the undo steps pinned as the model, also a step pinned to a copy that is gone |
| OV32 | the review of the fifth choice: the zoom a fresh strip joins and the Y of a kept strip, which does not move at that plot or at any later load (a load by another door, a Direct Plot that finds nothing to keep); a re-run whose file has the same time and size; `u` past the keep and a load after it; a session that names no analysis; Alt-Shift-P where a strip gets no version: it keeps X and Y. Since the review of the rulings, (f) and (g): Alt-Shift-P into a window the result does not reach names the versions it added, and no other waveform |
| OV33 | the repairs made when the change was brought into this tree: `u` past a second keep; a results directory with a space in its name; a load by hand, which is not timed; the records a closed window and a closed session leave |
| OP10 | (both arms) the rulings of 2026-11-27, change E: the procs that read and rewrite the undo steps of every tab (`wviewer::hist_stacks`, `hist_vecs`, `hist_dbs`, `hist_rewrite_stack`, `hist_rewrite`), which of the history's kept copies a load keeps (`wviewer::hist_keep`), and the arguments of the pin. Since the review of the rulings: the pin by the kind of a keep (`wviewer::hist_pin_kind`), the bound on the runs the history alone keeps and what it lets go (`wviewer::hist_newest`, `wviewer::hist_let`), the sweep of the table of kept names. Since the second review: the bound orders by when a copy was kept last (`wviewer::held_order`, `wviewer::held_seq`), and the vectors of the history by the kind of a keep (`wviewer::hist_vecs_kind`) |
| OV34 | change E: `u` past Alt-Shift-P; `u` after Results > Select of a saved result, and after going back to the last run; a Direct Plot, Alt-Shift-P and a difference that find every waveform on screen kept already, where a deleted net comes back on its run; the same after a Ctrl-R in one window; Ctrl-R and the plot button let the kept runs go; a select by path with every waveform kept, and of a file that lacks a net; the step that holds the waveform frozen with a tab that is not shown, at a Direct Plot and at a select and back; a window closed between a release and its settle. Since the review of the rulings, (k) to (t): `u` after Results > Select where the earlier data lacks a waveform; a select and back lets the history's copy of the result in view go; a finished run's plot pins the history, under Replace and for the versions; thirty rounds of a run, a Direct Plot and a delete leave two earlier runs loaded; Ctrl-R and the plot button with nothing kept on screen; the Signal Browser after a select that kept for the history alone. Since the second review, (u) to (z): the select and back, and a Direct Plot after it, in a run directory with a space in its name; a digital waveform left on a copy of the very digital result a plot reads again, and a new run, which is another matter; the bound by the last keep; a waveform deleted before a finished run's plot comes back on its run (one made by hand under Replace, the versions under Append and under Replace), but not when the load reads the very result in view; Alt-Shift-P in a run directory with a space |
| OV35 | changes B and G, on the strips: one earlier run, two of one minute, a version deleted and brought back by `u`, two of different minutes, the setting; a file loaded by hand, two kept states of it, one written in the second of the session's own run, one picked by path in the session's run directory |
| OP11 | (both arms) changes A and D: whether a sweep lies outside a window (`wviewer::x_outside`); the traces a plot added (`wviewer::traces_added`); the waveforms left on an earlier result and the words for what they are left on (`wviewer::held_waves`); the two sentences (`ase::ui::plot_stay_text`, `ase::ui::plot_unseen_text`) |
| OV37 | changes C, A and D: every Direct Plot and every difference of two nets is one `u` (with nothing kept, as the first thing done in a viewer, a batch, a plot that changed nothing, a plot that found every waveform kept already); a trace made bold before the plot is bold after `u`; the CIW line that says how many waveforms stay on which run, with the endings the legend shows, counting a waveform with two versions once and the waveforms of a tab that is not shown, and not said when no new run was read; the CIW line that names a picked net with no data in the window its strip shows, on a linear and on a logarithmic X, and `f` fits |
| OV36 | change H: a file picked by path in Results > Select, then the plot button: the rows and the nets plotted by hand show the file, a row the file lacks is empty, the Values stay the session's own run's and the CIW says so; Alt-Shift-P after it; the session's own run failed, or never made; the file deleted, and written again; the next run; the session's own file picked from the loaded list; a finished run's plot; no row ticked; a run with a digital database; a saved result's file given as a path; a file of another analysis. Since the review of the rulings: a Direct Plot and a difference under a pick read the picked file, and the CIW line names the two keys only when they read it too; a session that never ran; the picked file written again without its analysis; a run's digital waveforms under a pick. Since the second review: a version left on the picked file in view, at a Direct Plot and at a difference; an expression waveform let go by the plot and by the dialog; what the two plots say of the run's digital waveforms; the picked file written again without its analysis, at a Direct Plot; a net the picked file lacks; the click on a device pin; a digital waveform left on an earlier run at a plot of the run in view; a session that plots an operating point only; a session whose results are older than its netlist; the session's own results file that gives nothing to read |
| OV38 | the review of the rulings, the names: the session's own run when its results file is off disk at the keep; an earlier state of a file beside the later state in view; one mixed-signal run is one run, also across a minute; the heading of the right-button menu; file names with `~` and with an ending that is no results extension; two sessions on one results file; change G through Results > Select; two kept runs of one minute in two tabs. Since the second review, (l) to (s): two runs of one minute of a mixed-signal bench, the first shown by its analog and its digital waveform, and by its digital waveform alone; one run is one run when its results file is not in view at the keep; the run directory changed between two runs; two sessions on one results file where the file state is on record at the keep; two files of one name in two directories, one of them in view; the session's own run read by a door that notes nothing; a digital result that stays loaded while the results file is read again by hand |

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
`GG8`) and `test_ase_cosim` (`WV9`, not registered): "The fifth choice, ruled". What the
rulings of 2026-11-27 moved is listed in "The rulings of 2026-11-27, built".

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

## The rulings of 2026-11-27, built

The builder's choices and the open questions were put to the user on 2026-11-26 on a page
with one card each: what happens today, the options, and the builder's recommendation.
Four reviewers checked the card texts against the code before the page was shown. The
user answered on 2026-11-27 every card but the two that ask for a look on the user's own
screen, and wrote in the session: "I accepted the confirm cards" and "Proceed to build".
Nine changes followed, A to I, built the same day as six commits on top of `b047b77b3`.
The ninth is a defect older than this issue and has its own record, issue 1781.

### The user's answers

| card | the item here | the user's answer | what follows |
|---|---|---|---|
| shade-order | choice 1 | Yes (as built) | nothing |
| no-duplicate-overlay | choice 2 | Yes | nothing |
| popup-nonmodal | choice 3 | Yes (not taken: a window that waits for OK; no window) | nothing |
| reload-drops-versions | choice 4 | Yes (not taken: save the earlier runs with the state) | nothing |
| (asked in the session, 2026-11-26) | choice 5 | "Stay on run 1" | built 2026-11-26 |
| select-keeps-asel-rows | choice 6 | Yes (not taken: only your own traces stay) | nothing |
| file-by-path | choice 7 | **The plot button reads it too** (the builder gave no recommendation) | change H |
| analysis-follows-waveforms | choices 8 and 13 | Yes (not taken: always the session's analysis) | nothing; H adds the picked file to what the plot button reads |
| legend-name | choice 9 | Yes | changed by the note below: change B |
| file-menu-entry | choice 10 | Keep it | nothing |
| refused-during-run | choice 11 | Yes | nothing |
| append-after-select | choice 12 | Yes (not taken: they move to the new run) | nothing |
| location-bar-loads-all | choice 14 | Yes (not taken: those waveforms stay) | nothing |
| saved-result-same-data | choice 15 | Yes | nothing |
| difference-keeps-too | choice 16 | Yes, same as Direct Plot | nothing |
| other-analysis-moves | choice 17 | Yes, they move (not taken: a new tab for the other analysis; keep them in the same window) | nothing |
| u-after-keep | choice 18, first half | Yes: `u` right after such a Direct Plot takes out the picked net only | nothing |
| undo-every-direct-plot | Open 3, and choice 18, second half | **Every Direct Plot is one step** ("`u` always takes out exactly the nets of the last Direct Plot, nothing more, also when that plot was the first thing done in the viewer. Plot Difference the same.") | change C |
| new-run-by-finish | choice 19, Open 6 | Leave the other two (only Direct Plot and Plot Difference ask whether a run finished) | nothing; Open 6 is closed as ruled |
| undo-pinned | choice 20 | Yes | nothing |
| undo-pin-other-doors | Open 5 | **Same rule everywhere** ("`u` brings a waveform back on the run it showed, whichever gesture left it there. This also closes the corner of Direct Plot named above.") | change E |
| fresh-strip-joins-zoom | choice 21 | Yes (not taken: full X range for the new strip) | nothing |
| empty-strip-shorter-rerun | "Known, and left" (finding B5) | **Leave it, but say so** ("One line in the CIW: v(vb) has no data in the window shown, press `f` in the viewer to fit.") | change D |
| replace-keeps-view | Open 7 | **Keep the view there too** ("A strip whose waveforms all stay on the run they show keeps its X and Y exactly, at every finished run's plot. That covers your own traces under Replace and the strips a Direct Plot left on an earlier run.") | change F |
| cue-for-hand-file | Open 4 | **File name** ("It is named by its file name, without the directory: v(out)@f12foo. Two files of one name in two directories would then read the same.") | change G |
| message-on-keep | a wish of the review made here (not upheld then) | **One line in the CIW** ("For example: Direct Plot: 2 waveforms stay on the run of 14:02:11. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.") | change A |
| y-fit-after-redo | "Known, and left" (finding B6) | **File it as its own issue and fix it** | change I, issue 1781 |
| look-overlay | Open 2 | not answered | the look stays owed |
| look-direct-plot | the ruling of 2026-11-26 | not answered | the look stays owed (Open 10) |

On the card message-on-keep the user wrote in its note field:

> For @time, I believe HR:MIN should be sufficient. Don't add seconds. Allow user to add seconds if she wishes through a setting variable

Asked back in the session: with hours and minutes, two runs that finished in the same
minute would get the same name; should seconds be added by themselves in just that case,
or never unless the setting is on? Answered:

> Yes, for that unlikely case of two runs sharing same HH:MM, we will then display HH:MM:SS. Good call

That is change B.

### What was built

- **A. One line in the CIW when a Direct Plot or a Plot Difference leaves waveforms on an
  earlier run.** After the plot read a new result the CIW says how many waveforms stay,
  on which run, and the two keys that follow them up:
  `Direct Plot: 2 waveforms stay on the run of 14:02. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves them to it.`
  One waveform reads `1 waveform stays`, `beside it` and `moves it to it`; a difference
  opens `Plot Difference:`. What a waveform stays on is worded `the run of <time>`,
  `the saved result <name>`, `the file <name>` or `an earlier run`, each once, joined
  with `and`, the time or the name spelled as the legend spells it, seconds included when
  the legend has them. Nothing is said when no new result was read: the viewer shows the
  latest result already, or the read found nothing. `ase::ui::plot_stay_text` (pure) is
  the sentence and `ase::ui::plot_stay_say` says it, called by `ase::ui::dp_finish` and
  `ase::ui::pd_finish` right after the settle; `wviewer::held_summary` over
  `wviewer::held_waves` counts, and `wviewer::held_words` over `wviewer::held_kind_text`
  words it.
  Since the review of the rulings (2026-11-27): the second sentence, the one with the
  two keys, is said only when the keys would read the result the plot read
  (`ase::ui::plot_keys_read`; `ase::ui::plot_stay_text` otherwise ends after what the
  waveforms stay on), and a waveform kept on a copy of the very result the plot just read
  goes back to its plain name before the line counts (`ase::ui::plot_same_release`).
  Findings S1 and R1; choice 38.
  Since the second review (2026-11-27): that release runs after every load of a plot
  that read, not only when the plot itself kept a waveform; an expression waveform let
  go is computed again; and a digital waveform kept on a copy of the very digital
  result just read is let go with the analog ones (findings N2-7, P2-1 and P2-5;
  choices 51 and 54). When the plot's read lets waveforms left on an earlier run
  follow another analysis, a line of its own says so (choice 50).
- **B. The time in a legend name is hours and minutes**: `OUT@14:02`, and
  `OUT@Nov25_14:02` for data of another day. The seconds (`OUT@14:02:11`) come by
  themselves where two kept data sets with a trace on screen in one viewer window would
  otherwise read the same, and always with `set wviewer_legend_seconds 1` in an rc file
  (default 0; `src/cadence_style_rc` has the commented line). The name is made at each
  redraw, so it gains its seconds when a second run of the same minute comes on screen
  and loses them when that one goes. The cursor read-out and the Delete dialog show the
  same names. `wviewer::legend_seconds` reads the setting, `wviewer::when_text` spells a
  time with or without seconds, `wviewer::held_tell` finds the twins that are on screen
  (`wviewer::held_shown`), `wviewer::held_end` is the ending and `wviewer::held_cue` puts
  `@` before it.
  Since the review of the rulings (2026-11-27): the two data sets that would read the
  same are two kept copies of ONE file (`wviewer::held_tell` compares the path in the
  kept name). So the analog and the digital waveforms of one run, whose two files are
  written a second apart, read the same hours and minutes, and the session's own digital
  result is kept under the time of its run's results file (`wviewer::run_when`). The
  right-button menu on a waveform is headed by the same name, ending included
  (`wviewer::trace_menu_build`). Findings N3, R2 and N4; choice 43.
  Since the second review (2026-11-27) "two kept copies of ONE file" holds for a name
  that ends in a file name only. For a name that ends in a time, the two data sets are
  any two kept runs of the window with a trace on screen, whichever file shows them:
  two runs of one minute are told apart by their seconds also when one is on screen by
  an analog waveform and the other by a digital one (findings N2-1 and N2-2; choice
  47). One run still reads as one run, because a keep records its results file and its
  digital result under one time: the time of the results file the digital result was
  read with, also when that file is not the data in view at the keep (finding N2-3;
  choice 49).
- **C. Every Direct Plot and every Plot Difference is one undo step.** `u` takes out
  exactly the nets of the last plot and `U` puts them back, whether or not the plot left
  waveforms on an earlier run, and also when the plot was the first thing done in the
  viewer. `wviewer::plot_undo_open` takes the point after the load and its settle, right
  before the nets land, having folded the strips without their axis ranges;
  `wviewer::plot_undo_close` gives it back, with the redo side as it was, when the plot
  changed nothing (every net refused in single-plot, a difference the Calculator's plot
  refuses). A Direct Plot with nothing picked takes no point. Both are called by
  `ase::ui::dp_finish` and `ase::ui::pd_finish`, which no longer take a point of their
  own.
- **D. One line in the CIW when a picked net has no data in the X window its strip
  shows**: `v(vb) has no data in the window shown, press f in the viewer to fit.` (several
  nets: `v(a), v(b) have no data ...`). The strip still joins the window the kept strips
  show (choice 21); the change is that it is said. `wviewer::plot_unseen` judges the
  traces the plot added to the tab shown (`wviewer::shown_traces` before the plot,
  `wviewer::traces_added` after it): the sweep of the data now current
  (`wviewer::sweep_span`) against the window on the strip's rect (`wviewer::x_outside`),
  in decades on a logarithmic X. `ase::ui::plot_unseen_text` (pure) is the sentence and
  `ase::ui::plot_unseen_say` says it, after the plot, in `ase::ui::dp_finish` and
  `ase::ui::pd_finish`.
  Since the review of the rulings (2026-11-27): the same line is said by a finished
  run's plot, for every waveform of the tab shown that follows the run and has no data
  in the window its strip shows (`ase::ui::auto_plot` hands `ase::ui::plot_unseen_say`
  nothing to tell added traces by, so `wviewer::plot_unseen` judges every trace that
  follows the result), and by Alt-Shift-P, for the versions it added to the tab shown
  (`wviewer::unseen_after` in `wviewer::overlay_latest`). The words are one proc's for
  every door (`wviewer::unseen_text`). The plot button and Ctrl-R do not say it.
  Findings V2 and W4; choice 40.
- **E. `u` and `U` bring a waveform back on the run it showed, whichever gesture left it
  there.** The undo history of every tab is pinned as the waveforms are after Alt-Shift-P
  (`wviewer::overlay_latest`) and after Results > Select (`wviewer::select_keep_pre`,
  `wviewer::select_keep_post`, which hands `wviewer::hist_pin` the vectors the data held
  while it was still current), as it was after a Direct Plot and a difference. A plot or
  a press that finds every waveform on screen left on an earlier run already still keeps
  the data in view when a step of the history holds a waveform that would draw from it
  (`wviewer::hold_manual` with `every` 1, over `wviewer::hist_vecs`): a net deleted before
  the plot comes back at `u` on the run it showed, its name ending in that run's time. A
  load keeps the copies a step names (`wviewer::attach_raw` over `wviewer::hist_dbs` and
  `wviewer::hist_keep`); the load after Ctrl-R or `~` lets them go
  (`wviewer::hold_release`, `wviewer::hold_settle`), and so does a load of another
  analysis (choice 27). When Results > Select goes back to the result the waveforms show,
  the history lets go with them (`wviewer::held_same_release` over
  `wviewer::hist_rewrite`).
  Since the review of the rulings (2026-11-27) four things in this bullet changed.
  `wviewer::select_keep_post` no longer hands `wviewer::hist_pin` the vectors the data
  held: it hands the rule it gives the model, every trace that names no database (`-`),
  so a waveform the earlier data lacked stays empty and kept at `u`
  (`wviewer::select_keep_pre` counts the history's traces for it; finding H1). Of the
  copies that only a step names, a load keeps those of the two newest runs
  (`wviewer::hist_keep` over `wviewer::hist_newest`; finding W6, choice 41). When
  Results > Select goes back to the result in view, a step lets go of a copy of that
  very file whether or not a trace on screen names it (`wviewer::held_same_release`;
  finding H2). And a finished run's plot pins the history too, by the kind of its keep
  (`wviewer::hist_pin_last` over `wviewer::hist_pin_kind`; finding H3, choice 42).
  Since the second review (2026-11-27) four more things. A keep of any kind keeps the
  data in view for a step of the history that holds a trace of the kind it pins
  (`wviewer::hold_manual` over `wviewer::hist_vecs_kind`, where only a keep with
  `every` 1 asked), so a waveform deleted before a finished run's plot comes back at
  `u` on the run it showed (finding H2-1, choice 56). "The two newest runs" are the
  two kept last (`wviewer::hist_newest` with `wviewer::held_order`; finding H2-3,
  choice 55). The release at a select and back compares the path the kept copy's
  record holds, so it lets go in a run directory with a space in its name too
  (finding H2-2, choice 53). And it lets go a kept copy of the session's digital
  result when that very file is loaded again as it was (finding P2-5, choice 54).
- **F. A strip whose waveforms all stay on the run they show keeps its X and Y exactly
  at a load.** Until now such a strip, zoomed in X, had its Y fitted again over the zoomed
  X at a finished run's plot, though its data did not change. `wviewer::attach_raw` marks
  at every load of new data each strip whose every trace is kept on an earlier result
  (`wviewer::view_mark_held`), and `wviewer::view_new_data` hands a marked strip back as
  it shows. That covers the user's own traces that a finished run under Replace keeps
  (issue 1765) and the strips a Direct Plot left on an earlier run, under every
  destination. A strip with one waveform that follows the load is fitted as before. `~`
  and Ctrl-R take the pins off before their load and fit to the result as they did. The
  mark a keep of `wviewer::plot_keep` left for the one load after it is gone.
  Since the review of the rulings (2026-11-27): "exactly" holds for Y, and for an X
  somebody zoomed or panned. An X nobody moved is not carried: it follows the fit of its
  subwindow, so a kept strip beside a run with a longer sweep goes to that sweep with
  the strips around it (`wviewer::view_entries`, the rule `wviewer::view_new_data`
  leaves a marked strip to). That departs from the letter of the ruling; choice 39 says
  why (findings V1 and W1). A strip a finished run adds beside kept strips joins their
  zoom (`wviewer::view_keep_subwin`; V3), and a Ctrl-R or `~` that reads nothing leaves
  every strip in the X and Y it showed (`wviewer::hold_release`,
  `wviewer::hold_settle`; V5).
- **G. A waveform left on a file loaded by hand is named by its file name**:
  `v(out)@f12foo`, with no directory and no extension, and `_` for a character a strip's
  node token cannot carry (`wviewer::file_end`). A file is loaded by hand when it is
  neither a result saved in ASE-L nor the results file the window's session writes, nor
  one of that run's digital results (`wviewer::own_result`), decided when the data is
  kept (`wviewer::held_rec`). A saved result still says its name (`v(out)@golden`).
  Since the review of the rulings (2026-11-27): "no extension" is true of a results
  extension only. `wviewer::file_end` drops `.raw` and `.vcd`, in any case, and keeps
  any other ending, so `run.1` and `run.2` read apart, and a name that starts with `~`
  gets no `./` before it (finding N5). `wviewer::own_result` asks the path the session
  writes and not the disk (`ase::live_writes`), so the session's own run is not named
  as a file while its results file is off disk, as it is from a launch until the run
  has written it and after a run that failed (N1). And an earlier state of a file
  beside the later state of that file in view adds its time, `v(b)@f12foo_01:02`
  (`wviewer::held_in_view`; N2). Choice 43.
  Since the second review (2026-11-27) "decided when the data is kept" is no longer
  the whole of it. Whose result a file is, is noted when the file is READ
  (`wviewer::read_note` in `wviewer::attach_raw`), and the keep reads that note
  (`wviewer::own_result` over `wviewer::read_noted`). The session is asked at the
  keep, by the path it writes, only where no note stands: a file read by Results >
  Select or the Location bar, or read again by hand since. So the session's own
  earlier run keeps its time after the run directory is changed between two runs
  (finding N2-8; choice 48).
- **H. The plot button (`~`) reads a file picked by path in Results > Select, until the
  next run.** `ase::ui::plot_picked` is that file while it is the session's selection and
  is on disk; a saved result, the last run, a file inside a saved result's folder and the
  session's own results file are not it, and go the way they always did.
  `ase::ui::auto_plot` reads it in place of the session's own file, as the analysis of the
  row the dialog chose, with no digital database of the session's run beside it, and
  never at a finished run's plot. `ase::ui::plot_outputs` fills the Values from the
  session's own run as always and, once the viewer has read the file, says
  `ase: plotted from <file>, the file picked in Results > Select; the Values are the last run's`.
  A picked file that is no longer on disk (`ase::ui::plot_picked_gone`) is said,
  `ase: <file>, picked in Results > Select, is no longer there; the last run is plotted. Pick a result again in Results > Select.`,
  and `~` does what it does with no pick. The dialog's sentence names the plot button
  with the two keys for such a file (`ase::ui::rsel_kept_how`).
  Since the review of the rulings (2026-11-27): a Direct Plot and a Plot Difference
  read the picked file too while it is in force (`ase::ui::plot_picked_as`; findings
  S1, R1 and S3; choice 37). And what is said of a picked file is said after the plot,
  of what the plot did (`ase::ui::plot_read_since`). "plotted from" and "the last run
  is plotted" are said only when the viewer read a result for this press and has a
  waveform on screen (S4). With no results of the session's own the first sentence
  ends `there are no Values, because the session has no results of its own` (S5).
  When the session's run left digital results it goes on `. The run's digital waveforms
  are not drawn from a picked file: select Last run in Results > Select and plot again
  to see them` (S7). A picked file that is on disk but was written again without the
  analysis it was picked as leaves the rows as they are and is said in a sentence of
  its own (`ase::ui::lbl_plot_picked_unread`; S6). The dialog's sentence names the plot
  button also for a picked file of another analysis than the session plots. Choice 44.
  Since the second review (2026-11-27): a Direct Plot and a Plot Difference that read
  a picked file say the digital sentence too (finding P2-4); a Direct Plot on a picked
  file that gave nothing to read plots nothing and says the plot button's sentence
  (P2-6); the plot button on the session's own results file that gave nothing to read
  leaves the rows as they are and says so, in a wording of its own (V2-3); the
  refusal of a net under a pick names the picked file and the cure (P2-7); and a
  Direct Plot click on a device pin asks the picked file (P2-3). The sentences are in
  choice 52. And a Direct Plot or a Plot Difference that reads a picked file of
  another analysis than the waveforms show lets the waveforms kept on the other
  analysis follow, and one line says so (X2-1, P2-2, V2-4; choice 50).
- **I. After `u` or `U` an axis that was automatic is automatic**, so the next Ctrl-R or
  Alt-Shift-P fits it: issue 1781 (`wviewer::history_step`, `wviewer::step_view`,
  `wviewer::step_keep`, `wviewer::state_apply`).
  Since the review of the rulings (2026-11-27): with Shared X on the strips show one X
  window after `u` and after `U`, as before change I (`wviewer::state_apply` hands the
  first strip's X to the others through `wviewer::sharedx_keep`; finding H5, row `RY11`
  of `test_wave_undo_view_1781`).

### Rows

`tests/headless/test_wave_overlay_latest_1780.tcl`; the band table under "Rows" above
says what each band holds now.

| change | new bands | bands and rows that changed |
|---|---|---|
| A, D | `OP11` (both arms), `OV37` | |
| B, G | `OV35` | `OP5` rewritten; every row that reads a legend time through the suite's one pattern, which lost its seconds (`OV2`, `OV10`, `OV23`, `OV26`, `OV29` to `OV33`); `RK3` and `RK19` of `test_ase_replace_keeps_1765`; the helper `rd_plain` of `test_ase_plot_difference_1727`, which takes a time with or without seconds off a name (`GS3`, `GJ1`, `GG18`); the table of `SVR-D1` in `test_ase_saved_results_1705` classifies `wviewer::own_result` |
| C | `OV37` | `OV30` (every plot is a step, the press counts of its `u` checks), `OV33`; `GG14` and `GG15` of `test_ase_plot_difference_1727` (the later difference is a step of its own, so the first comes back at the second press of `u`) |
| E | `OP10` (both arms), `OV34` | `OP9` (the pin's arguments), `OV30` (an empty viewer keeps the run before for the history; the read that finds nothing) |
| F | `RK20` to `RK22` of `test_ase_replace_keeps_1765` | `OV32` (a) and its new part (e); `RK13` of `test_ase_replace_keeps_1765` and `RL12` of `test_wave_reload_1766`, which asserted the Y fitted again as their fixture and now assert that it stays |
| H | `OV36` | `OP6` (further checks), `OV19` (the dialog names the plot button too); `GX9` of `test_wave_grid`, which reads the text of `ase::ui::auto_plot` |
| I | the suite `test_wave_undo_view_1781` | none |

`test_startup_quiz`: the proofs of `ase-replace-keeps-hand-plots` and
`direct-plot-keeps-waveforms` name the new lines, and the questions added with this
record are `legend-time-seconds`, `direct-plot-one-undo` and `plot-button-reads-picked-file`.

Since the review of the rulings (2026-11-27) the repairs added rows to these bands and
bands of their own; they are listed under "The review of the rulings", "Rows".
The rows of the third repair round (2026-11-27) are under "The second review and the
third repair round", "Rows".

### Breaks

Each builder broke its own change, one edit at a time, and ran the suite against it; the
figures are the builders' reports of 2026-11-27 and were not run again for this record.

- B, G: four breaks (the filter for what is on screen, the skip of a twin written in the
  same second, every file counted as the session's own, the same-minute test), each red.
- C, A, D: 24 breaks, 22 red. The two that turn no row red are under "Not checked": a
  trace kept on another database judged by `wviewer::plot_unseen` all the same, and the
  undo point taken before the keep.
- E: 18 breaks, each red; the exemption of `wviewer::hist_keep` for a database a trace
  named itself is told by the pure row of `OP10` alone.
- F: one, `wviewer::view_mark_held` marking a strip when any trace is kept: `RK22` red.
- H: 20 breaks, each red.
- I: in issue 1781.

Since the review of the rulings (2026-11-27) the breaks of the repairs made after it are
under "The review of the rulings", "Breaks".
The breaks of the third repair round are under "The second review and the third repair
round", "Breaks".

**The earlier tables of breaks are dated history and stay as they are.** Four of their
rows can no longer be built as written: `s3`, `s4`, `s5` and `s13` broke the undo point
that `ase::ui::dp_finish` and `ase::ui::pd_finish` took themselves when the plot kept, and
that code is gone (change C). `S18` and `S20` now describe what the code does on purpose:
the keep leaves no mark, and every later load of new data keeps such a strip's view
(change F).

### Runs

Each builder ran the suites that read the procs it changed, on both arms, on its own
commit: every verdict a pass, but for the reds that are the same at `b047b77b3` and are
not this change: `test_results_select` (not registered; `SEL462`, `SEL468`, `SEL469`),
`test_wave_sigbrowser_keys` (not registered; `BK22`, `BK29`, `BK31`),
`test_wave_axis_zoom` (`CV2c`, with a display) and `test_wave_markers`, which times out
with a display (issue 1488). For this record `test_wave_overlay_latest_1780` and
`test_wave_undo_view_1781` were run again on the six commits together, on both arms
(2026-11-27, in `~/ob36`): both pass. The full regression on the build is the gate's, run
after this record was written, and is not recorded here.

### Where the sections above no longer hold

The sections above this one are dated records and are left as written. Since this build:

- **"What was built"** (the first build): a legend time has no seconds, and a file loaded
  by hand says its file name (B, G).
- **"Found on the way"**: the ending of a legend name is made by `wviewer::held_end` over
  `wviewer::when_text`, and the proof of `ase-replace-keeps-hand-plots` names those.
- **"The review"**: D2, the plot button reads the picked file too (H). D9, and break
  `n40`: a trace of a file loaded beside the result is named by its file name, not by a
  time (G). P6: data of another day reads hours and minutes too; seconds come by the rule
  of change B.
- **"The second pass"** (R2, X4) and **"The last check"** (L3): a load no longer drops the
  copies the undo history names; only the load after Ctrl-R or `~` does (E).
- **"The fifth choice, ruled"**: "One undo step for a plot that kept", and "one undo step
  when it kept" in the table of doors: every plot is one (C). "A viewer with no trace that
  has data ... keeps nothing": it keeps the data in view when a step of the undo history
  holds a waveform that would draw from it (E).
- **"The review of the fifth choice"**: R3's "only that load" and "What a door does now"
  on the mark: every load of new data keeps the view of such a strip (F). R4's "for the
  Direct Plot and the difference only": every door that keeps (E). R5: the copies are held
  for the undo history too (choice 26). In its "Rows", the later load of (a) no longer
  fits OUT's Y again, and the check that "guards the mark" asserts that kept Y.
- **"Brought into this tree"**: B4 is closed by E, B5 is said in the CIW (D), B6 is issue
  1781, the wish for a CIW line that was not upheld is built (A), B8's undo point is
  `wviewer::plot_undo_open`'s and is taken after the load (C), and the mark B14 speaks of
  is gone (F).

Since the review of the rulings (2026-11-27) the repairs moved this list on. The
bullets above stand as written, with these changes:

- **"The review"**, D2: a Direct Plot and a Plot Difference read the picked file too
  (choice 37).
- **"The second pass"** (R2, X4) and **"The last check"** (L3): of the copies that only
  the undo history names, a load keeps those of the two newest runs and lets the older
  ones go (choice 41).
- **"The fifth choice, ruled"**: `ase::ui::dp_finish` and `ase::ui::pd_finish` read the
  file picked by path while one is in force, in place of `ase::last_rawfile`'s answer.
  In the table of doors, a finished run's plot now pins the undo history (choice 42) and
  says the line of change D (choice 40). "Another analysis keeps nothing" now also lets
  go of what an earlier plot kept (choice 45).
- **"The review of the fifth choice"**, R3 and "What a door does now": the view a strip
  keeps when its every trace is kept is its Y and an X somebody zoomed; an X nobody
  moved follows the fit of its subwindow (choice 39). R5: the bound of choice 41.
- **"Brought into this tree"**, B5: the line of change D is also said by a finished
  run's plot and by Alt-Shift-P (choice 40).

Since the second review and the third repair round (2026-11-27) both lists stand as
written, with these changes:

- **"The second pass"** (R2, X4) and **"The last check"** (L3): the two runs the undo
  history alone keeps are the two kept last, not the two with the highest number in
  their kept names (choice 55).
- **"The fifth choice, ruled"**: "Another analysis keeps nothing" is also true of a plot
  that reads a file picked by path of another analysis, though that file is the data in
  view already, and wherever such a read lets go of what an earlier plot kept one CIW
  line says so (choice 50). In the table of doors, a finished run's plot keeps the run
  before it for a step of the undo history that holds a waveform deleted before the
  run (choice 56).
- **"Brought into this tree"**: B2's repair was for the window a fresh strip joins. In a
  results directory with a space in its name the release at a select and back, the
  release after a plot and Alt-Shift-P's test for "the very data loaded again" now
  compare the real path too (choice 53).

## The review of the rulings (2026-11-27)

The build of the nine changes was reviewed the same day, on its six commits together,
before anything of it was shown to the user. Six reviewers each took one
side of it: what the CIW and the dialog say (findings S), the legend names (N), the view
a strip keeps (V), the undo history (H), the rows (R), and a walk through the user's own
sequences, key by key (W). Every finding came with a probe. Two sceptics then ran each
probe again, on the build and on the commit before it (`b047b77b3`), read the code, and
gave a verdict.

The outcome, as the dated history of this one review: 41 findings; the sceptics
confirmed 34, refuted 4, and merged 3 into another finding as duplicates.

Four repairers took one package each, and their commits follow the commit that holds
the first record of the build. The repairs change what the user sees, so every sentence of this file
that they made untrue carries a dated sentence in place. Where a repair needed a
decision that the rulings do not give, the driver took it. There are four such
decisions, and with the smaller choices the repairers made they are choices 37 to 46
below, none of them ruled (Open 9).

Each finding below says what the user saw, and what happens now.

### The picked file and the CIW lines

- **S1, R1** (S2 and W3 were merged into R1). With a file picked by path in Results >
  Select, a Direct Plot read the session's own run while the plot button, Ctrl-R and
  Alt-Shift-P read the picked file. The CIW line of change A then named two keys that
  did something else: Alt-Shift-P drew the picked file beside the net just picked and
  nothing beside the waveforms that stayed, and Ctrl-R moved the net just picked to the
  picked file. Without `~` between the pick and the plot the line said a waveform stays
  on "the run of 01:02" and offered "the new run", which was that very run. **Now** a
  Direct Plot and a Plot Difference read the picked file too, until the next run
  (`ase::ui::plot_picked_as`, asked by `ase::ui::dp_finish`; `ase::ui::pd_finish` and
  `ase::ui::plot_difference` ask `ase::ui::plot_picked`). That is a decision and is not
  ruled: choice 37. The line names the two keys only when they would read what the plot
  read (`ase::ui::plot_keys_read`), and a waveform kept on a copy of the very result the
  plot just read goes back to its plain name before the line counts
  (`ase::ui::plot_same_release` over `wviewer::held_same_release`): choice 38.
- **S3.** In a session that never ran, with a file picked by path, `~` drew the file,
  but a Direct Plot said "no simulation results yet — run first" while it drew the net
  from the picked file, and Plot Difference refused with "the session's results file is
  gone; run again". **Now** both read the picked file and say neither, and the key of
  Plot Difference arms on the picked file (`ase::ui::plot_difference`).
- **S4.** With the picked file gone, no row ticked and the viewer closed, `~` said "the
  last run is plotted" and plotted nothing. **Now** that clause, and "plotted from", are
  said only when the viewer read a result for this press and has a waveform on screen
  (`ase::ui::plot_read_since`, asked by `ase::ui::plot_outputs` after the plot).
- **S5.** In a session that never ran, `~` said "the Values are the last run's" with no
  last run and the Values empty. **Now** the sentence reads `ase: plotted from <file>,
  the file picked in Results > Select; there are no Values, because the session has no
  results of its own` (`ase::ui::lbl_plot_picked`).
- **S6.** When the picked file was written again without the analysis it was picked as,
  `~` redrew the rows from the copy still in memory, took the run's time off their
  names and said nothing. **Now** `ase::ui::auto_plot` leaves the rows as they are when
  the load of a picked file read nothing, and the CIW says `ase: could not plot from
  <file>, the file picked in Results > Select: nothing was read as its <analysis>
  analysis; the viewer shows what it showed. Pick a result again in Results > Select.`
  (`ase::ui::lbl_plot_picked_unread`): Ctrl-R's words for that state, with the cure.
- **S7.** In a mixed-signal session `~` from a picked file unloads the run's digital
  database, so a digital waveform on screen draws nothing, and nothing said so. The
  data is still not read beside a picked file. **Now** the sentence about the plot says
  it, with the cure, when the session's run left digital results
  (`ase::ui::lbl_plot_picked`; the words are quoted under change H above).
  Since the second review (2026-11-27) a Direct Plot and a Plot Difference under a
  pick say it too (finding P2-4, choice 52).
- **The dialog's sentence** (not a finding of the review: the first record listed it
  under "Known, and left"). For a file picked by path of another analysis than the
  session plots the dialog named the two keys alone, though the plot button reads such
  a file as the analysis of its row. **Now** the sentence names the plot button for it
  (`ase::ui::rsel_kept_how`), and when the waveforms show another analysis than the one
  selected it reads `The Waveform Viewer still shows the waveforms it showed, which are
  of another analysis. The plot button (~) here, or Ctrl-R in the viewer, brings them to
  this result.` (`ase::ui::lbl_rsel_plots_kept`). A saved result and the last run are as
  they were ("Known, and left").

### The names

- **N1.** The session's own earlier run was named as a file loaded by hand
  (`v(b)@<cell>_ase`, "stays on the file ...") when its results file was off disk at the
  moment of the keep: during a run, which deletes the file at its launch, or after a run
  that failed. The name stayed so after the file was back. **Now**
  `wviewer::own_result` asks the path the session writes, on disk or not
  (`ase::live_writes` over `ase::live_rawpath`), for the results file and for the run's
  digital results, and such a waveform ends in the time of its run.
  Since the second review (2026-11-27): what the load that read the file noted comes
  first, and the session is asked this way only where no note stands (finding N2-8,
  choice 48).
- **N2.** An earlier state of a file loaded by hand, kept while the later state of the
  same file is the result in view, read `v(b)@f12foo` beside `v(b)`: nothing said which
  was the earlier one. **Now** the result in view counts as a twin when it is that very
  file in another state (`wviewer::held_in_view`, asked by `wviewer::held_tell`), and
  the earlier one reads `v(b)@f12foo_01:02`.
- **N3, R2** (W10 was merged into R2). One mixed-signal run read as two. Its analog and
  its digital waveforms got seconds when the two files were written a second apart,
  different minutes when that second crossed a minute, and the CIW line named two runs.
  **Now** a twin is another kept copy of the same file only (`wviewer::held_tell`), and
  the session's own digital result is kept under the time of its run's results file
  (`wviewer::run_when`, asked by `wviewer::hold_manual`): both read `@01:02` and the
  line names one run.
  Since the second review (2026-11-27): "the same file only" also took the seconds
  away from two different runs of one minute, one on screen by an analog waveform and
  the other by a digital one. It is now the rule for a file loaded by hand alone; for
  a run, a twin is any other kept run on screen (findings N2-1 and N2-2; choice 47).
  And the time a digital result is kept under is that of the results file it was read
  with, which need not be the data in view at the keep (finding N2-3; choice 49).
- **N4.** The right-button menu on a waveform headed every version with the bare name:
  `A`, `A`, `A` for three versions, above a Delete Trace that takes one. **Now** the
  heading is the legend name, ending included (`wviewer::trace_menu_build` over
  `wviewer::held_cue`).
- **N5**, two of its three cases. `~b.raw` read `@./~b`, and `run.1` kept beside `run.2`
  in view read `@run`. **Now** they read `@~b` and `@run.1` (`wviewer::file_end`). The
  third case is under "Written down, not repaired".
- **R4.** Two ASE-L sessions of one cell share a run directory and so one results
  file, and each has its own viewer. The second window's legend and its CIW line named
  the run the first window had kept, for both windows held a kept copy under one name.
  **Now** a kept name is numbered over every window (`wviewer::held_name_new` over
  `wviewer::held_number`).
- **R5, R7**: rows only, the code was right. R5: change G through Results > Select had
  no row. R7: no row held that the seconds are decided over every tab of a window.
  Both are in band `OV38`.

### The view

- **V1, W1.** Ruling F says that a strip whose waveforms all stay "keeps its X and Y
  exactly". As built that held for a strip somebody had zoomed in X. A kept strip with
  nothing moved followed the new sweep, as before the build; a kept strip whose Y alone
  had been dragged kept the old X. So after a run with a longer sweep two kept strips
  of one subwindow stood on two time axes, and a net picked next joined the shorter
  one. **Now** such a strip keeps its Y exactly and an X somebody zoomed or panned
  exactly, and an X nobody moved follows the fit of its subwindow, whether or not its Y
  was dragged (`wviewer::view_entries`; `wviewer::view_new_data` leaves a strip marked
  by `wviewer::view_mark_held` to that rule). That is a decision and is not ruled, and
  it departs from the letter of the ruling: choice 39.
- **V2, W4.** A finished run's plot, and Alt-Shift-P, drew new data into the X window a
  kept strip holds, where a shorter run has no data: empty strips and nothing in the
  CIW, for the line of change D was said by a Direct Plot and a Plot Difference only.
  **Now** a finished run's plot and Alt-Shift-P say that line too (`ase::ui::auto_plot`
  through `ase::ui::plot_unseen_say`; `wviewer::overlay_latest` through
  `wviewer::unseen_after`). A decision, not ruled: choice 40.
- **V3.** The strips a finished run adds did not join the zoom when the strips on
  screen were all kept: the new strip came up at the full sweep beside kept strips at
  the zoomed window, against choice 21 as ruled. **Now** `wviewer::view_keep_subwin`
  reads a kept strip as a strip of the result in view for the X it hands on
  (`wviewer::x_kept_resolve`, through `wviewer::view_within_x`), as `wviewer::view_keep`
  does at a Direct Plot.
- **V5.** A Ctrl-R or a `~` that read nothing (the file held no such analysis) left a
  kept strip in the Y window of another run, its waveform outside, while the CIW said
  "the viewer shows what it showed"; and since change F every later run kept that wrong
  window. **Now** `wviewer::hold_release` records the view before the load and
  `wviewer::hold_settle` puts that view back when the load read nothing.
- **W5.** Waveforms kept at an earlier plot stayed on the transient when a Direct Plot,
  or a finished run under Append, read an AC result: seconds and hertz in one window,
  against choice 17 as ruled ("Yes, they move"). **Now** such a read lets them go
  first, so they follow it (`wviewer::kept_follow`, reached from `wviewer::plot_keep`
  and, for a finished run under Append, New SubWin and New Win, from
  `wviewer::load_other_release` in `ase::ui::auto_plot`). Where that stops is choice 45.
  Since the second review (2026-11-27): the same when the plot reads a file picked by
  path of another analysis, and one CIW line says that the waveforms followed
  (findings X2-1, P2-2 and V2-4; choice 50).

### The history

- **H1.** `u` after Results > Select drew a waveform from the selected result when the
  result that had been in view held no data for it: a net the last run no longer saved
  stood empty and kept on screen, `u` of any other edit plotted it under its plain
  name, and `U` emptied it again. **Now** the steps are pinned by the rule the select
  gives the model, every trace that names no database (`wviewer::select_keep_post`
  hands `wviewer::hist_pin` a `-`), and the data that was in view is kept also when
  only a step holds such a trace (`wviewer::select_keep_pre`).
- **H2.** After Results > Select and back, `u` brought a deleted waveform back with a
  time in its name on the very result in view, and one more copy of that result stayed
  loaded. **Now** a step lets go of a copy of the very file now in view, in the state
  it has, whether or not a trace on screen names it (`wviewer::held_same_release`). Its
  answer counts the steps, so the Signal Browser reads its list of databases again.
  Since the second review (2026-11-27) that holds in a run directory with a space in
  its name too: the release compares the path the copy's record holds, not the path
  its kept name spells (finding H2-2; choice 53).
- **H3.** A finished run's plot left waveforms on an earlier run without pinning the
  undo history, so `u` to a step from before that run moved them to another run. This
  was choice 36 of the first record, which is superseded. **Now** the history is pinned
  there too, by the kind of the keep (`wviewer::hist_pin_last` over
  `wviewer::hist_pin_kind`, called by `ase::ui::auto_plot` under Replace and by
  `wviewer::attach_raw` for the versions of a waveform): choice 42.
  Since the second review (2026-11-27) that plot also keeps the earlier run for a
  step whose waveform was deleted before the run (finding H2-1; choice 56).
- **H5.** With Shared X on, after `u` and then `U` the strips no longer showed one X
  window: a fault change I brought. **Now** `wviewer::state_apply` hands the first
  strip's X to the others, as the toggle does (`wviewer::sharedx_keep`). Issue 1781.
- **W6.** For the undo history a whole results database stayed loaded per run. The
  reviewer measured thirty rounds of "a run, a Direct Plot, the net deleted": 27
  databases loaded with one waveform on screen, where two were loaded before change E.
  **Now** the history alone keeps the data of at most the two newest runs
  (`wviewer::hist_keep` over `wviewer::hist_newest`), and a step older than that comes
  back on the result in view under a plain name, as before the ruling. A decision, not
  ruled: choice 41. The table of kept names is swept after each load
  (`wviewer::hist_after_load`, `wviewer::held_forget_gone`).
  Since the second review (2026-11-27) "newest" is by when a copy was kept last, not
  by the number in its kept name (finding H2-3; choice 55).
- **R6, R8**: rows only, the code was right. R6: that Ctrl-R and the plot button let
  the kept runs go when nothing on screen is kept (`OV34` (s)). R8: that the Signal
  Browser reads its databases again after a select that kept data for the history
  alone (`OV34` (t)).

### Written down, not repaired

Each of these is the same at `b047b77b3`, before the build of the rulings.

- **V4, W9: a tab that is not shown.** A strip in such a tab whose waveforms move to a
  new run is not fitted when its tab is shown again: it comes back in the X and Y
  window it had, with its waveform outside. And `U` after Ctrl-R redraws a step's
  strips in the Y windows of the run they no longer show. Both are the stored-numbers
  question of issue 1781, where they are now listed. "Known, and left".
- **R3.** Delete a trace, move a strip, split a strip or delete the empty strips, then
  `u`: no Y is automatic any more, because the edit itself stores the numbers before
  its undo point. It joins `f`, the strip move and the wheel zoom in issue 1781's
  question.
- **W8.** Alt-Shift-P pressed in one tab is no undo step in the other tabs it changes:
  there `u` takes it out together with the last Direct Plot. A repair would give
  `wviewer::overlay_latest` a step in the history of every tab it changes, which is a
  change of its own. "Known, and left".
- **N5, the third case.** A file named like a time (`01:02.raw`) reads like the run of
  01:02. An unusual name; a file and a run that read the same are of two kinds and are
  never twins. "Known, and left".

### Refuted

- **W2** (after `f`, the two keys draw the new run outside the Y window): `f` stores
  the numbers. The same before the build, and it is issue 1781's question.
- **W7** (after Ctrl-R, `u` cannot bring the waveforms back on the run they showed):
  ruled. Choice 4, confirmed by the user, has Ctrl-R take the later versions out, and
  the user did not take "save the earlier runs with the state".
- **W11** (with Auto Plot on nothing says that the hand-plotted waveforms stay): the
  ruling behind change A is for a Direct Plot and a Plot Difference. A finished run's
  plot under Replace leaving them is issue 1765's keep.
- **H4** (`u` after deleting a waveform leaves every axis stored): the delete stores
  the numbers. It is finding R3 above.

### Rows

`tests/headless/test_wave_overlay_latest_1780.tcl`, unless another suite is named. How
many checks each arm runs is each suite's own `RESULT:` line.

| package | new bands and rows | rows that changed |
|---|---|---|
| the picked file and the CIW lines | further checks of `OP6` (both arms): which file a Direct Plot and a difference read under a pick (`ase::ui::plot_picked_as`), whether the two keys read what the plot read (`ase::ui::plot_keys_read`), the sentences; further checks of `OV36`: a Direct Plot and a difference under a pick, a session that never ran, the picked file written again without its analysis, a run's digital waveforms under a pick | a check of `OP6` and a check of `OV36`; `GX9` of `test_wave_grid`, which counts the rebuild sites of `src/ase_window.tcl` and gained the order checks of `ase::ui::plot_same_release`; the table of `SVR-D1` in `test_ase_saved_results_1705` classifies `ase::ui::plot_outputs`; one clause of the proof of the quiz question `plot-button-reads-picked-file` |
| the names | `OV38`: the session's own run with its results file off disk at the keep, an earlier state of a file beside the later one in view, one mixed-signal run, the heading of the right-button menu, two sessions on one results file, change G through Results > Select (R5), two kept runs of one minute in two tabs (R7); further checks of `OP5` (both arms): `wviewer::file_end`, `wviewer::own_result` by the path, `wviewer::run_when`, `wviewer::held_number` | one expectation of `OV35` (the file written again and Alt-Shift-P: the earlier state now says its time); the table of `SVR-D1` classifies `ase::live_rawpath` |
| the view | `RK23` to `RK28` (display) and `RK29` (both arms) of `test_ase_replace_keeps_1765`: a kept strip's X nobody zoomed at a finished run and at a Direct Plot, the line at a finished run's plot, the strip a run adds under Append, a Ctrl-R and a plot button that read nothing, a read of another analysis; `OV32` (f) and (g): Alt-Shift-P into a window the result does not reach, and the line names the versions the key added and no other waveform | none |
| the history | further checks of `OP10` (both arms): the pin by the kind of a keep, the bound and what it lets go; `OV34` (k) to (t): H1 in (k), (l), (m), H2 in (n), (o), H3 in (p), (q), W6 in (r), R6 in (s), R8 in (t); `RY11` of `test_wave_undo_view_1781` (H5) | none |

### Breaks

As the four repairers reported on 2026-11-27. None of it was run again for this record,
and every figure here is the repairer's.

- **The picked file and the CIW lines.** On the source before the repair the repairer
  reports 38 of the new and changed checks red with a display and 8 without one; two
  new checks of `OV36` are green there, and both are controls. 26 one-line breaks of
  the repair each turn a row red. Two parts of the repair that no row could hold were
  taken out of the code.
- **The names.** On the source before the repair, red: every new check of `OP5`, the
  changed check of `OV35` and 19 checks of `OV38`. Green there, and red only under a
  break made in memory: the two checks of R5 and the check of two kept states (the keep
  of a select made to record no file), and the check of R7 (`wviewer::held_shown` made
  to ask the tab shown alone). Seven more breaks, each of one part of the repair, each
  turn a row red.
- **The view.** On the source before the repair `RK23` to `RK29` and the checks of
  `OV32` (f) and (g) are red, but for three checks of `RK28` (the session set to AC and
  not run, and its parts (c) and (d)), which are green there and red only under a break
  made in memory. Of 17 breaks, one per part of the repair, 16 turn a row red; the one
  that does not is under "Not checked".
- **The history.** On the source before the repair every new row is red but `OV34` (s)
  and the first half of (t), the rows for code that was right; those two are red under
  the reviewers' own breaks. The repairer's 18 breaks made in memory each turn a row
  red, and the 18 breaks of change E from the build are still red.

## The second review and the third repair round (2026-11-27)

The four repairs were merged and reviewed once more the same day, before anything of
them was shown to the user. The reviewers each took one side: the legend names (findings
N2), the picked file and what is said of it (P2), the undo history (H2), the view a
strip keeps (V2), and a walk through the user's own sequences where two repairs meet
(X2). Every finding came with a probe. Sceptics then ran each probe again, on the merged
repairs, on the build before the repairs and on the commit before the build
(`b047b77b3`), read the code, and gave a verdict.

The outcome, as the dated history of this one review: the sceptics confirmed the
findings listed below, refuted N2-6, N2-9, P2-3, P2-9, P2-10, V2-1 and V2-2 (under
"Refuted"), and merged X2-2 into P2-4 and X2-3 into N2-1 as duplicates. Of the
confirmed ones, some were faults the first repairs had brought (N2-2, P2-1, P2-4), some
came about where two repairs meet (N2-7, X2-1, P2-2, H2-3), and N2-4, N2-5, P2-8, H2-4
and V2-5 were rows that held less than they said. The others were siblings the first
repairs had not reached, or things to be written down (P2-7, V2-4).

Three repairers took one package each (the names, the picked file, the history; the
findings of the view went to the package whose procs they touch), and at the merge the
driver repaired one sibling more. Their commits follow the commit that holds the record
of the first review. The driver decided what each finding was to become before the
repairers built it; the decisions that change what the user sees are choices 47 to 56
below, none of them ruled (Open 9), and each sentence of this file that the round made
untrue carries a dated sentence in place.

Each finding below says what the user saw, and what happens now.

### The names

- **N2-1, N2-2** (X2-3 was merged into N2-1). Two runs that finished in the same minute
  read the same when one was on screen by a digital waveform and the other by an analog
  one: `v(b)@01:02` and `top.dq@01:02`, and the CIW said "2 waveforms stay on the run of
  01:02" for two runs. The first repair of the names had brought that: it took a twin
  to be another kept copy of the same file only, so that one mixed-signal run would
  read as one run. With the first of the two runs on screen by its analog and its
  digital waveform both, the analog one read `A@01:02:10` and the digital one
  `top.dq@01:02`, and the line named three runs for two. Both are against the user's
  words on change B, "for that unlikely case of two runs sharing same HH:MM, we will
  then display HH:MM:SS". **Now** a name that ends in a time gains its seconds beside
  any other kept run of the same minute on screen, whichever file shows it:
  `A@01:02:10`, `top.dq@01:02:10`, `v(b)@01:02:40`, and the line names two runs, each
  once. A name that ends in a file name is still told apart only from another state of
  that same file (`wviewer::held_tell`). Choice 47.
- **N2-3.** One mixed-signal run still read as two when its analog waveforms were left
  behind by Results > Select and its digital waveform by the next run's plot. For a
  run whose results file was written at 01:02:59 and whose digital result at 01:03:00:
  `v(b)@01:02` and `top.dq@01:03`, and the next Direct Plot named three runs for two.
  The same with a saved result in view at the keep. The digital result took the time of
  its run's results file only while that file was the data in view when it was kept.
  **Now** it takes the time of the results file it was read with, as that load noted it
  (`wviewer::run_when` over `wviewer::read_noted`): `top.dq@01:02`, and the line names
  the run of 01:02 once. Choice 49.
- **N2-8.** After Setup > Run Directory between two runs, the session's own earlier run
  was named as a file loaded by hand: `v(b)@<cell>_ase`, "stay on the file <cell>_ase",
  under the file name of the session's own results, which the plain waveforms beside it
  are drawn from as well.
  Whether a result is the session's own was asked when the waveform was kept, of the
  path the session writes on that day (finding N1 of the first review was the same
  question asked of the disk). **Now** it is noted when the file is read
  (`wviewer::read_note` in `wviewer::attach_raw`) and a keep reads the note
  (`wviewer::own_result` over `wviewer::read_noted`): `v(b)@01:02`, "the run of 01:02".
  Choice 48.
- **N2-4, N2-5**: rows only, the code was right. N2-4: a kept name is numbered over
  every window (finding R4 of the first review) at two places, and the row held one of
  them. With the numbering per window put back at the other, the one a finished run's
  plot under Replace, Alt-Shift-P and Results > Select take, every row stayed green and
  the second window named the first window's run again. N2-5: the row that says an
  earlier state of a file adds its time only beside "that very file" in view tried a
  file of another NAME only; with the file name alone compared, every row stayed
  green. Both have rows now (`OP5`, and legs (p) and (q) of `OV38`).

### The picked file

- **X2-1, P2-2.** A file that holds an AC analysis picked by path in Results > Select,
  while the waveforms show a transient; then, without the plot button, Ctrl-4 on a net
  or Alt-Shift-D on two nets. The net was drawn from the AC file on a logarithmic axis
  that began at 10^-9.6 Hz, beside waveforms left on the transient whose X window went
  from 0..10 ns to 0..1e6: seconds and hertz in one window, the kept waveforms a
  sliver at the left edge, and nothing in the CIW. It is the picture finding W5 was
  repaired for, reached through choice 37 (the two plots read the picked file). The
  dialog has already made the picked file the data in view, so the plot had nothing to
  keep and never asked whether kept waveforms should follow. **Now** a Direct Plot or
  a Plot Difference that reads a picked file of another analysis than any waveform on
  screen shows lets the waveforms kept on the other analysis follow the read, as
  choice 17 was ruled (`wviewer::plot_keep`, which asks `wviewer::shown_types` and
  then `wviewer::kept_follow`): every strip shows hertz, and the net's axis begins
  where the AC sweep begins. A picked file of the analysis the waveforms show moves
  nothing. Choice 50.
- **V2-4.** Where waveforms left on an earlier run are let go because a read brings
  another analysis (choice 45), nothing said so. On a bench that writes both analyses:
  a row left on run 1 by a Direct Plot, then an AC Plot Difference. The row showed
  hertz without a word, `u` took the difference out and left the row on the AC result,
  and the copy of run 1 was unloaded, so no `u` reached it again. Letting go is as
  ruled (choice 17), and `u` taking out the plotted trace and nothing more is the
  ruling on Open 3. **Now** one line in the CIW says it, in the words Ctrl-R has for
  the same release: `Direct Plot: the result read is of another analysis, so 1 trace
  kept on an earlier run shows it again.` (several: `2 traces ... show it again`; a
  difference opens `Plot Difference:`, a finished run's plot under Append, New SubWin
  and New Win `Auto Plot:`). It is said once, and not when the read found nothing.
  `u` still does not bring the waveforms back: that is written down for the user's
  card. `ase::ui::plot_follow_text`, `ase::ui::plot_follow_say`,
  `wviewer::kept_followed`. Choice 50.
- **N2-7.** A file picked by path, Alt-Shift-P (row A then has one version on the
  session's run and one on the picked file in view), then a Direct Plot with no new
  run. The version that shows the picked file in view was renamed `A@f12foo`, the file
  was loaded a second time, and the CIW said nothing: `A@f12foo` and the net just drawn
  showed the same state of the same file. The release of choice 38 ran only when the
  plot itself had kept a waveform, and here the load's own keep of the versions had
  kept it. **Now** the release runs after every load of a plot that read
  (`ase::ui::dp_finish`, `ase::ui::pd_finish`): the version keeps its plain name and
  the file is loaded once. Choice 51.
- **P2-1.** After that release a difference of two nets (an expression waveform) that
  had been left on an earlier run and was let go stood empty, its strip fitted to an
  empty window, until the next `u`, plot or Ctrl-R, and nothing said so: its vector had
  been computed in the copy that went. The dialog's own release (a file selected, then
  the last run again) left it empty the same way, and that half is older than the build
  of the rulings. **Now** the expression waveforms let go are computed again in the
  data in view, after the plot's release and after the dialog's (`wviewer::expr_remake`,
  called by `ase::ui::plot_same_release` and by `ase::ui::rsel_commit`). Choice 51.
- **P2-4** (X2-2 was merged into it). Under a pick a Direct Plot or a Plot Difference
  unloads the run's digital database, as the plot button does, so a digital waveform
  that was drawing kept its legend name and drew nothing, and only the plot button
  said so (finding S7). `u` does not bring it back, and selecting Last run alone does
  not either: the digital result comes back at the next plot. **Now** the two plots
  say it too, once for a plot that read the picked file, when the session's run left
  digital results: `ase: Direct Plot read f12foo.raw, the file picked in Results >
  Select. The run's digital waveforms are not drawn from a picked file: select Last run
  in Results > Select and plot again to see them` (`ase::ui::plot_picked_digital_say`
  over `ase::ui::lbl_plot_picked_digital`, the clause the plot button says). A
  difference that makes no load says nothing. Choice 52.
- **P2-6.** The picked file written again without the analysis it was picked as, then
  a Direct Plot: the net was drawn from the copy of the file still in memory, under a
  plain name, and nothing was said, while the plot button, Ctrl-R and Plot Difference
  each say it in that state. **Now** a Direct Plot under a pick plots nothing, takes no
  undo step and says the plot button's sentence, `ase: could not plot from <file>, the
  file picked in Results > Select: nothing was read as its <analysis> analysis; the
  viewer shows what it showed. Pick a result again in Results > Select.`
  (`ase::ui::dp_finish`, `ase::ui::lbl_plot_picked_unread`). With no pick, a Direct
  Plot on the session's own file in that state still draws the net from the data in
  view ("Known, and left"). Choice 52.
- **V2-3.** The plot button on the session's own results file that no longer holds the
  analysis shown (a run that wrote another analysis). The earlier versions of ASE-L's
  rows went, the row was drawn again from the copy in memory and fitted, one more undo
  step was taken, and nothing was said; Ctrl-R in that state leaves everything and
  says so. The same before the build of the rulings; the first repair had recorded
  that such a press "leaves every strip in the X and Y it showed", which held for the
  strips of the user's own traces only. **Now** the plot button leaves the rows as they
  are and takes no step (`ase::ui::auto_plot` returns after its settle, for the
  session's own file as for a picked one), and the CIW says `ase: could not plot from
  <file>: nothing was read as its <analysis> analysis; the viewer shows what it showed.
  Run the simulation again, or pick a result in Results > Select.`
  (`ase::ui::lbl_plot_picked_unread` with `picked` 0, said by `ase::ui::plot_outputs`).
  A finished run's plot on such a file goes on as it did. Choice 52.
- **P2-7.** Under a pick, Ctrl-4 on a net the session's last run holds and the picked
  file lacks was refused as an `unknown token`, with no word of the picked file; before
  choice 37 the same click drew the net from the session's run. The refusal is true,
  and reading the picked file is choice 37. **Now** the refusal goes on `; it was read
  from f12foo.raw, the file picked in Results > Select: select Last run in Results >
  Select to plot from the session's run` (`ase::ui::lbl_plot_picked_from`, added by
  `ase::ui::dp_finish` and `ase::ui::pd_finish`). With no pick the sentence is as it
  was. Choice 52.
- **P2-3** was refuted as a finding, because the first record already lists it under
  "Known, and left", and was repaired all the same, as a sibling in the same path.
  Under a pick, a Direct Plot click on a device pin asked the session's own results
  whether they hold the pin's current: a current the picked file holds was refused
  with "run again", and one only the session's run holds was queued and then failed at
  the plot. **Now** the click asks the file the plot will read
  (`ase::ui::sod_terminal_pick`), and a current that file lacks is refused with `ase:
  terminal current 'i(r9:n1)' is not in f12foo.raw, the file picked in Results >
  Select: select Last run in Results > Select to plot from the session's run`. Choice
  52.
- **P2-8, V2-5**: rows only. P2-8: two parts of the plot button's sentences had no
  row: that the analysis named in the "could not plot" sentence is the picked row's
  and not the session's, and that a session whose results are older than its netlist
  has no Values of its own to speak of. V2-5: no row held the release of choice 45
  under New SubWin and New Win; with it made under Append alone every row stayed
  green. They are in `OV36`, and in `RK28` of `test_ase_replace_keeps_1765`.

### The history

- **H2-2** (H2-4 is its row side). In a run directory whose path holds a character a
  kept name cannot carry, such as a space, finding H2 of the first review was still
  there. OUT and IN on run 2, both deleted, Results > Select of a saved result and of
  the last run again: one more copy of run 2 stayed loaded, `u` brought the waveforms
  back as `IN@01:03` and `OUT@01:03` on the very result in view, and Alt-Shift-P then
  drew run 2 beside run 2 ("2 traces added beside the earlier versions"). In the same
  directory a Direct Plot that read again the very run the waveforms were left on said
  "2 waveforms stay on the run of 01:02" and offered "the new run", which was that run
  (the sentence of finding R1). The release compared the path as the kept NAME spells
  it, with `_` for the space, with the real path. For such a directory this was worse
  than before the rulings were built. **Now** the release compares the path the kept
  copy's record holds (`wviewer::held_same_release`), and its rows run in such a
  directory too. Choice 53.
- **P2-5.** A digital waveform left on a copy of the very digital result a plot read
  again was not let go. Row A and the digital `top.dq` of a mixed-signal run; a file
  picked by path, then deleted; a Direct Plot, which reads the session's run again.
  Row A went back to its plain name, but `top.dq@01:02` stayed, a third database
  stayed loaded, and the CIW said "1 waveform stays on the run of 01:02" and offered
  the new run, which was that run. **Now** a kept copy of a database a trace named
  itself (the session's digital result) is let go when that very file is loaded again
  in the state the copy holds (`wviewer::held_same_release`): `top.dq` reads plain and
  nothing is said. A NEW run is told from that also when its digital result has the
  size and the second of the one before: when a run finished, what the window noted of
  the session's loaded digital results is forgotten with what it noted of the results
  file (`wviewer::result_rewritten`), so both waveforms stay on the earlier run.
  Choice 54.
- **H2-3.** The history's bound of two runs (choice 41) let go the copy kept LAST and
  kept two older ones when that file state had been kept before. "Newest" was read off
  the number in the kept name, and a file state kept a second time answers to the name
  it had. Measured by the review: VB plotted from a saved result and deleted; three
  runs, each with a Direct Plot of VB that is deleted; VB from the same saved result
  once more, deleted; a sixth run. The third `u` brought the VB of the saved result
  back under a plain name on run 6, while the older ones of run 5 and run 4 came back
  on their own runs. **Now** the bound orders by when a copy was kept last
  (`wviewer::hist_newest` with `wviewer::held_order`: a count written into the kept
  record at every keep, `wviewer::held_seq`): the saved result and run 5 stay loaded,
  VB comes back on the saved result, named by it, and the VB of run 4 comes back on
  the result in view under its plain name. Choice 55.
- **H2-1.** A waveform deleted before a finished run's plot came back at `u` on the NEW
  run. A waveform made by hand, under Replace: VB by a Direct Plot from run 1, deleted;
  run 2 finishes with Auto Plot on; `u` twice: VB came back plain, drawing run 2. With
  one more hand-made waveform left on screen it came back on run 1, so what the
  deleted waveform did hung on an unrelated one. After one more run and a Direct Plot
  it came back as `v(vb)@01:03`, with the time of a run it never showed. In the usual
  loop, where another hand-made waveform is on screen and kept already, a second one
  plotted from run 2 and deleted came back plain on run 3. And under any destination,
  the two versions of a waveform, both deleted before the run: the one that showed run
  2 came back drawing run 3, in the second version's shade. The first record listed
  the first of these under "Known, and left"; all of them were the same before the
  build of the rulings. The keep a finished run's plot makes kept data for the
  waveforms on screen only. **Now** a keep of any kind keeps the data in view also for
  a step of the history that holds a trace of the kind it pins, and the steps are
  pinned also when every such waveform on screen is kept already
  (`wviewer::hold_manual` over `wviewer::hist_vecs_kind`; `wviewer::attach_raw` makes
  its keep of the versions also when only a step holds one): the waveform comes back
  on the run it showed, its name ending in that run's time. Choice 56, which
  supersedes that bullet of "Known, and left".

### The driver's sibling repair

The repairer of the history reported a sibling of H2-2 and left it, since it lies
outside that package's procs; the driver repaired it at the merge. Alt-Shift-P has a
test of its own for "kept on the very data that is loaded again"
(`wviewer::ovl_member`), and it compared the path the kept NAME spells as well. In a run
directory with a space in its name: OUT and IN left on run 1 by Results > Select of a
file by its path, the file deleted, Alt-Shift-P. The key read the last run, which is the
data they are kept on, and drew run 1 beside run 1 ("2 traces added"). **Now**
`wviewer::overlay_latest` hands that test the real path of each kept copy (`heldpath`),
and the waveforms show the result under their plain names with nothing added beside
them. Row `OV34` leg (z), in a plain directory as the control and in one with a space.
Choice 53.

The driver also brought into line the comment lines the three repairs made untrue, and
the header of the suite, whose line for `OV32` (f) and (g) was wrong.

### Refuted

- **N2-6** (files of one name in several directories, the points of a sweep, read the
  same in the legend, the Delete dialog, the right-button menu and the CIW line): as
  ruled. The card "File name" says "Two files of one name in two directories would then
  read the same" (choices 43 and 47).
- **N2-9** (the CIW line of a Direct Plot borrows the viewer's context twice for every
  waveform kept on an earlier state of a file): the cost is that of the line asked by
  itself from the design window. A real plot asks it right after its load, with the
  viewer's context current, and nothing is switched.
- **P2-3** (the click on a device pin under a pick): no finding, because the first
  record lists it as left. Repaired all the same (above).
- **P2-9** ("there are no Values, because the session has no results of its own" is
  also said when the session's results are older than its netlist): wording that was
  already recorded as not ruled; ASE-L calls that state "no results" with no pick too.
- **P2-10** ("plotted from" is said when the only waveform on screen has no data in
  the picked file): the same before the repairs. The sentence says which file the
  viewer read; a net the result lacks leaves an empty strip at every load.
- **V2-1** (the plot button and Ctrl-R onto an X window stored by the viewer's own
  wheel zoom, pan or Graph > Axes leave every strip empty and say nothing): the same
  before the whole work. It is issue 1781's open question.
- **V2-2** (Shared X: after `u` and `U` the strips show one X window, and the next
  rebuild splits them again): an older fault of the Shared X toggle, with no undo in
  it. The same rebuild right after the toggle splits the strips before the build too.

### Rows

`tests/headless/test_wave_overlay_latest_1780.tcl`, unless another suite is named. How
many checks each arm runs is each suite's own `RESULT:` line.

| package | new rows | rows that changed |
|---|---|---|
| the names | further checks of `OP5` (both arms): the twin rule for a run and for a file (`wviewer::held_tell`), a kept name numbered over every window where the file state is on record, whose result a file is as its read noted (`wviewer::read_note`, `wviewer::read_noted`, `wviewer::own_result`), the time of the results file a digital result was read with (`wviewer::run_when`); `OV38` (l) to (s): two runs of one minute of a mixed-signal bench (l), (m); one run is one run when its results file is not in view at the keep (n); the run directory changed between two runs (o); two sessions on one results file, each keeping at a finished run's plot under Replace (p, finding N2-4); two files of one name in two directories, one in view (q, finding N2-5); the session's own run read by a door that notes nothing (r); a digital result that stays loaded while the results file is read again by hand (s) | one expectation of `OP5`: the two files of one run are planted under one time, since a second apart they are now two runs; the note on `wviewer::own_result` in the table of `SVR-D1` of `test_ase_saved_results_1705` |
| the picked file | further checks of `OP6` (both arms): the digital clause as one sentence for three doors, what a refusal gains under a pick, the sentence for the session's own file, a plot button that reads nothing with no viewer up; further checks of `OV36`: a version left on the picked file in view, an expression waveform let go, what the two plots say of digital waveforms, the picked file written again at a Direct Plot, a net the picked file lacks, the click on a device pin, a digital waveform left on an earlier run, a session that plots an operating point only and one whose results are older than its netlist (finding P2-8), the session's own file that gives nothing to read; in `test_ase_replace_keeps_1765`: further checks of `RK27` (the plot button where the row has an earlier version too, and a finished run's plot on such a file), `RK28` (b2) under New SubWin and New Win (finding V2-5), (e) a file of another analysis picked by path at a Direct Plot and at a difference, (f) a picked file of the analysis shown, and the line at each release; the new band `RK30` (both arms): the line a plot says when kept waveforms follow its read, said once | the load stand-ins of `test_ase_plot_outputs` and `test_ase_current_repair` say that they read, since the plot button asks and puts no row in the viewer for a load that read nothing; the table of `SVR-D1` classifies `ase::ui::plot_picked_digital_say` |
| the history | further checks of `OP10` (both arms): the bound by the order kept (`wviewer::hist_newest`, `wviewer::held_order`, `wviewer::held_seq`), the vectors of the history by the kind of a keep (`wviewer::hist_vecs_kind`); further checks of `OV26`: a select and back in a run directory with a space; `OV34` (u) to (y): H2-2 in (u) and (v), P2-5 in (w), H2-3 in (x), H2-1 in (y) | two checks of `OP10` that list the signatures of the history's procs |
| the driver | `OV34` (z): Alt-Shift-P in a run directory with a space | the suite's header |

The line of choice 50 has its rows in `RK28` and `RK30` of
`test_ase_replace_keeps_1765`; `OV36` holds only that it is NOT said for a digital
waveform left on an earlier run.

### Breaks

As the three repairers reported on 2026-11-27. None of it was run again for this
record. The breaks are named as their reports name them.

- **The names.** Red on the source before the repair: the new checks of `OP5` but one,
  legs (l), (m), (n), (o) and (s) of `OV38`, and leg (r) only through the part of it
  that reads the note of a load. Green there, and red only under a break: that one
  check of `OP5` (a kept name whose file state is on record) and leg (p), both under
  the review's break `x1` (the numbering per window put back, finding N2-4); leg (q), both
  its checks, under the review's break `x5` (the file name alone compared, N2-5); leg
  (r) under `x2` (the session asked of the result in view). The repairer's own breaks
  each turn a row red. One thing moved: legs (a) and (b) of `OV38`, rows of the first
  repair, no longer turn red under `x2` and under `x3` (a digital result that needs
  the disk), because the note of the read answers there now; `OP5` and leg (r) hold
  those two breaks.
- **The picked file.** On the source before the repair the repairer reports red checks
  in both suites. Green there, and red only under a break: in `OV36` the session that
  plots an operating point only (the review's break `y5`: the analysis taken from the
  session), the session whose results are older than its netlist (`y9`: asking whether
  a results file exists), the kept digital waveform and the two controls with Last run
  selected again; in `OP6` the plot button with no viewer up; in `RK27` the finished
  run's plot; in `RK28` the read that puts the waveforms back, and the control. The
  review's break `K10` (the release made under Append alone, finding V2-5) turns the
  New SubWin and New Win legs of `RK28` red. Each break the repairer made of the
  change turns a row red.
- **The history.** On the source before the repair the new rows are red but two, which
  are red only under a break: in `OV34` (w) the row for a new run, under
  `rw_no_digital_forget`, and in (y) the row for a load with no new run, under
  `g1_no_shows_guard`. The two breaks the review made of the release's test (finding
  H2-4, either half of it taken out) no longer apply, because that line is gone;
  `h1_first_by_name` and `h2_here_by_name` take their place, and each turns rows red.
  The repairer's other breaks each turn a row red.
- **The driver's repair.** No break is reported. The repairer of the history had
  proven the cure in memory before the driver built it, and row `OV34` (z) carries the
  plain directory as its control.

## The check of the third round (2026-11-27)

Every round of repairs so far had brought faults of its own, so the third round was
checked before the gate. One verifier per package ran the second review's probes again
on the merged round and hunted in its diff, a fourth walked the user's sequences across
the three packages, and a sceptic ran every probe again: on the round, on the tree
before it and on the commit before the build (`b047b77b3`).

The outcome, as the dated history of this one check: the sceptic confirmed the findings
listed below, called H3-1 and X3-1 duplicates of N3-1, X3-2 of H3-2, X3-3 of P3-1 and
X3-4 of H3-3, and refuted P3-6. Of the confirmed ones, N3-1 came about where two repairs
of the round meet, H3-3 and X3-5 were faults the round had brought, P3-3 was a row that
held less than it said, and the others were siblings the round had not reached. One was
rated must-fix (P3-2).

The driver repaired eight of them directly, the smallest change for each, and left four
written down ("Left" below). The decisions that change what the user sees are choices
57 to 60, none of them ruled (Open 9), and each sentence of this file that the repairs
made untrue carries a dated sentence in place.

### What was repaired

Each finding says what the user saw, and what happens now.

- **P3-2 (must-fix). A saved result of another analysis selected, then a Direct Plot.**
  With a saved AC result selected in a session that plots its transient, Ctrl-4 on a
  net drew a strip in hertz beside the waveform left on the transient, which stood as a
  sliver at the edge of a window a million wide, and the CIW said nothing. A Plot
  Difference in the same state moved the waveform and said so. The fault is older than
  the whole work (the same picture on `b047b77b3`) and sits in the path the work
  changed: the plot read the saved file "as tran", found nothing, and drew the net from
  the AC data the dialog had left in view. Now a Direct Plot with no pick in force
  reads a result that does not hold the session's analysis as the analysis of the row
  Results > Select noted: the waveforms left on the earlier run follow (choice 17 as
  ruled) and the line of choice 50 says so. `ase::ui::dp_finish`. Choice 57.
- **N3-1. After Setup > Run Directory, a Direct Plot named the session's earlier run
  as a file.** Run 1, the run directory changed, run 2 with Auto Plot off, then Ctrl-4
  or a Plot Difference: the waveforms left behind read `v(b)@tb_ase` and "stay on the
  file tb_ase", where the same steps with the run plotted under Replace gave
  `v(b)@01:02` (choice 48). Two repairs of the third round met here. The history's
  loop in `wviewer::result_rewritten` forgot the file state of every loaded result that
  the last load had noted as the session's own, the old directory's among them; the
  note the names repair reads stands only while that state is on record, so the keep
  asked the session of the day, which writes elsewhere. Now the loop asks which files
  the session writes today (`wviewer::own_today`): those are the ones the run wrote
  again. No new choice: it is choice 48 at two more doors.
- **P3-1. A finished run of another analysis under Replace said nothing.** Under the
  default destination the waveforms an earlier Direct Plot had left on a run went to
  the new analysis without a word, while the same run under Append, New SubWin and New
  Win said the line of choice 50. Under Replace the release is made by the keep itself
  (`wviewer::hold_manual`, its arm for another analysis), which noted nothing. It
  notes the number now, and the line is said under every destination; under Replace it
  counts the waveforms that stay on screen, and is not said when one of the kept
  waveforms is of the analysis read ("The review of the driver's repairs"). Choice 58.
- **P3-5 and P3-3. The line left out the versions it took out, and no row held its
  number.** A waveform with versions left on two earlier runs became one trace when a
  read of another analysis moved them: the line said "1 trace ... shows it again" and
  nothing of the version that left the screen, where Ctrl-R in the same state says
  both. And with the number of kept traces put in place of the number that stay, both
  suites stayed green. Now the note carries both numbers (`wviewer::held_stay`,
  `wviewer::kept_followed`) and the line ends `; 1 later version of a waveform was
  taken out.` when one went. Choice 58.
- **H3-3. After `u` and a finished run, the run before stayed loaded with nothing to
  name it.** A net plotted by hand and taken out with `u`, then a run finishing under
  Replace: the Signal Browser listed the earlier run beside the result, and it stayed
  loaded until the next load. The third round's keep for the history counted the steps
  of the redo side too, and the plot's own undo point throws that side away. Now the
  keep of a finished run's plot does not count the redo side of the tab shown when the
  plot will take that point (`wviewer::hist_stacks_of`, `wviewer::hist_vecs_in`). A Direct Plot and Alt-Shift-P
  in that state keep the earlier run for the waveforms on screen, which name it
  (probed for this record; no row). Choice 60.
- **X3-5. "The viewer shows what it showed" after the press had taken rows out.** The
  plot button pressed with no row ticked, on a results file that does not hold the
  analysis the session plots: under Replace that press takes ASE-L's rows out, as it
  always did, and the third round's new sentence then said the viewer showed what it
  had shown. The sentence leaves those words out when the press took rows out
  (`ase::ui::lbl_plot_picked_unread`, `ase::ui::plot_outputs`). Choice 59.
- **P3-4. "Select Last run" where there is none.** In a session that never ran, with a
  file picked by path, the refusal of a net the file lacks named a cure the dialog then
  refused, and the click on a device pin had lost the advice that does work there. Now
  the clause ends after the file's name when the session has no results file of its
  own on disk, and the device-pin sentence ends `— pick it under Outputs > To Be Saved
  > Select On Design and run` (`ase::ui::lbl_plot_picked_from`,
  `ase::ui::plot_lastrun_there`, `ase::ui::sod_terminal_pick`). Choice 59.
- **X3-6. In a run directory with a space the Signal Browser named a kept saved result
  by the session's file.** The legend read `v(n1)@golden` and the database header
  `tb_ase.raw of 01:02:10`. `wviewer::db_label` asked for the saved result by the kept
  NAME, which spells the space as `_`; it says the name the copy was kept under now
  (the kept record's, as the legend does), and else asks by the record's real path. The
  cause is finding H2-2's, in one more place, and older than the work. No choice.

### The review of the driver's repairs

The eight repairs were reviewed in their turn, by one reviewer who read their diff and
attacked each changed place with probes on the repaired tree and on the tree before it.
Eight findings, each proven; six were cured the same hour with the cure the reviewer had
tried in memory, and each cure was run against the reviewer's own probe.

- **R4-1 (must-fix). Two rows of `OV30` were red on the display arm.** Their fixture
  selects the last run as a transient, writes the results file again by hand with an AC
  analysis alone and sets the session to AC, with no launch in between; a Direct Plot
  then followed the row the dialog had noted and read the AC file "as tran". Cured by
  R4-2's change, with the rows as they were.
- **R4-2. A Direct Plot trusted the noted row after the file stopped holding its
  analysis.** With the results file written again as AC alone by something that is not
  this session's run (a second session of the cell on the same file), the net was drawn
  from the transient copy in memory under a plain name, without a word; and with a file
  inside a saved result's folder picked by path, the saved result's own file was read
  "as ac" and the picture of P3-2 came back. Now the row's analysis is followed only
  where the file about to be read holds it and does not hold the analysis the session
  plots (`calc::raw_analyses`). Choice 57 as it now stands.
- **R4-3 (must-fix). The new line gave a false reason.** Transient waveforms left on
  run 1, a saved AC result selected, then a transient run 2 finishing under Replace:
  the CIW said "the result read is of another analysis", and it is not. The arm of
  `wviewer::hold_manual` asks the data in view, not the kept waveforms. The move itself
  is older than the work and stays ("Known, and left"); the line is now said only when
  no kept waveform is of the analysis read, which is the test the other destinations
  make (`wviewer::kept_follow`).
- **R4-4. The line under Replace counted ASE-L's own kept rows**, which Replace then
  takes out: "2 traces ... show it again" with neither on screen. Now the count leaves
  out ASE-L's own traces of the target subwindow, and nothing is said when no other
  kept waveform follows.
- **R4-5. The redo side was left out also when the run's plot takes no undo point.** An
  empty viewer, a Direct Plot, `u`, then a run finishing under Replace that draws a
  row: no trace of ASE-L's was on screen, so the plot took no point, the step survived,
  and `U` brought the net back on the new run under a plain name. Now the redo side is
  left out only when the target subwindow holds a trace of ASE-L's, which is when the
  plot takes its point (`wviewer::owned_clear`'s own test); otherwise the run before is
  kept for the step and `U` brings the net back on the run it showed.
- **R4-6. A true clause was lost.** "The viewer shows what it showed" was left out
  whenever no row was ticked, also under Append, New SubWin and New Win and under
  Replace with only a net made by hand on screen, where nothing is taken out. Now it is
  left out only when the press took a trace of ASE-L's out.
- **R4-7. The database label and the legend still parted when the saved result's
  folder was gone from the disk** (older than the repairs). The label says the name the
  copy was kept under, as the legend does.
- **R4-8 (declare). New, and not ruled:** with a row noted of a result that holds two
  analyses, a Direct Plot followed the row while a Plot Difference follows the word of
  its key, so the two switched the viewer by turns. Since R4-2's cure a Direct Plot
  reads the session's analysis at such a result, as a Plot Difference does, and only
  the plot button reads the row's (choice 13). And a session that enables an operating
  point alone, with a saved transient selected that holds no operating point, now gets
  its Direct Plot where it was told that op results have no sweep. Both are in choice
  57.

No further review was made of these six cures: each is the reviewer's own, was run
against the probe that showed the fault, and is held by a row.

### Rows

`tests/headless/test_wave_overlay_latest_1780.tcl` (bands `OP` and `OV`) and
`tests/headless/test_ase_replace_keeps_1765.tcl` (bands `RK`). How many checks each arm
runs is each suite's own `RESULT:` line. Each row was seen red by its writer on the tree
before the repair it holds, unless it is called a control.

| finding | rows |
|---|---|
| P3-2 | `OV36`: a saved AC result selected, then a Direct Plot; `u` and the same plot again; the control with a saved result of the same analysis |
| N3-1 | `OV38` (o): the run directory changed, then a Direct Plot and a difference of two nets on a mixed-signal bench, with `u` and the next run's Direct Plot; `OP5`: `wviewer::own_today` beside `wviewer::own_result` |
| P3-1 | `RK28` (b3): a finished AC run under Replace says the line once, then `u`, `U` and the next run; `RK30`: the keep of a finished run's plot forgets a standing note, the load's own keep does not |
| P3-5, P3-3 | `RK28` (g): versions left on two runs, then an AC read by a Direct Plot, by a finished run under Replace and by one under Append; `RK30` and `OP6`: `wviewer::held_stay`, `wviewer::kept_followed`, `ase::ui::plot_follow_text`, `ase::ui::plot_follow_say` |
| H3-3 | `OV34` (y): a net plotted by hand and taken out with `u`, then a finished run under Replace; `U`, `u`, and a net deleted before the next run, which still comes back on its run; `OP10`: `wviewer::hist_stacks_of`, `wviewer::hist_vecs_in` |
| X3-5 | `RK27`: the plot button with the row ticked and with none, on the session's own file and on a picked one; `RK29` and `OP6`: the sentence; `OV36`: the plot button with no row ticked |
| P3-4 | `RK31`: a session that never ran, a Direct Plot and a difference of a net the picked file lacks; `RK32`: the clause, `ase::ui::plot_lastrun_there` against the dialog's Last run row, the click on a device pin; `OV36`: the same refusals and the click |
| X3-6 | `OV34` (z): the label of a database kept on a saved result, in a plain directory and in one with a space |
| R4-1, R4-2, R4-8 | `OV30`, its two last rows as they were: a row left standing over a file written again with AC alone; `OV36`: the last run's AC row selected at a result that holds the transient too, where a Direct Plot stays on the transient, and a file of another analysis inside a saved result's folder picked by path, where the saved result's own file is read as the transient |
| R4-3 | `OV36`: transient waveforms left on a run, a saved AC result selected, then a transient run finishing under Replace: no line speaks of another analysis (the move itself is older) |
| R4-4 | `RK28` (b4): ASE-L's rows alone kept, unticked, then an AC run under Replace: nothing said; `RK28` (h): a net made by hand and row A, each with a later version, then an AC run under Replace: one trace and one version are named |
| R4-5 | `OV34` (y): an empty viewer, a Direct Plot, `u`, then a run whose plot under Replace takes no undo point: `U` brings the net back on the run it showed |
| R4-6 | `RK27` (c): the plot button with no row ticked under Append, New SubWin and New Win, under Replace with only a net made by hand on screen, and under Append with a file picked by path: the clause stays |
| R4-7 | `OV34` (z): the saved result's folder removed from the disk: the legend and the database label both say its name |

Four rows written for the eight repairs were changed after the review of those repairs,
because the cures changed what they hold: the two rows of `RK28` (b3) count one trace
where they counted two, leg (g) of `RK28` says nothing under Replace, and the last leg of
`OV36` stays on the transient. The rows of the review's cures were written after them,
by a third writer, each seen red on the repairs before the cures.

### Breaks

As the two row writers reported on 2026-11-27; none was run again for this record.
Each break the writers made of a repair turns at least one of its rows red. Two things
no row holds: with the redo side left out for a keep of every kind, not only for a
finished run's, the 1780 suite stays green; and of the two places where
`wviewer::hold_manual` reads the history's stacks, either one put back alone is green,
both together are red.

### What was run

By the driver, on 2026-11-27, beside the rows:

- Each verifier's probe of each repaired finding, again on the repairs, and the
  reviewer's probes again on the cures: each shows the picture its finding asked for.
- The walks the cross verifier wrote for the check (the user's sequences under every
  destination, with Auto Plot on and off, in a plain run directory and in one with a
  space), again on the repairs and compared line by line with their output on the third
  round. The lines that differ are the line a finished run says under Replace, one
  loaded copy fewer after `u` and a finished run, and the saved result's name in a
  directory with a space. Run once more on the cures and compared with the repairs:
  the count in the line under Replace, and one walk in which that line is no longer
  said (only ASE-L's own rows were kept).
- The sibling of H3-3 at the other doors (a net plotted by hand, `u`, a run with Auto
  Plot off, then a Direct Plot or Alt-Shift-P): the earlier run is kept for the
  waveforms on screen, which name it; nothing stays loaded unnamed.
- The suites of the neighbourhood on both arms. The full regression is the gate's.

### Left

N3-2, N3-3, N3-4 and H3-2 are in "Known, and left", each with what the user sees. The
driver had told the user that repairs would stop after this check unless it found
something serious; these four are corners, and no name in them is false of what is
drawn.

### Refuted

- **P3-6** (the note of how many waveforms followed is left behind when a Plot
  Difference cannot switch the viewer, and a later plot says the line wrongly). The
  probe made `wviewer::attach_raw` answer 0 in memory. A user cannot reach that: when
  the switch is refused the keep before it returns before any note is made, and when a
  note is made the read is not refused.

## The builder's choices (1 to 21 ruled by the user, 2026-11-27; 22 and up not ruled)

**Ruled.** The fifth was ruled on 2026-11-26. The others were ruled on 2026-11-27, on the
cards listed in "The user's answers" above. In short:

- **Confirmed as built**: 1 to 4, 6, 8 to 17, the first half of 18 (`u` right after a
  Direct Plot that left the waveforms takes out the picked net only), 19, 20 and 21.
- **Changed**: 7 (the plot button reads the file picked by path too: change H) and the
  second half of 18 (every Direct Plot is one undo step: change C).
- **Confirmed and then added to**, by the answers to the open questions and by the
  user's note on the time: 5 and 16 (a line in the CIW: A), 9 (hours and minutes, a file
  loaded by hand by its file name: B and G), 13 (the picked file joins what the plot
  button reads: H), 20 (the same pin at every door: E), 21 (a kept strip keeps its view at
  every finished run's plot, and the CIW says when a picked net has no data in the window:
  F and D).

Each of those carries a dated sentence below; the text before it stays as it was written.
The choices the builders made while they built the rulings are 22 to 36, at the end of
the list, and are not ruled (Open 9).

Since the review of the rulings (2026-11-27) the list goes on to 46. Choices 37 to 46
come from the repairs made after that review and are not ruled either; four of them are
decisions the driver took for the repairers (37, 39, 40 and 41). Where a repair changed
an earlier choice, that choice carries a dated sentence, and choice 36 is superseded.

Since the second review (2026-11-27) the list goes on to 56. Choices 47 to 56 come from
the third repair round and are not ruled either: each awaits the user's confirmation.
Where that round changed an earlier choice, the choice carries a dated sentence; the
first bullet of choice 43 is superseded by choice 47 for a name that ends in a time, and
choice 56 supersedes a bullet of "Known, and left".

Since the check of the third round (2026-11-27) the list goes on to 60. Choices 57 to 60
are the driver's, made with the eight repairs after that check, and are not ruled
either. Choice 58 closes what choice 50 said was not covered, and choice 60 narrows
choice 56.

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
   **Added by the user's answers of 2026-11-27**: the CIW says in one line how many
   waveforms stay on which run (card message-on-keep: change A), and the time in the
   names reads hours and minutes, `OUT@14:02`. The seconds of the answer quoted above
   (`OUT@14:02:11`) now show only where two kept runs on screen would read the same, or
   with `wviewer_legend_seconds` (change B).
6. **Results > Select keeps ASE-L's own rows too**, not only the traces made by hand, and
   a trace that had no data stays empty.
7. **A file picked by path in the dialog** is read by Ctrl-R and Alt-Shift-P until the
   next run; the plot button plots the session's own result, as it always did.
   **RULED by the user, 2026-11-27: the plot button reads the file picked by path too,
   until the next run** (card file-by-path; the builder had given no recommendation). The
   builder's choice was the sentence above. Built the same day: change H. What the
   builder decided on the way is in choices 31 to 33.
   Since the review of the rulings (2026-11-27): a Direct Plot and a Plot Difference
   read the picked file too, until the next run. That is choice 37 and is not ruled.
8. **The analysis the waveforms show decides how the result's file is read.** An AC plot
   beside a session that plots its transient gets the new run's AC analysis.
9. **The legend cue**: a saved result's name, the day for data of another day; the cursor
   read-out and the Delete dialog carry it too, for the traces a finished run keeps (issue
   1765) as well.
   Confirmed 2026-11-27, and changed by two further answers. The time is hours and
   minutes, with seconds only where two kept data sets on screen would read the same or
   by the setting `wviewer_legend_seconds` (the user's note and answer quoted in "The
   user's answers": change B). A file loaded by hand says its file name, `v(out)@f12foo`
   (Open 4, ruled "File name": change G). What the builders decided on the way is in
   choices 23 to 25.
   Since the review of the rulings (2026-11-27) the right-button menu on a waveform is
   headed by the legend name too (finding N4), and what the repair of the names decided
   is in choice 43.
10. **A File menu entry was added**, which the request did not ask for.
11. **Refused while a run of the session is live**, on Ctrl-R's terms.
12. **After a select, a finished run under Append, New SubWin or New Win** leaves the
    kept traces on the data they show.
    Since the review of the rulings (2026-11-27), one exception: when that run is of
    another analysis than the data in view and no kept waveform is of the analysis it
    brings, the kept waveforms follow it, as choice 17 rules for the waveforms on screen
    (finding W5, choice 45). The case this choice was made for stands: waveforms kept by
    a select of a file of another analysis stay when a run of their own analysis
    finishes.
    Since the second review (2026-11-27) the CIW says in one line when that exception
    moved waveforms (`Auto Plot: the result read is of another analysis, so ...`;
    choice 50).
13. **One analysis for the three gestures.** Ctrl-R, like the key, reads the analysis the
    waveforms show when they are all of another one than the session plots, unless the
    dialog chose the row; the plot button reads a saved result or the last run as the row
    the dialog chose. (Before, Ctrl-R and the plot button always read the analysis the
    session plots.)
    Confirmed 2026-11-27. Since the ruling of choice 7 the plot button reads a file picked
    by path too, as the analysis of the row the dialog chose (change H).
    Since the review of the rulings (2026-11-27) a Direct Plot reads a picked file as
    the analysis of that row as well, and a Plot Difference as the analysis its key
    chose from that file (choice 37).
14. **A file typed into the viewer's Location bar is loaded into every waveform**, the
    ones a finished run had kept on an earlier run included (issue 1765 left those where
    they were at such a load).
15. **A saved result is the same data as the run it was saved from**, told by the file's
    name, time and size: a trace kept on that run gets no second curve of it.

The choices made when the fifth was built (2026-11-26; ruled 2026-11-27):

16. **The difference of two nets picked on the schematic keeps the waveforms too.**
    `ase::ui::pd_finish` reads the session's result through the same load as a Direct Plot
    (`wviewer::attach_raw`, then `wviewer::data_from_read ... hand`) and lands where a
    Direct Plot lands (`ase::ui::dp_dest`, always `append`), so it asks `wviewer::plot_keep` as `ase::ui::dp_finish` does: after
    another run the waveforms already in the viewer stay on what they show and only the
    difference is drawn from the new result, one undo step. The ruling named Direct Plot
    only; the other way, the difference would move every waveform with a single trace to the
    new result, as a Direct Plot did before the ruling.
    Confirmed 2026-11-27 ("Yes, same as Direct Plot"). Since that day's rulings the
    difference says the CIW line too, opening `Plot Difference:` (change A), and is one
    undo step whatever it kept (change C).
17. **Another analysis keeps nothing.** A Direct Plot or a difference that reads another
    analysis than the data in view is of (the session now runs AC, the waveforms show a
    transient) moves the waveforms to it as before the ruling (`wviewer::plot_keep_wanted`),
    for a transient kept beside an AC trace would put seconds and hertz on one X window:
    the rule of issue 1765's keep at a finished run, and of Alt-Shift-P, which refuses
    another analysis. The other way, they would stay on the transient, kept, beside nets of
    another analysis in the same window. Since the review (R7) this holds when the session
    names no analysis too: the analysis asked about is the one the read brings, the first in
    the file.
    Confirmed 2026-11-27 ("Yes, they move"). Since change E such a load also lets go of the
    copies of the earlier analysis that only the undo history names (choice 27).
    Since the review of the rulings (2026-11-27) the reach is wider. The waveforms an
    EARLIER plot had left on a run move too, where until then only the ones that
    followed the data in view did, and they do so at a finished run's plot under
    Append, New SubWin and New Win as well as at a Direct Plot and a difference
    (`wviewer::kept_follow`; finding W5). Where that stops is choice 45.
    Since the second review (2026-11-27): a Direct Plot and a difference that read a
    file picked by path of another analysis move them too, though that file is the
    data in view already, and one CIW line says whenever waveforms left on an earlier
    run moved this way (findings X2-1, P2-2 and V2-4; choice 50).
18. **The undo step is taken only by a plot that kept**, after the keep and before the nets
    land, so `u` takes the picked nets out and leaves the waveforms on what they show. A
    Direct Plot that keeps nothing takes no undo step, as before this issue (see Open 3). An
    undo point before the keep would bring back, at `u`, traces that name no database, and
    they would draw the new result. (So it was when the choice was made. Since choice 20
    pins the undo history such a point comes back kept all the same, and no row can tell
    the order: "Known, and left".)
    **RULED by the user, 2026-11-27: every Direct Plot is one undo step** (card
    undo-every-direct-plot: "`u` always takes out exactly the nets of the last Direct
    Plot, nothing more, also when that plot was the first thing done in the viewer. Plot
    Difference the same."). The first half of the builder's choice was confirmed on its
    own card (`u` right after a plot that left the waveforms takes out the picked net
    only); the second half, that a plot which keeps nothing takes no step, is replaced.
    Built the same day: change C. The point is `wviewer::plot_undo_open`'s, taken after
    the load and its settle, right before the nets land.

The choices made when the review of the fifth was fixed (2026-11-26; ruled 2026-11-27):

19. **A finished run, not the file, says the result is new** (R2). A run of the session that
    finished well after the viewer last read makes the results file a new result for a
    Direct Plot and a difference, whatever its time and size say. A load made by hand (the
    Location bar, Results > Select) is not timed, so after one the file state alone decides,
    as before (row `OV33`, a load by the Location bar). Only the two plots sent from the schematic ask;
    the other doors are as the ruling left them (Open 6). The other way would be a count of
    results that every door compares, which changes what every door calls the same data.
    Confirmed 2026-11-27 (card new-run-by-finish, "Leave the other two"): only Direct Plot
    and Plot Difference ask whether a run finished. Open 6 is closed by it.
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
    Confirmed 2026-11-27, and extended by the ruling on Open 5 ("Same rule everywhere"):
    the history is pinned after Alt-Shift-P and after Results > Select too, and a plot or
    a press that finds every waveform on screen kept already keeps the data in view for a
    step that holds a waveform (change E). A load keeps the copies a step names until
    Ctrl-R or `~` (choices 26 and 27).
    Since the review of the rulings (2026-11-27): a finished run's plot pins the
    history too (choice 42), and of the copies that only a step names a load keeps
    those of the two newest runs (choice 41).
    Since the second review (2026-11-27): a finished run's plot also keeps the data in
    view for a step that holds a waveform deleted before the run (choice 56), and the
    two runs a load keeps for the history alone are the two kept last (choice 55).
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
    Confirmed 2026-11-27 ("Yes"; not taken: the full X range for the new strip). Two
    further rulings touch it. A strip a finished run's plot keeps holds its whole view too
    (Open 7, "Keep the view there too": change F, which the builder made reach every load
    of new data, choice 22). And where the new run's sweep does not reach the window, the
    strip is still drawn empty but the CIW names the net and the key that fits (card
    empty-strip-shorter-rerun, "Leave it, but say so": change D).
    Since the review of the rulings (2026-11-27): the strip a finished run adds beside
    kept strips joins their window as a Direct Plot's does (finding V3); the "whole
    view" a kept strip keeps is its Y and an X somebody zoomed (choice 39); and the CIW
    line is said at a finished run's plot and by Alt-Shift-P too (choice 40).

The choices made when the rulings of 2026-11-27 were built (2026-11-27, **not ruled**; the
letter is the change each belongs to):

22. **F reaches every load of new data, not only a finished run's plot.** The ruling says
    "at every finished run's plot". As built, a strip whose every waveform stays keeps its
    X and Y also at Alt-Shift-P (a strip that gets no version) and at a Direct Plot that
    finds every waveform left on an earlier run already. Ctrl-R and `~` still fit. The
    other way, Alt-Shift-P would fit such a strip's Y again over its zoomed X, as a
    finished run's plot did before the ruling. Rows `OV32` (a) and (e).
    Since the review of the rulings (2026-11-27): what is kept at each of those loads
    is the strip's Y, and its X when somebody zoomed it; an X nobody moved follows the
    fit of its subwindow (choice 39).
23. **G: two kept states of one file loaded by hand add their time to the file name**
    when both have a trace on screen: `v(b)@f12foo_01:02` and `v(b)@f12foo_01:03`, with
    the seconds when they are of one minute. The ruling accepts that two files of one
    name read the same; two states of the same file would then be told apart by nothing.
    And a viewer window with no ASE-L session names every kept file by its file name: it
    has no results file of its own. Rows `OP5`, `OV35`.
    Since the review of the rulings (2026-11-27): one kept state adds its time also
    when the result in view is that same file as it was written later (finding N2), and
    the two states must be of the same file, by its path. Two files of one name in two
    directories are no longer taken for two states of one file, so they never add a
    time and read the same, as the ruling says. Choice 43; rows `OP5`, `OV38`.
24. **B: where a database is named, its label keeps the seconds**: the Signal Browser's
    headers read `<file> of 14:02:11` for a kept copy (`wviewer::held_label` through
    `wviewer::db_label`). The ruling speaks of the names in the legend; a list of every
    loaded database has to tell two kept copies of one file apart whatever is on screen.
    The other way, hours and minutes there too. (The loaded list of Results > Select
    shares the label but has no row for a kept copy: finding R4 above.) Row `RK19` of
    `test_ase_replace_keeps_1765`.
    Since the review of the rulings (2026-11-27): for the session's own digital result
    the time in that label is the time of its run's results file, the one its
    waveforms' names end in (`wviewer::run_when`; choice 43).
25. **B: two limits of "would read the same", left as built.** A run whose analog and
    digital results were written in different seconds of one minute shows the seconds on
    the waveforms of both when both are kept and on screen. And a kept digital result of
    the session's own run reads by its file name while a saved result is in view.
    Since the review of the rulings (2026-11-27) both limits are gone. One run reads as
    one run: its results file and its digital result are never taken for two runs of a
    minute, and both are named by the time of the results file (findings N3 and R2).
    And whether a digital result is the session's own is asked of the session's own
    state, never of the saved result in view (`ase::live_writes`). What is left in
    their place is in choice 43.
    Since the second review (2026-11-27) "never taken for two runs of a minute" no
    longer holds as a rule of the names. One run reads as one run because a keep
    records its results file and its digital result under ONE time, the time of the
    results file the digital result was read with (choice 49); two kept records of two
    times in one minute are two runs and show their seconds, whichever files they are
    (choice 47). Where a keep cannot find that time, the digital result keeps its own
    file's time and can show seconds beside its analog half (choice 49). And whether a
    result is the session's own is noted when it is read (choice 48).
26. **E: a load keeps in memory the copies a step of the undo history names**, until
    Ctrl-R or `~`, so that `u` finds the run its waveform showed. It is what the ruling
    costs: one more result held for as long as a step names it, also after its waveform
    was deleted from the screen. The Signal Browser lists such a copy. The other way is
    the hole the ruling closes.
    Since the review of the rulings (2026-11-27) that cost has a bound: of the copies
    that only a step names, a load keeps those of the two newest runs (finding W6,
    choice 41). A copy a waveform on screen names is kept as before.
27. **E: a load of another analysis lets those copies go** (`wviewer::hist_keep`). A
    finished AC run does not keep the transient copy that only an undo step names, so
    that step comes back on the result in view, as before the ruling: brought back kept,
    it would put seconds and hertz on one X window, which choice 17 rules out for the
    waveforms on screen (row `RK15` of `test_ase_replace_keeps_1765` turned red with the
    copy kept). A copy of a database a trace named itself (a digital database, a file
    loaded beside the result) stays. Rows `OP10`, `OV30`.
28. **A: what the line counts.** Waveforms, as Alt-Shift-P counts them, whose every
    version is left on an earlier result, over every tab of the viewer, since the two
    keys the line names act on every tab. A waveform with two versions left on two runs
    counts once and both runs are named; one that has a version on the result in view is
    not counted. The other way would count traces, or the tab shown alone. Rows `OP11`,
    `OV37`.
    Since the review of the rulings (2026-11-27): a waveform kept on a copy of the very
    result the plot just read is let go before the count and is not counted (choice 38).
29. **A: when the line is said.** Whenever the plot read a new result and a waveform is
    left on an earlier one, also when this plot had nothing to keep because an earlier
    plot left every waveform there already. For that `wviewer::plot_keep` answers 1
    whenever a new result is read (it answered 0 after `u` and one more edit, and that
    Direct Plot said nothing). It is said by a plot with nothing picked too. The other
    way, only a plot that itself kept a waveform would say it. Row `OV37`.
    Since the review of the rulings (2026-11-27): its second sentence, with the two
    keys, is left out when the keys would read another result than the plot read
    (choice 38).
30. **D: which nets the line judges.** The traces the plot added to the tab shown, told
    by the traces themselves (a legend name also matched an older trace of the same net).
    Not judged: a trace drawn from another database (a file loaded beside the result, a
    digital database) and a trace with an X column of its own. A result of several
    datasets is judged by the span of them all. Rows `OP11`, `OV37`.
    Since the review of the rulings (2026-11-27) that is the rule for a Direct Plot and
    a Plot Difference. A finished run's plot and Alt-Shift-P say the line too, and
    judge other traces: choice 40.
31. **H: the plot button plots the picked file whatever the session's own run did**: also
    when that run failed or there is none. The Values stay the own run's, and the CIW line
    says whose they are. Before the ruling `~` after a failed run said the run failed and
    plotted nothing, and with a picked file it would then never plot it. The other way, a
    failed own run still stops the plot. Rows `OP6`, `OV36`.
    Since the review of the rulings (2026-11-27): when the session has no results of
    its own the line no longer speaks of a last run; it says there are no Values and
    why (finding S5). The sentences as they are now are in choice 44.
32. **H: a picked file that is gone** is said in one line, and `~` then does what it does
    with no pick. The sentence says "the last run is plotted" only when there is one to
    plot: when the session's own run failed or is missing, `~` plots nothing and the line
    ends at the cure. And "plotted from" is said only when the viewer's last read was the
    picked file: with no row ticked and no viewer up, nothing was plotted. Rows `OP6`,
    `OV36`.
    Since the review of the rulings (2026-11-27) both clauses are said by one test,
    made after the plot: the viewer read a result for this press and has a waveform on
    screen (`ase::ui::plot_read_since`). With no row ticked and the viewer closed "the
    last run is plotted" was still said (finding S4). And a picked file that is on disk
    but gave the viewer nothing to read has a sentence of its own (finding S6). Choice
    44.
33. **H: a Direct Plot after `~` from a picked file reads the session's own run**, as
    before (the builder measured it and left it). The waveforms `~` drew stay on the
    picked file, kept there as after any Direct Plot that reads another result. The
    ruling names the plot button; the other way, a Direct Plot would read the picked file
    too. No row.
    **Superseded by the review of the rulings (2026-11-27).** The other way was taken:
    a Direct Plot and a Plot Difference read the picked file while it is in force
    (findings S1, R1 and S3). It is a decision the user has not ruled: choice 37. Rows
    `OP6`, `OV36`.
34. **I: undo and redo only.** `f`, a strip move and the viewer's own wheel zoom store the
    axes as numbers too, so a later load does not fit those strips either. Left, and
    asked in issue 1781 (its Open 1).
    Since the review of the rulings (2026-11-27) the list in that question is longer:
    a delete, a split and the delete of the empty strips (finding R3), and a strip in a
    tab that is not shown (findings V4 and W9).
35. **I: a zoom made between `u` and `U` goes at `U`**, as before the fix (row `RY9` of
    `test_wave_undo_view_1781`).
36. **E: the history is pinned where a gesture of the user keeps, not where a finished
    run's plot does.** Not on the builders' lists: found when this record was written.
    The pin has three callers (`wviewer::plot_keep` for a Direct Plot and a difference,
    `wviewer::overlay_latest`, `wviewer::select_keep_post`), which is the reach of Open 5
    as it was asked. The two keeps a finished run's plot makes itself do not pin: the
    keep of the user's own traces under Replace (issue 1765, in `ase::ui::auto_plot`) and
    the keep of the versions at the load (`wviewer::attach_raw`). Measured with a probe on
    2026-11-27: a net plotted by hand from run 1, a new strip, a finished run under
    Replace (the net stays on run 1, its name ending in that run's time), then `u`
    twice: at the step before the new strip the net is back on run 2, under its plain
    name. The ruling says "whichever gesture left it there" and "Same rule everywhere";
    the other way, a finished run's plot pins the history too. No row.
    **Superseded by the review of the rulings (2026-11-27).** The review took this for
    a defect against the ruling (finding H3) and the other way was built: a finished
    run's plot pins the history. How it pins is choice 42. Rows `OV34` (p) and (q).

### The choices made by the repairs after the review of the rulings (2026-11-27, **not ruled**)

They follow on from 36. The first words of each say which change of the rulings it
belongs to. Four are decisions the driver took before the repairers built them, because
the rulings do not say: 37, 39, 40 and 41. The others are what the repairers decided on
the way.

37. **H: under a file picked by path, a Direct Plot and a Plot Difference read that
    file too, until the next run.** The ruling names the plot button. As first built,
    the button, Ctrl-R and Alt-Shift-P read the picked file and the two plots sent from
    the schematic read the session's own run, so the net just picked came from one
    result and the keys the CIW named brought another, and a session that never ran was
    told to run first while the button plotted (findings S1, R1, S3). Now every gesture
    that plots follows one rule while the pick is in force, that is while the file is
    still the session's selection and is on disk: Ctrl-4 draws the picked nets from
    that file, as the analysis of the row the dialog chose, and Alt-Shift-D arms on
    that file and takes its analysis from it. No digital database of the session's run
    is read beside it. The next run ends the pick, and a picked file that is gone is
    no pick, for all of them alike. The other way, the two plots read the session's own
    run as before and the CIW line is worded for that state. `ase::ui::plot_picked_as`
    (asked by `ase::ui::dp_finish`), `ase::ui::pd_finish`, `ase::ui::plot_difference`.
    Rows `OP6`, `OV36`.
    Since the second review (2026-11-27), what follows from this choice is said where
    it was silent: for a net the session's run holds and the picked file lacks, for the
    run's digital waveforms, for a picked file that gave nothing to read, and at the
    click on a device pin (choice 52). And a picked file of another analysis than the
    waveforms show moves the kept waveforms at these two plots (choice 50).
38. **A: the line names the two keys only when they would read what the plot read.**
    Its second sentence, "In the viewer, Alt-Shift-P draws the new run beside them and
    Ctrl-R moves them to it.", promises what two keys will do. Since choice 37 the keys
    and the plot read one file almost always. Where they still part (the dialog was
    given a file inside a saved result's folder that is not that result's own results
    file: the plots follow the saved result, the keys read the file) the line ends
    after what the waveforms stay on (`ase::ui::plot_keys_read`,
    `ase::ui::plot_stay_text`). Two things follow. Under a pick the line calls the
    picked file "the new run": it is the result the plot read, new to the viewer, and
    not a run of the session. And a waveform kept on a copy of the very result the plot
    just read is not left on an earlier run at all, so it goes back to its plain name
    before the line counts and is not counted (`ase::ui::plot_same_release`): the
    waveforms of a session's run, kept by a pick whose file was then deleted, when the
    next Direct Plot reads that run again. The other way, the line is said as before
    and can name a run "new" that the waveforms already show. Rows `OP6`, `OV36`.
    Since the second review (2026-11-27) that release runs after every load of a plot
    that read, whether or not the plot kept a waveform, an expression waveform let go
    is computed again (choice 51), and a digital waveform kept on a copy of the very
    digital result just read is let go too (choice 54). In a run directory with a
    space in its name the release let nothing go until then (choice 53).
39. **F: a strip whose waveforms all stay keeps its Y exactly and an X somebody zoomed
    exactly; an X nobody moved follows the fit of its subwindow.** The ruling's
    sentence is "keeps its X and Y exactly", and this departs from its letter for an X
    that nobody zoomed or panned. The reason is stacked strips. The strips of a
    subwindow are read against one time axis, and the engine fits X over all of them.
    When a run with a longer sweep arrives, the strips that follow it go to the new
    sweep; a kept strip held at the old one would stand beside them on another time
    axis, and a net picked next would join the shorter window. The card the user
    answered described a zoomed strip whose Y jumped, and that case is kept exactly.
    As built before the review a kept strip with nothing moved already followed the new
    sweep, and only a kept strip whose Y alone had been dragged stayed behind, so two
    kept strips of one subwindow were treated differently (findings V1, W1). The rule
    sits in `wviewer::view_entries`, which every rebuild that carries a view asks, so
    **it holds for any strip whose Y alone was dragged, kept or not**: such a strip
    keeps its Y and has its X fitted again, where it kept both before. On the same
    data that fit is the window it showed. An X that was fitted still counts as
    automatic afterwards, so the next load treats it the same. Ctrl-R and `~` fit as
    they did. The other way is the letter of the ruling: a kept strip never moves in X,
    and stacked strips can stand on two time axes. `wviewer::view_new_data`,
    `wviewer::view_mark_held`. Rows `RK23`, `RK24`, `RK29` of
    `test_ase_replace_keeps_1765`.
40. **D: the line for data outside the window is also said by a finished run's plot
    and by Alt-Shift-P.** The ruling's card was a net picked with Direct Plot. The same
    empty strip comes about at two more doors (findings V2, W4): a finished run whose
    sweep does not reach the window a kept strip holds, and Alt-Shift-P adding a
    version there. A finished run's plot now says `<names> has no data in the window
    shown, press f in the viewer to fit.` for every waveform of the tab shown that
    follows the run and lies outside the window its strip shows, its rows and any other
    waveform that moved to the run alike. Alt-Shift-P says it, after its own sentence,
    for the versions it added to the tab shown and for no waveform that was there
    before. A waveform left on an earlier run, one drawn from another database and one
    with an X column of its own are not judged, as in choice 30. **The plot button and
    Ctrl-R never say it**: they fit every automatic axis to the result. That silence
    also covers an X window stored as numbers (after `f`, issue 1781's question), which
    they do not fit. The other way, only the two plots sent from the schematic say it.
    `ase::ui::auto_plot`, `ase::ui::plot_unseen_say`, `wviewer::plot_unseen`,
    `wviewer::unseen_after`, `wviewer::unseen_text`. Rows `RK25` of
    `test_ase_replace_keeps_1765`, `OV32` (f) and (g).
41. **E: the undo history alone keeps the data of at most the two newest runs.**
    Choice 26 kept every result a step of the history names. Measured by the review,
    thirty rounds of "a run, a Direct Plot, the net deleted" left 27 whole results
    loaded with one waveform on screen, and nothing on screen says how many are held
    (finding W6). Now, of the kept copies that ONLY a step of the history names, a load
    keeps the two newest and lets the others go; a step whose copy went comes back on
    the result in view under its plain name when `u` reaches it, as every such step
    did before the ruling on Open 5, and no later keep pins it again. A copy a
    waveform on screen names, in any tab, is not counted and stays as long as that
    waveform does. How the bound counts: newest is the order in which the copies were
    kept; the copies of results that were in view count together, whichever file they
    were read from; the copies of a database a trace named itself (a run's digital
    result, a file loaded beside the result) count apart, two for each file and
    analysis, so the digital results of those two runs stay with them. The bound is
    the variable `hist_copies` of the viewer's namespace, beside the depth of the
    history; it is not an rc setting. The other way is choice 26 as it stood, or a
    larger bound. `wviewer::hist_keep`, `wviewer::hist_newest`, `wviewer::hist_let`,
    `wviewer::hist_after_load`, in `wviewer::attach_raw`. Rows `OP10`, `OV34` (r).
    Since the second review (2026-11-27): "newest is the order in which the copies
    were kept" was not what the code did for a file state kept a second time. It went
    by the number in the kept name, and such a state answers to the name it had, so
    the copy kept last could go first (finding H2-3). The sentence is true now: choice
    55. And a finished run's plot keeps for the history alone too, inside this bound
    (choice 56).
42. **E: a finished run's plot pins the history by the KIND of its keep.** Choice 36
    left a finished run's plot without a pin, and the review took that for a defect
    against "whichever gesture left it there" (finding H3). The two keeps a finished
    run's plot makes do not keep every trace, so the history is pinned as the model
    was: under Replace the traces made by hand and the versions of a waveform in a
    step are pinned to the run they showed, and ASE-L's own rows in a step follow the
    run, as they do on screen; under Append, New SubWin and New Win only the later
    versions of a waveform are pinned. The other way, pinning every trace of every
    step as a Direct Plot does, was built first and measured: an unrelated `u` then
    moved a row on screen to another run. `wviewer::hist_pin_kind`,
    `wviewer::hist_pin_last`, called by `ase::ui::auto_plot` and `wviewer::attach_raw`.
    Rows `OP10`, `OV34` (p) and (q).
    Since the second review (2026-11-27) the pin reaches a waveform that is no longer
    on screen at that plot: the keep is made for a step of the history alone too, by
    the same kinds (finding H2-1; choice 56).
43. **B, G: what tells two names apart, after the repair of the names.**
    - Two kept data sets are "of one minute" only when they are two kept copies of the
      SAME file, by its path. So two files of one name in two directories never add a
      time and read the same (the ruling: "Two files of one name in two directories
      would then read the same"). And two different runs of one minute, of which one is
      on screen by an analog waveform only and the other by a digital waveform only,
      read the same hours and minutes: their files differ.
    - A session's own digital result takes the time of its run's results file, in the
      legend name and in the Signal Browser's label, so one run reads as one run. With
      the session's attach of digital results turned off, or for a digital result that
      several code blocks write into one file, the file is not counted as the session's
      own and a waveform kept on it reads by its file name.
    - A file loaded by hand adds its time also when the result in view is that file as
      it was written later (`v(b)@f12foo_01:02` beside `v(b)`).
    - A kept name is numbered over every viewer window, so two sessions on one results
      file never name each other's runs.
    - Only `.raw` and `.vcd` are taken off a file name, in any case. Any other ending
      stays: `run.1` reads `@run.1`.
    - The right-button menu on a waveform is headed by the legend name.
    The other ways: seconds whenever two kept data sets of a window would read the
    same, whatever their files (as first built: then one mixed-signal run read as
    two); the bare file name beside the same file in view (as first built).
    `wviewer::held_tell`, `wviewer::held_in_view`, `wviewer::run_when`,
    `wviewer::own_result` over `ase::live_writes`, `wviewer::held_number`,
    `wviewer::file_end`, `wviewer::trace_menu_build`. Rows `OP5`, `OV38`.
    **The first bullet is superseded by the second review (2026-11-27) for a name that
    ends in a time.** Two kept runs of one minute show their seconds whichever files
    show them; "the SAME file, by its path" stands for a file loaded by hand only
    (findings N2-1 and N2-2; choice 47). In the second bullet, the time is that of the
    results file the digital result was read with (choice 49), and whether a file is
    the session's own is noted when it is read (choice 48).
44. **H: what is said of a picked file, and when.** Every sentence is said after the
    plot, of what the plot did; "plotted" means that the viewer read a result for this
    press and has a waveform on screen (`ase::ui::plot_read_since`, which reads the
    viewer's own record of its last read).
    - `ase: plotted from <file>, the file picked in Results > Select; the Values are
      the last run's` when the viewer read the picked file and the session has results
      of its own, or its last run failed (the Values then say so).
    - `ase: plotted from <file>, the file picked in Results > Select; there are no
      Values, because the session has no results of its own` when it has none: it never
      ran, or what it has is older than its netlist.
    - Either goes on `. The run's digital waveforms are not drawn from a picked file:
      select Last run in Results > Select and plot again to see them` when the
      session's run left digital results. Only the plot button says this. A Direct
      Plot, a Plot Difference and Ctrl-R under a pick unload the run's digital database
      as the button does and say nothing of it.
    - `ase: could not plot from <file>, the file picked in Results > Select: nothing
      was read as its <analysis> analysis; the viewer shows what it showed. Pick a
      result again in Results > Select.` when the file is on disk and the load read
      nothing. The rows are then left as they are.
    - `ase: <file>, picked in Results > Select, is no longer there; the last run is
      plotted. Pick a result again in Results > Select.` when the file is gone and the
      last run was plotted; without `; the last run is plotted` when nothing was.
    - A Plot Difference whose picked file no longer holds the analysis the key chose
      refuses, naming the file and what it holds now.
    - The dialog names the plot button for a file picked by path of another analysis
      than the session plots (`ase::ui::rsel_kept_how`, `ase::ui::lbl_rsel_plots_kept`).
    The other way for each is the sentence as first built (findings S4 to S7).
    `ase::ui::plot_outputs`, `ase::ui::lbl_plot_picked`, `ase::ui::lbl_plot_picked_gone`,
    `ase::ui::lbl_plot_picked_unread`. Rows `OP6`, `OV36`.
    Since the second review (2026-11-27) "Only the plot button says this" and "say
    nothing of it", in the third bullet, hold for Ctrl-R alone: a Direct Plot and a
    Plot Difference that read a picked file say the digital clause too. The fourth
    bullet's sentence is also said by a Direct Plot under a pick, which then plots
    nothing, and the plot button says its like of the session's own results file. The
    sentences this round added are in choice 52.
45. **Choice 17's reach: waveforms kept earlier follow a read of another analysis only
    when no kept waveform is of the analysis read.** Finding W5 had waveforms kept on
    a transient stay there when a Direct Plot, or a finished run under Append, read an
    AC result. They now follow the read, as choice 17 was ruled. Not so when one of the
    kept waveforms is of the analysis the read brings: that is the state after Results
    > Select of a file of another analysis, where a run of the waveforms' own analysis
    puts no second X unit in the window, and choice 12 has them stay. With waveforms
    kept on both analyses none moves. And a read that finds nothing (the session set to
    another analysis and not run yet) puts every waveform back on the run it was kept
    on, with its view. The other way, every kept waveform moves at any read of another
    analysis. `wviewer::kept_follow`, `wviewer::plot_other_type`,
    `wviewer::load_other_release`, `wviewer::hold_settle`. Row `RK28` of
    `test_ase_replace_keeps_1765`.
    Since the second review (2026-11-27) the same rule is asked by one more door, a
    plot that reads a file picked by path, and whenever it moves waveforms one CIW
    line says so (choice 50).
46. **E: Ctrl-R and the plot button make the steps of the history plain at once.**
    Their load lets every kept copy go. A step that named one used to stay pinned to a
    name that was gone until `u` reached it; now it is made plain right after that
    load. What the user sees is the same as before: such a step comes back on the
    result in view under its plain name. What changed is that the table of kept names
    no longer holds a record for every run that was ever kept. `wviewer::hist_after_load`,
    `wviewer::held_forget_gone`. Rows `OP10`, `OV34` (s).

### The choices made by the third repair round, after the second review (2026-11-27, **not ruled**)

They follow on from 46, and each awaits the user's confirmation (Open 9). The first
words of each say which change of the rulings it belongs to. The driver decided each of
them before the repairers built it, because the rulings do not say. Two were put down
for the user's card when the round was decided: 47 (the twin rule) and 50 (the line
when waveforms left on an earlier run follow a read, and that `u` does not undo it).

47. **B: a name that ends in a time gains its seconds beside ANY other kept run of that
    minute on screen; a name that ends in a file name only beside another state of the
    same file.** Choice 43 took two kept data sets for "of one minute" only when they
    were two kept copies of the same file. That made one mixed-signal run read as one
    run, and it took the seconds away from two different runs of one minute when one
    was on screen by an analog waveform and the other by a digital one: `v(b)@01:02`
    and `top.dq@01:02`, "the run of 01:02" for both (findings N2-1 and N2-2). The
    user's words are "for that unlikely case of two runs sharing same HH:MM, we will
    then display HH:MM:SS". Now the rule has two halves.
    - A waveform left on a run of the session: a twin is any other kept run of the
      window that has a trace on screen in any tab, reads the same hours and minutes,
      and was written at another time, whichever file shows it. `A@01:02:10`,
      `top.dq@01:02:10` and `v(b)@01:02:40` are two runs, and the CIW line names each
      once. One run is still one run, because its results file and its digital result
      are kept under one time (choice 49), and records of one time are no twins.
    - A waveform left on a file loaded by hand: only another kept state of that very
      file, by its path, or that file in view in another state, adds a time
      (`v(b)@f12foo_01:02`), as in choice 43. Two files of one name in two directories
      read the same, as the ruling says. A saved result's name is its own.

    What follows from the first half and is not ruled: two runs of one minute made in
    two run directories show their seconds too. The other way is the first bullet of
    choice 43 as it stood. `wviewer::held_tell`, `wviewer::held_shown`. Rows `OP5`,
    `OV38` (l), (m) and (q). Awaits the user's confirmation.
48. **B, G: whose result a file is, is noted when the file is READ, not asked when a
    waveform is kept.** A waveform left on the session's own run ends in that run's
    time, and one left on a file loaded by hand in the file's name (change G). Which
    of the two a file is was asked at the keep, of the path the session writes on that
    day. So after Setup > Run Directory between two runs the session's own earlier run
    was named as a file: `v(b)@<cell>_ase`, "stay on the file <cell>_ase" (finding
    N2-8). Now every load the plot button, a finished run's plot, a Direct Plot, a Plot
    Difference, Ctrl-R and Alt-Shift-P make notes, of each file it reads, whether that
    file was the session's own result on that day, and a keep reads the note:
    `v(b)@01:02`, "the run of 01:02". A note stands only while the database still holds
    the file state that load recorded. Where none stands (a file read by Results >
    Select or by the Location bar, or read again by hand since) the session is asked
    at the keep as before, by the path it writes, on disk or not. The other way is the
    question at the keep alone. `wviewer::read_note` (in `wviewer::attach_raw`),
    `wviewer::read_noted`, `wviewer::own_result`, `wviewer::held_rec`. Rows `OP5`,
    `OV38` (o) and (r). Awaits the user's confirmation.
49. **B: a digital result takes the time of the results file it was READ WITH.** Since
    the first repairs a session's own digital result is kept under the time of its
    run's results file, so that the analog and the digital waveforms of one run read
    the same. That time was found only while the results file was the data in view at
    the keep. With a picked file or a saved result in view (the analog waveforms left
    behind by Results > Select, the digital one by the next run's plot) the digital
    result took its own file's time: `v(b)@01:02` and `top.dq@01:03` for a run written
    across a minute (finding N2-3). Now the time is that of the results file the
    digital result was read with, as that load noted it (choice 48): `top.dq@01:02`,
    and the CIW names that run once. The Signal Browser's label of such a kept copy
    carries the same time. Two things follow and are not ruled. A digital waveform
    says the run its digital result was read with also when the results file was read
    again by hand after a later run; it said the later run. And a session's own
    digital result of which no load noted anything, kept with no results file of the
    session in the window, keeps its own file's time, and then shows seconds beside
    its analog half. The other way is the time of the results file in view at the
    keep. `wviewer::run_when` (asked by `wviewer::hold_manual`), `wviewer::read_noted`.
    Rows `OP5`, `OV38` (n) and (s). Awaits the user's confirmation.
50. **Choice 17 under a pick: a Direct Plot or a Plot Difference that reads a picked
    file of another analysis lets the kept waveforms follow; one CIW line says so; and
    `u` does not bring them back.** Choice 45 lets waveforms left on an earlier run
    follow when a plot's read brings another analysis than the data in view. After
    Results > Select of a file by path that file IS the data in view already, so a plot
    that read it (choice 37) asked nothing, and an AC net landed beside waveforms left
    on the transient, seconds and hertz in one window (findings X2-1 and P2-2). Now
    such a plot asks too: when the data in view is the result as it stands and no
    waveform on screen shows the analysis the read brings, the kept waveforms follow,
    by choice 45's own rule (not when one of them is of that analysis; a read that
    finds nothing puts them back). A picked file of the analysis the waveforms show
    moves nothing, and a digital waveform left on an earlier run is not a waveform of
    another analysis: it stays.
    And wherever waveforms are let go this way, one line says so in the CIW, in the
    words Ctrl-R has for the same release (finding V2-4): `Direct Plot: the result read
    is of another analysis, so 2 traces kept on an earlier run show it again.` (one:
    `1 trace kept on an earlier run shows it again`; a difference opens `Plot
    Difference:`; a finished run's plot under Append, New SubWin and New Win opens
    `Auto Plot:`). It is said once, and not when the read found nothing.
    **`u` after such a plot takes out the nets the plot added and nothing more** (the
    ruling on Open 3), so it does not put the waveforms back on the run they were left
    on, and the copy of that run is unloaded: no later `u` reaches it. That is to be
    confirmed with the line. Not covered: a finished run of another analysis under
    Replace lets kept waveforms go by another path and says no line ("Known, and
    left"). (Since the check of the third round, 2026-11-27, it says the line too:
    choice 58.) The other ways: no line; or `u` brings the waveforms back to their run.
    `wviewer::plot_keep` (which asks `wviewer::shown_types`), `wviewer::kept_follow`,
    `wviewer::kept_followed`, `ase::ui::plot_follow_text`, `ase::ui::plot_follow_say`,
    said by `ase::ui::dp_finish`, `ase::ui::pd_finish` and `ase::ui::auto_plot`. Rows
    `RK28` and `RK30` of `test_ase_replace_keeps_1765`; `OV36`. Awaits the user's
    confirmation.
51. **A: a waveform kept on a copy of the result in view is let go after EVERY load of
    a plot that read, and an expression waveform let go is computed again.** Choice 38
    let such a waveform go only when the plot itself had kept a waveform. A file picked
    by path, Alt-Shift-P and a Direct Plot with no new run then left the version that
    shows the picked file renamed `A@f12foo`, on a second copy of the file, beside the
    net just drawn from that file (finding N2-7). Now the release runs after every
    load of a Direct Plot or a Plot Difference that read: the version keeps its plain
    name and the file is loaded once. And a difference of two nets that is let go, by
    a plot or by Results > Select going back to the result the waveforms show, is
    computed again in the data in view; it stood empty until the next `u`, plot or
    Ctrl-R (finding P2-1; the dialog's half is older than the build of the rulings).
    The other way is choice 38 as it stood. `ase::ui::plot_same_release`,
    `ase::ui::dp_finish`, `ase::ui::pd_finish`, `ase::ui::rsel_commit`,
    `wviewer::expr_remake`. Rows `OV36`. Awaits the user's confirmation.
52. **H: what is said under a pick, by the plots sent from the schematic and at the
    click on a device pin.** Choice 37 has a Direct Plot and a Plot Difference read
    the picked file, and four things that follow from it were silent or misleading.
    - **The run's digital waveforms.** A Direct Plot or a Plot Difference that read a
      picked file says, once, when the session's run left digital results: `ase: Direct
      Plot read <file>, the file picked in Results > Select. The run's digital
      waveforms are not drawn from a picked file: select Last run in Results > Select
      and plot again to see them` (finding P2-4). Ctrl-R under a pick still says
      nothing of it.
    - **A file on disk that gave nothing to read.** Under a pick, a Direct Plot on a
      picked file that was written again without the analysis it was picked as plots
      nothing, takes no undo step, and says the plot button's sentence, `ase: could
      not plot from <file>, the file picked in Results > Select: nothing was read as
      its <analysis> analysis; the viewer shows what it showed. Pick a result again in
      Results > Select.` (finding P2-6). And the plot button says the like of the
      session's own results file when that gave nothing to read: `ase: could not plot
      from <file>: nothing was read as its <analysis> analysis; the viewer shows what
      it showed. Run the simulation again, or pick a result in Results > Select.` It
      then leaves ASE-L's rows as they are, puts no row in the viewer and takes no
      undo step, where it redrew the row from the copy in memory (finding V2-3). A
      finished run's plot goes on as it did, and so does a Direct Plot on the
      session's own file with no pick ("Known, and left").
    - **A net the picked file lacks.** The refusal goes on `; it was read from <file>,
      the file picked in Results > Select: select Last run in Results > Select to plot
      from the session's run` (finding P2-7). The clause is added to every net a
      Direct Plot refuses under a pick, and to a difference the Calculator's plot
      refuses, whatever the reason.
    - **The click on a device pin.** In Direct Plot the click asks the file the plot
      will read whether it holds the pin's current. A current the picked file holds is
      queued, where it was refused with "run again"; one it lacks is refused with
      `ase: terminal current '<name>' is not in <file>, the file picked in Results >
      Select: select Last run in Results > Select to plot from the session's run`,
      where it was queued and failed at the plot (finding P2-3).

    Every wording here is the repairer's. The other way for each is the silence, or
    the sentence, as it was. `ase::ui::plot_picked_digital_say`,
    `ase::ui::lbl_plot_picked_digital`, `ase::ui::lbl_plot_picked_unread`,
    `ase::ui::lbl_plot_picked_from`, `ase::ui::sod_terminal_pick`,
    `ase::ui::dp_finish`, `ase::ui::pd_finish`, `ase::ui::auto_plot`,
    `ase::ui::plot_outputs`. Rows `OP6`, `OV36`; `RK27` of
    `test_ase_replace_keeps_1765`. Awaits the user's confirmation.
53. **E: in a run directory with a space in its name, a waveform kept on the very
    result in view is let go as in any other directory.** A kept name spells a
    character it cannot carry, such as a space, with `_`. Two tests compared the path
    that name spells with the real path, so in such a directory neither ever found
    "the very file": the release, which is made when Results > Select goes back to the
    result the waveforms show and after a plot (choice 38), and Alt-Shift-P's test for
    a waveform kept on the very data that is loaded again. The user saw
    waveforms come back at `u` with a time in their names on the result in view, a
    Direct Plot say that waveforms stay on a run and offer "the new run" which was
    that run, and Alt-Shift-P draw a run beside itself (finding H2-2, and the driver's
    sibling repair). Now both compare the path the kept copy's record holds. The
    other way is none: this is a fault repaired, written here because it changes what
    is seen in such a directory. `wviewer::held_same_release`, `wviewer::ovl_member`,
    `wviewer::overlay_latest`. Rows `OV26`, `OV34` (u), (v) and (z). Awaits the user's
    confirmation.
54. **E, A: a digital waveform left on a copy of the very digital result a plot reads
    again is let go with the analog ones.** The release of choice 38 compared kept
    copies with the analog result in view only. So after a pick whose file was then
    deleted, a Direct Plot that read the session's run again put row A back under its
    plain name and left `top.dq@01:02`, one more database loaded, and a line that said
    "1 waveform stays on the run of 01:02" (finding P2-5). Now a kept copy of a
    database a trace named itself is let go when that very file is loaded again in the
    file state the copy holds. A new run is not that, also when its digital result
    has the size and the second of the one before: when a run finished, what the
    window noted of the session's loaded digital results is forgotten, so the digital
    waveform stays on the earlier run beside the analog ones. The other way is the
    digital waveform left kept. `wviewer::held_same_release`,
    `wviewer::result_rewritten`. Rows `OV34` (w). Awaits the user's confirmation.
55. **E: the two runs the undo history alone keeps are the two kept LAST.** Choice 41
    says "newest is the order in which the copies were kept". As built, newest was the
    highest number in a kept name, and a file state that is kept a second time answers
    to the name it had, so a result kept last could carry the lowest number and go
    first (finding H2-3: a waveform of a saved result, deleted, came back at `u` under
    a plain name on the newest run while older runs were still loaded). Now every keep
    writes a count into its record and the bound goes by that. A copy the bound lets
    go is treated as in choice 41: its step comes back on the result in view under its
    plain name. The other way is the number in the name. `wviewer::hist_newest`,
    `wviewer::hist_keep`, `wviewer::held_order`, `wviewer::held_seq`, in
    `wviewer::attach_raw`. Rows `OP10`, `OV34` (x). Awaits the user's confirmation.
56. **E: a waveform deleted before a finished run's plot comes back at `u` on the run it
    showed.** **This supersedes the bullet of "Known, and left" that said such a
    waveform, made by hand, "comes back on the new run"**, and the sentences of the
    guide, the FAQ and the spec that said the same. The ruling on Open 5 is "`u` brings
    a waveform back on the run it showed, whichever gesture left it there". A Direct
    Plot kept the data in view for a step of the history alone (change E); the two
    keeps a finished run's plot makes did not, so what a deleted waveform did at `u`
    hung on whether another waveform of its kind was on screen at that run, and not
    kept yet (finding H2-1). Now a keep of any kind keeps the data in view for a step
    that holds a trace of the kind it pins, and pins that step:
    - under Replace, a waveform made by hand and the versions of a waveform, deleted
      before the run, come back on the run they showed, the name ending in its time;
    - under the other destinations, the versions of a waveform do (the rows drive
      Append).

    Three things the repairer decided on the way, not ruled. The run before a
    finished run's plot stays loaded for such a step, inside the bound of two runs
    (choices 41 and 55). Not when the load reads the very result in view (a Direct
    Plot with no new run after a select and back): a second copy of that result
    would stay loaded and the waveform would come back with a time in its name on the
    result in view. And under Append a waveform made by hand and deleted still comes
    back on the new run, as it would have followed that run on screen. The other way
    is the bullet as it stood. `wviewer::hold_manual`, `wviewer::hist_vecs_kind`,
    `wviewer::hist_pin_last`, `wviewer::attach_raw`. Rows `OP10`, `OV34` (y). Awaits
    the user's confirmation.

### The choices made by the driver after the check of the third round (2026-11-27, **not ruled**)

They follow on from 56, and each awaits the user's confirmation (Open 9).

57. **A: with no pick in force, a Direct Plot reads a result that does not hold the
    session's analysis as the analysis of the row Results > Select noted.** Choice 13
    gave the plot button the row's analysis, and a Plot Difference names its analysis
    itself. A Direct Plot read as the analysis the session plots, whatever was
    selected: with a saved AC result selected under a session that plots its transient
    it read nothing and drew the net in hertz beside the waveforms left on the
    transient (finding P3-2). Now, when the file about to be read does not hold the
    session's analysis and does hold the row's, it is read as the row's; the waveforms
    left on the earlier run follow, by choice 17 as ruled, and the line of choice 50
    is said. A result that holds the session's analysis is read as that one, as
    before: at a result with a transient and an AC analysis a Direct Plot and a Plot
    Difference stay on the session's, and only the plot button reads the row's
    (findings R4-2, R4-8). A session that enables an operating point alone gets a
    Direct Plot this way from a selected result that holds none. A launch and a
    finished run forget the row, as for the plot button. The other ways: refuse the
    plot and say that the selected result is of another analysis; or follow the row
    always, as the plot button does. `ase::ui::dp_finish`, `ase::ui::rsel_noted`.
    Awaits the user's confirmation.
58. **The line of choice 50 is said under Replace too, and says the versions it took
    out.** A finished run of another analysis says `Auto Plot: the result read is of
    another analysis, so 2 traces kept on an earlier run show it again.` under every
    destination (finding P3-1). And when later versions of a waveform go with the move,
    because they would draw one curve twice, the line ends `; 1 later version of a
    waveform was taken out.` (`; 2 later versions of waveforms were taken out.`), in
    Ctrl-R's words for the same release (finding P3-5). Under Replace the line counts
    the kept waveforms that stay on screen (ASE-L's own traces of the target subwindow
    are taken out and drawn again by Replace, so they are not counted), and it is not
    said when a kept waveform is of the analysis read (findings R4-3, R4-4). The other
    way: the line as choice 50 left it. `wviewer::hold_manual`, `wviewer::held_stay`,
    `wviewer::kept_follow`, `wviewer::kept_followed`, `ase::ui::plot_follow_text`,
    `ase::ui::plot_follow_say`. Awaits the user's confirmation.
59. **Two sentences of choice 52 say less where more would not be true.** The plot
    button's "could not plot" sentences leave out `; the viewer shows what it showed`
    when the press took ASE-L's rows out: no row ticked, the destination Replace, a
    trace of ASE-L's in the target subwindow (findings X3-5, R4-6). The clause a refusal
    gains under a pick ends after `the file picked in Results > Select` when the
    session has no results file of its own on disk, and the device-pin sentence then
    ends `— pick it under Outputs > To Be Saved > Select On Design and run` (finding
    P3-4). The other way: the sentences as choice 52 left them.
    `ase::ui::lbl_plot_picked_unread`, `ase::ui::lbl_plot_picked_from`,
    `ase::ui::plot_lastrun_there`, `ase::ui::sod_terminal_pick`. Awaits the user's
    confirmation.
60. **E: a finished run's plot under Replace keeps no run loaded for a step taken back
    with `u`.** Choice 56 keeps the run before for a step of the history that holds a
    deleted waveform. A step on the redo side of the tab shown is thrown away by the
    plot's own undo point, so nothing is kept for it (finding H3-3). The plot takes
    that point when the target subwindow holds a trace of ASE-L's; when it holds none
    the step survives, the run before is kept for it, and `U` brings its net back on
    the run it showed (finding R4-5). The other way:
    choice 56 as it stood, with the run before loaded until the next load.
    `wviewer::hold_manual`, `wviewer::hist_stacks_of`, `wviewer::hist_vecs_in`. Awaits
    the user's confirmation.

## Open

The items are cited by number from the code and from other records, so none is
renumbered. A closed item keeps its text as it was asked.

1. **Closed 2026-11-27 (ruled: the user answered every choice from 1 to 21, the fifth on
   2026-11-26 and the others on their cards; the table is in "The rulings of 2026-11-27,
   built").** The user's ruling on the choices
   above. The fifth is answered (ruled 2026-11-26, "Stay
   on run 1", and built: "The fifth choice, ruled"); the others are not, nor the three made
   when the fifth was built (16 to 18), nor the three made when its review was fixed (19
   to 21).
2. The user's own look, on their screen and keyboard: whether Alt-Shift-P reaches the
   viewer through their X server, and whether the shades read as "slightly different" on
   their colours (owed look `overlay_latest_1780`). Not answered on the page of
   2026-11-27: still owed.
3. **Closed 2026-11-27 (ruled "Every Direct Plot is one step", built: change C).**
   Whether every Direct Plot should be one undo step. One that keeps the waveforms is
   (choice 18); one that keeps nothing (the viewer shows the latest result, an empty viewer,
   no run yet, another analysis) is still none, as before this issue, so `u` after it takes
   back the step before it and the picked nets with it (the snapshot it puts back was taken
   before they were plotted), and `U` brings them back. Two Direct Plots after one run are
   one `u`.
4. **Closed 2026-11-27 (ruled "File name", built: change G).** The legend cue of a trace
   kept on a file loaded by hand (the viewer's Location bar)
   names only the time of its data, and that can read the same as the session's own run:
   the review kept `v(out)@17:05:17` from such a file beside a session whose run was
   written at 17:05:17. Should a kept file that is neither the session's results nor a
   result saved in ASE-L be named by its file (`v(out)@f12foo`) instead? It is the area of
   choice 9 and the cue of every door that keeps, so it was not changed (the review, R6).
5. **Closed 2026-11-27 (ruled "Same rule everywhere", built: change E, which closes the
   corner of the Direct Plot named at the end of this item too).** `u` past the keep of
   Alt-Shift-P or of Results > Select: is the undo history to be pinned
   there too? A Direct Plot and a difference pin it since the review (choice 20); the other
   two doors that keep every trace were not changed, so an older step still comes back
   there as traces that follow the result in view (the review found the hole at the Direct
   Plot, R4; the mechanism is the same). The same hole is left at a Direct Plot that finds
   every trace on screen kept already (the net picked by the Direct Plot before it was
   taken back by `u` or deleted, then another run): it keeps nothing, so it pins no history
   and takes no undo point, and a step that holds a trace following the result comes back,
   at `u` or `U`, on the result read since, under a plain name (found when the change was
   brought into this tree, B4).
6. **Closed 2026-11-27 (ruled on the card new-run-by-finish, "Leave the other two": only
   Direct Plot and Plot Difference ask whether a run finished; nothing was built).** A
   finished run whose results file has the time and size of the run in view: should the
   other doors tell it from that run too? A Direct Plot and a difference do since the
   review (choice 19). Alt-Shift-P right after such a run calls the data in view the result,
   and a finished run's plot calls it the same data (`wviewer::attach_is_same`: under
   Replace issue 1765's keep of the hand plots then keeps nothing, and issue 1733's zoom
   rule reads it as the same data). Read in the code; no row.
7. **Closed 2026-11-27 (ruled "Keep the view there too", built: change F; the two rows
   now assert that the Y stays).** A strip of hand plots that a finished run's plot under
   Replace keeps on the run before
   it (issue 1765), zoomed in X, has its Y, which nobody moved, fitted again over the zoomed
   X at that run, though its data did not change: rows `RK13` of
   `test_ase_replace_keeps_1765` and `RL12` of `test_wave_reload_1766` assert that Y as
   their fixture. A Direct Plot and a difference no longer do it to the strips they keep
   (the review, R3). Should a finished run's plot keep the view of the strips it keeps too?
   The first draft of the fix did it for every load and turned those two rows red; it was
   narrowed to the ruling's doors.
8. (No item of this number in this tree. Another clone's copy of this record uses it, so
   the list goes on from 9.)
9. The user's ruling on the choices the builders made while they built the rulings of
   2026-11-27: choices 22 to 36 above. Each says what was built and the other way.
   Since the review of the rulings (2026-11-27) this item also covers choices 37 to 46,
   made by the repairs after that review. First among them are the four decisions the
   driver took: 37 (under a file picked by path a Direct Plot and a Plot Difference
   read it too), 39 (a kept strip keeps Y and a zoomed X exactly, and an X nobody moved
   follows its subwindow: a departure from the letter of the ruling on Open 7), 40 (the
   line for data outside the window at a finished run's plot and at Alt-Shift-P) and 41
   (the undo history alone keeps the two newest runs). Choices 33 and 36 are superseded
   by 37 and 42, and the earlier choices are to be read with their dated sentences.
   Since the second review (2026-11-27) this item runs to choice 56. Choices 47 to 56,
   made by the third repair round, each await the user's confirmation. Two were put
   down for the user's card when that round was decided: 47 (a name that ends in a
   time gains its seconds beside any other kept run on screen, a name that ends in a
   file name only beside another state of the same file) and 50 (one CIW line when
   waveforms left on an earlier run follow a read of another analysis, and `u` does
   not bring them back). Choice 56 supersedes a bullet of "Known, and left", and the
   first bullet of choice 43 is superseded by 47 for a name that ends in a time.
   Since the check of the third round (2026-11-27) this item runs to choice 60:
   choices 57 to 60 are the driver's, made with the repairs after that check, and
   each awaits the user's confirmation.
10. The user's own look at what those rulings put on screen: a legend name that ends in
    hours and minutes (`OUT@14:02`), the seconds where two kept runs of one minute are on
    screen, a file name for a file loaded by hand (`v(out)@f12foo`), and the two CIW
    lines, the one of a Direct Plot that leaves waveforms on an earlier run and the one
    for a picked net with no data in the window shown. The look at the ruling of
    2026-11-26 (a Direct Plot after another run, owed look `dplot_keep_public_1780`) was
    not answered on the page either and can be the same sitting.
    Since the review of the rulings (2026-11-27) the look also covers the sentences the
    repairs added or changed: the line of a Direct Plot without its two keys, the line
    for data outside the window after a finished run and after Alt-Shift-P, what the
    plot button says of a picked file (with no Values, with digital waveforms, of a
    file that gave nothing to read, of a file that is gone), the dialog's sentence that
    names the plot button and Ctrl-R, the name of an earlier state of a file beside
    the later one (`v(b)@f12foo_01:02`), and the heading of the right-button menu on a
    waveform.
    Since the second review (2026-11-27) the look also covers what the third repair
    round put on screen: the seconds on two runs of one minute where one is shown by a
    digital waveform, the line when waveforms left on an earlier run follow a read of
    another analysis, what a Direct Plot says of the run's digital waveforms under a
    pick, the refusal that names the picked file, the click on a device pin under a
    pick, and the plot button's sentence for the session's own results file that gave
    nothing to read.

## Known, and left

- A waveform with one version follows a load made by a door that knows nothing of
  versions (a finished run under Append). A Direct Plot is no such door since the ruling
  of the fifth choice, and a waveform a Direct Plot or a select left on an earlier run is
  kept: it stays at such a load too.
- A Direct Plot whose every picked net fails to plot is no undo step when it left the
  strips as they were (single-plot: `wviewer::plot_undo_close` gives the point back, and
  the redo side with it; row `OV37`). When the failed plot left an empty strip behind,
  the step stands and `u` takes that strip out: a step that changes no waveform. (Until
  2026-11-27 this bullet was about a plot that kept the waveforms only: choice 18 as
  ruled.)
- A difference of two nets that keeps the waveforms and is then refused by the
  Calculator's translator, and a Direct Plot that keeps them with nothing picked (ESC at
  once), leave the waveforms kept and the new result loaded, with no undo step. Since
  2026-11-27 the CIW line of change A is said there too: it is said right after the load.
- After a select, a finished run under Append, New SubWin or New Win leaves the kept
  traces (choice 12).
- A database the engine loaded by a door that takes no note (the schematic's Waves menu
  in a viewer context) is read again by the key even when it is the result, and the
  versions then show the same data twice.
- Two results written within one second with the same size are one file state, and a
  re-run of one bench can write a file of the same size (the review measured one bench at
  four amplitudes: one size), and then the second is the limit. A Direct Plot and a
  difference tell such a run by its finish (choice 19); the other doors do not (Open 6,
  closed 2026-11-27: the user ruled that they stay so).
- Each Direct Plot or difference that keeps holds one more copy of a result in memory, for
  the ruling keeps the waveforms on the run before it; Ctrl-R or `~` releases them all,
  and a file typed into the Location bar takes the pins off but leaves the copies loaded
  until one of those. Nothing says how many are held. The review measured
  it on 2026-11-26 with a large results file: the memory grew by about one copy per cycle
  of a run and a Direct Plot, and came back after Ctrl-R (R5). Since 2026-11-27 the CIW
  line of such a plot names the runs the waveforms on screen stay on (change A), and a
  load also keeps the copies that only a step of the undo history names, until Ctrl-R or
  `~` (choice 26); no sentence counts those. Since the review of the rulings
  (2026-11-27) the copies that only the history names are bounded at the two newest
  runs (choice 41). The copies the waveforms on screen name are not bounded: each
  Direct Plot that keeps still holds one more, as this bullet says.
  Since the second review (2026-11-27) "the two newest" are the two kept last (choice
  55), and a finished run's plot holds a copy for the history alone too (choice 56).
- The lines no row can tell from their absence, each said so in the code beside it: the
  guard of `wviewer::plot_keep` on a missing file (`wviewer::hold_manual` repeats it),
  `ase::ui::pd_finish`'s settle after a read that found nothing (its check of the file's
  analyses before the read leaves that almost unreachable), and its settle when
  `wviewer::attach_raw` refuses (below, "Not checked"). The review named these (R8); the
  tables of breaks name only the breaks that were built. Until 2026-11-27 this bullet
  named three more, which the build of that day changed. The fold before the undo point
  is `wviewer::plot_undo_open`'s now, and row `OV37` tells it (a trace made bold before
  the plot is bold after `u`). The clause of `wviewer::plot_keep` on a rename that pinned
  no trace on screen is reached: it is the keep made for the undo history alone, and
  rows of `OV34` turn red without it. And the undo point is no longer taken between the
  keep and the load but after the load and its settle; moved to before the keep it still
  turns no row red (the builder's break of 2026-11-27, under "Not checked").
- A Direct Plot from a run whose sweep does not reach the window the kept strips show (a
  shorter re-run, into a window zoomed past its end) draws the picked net's strip empty:
  the strip joins that window (choice 21), and the strips of a subwindow share their X, so
  the engine's fit is the union over them and one strip is not fitted alone. `f` fits them
  all. Before the ruling every trace followed the read and such a window was fitted again
  (found when the change was brought into this tree, B5). Ruled 2026-11-27 "Leave it, but
  say so": the strip is still drawn empty, and the CIW names the net and the key
  (change D, row `OV37`). Since the review of the rulings (2026-11-27) the same empty
  strip after a finished run's plot and after Alt-Shift-P is said too (choice 40).
- (Fixed 2026-11-27, issue 1781; the bullet is kept as it was written.) After a redo
  (`U`) the Y of every strip counts as moved, so Alt-Shift-P and Ctrl-R leave
  it and a new run can be drawn outside the window until `f`. Older than this issue (the
  redo folds the ranges on screen into the model, `wviewer::history_step`, with a Direct
  Plot or without); the ruling's own sequence reaches it, since a Direct Plot that kept
  is an undo step (B6).
- The dialog's sentence for a result of another analysis than the session plots names
  the keys alone (`ase::ui::rsel_kept_how`: Ctrl-R and Alt-Shift-P, or Ctrl-R alone when
  the waveforms are of another analysis than the one selected), though since change H the
  plot button reads a file picked by path as the analysis of its row too (row `OV36`).
  The sentence names nothing that fails; the builder of H left its wording as it was.
  Since the review of the rulings (2026-11-27) this is repaired for a file picked by
  path: the sentence names the plot button for it (choice 44). It is left for a saved
  result and for the last run of another analysis than the session plots: there the
  dialog still names Ctrl-R and Alt-Shift-P, or Ctrl-R alone, and leaves the plot button
  out, though the button reads such a result as the analysis of its row and draws it
  (choice 13; rows `OV20` assert the sentence, a row of `OV27` the plot).
- A tab that is not shown and loses its later versions (Ctrl-R) loses its trace
  highlights.
- **A strip in a tab that is not shown is not fitted when its data moves** (findings V4
  and W9 of the review of the rulings; the same before the build). A tab comes back
  with the X and Y windows its strips had when it was left. A strip there whose
  waveforms all stay is right so. A strip whose waveforms moved to a new run while the
  tab was hidden (a finished run under Replace, Ctrl-R or Alt-Shift-P pressed in the
  other tab) comes back in the Y window of the run it no longer shows, its waveform
  partly or wholly outside, until `f`. The same picture after `u`, Ctrl-R and then `U`:
  the step's strips are redrawn on the result in view in the Y windows of the run they
  showed. Both are in issue 1781's question (`wviewer::tab_view_read`,
  `wviewer::tab_view_apply`, `wviewer::state_apply`).
- **After a delete, a strip move, a split or the delete of the empty strips, no Y of the
  tab is automatic** (finding R3; the same before the build): each of those edits
  stores every strip's numbers before its undo point, with or without a `u` after it,
  so the next Ctrl-R or Alt-Shift-P does not fit. Issue 1781's question.
- `u` takes back the versions of the tab shown; the versions the same press added to
  another tab stay until Ctrl-R.
  Since the review of the rulings (2026-11-27), finding W8 adds what this means for
  change C: Alt-Shift-P pressed in one tab is no undo step in the other tabs it
  changes. There, `u` takes the versions out together with the last Direct Plot, and
  in a tab that holds nothing kept the next `u` takes the Direct Plot made before the
  press. The same before the build. A repair would give `wviewer::overlay_latest` a
  step in the history of every tab it changes.
- **A file named like a time reads like a run** (finding N5, its third case): a
  waveform left on `01:02.raw` reads `@01:02`, as one left on the session's run of
  01:02 does. A file and a run are never taken for two states of one thing, so nothing
  tells them apart.
- (Repaired 2026-11-27 by the third repair round: the click asks the file the plot
  will read, choice 52. The bullet is kept as it was written.)
  **Under a file picked by path, a Direct Plot click on a device pin still asks the
  session's own results** whether they hold that pin's current
  (`ase::ui::sod_terminal_pick` reads `ase::last_rawfile`), though the plot then reads
  the picked file (choice 37). A current the picked file holds and the session's
  results lack is not queued by the click, and one the session's results hold is
  queued whether or not the picked file holds it. Reported by the repairer of the
  picked file as not done; read in the code, no row.
- **Under a file picked by path the run's digital waveforms draw nothing** once the
  plot button, a Direct Plot, a Plot Difference or Ctrl-R has read the picked file: no
  digital database is read beside a picked file, and that load unloads the run's, so
  a digital waveform that draws from it shows nothing. Only the plot button says so
  (choice 44). Results > Select > Last run and a plot bring them back.
  Since the second review (2026-11-27) a Direct Plot and a Plot Difference that read
  the picked file say so too (choice 52). Ctrl-R still does not.
- (Superseded 2026-11-27 by the third repair round: such a waveform comes back at `u`
  on the run it showed, its name ending in that run's time, whatever else is on
  screen: finding H2-1, choice 56. The bullet is kept as it was written. What is left
  of it is said in choice 56: under Append a waveform made by hand and deleted before
  the run still comes back on the new run, as it would have followed that run on
  screen.)
  **A waveform made by hand and DELETED before a finished run's plot under Replace
  comes back on the new run**, under its plain name, when no other waveform made by
  hand was on screen at that run to keep the earlier one. The keep a finished run's
  plot makes keeps data for the waveforms on screen only; keeping it for a step of the
  history alone is done by the gestures that keep every trace (`wviewer::hold_manual`
  with `every` 1: a Direct Plot, a difference, Alt-Shift-P). With another waveform
  made by hand on screen the earlier run is kept for that one, and the deleted one
  then comes back on it, with the run's time in its name. Both measured for this
  record with a probe (2026-11-27); no row.
- **The earlier state of a file can read by its bare name when the viewer's context
  cannot be borrowed.** `wviewer::held_in_view` asks which database is current on a
  loan of the viewer's context; when the loan is refused (while a command holds the
  context) it answers no, and a sentence can then say "the file f12foo" where the
  legend says `f12foo_01:02`. Read in the code; no row reaches a refused loan.
- **A Direct Plot on the session's own results file that gave nothing to read still
  draws the net from the data in view** (left by the third repair round, 2026-11-27).
  With no pick, when the session's results file no longer holds the analysis the
  session plots (it was written again as another analysis alone), a Direct Plot draws
  the picked net from the copy of the file still in memory, under a plain name, and
  says nothing. The repair of finding P2-6 was decided for a picked file only, and
  rows `OV30` and `OV37` assert the net drawn where a session is set to another
  analysis and has not run yet. The plot button and Ctrl-R in that state move nothing
  and say so (choice 52).
- **A finished run of another analysis under Replace lets kept waveforms go without
  the line of choice 50.** There the release is made by the keep of a finished run
  under Replace itself (`wviewer::hold_manual`, its arm for another analysis), not by
  `wviewer::kept_follow`, so nothing is noted for the line and
  `ase::ui::plot_follow_say` has nothing to say. Named by the driver as open at the
  merge, read in the code for this record; no row.
  **Closed 2026-11-27** by the check of the third round (finding P3-1, choice 58): the
  keep notes the number and the line is said under Replace too.
- **Left by the check of the third round** (2026-11-27; each proven by its verifier's
  probe and confirmed by the sceptic, none repaired):
  - **N3-2. Three doors note nothing of a result they read.** A viewer restored with
    its session, a file typed in the Location bar, and Results > Select of Last run do
    not note that the result is the session's own (`wviewer::read_note` is called by
    `wviewer::attach_raw` alone). After Setup > Run Directory and one more run, the
    waveforms left on that earlier run are then named by its file (`v(b)@tb_ase`)
    where choice 48 says its time. In a restored viewer of a mixed-signal bench the
    digital result has no time either: with a file picked by path, a run and a Direct
    Plot, one run reads as two (`top.dq@earlier` beside `v(b)@01:02`).
  - **N3-3. Ctrl-R between a change of the run directory and the next run** reads the
    earlier run again and notes it as not the session's own, so the next run's plot
    names the waveforms it leaves behind as a file. The note is made at a read, as
    choice 48 says, and that day the file is not the session's; the same file state
    read again is the same run all the same.
  - **N3-4. New, and not ruled:** a file picked by path and plotted with the plot
    button keeps its file name in the legend (`v(b)@tb_ase_01:02`) after Setup > Run
    Directory makes its directory the session's. Before the third round, and still
    when only the dialog read the file, the name ends in the time alone. The name is
    true of what is drawn; the two doors differ because of N3-2.
  - **R4-3's older half. Under Replace, after Results > Select of a result of another
    analysis, a finished run of the waveforms' own analysis moves the waveforms left
    on an earlier run to the new run**, without a word; under Append, New SubWin and
    New Win they stay (choice 12). The arm of `wviewer::hold_manual` for another
    analysis asks the data in view, which is the selected result, not the kept
    waveforms. The same before the whole work; the reviewer tried the other way in
    memory (the waveform made by hand stays on its run, the row is drawn from the new
    one).
  - **H3-2. A digital waveform deleted before a finished run's plot, or before a
    Direct Plot, comes back at `u` on the NEW run**, under its plain name, beside an
    analog waveform deleted with it that comes back on the run it showed (choice 56).
    `wviewer::hist_vecs_kind` passes over a step's trace that names its own database,
    so the digital result is not kept for the history.
- **After the run directory is changed, Alt-Shift-P adds no version beside a kept
  digital waveform.** Seen by the repairer of the names while probing choice 48, and
  not followed up; no row. Seen again by the writer of the rows for the check of the
  third round (2026-11-27), with its other half: Ctrl-R there leaves the digital
  waveform under its plain name on the old directory's digital result, which is no
  longer loaded, so its strip is empty. A digital waveform names its database by its
  path. The same on the tree before the work; row `OV38` (o) reads the names only.
- **Decided on the way by the third repair round, and not ruled** (2026-11-27; each is
  in the choice named). The names: a digital waveform says the run its digital result
  was read with, also when the results file was read again by hand after a later run;
  two runs of one minute made in two run directories show their seconds; a session's
  own digital result of which no load noted anything, with no results file of the
  session in the window, keeps its own file's time (choices 47 and 49). The picked
  file: every new wording; under a pick the kept waveforms follow only when no
  waveform on screen shows the analysis read; the plot button on the session's own
  file that reads nothing puts no row in the viewer; the clause that names the picked
  file is added to a refusal whatever its reason (choices 50 and 52). The history: a
  finished run's plot keeps the run before it loaded, inside the bound of two, for a
  step that holds a deleted waveform made by hand (Replace) or deleted versions (any
  destination); not when the load reads the very result in view; under Append a
  deleted waveform made by hand still comes back on the new run (choice 56).
- **Not proven by the third repair round**, as its three repairers reported
  (2026-11-27). The names: no real launch and no Run Directory dialog (the rows call
  `ase::rundir_set`), no state loaded with another run directory, no co-simulation
  map. The picked file: no real keys and clicks at the pin (the row stands in for the
  proc that names a pin), and the release that is now asked after every load that
  read was not run by its repairer together with the history package's change to
  `wviewer::held_same_release`. The history: no real run; a deleted waveform under New
  SubWin and New Win; a step frozen with a tab that is not shown; a file loaded by
  hand under the arm that lets a kept digital copy go; a finished run under Replace
  whose files have the second and the size of the run before. None of the three ran
  the full regression, which is the gate's.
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
- Two of the "no row" items above have rows since 2026-11-27: `OV34` drives the pin on
  the undo steps of a tab that is not shown (at a Direct Plot, and at a select and back),
  and `RK20` to `RK22` of `test_ase_replace_keeps_1765` drive a finished run's plot
  beside kept strips under every destination.
- From the rulings of 2026-11-27, as the builders reported:
  - A, D: no row for the two kinds of trace `wviewer::plot_unseen` does not judge (one
    drawn from another database, one with an X column of its own), for a result of several
    datasets, or for a sweep that turns back inside a dataset (`wviewer::sweep_span` reads
    the first and the last point). A break that judges a trace kept on another database
    turns no row red.
  - C: the undo point moved to before the keep turns no row red.
  - B, G: the arm of `wviewer::own_result` for the session's digital results has no row.
    A viewer window with no ASE-L session is fenced by planted records only (`OP5`):
    `wviewer::open` refuses a token that has no session.
    Since the review of the rulings (2026-11-27) the first sentence no longer holds:
    the digital arm has rows, pure ones in `OP5` (the run's event results and a
    co-simulation's digital result, on disk and off it) and the mixed-signal runs of
    `OV38`.
  - E: the exemption of `wviewer::hist_keep` for a database a trace named itself has the
    pure row of `OP10` alone.
  - H: the quiet refill of the Values before a picked file is plotted (`ase::quiet` in
    `ase::ui::plot_outputs`) has no row. A Direct Plot after `~` from a picked file
    (choice 33) was measured by hand and has none.
    Since the review of the rulings (2026-11-27) a Direct Plot under a pick has rows
    (`OP6`, `OV36`), for what it does now (choice 37).
  - The full regression was not run by the builders, each of whom ran the suites around
    its own change; it is the gate's.
  - Nothing of that day's build was looked at on the user's own screen (Open 10).
- From the repairs after the review of the rulings (2026-11-27), as the repairers
  reported:
  - The names: no real launch was made, the rows delete the results file by hand as a
    launch does. No row clicks the right button on a waveform; the row builds the menu
    (`wviewer::trace_menu_build`) and reads its heading. A refused loan of the viewer's
    context in `wviewer::held_in_view` has no row ("Known, and left"). The review's
    walk that found one run named as two was not run again; `OV38` reproduces its
    sentence.
  - The view: the test of `ase::ui::auto_plot` that keeps the line for data outside
    the window to a finished run's plot (not the plot button's) can be taken out and no
    row turns red, because the plot button fits every strip and so has nothing to
    name. Row `RK28` (c) reads the viewer's own mark for a load that drops the
    history's copies (`histdrop`), not something on screen.
  - The picked file: the review's walk through a pick, the plot button and a Direct
    Plot was not run again; `OV36` drives the same sequence.
  - The history: that the bound counts only the copies still loaded (the filter in
    `wviewer::attach_raw`) has no row. Digital copies under the bound have the pure row
    of `OP10` alone.
  - The repairers ran the suites around their own packages, on a hidden display of
    their own. The full regression is the gate's.
- From the third repair round (2026-11-27): what its repairers reported as not
  proven is one paragraph of "Known, and left" ("Not proven by the third repair
  round"). One "no row" item above, a keep of a trace that names a digital database
  at a Direct Plot, is driven by rows now (`OV34` (w), `OV38` (l)).
- The Windows build.
