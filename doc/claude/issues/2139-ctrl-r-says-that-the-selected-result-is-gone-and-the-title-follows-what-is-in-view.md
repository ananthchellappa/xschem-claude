# 2139 — A saved result is selected and its folder is then moved away: Ctrl-R says that the selected result is gone and what it read instead, and the title follows what is in view

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=1`

Item P of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`saved-result-selected-then-its-folder-moved-ctrl-r-reads-the-last-run-and-says-only-that`,
option `say`; issue 2064, beside it). Receipt: `doc/claude/left_1915_batch/receipts/R11-P-fix.md`;
probes and logs in `/home/analog/gbs15/R11/P/`.

## What a user did and saw

A result was saved as `tranres` (Results > `Save…`) and selected in Results > `Select…`; the
ASE-L window's title read `… — tranres …`. The saved result's folder was then moved away in a
terminal, and Ctrl-R pressed in the Waveforms window. The Command window said only

    wviewer: reloaded tbrw_ase.raw (tran)

The last run had been read. Nothing said that the selected result was gone, and the title went on
naming `tranres`. Measured on the code before this change with suite
`test_reload_selected_gone_2139` on the Tcl of before (rows G2139-2, G2139-4 and G2139-6 red
there); the card's steps were run in the user's form,
off screen at 1366x768, on the tree of before the round and on this one (the receipt's rehearsal).

## What it does now

1. **Ctrl-R (and File > `Reload`) says that the selected result is gone and what it read
   instead**, in one line after the line of what was read:

       wviewer: reloaded tbrw_ase.raw (tran)
       wviewer: the selected result 'tranres' is gone: tranres is no longer in /…/saved/rw/tbrw; the last run was read instead: tbrw_ase.raw (tran)

   The result is named as the title named it. The line names the first part of its path that is
   no longer on the disk, and the folder that part was in (written whole): with the whole folder
   of the saved results moved it reads `… is gone: saved is no longer in <the run directory>; …`.
2. **The title follows what is in view**: while the selected result is out of reach and something
   else was read, the title and the status bar do not name `tranres`. The Outputs pane is left as
   it was (it is not repainted for another result). (Since the repair pass of issue 2277 the
   pane's Value column follows what the bars name: the last run's figures while a door has read
   the last run in the result's place, the result's own again once it is read again.)
3. **The selection stays.** Nothing is deselected: the pick, and the analysis chosen for it in
   Results > `Select…`, are as they were. So:
   - **every Ctrl-R that read something else says the line again** (as a file picked by path
     that is gone is said at every Ctrl-R); it is never said when the selected result itself
     was read;
   - **the folder put back, Ctrl-R**: `wviewer: reloaded tranres (tran)`, and the title names
     the result again, with no step by hand (rows G2139-3, G2139-7);
   - **the folder put back, then another door that reads the result** (the plot button, a
     Direct Plot): the saved result is read, and the title bar and the status bar name it again
     at that read (row G2139-10). The name comes back where the result is READ, whoever asked;
     a title painted by something that read nothing does not bring it back, because the viewer
     still shows the last run (row G2139-10);
   - another result selected in Results > `Select…` ends it: the title is painted for that
     selection.
4. **A folder that is THERE and cannot be read is not called gone.** With the saved result's own
   folder, or a folder above it, without rights (the files still in it), the line says the folder
   and the cure, and what was read instead; the pick stays, and with the rights given back the
   next Ctrl-R reads the saved result again by itself (rows G2139-8, G2139-9). For the folder of
   the session's saved results the words are issue 2070's:

       wviewer: the folder of the saved results, /…/saved/rw/tbrw, cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)

   and for another folder on the result's path:

       wviewer: the folder /…/saved/rw/tbrw/tranres cannot be read, so the selected result 'tranres' was not read: check that folder's rights, then press Ctrl-R again; the last run was read instead: tbrw_ase.raw (tran)

5. **A file picked by path in Results > `Select…` that is gone** is said in the same line at
   Ctrl-R, by its file name (`… the selected result 'other.raw' is gone: other.raw is no longer
   in /…/picked; the last run was read instead: …`). Its note is left, as at the plot button
   (issue 1780): written again, the file is read again.
6. **With no last run to read either** (the session's own results file is not there) nothing is
   read: the reload's own line stands (`wviewer: nothing to reload: … is no longer in …; the
   viewer shows what it showed`), the line of this issue is not said, nothing is said about the
   session's results, and the title and the pick stay as they were. Both put back, Ctrl-R reads
   the saved result (row G2139-7).
7. **The saved result's FILE alone removed, its folder standing**: as before, issue 2064's line
   (`wviewer: nothing to reload: tbrw_ase.raw is no longer in /…/tranres; the viewer shows what it
   showed`); nothing is read, and the title and the selection stay.

How it is known: the window keeps the folder and the name of the saved result it last showed as
its view (`ase::ui::viewname_note`, written where the title is painted), and
`ase::ui::reload_sel_gone` answers the reload before it looks for its file; it changes nothing.
The reload that read something else marks the session (`ase::ui::viewaway_note`), and the
title's suffix is left out while the mark stands for that selection
(`ase::ui::result_view_suffix`). The mark comes off, and the two bars are painted again, at the
one place where a read of the selected result succeeds: `wviewer::attach_raw`, the load that the
plot button, a Direct Plot, a Plot Difference, the key that draws the result beside what is
shown, File > `Reload` and Ctrl-R share, asks `ase::ui::viewaway_read` with the file it read.
Any change of the selection (`ase::ui::result_view_changed`) takes it off too. The sentences are
`ase::ui::lbl_reload_sel_away`'s.

Where the lines are read: the Command window (`xschem CIW`); the title is the ASE-L session
window's.

## Limits

- **Said at Ctrl-R and File > `Reload` of the Waveforms window only.** The plot button, Alt-Shift-P
  and a Direct Plot in that state read the last run as before, without this line, and the title
  follows at the next Ctrl-R. Open 1.
  (Since issue 2188 those doors, and a Plot Difference, say the line too and the title follows at
  their read.)
- **While the result is out of reach the Outputs pane is not repainted**: its Value cells are the
  ones the window filled last, and they follow the session's view at their next fill, as before
  this issue. (No longer so since the repair pass of issue 2277: see point 2.)
- **What was read instead is called the last run only when it is** the session's own results
  file; where the viewer read another file it still had attached, the line ends `…; <file>
  (<analysis>) was read instead`.
- **A folder that cannot be read** is told from one that is gone by its rights alone: the first
  folder on the result's path that is there and cannot be searched or listed. A results FILE that
  is there and cannot be read itself is the reload's own `could not reload` (older).
- **A FOLDER of the result file's name in the file's place** is not taken for a result that is
  gone (the card's (c), left as measured: `… is no longer in …`).
- A saved result's folder that stands without its `result.meta`, its results file still there, is
  not said: the session's view is the last run, read as the analysis of the row selected (older).
- A second ASE-L session window on the same bench that selected the same saved result keeps its
  own title until its own Ctrl-R.
- A saved result in view because a loaded state names it (no pick in Results > `Select…`) is
  covered when the window showed it as its view; a file a state names that is no saved result
  is not said.
- The line is not in the session log; the log holds `wviewer::reload` as before, and a replay
  reads what the disk holds then.

## Open (the user's to decide)

1. **The other doors in that state** (the plot button, Alt-Shift-P, a Direct Plot): not built;
   the card names Ctrl-R. The plot button has a line of its own for a file picked by path that is
   gone (`ase: <file>, picked in Results > Select, is no longer there; the last run is plotted.
   Pick a result again in Results > Select.`), none for a saved result whose folder is gone.
   **Built by issue 2188** (the twelfth round, item K; the user's answer of 2026-12-10:
   `say-there-too`). No longer open here.
2. **A file picked by path that is gone is said at Ctrl-R too** (built, the same cause; its note
   is left as the plot button leaves it). The other option: only a saved result is said.
