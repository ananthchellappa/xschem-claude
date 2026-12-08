# 1987 — Waveform Viewer: a result of another analysis brought to the waveforms without a plot (Ctrl-R, the plot button with nothing ticked, the viewer's bar, Direct Plot) was drawn on the old X axis

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-07 fix=taken open=8`

Item V of the eighth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the night of 2026-12-07
(`strips-follow-at-doors-nobody-drove`, option `measure`: "Measure the three doors first, then
repair what shows the old picture"; issue 1971, Limits and Open 3). The three doors were driven
in the user's form with the real simulator before anything was changed; the record is in the
receipt `doc/claude/left_1915_batch/receipts/R8-V-fix.md`. A second reader then drove two more
doors and found a state the first cut left EMPTY (`/home/analog/gbs15/driver/verify8_V.md`);
both are repaired in a second pass the same night, and this file says the last state.

## What was measured (the bench `test_ac`, a transient plotted, two strips added by hand)

The steps of the card: plot a transient, Graph > `Add Graph` twice, a trace by hand on each new
strip, the axis menu's `Log X` on the second of them (the user's own kind), then the door with
an AC result, the X axis of the strips, and `u` until nothing changes.

| door | what the viewer showed, before this issue | changed |
|---|---|---|
| Results > `Select…`, a saved AC result, `Select` | nothing is plotted (issue 1780): every strip shows the transient it showed | no |
| ...then the plot button `~` | the strips of the hand follow: logarithmic X over the AC result | no |
| ...then Ctrl-R in the viewer, the key the dialog names for this state | **the AC curves on a linear X `1 .. 1e+12` on every strip, ASE-L's own strip included**; the strip of the user's Log X stayed logarithmic | **yes** |
| ...then the plot button `~` with no output ticked for plotting | **the hand's strip on a linear X `1 .. 1e+12` over the AC result** | **yes** |
| a results file of the AC analysis typed in the viewer's own bar (driven by the second reader) | **every strip on a linear X `1 .. 1e+09` over the AC data** | **yes** (second pass) |
| Direct Plot of a net with the saved AC result selected (driven by the second reader) | **the strips that were there on a linear X `1 .. 1e+12` over the AC data, the net just drawn on a logarithmic X beside them** | **yes** (second pass) |
| a campaign (two points of the AC analysis) | the viewer shows exactly what it showed; the undo list is as it was | no |
| Campaign Results > `Re-run Point` | the same: nothing in the viewer moves | no |
| a point's results file by Path in Results > `Select…`, then `~` | the strips of the hand follow | no |

A campaign's point and `Re-run Point` plot nothing: the points are simulated in their own
folders and the viewer is not asked. The only road that shows a point in the viewer is its
results file picked by Path in Results > `Select…`, and that road is the first door.

## What a user did and saw

Over a transient plot, Results > `Select…`, a saved result of the AC analysis, `Select`. The
dialog said, as it does now: "The Waveform Viewer still shows the waveforms it showed, which
are of another analysis. Ctrl-R in the viewer brings them to this result." After that Ctrl-R
every strip showed the AC curves on the transient's linear X, `1 .. 1e+12`: pressed against the
left edge. The plot button with no output ticked for plotting reads the selected result into
the viewer the same way, and left the strips of the hand on that linear X too. So did a results
file typed in the viewer's own bar, and a Direct Plot made with the saved AC result selected:
there the Command window said, as it does now, "Direct Plot: the result read is of another
analysis, so 6 traces kept on an earlier run show it again.", and they showed it on a linear X
beside the net just drawn on a logarithmic one.

**Why.** The rule of issue 1971 (a strip the plot does not fill takes the axis of the analysis
in view, unless the user had set its kind: `wviewer::run_follow`) was asked only by ASE-L's
plot (`ase::ui::auto_plot`, once its rows are in). Ctrl-R (`wviewer::reload`) and the branch of
`ase::ui::auto_plot` with no output ticked bring every waveform to the result and fill no
strip, so nothing asked the rule; neither did the viewer's bar (`wviewer::rawbar_load`), a
Direct Plot (`ase::ui::dp_finish`) or a Plot Difference (`ase::ui::pd_finish`).

**The first cut left every strip empty in one state** (the second reader's first finding). The
rule gave a strip that follows "the X window a strip of that kind stores in its own subwindow".
At a load that fills no strip the only strip of that kind is one whose kind the USER set, and
its window is of the analysis that was in view: with X typed `1n .. 10n` on the strip of the
user's Log X, Ctrl-R onto the AC result drew every strip on a frequency axis of `1n .. 10n`,
empty. The same stood, one round older, at a run's plot into a second subwindow.

## What it does now

After Ctrl-R, after the plot button with no output ticked, after a results file typed in the
viewer's own bar, and at a Direct Plot or a Plot Difference, **when the load brought a waveform
to another analysis than it showed**, every strip that holds traces takes the X axis of the
analysis in view (logarithmic for an AC result, linear for anything else), by the one rule of
issue 1971:

- **Not** a strip whose Log X the user set (Graph > `Axes...`, the axis menu, the typed
  command), **not** an empty strip, **not** a strip of that kind already. Its unit and its Log Y
  stay, and so does a Y range the user typed or zoomed; any other Y is fitted to the new data by
  the load, as before.
- **Its X window is automatic, the whole range of the data.** A strip that follows takes the X
  window of another strip only when THIS plot filled that strip (a run's plot beside it); never
  the window of a strip whose kind the user set. This holds at a run's plot into another
  subwindow too (issue 1971's door).
- **A strip that drops an X range it stored** (typed, or zoomed, over the analysis before) **has
  its Y fitted to the curve it then shows.** The load had fitted that Y to the part of the curve
  inside the old X range, and carried along it cut the curve (a roll-off left the strip through
  its floor; the closing read of the second pass, in the user's form). A Y the user typed or
  zoomed stays, as everywhere. Row FV15.
- **At a Direct Plot the strips follow before the plot's undo step is taken**: `u` takes out the
  nets of that plot and nothing more, and the strips stay on the axis of what they show.
- **In every tab of the viewer**, as at a run's plot.
- **The way back the same**: Results > `Select…` of the transient again and Ctrl-R, and the
  strips are linear again; the strip of the user's Log X stays logarithmic.
- **No undo step of its own** (the user's confirmed answer on issue 1971): Ctrl-R took none
  before and takes none now.
- **A reload of the same analysis moves no axis**, as before: Ctrl-R after a run of the same
  analysis, `~` on the result in view. Open 1.

The code: `wviewer::follow_was` (what the waveforms show, asked before the load lets go the
traces kept on an earlier run), `wviewer::follow_due` (is the rule owed), `wviewer::follow_moved`
(the act: `wviewer::run_follow` with no strip filled), called by `wviewer::reload`,
`ase::ui::auto_plot`, `wviewer::rawbar_load`, `ase::ui::dp_finish` and `ase::ui::pd_finish`; the
window a strip takes is decided in `wviewer::strips_follow`.

## Rows

`tests/headless/test_wave_follow_at_reload_1987.tcl` (in both lists of
`tests/run_regression.tcl`). No row reads the text of a source line. FR1 and FO1 to FO4 run on
both arms, on the pure rules: when a load owes the strips the rule; a strip that follows does
not take the X window of the strip whose kind the user set (a transient brought to AC, AC
brought to a transient, a plot into a second subwindow); a strip beside the one the plot filled
still takes that strip's window. FV1 to FV15 need a display: the real viewer on a results file
that holds a transient and an AC analysis, the dialog's `Select` of a row, a real Ctrl-R, the
way back, a reload of the same analysis, the plot button with nothing ticked (and one that reads
nothing), `u` and `U` against a hand list with the kind the strips then show, an X typed in
Graph > `Axes...` on the user's strip in both directions and at the plot button, a run's plot
into a second subwindow, a file typed in the viewer's bar, a Direct Plot and its `u`, a Plot
Difference, an X typed on a strip that follows, and the Y of such a strip beside a Y the user
typed (FV15).

Rows of other suites that stated what this issue changes, brought along: RK28 of
`test_ase_replace_keeps_1765` (three checks, run for a Direct Plot and for a Plot Difference:
after the plot of a net with an AC result selected over a transient "the two strips that were
there" stood "on their linear one (1 to 1e6)"; they read the logarithmic X now, also after `u`
and Ctrl-R) and OV36 of `test_wave_overlay_latest_1780` (one check: row A's strip "from 1 to
1e6" beside the net of a Direct Plot under a saved AC result).

## Limits

- **An X range typed on a strip that follows is dropped, and the way back does not bring it.**
  With X typed `20n .. 60n` on a plain strip over the transient, Ctrl-R onto the AC result shows
  the whole sweep on that strip (a range in seconds shows nothing over hertz), and Ctrl-R back
  onto the transient shows the whole transient, not `20n .. 60n`. Pressing `u` shows the typed
  range again only by taking the user's last edit back: every strip then stands as it stood at
  the time of that edit, and that edit is gone (`U` gives it back). Measured in the user's form
  by the second reader and pinned by row FV14 (which types `2n .. 6n` on its fixture). Open 6.
- **The strip whose kind the user set is not touched**: an X range typed on it stays over the
  result of the other analysis, and the strip shows nothing there until the range is changed
  (older than this issue; the same on the code before).
- **`u` after that Ctrl-R** takes the last edit before it (the reload is no step), and the
  strips come back on the axis they had at the time of that edit: linear over the AC result.
  It is the picture of the card "`u` and `U` across a run" of issue 1971, which the user
  answered to leave. `U` gives the logarithmic X back. Row FV6.
- **Ctrl-R while a run of the session is under way** reads nothing and says that a simulation of
  the session is running and to reload when it has finished, as before; nothing moves (driven by
  the second reader with the keyboard in the viewer).
- **Ctrl-R with the keyboard in the SCHEMATIC window** is another key: there it is the
  schematic's Simulate key (the workarea's Cadence-style settings), which asks
  `Run circuit simulation?`. In the first moments after Simulation > `Netlist and Run` the
  keyboard can be in the schematic window. Older than this issue and not part of it.
- **A noise result** is drawn on a linear X: the plot's rule is logarithmic for an AC result
  alone (older; a question for the user, not built here).
- **A session log written before this change** replays its `wviewer::reload` and
  `wviewer::rawbar_load` lines with the follow: where the session that wrote it showed AC curves
  on a linear X, the replay shows them on a logarithmic X.
- **The Y of a strip that follows** is fitted to the new data by the load unless it was typed
  or zoomed (issue 1971, Open 4, as before).
- The rows drive synthetic events on a private display. The doors were also driven as the user
  starts xschem (`sky130A/run.sh` on the bench `test_ac` of `sky130_tests_ase`, on a scratch
  copy of the workarea; nothing was saved), on the code before and after, by the builder and by
  the second reader. The viewer's bar and Direct Plot were driven there by the command their
  gesture ends in, not by the entry's Return and the clicks on the sheet.

## Open

**Choices of this issue, for the user to confirm:**

1. **Only a load that brings a waveform to another analysis follows.** The alternative: every
   Ctrl-R asks the rule; then a strip left on the other axis by a `u` across a run (the card the
   user answered to leave) would be set right by the next Ctrl-R, and a Log X stored in a state
   saved before issue 1945 (it carries no mark of the user) would be lost at the first Ctrl-R.
2. **ASE-L's own strips follow at Ctrl-R too**, not only the strips of the hand: the reload
   fills no strip, so every strip is one "the plot did not fill". The alternative: none.
3. **The two doors that had been read and not driven** (a results file typed in the viewer's own
   bar; a Direct Plot with a result of another analysis selected): driven by the second reader:
   both show the old picture on the code before. Repaired in the second pass through the same
   rule (rows FV11 and FV12), and Plot Difference, which reads the result the same way, with them
   (row FV13). All three were then driven by their own gestures in the user's form: the bar by
   its entry and Return, Direct Plot by its menu entry, a click on a wire and Escape, Plot
   Difference by its key (Alt-Shift-D, the transient) and for the AC analysis by its command
   and the two clicks, in both directions.
4. **No door plots a campaign's point.** A point reaches the viewer only by its results file,
   typed or browsed as Path in Results > `Select…`, then `~` or Ctrl-R. The alternative: an
   entry of Campaign Results that shows the picked point in the viewer.
5. **Nothing is said when the strips follow**: the sentences of the reload, of the viewer's bar
   and of Direct Plot are as they were. The alternative: a word in them ("...; the strips took
   the logarithmic X").
6. **A typed X range is dropped when the strips follow** (Limits). The alternative: the viewer
   keeps a typed X per analysis and brings it back when the analysis it was typed on comes back.
7. **A strip that follows at a load takes the whole range of the data**, also when another strip
   of its subwindow stands zoomed on that analysis. The alternative: it joins that strip's
   window when the strip's kind was not set by the user.
8. **The net a Direct Plot draws lands in an EMPTY new strip when the strip whose kind the user
   set carries a typed X range** (older; the same on the code before this issue; found by the
   closing read of the second pass in the user's form). With X typed `1n .. 10n` on the strip of
   the user's Log X, Results > `Select…` of the saved AC result and a Direct Plot of a net, the
   strip the plot makes reads `X -9 .. -8`, `Y 0 .. 0.01`: the net just asked for shows nothing,
   while the strips that were there are right. It is not the follow: the strip a plot MAKES
   takes the X window of the one strip of its kind that stores one, the user's. Not built here.
   The alternative to leaving it: a strip a plot makes never takes the X window of a strip whose
   kind the user set.
