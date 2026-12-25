# FAQ

Running Q&A spanning the connected threads of XSCHEM internals work done in
this repo: the input action-registry / binding-table work (branch
`feature/action-registry`), the action-logging / CIW work (branch
`feature/action-logging`), and the scriptability / stable-object-handles work
(branch `feature/stable-object-handles`) — plus general questions about the
XSCHEM data model that come up along the way. Each entry records the **project
state when it was asked** (branch + HEAD commit + phase), because answers are
often tied to how much of a refactor had landed at that moment — a later phase
may make an old "no" a "yes."

Newest entries on top.

---

## Q117. I am in the middle of a wire and want the next piece thick. Is there an options form for the command, as in Cadence?

- **Asked:** 2026-12-23 (the user's request for F3)
- **Project state:** branch `fluid-editing`, issue 2390 (`doc/claude/issues/2390-f3-brings-up-the-options-form-of-the-command-that-is-active.md`).

Yes: press **F3** while the command is active. A small form comes up over the upper right
corner of the drawing area with the options of that command, and the command goes on (drag
it where you like: it comes up there the next time):

| command | the form shows |
|---|---|
| wire, snap wire | `Thick`; the corner style (`as the pointer goes`, `straight piece`, `horizontal first`, `vertical first`) |
| line | `Thick`; `Dashed, length` |
| rectangle, arc, circle, polygon | `Thick`; `Dashed, length`; `Fill` (`as the layer`, `none`, `solid`) |

A command shows no form when you start it: it runs on its options as they stand, and the
form comes only when you ask. What you set holds from the next piece or shape on; what is on
the sheet already is not touched, and the piece on the pointer stays on the pointer. The
keyboard stays with the sheet: tick `Thick`, then click the next point and go on typing keys,
with no click on the sheet between. The form goes when the command ends (Escape, another
command, the shape put down); `Close` takes it away and leaves the command active. The piece
or shape that is on the pointer when you tick takes the option at its click.

The object is saved as its property form (the key `q`) would write it: `bus=true` for thick,
`dash=5` for dashed, `fill=full` for solid. The options are remembered until you leave xschem,
for every window and tab; the next session starts plain, and no file of yours is written.

With nothing under way, or in a move or a copy, F3 changes nothing and one sentence in the
Command window and the status line says which commands have an options form. With Create
Instance, Add Wire Label or Add Pin up, F3 brings that form back to the front.

F3 is the action `tools.command_options`: `Command options` in the Command palette, and one
line of a key file moves it to another key (`xschem bind key 65473 0 canvas
tools.command_options idle` for F4). From a script, `command_option wire thick 1` sets an
option and `command_option wire thick` reads it.

---

## Q116. My active-low nets are named `_RESET`, `_CS`. Can the schematic show them with a bar over the name?

- **Asked:** 2026-12-23 (the user's request for the overbar)
- **Project state:** branch `fluid-editing`, issue 2389 (`doc/claude/issues/2389-the-overbar-on-pins-and-wire-labels.md`).

Yes. Tick **Overbar** in the form that makes the label or the pin (Add Wire Label, the key
`l`; Add Pin), or later in its property form (the key `q`): for a label the row `Overbar`
beside `Stack V`, for a pin the box beside the direction. Every name of that label that
begins with an underscore is then drawn without the underscore and with a bar above it:

| you type | you see |
|---|---|
| `_RESET` | RESET under a bar |
| `name1,_name2,name3` | name1,name2,name3 with the bar over name2 only |
| `_data[3:0]` | data[3:0] with the bar over data, not over the range |

Only the picture changes. The net is still `_RESET` in the netlist, in the Waveforms window, in
Find and in the name field of the forms, so nothing downstream has to know about it.

A list such as `name1,_name2,name3` is ONE label where you type it into the name field of the
label's property form (the key `q`). The create form (Add Wire Label) takes a comma as the end
of a name, as it always did: there the same line makes three labels, each with the form's
tick, and the one named `_name2` shows its bar.

The create form remembers the box: the next label comes up as you left it, also after the form
was closed. In a new session it is empty; put `set overbar_default 1` into your xschemrc if you
want it ticked from the start.

On a block: make the symbol from the schematic (Symbol, Make symbol from schematic) and the
names of the ticked pins carry the bar on every instance of the block. The symbol's text that
shows the pin's name holds `overbar=true`; you can also type that attribute on such a text by
hand, or open the symbol and tick `Overbar` in the form of the pin (the key `q` on the pin).
If you tick a pin of the schematic later and answer Modify, the symbol's pin keeps what it
had: Modify tells you which pins differ, and you either tick them in the symbol or make the
symbol again with Replace.

The bar is in the PNG, SVG, PostScript and PDF exports too. Without the tick nothing changes:
an underscore stays an underscore.

---

## Q115. Is there a key that deselects everything?

- **Asked:** 2026-12-23 (the user, in the terminal)
- **Project state:** branch `fluid-editing`, issue 2388 (`doc/claude/issues/2388-*.md`).

Escape pressed twice quickly, where the setting `double_escape_deselects_ms` is above 0: the Cadence key file sets 400 (milliseconds), the stock session ships 0 (off).
The second press must come within that time, in the same window, with nothing under way; it does what `xschem unselect_all` does and writes that line to the session log.
One Escape alone stays what it was (it gives up what is under way and keeps the selection), and a key held down is no double press.
Neither is a key held, let go and pressed again: it takes two taps, and a key held until the X server repeats it is no tap, so the press after such a hold is a first press.

---

## Q114. I found a size I like in the OP Analyzer. How does it get onto the schematic? And can I ask for an operating point without opening the window?

- **Asked:** 2026-11-30 (the user's answers on the questions page, and a request in the terminal)
- **Project state:** branch `fluid-editing` at `124a8a29c`, spec `doc/claude/specs/op_analyzer.md` sections 3.6 and 3.7.

**Apply to sheet** (the window's toolbar) writes the sizes the window shows, W, L, nf and
mult, to the transistor it was opened on. Only the sizes that differ are written, as one
step of the schematic's undo: one `u` there takes them all back. The status line says what
was written and what it was. The schematic is marked as modified and is not saved; run the
simulation again to see the change in its results.

It writes what the window shows: a number typed into a field and not yet taken (no Return)
is taken first, and a change that is still being solved is waited for. It refuses, saying
why, when another schematic is in front, when the transistor is gone and when the schematic
is read only. When a size was edited on the schematic after the window read it, the first
press writes nothing and says what it would write over; press Apply to sheet again to write
over it. A size the schematic writes as a name (`W=wn`) is never replaced by a number:
change the name's value instead.

**Without the window, in the CIW, a script or on a key:**

```
op_analyze M1 W=4u output=gm                       one row for a changed size
op_analyze id=4u output=vgs,vdsat,gm               the selected transistor, at 4 uA
op_design M1 measure=vdsat target=250m knob=id     the current that gives a vdsat of 250 mV
```

`op_analyze` sets what you give (a size, `vgs` or `id`, `vds`, `vbs`, `temp`, `corner`,
`diode=1`) and prints the rows you ask for; with no `output=` it prints the summary list.
`op_design` finds the knob that brings the measured row to the target. Both start at the
simulation's bias and print in the CIW. In a script add `quiet=1`: the command then prints
nothing and returns a dict (`inst`, `inputs`, `outputs`, `notes`, and for `op_design`
`design`). `op_analyze help` prints the words a command takes.

On a PMOS `vsg=0.9` and `vgs=-0.9` ask for the same thing; the answer names its voltages
`vsg`, `vsd`, `vsb`. A size takes the sheet's unit (`W=4`) or metres with a unit (`W=4u`,
`L=150n`). The first
command on a transistor loads the models; the next ones on it reuse the running ngspice
and answer at once.

---

## Q113. My circuit is chopped: every clock period looks the same. How do I read a node once a period, average it per period, or look at one clock edge?

- **Asked:** 2026-11-30 (a designer's hand-off of 2026-11-28)
- **Project state:** branch `fluid-editing` at `9b5dbf5c4`, issue 1787.

**Once a period: `strobe(wave, first, period, n)`.** It reads the wave at `first`, then every
`period`, `n` times; leave `n` out for "to the end of the run". The answer is a wave, one point
per period. Two verbs with the same arguments answer one number, which an ASE-L Outputs row
can show:

```
strobe_pp(vt(vref), 100.5u, 4u, 70)      the largest of the 70 samples minus the smallest
strobe_mean(vt(vref), 100.5u, 4u, 70)    their mean
```

**Put the first sample where the node has settled, not on a clock edge.** A time that is a
whole number of periods lands on the edge and reads the spike there: `100.5u`, not `100u`,
for a clock that switches every 2 us. The first sample can be found for you:
`cross(vt(clk), 0.9, 1, rising) + 1u`.

**The average of each period: `winavg(wave, from, width, n)`.** One average per window, the
windows in a row; plotted, it shows a slow tail that the ripple hides. Each one is
`integBetween(wave, a, b)/(b - a)`, so the wave's own value counts at both ends of every
window. A fifth argument chooses what the points are plotted against: `start` (where each
window begins, the default), `mid` or `number`. In an Outputs row a wave is not a number;
write one window as `integBetween(vt(x), 360u, 380u)/20u`.

**One clock edge, close up: `around(wave, centre, span)`.** The wave from `span` before
`centre` to `span` after it, plotted against the distance from the centre, so two edges can
be laid over each other: `around(vt(lo), cross(vt(clk), 0.9, 3, rising), 200n)`. It keeps
the wave's own samples, so a spike is not stepped over. Because its X axis is not time, it
is drawn in a subwindow beside the others, and the next `around` joins it there as one more
strip, so several edges line up on one axis; the strip your plots were going to stays the
target. A fourth argument asks for a point
every so often instead (`around(w, 396u, 200n, 5n)`), and a fifth, `time`, for the run's own
time on the X axis.

**Against the simulator's own rows.** A strobe sample is what a `FIND ... AT` row gives. A
window average is the area under the wave as it is drawn. An ngspice whose `AVG` uses
Simpson's rule over evenly spaced samples (the ver_53 and ver_54 builds here do) differs
from it by about a part in a million on such a stretch; the issue file has the numbers.

Press **Eval**, not Plot, on these: Plot draws signals, Eval draws the wave a measurement
answers.

Code: `calc::strobe_read`, `calc::winavg`, `calc::around` in `src/calculator.tcl`; spec R428
to R432; `tests/headless/test_calc_strobe_1787.tcl`.

## Q112. I ran the bench again (or selected a saved result) and want to see the new waveforms beside the old ones. How?

- **Asked:** 2026-11-26 (the user's request)
- **Project state:** branch `ovl-latest` on `fluid-editing` at `40a61028e`, issue 1780
  (`doc/claude/specs/waveform_viewer.md`, "Overlay Latest"). Amended 2026-11-26 (branch `dp-stay` at
  `b308680e8`) for the user's ruling of the builder's fifth choice: a Direct Plot leaves
  every waveform where it is. Amended 2026-11-27 (branch `rulings-1780` on `b047b77b3`)
  for the user's rulings of that day: the names end in hours and minutes, a file loaded
  by hand is named by its file, the CIW says what a Direct Plot left where, every Direct
  Plot is one `u`, `u` brings a waveform back on the run it showed, a strip that stays
  keeps its view, and the plot button reads a file picked by path (issue 1780, "The
  rulings of 2026-11-27, built"; issue 1781). Amended 2026-11-27 once more (branch
  `repairs`, on that build over `b047b77b3`) for the repairs made after its review: a
  Direct Plot and a Plot Difference read a picked file too, a strip that stays keeps its
  Y and a zoomed X while an X nobody zoomed follows its subwindow, a finished run's plot
  and Alt-Shift-P say when data lies outside the window, `u` brings a waveform back
  after a finished run's plot too, and the undo history alone keeps the two newest runs
  (issue 1780, "The review of the rulings"; choices 37 to 46 there are not ruled yet).
  Amended 2026-11-27 a third time (branch `repairs2`, on those repairs) for the third
  repair round, made after a second review: two runs of one minute show their seconds
  whichever trace shows them, a plot under a picked file says more of what it read, a
  line says when waveforms left on an earlier run follow another analysis, and a trace
  deleted before a finished run's plot comes back on the run it showed (issue 1780,
  "The second review and the third repair round"; choices 47 to 56, not ruled yet).
  A last check of that round brought eight small repairs more ("The check of the third
  round"; choices 57 to 60, not ruled yet).

**Press Alt-Shift-P in the Waveform Viewer** (File > Overlay Latest). Every waveform that
shows an earlier result gets a second trace in its strip, showing the result ASE-L has in
view, in a lighter shade of the same colour. The earlier trace stays.

| you did | the viewer shows | then |
|---|---|---|
| ran again with Results > Auto Plot Outputs After Simulation **off** | the earlier run, untouched | Alt-Shift-P adds the new run beside it; Ctrl-R or `~` replaces |
| ran again with it **on** (destination Replace) | ASE-L's outputs on the new run, the traces you plotted yourself still on the earlier one | Alt-Shift-P adds the new run beside those |
| selected a saved result (Results > Select) | what it showed: **a select plots nothing** | Alt-Shift-P adds the saved result beside it; Ctrl-R or `~` replaces |

- **Which trace is which.** The earlier one's legend name ends in the time its data was
  written, in hours and minutes (`v(out)@14:02`; `@Nov25_14:02` for another day); for a
  result saved in ASE-L, in the name it was saved under (`v(out)@golden`); for a file you
  loaded by hand, in its file name without the directory (`v(out)@f12foo`). The seconds
  show (`v(out)@14:02:11`) only where two earlier runs on screen in one window would
  otherwise read the same, whichever trace shows each of them (an analog or a digital
  one), or always with `set wviewer_legend_seconds 1` in an rc file.
  The analog and the digital waveforms of one run read the same time.
  The one on the result in view has the plain name. The cursor read-out, the Delete
  dialog and the heading of the right-click menu on a trace name them the same way.
- **Again and again.** Each press after another run (or another select) adds one more
  version of each waveform, in the next shade: 40 % towards white, 35 % towards black, 65 %
  towards white, 60 % towards black, then the list starts again. `set wviewer_overlay_shades
  {40 -35 65 -60}` in an rc file changes it. A waveform that already has a trace on the
  result in view gets none, so going back and forth between two results adds nothing twice.
- **A Direct Plot leaves every waveform where it is** (your ruling of 2026-11-26: *"Stay
  on run 1 -- Direct Plot adds only the net you clicked. OUT and IN keep showing run 1,
  with names like OUT@14:02:11. Alt-Shift-P can then overlay run 2 on them, and Ctrl-R
  moves everything to run 2."*). The time in such a name now reads hours and minutes,
  `OUT@14:02` (your ruling of 2026-11-27; the seconds as above). After another run with
  Auto Plot off, Ctrl-4 (or Results >
  Direct Plot) draws only the nets you click from the new run; every waveform already in
  the viewer stays on the run it shows, with that run's time in its name, versions and
  single traces alike. The CIW says it in one line: `Direct Plot: 2 waveforms stay on the
  run of 14:02. In the viewer, Alt-Shift-P draws the new run beside them and Ctrl-R moves
  them to it.` (The sentence about the two keys is left out in the rare case that they
  would read another result than the plot read.) When the viewer already shows
  the latest run, nothing is kept, nothing is renamed and nothing is said. The difference
  of two nets (Alt-Shift-D) does the same, and its line opens `Plot Difference:`. A
  finished run under Append still moves a waveform that
  follows the result to the new run; the versions, and the waveforms a Direct Plot or a
  select left on an earlier run, stay until `~` or Ctrl-R. A plot or a run of another
  analysis than the window shows moves every waveform to it, the ones left on an earlier
  run too: seconds and hertz do not share a window. So does a plot that reads a file of
  another analysis you picked by its path, or a saved result you selected in Results >
  Select that does not hold the analysis your session plots (choice 57). When waveforms
  left on an earlier run move
  this way the CIW says so: `Direct Plot: the result read is of another analysis, so 2
  traces kept on an earlier run show it again.` (`Plot Difference:` for a difference,
  `Auto Plot:` for a finished run; when a waveform's later versions go with the move
  the line adds `; 1 later version of a waveform was taken out`). `u` after it
  takes out the nets you sent and does not move them back (issue 1780, choice 50, waits
  for your word).
- **Every Direct Plot is one `u`.** `u` takes out exactly the nets of the last Direct Plot
  (or the last difference) and nothing more, whether or not waveforms stayed, and also
  when that plot was the first thing done in the viewer; `U` puts them back.
- **`u` and `U` bring a waveform back on the run it showed**, whichever gesture left it
  there: a Direct Plot, a difference, Alt-Shift-P, Results > Select, and a finished run's
  plot for the traces it left behind (your own under Replace, the versions under the
  other destinations; ASE-L's outputs follow each run and come back on the result in
  view). A net you deleted before a Direct Plot comes back showing what it showed, with
  that run's time in its name, and so does a trace of your own that you deleted before
  a finished run's plot under Replace: it comes back on the run it showed, not on the
  new one (under Append a trace of your own follows each run, on screen and at `u`
  alike). For a waveform that is no longer on screen the viewer keeps the two earlier
  results it set aside last; a step older than that comes back on the
  result in view under its plain name, and so does every step after Ctrl-R or `~`, or
  after a result of another analysis was loaded.
  After `u` or `U` an axis that was automatic is still automatic, so
  the next Ctrl-R or Alt-Shift-P fits it (issue 1781).
- **A strip whose waveforms all stay keeps its Y exactly, and its X when you zoomed
  it**: at a finished run's plot under every destination, at a Direct Plot, and at
  Alt-Shift-P for a strip that gets no second trace. An X you did not zoom or pan
  follows the strips beside it to the new run's sweep, so stacked strips stay on one
  time axis. `~` and Ctrl-R fit the strip to the result. (Your ruling of 2026-11-27
  says "keeps its X and Y exactly"; the unzoomed X is a decision made at the repair and
  waits for your word: issue 1780, choice 39.)
- **A waveform with no data in the window.** The strip of a net you send joins the X
  window the strips beside it show. When the new run does not reach that window (a
  shorter re-run, into a window zoomed past its end) the strip is empty and the CIW says
  `v(vb) has no data in the window shown, press f in the viewer to fit.` A finished run's
  plot says the same line for the waveforms it drew outside the window, and Alt-Shift-P
  for the traces it added. `~` and Ctrl-R never say it: they fit the strips.
- **Back to one trace of each:** Ctrl-R in the viewer, or `~` in ASE-L. The first trace
  stays, in its own colour, on the result in view. `u` takes back the last press only.
- **Nothing to overlay?** A small window says why and nothing changes: every waveform is on
  the result already (when a finished run's plot is why, the window names the option:
  Results > Auto Plot Outputs After Simulation), no waveform is plotted, or the result's
  file holds none of the analysis the waveforms show. The window takes no grab; Ctrl-R and
  Alt-Shift-P typed on it do what they do in the viewer, any other key closes it, and a
  modifier alone does nothing.
- **Another analysis.** The waveforms decide how the result is read: an AC plot beside a
  session that plots its transient gets the AC analysis of the new run, from Alt-Shift-P
  and from Ctrl-R alike. In a window that shows two analyses the one ASE-L has in view is
  read and the waveforms of the other are left. When the result holds none of the analysis
  shown (the analyses were changed before the run), the key says so and Ctrl-R replaces
  the waveforms with the result, read as the analysis ASE-L names.
- **A file typed into the viewer's Location bar** is loaded into every waveform, after a
  select too. A waveform that a later gesture leaves on such a file is named by the file,
  `v(out)@f12foo`, not by a time; two files of one name in two directories read the same.
  Only `.raw` and `.vcd` are taken off the name. An earlier state of a file that stays
  beside a later state of the same file adds its time, `v(out)@f12foo_14:02`.
- **Only what is in the viewer gets a version.** An output ticked Plot in ASE-L that is not
  in the viewer is not added; `~` plots those.
- **What changed for Results > Select.** Until this issue a select redrew every waveform
  from the selected result at once. It no longer does: the Outputs values, the title and
  the annotation follow the selection as before, the waveforms wait for `~`, Ctrl-R or
  Alt-Shift-P, and the dialog's status line says so and names the gestures that work: all
  three for a result of the analysis the session plots (a saved result, the last run, a
  file picked by path); Ctrl-R and Alt-Shift-P for one of another analysis; Ctrl-R alone
  when the selected analysis is not the one the waveforms show. For a file picked by
  path of another analysis the plot button is named too, since it reads such a file as
  the analysis of its row: `... which are of another analysis. The plot button (~) here,
  or Ctrl-R in the viewer, brings them to this result.`
- **The plot button (~) reads a file picked by path** in Results > Select, until the next
  run (your ruling of 2026-11-27; before it `~` plotted the session's own result). It
  plots the file also when the session's own last run failed or there is none. The
  Values of the Outputs pane are still the session's own run's, and the CIW says so:
  `ase: plotted from f12foo.raw, the file picked in Results > Select; the Values are the
  last run's`, or `... there are no Values, because the session has no results of its
  own`. When the file is gone: `ase: f12foo.raw, picked in Results > Select, is no
  longer there; the last run is plotted. Pick a result again in Results > Select.` When
  it is there but no longer holds the analysis it was picked as: `ase: could not plot
  from f12foo.raw, the file picked in Results > Select: nothing was read as its tran
  analysis; the viewer shows what it showed. Pick a result again in Results > Select.`
  The run's digital waveforms are not drawn from a picked file; the button says so (and
  so do a Direct Plot and a Plot Difference, below), and
  Results > Select > Last run and a plot bring them back. With no pick, when the
  session's own results file no longer holds the analysis the viewer shows, the button
  moves nothing and says `ase: could not plot from <file>: nothing was read as its tran
  analysis; the viewer shows what it showed. Run the simulation again, or pick a result
  in Results > Select.` (Pressed with no row ticked under Replace, the button takes
  ASE-L's rows out as it always does, and both sentences then leave out `the viewer
  shows what it showed`.)
- **Direct Plot and Plot Difference read the picked file too**, while it is picked
  (decided at the repair of 2026-11-27, not ruled yet: issue 1780, choice 37). So the
  net you send, the plot button, Ctrl-R and Alt-Shift-P all read one file, and a session
  that never ran can plot from a picked file without being told to run first. What
  they say there (choice 52, not ruled yet): when your run left digital waveforms,
  `ase: Direct Plot read f12foo.raw, the file picked in Results > Select. The run's
  digital waveforms are not drawn from a picked file: select Last run in Results >
  Select and plot again to see them`; for a net the picked file does not hold, the
  refusal ends `; it was read from f12foo.raw, the file picked in Results > Select:
  select Last run in Results > Select to plot from the session's run` (in a session
  that has no run of its own it ends after the file's name); a click on a
  device pin asks the picked file whether it holds that pin's current; and when the
  picked file no longer holds the analysis it was picked as, a Direct Plot plots
  nothing and says the plot button's `could not plot from f12foo.raw ...`.
- **A saved state** holds one trace of each waveform; the earlier results live in memory
  only.

---

## Q111. I selected something (or a Find did) and cannot see it in a busy schematic. Can the rest be dimmed?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `sel-dim` on `fluid-editing` at `da1e6b380`, issue 1769
  (`doc/claude/specs/selection_dim.md`).

**Yes, two ways.**

| you want | do |
|---|---|
| a quick look, then back | hold **Alt-Shift-RightButton**: everything that is not selected is dimmed while the button is down. With nothing selected it brings out what is highlighted, which is what a Find in its default Highlight mode leaves |
| dimming whenever something is selected | **Ctrl-Alt-Shift-D**, or View > Dim unselected objects, or "Dim unselected objects" in the Command Palette (Ctrl-Shift-P) |
| more or less dimming | View > Dimming amount (10 % to 90 %, or Other...); the default is 30 % |
| the same from an rc file | `set selection_dim 1` and `set selection_dim_percent 30` (`src/cadence_style_rc` has both commented out) |

- **What "30 %" means.** Every colour moves 30 % of the way to the background colour. 0 is no
  dimming, 100 makes what is not selected disappear.
- **With nothing selected the setting dims nothing:** the schematic looks as usual until
  the next selection. The peek, with nothing selected and nothing highlighted, says so in
  the status line.
- **What is dimmed:** everything that is not selected: shapes, wires, symbols, texts, the
  grid, embedded graphs and pictures, net highlights and pin markers. What is selected keeps
  its own colours under the selection overlay; the hover outline and the crosshair are not
  dimmed either.
- **Printing** (PNG, PDF, SVG) is never dimmed, and neither is a waveform viewer window.
- **Two windows side by side:** the one the pointer is in follows at once; the other when
  the pointer enters it.
- **Alt-Shift-RightButton used to cut the wire under the pointer** without aligning the cut
  to the snap grid. That cut is still Tools > Break wires at mouse position and
  Super-Shift-RightButton; `xschem unbind button 3 alt+shift canvas` gives it the chord back.
- **Off by default.** Nothing changes for a session that never presses either chord.

---

## Q110. I set up a measurement in Outputs > Measurements. Where is its value, and how do I tell it from a Calculator measure?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `meas-in-measures` on `fluid-editing` at `55f0bf938`, issue 1768
  (`doc/claude/specs/ase_l.md` R-OUT18).

**In the Measures tab of the Outputs pane, under the Outputs rows; the `By` column says
which kind each row is.** Until this change the simulator's numbers were only in the
Measurements dialog's own Value column and in the run log.

There are two kinds of measure (Q92), and they are made in two dialogs:

| | made in | computed by | when |
|---|---|---|---|
| a **measurement** | Outputs > Measurements… | the simulator (ngspice `meas`) | during the run |
| an **Output** | Add Output, or the Calculator | the Calculator, from the results | after the run, and again on `~` |

- **By.** `ngspice` for a measurement, `Calculator` for an Outputs row.
- **Each dialog says which kind it makes**, in a line of its own, and names the door to the
  other kind.
- **Editing.** Double-click a row: a measurement opens the Measurements dialog on that row,
  an Outputs row opens the output editor. The context menu's Edit does the same. A
  Measurements dialog that is already open keeps what you typed and goes to that row.
- **Delete** removes the selected rows, each from its own list. With the Measurements
  dialog open, the deleted measurements leave its list too.
- **Which measurements are listed:** the ones that answer with one number. A row that makes
  a plot (Resample, FFT, PSD, Spectrum) or a working vector (Unwrapped phase) stays in the
  dialog only.
- **What the Value cell reads:**
  - the simulator's number, in the column's own format;
  - `disabled` for a row that is switched off;
  - the refusal's sentence for a row that cannot be measured (it reads an analysis that is
    off, a field is missing). This shows before any run;
  - `not measured in this run` for a measurement added, edited or renamed since the run,
    and for a measure computed from one (`pm = 180 + pmph` after `pmph` was edited). The
    old definition's number is not shown under the new one. Run again; `~` cannot compute
    it, because the simulator makes the number. The same cell reads when the results in
    the run directory are another state's: states of one cell share a run directory
    unless Setup > Run Directory gives a state its own, and a measurement the other state
    does not hold in the same words was not in its run;
  - the simulator's own complaint when it was asked and reported nothing (the condition
    never occurred in the run);
  - what every other row reads after a failed run, and nothing when there are no results.
- **Plot and Save** are empty for a measurement: it is one number.
- **The Value header's sort** puts the numbers of both kinds first.

**How "not measured in this run" is known.** Every run writes a copy of the state it was
launched from beside its deck (`<cell>_ase.runstate`). A measurement's number is shown only
when that copy holds the same row: the same name, kind and analysis, and the same fields as
the netlist carries them. A field left at its default is the same as a field not stored, so
opening a measurement and pressing OK with nothing typed changes no number. With two
analyses of one type the row must also still read the same one. A run directory from before
that file existed has none, and its numbers are shown by name, as before.

**After a run you stopped**, a measurement the simulator had not reached reads `not
reported: the run was stopped`.

**Not built:** the reason of a measurement's caution in the tab (it is in the dialog and
the log), and reordering measurements from the tab (the dialog's Up and Down do it).

Code: `ase::meas_shown`, `ase::meas_was_run`, `ase::meas_number_rows` (`src/ase.tcl`);
`ase::ui::meas_tab_rows`, `ase::ui::meas_tab_value`, `ase::ui::measures_by`,
`ase::ui::edit_measures_item` (`src/ase_window.tcl`). Suite:
`tests/headless/test_ase_meas_in_measures_1768.tcl`.

---

## Q109. I double-click a transistor and the net label sitting right on its pin is not selected. Should it be?

- **Asked:** 2026-11-25 (the user's report)
- **Project state:** branch `dblgrow-pin-labels` on `fluid-editing` at `540e4e56a`, issue 1767
  (`doc/claude/specs/dblclick_connected_select.md`, "Ruling of 2026-11-25").

**Yes, and it is now.** Under the Cadence-style profile a double click on a device selects
the device, the wires at its pins and the net-name labels on those wires (Q96). A net-name
label placed straight on one of the device's pins, with no wire in between, was left out.
It is taken now, from the first double click on, and `xschem select_grow_connected` does
the same.

- **Which labels:** the ones Q96 lists (`lab_pin`, `lab_wire`, `lab_generic`,
  `bus_connect`, and any `label` symbol that is not a global). The power symbols (`vdd`,
  `gnd`) and ports on a pin are still left, as they are on a wire.
- **Exactly on the pin.** A label that is only near the pin, on no wire, is not connected
  and is not taken.
- **Only the pins of what is selected.** Double-click a wire that ends on one pin of a
  device: the device is not selected (the grow never selects a device), so a label on
  another of its pins is not taken. Double-click the device for that.
- **Two labels on one point** with no wire under them go together, whichever you
  double-click.
- **Delete** after the double click removes the device, its wires and those labels; one
  undo brings them back. A move takes the label along with the pin it sits on. `q` still
  opens the device's form.
- An action log recorded earlier replays with these labels selected too.

## Q108. The simulation ran again and one trace in the viewer still shows the old numbers. How do I bring it up to date?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `ase-replot` on `fluid-editing` at `ce9da37b3`, issue 1766.

**Ctrl-R in the Waveform Viewer (File > Reload), or the `~` button in ASE-L.**

- **Ctrl-R** reads the result again and brings every trace in the window to it. No trace is
  added or removed, the strips and the target stay, a zoom is kept, and it is not an undo
  step. One sentence in the Command window says what was read.
- **Which result:** the one the ASE-L session has in view. That is the latest run, or a
  saved result you selected with Results > Select; go back to the latest run there and
  Ctrl-R shows the run again.
- **`~`** does the same for the traces and also plots the outputs ticked Plot again.
- **Ctrl-Shift-R** is another key and does nothing in the viewer.
- **While the simulation is running** Ctrl-R reads nothing and says so: the simulator is
  writing that file. If the file cannot be read as the analysis the viewer shows, the
  viewer is left as it was and the Command window says the file could not be reloaded.

Why a trace can lag behind: under the plot destination Replace a finished run replaces
only the plots ASE-L made itself, and leaves what you plotted yourself on the run it was
plotted from (Q107). Such a trace's legend name ends in that run's time, for example
`v(out)@14:02` (hours and minutes since 2026-11-27; the seconds show only where two
earlier runs on screen would otherwise read the same, Q112).

Rows: `tests/headless/test_wave_reload_1766.tcl`.

---

## Q107. I plotted a few nets by hand, ran again, and they are still there. What does Replace replace now, and what do my own plots show?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `ase-replot` on `fluid-editing` at `ce9da37b3`, issue 1765.

**Replace replaces the plots ASE-L made itself (the outputs ticked Plot). What you plotted
yourself stays.** Before, Replace emptied the viewer's target subwindow.

What your own plots show afterwards depends on who asked for the plot:

| who asked | ASE-L's outputs | what you plotted yourself |
|---|---|---|
| a finished run | the new run | the run it was plotted from; the legend name ends in that run's time |
| the `~` button | the result in view | the result in view |
| Ctrl-R in the viewer | the result in view (nothing is plotted again) | the result in view |

- **"Plotted yourself"** is everything ASE-L's own plot did not add: Direct Plot, the
  Signal Browser, the Calculator, Add Trace, a pasted copy, a difference of two nets. A
  trace you add to one of ASE-L's strips stays in it.
- **A finished run need not plot at all:** Results > Auto Plot Outputs After Simulation, a
  tick that is on unless you turn it off, saved with the session state. Off, a finished run
  changes nothing in the viewer. `set ase_plot_after_sim 0` in an rc file starts every new
  session with it off; the Command window prints that line when you change the tick.
- **Append, New SubWin and New Win** are as before: after a finished run every trace
  follows the new run.
- **A run of another analysis** (a transient, then AC) keeps nothing: every trace follows
  the new run, as before. So does a trace that had nothing to show on the earlier run.
- **The viewer's own Replace** (the Signal Browser's, the Calculator's, Add Trace's) still
  empties the target subwindow: there you pick Replace for a plot of your own.

How the earlier run is kept: its data stays in memory under another name while a trace
shows it (`xschem raw rekey`, `wviewer::hold_manual`), beside the new run's. It goes when
`~` or Ctrl-R has brought the last such trace to the result. Nothing of it is saved with
the state.

Rows: `tests/headless/test_ase_replace_keeps_1765.tcl`.

---

## Q106. I am deep inside my test bench's schematic. Can I run the simulation without going back to the ASE-L window?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `ase-keyrun` on `fluid-editing` at `e5eb71262`, issue 1764.

**Yes: Ctrl+Alt+Shift+R in the schematic window. Tools > Netlist and Run (ASE-L) is the same.**

It is the command of the ASE-L window's own Netlist and Run entry, for the session whose
design the schematic window stands in:

- **From any level.** Two levels down, the netlist is still made from the test bench at
  the top, and you are left on the level you were on.
- **In a read-only design.** ASE-L opens the design read-only; the key works there.
- **Two sessions on one bench** (two saved states, both open): the one you used last runs,
  and a sentence in the Command window names it. "Used last" is the window you opened,
  raised by a launch, clicked into, or ran from, whichever came last.
- **No session on this schematic:** nothing runs, and the Command window says how to get
  one.
- **While a run is live:** the same refusal the button gives.

The chord is a row of the key table (`key 82 ctrl+alt canvas ase.netlist_and_run`; the
shift is in the key, a capital R), so `xschem bind` and `keybindings.csv` move it.

Why it is not run inside the key press itself: while the editor is handling a key,
`xschem go_back` and `xschem descend` do nothing, and a netlist made from depth has to
climb to the bench and come back. The key notes its window and the work starts as soon as
the key press has returned (`ase::ui::run_for_current`, `ase::ui::run_for_window`).

Rows: `tests/headless/test_ase_run_key_1764.tcl`.

---

## Q105. Do I have to type the library, the cell and the view in Session > Save State?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `ase-keyrun` on `fluid-editing` at `e5eb71262`, issue 1763.

**No: press Browse… in the form.**

A browser of libraries, cells and each cell's saved states opens where the form stands.
Its OK copies your pick into the form and closes; the form's own OK is what saves.

- **Library and Cell picked, no View:** the View name you typed stays. That is the usual
  save under a new name.
- **A View picked:** it is a saved state you are about to replace. The form still asks
  before it does.
- **A double click on a state** is the pick and the OK in one.
- **Cancel or Escape** in the browser changes nothing in the form.

The View column lists saved states only. A View name that is the cell's schematic or
symbol is refused, in the form and in `ase::ui::do_save_state_as` itself: before this,
typing `schematic` there asked "State … exists. Overwrite?" and on OK wrote the state's
text over the schematic file.

Rows: `tests/headless/test_ase_save_browse_1763.tcl`.

---

## Q104. The bottom bar of my ASE-L window named one simulator and the run started another. Which one is right, and what does the bar show now?

- **Asked:** 2026-11-25 (the user's report)
- **Project state:** branch `ase-launch` on `fluid-editing` at `e763db235`, issue 1762.

**The run was right, and the bar now agrees with it from the moment the window opens.**

Which registered simulator a bench runs is part of its state (the `sim_entry` key, set with
Setup > Simulators, "Use this one"). A run puts the running state's choice in force before it
starts anything. The bar, though, asked which program was in force for the whole xschem
process, and a state's choice went in force only at its first run or pick. So a window
opened on a state that asks for `ver_53` showed whatever the process started with, or the
simulator of the last bench that ran, until its own first run.

Now the bar of a window asks about its own state: its choice, else the installation default.
The choice is also put in force when the window opens, when a launch raises a window that
is already open, and when a state is loaded into it or reverted, so a pick on the design
resolves names in the right case mode before the first run too.

**What the bar says in the corner cases.** A state that asks for a simulator nobody has
registered says so in the Command window when it opens (the sentence a run says), and its bar
names the program its run will start instead. A name followed by "will not run" is a
registered program that cannot be started. `ase::sim_select <name>` typed into the Command
window changes what is in force but writes no state, so it changes no bar: the next run of a
bench puts that bench's own choice back.

**Still shared between two open windows:** Choose Analyses, the Options sheet and the status
line of the Simulators window answer about the window that opened, ran or picked last
(decision D5 of `doc/claude/ase_simchoice_batch/DECISIONS.md`).

---

## Q103. I pressed Session > Design Window and the schematic will not take an edit. Why?

- **Asked:** 2026-11-25 (the user's request)
- **Project state:** branch `ase-launch` on `fluid-editing` at `e763db235`, issue 1761.

**ASE-L opens the design read-only.** The title bar says "(read-only)" and the Command
window says "Opened Read-Only. Use Edit > Make Editable (Ctrl-2) if needed". Press that when
you mean to edit; the window stays editable until you close it or make it read-only again.

It applies to every way ASE-L opens the design for a session: Session > Design Window, and
Run, Select On Design, Direct Plot and the viewer's browser when the design is not open yet.
A design that is **already open** is raised as it is, so a window you were editing in stays
editable. Netlisting, running, highlighting, picking nets and annotation all work on a
read-only design.

---

## Q102. I gate a current with `(time>t0)*(time<t1)` and integrate it, and I get half the charge ngspice's `INTEG` reports. What do I write?

- **Asked:** 2026-11-24 (a designer's hand-off of 2026-11-21)
- **Project state:** branch `calc-event` on `fluid-editing` at `2c2c2093a`, issue 1760.

**Write `integBetween(wave, from, to)`.** It is the area between two X values with the
wave's own interpolated value at each, which is what ngspice's `INTEG ... FROM TO` computes.

**Why the gate loses area.** `w*(time>t0)` is still a wave on the simulator's samples: it is
`w` at every sample after `t0` and zero at every sample up to it. `integ()` then joins those
samples with straight lines, so the step that straddles `t0` runs from zero up to the first
kept sample: a triangle, where the wave itself was at full height. The simulator takes few
samples just before a sharp event and the current is largest there, so that one step can
hold most of the area. On the bench this came from, the gated form gave 4.77e-14 C and
`integBetween` 9.38e-14 C, ngspice's own number. A gate picks samples; it is not a limit.

**The limit can be the event itself.** A number argument takes a measurement:

```
integBetween(it(vsup), cross(vt(en), 0.6, 1, rising), cross(vt(en), 0.6, 1, rising) + 80n)
value(vt(out), cross(vt(trip), 0.6, 1, falling))
valueWhen(vt(out), vt(trip), 0.6, falling, 1)
ymax(vt(out), 2u, 5.9u)      xmax(vt(out), 2u, 5.9u)      ymin(vt(a) - vt(b))
```

`valueWhen` is the second line in one verb (ngspice's `FIND ... WHEN`). `ymax`, `ymin`,
`xmax` and `xmin` give a wave's extremes and where they are, over the whole sweep or
between two X values; leave the second out for "to the end", and write `ymax(w, , 5u)` for
"from the start". A window's own limits count, interpolated, which ngspice's `MAX` does not
do: the two differ only when the wave is still climbing at a limit between two samples.

**What a number argument does not take.** A signal (`vt(ref)` is a wave, not one number)
and arithmetic with no measurement in it. A measurement inside another measurement's WAVE
argument is refused too, so a window is written with the limits, not with a gate.

Code: `calc::nest_resolve`, `calc::area_between`, `calc::extremum_in` in
`src/calculator.tcl`; spec R423 to R427; `tests/headless/test_calc_event_verbs_1760.tcl`.

## Q101. The Outputs pane of the ASE-L window shows eight rows and I have thirty measures. Can I make it taller?

- **Asked:** 2026-11-24
- **Project state:** branch `pane-sash` on `fluid-editing` at `4fba0839e`, issue 1737.

**Drag the divider.** The gap between Analyses and Outputs is a divider: put the pointer
on it (it turns into an up-and-down double arrow), press button 1 and drag up. Analyses
gets shorter, Outputs taller, and more rows are in view. The gap between Design Variables
and the two panes at its right drags left and right the same way. The window itself does
not change size.

**Where it stops.** Before a pane would lose its title, its column headings or its first
row, and before it would be narrower than its title. No pane can be dragged away.

**What keeps the split.** Resizing the window keeps the proportions. Adding rows, a run,
the Measures and Saves tabs, loading a state and a change of font size leave the dividers
alone. Closing the ASE-L window and opening it again brings them back where you left
them, per session, for as long as this xschem runs. It is not saved to disk: after a
restart every window opens with the default split.

**Why a classic Tk paned window.** It shares a window resize out in proportion with no
handler of ours, and once it is on screen it lays its panes out from the sizes it holds,
so a pane whose content asks for more or less room cannot move a divider. The one case
where the panes must be asked again, a font-size change under an open window, is
`ase::ui::pane_reseed`. Rules R-PANE1 to R-PANE8 in `doc/claude/specs/ase_l.md`.

---

## Q100. I want the difference of two nets as one trace, straight from the schematic. How, and why is the AC one not `vf(b) - vf(a)`?

- **Asked:** 2026-11-23
- **Project state:** branch `plot-difference` on `fluid-editing` at `73f73e686`, issue 1727.

**Changed 2026-12-16 (issue 1846, the user's ruling):** the trace is now *first minus
second*, under the legend `v(<first>)-v(<second>)`, and the second prompt says so. The
answer below was written on 2026-11-23, when it was second minus first; read its order
the other way round.

**Alt-Shift-D in the Cadence profile.** Press it on the schematic, click the first net,
click the second: the trace *second minus first* is plotted in the session's waveform
viewer at the second click, and the mode is over. The status line says which step you are
on. ESC before the second click cancels. The command is
`ase::plot_difference_for_current ?analysis?`, beside Ctrl-4's
`ase::direct_plot_for_current`, and the mode is Direct Plot's click mode in a third
flavour, so a descend between the two clicks keeps the first net.

**Which analysis.** The word after the command: `tran`, `ac` or `dc`. The key's line in
`src/cadence_style_rc` carries `tran`. The analysis is read from the session's results
file, never from what the viewer shows; the viewer is switched to it. If the results do
not hold the word's analysis and hold exactly one of the three, that one is read and the
CIW says so; if they hold two others, or none, nothing is plotted and the sentence names
what they hold. A key of your own for AC or the DC sweep is one of the two commented
lines under the Alt-Shift-D line, uncommented.

**Why the AC text is long.** An AC database stores each node as a magnitude column
`v(net)` and a phase column `ph(net)`, and the expression language has no complex type.
`vf(b) - vf(a)` therefore translates to the difference of the two *magnitudes*. For two
nodes of the same magnitude a quarter turn apart that is zero, while the voltage between
them is not. So for AC the trace is built from the real and imaginary part of each
voltage (`re()`, `im()` over magnitude and phase), which gives the magnitude of the
complex difference. That is the same kind of curve the viewer draws for one AC net. Row
PT5 of `tests/headless/test_ase_plot_difference_1727.tcl` holds both numbers side by
side.

**What to expect afterwards.** The trace is an expression trace, like one plotted from
the Calculator, with one difference: its legend shows the difference written out with its
two nets, `v(<second>)-v(<first>)` (for AC, inside `mag()`), each net spelled as a Direct
Plot of it is; the vector behind it keeps the viewer's own name (row GI1 to GI6). It
keeps drawing when the results are loaded again (issue 1734, fixed 2026-11-23): a Direct
Plot, a second difference and a re-run each leave it reading second minus first, on the
new run's numbers after a run (rows GA2, GS3, GJ1 of the suite read its values off the
readout bar). Two things leave it empty, each with one sentence in the CIW that names the
trace and says what to do. A run whose result lacks one of the two nets: save the net and
run again, and the trace draws again (rows GJ3, GJ5). And a viewer switched to another
analysis than the one the difference was computed on, which is what the AC or DC-sweep
key does after Alt-Shift-D, and what Alt-Shift-D does after one of them or when it falls
back: the transient's difference is not drawn from AC columns, and draws again when the
viewer is back on the transient (rows GU4, GU5, GV2). Under the destination Replace, the
plot a finished run makes empties the target subwindow, a difference in it included:
nothing is said of a trace that plot removes, and one `u` in the viewer brings it back,
drawing on the data the viewer then has (rows GG1 to GG5, GG10), also when a second
difference was plotted in between and computed into the same vector name (rows GG14 to
GG16). Under Append, or in
another subwindow or tab, the difference stays (rows GG6, GG7).

---

## Q99. I loaded a results file from the Waves menu and then asked for the operating point. Why did I get noise totals before, and what happens now?

- **Asked:** 2026-11-21
- **Project state:** branch `fluid-editing`, the overnight batch of 2026-11-21, item 02
  (issue 1657, "The two items that were open", item 2).

**A read that names no analysis takes the file's first plot, and in an ASE-L run with a
`noise` row and device operating-point numbers that first plot is the noise totals, which
read back as type `op`.** The table that read stores is typed `op` and holds
`v(onoise_total)` and `v(inoise_total)`. The registry does not read a file it already
holds under the type asked for, so a later request for the operating point was shown that
table: no node voltage annotated, and `vdc(out)` not evaluable.

**Now the table is marked when it is stored, and a request that names `op` reads the file
again.** `xschem raw read <file> op`, `xschem raw select <file> op`, `xschem annotate_op`,
the annotate chords of the Cadence profile and the Calculator's `vdc()` each get the
operating point, in the same registry slot. A file with no noise totals is never marked,
and for it nothing changed.

- **What still shows the totals**, because it asks for no read: `xschem raw switch`,
  `xschem raw switch_back`, a `xschem raw select` or `results::select` with no type, and a
  graph that loads its own file. Name the analysis, or annotate, and the operating point
  is read.
- **A noise-only run** (no operating point in the file) still annotates its totals.
- **To see whether a table is such a one:** `xschem raw totals_as_op` answers 1.
- **A script that only wants the loaded table back as it stands** says
  `xschem raw read <file> op -asis`.
- Rows: band M of `tests/headless/test_raw_ascii_point_bounds.tcl`.

---

## Q98. The Options sheet's deck preview lists `OP BLOCK` last on one bench and first on another. Which is right?

- **Asked:** 2026-11-21
- **Project state:** branch `fluid-editing`, the overnight batch of 2026-11-21, item 02
  (issue 1657, "The two items that were open", item 1;
  `doc/claude/specs/ase_l.md`, "The Options sheet's deck preview").

**Both: the preview now lists the per-analysis groups in the order the deck will run
them.** When device operating-point numbers are saved and another analysis is enabled,
the ngspice deck runs the operating point behind the other analyses (the device requests
must stand right before the last analysis, or every later analysis records them again),
and the preview shows `OP BLOCK -- runs last in this deck` under the other
groups. An `sp` row still runs after it; the heading then reads `OP BLOCK -- runs after
tran in this deck` and the `SP BLOCK` group stands below it. With the Save All tick off,
with the operating point as the only analysis, or with the one-line form of the device
requests forced by a script (`ase::op_tier_force_set b`), it runs first and is listed
first. Until 2026-11-22 the preview always listed it first.

- **Before a netlist exists in this session** the order is not settled: it depends on the
  netlist the run will write. The preview then lists the operating point first and says so
  in one line: *the op analysis runs after tran when device operating-point numbers are
  saved; that is settled when the netlist is written*. Press Netlist (or Netlist and Run)
  and the open sheet repaints in the deck's order. The same line is shown when the netlist
  on disk is not the one this session wrote last (another session's netlist, an edit by
  hand, the schematic window's own Netlist command; the sheet reads the file again when it
  gets the keyboard focus) and when it was written while the operating point was switched
  off: the next netlist is what settles it.
- **Why it matters:** an option that cannot be put back after its analysis stays in force
  for whatever runs after it. Its note now names those analyses, or says none runs after.
- **Each group is headed by its analysis** (`TRAN BLOCK`, `NOISE BLOCK`), two spaces in.
  Under the four slot headings a line that stands four spaces in is a line of the deck,
  or `(nothing)` for an empty slot; the lines under `not delivered` stand four spaces in
  too and are notes about an option, not deck lines.
- Rows: `tests/headless/test_ase_optsheet_1441.tcl` PV12 to PV18, UI25 to UI30;
  `tests/headless/test_ase_core.tcl` RO12 to RO18;
  `tests/headless/test_ase_effective_1442.tcl` DK10c to DK10f.

---

## Q97. I press a key with the pointer over the waveform viewer and get "View is Read Only", or nothing. Which window does a key go to?

- **Asked:** 2026-11-21 (the user's report was Ctrl-Shift-M in the viewer)
- **Project state:** branch `fluid-editing`, overnight batch of 2026-11-21,
  items 03 and 03b (`doc/claude/overnight_batch_2026_11_21/`).

**With the pointer over a viewer's plot the key is the viewer's, whichever of
three windows has the keyboard.** It does what the guide's key tables say:
Ctrl-Shift-M flips the plot mode, `a` and `b` place the cursors, `m` drops a
marker, and a schematic editing key does nothing. The three windows: the
viewer's plot (after a click there); the viewer's own window, which is where
an open or a raise leaves the keyboard on a desktop that activates the viewer;
and a schematic window (after Alt-Tab, after a click on the task bar, or
because the desktop left the keyboard there when the viewer opened). A viewer
that has just opened needs no click.

- **Why it used to fail.** xschem's engine runs a key in the window the
  POINTER last entered, and Tk delivers a key to the window that has the
  FOCUS. With the focus in the schematic and the pointer in the viewer, the
  key went through the schematic's canvas and ran in the viewer as the
  schematic command it is: the schematic's move for Ctrl-Shift-M, hence the
  box. And a viewer that had just opened held the focus on its toplevel, where
  no viewer key is bound at all.
- **What changed.** A key typed in a schematic window is handed to the
  viewer's own key bindings, with the pointer's place in the plot, while the
  viewer is the window xschem is working in (the pointer came into its plot
  last, or it has just opened) and the pointer is still in the viewer's
  window. It is caught twice: by a binding tag that stands first on every
  schematic canvas (it also catches the keys a profile binds on the canvas
  itself, like the Cadence profile's `i` and `q`, which never reach the
  engine), and by a guard at the top of the engine's `callback()`. A key typed
  while the viewer's own toplevel holds the keyboard is handed over the same
  way while the pointer is over the plot, by a binding tag on that toplevel.
  None of this moves the keyboard focus, so the schematic's keys are the
  schematic's again once the pointer is back in its drawing area. The open
  itself is as it was: it leaves the keyboard on the viewer's toplevel. (The
  first build of item 03b had the open give the plot canvas the focus. With
  the keyboard in xschem that made the keys typed next over the schematic
  viewer keys, Clear All among them, each time a finished run brought the
  viewer to the front; the repair of the same day took it back.)
- **What did not change.** (1) A key typed into a window that is no drawing
  window (ASE-L, the Calculator, the Signal Browser's search box) belongs to
  that window, for as long as that window holds the keyboard. One case here
  DID change. A viewer that opens or is raised (auto-plot after a run) takes
  the keyboard to its own toplevel, as it always did, away from a field the
  user was typing in. The characters typed next were dropped before the
  item. Now they run viewer shortcuts when the pointer rests over the plot
  (measured by the item's checker: `e` removed an empty strip); with the
  pointer anywhere else, over the search box included, they are still
  dropped (row KM23). Click in the field to go on typing. (2) With the
  keyboard focus on a viewer's plot, the key stays
  with that viewer wherever the pointer is: over a schematic, or over another
  viewer. (3) xschem changes its working window only when the pointer ENTERS
  a drawing area. So a viewer stays the working window while the pointer
  rests on a title bar, a menu or the desktop after it was last in the
  viewer, and a viewer that has just opened is the working window while the
  pointer still rests over the schematic it was over. A key typed in the
  schematic then still runs in the viewer, and an editing key brings up "View
  is Read Only". Move the pointer into the schematic's drawing area, or out
  of it and back in if it never left. A click there cures it only where the
  window manager makes the pointer leave and re-enter around the click:
  openbox on the test display does, a display with no window manager does
  not, and the Windows X server is not measured. (4) A pointer that goes from
  a schematic straight onto a viewer's Signal Browser or bars, without
  crossing the plot, does not make the viewer the working window.
- **Where.** `doc/claude/specs/waveform_viewer.md`, "A key that came through
  another window"; `wviewer::foreign_key`, `wviewer::key_door`,
  `wviewer::top_key` in `src/wave_viewer.tcl`;
  `viewer_takes_foreign_key()` in `src/callback.c`; rows KM14, KM16 to KM23
  and G1f of `tests/headless/test_wave_viewer.tcl`. User guide:
  `doc/waveform_viewer_guide.html`, the note at the head of section 9.3 and
  the first rows about keys in section 12.

---

## Q96. I double-click a wire three times and press Delete. Are the wire labels deleted with the net now? What is left behind?

- **Asked:** 2026-11-21
- **Project state:** branch `fluid-editing`, the overnight batch of 2026-11-21, item 04
  (`doc/claude/specs/dblclick_connected_select.md`, "Ruling of 2026-11-21").

**Yes: under the Cadence-style profile the double-click grow now takes the wire
labels with the wires.** Each double click on the same object selects one more
ring of touching wire segments (the third one the whole touching net) and, with
them, every net-name label whose pin touches one of the selected wires. Delete
after the third double click removes the net and its labels. `xschem
select_grow_connected x y` and the form without coordinates do the same.

- **What counts as a wire label.** A symbol of type `label` that is not a global:
  `lab_pin` and `lab_wire` (what the `l` key, `xschem net_label` and the Space-key
  pin stubs place), and also `lab_generic` and `bus_connect`. A locked label is
  taken like a locked wire. The test is the `global` attribute and nothing else, so
  the power symbols of the gschem import library (`vdd-1`, `gnd-1` and their kin
  under `xschem_library/gschem_import`), which are `label` symbols that carry no
  `global`, are taken and deleted like a wire label.
- **What is still left, on purpose:**
  - **power symbols** (`vdd`, `gnd`, anything whose `global` says `true` or
    `ground`), **ports** (`ipin`, `opin`, `iopin`), **probes**, `lab_show`, bus
    taps and **devices**. The older one-shot (Shift-RMB, Ctrl-RMB, `xschem
    connected_nets`) takes ports and probes as well; the double click does not.
  - **a label of the same name on another island.** The grow follows copper, not
    names. For the whole named net use Ctrl+Alt+Shift+LMB (`xschem
    select_same_net`).
  - **a label that sits directly on a device pin with no wire under it**, when you
    double-click the device: the rule is about wires.
    (Changed 2026-11-25: that label is taken now, Q109.)
  - **a wire that only crosses** a selected wire without sharing an end point,
    even when a label sits on the crossing: the label is taken, the crossing wire
    is not.
- **A label on the joint between two wires** belongs to both, so it is selected
  as soon as either is. A Delete after one or two double clicks can therefore
  remove the label of a wire that stays.
- **What else differs from before, besides the labels being selected:**
  - `q` (Edit Properties) after a double click on a WIRE that took a label now
    opens the label's form, not the wire's: Edit Properties prefers an instance in
    a mixed selection. Click the wire once and press `q` for the wire's form.
  - ALT-R / ALT-F right after the grow turn each selected label about its own pin,
    so the labels stay put while the wires turn (they used to ride the wires).
    A move, a drag and a copy keep the labels on their wires.
  - an action log recorded earlier replays with the labels selected too.
  - a pin stub the Space key drew upward or to the left can be clicked and
    double-clicked like any wire. Until 2026-11-22 it was stored end-first: a click
    on its middle picked nothing, a double click there selected nothing, and three double
    clicks on its device followed by Delete left that stub and its label behind,
    until the sheet was saved and opened again. (`add_pin_stubs()` now stores the
    stub in order.)
    A file that holds such a stub is put in order when it is opened, and since
    2026-11-22 also when it is merged or pasted (`merge_wire()`): before, a script
    that merged it and dropped the pending placement with `xschem unselect_all`
    was left with the stub as the file wrote it.
- **The stock profile is unchanged:** without `cadence_compat` a double click
  still opens Edit Properties.

Rows: `tests/headless/test_dblclick_connected_grow.tcl`, bands L (the command, both
arms of the regression) and G (the gesture, display arm). The command takes the
labels under either profile; only the double click is tied to `cadence_compat`.

---

## Q95. In ASE-L's Select On Design I can only pick nets. How do I save the current into a pin of a transistor, a resistor or a block?

- **Asked:** 2026-11-18
- **Project state:** branch `fluid-editing` at `d36cb429e`, plus the work of
  issue 1724 (`doc/claude/issues/1724-*.md`): the pin pick, the ellipse on a
  picked pin and the Calculator's pin pick.

**Click on the pin itself.** In ASE-L choose Outputs → To Be Saved → Select On
Design (or To Be Plotted, or From Design… in the Add Output dialog), put the
cursor on the pin of the device and click. A row such as `i(xm1:d)` appears in
the Outputs pane, in the Saves tab, with Save ticked, and a thin green ellipse
appears round the pin. After the next run the current into that pin is in the
results, and the row plots like any other.

- **What counts as "on the pin".** The small square at the end of the device's
  lead, or the lead beside it: the pointer within the small on-screen distance
  that selects a pin in the editor (about a dozen pixels), and never more than
  10 schematic units from the pin's point. The square itself is the pin at any
  zoom; zoomed far in, the lead beyond it is the pin only as far as that
  on-screen distance reaches. **A click on a wire is always the wire's
  voltage**, also right next to a pin, a pixel beside the wire, and at any
  zoom: on a wire, only the pin's own small square is the terminal. A click on
  the body of a voltage source or an ammeter is its current, as before. It is
  the mouse pointer that counts, not the snapped crosshair. Options → Enable
  pin selection does not have to be on.
- **The prompt tells you before you click.** While the mode is up, the prompt
  at the bottom of the schematic window ends with the pin a click would take,
  for example `select outputs on design — pin R1:P (terminal current)`. Over a
  wire, a net label or empty canvas it shows the mode's words alone. It names
  a pin only while the pointer is in the window the mode is on: if you have a
  block open in a second window, a click in the window without the prompt is
  an ordinary editor click. Do not go by the outline the editor draws under
  the pointer: on a pin with a wire ending on it, that outline is the wire.
- **Where two devices touch**, pin on pin with no wire between them, click the
  lead or the body side of the device you mean. The side of the shared point
  the pointer is on chooses the device, and the CIW says which pin the click
  took. Two blocks placed edge to edge work the same way: click on the side
  of the block you mean, whatever the number of pins on each.
- **A net label near a pin.** The pin of a net label or of a port, on its own,
  is the net's voltage. Where a label sits directly on a device pin, the
  device's terminal wins at that point and close to it. A label that is only
  near a device pin behaves the same way where its text reaches within the
  pin's range. For the voltage there, click a wire of the net, or the label's
  text more than 10 units from the pin.
- **The ellipse.** Each pin you pick gets a thin green ellipse, taller than
  wide. The ellipses go away when you leave the mode with ESC. Key `0` (clear
  all highlights, in the Cadence-style key profile; Shift+K otherwise) removes
  the ones in the window you press it in, and in a window or tab you opened
  from it by descending into a block (or the other way round); click a pin
  again to get its ellipse back. Pressed while you are in the middle of
  drawing a wire or of another gesture, it clears only the window you are in;
  press it again after the gesture for the other one. Rows that were already
  in the Outputs table
  when you entered the mode are not marked. The green is drawing layer 16's
  colour: a light green in the dark colour scheme, a darker one in the light
  scheme. A pin picked under To Be Plotted gets this same green ellipse; its
  waveform, plotted after the run, has whatever colour the viewer gives it.
  Only Direct Plot (below) draws the ellipse in the colour of its trace.
- **A double click is two clicks.** Both presses are picks; the second says
  `already queued`. The editor's own double click does not run while the mode
  is up.
- **A click whose hand moves is still one click.** The pick is taken where
  you pressed. No selection rectangle starts, and what you had selected
  before entering the mode stays selected.
- **A window you open while the mode is up** (Ctrl-N in the Cadence-style key
  profile, for example) is an ordinary editor window: clicks there select as
  usual, and ESC there does not end the mode. End the mode with ESC in the
  window it is on.
- **Another design's tab.** The mode stays up while you look at another tab.
  A click on a sheet that is neither the session's design nor a block below it
  queues nothing and says `ase: nothing queued — this window shows neither the
  session's design … nor a sheet below it; switch to that design's window or
  tab and click there`. A block you opened from the design, in a new window or
  a new tab, still picks.
- **Leaving the mode.** ESC ends it. So does closing the schematic window it
  is on (the CIW says the mode was dropped), and so does pressing a selector
  in the Calculator: the outputs you queued stay. In Direct Plot, closing
  that window throws the queued traces away: the CIW says how many were not
  plotted, and the colours their clicks left on the schematic stay until you
  clear the highlights. Press ESC instead to plot them.
- **What the row is called.** It is the simulator's own name for the current
  into that pin, `i(<instance>:<terminal>)`:

  | you click | the row |
  |---|---|
  | the drain of a sky130 `M1` (netlisted as the subcircuit `XM1`) | `i(xm1:d)` |
  | pin `P` of the resistor `R1` | `i(r1:n1)` |
  | the anode of the diode `D1` | `i(d1:a)` |
  | pin `in` of your block `x1` | `i(x1:in)` |
  | that drain again, picked inside the block `x1` | `i(x1.xm1:d)` |

  A bare MOSFET's terminals are `d g s b_tj`, a bipolar's `c b e`, a diode's
  `a c`. Any other plain device is numbered along its netlist line: `n1`,
  `n2`. For a PDK device or a block (anything netlisted as `X…`) the terminal
  is the port name on its `.subckt` line, which is not always the symbol's pin
  name: pins `M`, `P` and `B` of a sky130 poly resistor come back as `r0`,
  `r1` and `sub`. A port named with a number (`.subckt opa 3 2 7 4 6`) works
  like any other: the row is `i(x1:3)` and ASE-L writes the port's position
  into the deck.
- **Where ASE-L finds the `.subckt` line.** In the netlist it last made for
  the design (while the sheet has not changed since), in the device's own
  `device_model` attribute, in the files under Setup → Model Files, and in the
  model files that netlist names with `.lib` or `.include`. So if your models
  are named on the sheet itself, netlist or run once from ASE-L before
  picking. Do not add that library to Model Files as well: the deck would load
  it twice, and ngspice aborted on that when it was tried with the sky130
  library. If the line cannot be found, the click uses the symbol's pin name
  and says so, with what to do: netlist the design from ASE-L (or run), or
  name the model file under Setup → Model Files, then pick again. If ASE-L
  finds more than one `.subckt` line of that name and their ports differ, it
  does not guess which one the simulator will use: it says so and asks you to
  leave one definition.
- **The sign.** Positive is current flowing into the device at that pin. Each
  pin of a two-terminal device has its own row. A voltage source's own current
  `i(v1)` is the current into its first pin, so it is the negative of the
  current into its second pin.
- **To read it as a number**, add a row such as `idc(xm1:d)` under the
  Measures tab (the Saves tab has no Value column). It needs neither box
  ticked: every terminal a Measures row or an enabled measurement reads is
  asked for.
- **What the simulator must support.** ASE-L writes a line
  `.probe I(<instance>,<pin>)` into the deck. An ngspice with terminal-current
  probes measures any pin this way: every terminal of a PDK transistor, a pin
  of a block. To check yours, look in the simulation log of such a run for the
  line `ASE-PROBE-VERSION 1`. The ngspice fork's `ver_53` branch has it. If
  your schematic already carries the same `.probe` term in a code block, ASE-L
  does not write it a second time.
- **With an older ngspice** (the log says `ASE-PROBE-VERSION 0`) the run still
  goes ahead. Only pins of devices on the top sheet that are not subcircuits
  are measured, such as a plain resistor or a source. For every other pin
  ASE-L says so, and what to do: `ase: <program>, the simulator this run
  started, cannot save the terminal current i(x1.x1:diffout): it saves
  terminal currents only on top-level devices that are not subcircuit
  instances.` followed by which simulator you have registered can and where
  to pick it -- `ng_w_stb and ver_53 can — pick one under Setup > Simulators…
  and run again.` -- or, when ASE-L has not tried one of your registered
  simulators yet, which, and that the next run finds out (`ver_53 has not
  been tried yet — the next run finds out whether it can, or select it under
  Setup > Simulators…, press Edit… and then Detect.`) -- or, when none can, to
  register a build that does or to place `ammeter.sym` in series and click its
  body.
  `<program>` is the file that started when no simulator is picked
  (`/usr/bin/ngspice`), and the picked entry with its file otherwise. Once ASE-L has measured the program
  (it does at the first run) the same is said before a run starts, and when
  you pick such a pin under Select On Design; Direct Plot says it in place of
  "pick it … and run again", and once you have picked a simulator that can it
  says so (`ver_53 is picked now — run again.`). A click speaks about the
  simulator of the ASE-L window it was made for, also when another window ran
  last. The Simulators window's line for such a program
  names the gap too: `… except … terminal currents of subcircuit pins or of
  devices inside subcircuits.`
- **If a run stops converging after you picked a pin.** The simulator puts a
  zero-volt source in series with a measured pin. On a circuit that only just
  converges that can stop a transient that ran before (`Timestep too small`);
  an ammeter at the same pin does the same. ASE-L then says `ase: this run did
  not converge, and its deck asked for <N> terminal current(s) …`. Untick
  those rows and run again to see whether they are the cause. ASE-L says this
  only when the simulator's log shows a convergence failure, so a healthy run
  that you stopped yourself is not told it. One case gets no such note: a
  bench whose only analysis is a transfer function can finish although its
  operating point failed. If its results look wrong, look in the simulation
  log for `The operating point could not be simulated successfully.`
- **Direct Plot** (Results → Direct Plot, Ctrl-4) plots a pin's current only
  if the last run saved it, because Direct Plot does not change the deck.
  Otherwise the click says the terminal current is not in this session's
  results: pick it under Outputs → To Be Saved → Select On Design and run
  again. On the pin of a voltage source or an ammeter the click plots the
  source's own current instead, as a click on its body does. On the source's
  second pin that trace is the negative of the pin's own current, and the CIW
  says so; on a control pin of a controlled source the CIW says the trace is
  not that pin's current (place an ammeter for it); where another device's
  pin is on the same point, the CIW names it and says the click took the
  source's current. A pin whose current is plotted
  gets an ellipse in the colour of its trace, which stays after ESC, like the
  colours on picked wires, until you clear the highlights (key `0`). If a
  later run replaces the viewer's traces, the ellipse still has the old
  colour; clear the highlights and pick again.
- **Which analyses.** The current is in the operating-point, DC, AC and
  transient results. It is not in noise, transfer-function, pole-zero or
  sensitivity results, nor in a DC sweep over a design variable. After a run
  that made only noise, transfer-function, pole-zero or sensitivity analyses,
  with or without a DC sweep over a design variable beside them, the CIW
  names the terminal rows that have no value for that reason and says which
  analyses to enable.
- **An instance array or a bus pin** is several currents. The Select Bus Bits
  dialog opens and you choose which.
- **When the click is refused** it says so in one line, `ase: cannot name the
  terminal current of <instance> pin <pin> — <reason>; place an ammeter
  (ammeter.sym) in series`. That happens when flat netlisting is on; when you
  have descended through a block instance that carries a `spiceprefix`; when
  the symbol's netlist format does not put that pin on its line exactly once;
  and for a subcircuit with a format of its own, or a `spice_sym_def`, whose
  `.subckt` line ASE-L cannot find, finds twice with different ports, or
  finds with too few ports.
- **A name the simulator cannot take.** If the name of the instance or of the
  port holds a character such as an equals sign, a dollar sign, a quote or a
  brace, the click queues nothing and says `ase: nothing queued for <instance>
  pin <pin> — its current would be the row '…', and a terminal-current row
  cannot hold …; rename the instance or the port, or place an ammeter
  (ammeter.sym) in series`. Rename it, or use an ammeter. A block's port
  whose name ends in a backslash is refused the same way; the line then shows
  a blank where the backslash is and names a blank as the character. The
  remedy is the same: rename the port, or use an ammeter.
- **A typed row.** You can type `i(x1.xm1:d)` yourself. A name holding `;`,
  `$`, `=`, `'` or a brace is not read as a pin's current; with Save ticked
  ASE-L refuses that row by name before the run. An expression row that reads
  a name holding `=`, `'` or a brace does not stop the run: its Value says
  that name is unknown.
- **In the Calculator.** With `it`, `if`, `idc` or `is` armed, a click on a
  device pin inserts that pin's current, if the loaded result holds it, and
  the prompt on the schematic window names the pin under the pointer. The
  Calculator cannot ask the simulator for a current. One that is missing has
  to be picked in ASE-L under Outputs → To Be Plotted → Select On Design, and
  the run repeated: the Calculator reads what the waveform viewer has loaded,
  and a run loads its results there when it plots something. On the pin of a
  voltage source or an ammeter you get the source's own current when the
  pin's is not there; on the source's second pin that is the negative of the
  pin's own current, and the Calculator says so (on a control pin it says
  the current inserted is not that pin's). Pressing a selector ends
  Select On Design if it is up, and entering Select On Design cancels a
  selector that is waiting for its click.
- **In the waveform viewer's Signal Browser** a pin's current is listed under
  a node named after its device, as `d:i`, `n1:i` or, for a block's port,
  `in_p:i`. "Descend to here" on that node takes the schematic to the sheet
  the device is on and selects the device. If a block has a port and a
  voltage source inside it with the same name, both currents are listed under
  that block with the same label; hover a row to see its full name.
- **Not there yet.** Nobody has looked at any of this on a real screen. The
  ellipses are not drawn in SVG, PostScript or PDF exports. In the Calculator,
  after a single click has inserted a net or a current, a second quick click
  goes to the editor (a double click there opens the editor's property
  dialog, or selects the net under the Cadence-style profile). The pick mode
  of the Results Display Window (keys 1 to 4) can still be up together with
  Select On Design or a Calculator selector. The status bar of the schematic
  window then shows the prompt of the mode you entered last, and that is the
  mode your clicks go to. Leave them with ESC on the schematic, once for
  each mode. ESC pressed in the Results Display Window ends that window's
  mode only, whichever mode you entered last: the other mode stays up, with
  its prompt on the status bar, and ESC on the schematic leaves it. That
  ESC in the Results Display Window can move the keyboard to the schematic;
  click in the Results Display Window again before you use the keyboard
  there. If you
  press a Calculator selector again, or close the Calculator, while the
  Results Display Window's mode is on top of it, that mode stays up: press
  ESC on the schematic to leave it. The same holds when you close the ASE-L
  window with that mode on top of Select On Design. After such a selector
  press the keyboard is on the schematic, so click in the Calculator's
  buffer before you type there again. If your design is in a tab other than
  the first and another xschem window is open, the first tab can come to
  the front when you enter Select On Design or press a Calculator selector.
  Click your design's tab and go on: Select On Design is still up, and a
  click on the wrong sheet queues nothing. A Calculator selector is
  cancelled by a click on the wrong sheet, so press it again after you have
  clicked your design's tab. In a session
  with only an operating point the Calculator may not see a newly saved pin.
  The other xschem checkout (`~/private/xschem-private`) does not have the
  feature.

---

## Q94. Selected objects now get a solid box. How do I get Halo back, or Bright without the box?

- **Asked:** 2026-11-15
- **Project state:** branch `fluid-editing` at `e6b38ba83`, plus the selection-look
  batch (`doc/claude/selection_look_batch/`), whose stage A7 added **Bright with
  box** and made it the default.

**Pick the look from the menu: View → Selection look.** It has four entries:
Classic, Bright, Bright with box (the default) and Halo. The menu applies your
choice at once.

- **To keep a look across sessions,** add one line to your rc file:
  - `set selection_style bright` for Bright without the box;
  - `set selection_style halo` for Halo;
  - `set selection_style classic` for the old look.

  For an installed xschem the rc file is `./xschemrc` in the directory you start it
  from when there is one, and `~/.xschem/xschemrc` only when there is not. Run from
  the source tree, xschem reads neither, so put the line in the file you start it
  with `--script` (for the PDK launchers, `<pdk>/cadence_style_rc`).
- **Typed in the command window** instead of picked from the menu, the choice
  takes effect on the next redraw.
- **Halo's text.** In Halo, a selected object's text keeps its own colour, with a
  thin selection-colour band around the letters. For plain selection-colour
  letters instead, also add `set selection_text_style colour`.
- **The box** is the hover outline's box (the dashed yellow one), drawn solid in
  the selection colour and as wide as `hover_highlight_width`. On a wire or line
  the box lies on the bright stroke itself: at the default width of 1 it does not
  show there, and at 3 or more it shows as a band along the stroke.

---

## Q93. Why did `tb_bandgap` give a different answer every run, and why did `test_ase_optier_0963` flake? Is ngspice broken?

- **Asked:** 2026-11-11
- **Project state:** branch `fluid-editing` at `4e05016b4`. **Fixed since:** an
  ordinary run's deck gets `.options seed=1` (`ase::run_seed_line` in
  `src/ase.tcl`, written by `render_deck` after the bench's own option rows, and
  shown in the options preview with a note). It is skipped when the bench sets a
  seed itself, and for a campaign shard. A seed in the user's own netlist needs
  no test: ngspice keeps the first `.options seed` it reads, and the netlist
  comes first. Suite `tests/headless/test_ase_run_seed.tcl`. Blog version:
  `doc/claude/blog/tt-mm-is-a-monte-carlo-trial-xschem-ase-l.html`.
- **Read with it (issue 1920, 2026-12-05):** "each run is a new sample" below was measured
  on the distribution's ngspice 45.2, which seeds itself from the process id. A build that
  seeds its start-up stream from a fixed value, which the user's own build is, draws the
  same sample on every run of a deck with no seed. The default seed line is written for
  both; what a campaign with no seed is told is worded for both
  (`doc/claude/specs/ase_l.md`, "What ASE-L says about a run with no seed"). Since
  2026-12-06 a campaign with no Seed carries the same default, counted on from point to
  point, so its points draw differently and repeat on both kinds.

**Every ordinary run of a `tt_mm` sky130 bench is a fresh Monte Carlo trial.**
ngspice is not broken; the gap is between how ngspice and sky130 do mismatch and
what an ADE user expects from an ordinary run.

- **Where `tt_mm` comes from.** The bench came in with the open_pdks sky130
  example libraries (`4ac38ae7e`, 2026-07-20). Its corner symbol says
  `corner=tt_mm`, and the ASE-L migration carried that into
  `sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/ngspice_state1/tb_bandgap.state`
  as `section tt_mm`. Seven bundled sky130 benches use it: `tb_bandgap`,
  `tb_bandgap_opamp`, `test_comparator`, `lvnand`, `srlatch`, `sky130_mismatch`
  and `montecarlo_mismatch_sim`. The private repo carries the same states.
- **What it means.** In `sky130A/models/libs.tech/combined/sky130.lib.spice`,
  `.lib tt_mm` ("Typical corner with mismatch") sets `MC_MM_SWITCH=1`, so every
  device draws a random mismatch offset when the netlist is loaded. `tt` sets it
  to 0.
- **Why every run differs.** ngspice has no Monte Carlo analysis of its own;
  Monte Carlo there is "run again with another seed". ASE-L's deck sets no seed,
  so each run is a new sample. Measured on the test's own deck, 24 runs at once:
  the printed "Initial Transient Solution" differed in every run, mostly near
  0 V at noise level. One run started at a non-physical point (`x1.e2`
  −1.96e+08 V, `x1.minus` 6.1 V), and its transient died with "Timestep too
  small; time = 1.63211e-07 … trouble with node v4#branch". The deck's
  `$sim_status` check then prints `RUN-FAILED` and does `quit 1` before any
  `write`, which is exactly the suite's `NORAW rc={1}`.
- **What it is not.** It is not load or the full-run environment (that
  correlation was chance: two of the last four gates lost the draw), and not
  OpenMP (`OMP_NUM_THREADS=1` still varied, though the build links `libgomp`).
- **The proof.** `.option seed=1` before `.control`: six concurrent runs gave the
  same starting solution and byte-identical raws once the `Date:` lines were
  removed.
- **Cadence parity.** In Spectre, mismatch applies only inside a Monte Carlo
  analysis, so an ordinary run is repeatable. The user ruled (2026-11-11) that a
  `tt_mm` run must give the same result each time. A pinned seed gives one fixed
  mismatch sample, not the mismatch-free typical device; `tt` is that.

---

## Q92. Where are waveform measurements computed, and how does an optimizer that edits the netlist itself get them?

- **Asked:** 2026-10-22
- **Project state:** branch `fluid-editing` at `cf166befb`. This records the design
  discussion. **Built since** as ASE-L `Tools > Export for Optimizer…`
  (`ase::optexport` in `src/ase.tcl`, `src/optexport_measures.py`,
  `src/optexport_measures.tcl`; suite `tests/headless/test_ase_optexport.tcl`).
  Found while building it: ngspice **appends** to an earlier run's results
  (`set appendwrite`), so an optimizer that edits the deck in place and re-runs
  without deleting them gets Calculator rows from the first run and `.meas` rows
  from the last; `measures.py` refuses that (`MixedResults`, counted from the
  deck's own `PLOT`/`ASE-MEAS` echo lines). And the dataset limit below is
  narrower than it reads: only a postfix row honours `calc::eval_texts`'
  `dataset` argument, a verb answers from dataset 0 whatever it is passed
  (row OX8 of the suite is the tripwire). Blog version:
  `doc/claude/blog/where-waveform-measurements-happen-xschem-ase-l.html`.

**There are two kinds of measurement, computed in two places.**

1. **Outputs > Measurements rows are ngspice's.** `ase::backend::ngspice::meas_line`
   / `meas_block` write them as `meas` lines (or `let` for `param` and `cphase`)
   into the deck's `.control` block. ngspice computes them during the run and
   appends `name = value` lines to `<rundir>/<cell>_ase.meas`, which opens with an
   `ASE-MEAS` marker. xschem only reads that file back, through `ase::meas_parse`
   and `ase::meas_result`. The kinds on offer are in
   `ase::backend::ngspice::meas_kinds`: delay (`TRIG … TARG`), value at a point,
   when-crosses with an edge and edge number, the window statistics, `param`,
   `cphase` and Fourier. Campaigns (issue 1462) fill `index.tsv` from these files.
2. **Everything else is computed inside xschem.** That means every ASE-L Outputs
   row and every Calculator verb ngspice has no equivalent for (`cross` as the
   Calculator defines it, `riseTime`, `slewRate`, `settlingTime`, `overshoot`,
   `dutyCycle`, `frequency`, `bandwidth`, `gainBwProd`, `gainMargin`,
   `phaseMargin`).
   - The path: `ase::backend::ngspice::result_probe` → `result_probe_calc` →
     `calc::eval_texts`, then `calc::et_run` → `xschem raw read`.
   - The C reader `raw_read`/`read_dataset` (`src/save.c`) loads the whole
     analysis into `xctx->raw` as doubles.
   - Point-wise expressions go through `raw_add_vector` →
     `plot_raw_custom_data`, also in `save.c`.
   - The verbs in `src/calculator.tcl` pull the samples back with
     `xschem raw values` (`%.16g`) and do the crossing, interpolation and margin
     arithmetic in Tcl.
   - The Tcl layer's only door to the data is the `raw` arm of the `xschem`
     dispatcher in `src/scheduler.c`.
   - Outputs values are never written to disk: not to the state file, not to
     Saved Results. They are recomputed from the raw file every time.

**Why not a standalone Python `measures.py`?** It would be a second copy of the
raw reader, the expression engine and the Tcl measurement code. This tree has
already fixed edge cases in each:
- issue 1650, stateful opcodes carried across dataset boundaries;
- `riseTime`'s rail-crossing defect;
- `riseTime`'s end-pairing defect.

A copy would drift, and the optimizer and ASE-L would then disagree about a spec.

**Why not call just the measurement component?** Today it can't be called on
its own. The Tcl verbs reach data only through `xschem raw …`, which is C code
keeping its state in `xctx`. Carving it out would take three steps:
1. Build the raw reader, the expression engine and the `raw` arm into a Tcl
   extension, untangled from `xctx`, `annot_data_changed()` and the `my_*`
   allocators.
2. Move the measurement procs out of `calculator.tcl` (which also builds the
   window) into a file that loads without Tk.
3. Load both from Python's window-less `tkinter.Tcl()`.

It is feasible, but it refactors `save.c` for a small gain. Measured
2026-10-22: headless `./src/xschem --nogui --pipe -q --script <exit>` starts and
exits in **0.06 s, about 21 MB** (three runs, `DISPLAY` unset, throwaway HOME).

**The proposed shape** is `Tools > Export for optimizer`, which writes three things:
- the deck `render_deck` produces, with design variables marked, the `write <raw>`
  lines and the `meas` block kept;
- a manifest;
- a `measures.py`. It parses `.meas` for ngspice-native rows and runs
  `xschem --nogui --pipe --script measures.tcl <raw>` (`calc::eval_texts`) for
  Calculator-only rows, so its numbers match the Outputs pane by construction.

The export also lists which rows need the Calculator. Carve out the extension
later, behind the same `measures.py` interface, only if per-iteration startup or
running without xschem installed ever matters. Two limits to carry forward:
- `result_probe_calc` evaluates **dataset 0 only**. `calc::eval_texts` itself
  takes a `dataset` argument, so corners and Monte Carlo need it passed through.
- An optimizer that rewrites the deck must keep the `write` lines, or no raw file
  appears.

---

## Q91. Why did a tooltip with four green rows never appear on screen?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing`, issue **1384**'s repair pass — the
  RDW status-bar hint and its overflow tooltip.

**Because every row asserted a BINDING, and a binding is not a tooltip.** The
`<Enter>` script was correct, the string baked into it was correct, the arm was
taken only when the text was clipped, and `balloon_off` really removed it again.
Four rows said so. The user still got nothing, 3 runs out of 3.

Two things conspired, and both are general:

1. **The widget you are tipping may not be the size you measured.**
   `.statusbar.10` is packed `-side left` with no `-fill x`, so its width
   follows its text — 8 px blank, 471 px with the sentence. C blanks it on every
   canvas event. The pointer can only reach a status bar *from the canvas*, so
   it arrives at a label that is 8 px wide.

2. **Re-arming a tooltip cancels the show the pointer already queued.**
   `balloon` bakes its string in at bind time, so anything periodic that
   re-decides the tip must call `balloon_clipped` → `balloon_off` → `after
   cancel`. If the pointer is already inside, **no second `<Enter>` is coming**.
   A cache keyed on `winfo width` re-armed on every regrow and threw the show
   away, forever.

**The rule that falls out:** a periodic re-arm must cache on the *answer* (the
string and the clipped verdict), never on the pixels; and a row about a tooltip
must generate a real crossing, wait the real delay, and assert
`winfo exists $w.balloon`. The row that missed this warped the pointer and then
called `balloon_show` **itself** — no `<Enter>`, no 1000 ms — while its own
sentence claimed it went "through the real `<Enter>` and the real
`balloon_show`". That is this tree's oldest failure wearing a new hat: a row
that passes for an unstated reason will pass again for the wrong one.

**And the same shape says something about status-bar prompts generally.** The
answer to "C blanks my label on every event" is not a faster timer. It is a
private **binding tag** on the canvas, inserted after the widget's own tag: it
runs in the same binding invocation C blanked in, and Tk's geometry manager
does not run until idle, so the blank never reaches a relayout. Measured: an
80 ms re-assert alone left the sentence visible **16–40 %** of the time while
the pointer moved and swung the label's width at ~12 Hz; the tag makes it 100 %
with both widths constant, for about 1.3 ms of CPU per second of mouse
movement. `ase::ui::sod_prompt_pump` still ships the timer alone and still
carries the "at most a sub-frame flicker" claim — issue **1387**.

---

## Q90. How do I get operating-point numbers onto my schematic at all?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — the `op_param` batch
  closed, the five RDW items landed. Specs `doc/claude/specs/op_annotation.md`
  and `doc/claude/specs/op_param_lists.md`.

**Run an operating point, then press `6`.** Everything else on this page is a
variation on that one key.

In a PDK workarea that sources `cadence_style_rc` (sky130A, gf180mcuD,
ihp-sg13g2):

```
Tools > Launch ASE-L, then Run          ;# produces the .raw
6                                       ;# device OP blocks + branch currents
Alt-6                                   ;# add node voltages
Ctrl-6                                  ;# clear everything
```

`6` and `Alt-6` are **additive setters, not toggles** — pressing `6` twice
changes nothing and never removes voltages; `Ctrl-6` is the only off switch
(ruling 0614, `src/cadence_style_rc:379-381`). The press also loads this cell's
results if nothing is annotated yet — the ASE-L session's raw first, else
`$netlist_dir/<cell>.raw` — and says what it did on the held status line
(`utils/annot_mode.tcl`).

**Without the cadence profile** there are two stock menu doors that write the
same mask: `Waves > Op Annotate` and `Simulation > Graphs > Annotate Operating
Point into schematic` (`src/xschem.tcl:18080` and `:18523`, both
`annot_show | 3`). Both refuse unless this design has a bound ASE-L session, and
the refusal names `Tools > Launch ASE-L`. Inside an ASE-L window the same two
bits are checkbuttons: `Results > Annotate > Operating Point info` and
`> DC Node Voltages`, greyed until results exist.

To have it on from startup, `set annot_show 3` in `~/.xschem/xschemrc`.

---

## Q89. What do keys 1, 2, 3 and 4 do, and what is the Results Display Window?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — feature B of
  `op_param_lists.md` closed; `src/rdw.tcl`.

**They print one device's operating point into a window you can select and copy
from.** That window is the Results Display Window (RDW), and it exists because
the text has to be pastable into a design review — that is why it is a window
and not a line in the CIW.

Select exactly one device instance, then:

| key | what it prints |
|---|---|
| `1` | the **annotation list** — the parameters the sheet draws |
| `2` | the **summary list** — parameters computed but not drawn |
| `3` | **everything this run published** for that device |
| `4` | refresh: keeps the newest dump and clears the earlier ones |

Press a key with **nothing** selected and you get a pick mode instead: click
devices one after another, `ESC` ends it, and clicking selects nothing (it is a
read-only pick — `xschem instance_at`). With more than one object selected the
key refuses and says so, and changes nothing.

The digits are **cadence-profile only** (ruling D-2): inside that profile they
displace "toggle pin logic level", which survives as `xschem logic_set 0|1|2|3|4`.
In stock xschem, `Tools > Results Display Window` opens the same window
unconditionally, and the four digits are also bound on the window itself
(issue 1358) — so select a device on the canvas, click into the window, press `1`.

---

## Q88. What is the difference between the annotation list, the summary list, and "all"?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — `src/op_param_lists.tcl`,
  `src/rdw.tcl`; issues **1300**, **1353**, **1355**.

**Annotation = what the sheet draws. Summary = computed but not drawn. All = what
this run actually published.** The window words it the same way:

```
1  the annotation list      (drawn on the sheet)
2  the summary list         (computed, not drawn)
3  everything this run published (live from the simulator)
```

Lists 1 and 2 are stored per device class and are yours to edit. **List 3 is
never stored** — it is read back out of the raw every time, and a settings-file
row that names it is reported and skipped, because storing a list no simulator
published is invented data (ruling D-4).

Each block says which list narrowed it, in the past tense, so a paste carries its
own provenance:

```
Narrowed to the mos annotation list at this dump: 6 of 88 columns.
```

A key-3 block instead carries `Not everything the device has - only what this run
saved.` Today's ngspice cannot enumerate a device's full parameter set, so the
window states that as fact rather than implying completeness (ruling DD-1).

⚠ **The buttons act on the list the KEY selected, not on the block you are
reading.** Press `2` without re-dumping and the block still says `annotation`
while Delete acts on `summary`. The line above the pane is the present-tense
statement of which list the buttons are on — that gap is issue **1355**, and it
is why the line exists.

---

## Q87. How do I change which parameters are shown — and does that change what the simulator is asked to save?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — rulings DD-4, DD-6,
  DD-13; issue **1312**.

**Edit them with the RDW button column. And no — Delete never shrinks your deck.**

The working path is: press `3` over the device (so the pane shows everything the
run has), **click the row** you want, press **Add**. To remove one, press `1` or
`2`, click the row, press **Delete**. **Up** / **Down** reorder. **Save** writes
the settings file. `Add` is greyed on list 1 — an Add made from list 2 or 3 writes
the *annotation* list — and `Delete` is greyed on list 3.

**Display and deck are deliberately separate.** `op_param_lists::apply` writes the
annotation+summary union **plus this device type's own PDK declaration** into the
descriptor's `params`, which is what the `.save` cards are built from, and derives
the drawn set by filtering that. So a Delete takes a row off the sheet and the
simulator still computes it. DD-4 states the price out loud: *a user who deletes a
row to make the deck smaller does not get a smaller deck.* Saving an
operating-point parameter is measured free, so the cost is a slightly larger raw.

Adding a parameter the PDK never declared **does** widen the request — it enters
the union, so it gets a `.save` card.

⚠ **The sheet draws at most six rows**, whatever your list says (ruling D9b — IHP's
`vertical_npn` shipped sixteen). A seventh parameter is stored, saved and printed
in the RDW, and silently dropped from the drawn block. Lift the cap from an rc or
the CIW:

```tcl
set ::op_annot_max_rows 0     ;# no limit
set ::op_annot_max_rows 10    ;# or any other ceiling
```

---

## Q86. How do I make a change apply to just one device type instead of every MOSFET?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — ruling DD-2;
  issues **1310**, **1311**.

**Every Delete and every Add raises a scope dialog first: *this device flavor
only* versus *every device of this broad class*.**

Broad writes a `class` entry — the five shipped classes are `mos`, `resistor`,
`capacitor`, `diode`, `bipolar`. Narrow writes a `flavor` entry keyed on a
cell-name glob, so `*nfet_01v8_lvt*` can differ from the rest of the MOSFETs.
The dialog names the list it is about to change in all three states.

⚠ **One real limitation, and the button says so on screen: a narrow list does not
reach the drawn sheet yet — issue 1310.** It is stored, written to the file,
honoured by `op_param_lists::effective` and shown in the Results window; but the
schematic still draws the *class* list, because `op_annot` holds one descriptor
per `type=` token and two cells of that type share it. The success sentence ends
with "a per-cell display list cannot be expressed yet (issue 1310)".

When two globs of the same class both match a cell, **the first one in the file
wins** (ruling DD-8) — nothing ranks globs, because neither `sky130_fd_pr__*` nor
`*nfet_01v8_lvt*` contains the other. Reorder them by editing the file. Reaching
that ordering from the window is issue **1311**.

For a device type nobody mapped — sky130 ships `varactor`, `pwell_resistor`,
`high_precision_p`; IHP ships `inductor` and `esd` — the token is **its own
class**, which works. Group it with one line in the settings file:
`class varactor capacitor`.

---

## Q85. Where are my parameter lists saved, and do they survive a restart?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — rulings DD-3, DD-7;
  issues **1273**, **1380**.

**In `op_param_lists.conf` — and yes, as of `b0d19af9`.** Two tiers, read
user-global first, then project:

```
$USER_CONF_DIR/op_param_lists.conf     # normally ~/.xschem/
<pwd>/.xschem/op_param_lists.conf      # the project tier -- what Save writes
```

They are read back at startup by `src/xschem.tcl:17448`. Until that one line
landed, Save wrote a real file, reported the real path, and every later session
started with an empty store — issue **1380**, in the user's words: *"RDW claims
saved, and the file exists while Xschem still up. But, relaunch and: No such file
or directory."*

⚠ **The project tier is `[pwd]/.xschem/`, and xschem is normally launched from
`$HOME`** — so at the ordinary launch directory the two tiers resolve to the
**same file** and every design on the machine reads it back. Save says so when it
happens. Which directory ought to count as "the project" is issue **1273** and is
not settled.

The file is line-oriented **data and is never sourced** — no `source`, `eval`,
`subst` or `uplevel`; anything unrecognised is reported and skipped. That is
because the point of the file is to be shared with teammates, and a shared file
that is sourced is arbitrary code execution on whoever opens the project. It is
hand-editable:

```
version 2
class  varactor capacitor
param  class  mos annotation id  id  0
param  flavor mos *nfet_01v8_lvt* annotation gm gm 1
```

Save is a read-modify-write of that one tier: comments, blank lines and rows this
build does not understand come through verbatim (ruling DD-7).

---

## Q84. Why are some values blank?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — invariant I3;
  issues **0909**, **1272**.

**Because the raw names that column and the simulator did not compute it.** The
Results window prints exactly that sentence, once, whenever a block has a blank
in it.

A blank is never a `0`, never a fabricated number and never the previous run's
number (invariant I3). Three distinct things a row can be:

- **blank** — the column is in the raw, uncomputed;
- **`(did not converge)`** — the column *is* there and holds `Inf`/`NaN`. That is
  a result a designer wants told, not a gap;
- **absent from the block entirely** — the deck never asked for it.

If *every* row is blank, the usual cause is the deck: **ngspice publishes nothing
per-device unless asked**, and `save all` does not include `gm`, `gds` or `vth`.
Check the tick at `Outputs > Save All… > Save device OP parameters (gm, gds,
vth, ...)` in the ASE-L window — that is the exact path the annotation path
prints as its remedy (issue 0909). It defaults ON.

⚠ One honest caveat: an ASCII raw turns a NaN into a finite `0` before this window
ever sees it, so an empty `did not converge` bucket is **not** proof the run
converged, and no sentence in the window claims it did. (That is measured in issue
**1272** — the seam it names was fixed 2026-09-03; the ASCII encoding's own
lossiness, `nan` → `0`, is upstream of xschem and is not.)

---

## Q83. Why does my device show nothing at all?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — `rdw::_state_sentence`,
  `src/rdw.tcl:877`.

**There are five different silences and the window tells you which one you are
in.** None of them says "nothing found".

| what it says | what to do |
|---|---|
| `No simulation results are loaded.` | run, or load a raw |
| `...nothing has been published from them yet.` | annotate first — `Waves > Op Annotate`, or key `6` |
| `The loaded results are a tran analysis, not an operating point.` | an OP+TRAN run writes both to one file; reading the transient made it the current one |
| `<inst> has no operating-point descriptor...` | nothing is registered for this symbol type |
| `This run's raw holds no operating-point columns for <path>.` | the deck did not save them |

The fourth is the common one and it is not a bug: **no PDK in this tree registers
a capacitor, a resistor or a diode.** sky130, gf180mcu and IHP each register
`nmos` and `pmos`; IHP also registers `vertical_npn`. Clicking a mim cap can only
ever refuse.

On the schematic rather than in the window, the two first-run confusions — no
results file for this cell, and nothing on this sheet has a descriptor — are both
said on the held status line by the `6` press itself.

---

## Q82. How do I copy numbers out of the Results window?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — issues **1339**,
  **1344**; `rdw::copy`.

**Drag over the lines and press `Ctrl-C`, or right-click for `Copy` / `Select
All`.**

The pane is a real Tk text with `-exportselection 1`, so the X PRIMARY selection
works too (highlight, then middle-click into your document). `Ctrl-C` is bound on
the toplevel *and* on the pane, so it fires wherever focus sits inside the window,
and the right-click menu calls the same single proc.

Two behaviours worth knowing, both deliberate:

- **A `Ctrl-C` with nothing selected leaves your clipboard alone** and says so.
  It does not clear it — pressing the chord in the wrong window should not destroy
  what you copied five minutes ago.
- **A selection made in the status line** (which is where the settings-file path
  is printed after a Save) is copied too, not just the pane (issue 1344).

The block is shaped for pasting: line 1 is the Cadence-style path `M18:/x1/x1`,
line 2 is the raw's own device path — what you would type at an ngspice prompt —
then the numbers.

---

## Q81. Does this work with a PDK other than sky130?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — spec
  `op_param_lists.md` §2.2; `op_annot::register`, `src/op_annot.tcl:507`.

**Yes. Three PDKs ship registrations today, and any PDK can add one.**

| PDK | types registered | params |
|---|---|---|
| sky130 | `nmos`, `pmos` | `id gm gds vgs vth vds` |
| gf180mcu | `nmos`, `pmos` | the same six |
| IHP sg13g2 | `nmos`, `pmos` | the same six, but `{id ids 0}` — label `id`, raw parameter `ids` |
| IHP sg13g2 | `vertical_npn` | `ic ib gm go vbe vbc` |

**No PDK token appears in any code in `src/`** — sixteen files there spell
`sky130`, `gf180` or `sg13g2`, and every one of those occurrences is inside a
comment. That is the design: every PDK-specific *fact* lives in that PDK's own
`*_procs.tcl`, which calls `op_annot::register`:

```tcl
op_annot::register nmos {
  devproc sky130_op_devpath
  match   {*sky130_fd_pr/*}
  params  {{id id 0} {gm gm 1} {gds gds 1} {vgs vgs 2} {vth vth 2} {vds vds 2}}
}
```

`match` is a list of globs over the cell name and is why `type=nmos` can mean four
different things in one session (issue 0425). To change a list from an rc without
a restart — live on the next redraw:

```tcl
set d [op_annot::descriptor nmos]
dict set d params [concat [dict get $d params] {{vdsat vdsat 2}}]
dict unset d declared    ;# ⚠ part of the recipe, not optional
op_annot::register nmos $d
```

That `dict unset` is ruling DD-14 / issue **1315**: `register` deliberately
*preserves* an existing declaration (so the RDW's Save cannot destroy the PDK's
list — issue 1312), which means without the unset your new set is what runs and
draws while a later Reset restores the PDK's, silently.

---

## Q80. The numbers look stale, or they are from the wrong run. What do I do?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — issue **0684**,
  ruling D5-1; spec `op_annotation.md` §4.10.

**Press `6` again.** It is not a no-op: the press asks whether the database it is
painting from is still the file it was read from — path, `mtime`, `size` **and a
CRC32 of the file's own first and last 4096 bytes** — and if it is not, it takes
the stale one off and re-reads before painting anything. The fingerprint is the
third term on purpose: it comes from the file, so it sees a rewrite xschem did not
do, which is every rewrite that matters here (`src/op_annot.tcl:1397`).

Before issue **0684** both operating-point surfaces asked only *"is some database
attached?"*, took silence for consent, and repainted the previous run's
`id`/`gm`/`gds` for ever.

If you want to be certain, `Ctrl-6` then `6`. In the Results window, key `4`
clears every dump but the newest — the window accumulates blocks, so an old one
can still be sitting above the one you just took.

Four holes are known, filed and not silent:

- a same-second rewrite of identical size confined to the **middle of a file
  larger than 8 KiB** is still invisible — narrowed by issue **1255**, not closed:
  in a file of 8 KiB or less the whole file is the window, and in a larger one any
  change touching the first or last 4096 bytes is caught. Row F51 pins the residue
  as a measured limit;
- a database attached from outside these verbs at the same path is stamped at
  first sighting, not at attach, so it is trusted for ever (**0910**);
- a descended sheet with no ASE-L session never repairs, because the candidate
  path is built from the sheet you are standing on (**0911**);
- a **deleted** results file leaves the menu tick showing it and the chord
  blanking the sheet (**0912**).

---

## Q79. My transistors are buried under their own W/L text. Can I hide it while I read the numbers?

- **Asked:** 2026-09-08
- **Project state:** branch `fluid-editing` @ `b0d19af9` — ruling D-8, feature
  **1244** (a number reserved for the declutter, not an issue file);
  `src/cadence_style_rc:395`.

**`Ctrl-Alt-6`.** While the operating point is displayed, an annotated device
draws its **name and its OP block and nothing else** — the sizing, `nf=`, the
model name and the pin labels all go, so the numbers are legible.

Four things about it that are deliberate and will surprise you otherwise:

- **It is a toggle**, where its three neighbours are additive setters. Press it
  again to bring the text back.
- **It is an AND-gate on `6`** (ruling D-8, the user verbatim: *"Declutter is
  active ONLY when OP info (6 key triggered) is displayed"*). Armed with
  annotation off, it changes nothing at all.
- **Nothing is persisted** and nothing is written into the `.sch`. After
  `6` → `Ctrl-Alt-6` → `Ctrl-6` → `6`, the parameters are back and you press
  `Ctrl-Alt-6` again.
- **It reaches only the devices that got OP numbers.** A hierarchical block keeps
  its cell name and pin labels; a device with no descriptor is untouched.

Exactly three text spellings survive: `@name`, `@symname` and `@spiceprefix@name`
(`annot_name_token`, `src/actions.c:1327`).

⚠ **Only the chord door tells you.** Press it — or any of the four annotation
chords — and the held status line names the declutter (issue 1251, fixed). Annotate
from `Waves > Op Annotate` instead and the bit is **preserved and never mentioned**:
that menu body runs `annotate_op`, refreshes the bounding boxes, redraws, and emits
no status sentence at all. So a sheet can come up stripped with nothing said. That
is issue **1256**, and it is open.

---

## Q78. If a config view decides which view each cell uses, what happens to the `schematic=` attributes already sitting in my designs?

  *(Renumbered from Q49 when `annotate` landed on `fluid-editing`; both branches had minted a Q49. The **Asked** date below is the real one.)*

- **Asked:** 2026-08-18
- **Project state:** branch `fluid-editing` @ `b4a1c8ee` — Hierarchy Editor
  **planning only**, no code. Spec `doc/claude/specs/hierarchy_editor.md`,
  plan `doc/claude/hierarchy_editor_batch/PLAN.md`.

**Under `cadence_compat` they are ignored, and netlisting warns about each one it
ignored. Without `cadence_compat` they keep working exactly as they do today.**

**What the attribute is.** XSCHEM lets an instance or a symbol carry
`schematic=<something>` in its property string. It rebinds what that placement
expands into: the canvas still draws `comp3.sym`, but descend and the netlister
follow `comp3_parax.sch` instead of the default `comp3.sch`. The source calls
these *polymorphic symbols* (`src/actions.c:3369`). The shipped demo
`xschem_library/inst_sch_select/` is seven placements of one symbol bound seven
different ways — a real schematic, a parasitic-annotated schematic, an inline
SPICE body typed into `spice_sym_def`, an external `.include`d netlist, an empty
body. That directory is XSCHEM's whole answer to the problem a Cadence config
view solves, done by hand, one instance at a time, stored inside the design.

**Why Cadence has no equivalent.** In Virtuoso an instance's master is
lib/cell/**symbol** — the View field on the instance property form names the
thing being *drawn*. There is nowhere in a Virtuoso schematic to record "expand
this one as veriloga." That absence is precisely why the config cellview exists:
it is the only place that choice can live. XSCHEM went the other way and put the
choice in the design, so it faces a question Cadence never had to answer.

**The ruling (user, 2026-08-18).** `cadence_compat` mode — set by
`src/cadence_style_rc` (`set cadence_compat 1`) — is the direction XSCHEM is
going, and in it the property editor is a structured per-field form with no
free-text box, so there is no way to *author* a `schematic=` attribute in the
first place. Under `cadence_compat` the config view is therefore the **only**
mechanism: instance and symbol `schematic=` are ignored outright. Netlisting
prints a warning, to the log and to the CIW, naming every instance and symbol
whose attribute it ignored — silence there would turn a parasitic-annotated
block back into an ideal one without telling anyone.

Two facts make this cheaper than it sounds:

1. **The attribute is already uncreatable through the GUI, for everyone.**
   `edit_prop` delegates unconditionally to `slickprop::edit_form`
   (`src/xschem.tcl:12332`); the raw text box survives only as
   `edit_prop_legacy`, kept for rollback. The structured form preserves property
   tokens it does not own verbatim (`src/property_form.tcl:278,293`) but offers
   no way to add a new one. So a `schematic=` in a design today is a legacy
   artifact or a hand-edited file, never something a current user just typed.
2. **Nothing changes for anyone who does not opt in.** With `cadence_compat`
   unset, the resolution ladder is byte-for-byte what it is today. That is a
   tested invariant of the Hierarchy Editor batch (T-A), not an intention.

**Migration.** `Bindings → Import` walks the expanded hierarchy and converts
every `schematic=` it finds into an equivalent config binding — cell binding for
a symbol attribute, occurrence binding for an instance attribute — so a design
built the old way becomes a config in one step rather than by hand. `Export`
does the inverse for tools that do not read configs.

---

## Q77. My net is called `MidNode` but the waveform viewer shows `v(midnode)`. Why, and can I change it?

  *(Renumbered from Q48 when `annotate` landed on `fluid-editing`; both branches had minted a Q48. The **Asked** date below is the real one.)*

- **Asked:** 2026-08-18
- **Project state:** branch `fluid-editing` @ `af001a12` + this session — the casemode
  batch, items 1–14 landed. Specs `doc/claude/specs/raw_case_mode.md` and
  `doc/claude/specs/simulator_profiles.md`.

**Because ngspice folded it, and — as of this batch — xschem no longer does.** Whether
you can change it depends entirely on which ngspice you run, and there is nothing you can
set inside xschem that will make a released ngspice keep your capitals.

**What used to happen, and what happens now.** The lowercase `midnode` used to be
produced *twice*: once by ngspice, whose node names are case-insensitive and whose raw
file comes back all lowercase, and once again by xschem's own raw reader, which
`strtolower()`d every variable name as it stored it (`src/save.c`, the fold that used to
sit where the long comment at `:1065` now is). **The second fold is deleted.** Every
reader — spice raw, VCD, table — now stores the name exactly as the file spells it. So
what you see in the browser is now *the simulator's answer*, not xschem's opinion of it.
On a released ngspice that answer is still `v(midnode)`, and it will not change.

**To get `v(MidNode)` you need two things.**

1. **An ngspice that can preserve case.** Released ngspice (46, what `apt install` gives
   you) cannot; it accepts `-D casemode=preserve` **without complaint, and ignores it**,
   which is the most likely way to convince yourself it worked when it did not.
2. **A profile row pointing at that binary, asking for it.** `Simulation ▸ Configure
   simulators and tools`: give the row an **Exe**, press **Test**, then pick from the
   **Case** menu. The menu offers *only what the probe measured that binary can actually
   deliver* — an ordinary ngspice offers `fold` and nothing else, on purpose. ASE-L then
   runs **that** executable, not a bare `ngspice` off `$PATH` (which is all it could do
   before), and emits `-D casemode=` only when you asked for something other than `fold`.

**Which mode to ask for.** `preserve` keeps the capitals in labels while *identity* still
folds, so `Out` and `OUT` remain one node and none of the sharp edges apply — it is what
you want. `distinguish` makes them **two different nets**, which is a different circuit,
and it is only right if that is what you actually mean. Because a silent downgrade of
`distinguish` would run the same deck as a different circuit and exit cleanly with wrong
numbers, xschem **refuses the run** — before the deck is handed to the simulator —
when a `distinguish` request cannot be confirmed against the binary that is about
to run. A `preserve` downgrade only costs you lowercase labels, so that one
reports and carries on.

**Why xschem asks the simulator instead of trusting the flag.** A `.spiceinit` is sourced
*after* the command line and silently overrides it — and not only one beside your deck:
`~/.spiceinit` does it too. So the mode is measured, from the deck's own directory, with
the same arguments the real run will use. If you know your `.spiceinit` is the problem
there is a per-row `-n` checkbox; it is off by default, because `-n` also throws away your
own customisations.

**If you cannot change simulator, nothing is worse than before.** The lookup is now
case-insensitive in both directions, so a graph attribute saved years ago as
`node="v(en)"` still finds a stored `v(EN)`, and a query typed as `v(EN)` still finds a
stored `v(en)`. The one case where it deliberately answers *nothing* is a file that really
holds both spellings — a VCD with `Count` **and** `count`, say — where any answer to
`COUNT` would be a guess.

**The viewer's `Options ▸ Case Mode` is not this control, and it is narrower than it
looks.** It tells you which mode the *loaded file* appears to have been written in, and
which of four sources answered (an explicit setting, the file's own `Option: casemode=`
header, a comparison against your schematic's net names, or a last-resort capital sniff),
and it lets you override that answer. What the override changes is **what this window
reports** — it does *not* re-run anything, does *not* rewrite or re-read the loaded
database, does *not* change how names are looked up, and does *not* reach the Ctrl-K
cross-probe in the schematic window, which reads that window's own database. It is also
**not remembered** between sessions: issue `0505` records that nobody has yet decided
whether it should be.

**Two things you may notice that are not bugs in xschem.**

- **An extra row named `v(all)` or `i(all)`.** A released ngspice adds a phantom duplicate
  column, carrying the same value, when a run saves *exactly one* vector and the analysis
  is an `op` (a `tran` or `dc` has a sweep axis, so its count is already two). It is fixed
  in newer ngspice. We deliberately do not filter it: a real net could be called `all`, and
  deleting a user's signal is worse than showing one extra row. Full account:
  `raw_case_mode.md` §15.
- **A netlist warning about two net names differing only in case.** It fires when *xschem
  and the simulator disagree about how many nets you have* — xschem compares net names with
  `strcmp`, so `Out` and `OUT` are two nets on your schematic while a folding ngspice will
  merge them into one. It is a warning, never an error, and it stays silent under
  `distinguish`, which is the one mode that agrees with the drawing. One shipped example
  (`xschem_library/examples/test_bus_tap.sch`) trips it truthfully — issue `0501`.
## Q76. Two controls with the same label do different things. Do you change the engine's default, or change the callers?

- **Asked:** 2026-08-31
- **Project state:** branch `annotate`, item S7 — issues `0979` / `1228`.
  `src/scheduler.c`, `src/actions.c`, `src/xschem.tcl`, `utils/cadence_nav.tcl`.

**Change the callers, and give the engine an OPT-IN flag whose absence is
byte-for-byte what scripts have always seen.**

Seven controls a person can press ("Push schematic" on the toolbar, the same words
in the Edit menu, the same words in the command palette, the `E` key, Alt-E, and
three Cadence chords) reached `xschem descend`, which hardcoded "do not fall back
to the cell's own sheet". Pressing any of them on a copy whose `schematic` setting
named a file that was not there put the person one level down on a blank page,
because `xctx->currsch` is incremented **before** the load is attempted.

The obvious repair is to flip the engine's default. It is wrong here, and the
reason generalises: **the same verb has two populations with opposite correct
answers.** A person pressing a button wants the tool to cope. A script walking the
hierarchy to build a `.save` deck or to cross-probe a waveform must give the *same*
answer the netlister gives, and every netlister resolves with no instance at all —
so whether a fallback is right for those callers is an unmeasured question, and
guessing it is a D5-1 plausible wrong answer. Flipping the default would also have
moved a committed test row (`test_op_annot` W30a) that pins the stranding as a
measured invariant, and silently changed three walks nobody had measured.

So: `xschem descend -fallback`. Seven human controls pass it; five scripted walks
deliberately do not, and the split is asserted **by count** in both directions, so
a later crew cannot quietly opt one in without meeting issue 1233 first.

Two traps came with it, and both had to land in the same commit:

- **A `has_x` guard hiding a `stat`.** The existence test that decided whether the
  fallback was needed sat inside `if(has_x && fallback && ...)`. Latent forever,
  because nothing could ask for a fallback without a display — until the flag
  existed. The moment it did, every headless descend into a *perfectly good*
  per-copy setting would have opened the cell's own sheet instead. Issue 1229.
  General rule: when you make a previously unreachable path reachable, audit every
  `has_x` on it first — a display test guarding a *decision* rather than a *dialog*
  is a bug waiting for a caller.
- **"No" that still did the thing.** Answering No to the fallback question left the
  filename pointing at the missing file and loaded it anyway, so even the one
  control that asked first stranded you. Issue 1230. A refusal has to clear the
  target, and it has to record its own reason, or the next arm down overwrites it
  with something that did not happen.

What this did **not** fix, and the boundary is the useful part: the fallback only
covers a copy or cell that *names* a file. A symbol with no `schematic` setting at
all and no `.sch` on disk — a `type=subcircuit` symbol backed by a SPICE netlist,
which is most vendor PDK cells — still lands on a blank page through every door,
because the block that stats anything is gated on a filename being set. Issue 1234.
The tool stats the file it refuses and never stats the file it opens.

---

## Q75. A tool refuses a setting. Is it enough to leave it out of the cell's name?

- **Asked:** 2026-08-31
- **Project state:** branch `annotate`, item S6b - issue `1227`, inside `1213`'s
  own fix. `src/token.c`, `src/actions.c`.

**No. Take it out of the payload too, or the sentence you print is a lie.**

Q74's allow-rule was first wired into one place: the **sharing key**, the string
that decides what the specialised cell is called and which copies share a body.
That is the identity of the thing. The *payload* - the property string handed to
the new cell body - was still the copy's whole `prop_ptr`, refused setting
included. So a copy carrying one usable setting beside one refused one was still
specialised on the usable one, and the refused one rode into the body anyway:
`sky130_fd_pr__` with no device name, or with a line break in the value, a
transistor line cut in half and a phantom element `XL=` starting the next line.
Printed underneath, in plain English, was "that setting did not reach the
simulator and changed nothing".

Two quieter shapes came with it, and both are the same mistake. Two copies whose
refused values *differ* spell the **same** key, so they shared one body and the
second silently simulated the first one's transistor. And the invariant the
name-sharing guard rests on - "equal keys mean equal bodies" - was false for as
long as the key and the payload disagreed.

**The general shape.** When you decide something is not admissible, the decision
has to reach every place that thing flows, not just the place you were looking
at when you made it. An identity filter that leaves the payload alone produces a
tool that is confidently wrong: it says what it did, and does something else.
The fix is one function (`lost_attrs_strip_unusable()`) with a caller on each
door - the deck and the schematic - so the two cannot drift.

---

## Q74. How do you stop fixing one bad value shape at a time?

- **Asked:** 2026-08-31
- **Project state:** branch `annotate`, item S6b - issue `1213`. `src/token.c`.

**Write an allow-rule and let everything else fall through.** An empty value had
been guarded (`1206`); a value of a single SPACE walked straight past it, one
character outside the guard, and put a model name that exists in no PDK into the
deck. That was the second time a whitespace-shaped value had walked past a guard
written for the case next to it.

So the question stopped being "what else is bad" and became *what does a usable
value look like*: **one word with at least one letter or digit in it** - no
blank space of any kind anywhere, no `@` and no `%`, at least one alphanumeric.
Everything else falls back to the plain cell and is reported as a setting that
went nowhere, which is exactly how the tool behaved before the feature existed.

**What it buys:** a shape nobody thought of is safe *by construction*. Seven
shapes were measured (empty, one space, tab, newline, punctuation only, a
trailing space on a real value, quotes around a real value) and the rule sorts
all seven without knowing about any of them individually. The trailing-space
shape had been producing two byte-identical cell bodies and was filed nowhere.

**What it costs, and it is a real cost:** the rule is stricter than the defects
that prompted it. A value with an invisible trailing space no longer
specialises. The rejected alternative - trim the blanks and carry on - keeps the
copy, but then the cell name and the deck disagree with what the designer typed,
and the designer is never told. Refusing and saying so is the smaller lie.

**Two traps met on the way, both worth knowing before you touch this file.**
`get_tok_value()` hands every answer back in **one shared static buffer**
(`src/token.c`, `static char *result`), so a second question overwrites the
answer you are still holding - asking the symbol's template about a token turned
"is this value the default?" into a comparison of the buffer with itself, which
said yes for every value the template declares and switched the whole feature
off. Copy before you ask, or re-read after. And this build compiles the
**fallback** `my_snprintf()` (no `HAS_SNPRINTF` in `config.h`), a hand-written
formatter that understands `%s` and `%d` but **not** `%%` - it reads the second
per-cent as a new conversion and eats the words after it. A sentence about the
`%` character has to pass the character in as a `%s` argument.

---

## Q73. A netlist mode can name a specialised cell but cannot write its body. Name it anyway, or name the plain cell?

- **Asked:** 2026-08-31
- **Project state:** branch `annotate`, item S6a - issue `1204`, the regression
  inside `1201`. `src/spice_netlist.c`, `src/actions.c`.

**Name the plain cell.** Pressing **Shift-N** ("netlist this sheet only", also
`xschem netlist -nohier`) was writing `xt1 net2 advpass__modelp_pfet_01v8_lvt`
and defining that subcircuit nowhere - not in that file, not in any other
netlist file, not in any library. The simulator rejects the deck. The bodies are
written by `get_additional_symbols(1)`, which lives inside the `if(global)` arm;
the name was being minted outside it.

The rejected alternative was to write the bodies on that arm too. It fails on
what the mode *is*: "this sheet only" would start emitting sub-cell definitions,
and anyone who netlists each level separately would get duplicate `.subckt`
bodies across their files. A far bigger blast radius than the regression.

**The general shape.** When a capability is unavailable in a mode, the honest
output is the one the mode can actually stand behind - and *the sentence has to
move with it*. The same run was printing "XSCHEM wrote a separate copy ... You
do not have to add anything to the sheet" about a copy it had not written, which
is RULING D5-1 in the area D5-1 exists for. The fix returns before the note, so
one change silences the false claim and restores the deck; and the designer now
reads why instead: *"XSCHEM can give this copy its own version of advpass, but
it only writes those when it netlists the whole design, and this run wrote just
this one sheet."*

---

## Q72. When a designer types a setting on one copy of a cell and the tool cannot use it, should the tool tell them how to fix it, or fix it?

- **Asked:** 2026-08-31
- **Project state:** branch `annotate`, item S6 — issue `1201` (the netlister
  honours a per-copy setting by itself). `src/token.c`, `src/actions.c`,
  `src/spice_netlist.c`, `src/op_annot.tcl`. Follow-ups 1202–1209.

**Fix it.** The user's framing settles it before any implementation question is
reached: *"the creator of the bandgap design did NOTHING wrong; this is a tool
bug."* They typed `modelp=pfet_01v8_lvt` on two passgates, XSCHEM threw it away,
and the only remedy on offer was to hand-invent a second attribute
(`schematic=passgate_lvtp`) whose entire job was to give the netlister a name it
could have chosen itself. In Virtuoso the netlister unique-ifies a specialised
cell body by itself and there is no user-typed token for it.

The general shape, and it recurs: **a diagnostic that tells the user to perform a
mechanical step the tool could perform is a diagnostic standing in for a missing
feature.** The tell is that the advice contains no judgement — "name a cell name
no other copy asks for" needs no knowledge of the circuit, so nothing about it
required a human. Advice that *does* need judgement ("your drawing has to use
this setting on the part meant to follow it") is real advice and stays.

Two consequences worth carrying:

**A tool that fixes the problem and still tells you to fix it yourself is its own
defect**, so the advice has to be deleted in the same change. That means finding
*every* surface that gives it. This item's brief named one (`src/token.c`); there
were three. The second was the annotation surface's "the model differs" sentence
in `src/op_annot.tcl`, which said the same thing in different words. The third
was not a sentence at all — `op_annot::model_netlist` **tested for** the
hand-typed attribute to work out what the deck would call a device, so making the
netlister do it automatically would have made the annotation ask the results file
for a device under a name the simulator never used. `grep` for the *mechanism*,
not for the wording.

**Automatic naming inherits every problem hand-naming had, plus one.** Issue
`0982` records that two copies given the same hand-typed name silently share one
body with only the first one's setting kept. The automatic path must not
reproduce that, and the way it does not is by keying the shared body on the
canonical **setting set** — so sharing is correct for free, and two different sets
can never fold together. Getting that key exactly right is the whole game:
`1202` (the invented name collides with a hand-typed one) and `1203` (an
ambiguous join makes two different sets spell one key) are both that same bug
wearing different clothes, and both were found by adversarial fixtures rather
than by a green suite.

**A measurement trap, for whoever writes the next netlister suite.** `xschem
setprop netlist_type spectre` **silently does nothing** — it reads back `spice`.
The working spelling is `xschem set netlist_type`, and it must be issued **after**
`xschem load`: before the load it reads back `spectre` and still writes a SPICE
deck. The netlist *directory* is not a subcommand at all; it is the Tcl variable
`::netlist_dir`. A row that gets any of these wrong measures SPICE while
reporting Spectre, and passes.

---

## Q71. A dialog grew four guards and the operation underneath still accepts anything. Where does a check belong?

- **Asked:** 2026-08-31
- **Project state:** branch `annotate`, item S5 — issue `0799` (**Library
  Manager ▸ New library…** registering the folder that holds your libraries, or a
  second name for a library you already have). `src/library_defs.tcl`
  (`library_new`), `src/library_manager.tcl`. Follow-ups 0995–0999, 1200.

**Split the check by what it is a property OF, not by which form the user
happened to reach it through.** A check that is a property of the *directory* —
true no matter who is asking, what is running, or which dialog is on screen —
belongs in the **choke point**, so every form inherits it. A check that is a
property of the *run* — "this is the std-cell library the import now open reads
its symbols from" — **cannot** move down there, because the choke point does not
know a run is happening, and it must stay in its caller.

Get that split wrong in the easy direction and you get 0799's exact shape: the
import dialog's own `New…` form grew **four** guards, `library_new` underneath it
grew none, and the *other* form — the menu item — sailed straight past all four.
The user's words for the result were *"why does library manager > New Library
menu item allow a user to do something so stupid?"*

The sharper version of the same shape, and the one worth remembering:

> **The defence was built in the CONSUMER; the thing that MANUFACTURES the bad
> fixture was left alone.**

This tree had already *written down* the hazard — two `DEFINE`s pointing at one
directory — in a comment in the code that has to cope with it, and had never
gone back to the code that creates it. A comment that describes a hazard you are
tolerating is a filed bug in disguise; grep for the ones you have.

**Record the split in the code, or it rots back into an accident.** The reason
`library_new` now carries a paragraph naming which check lives where *and why the
run-scoped one cannot join it* is that the next person to add a form has to be
able to tell a decision from an oversight. On this branch that paragraph also had
to say, in as many words, that the run-scoped caller it names **does not exist
here** — it is on `synthesis` — so nobody reads the comment as a description of
code they can open.

**The second lesson, and it cost four issues.** The rows written to pin that
split were `[info body library_new]` greps — does the body mention the check.
They passed on a tree with **every check deleted**, because the words they grep
for also appear in the paragraph above, and `string first` finds the *comment*
first. One of them, the row asserting the checks run *before* the folder is
created, reported `check-at=2393 mkdir-at=3416` — both indices inside the
documentation. That is a cousin of Q67's tautology in a new disguise: **a
structural row that reads the code's documentation instead of its code.** The
repair is one line — strip the comments out of the body before you grep it:

```tcl
regsub -all -line {^[ \t]*#[^\n]*$} [info body library_new] {} code
```

and then anchor on something a comment would not plausibly contain — `set owner
[library_dir_owner`, not `library_dir_owner`. Keep exactly one row whose subject
really *is* the comment, and let it read the raw body.

**Corollary about mutation matrices.** All eleven planned mutations passed
through this without noticing, because none of them perturbed the *documentation*
— they perturbed the code, which the hollow rows were not reading. A mutation set
proves a row can see the thing it was aimed at; it cannot tell you the row is
aimed at the right thing. The variant that found it was the crude one nobody
plans: **delete the whole feature and see which rows still say ok.**

---

## Q70. When is a setting a user typed on an instance "unused"? Whose netlist decides?

- **Asked:** 2026-08-30
- **Project state:** branch `annotate`, item S4c (the correction of S4b's netlist
  warning). `warn_unused_instance_attr()` in `src/token.c`, issues 0980 and 0987.

**A setting is consumed if the symbol declares it — and "declares" has four
separate spellings, three of which are invisible in the format string everyone
reaches for first.** Getting this wrong shipped a warning that was wrong on 43 of
the 149 lines it printed across `xschem_library`, telling designers to delete
settings the VHDL and Verilog netlists really use.

The four ways a cell consumes an instance attribute, all measured:

1. **A format string names it** — `format="… K=@K"`. The obvious one. Note both
   sigils count: the netlister treats `%tok` exactly like `@tok`
   (`print_spice_element()`, `if(state==TOK_BEGIN && (c=='@'||c=='%') …)`).
   And there are **six** format attributes, not one: `format`, `spice_format`,
   `vhdl_format`, `verilog_format`, `tedax_format`, `spectre_format` — each on
   the symbol *and* overridable on the instance.
2. **The symbol's `template=` declares it, with no format string anywhere.**
   This is the one that bit. `print_vhdl_element()` and
   `print_verilog_element()` emit an instance attribute as a generic or
   parameter *iff it is in the symbol's template* — no format string is
   consulted at all. `ram.sym` never mentions `datafile` in a format string, and
   `ram_tb.v` still carries `.datafile ( "ram.list" )` into a module body that
   calls `$readmemh(datafile, mem)`.
3. **`extra=` excludes it again.** A name in `extra=` is a **node** — a
   subcircuit port — not a parameter, even when the template also carries it.
   That seam is why `passgate.sym`'s `modelp` is still correctly reported.
4. **The symbol NAME itself reads it.** The cell an instance points at is not a
   fixed string: `link_symbols_to_instances()` runs `translate()` over
   `xctx->inst[].name`, so `symbolgen.tcl(inv,@ROUT\)` with `ROUT=1200` produces
   the deck line `x1 IN_INV IN symbolgen_tcl_inv_1200`. The setting **chose the
   cell body** — the loudest way a setting can reach the simulator — and the
   first version of the warning told the user to take it off.

**The near miss:** `generic_type=` looks like the consumption test and is not.
It only picks quoting and drops time-typed tokens from the Verilog map; reading
it as the gate silences 31 of the 43 false lines and leaves `ram_tb`'s
`datafile` still accused.

**And the part that is still open — whose netlist?** All of the above answers
*"can any format this symbol supports consume it?"*. It does **not** answer
*"does the netlist I am writing right now consume it?"*, and those differ.
`real_capa.sym` is `format="@name @pinlist @symname"`: `cap=30.0` reaches a VHDL
netlist as `cap => 30.0` and is **dropped from the SPICE deck entirely** — all
four capacitors on `loading.sch` simulate at the symbol default `10.0`. Today
the tool is silent about that, which is the *sanctioned* answer and probably not
the *right* one. Issue **0987** carries it.

**The transferable lesson:** the diagnostic now uses the identical test its
backends use — `get_tok_value(template, token, 0)` plus `tok_size` — rather than
a second implementation that agrees today. A "is this used?" check written
against a different oracle than the code that uses it will drift, and it will
drift into confidently telling a user to delete working input.

---

## Q69. The same suite answers 17 checks headless and 109 on the dev display. Which one is "the" count?

- **Asked:** 2026-08-29
- **Project state:** branch `annotate`, item S2a (the simulator-registry dollar-path
  repair). `tests/headless/test_ase_persist.tcl`, `test_ase_view.tcl`,
  `test_ase_plot.tcl`, `test_wave_viewer.tcl`.

**Both. A check count is an *arm* number, not a property of the suite**, and a
baseline that does not name the arm it was taken on will read as a regression to
the next person who runs it the other way.

Measured today, same tree, same binary:

| suite | `--nogui` | dev display `:99` |
|---|---|---|
| `test_ase_persist` | 17 | 109 |
| `test_ase_plot` | 30 | 150 |
| `test_ase_view` | 32 | 36 |

`test_ase_persist` says so out loud — `gui legs skipped (no DISPLAY)` — and then
prints `RESULT: ALL PASS (17 checks)`, which is a **whole-line completion banner
after a clean exit**, so by the repo's own pass rule it *passed*. It just
answered a smaller question. `test_wave_viewer` splits on a different axis
again: 401 with `--nolog`, 404 with `--logdir`, because three of its checks
census the log file and it prints `SKIP: G1c needs --logdir` when there is none.

**This is not free.** Three agents on one item each independently re-measured
those five numbers to work out whether a "drop" was a red, because the list they
were handed filed dev-display counts under a "Headless" heading. The suites were
green the whole time.

**The rule:** whenever a check count is written down — a tier list, a brief, an
issue's acceptance section, a commit body — write the arm beside it
(`--nogui`, `:99`, `--logdir`). And when a count comes in *lower* than a
baseline, read the SKIP lines before reading it as a failure: a suite that
skipped a leg says so, and a suite that died does not.

---

## Q68. We stopped re-deriving an answer and recorded it at the point the question was first asked. What does that buy, and what does it cost?

- **Asked:** 2026-08-29
- **Project state:** branch `annotate`, issue **0938** FIXED, **0945** FIXED,
  **0946** and **0947** filed. `src/ase.tcl`, `ase::sim_register` /
  `ase::sim_entry_kind`, rows R13–R19.

**It buys idempotence, and it costs you the freshness of anything in the
recorded answer that can still change.** Q67 ends with the prescription — record
the outcome where the question is first asked, re-validate only what can
genuinely move underneath you. Shipping it turned up two things the
prescription does not tell you.

**First: a recorded verdict is only as safe as the *least* immutable fact inside
it.** The recorded field here, `varok`, looks like one answer but carries two.
For a location whose substitution *succeeded* and whose result still contains a
literal `$`, it records a property of a fixed string — that can never go false,
and freezing it is exactly right. For a location naming a setting the session
could not read, it records **a fact about the session at one instant**, and the
user can set that variable a minute later. Measured: the entry then goes on
saying *"mentions a setting this session does not know about"* about a setting
the session now knows (issue **0947**). The old code re-derived and got a
*different* wrong sentence, so nothing regressed — but the freeze made a false
statement possible where before there was only an unhelpful one. **Split a
recorded verdict by whether each fact it stands for can change, before you
freeze it.**

**Second: an arm that "defers to the existing guards" needs the deferral
tested, not the happy path.** The repair's other half says a location that
already names a real file is a file name, not a template — and its comment
promises it defers to the four filesystem checks below, so a folder is still a
folder and a non-executable is still non-executable. That promise was **true and
completely untested**. Rows R13–R16 all point the new arm at a *working*
program, so one of its four outcomes was measured and three were not. A sabotage
variant that deleted the deferral entirely left the whole suite green at 66
checks while a **folder** was accepted as a simulator with nothing said about
it. The row that closed it (R19) asserts the other three outcomes and leads with
its own witnesses — the fixture really contains a `$`, the location really
cannot be read as a setting, the folder really is a folder — so it cannot go
green by drifting onto the ordinary arm two older rows already cover.

**The general shape:** a new branch inherits its siblings' guarantees only on
paper. Test the branch at each outcome those guarantees produce, or you have
tested the one case you had in mind and written the rest down as a comment.

---

## Q67. Two rows compared the list against the run and both went green while the feature was broken. What kind of row is that?

- **Asked:** 2026-08-29
- **Project state:** branch `annotate`, issue **0937** (the `Setup > Simulators…`
  dialog) committed; **0938** filed as a regression it caused. `src/ase.tcl`,
  `ase::sim_entry_kind` / `ase::sim_status`, rows R7 and S2.

**A tautology — a row whose two sides are the same source, so they agree even
when both are wrong.** Two of them showed up in one item, in different
disguises, and each hid a real defect.

**R7** was written to close a genuine gap: the list and the run gave *different*
sentences about the same entry, so the row asserts they give the *same* one. But
the fix made both call one new validator, and that validator turned out to be
wrong. The list and the run now agree — **wrongly** — and R7 is green. A
runnable simulator is refused, and the row designed to notice sentence
disagreement cannot, because there is no disagreement left to see.

**S2** was the sabotage pass's headline: the dialog's Problem column was
asserted as `[wcell $TV 1 problem] eq [mint ase::sim_entry_why …]`. Blank the
proc and **both sides go blank**, so the row passes while every broken simulator
shows an empty Problem cell. The suite's own "answer discipline" — a missing
*mint* answers `NOMINT`, a missing *widget* answers `NOWIDGET` — guards a proc
that is **absent** and not one that **returns empty**, which is the shape a
gutted function actually takes.

**The rule that falls out:** a row must anchor at least one side to something
the code under test cannot move. S2 was repaired by asserting properties instead
of equality — the cell must carry *words*, and must name *that entry's own
program* — neither of which a blanked proc can satisfy. R7 has no such repair
available and is why 0938 needs a row that pins **idempotence** directly
(register the portable form against a real directory with a `$` in its name; the
simulator must still start) rather than pinning agreement.

**And the second lesson, about the defect itself:** `ase::sim_register` stores
the **already-expanded** path, and `ase::sim_entry_kind` substitutes it a second
time. **Variable substitution is not idempotent.** Re-deriving a stored value's
history by re-running the transform that produced it asks a different question
from the one that was originally answered — here, a folder legitimately named
with a `$` reads as an unknown setting. Record the outcome at the point the
question is first asked; re-validate only the facts that can genuinely change
underneath you (the file being deleted, losing its executable bit), which is
what row R6 actually demands.

---

## Q66. A startup file's list is read inside a `catch`, and one typo still killed the whole editor. Where does the raise come from?

- **Asked:** 2026-08-29
- **Project state:** branch `annotate`, issue **0931** (fixed), residuals
  **0932**, **0933**, **0935** open. `src/ase.tcl`, the rc seed at the end of
  the simulator-registry section.

**From the `foreach` header, not from its body.** The seed was written the
careful way, and its comment said so in capitals — *"EVERY STEP IS CAUGHT …
A mistake in the rc must cost the user a sentence, not the feature"*:

    foreach e $::ASE_SIMULATORS {
      if {[catch {ase::sim_register …} err]} { report; continue }
    }

Every step **inside** the loop was caught. But `foreach x $v` parses `$v` as a
Tcl list **before the body runs once**, so an unbalanced brace in
`::ASE_SIMULATORS` — the ordinary way a hand-edited rc goes wrong — raises at
the loop header, outside every catch in sight. The rc is sourced while
`ase.tcl` is being sourced, so the raise aborted the source, and
`Tcl_AppInit()` reported:

    xschem: STARTUP ABORTED … Failing file: …/src/ase.tcl line 926
    Cause: unmatched open brace in list

No schematic editor at all, over a typo in somebody's PDK file. The control
that proves this was new and not the house idiom: the identical typo in
`::ASE_DEFAULT_MODELS` and `::ASE_DEFAULT_INCLUDES` — the two pre-existing rc
variables this seed was modelled on — both start normally, because nothing
iterates them at source time.

**The general shape.** Any Tcl command that takes a *list-valued argument*
parses it before it runs anything you wrapped: `foreach`, `lassign`,
`lindex`, `dict for` over a malformed dict, `switch` with a braced pattern
list. A `catch` around the body protects the body. To protect against the
**value**, the catch has to be around the command that consumes it — or the
value has to be tested first (`if {[catch {llength $v}]} …`).

**Why no test row saw it.** The suite's rc row drove two *well-formed but
wrong* values (a name that was never registered, an entry whose file is
missing). Both take the caught path. "Malformed" and "wrong" are different
inputs, and only one of them can reach a loop header. The row that exists now
drives an unparsable list in the new variable **and** the same typo in
`::ASE_DEFAULT_MODELS`, side by side, so the parity with the older variables is
a check rather than a comment.

**Second lesson, on the test rather than the code.** A row asserting the
sentence a wrong path produces passed against the **wrong** sentence, because
the fixture path was named `$::ZZ_NO_SUCH_SETTING/bin/ngspice` and the word
"setting" the row was looking for was sitting in the path the sentence echoes
back. When a message quotes the user's own words, strip the user's words out
before reading the message.

---

## Q65. A shared array of "the value at the cursor" is read from seven places. What does a guard on it actually have to ask?

- **Asked:** 2026-08-29
- **Project state:** branch `annotate`, issue **0861** (fixed), residuals
  **0920**, **0921**, **0922** open. `src/token.c`, `src/scheduler.c`,
  `src/save.c`.

**Not "what kind of run was it". Not "is the vector there". "Was anything
actually published."** Three wrong questions were available and each one is
plausible enough to survive review.

The array is `xctx->raw->cursor_b_val` — one double per vector, "what this signal
says where the annotation is". It is `my_calloc`'d, so **every slot reads 0.0
until somebody fills it**, and the filler (`update_op()` in `src/save.c`) returns
early on all its refusal paths *before* the fill loop. So a reader that asks only
whether the vector index resolved publishes calloc zeros as measurements. On the
shipped `devices/scope_ammeter.sym` that painted a confident **zero amps through
the branch** — a plausible reading the results file did not contain, which is
exactly what RULING **D5-1** exists to forbid and INVARIANT **I3** says must be
blank.

**Wrong question 1: the simulation type.** The refusal that made this reachable
from a menu is *"a transient is not an operating point, publish nothing"*, so
`sim_type` looks like the term. It passes every negative case. It also destroys
the feature: a **transient that has published**, because the user dropped cursor
B on a waveform graph, has real numbers in that array and must keep painting
them. Nothing else in the fixture notices. The term is `annot_p >= 0` — *did a
publisher run* — and one row (`SGN15`) exists solely to catch a guard written the
other way.

**Wrong question 2: copy the neighbours.** Six sibling readers in the same file
carry `live && sch_waves_loaded() >= 0 && annot_p >= 0`. Copying that shape looks
like consistency and is over-refusal: `live` folds in the live-annotate switch
and `sch_waves_loaded()` demands the current sheet sit inside the waves
hierarchy, and both would blank cases that are correct today. The minimum term
that separates a published value from a calloc zero is the whole of the right
answer.

**Wrong question 3: where to put it.** The verb `xschem raw value <vec> <point>`
has two arms under one index test: an in-range numbered point (**data
inspection** — read that point out of the file) and a negative point (**the
annotation read**). Hoisting the guard onto the shared index test refuses both,
and four suites depend on the first staying live while an annotation is refused.
Reading the data is not the same act as annotating it, and only the second is a
claim about the schematic.

**And the fix is two sites or it is nothing.** The rendered `@spice_get_node`
text and the public verb are two faces of *"what does this node say"*; RULING
**D5-4** makes them one sentence with one answer. Guarding only the text passes
three of the issue's four behavioural acceptance rows, leaves the verb answering
`0`, and leaves the two goldens that pinned the fabricated zero **green** —
because they reach the verb and never the rendered text. A landing that looks
clean and is not.

**The residual is the interesting part.** `annot_p >= 0` answers *"was an
annotation published"*. It does **not** answer *"is THIS column's slot a
measurement"*, and the two come apart: adding an expression trace from the
waveform viewer appends a fresh slot initialised to `0.0` while `annot_p` stays
published, so the same fabricated zero reappears on the same schematic through
the same accessor with both guards satisfied (issue **0922**). A guard is a
question, and a question narrower than the invariant it defends will be right
today and wrong at the next writer.

**Which leaves the comment.** The wrong inventory in `update_op()` — *"six
`live_cursor2` sites"* — is what let the seventh reader sit unguarded for as long
as it did, and **nothing executable can watch a comment go false**. The
structural row written to lock the corrected version turned out to assert only
the ABSENCE of the two retired phrases: delete the whole paragraph and every
check stays green (issue **0921**). An absence lock keeps the old lie out; only a
presence lock keeps the new truth in.

---

## Q64. Every row is green, the fix is right, and the feature is broken on the bench. What did the suite fail to stage?

- **Asked:** 2026-08-28
- **Project state:** branch `annotate`, issues **0910** (fixed) and **0914**
  (found by 0910's own sabotage pass, fixed the same day),
  `src/op_annot.tcl`, `utils/annot_mode.tcl`.

**The suite staged an empty window. The user's window is never empty.**

Issue 0910 was a stale-numbers defect: an operating point loaded from
`Waves > Op Annotate`, then a re-run over the same file, and every later press of
`6` repainted the previous run. The fix was four lines and it was correct. Fifty
two rows agreed, plus 475 in a neighbouring suite, plus a clean full regression.
One line added to the staging of the suite's own *positive* row —
`xschem raw read <transient> tran`, i.e. **the user has a waveform graph open**,
which is the reason they are looking at this schematic at all — inverted the
answer: the press blanked the sheet and **deleted** the operating point from the
window, with nothing re-run and nothing changed on disk.

The mechanism generalises past this feature. The press takes its own stale
database off, then asks the engine *"is a raw file loaded?"* to decide what to do
next. That question answers **"is ANY database attached to this window"**, not
**"is one of mine"**. With an empty window the two are the same sentence and every
row passed. With the ordinary bench they are different sentences, and the code
took the "something is loaded, so stop" arm about a database it had no interest
in. The repair was to keep the detach's *own* answer and ask
`!$took && $loaded >= 0` — once this surface has taken its database off, "is
something loaded" is not the question any more, whatever else the window holds.

**Two rules fall out of it.**

*For predicates:* a question whose subject is "any" cannot decide something whose
subject is "mine". Whenever a re-read follows a mutation you just performed, ask
what the re-read's subject actually is — the mutation usually narrowed it.

*For suites, and this is the expensive one:* **a fixture's empty slots are
assertions**. A row that stages one database is asserting that the count is one,
silently, and it is the assertion nobody wrote down and nobody reviews. When a
feature reads shared session state — a registry, a selection, an open-window
list, a hierarchy stack — at least one row must stage it with **something else
already in it**, put there by a different user gesture. That row is the whole
difference between a green board and a user losing their numbers.

Corollary, learned the same day: fixing the first door opened a second one. With
a graph now reachable in the window, an unwind path that had always been safe —
its comment said so, and its premise was true when it was written — became a bare
`xschem raw clear` that would unload the user's waveform trace on a press that was
only ever about the operating point. **A guard whose comment justifies itself by a
precondition is a guard that expires the moment someone changes the precondition,
and nothing in the language will tell you.** Grep for the precondition, not for
the guard.

---

## Q63. The explanation the user wants exists, is correct, and never reaches them. Why, and what is the general shape of that bug?

- **Asked:** 2026-08-28
- **Project state:** branch `annotate`, issue **0909** (fixed, then repaired the
  same day), issue **0460** (part 1 fixed), `utils/annot_mode.tcl`.

**A suppression latch is right for a NAG and wrong for an ANSWER, and the two
were the same sentence.**

The user pressed `6`, got six blank rows on every transistor, and was told
nothing. The explanation they remembered — the one naming the menu path and the
pasteable command — was still in the tree, still correct, and still firing. It
fires at **netlist time**, behind a one-turn latch keyed on (subject, cellview).
The latch's contract is "suppress an identical notice while the underlying state
is unchanged; re-arm when it changes". The user never ticked the box, so the
state never changed, so it never re-armed, so it spoke once per session and then
went quiet forever — correctly, by its own design.

The moment the tool volunteers something while the user is busy is a nag, and
suppressing a repeat is courteous. The moment a user presses a key is a
**question**, and a question asked twice is answered twice. Attaching one
sentence to the first moment and hoping it covers the second is the defect. The
fix is not to un-latch the nag; it is to mint the answer where the key is
pressed, unlatched, and leave the nag alone.

**How to tell which one you are writing:** ask who chose the moment. If the tool
chose it, you may suppress. If the user chose it, you may not — silence is
indistinguishable from broken, which is exactly how the user read it.

---

**The repair taught a second, sharper lesson: a probe that INFERS is not a probe
that MEASURES, and the difference only shows up in the field.**

The first delivery had to answer "does this results file contain device
operating-point numbers?" and answered it by looking for a vector name holding
both `@` and `[`. Plausible, cheap, and true on **every** operating point ever
run — because `.options savecurrents` is a *different* tickbox, it is set in 35
of the committed ASE states, and it makes ngspice write a terminal current per
device (`i(@m1[id])`) whether or not one save card was emitted. So the probe said
"this file already has device numbers" always, the cause detector short-circuited
to the wrong branch always, and the item's whole deliverable — the sentence
naming the tickbox and its pasteable command — was **unreachable code in the
field** while 495 checks were green.

Two rules came out of it:

1. **Prefer the measurement to the inference, and ask it first.** The
   save-device-parameters tickbox is a *record of how the run was configured*.
   The vector-name scan is a *guess about what the configuration produced*. When
   they disagree, the record wins. The repair reversed the order for that reason
   alone, and the guard on the order needed a fixture nothing else in the suite
   had: a registered session with the box off **and** a real parameter in the
   file, which is the only state in which the two orders differ.
2. **A name is a namespace, not a type.** `@m1[id]` and `@m1[gm]` differ by the
   thing you were actually asking about, and ngspice's own separator is the
   `i(...)` wrapper around the first. A substring test over a name will find
   whatever else the vendor decided to put in the same shape.

**Why the suite could not see any of it.** The row that owned the user's exact
case took the path where the simulator's output would go and **overwrote it with
a hand-written file**. Everything downstream — the session, the deck, the press,
the assertion — was real. The one element that decided the entire outcome was
written by the test. A fixture may stage the *situation*; the moment it also
supplies the *evidence the code under test reads to make its decision*, the row
is asserting that the test agrees with itself. The tell is mechanical: if you can
delete the product's ability to produce that input and the row stays green, the
row is not about the product.

---

## Q62. We added a freshness stamp so a re-run can never show the old numbers. Two menu items still show the old numbers. Where did the stamp go wrong?

- **Asked:** 2026-08-28
- **Project state:** branch `annotate`, issue **0684** (fixed for the routes its
  §8 table names), issue **0910** (filed open, **fixed later the same day** — see
  the closing note), `src/op_annot.tcl`.

**The stamp is taken when the question is first ASKED, not when the data is
ATTACHED — and those are different moments whenever somebody else did the
attaching.**

`op_annot::db_current` decides "are these numbers still your run?" by comparing
the attached file's `{mtime size}` against a stamp it holds. The first time it
ever sees a given window+path it has nothing to compare against, so it records a
stamp from the file **as it is right now** and answers "current". That is
deliberate: a database somebody attached by another route has to be trusted once,
or every first press after a hand-attach would re-read a perfectly good file for
nothing (58 ms on a 40 000-vector raw).

The flaw is the word *now*. `op_annot::db_attach` — the surface's own attach —
stamps at attach time, so its stamp always describes the file the numbers
actually came from. Every other attach route (`Simulation > Graphs > Annotate
Operating Point into schematic`, `Waves > Op Annotate`, an `xschemrc` line) puts
the database in without stamping. If the user then re-runs and *then* presses
`6`, the first sight lands **after** the change: the stamp minted describes run
2's file while the in-memory numbers are run 1's, and from that moment the cheap
path matches forever. "Trusted once" silently became "trusted for the life of the
session", on the exact defect the fix was written to kill.

**The general lesson, and it is not about this feature.** A validity stamp is a
claim about *provenance*, so it must be minted by whoever performs the acquisition.
Minting it at first *use* records what the world looked like when somebody got
around to asking — which is not evidence of anything. If a subsystem cannot stamp
at acquisition because acquisition happens outside it, then its choices are to
re-acquire on first sight, or to be honest that it does not know; the one thing it
must not do is manufacture a stamp out of the present tense and treat it as
history.

**Why every test passed.** The row that owns the first-sight arm stages
`attach → ask → rewrite → ask`. It asks while the file is still run 1, so its
stamp *is* correct, and the row is green and truthful about a sequence nobody
performs. The user's sequence is `attach → walk away → re-run → first ask`. Same
states, same code, different order — and the order was the whole defect. When a
row and a defect disagree, check whether the row has quietly chosen the one
interleaving in which the code is right.

**How it was answered (2026-08-28, issue 0910 fixed).** Of the two options this
entry names — re-acquire on first sight, or be honest that you do not know — the
first was taken, but only for the path this surface would have loaded itself.
First sight of **that** file re-attaches; first sight of any other file is still
stamped and trusted. Splitting there matters: the trust arm is not a performance
concession, it is what stops a press about one corner **deleting** another
corner's operating point, because the attach primitive destroys the database it
replaces. "Distrust everything" is the stronger-looking fix and it is a data-loss
bug (issue 0908). The price of the half that moved is one read of an unchanged
file on the first press after a hand attach, and it is golded as one so nobody
optimises it back to zero — zero is the defect.

---

## Q61. A cache that is never revalidated is a defect. So why did fixing that leave the same defect standing on another path?

- **Asked:** 2026-08-28
- **Project state:** branch `annotate`, issues **0900** (fixed) and **0903**
  (filed, open), `utils/annot_mode.tcl`.

**Because "revalidate" needs an authority, and the fix picked one authority when
the feature has two.**

Item A14's fix is a single question asked on every `Alt+Shift+6`: *is the results
database this window is already holding still the run the user is looking at?*
The mechanism was sound and the rows are real — press, re-run the simulation,
press again, and the new numbers land. But the question is asked of
`cadence::_annot_viewer_db`, which asks **the ASE waveform window**. When there
is no ASE waveform window it answers empty, and the currency test reads empty as
*"nothing on screen contradicts the cache — keep it."*

That reading is right for the case it was written for: a user who pressed the
chord, got their numbers, then **closed** the waveform window should not have
them stripped off by the next press. Row V70 pins exactly that, and it is a good
row.

**What it misses is that XSCHEM has a second waveform surface.** The schematic
sheet draws its own graph, with its own cursors, and this same mode reads a
cursor off it on purpose — `cadence::_annot_tran_cursor` falls back to
`graph_flags` bits 2 and 4 and tags its answer `sheet`. So *"no ASE waveform
window"* is not the same as *"nothing on screen"*. On the sheet-graph path the
old defect is untouched: measured on both arms, the second press repaints the
first run's numbers under *"Showing each node's voltage at ..."* — RULING D5-1,
the very thing the item was chartered to stop.

**Three things generalise.**

1. **An empty answer is not a state; it is a bag of states.** This is the same
   lesson issues 0895 and 0896 taught one level down — an empty fingerprint and a
   matching fingerprint read alike at the caller — and the fix for those was to
   make the answer *classify itself* (`filegone` / `nopoints` / `ok`). The empty
   answer at this level was left unclassified, and it immediately hid a second
   meaning. If a helper can return "nothing", ask what the distinct reasons for
   "nothing" are before the caller branches on it.

2. **Two halves of one feature disagreed about what the user is looking at, and
   nothing made them agree.** The *cursor* resolver already knows perfectly well
   which surface answered — it returns `viewer` or `sheet`. The *currency* test
   never asks it. The information needed to close 0903 was already in the
   process, one proc away, and the two were written months apart against
   different mental models.

3. **A green row on the arm can be what hides the arm.** V70 is the only row on
   the empty-answer path and it asserts the cache is *kept*. Every row that
   stages a disagreement stages it through a viewer window, because that is the
   surface the driver's ruling named. So the suite is at ALL PASS on both arms
   with a live D5-1 violation in it — which is this branch's recurring shape (see
   Q60, and `CLAUDE.md`'s note about two defects shipping past twenty-eight
   passing checks). **A row that asserts a decision is not a row that tests the
   decision's boundary.**

*Practical rule:* when you make a cache revalidate, write down **who the
authority is** and then go looking for the users who are not talking to that
authority. Here the sentence *"consults the waveform window, and only that"* was
never written until the write-up, and writing it was what exposed 0903.

---

## Q60. My structural row greps for the thing it is about, and it is green. Why is that not enough?

- **Asked:** 2026-08-28
- **Project state:** branch `annotate`, issue **0894**, the A12 pass on
  `tests/headless/test_op_annot.tcl` and `tests/run_regression.tcl`.

**Because a grep over a block matches the PROSE about the thing as readily as
the thing.** Two structural rows shipped in the same commit, both green, both
satisfiable with the thing they name entirely deleted. Neither was carelessly
written; both fell into a trap that generalises.

**Trap 1 — the search window was a block, and the block talks about itself.**
The row asserted that the new regression display arm routes through the virtual
display helper: `regexp {devdisplay\.sh|\$dd} $LOOP` over the whole `foreach`
body. Strip the routing out completely — so `tclsh run_regression.tcl` opens
real xschem windows on the human's own screen — and it still answered 1, twice
over: the liveness variable is called `$dd_alive`, and the sentence the runner
prints when no virtual display is up contains the words
`tests/headless/devdisplay.sh start`. A block that explains itself in comments,
variable names and user-facing strings will satisfy almost any keyword taken
from its subject.

*The rule:* **assert about the smallest span that can carry the claim.** Here,
the ONE line that launches the binary — `set LAUNCH` to the line matching
`\$xschem_cmd`, then require the routing on that line. Verified 1 → 0 across the
removal, which is the only evidence that a structural row works.

**Trap 2 — the slicing helper silently returned the rest of the file.**
`opa_proc_src` ends a proc at the next `\nproc `. `tests/run_regression.tcl`
contains exactly ONE proc, so the "proc body" was 100 of 137 lines — everything
to end of file, including the loop being asserted about. The row grepped that
slice for `NODISPLAY`, matched the loop's own printed message, and could not see
the classifier it was written to pin. **A slicing helper with no terminator in
sight fails open, and it fails open silently.** Slice by brace matching, and
prefer a needle only the target can carry — here the alternation
`NOGOLD\|NODISPLAY`, which appears in the classifier and nowhere else.

**The discipline both traps share, and it is the one from Q59 wearing different
clothes: a structural row is not finished when it is green. It is finished when
you have DELETED ITS SUBJECT and watched it go red.** Three of item A12's
guards were run through that and two of the three failed it. The third was a
behavioural roll-call (`V52`, "which refusals must put back what the press
attached") that had simply never been extended when a ninth refusal state
shipped — the same lesson from the completeness side, and the reason issue
**0897** now asks for that list to be derived from the source rather than typed
twice.

---

## Q59. My acceptance row drives the real path and it passes. How do I know the row is not hollow?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0881**, the A10 pass on
  `utils/annot_mode.tcl` and `tests/headless/test_op_annot.tcl`.

**Delete the thing the row is supposedly about FROM ITS OWN FIXTURE and re-run.
If the row still passes, it never tested that thing — no matter how faithfully
the fixture drives the product's real code.**

Issue 0881 is the whole argument. The transient annotation could not see the
`.raw` the waveform viewer had loaded, because the viewer keeps it in its own
window's context. **413 headless checks, 29 Tk checks and a zero-failure
`run_regression.tcl` were all consistent with the feature never having worked
from a bench**, because every row that covered the viewer path called
`xschem raw read` in its own fixture first — manufacturing a state the product
never produces.

So the fix's acceptance rows were written the hard way: the fixture supplies the
results through the product's own proc (`ase::attach_dbs`, `wviewer::attach_raw`)
and never by hand. That was still not enough. The first fix re-derived a PATH
from the session metadata rather than asking the viewer anything, and on those
fixtures both roads lead to the same file — so a verifier **deleted the viewer
attach from the acceptance fixture and every row stayed green**. The row was
faithful and hollow at the same time.

Three discriminators, in order of how much they cost:

1. **Delete the supply from the fixture.** A row that passes with the subject
   removed is decoration. This is one edit and it is the one that caught it.
2. **Make the two roads disagree.** Point the metadata at a decoy file carrying
   20 V and let the viewer hold the run carrying 2 V. Now only a build that
   really asks the viewer can paint 2. That is what rows V50 and B12g do, and
   B12g is the ONLY row in either suite that reds when the viewer consult is
   deleted — B12 and B12c, both labelled "acceptance", stay green.
3. **Assert the precondition as its own check.** The design window must be
   asserted EMPTY (`xschem raw loaded` = -1 *and* `raw sim_type` raising) at the
   moment before the gesture, in a row of its own, so the acceptance row cannot
   pass on a previous row's leftovers.

The general form, and it is the branch's recurring failure: **a fixture that
manufactures the state under test is not a test of how that state arises.** When
the bug you are chasing IS how the state arises, the fixture is the defect.

---

## Q58. My `.raw` fixture holds an `.op` plot and a `.tran` plot, and xschem says there is no `tran` analysis. Why?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0881**, writing a multi-plot
  ASCII raw fixture for `tests/headless/test_op_annot.tcl`.

**Each ASCII `Values:` block must end with a BLANK LINE, or the reader cannot
skip past the plot it does not want and never reaches the one you asked for.**

`skip_raw_ascii_points()` (`src/save.c:411`) walks forward to `line[0] == '\n'`
once per point and has no other terminator and no bound:

```c
if(line[0] == '\n') { dbg(1, "found empty line --> break\n"); break; }
```

A fixture whose first plot's values run straight into the next plot's
`Plotname:` header makes that walk eat the second plot, and the read reports
`extra_rawfile() read: <path> not found or no "tran" analysis` — which reads
exactly like a missing plot rather than a malformed one. Add the blank line and
the same file gives 5 points, `sim_type=tran` and the right value.

This is the fixture-writer's face of issue **0300**, which carries the same
walk's two live defects (no CRLF support, no bound) and the direction for a real
fix. Worth knowing because **every raw fixture in `tests/headless/` holds exactly
one plot**, so the ordinary bench file — a deck's `.op` and `.tran` in one raw —
is a shape the suite has never had, and it is the shape that hid a false refusal
in the transient annotation.

---

## Q57. My sabotage run reddened a big pile of rows and I blamed the guard. How do I know it was the guard?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0876**/**0879**, the A3h
  hardening pass on `utils/annot_mode.tcl`.

**Check the brace balance of the file you just edited, before you run anything.
A one-line `sed` into a braced Tcl body is a structural edit, and a broken one
reports a SUPERSET of reds that looks exactly like a well-covered guard.**

Measured. Neutralizing `cadence::_annot_ciw` by replacing *one line* of its body
with `return 0` left an unmatched `}` that closed the proc early. That variant
reddened **twelve** rows. Replacing the *whole proc* reddens the **three** the
guard actually owns. The twelve-row result is not a stronger signal than the
three-row one — it is a different bug, in the test harness, wearing the guard's
name.

This is almost certainly how issue **0876** came to record an S15b result that
three later runs could not reproduce, and whose stated cause is mechanically
impossible. The lesson generalizes past Tcl: **a sabotage variant that reds more
than you predicted is a reason to re-check the edit, not a reason to upgrade your
confidence.** A guard's blast radius can genuinely surprise you (S5 here reddened
13 rows against a predicted 1, correctly) — so the discriminator is not the count,
it is whether the file still parses as you intended.

The check costs one line and there is no excuse for skipping it:

```tcl
set f [open utils/annot_mode.tcl]; set d [read $f]; close $f
puts "complete=[info complete $d]"
```

`CLAUDE.md` already warns that **braces inside Tcl comments count**. This is the
same hazard from the other end: braces inside the text you *delete* count too.

---

## Q56. The restored binary's md5 doesn't match the original. Did my sabotage restore fail?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0876**, sabotaging guard **G10**
  at `src/scheduler.c:2372`.

**Probably not — check the SOURCE, not the binary. `src/scheduler.c:4343`
compiles `__DATE__ " : " __TIME__` into the program, so two back-to-back builds
of byte-identical source differ.**

Measured: exactly **one** byte differs between two such builds, a seconds digit,
confirmed with `cmp -l`. The other three files in that guard set — `save.c`,
`actions.c`, `callback.c` — do rebuild bit-identically, which is the trap: the
first several restores in a session reproduce the original md5 exactly, you come
to trust binary md5 as your restore check, and then the one variant that touches
`scheduler.c` looks like a failed restore and sends you hunting.

**The valid restore checks, in order:** `md5sum` the *source* against its backup;
`git diff HEAD -- src/` empty; `grep -rn SABOTAGE src/ utils/` empty; and the
baseline suite green. Binary md5 is a convenience that is only sound for
translation units with no `__DATE__`/`__TIME__`.

Related, and the reason this matters at all: the house rule is `cp backup
src/file.c && touch src/file.c`, **never `cp -p`**. A preserved mtime makes
`make` a no-op and every later number is measured against the previous sabotage's
binary — a failure that produces confident, green, meaningless output.

---

## Q55. I put a guard at the top of the function. Why did the thing it guards against still happen?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0872**, `cadence::annot_mode` in
  `utils/annot_mode.tcl`.

**Because the function went and CHANGED the state the guard had inspected. A gate
that runs before a search cannot speak for what the search brings back.**

The shape, and it is worth recognising because it reads as correct in review:

```
proc do_the_thing {} {
  if {![state_is_acceptable]} { return }   ;# the gate
  ...
  if {nothing is attached} {
     find_a_candidate_and_attach_it        ;# the state the gate inspected is now different
  }
  ...
  announce_success
}
```

RULING **0856** says the OP chords must do nothing, silently, on a transient
database. A gate was added at the top of `cadence::annot_mode` asking
`xschem raw sim_type`, and it deliberately answers **yes when nothing is
attached** — it has to, or pressing `6` with no database could never go and find
one. Measured: with a transient at the candidate path and nothing attached, one
`Alt-6` still wrote the mask, still attached the transient, and still announced
*"OP annotation ON (node voltages) -- loaded &lt;that transient&gt;"*. One key press
from the most ordinary desktop state there is, past a guard written for exactly
that ruling.

**The fix is to ask again, after the state changes, and UNWIND** — not to
strengthen the first ask. Making the first gate refuse a no-database session was
measured and reds six rows, because `6` with nothing loaded must still search,
still load, and still name the file it could not find.

Two details the unwind got wrong on the first attempt and that generalize:

* **Restore what the user had, not a zero.** The mask goes back to `$cur`. A
  press must not clear bits the press did not set.
* **Undo the side effect, not just the flag.** The database this proc attached
  itself is detached. Leaving a transient attached is not "nothing" — the
  waveform viewer would hold data the user never loaded, and cursor motion would
  start publishing from it.

**Why no suite caught it:** one row exercised the refusal with a database already
attached; another exercised the candidate search with no database on disk.
**Nothing composed them** — nobody put a transient at the candidate path. That is
the identical test-gap shape as issue **0869** one layer up, and it is the shape
to go looking for whenever two rows each cover "half" of a path.

---

## Q54. I bound `<Alt-Shift-Key-6>` and my chord never fires. Why?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0868** (the transient annotation
  chord), `src/cadence_style_rc`.

**Because on a US layout Alt+Shift+6 is not "6 with two modifiers" — it is the
keysym `asciicircum`, and Tk dispatches on the keysym.**

Measured with `wish` on `:99`. Keycode 15 is the pair `6 asciicircum`, so:

```
K plain-6            (keysym=6 state=0x00) -> KEY-6
K Alt+6              (keysym=6 state=0x08) -> ALT-KEY-6
K Alt+Shift+6-as-6   (keysym=6 state=0x09) -> ALT-KEY-asciicircum
K Alt+Shift+6-real   (keysym=asciicircum state=0x09) -> ALT-KEY-asciicircum
K Shift+6-real       (keysym=asciicircum state=0x01) -> NOTHING
```

Note the third line: even an event **synthesised** with keysym `6` plus Shift+Alt
dispatches to `<Alt-Key-asciicircum>`. `<Alt-Shift-Key-6>` never fires at all.

So the real bind is `<Alt-Key-asciicircum>`; the `<Alt-Shift-Key-6>` form is kept
only as the documented **non-US-layout fallback**, where the shifted `6` is
something else entirely. `src/cadence_style_rc` already recorded the identical
gotcha for Ctrl-Shift-4 → `dollar`, one screenful above.

**Why this bites so hard:** a landing that writes only the Shift-Key-6 form passes
every behavioural row in the tree — the mode itself works when driven from Tcl —
and is dead under the user's fingers. Nothing but a **structural** row (0868's
V20, which greps `cadence_style_rc` for both spellings) can see it, and no
automated row can press a physical Alt+Shift+6 at all; that stays a `look` debt.

---

## Q53. "Only when the user requests it" — is a scripted `xschem set cursor2_x` a request?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issues **0865** / **0868**, ruling D5-1.

**Unratified, and it is the sharpest question the annotation work has produced.**
The A3 crew answered *yes* and the user has not yet ruled (rule debt `0868`).

Issue 0865's complaint is real: with *Simulation > Graphs > "Live annotate probes
with 'b' cursor"* in its shipped **unticked** state, the sheet was acquiring a
node-voltage annotation nobody asked for, and then holding it while the cursor
moved away — a number not measured for the state it is shown in, RULING D5-1.

0865's own ruling was "gate every ungated publisher on that box". Measured, the
inventory behind it is wrong in both directions: `src/scheduler.c:12080`, named as
a publisher, sits inside `#if 0` and is **dead code**; and the
`backannotate_at_cursor_b_nograph()` arm of the same `xschem set cursor2_x` is a
**fourth** publisher nobody listed.

The distinction that was drawn instead:

| publisher | verdict | why |
|---|---|---|
| `raw_read()`'s tail (`save.c`) | **gated** | loading a waveform file is something the PROGRAM does |
| `descend_schematic()`'s tail (`actions.c`) | **gated** | so is descending a hierarchy |
| both `xschem set cursor2_x` arms (`scheduler.c`) | **left publishing** | somebody TYPED a sentence naming a time |

Supporting measurement: the waveform viewer's own `cursor_toggle` does
`xschem new_schematic switch` **first**, so its `set cursor2_x` publishes inside the
VIEWER's context and never reaches the design sheet. And gating the verb would
touch 43 call sites across five suites, three of which never mention the box, while
buying nothing — both plans leave the identical residual, a requested snapshot that
persists while the cursor moves on.

**What makes the residual acceptable at all** is the on-request door built beside
it (0868): before it existed, no gesture in the program could re-measure a
published number — not `s`, not the chord again, not `Ctrl-6` then the chord.

---

## Q52. A test says the value is on the schematic, and the schematic is blank. Why?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issues **0864**/**0865**/**0866**, ruling 0614.

**Because `xschem translate` is not a paint measurement, and two careful
findings came apart on exactly that.**

A node voltage reaches the sheet in two stages. First the token expands:
`xschem translate <inst> {@spice_get_voltage}` reads
`xctx->raw->cursor_b_val[]` under `!raw_is_digital(raw) && sch_waves_loaded()
>= 0 && annot_p >= 0` (`src/token.c`). Then, and only then, the text has to
survive **`text_hidden()`** (`src/actions.c`), where annotation classes answer to
the `annot_show` mask that `6` / `Alt-6` / `Ctrl-6` write. The mask's resting
value is 0, so a freshly loaded raw expands the token and paints nothing.

Measured on one fixture, one binary, one run — the difference is the whole point:

```
P1 shipped annot_show=0:  token='4'  PAINTED texts = d
P2 after Alt-6 (mask 2):  token='4'  PAINTED texts = d 4
P4 after Ctrl-6 (mask 0): token='4'  PAINTED texts = d
```

0864's verification used `translate` and concluded both that loading a raw paints
numbers nobody asked for and that no control takes them off again. Neither is
true; the mask does both jobs. **If a row or a probe claims something is or is
not on the schematic, it must read an SVG or PS export (or pixels).** The
suite's own `opa_l_print2` / `opa_l_seen` helpers exist for this.

---

## Q51. I unticked "Live annotate probes with 'b' cursor" and pressed `6`. Why did the box tick itself back on?

- **Asked:** 2026-08-27
- **Project state:** branch `annotate`, issue **0864** (fixed), **0865** (open).

**It was a bug, it is fixed, and the box now ships OFF.**

The checkbutton in **Simulation > Graphs** promised one thing — follow cursor B
and re-annotate as it moves — and secretly did a second: it was the *first* gate
on whether annotation RENDERED at all, in two places at once
(`op_annot::_annotated` for the device OP block that `6` draws, and six
`cursor_b_val[]` gates in `src/token.c` for the node voltages `Alt-6` draws).
Because unticking it blanked everything, the annotate path force-ticked it back
(`tclsetboolvar("live_cursor2_backannotate", 1)`) so `6` would still show
something — upstream's own patch for the same coupling, `89d847fb`, papering
over `96f80d1d`.

0864 split the two. The switch is no longer a render gate in either language,
the force-set is gone, and the default is back to upstream's original `0`. `6`
and `Alt-6` paint exactly what they painted before; what needs the box ticked is
the *following*: with it off, dragging cursor B no longer repaints the sheet.

⚠ **The half that is still open is 0865.** With the box off, a value that is
already on the sheet does not follow the cursor and `Alt-6` will not refresh it,
so the schematic can hold a number measured at a time point the cursor has left.
`Ctrl-6` clears it; ticking the box makes it follow again.

---

## Q50. My node voltages disappeared. I load a raw and the nets are bare until I press something. What changed?

- **Asked:** 2026-08-22
- **Project state:** branch `annotate`, issues **0613**/**0614**/**0615**/**0621**, spec `op_annotation.md` §4.8.

**They are now behind the annotation switch, on purpose — and the resting value
of that switch is `0`, which is the part nobody has ratified yet (issue 0621).**

Before this change, `@spice_get_voltage` texts on `lab_pin` / `ipin` / `opin` /
`vdd` / `lab_wire` / `ngspice_probe` — and the branch currents on `ammeter` /
`capa` / `ind` / `diode` / `isource` / `bsource` / `cccs` / `vsource` — appeared the
moment a raw was loaded, whatever the annotation mask said. That was the complaint in 0613
("node voltages are already displayed without asking for them") **and** the reason
`Ctrl-6` did not mean "everything off": it cleared the device OP blocks and left
every node voltage painted. Both halves are the same defect, and fixing it means
the voltages now follow `annot_show` bit 1.

⚠ **The two classes are on DIFFERENT bits (issue 0678).** Node voltages follow
bit 1 (`Alt-6`); **branch currents follow bit 0 (`6`)**, beside the device OP
blocks. 0614 first put both on bit 1; the user drove a real sky130 bench on
2026-08-24 and ruled the other way — a source's branch current is *that device's*
terminal current, i.e. device OP info like a FET's `id`, while a node voltage is a
property of the *net*. `Ctrl-6` still clears both, because it clears both bits.

### Three ways to get them back

```tcl
# 1. the chords, in a cadence_style_rc session
Alt-6                    ;# adds node voltages
6                        ;# adds device OP blocks AND branch currents

# 2. the menu, in the ASE-L session this schematic is bound to (issue 0682)
ASE-L > Results > Annotate > DC Node Voltages       ;# bit 1
ASE-L > Results > Annotate > Operating Point info   ;# bit 0
#    ⚠ THE `View > Show / Hide` PAIR IS GONE since 2026-08-24. It shipped for two
#    days (issue 0457(b)) and the same user reversed the placement on a real
#    sky130 bench: "We want to be like Cadence. It needs to ONLY be in ASE-L >
#    Results > Annotate > Operating Point Info", because "results (including OP
#    info) only make sense when there is a result loaded". Both entries are GREYED
#    until the session has a raw on disk, and ticking one attaches that raw to the
#    design if nothing is loaded there yet.

# 3. permanently, in ~/.xschem/xschemrc
set annot_show 2         ;# node voltages on from startup
set annot_show 1         ;# device OP blocks + branch currents on from startup
set annot_show 3         ;# ... both -- and THIS is the pre-0614 stock behaviour,
                         ;#     not 2: before 0614 the node voltages AND the branch
                         ;#     currents were both always-on (issue 0621)
```

### The chords are ADDITIVE now, which is not how they used to work

| chord | what it does | what it does NOT do |
|---|---|---|
| `6` | `annot_show \|= 1` — adds device OP blocks **and branch currents** (issue 0678) | never removes node voltages; **not a toggle** — press it twice and nothing changes |
| `Alt-6` | `annot_show \|= 2` — adds node voltages | never removes OP blocks |
| `Ctrl-6` | `annot_show = 0` | — this is the **only** off switch |

So `Ctrl-6` then `Alt-6` gives you node voltages **alone**, which the old
three-state cascade could not produce.

### And they are a different colour now

Node voltages moved to **layer 9** — white on the default dark palette, teal
(`#00aaaa`) on the light one — so you can tell them apart from the six-row device
OP block, which stays layer 15 (`#ff7777`). Branch currents keep layer 17
(`#00ffcc`). Remap or disable in one line:

```tcl
set annot_voltage_layer 4     ;# any layer index
set annot_voltage_layer -1    ;# off: fall back to each text's own layer=
```

⚠ Two gotchas worth knowing. **Disabling layer 9 in the Layers menu silently
removes every node voltage** — it looks exactly like the feature being broken.
And on a sheet built from the generic `devices/nmos4` / `pmos4` symbols, the
`vgs=` / `vds=` rows are a single composite text that the switch does **not**
reach, so they survive `Ctrl-6` in the OP block's colour (issue **0623**).

---

## Q49. Why is `@spice_get_current<n>` not handled anywhere, when the source mentions it?

- **Asked:** 2026-08-22
- **Project state:** branch `annotate`, issue **0614**, spec `op_annotation.md` §4.8.

**Because it does not exist.** It has no branch in `token.c` and never had one.
Its **only** appearance anywhere in the tree is a stale comment at
`save.c:5743` — `/* @spice_get_current or @spice_get_current<n> */` — and that
comment is where every later list of "the annotation token spellings" was
transcribed from, including issue 0614's own five-item list. A text spelled that
way renders nothing.

The real set is **six**, all verified live against a two-vector OP raw:

| spelling | handler | renders |
|---|---|---|
| `@spice_get_voltage` | `token.c:4821` | the net's voltage |
| `@spice_get_voltage(<net>)` | `token.c:4912` | ditto, named net — and the LCC rewrite at `save.c:5722` builds the **dotted-path** form `@spice_get_voltage(x1.inv.vout)` |
| `@#<pin>:spice_get_voltage` | `token.c:4315` | the pin's net voltage. The pin may be a **name** (`@#A:`) or an index (`@#0:`), and it may carry a bus range (`@#A[3:0]:`) |
| `@spice_get_diff_voltage` | `token.c:5094` | the two-pin difference |
| `@spice_get_current` | `token.c:5163` | the device branch current |
| `@spice_get_current_<param>(…)` | `token.c:4989` | a named device current |

`@spice_get_modelparam_<p>` and `@spice_get_modelvoltage_<p>` **are** matched (by
the regex at `token.c:4646`) and then silently produce nothing — issue **0418**.
That is why the annotation classifier deliberately does not classify them.

If you are writing a classifier over these, match the **whole string** (after
truncating at the first `(` when `)` is the last character), never a substring:
the tree ships 119 `@spice_get_node` records and 158 `vgs=…@#1:spice_get_voltage
- @#2:spice_get_voltage` composites that a substring match sweeps up, and they are
device OP info, not node voltages.

---

## Q48. My sky130 transistors used to show `id=` and `gm=` as soon as I loaded a simulation. They stopped. Where did they go, and how do I get them back?

- **Asked:** 2026-08-22
- **Project state:** branch `annotate` @ `df53d254` — issues **0475**, **0476**, **0457**, spec `op_annotation.md` S10.

**They were switched off on purpose, and there is a one-click way back.**

sky130's 40 shipped FET symbols each carried four texts baked into the symbol
file — `id=`, `gm=`, `vgs=`, `vds=` — 119 records in all. They rendered whenever
a raw was loaded, with no way to turn them off. The OP-annotation work replaces
them with one formatted block (six values by default: `id gm gds vgs vth vds`),
so leaving both on would print two sets of numbers over each other. The 119
records gained one token, `hide=true`.

### Getting the old texts back

**View > Show hidden texts.** That is the whole escape hatch — the token is
`hide=true`, which answers to `show_hidden_texts` and *not* to `annot_show`, so
the four come back at any annotation setting. Scriptable as:

```tcl
xschem set show_hidden_texts 1 ; set ::show_hidden_texts 1
xschem update_all_sym_bboxes
```

Set both halves. The C field is what drawing reads; the Tcl variable is what the
menu checkbutton and a later pull read, and writing only one leaves them
disagreeing.

**Permanently, for your own library**, delete the token from the symbol files:

```sh
find sky130A/xschem_libs/sky130_fd_pr -name '*.sym' \
  -exec perl -0pi -e 's/\{layer=(15|17)\nhide=true\}/{layer=$1}/g' {} +
```

Check first with `grep -rc 'hide=true' sky130A/xschem_libs/sky130_fd_pr --include='*.sym'`
— expect 119 records across 40 files before, 0 after.

### Why this is not simply a loss

Three things, in order of how much they matter:

1. **With no raw loaded the old texts were noise.** They rendered literally as
   `id=-  gm=-  vgs= -  vds= - ` on every transistor in the schematic. The new
   block draws nothing at all until there is data.
2. **The new block shows more, and formats it.** Six values in an aligned
   monospace column instead of four values in four separately-placed texts, with
   engineering suffixes and a consistent width.
3. **It is one keystroke.** `6` turns annotation on, `Ctrl-6` off, `Alt-6`
   cycles. The old texts had no switch of any kind.

### The honest catch

The new block only fires if XSCHEM has loaded `sky130_procs.tcl`, which happens
via `sky130A/cadence_style_rc`. **If your rc never sources it, you get neither
the new block nor the old texts** — that is real subtraction, and it is issue
0475's whole question. Ratified 2026-08-22: ship it, with *Show hidden texts* as
the way back. Issue **0457** tracks the missing stock control for the mask, and
until it lands the `6` key is the only affordance outside the cadence profile.

### What hiding them did NOT fix

Measured on the sky130 `bandgap_opamp` bench, 2026-08-22: the annotation block
still collides with the symbol's **geometry** text — `pfet_01v8`, `nf=1`,
`1 x 1 / 6` — and with the `VCC`/`VSS` pin labels, none of which carry a `hide=`
token or answer to any knob. On a typical instance **4 of the 6 rows are
unreadable**. Two adjacent devices in that schematic, `M2` and `M18`, show it
cleanly: identical code, one perfectly legible, one destroyed, purely by where
the block landed. That is issue **0605**, ruled 2026-08-22 as "the overlay's
position, size, layer, font and anchor will all become user-controllable —
later, after basic functionality."

So: hiding `id=`/`gm=` bought **no space**. It removed the duplicate, which was
its actual job.

### Not sky130

gf180's 38 records have shipped with `hide=true` all along. **IHP is the one PDK
whose annotation texts still answer to no knob at all** (2 inductor records plus
`annotate_fet_params`), as do 30 records in `xschem_library/devices/*.sym` —
issue **0476** records that as a deliberate omission, not an oversight.

---

## Q46. `xschem move_objects END` did nothing and my test still passed. Is a typo'd sub-verb an error now, and how far does the check reach?

- **Asked:** 2026-08-12
- **Project state:** branch `open_pdk` @ `d99f3791` + this session — issue **0266** (item D10).

**Yes — but only in the first two argument slots of the one-shot form.** Know exactly where the
line is, because the interesting half of this answer is what is still silent.

The mechanism: the verb dispatched on `argv[2]` with four bare `strcmp`s against the lowercase
literals `start`/`step`/`end`/`abort`, and *everything else* fell into the one-shot coordinate form,
whose only commit-vs-arm discriminator was an argument **count** (`argc > 3 + nparam`). Nothing ever
asked whether `argv[2]` was a number, so `atof()` turned every typo into `0.0`. Three shapes of
silent wrong answer followed, all measured: `move_objects END` armed a **deferred menu move**
(`ui_state 296 → 65832`) and committed nothing — the next ESC then deleted the paste the caller
believed it had dropped; `move_objects END 40 40` was worse, because `argc` alone put it on the
commit path with `dx = atof("END") = 0.0`, writing the document at the wrong coordinate with rc 0;
and a **truncated** `move_objects 40` armed too, which is the replay hazard, since a log is
`source`d as Tcl and every spelling answered `TCL_OK`.

**The ratified answer, in three parts:**

1. **A verb that cannot mean what it was handed says so.** An unrecognised, non-numeric dispatch
   slot is now a `TCL_ERROR` naming the token, not a silent arm. The sub-verbs stay
   **case-sensitive on purpose** — the alternative on the table was to accept `END` via the tree's
   existing `my_strcasecmp`, and that was rejected because it only *widens* the grammar of a verb
   whose log-replay surface wants exactly one spelling, and it still leaves `foo` and a truncated
   `40` arming silently. This is user-visible: a script that used to run past the no-op now aborts
   at that line. That is the point.
2. **Validate the argument shape, never the program state.** The check inspects only the TYPE and
   COUNT of the verb's own arguments. It adds no precondition to `move_objects <dx> <dy> …`, which
   still commits from any `ui_state` — that form is the replay/test seam (`WIRING.md` landmine 2),
   and gating it is how you break every test that drives the editor without a mouse.
3. **Order: refuse read-only first, validate second, side-effect third.** `scheduler_readonly_reject`
   stays the first statement of the branch, so a read-only buffer still answers "read-only" even for
   a bad spelling — the more important thing to tell the user. And the validator runs *before*
   `connect_by_kissing` is armed and before `select_attached_nets()` grows the selection, so a
   rejected line leaves nothing behind. Both orderings have a dedicated sabotage variant and a
   single witness row each; relocating the call by four lines reddens exactly one check.

**Where the line is** (this is the part to remember): the check guards `argv[2]` and `argv[3]` of the
**one-shot** form and nothing else. Still silent, still `atof`/`atoi`, still rc 0 —
`move_objects end END 40` commits at `dx = 0` (issue **0405**, and that is the very form the docs
recommend as the scripted commit constructor); `0 0 1 0 -anchor 50` drops the anchor and rotates
about the wrong pivot (**0406**, and truncation in that tail is what a corrupted *emitted* log line
actually looks like); `nan`/`inf` pass a `strtod` check and then corrupt or erase the saved record
(**0407**); and `copy_objects`, `rect`, `polygon`, `line`, `arc`, `circle` all still arm on an
unknown slot (**0404**). The general lesson: a validator earns exactly the promise it tests, and the
first draft of this one had three doc surfaces promising more than the code delivered.

---

## Q45. Something deselected while I was placing a label and the canvas went dead. Is that still a thing?

- **Asked:** 2026-08-11
- **Project state:** branch `open_pdk` @ `2f866dec` + this session — issue **0262** (item D8).

**No — the canvas repairs itself now. But the label you never dropped stays in the drawing, and it
still renames the net it landed on.** That trade is the whole decision, and it is deliberate.

The mechanism: `unselect_all()` zeroes `ui_state` wholesale, and a live placement preview is always
selected — so the gesture bits vanish without the placement teardown ever running. The flags that
say "a preview is live" (`sympin_preview`, `wirelabel_preview`) are *not* `ui_state` bits, so they
survived, and with them stuck the Button-1 select/grab block and `wire_label_try_commit()` both
refuse forever. **ESC could not repair it** — the teardown is gated on the very bit that is gone —
so the only recovery was to throw the document away.

Reachable how? Not just from scripts, which is what 0262 originally assumed. Measured: the
**default Ctrl+Button2 chord** (its pin-type-cycle fallback runs a bare deselect when the *Add Pin*
form is not the one that is open), the **Hilight ▸ Compare schematics** menu item (its entire body
is a deselect), and **Ctrl+S** (`save` deselects one line before it writes the file — issue
**0358**, which additionally writes the undropped object into your `.sch` and then tells you the
buffer is clean).

**The ratified answer, in two parts** — and the shape matters more than this one bug:

* **A. The dead-canvas half is fixed ONCE, class-wide, not door by door.** The tripwire that used to
  merely *report* this state now **repairs** it, at the two funnels every command and every GUI
  event passes through. So any door — the three above, or a fourth nobody has found — is now at
  worst *orphan-only*, never terminal. **No command was given a new `delete()`** to achieve that:
  gating the deselect verb would have put a silent delete behind 866 scripted call sites whose
  normal use is "deselect, then select this other thing" (including the Property form's **Cancel**).
* **B. A command that also *commits* or *persists* the stray object still needs its own gate**,
  because a repair happens afterwards and cannot un-write a file or un-emit a netlist. `netlist` got
  that gate (issue **0263**); `save` has not yet (issue **0358**).

**What you should do:** drop the label (click) or ESC it before you deselect, save or netlist —
same advice as Q41. If it happens anyway you will see one status line, *"Pending placement
abandoned…"*, the canvas will work again, and **you should look for a stray label** — undo removes
it. Watch out on a freshly-saved file: the stray object does not currently set the modify flag
(issue **0398**), so nothing will prompt you on close.

---

## Q44. Two commands both want the next Button-1. Who wins, and where is that decided?

- **Asked:** 2026-08-10
- **Project state:** branch `open_pdk` @ `ee290c5b` + this session — issue **0257** (item D6).

**The one the user pressed most recently wins, it takes ownership at its own VERB, and it must name
what it displaced.** Three ratified rules produce that answer together: "whatever you just pressed
is what you meant" (0240/0242/0243/0247/0265/0269), "gates live at the verbs, never at the shared
per-click primitive" (0243 F2), and "a teardown must name what it is tearing down" (0241).

Concretely, `xschem descend_pick` arms a click-pick. If net-highlight mode, deselect mode, or a
resting `persistent_command` wire already owns Button-1, the *press* used to be eaten by whichever
arm of `handle_button_press()` came first — the pick simply never happened, and in the wire case the
press even **started a wire** on the instance the user meant to descend into. The fix is not in the
press dispatcher. It is three statements at the top of the verb: tear down the wire/line command,
tear down the click mode, *then* set the arm bits, then say one sentence that names both
(`Descend: net-highlight mode ended -- click the instance to descend into (ESC to cancel)`).

Three things make this a pattern rather than a one-off:

* **Teardown primitives are named functions that return what they ended**, not inline bit-clearing:
  `abort_wire_line_command()`, `abort_placement_preview()`, `abort_pending_merge()`,
  `abort_shape_draw()`, and now `abort_click_mode()`. The name is what lets the caller compose an
  honest sentence, and every one of them must honour `xctx->gate_bypass` and touch no selection.
* **Order is load-bearing.** Several teardowns write `ui_state2` wholesale, so all of them run
  *before* the arming assignment. Getting this backwards silently deletes the arm you just set.
* **The gate is one-directional unless you write the other half.** D6 gated the pick against the
  modes; nothing gates the modes against a live pick, so the reverse order still swallows
  ([0386](issues/0386-entering-net-highlight-or-deselect-mode-over-a-live-descend-pick-arm-still-swallows-it.md)),
  and a live shape draw is a door nobody gated at all
  ([0387](issues/0387-descend-pick-neither-aborts-nor-names-a-live-shape-draw-and-clobbers-its-discriminator.md)).
  When you add a mode, add both directions.

A corollary about ESC: the arm's liveness test must not depend on a bit some *other* handler clears.
The descend continuation in `abort_operation()` used to require `MENUSTART && MENUSTARTDESCEND`, and
the matching ButtonRelease burns `MENUSTART` unconditionally — so precisely the stranded state that
most needs rescuing was the one ESC could not see, and command mode stayed suspended forever. The
discriminator alone (`MENUSTARTDESCEND`) is the honest test.

---

## Q43. Why did a fix with 67 green checks, a clean sabotage matrix and an adversary pass still get reverted?

- **Asked:** 2026-08-10
- **Project state:** branch `open_pdk` @ `b1326180` + this session — issues **0250/0252/0253/0261/0369** (item D5).

**Short answer: because every one of those checks addressed instances by name, and the user
addresses them by selection.** The suite and the user were exercising different code paths, so the
green was real and the workflow was still broken.

The fix added a chooser filter so the descend view list stops offering a schematic view the C guard
is going to veto (issue 0252). It decided with `xschem get_sym_type $symabs`. That command answers
correctly on a freshly loaded sheet and returns **empty once an instance is selected** — which is
exactly the state a user is in when they select an instance and press descend
([0379](issues/0379-get-sym-type-returns-empty-while-an-instance-is-selected.md)). The filter then
collapsed to a bare `[file exists]` test and dropped the schematic row for a `type=subcircuit`
whose child does not exist yet, deleting the create-the-child-by-descending workflow — the very
capability the rest of the same commit had gone out of its way to preserve.

The test row that was supposed to catch this (*"a subcircuit whose .sch does not exist yet is still
offered"*) passed, because it called `hi_descend inst=XN`. Nothing in the suite ever set a
selection first.

Three durable lessons:

1. **A test must reproduce the user's gesture, not just the user's intent.** `inst=<name>` and
   *select-then-descend* are different states. When a feature is reachable two ways, pin both, or
   the cheaper one silently becomes the only one you have covered.
2. **Sabotage verifies the mechanism you built, not the mechanism you needed.** All eight variants
   behaved, including the one aimed at this filter (S6 turned its row red exactly as predicted).
   Sabotage proves a check is load-bearing; it cannot tell you the check is asking the wrong
   question.
3. **Do not build a user-visible decision on an accessor whose stability you have not measured in
   the caller's state.** The lookup was correct in every state the tests put it in and wrong in the
   state that mattered. Read it once from the state the feature will actually run in before making
   it load-bearing.

Corollary for bundling: the 0250/0261/0369 verdict mechanism, the 0253 threshold work and the 0252
filter were independent, and one bad component forced all of them out. Land independent mechanisms
in independent commits.

---

## Q42. When should a refused operation tell the user, and when is silence the right answer?

- **Asked:** 2026-08-10
- **Project state:** branch `open_pdk` @ `ee290c5b` + this session — issues **0249/0251/0254/0256/0366** (item D4).

**Short answer: silence is correct exactly when nothing the user saw, typed or clicked
promised the operation.** Record the reason always; speak it selectively.

Descend was the case that settled it. It had thirteen refusal sites and no status protocol —
only one of them said anything, and that one used `dbg(0)`, which a desktop-launched user
never sees. A refused `xschem descend_symbol` and a successful one both evaluated to the
empty string, so no script could tell them apart.

The tempting fix — "make every refusal speak" — is wrong, and there is a committed
regression lock proving it: `tests/headless/test_descend_inert_class.tcl` pins that 262
shipped annotation symbols (`lab_pin`, `gnd`, `vdd`, `ipin`/`opin`, title blocks, probes)
must be refused **silently**. Pressing `e` with a title block somewhere in a rubber-band
selection is not a request to descend into a title block, and answering it with a status
line trains the user to ignore the status line.

So the shape is two mechanisms, not one:

- **Record always** — a reason token on the context (`xschem get descend_error`), written at
  every refusal, including the silent ones. Tests and scripts get a machine-readable cause
  even where the UI stays quiet.
- **Speak selectively** — a separate predicate decides. Loud when the user pressed the key on
  something they picked (nothing selected, ambiguous multi-selection, a `---MISSING SYMBOL---`
  box they clicked precisely to interrogate). Silent when the refusal is about an object the
  user never aimed at.

Two implementation lessons worth carrying:

1. **The silent sites must still build their message and pass `speak = 0`.** The first cut
   passed `NULL` instead, and a sabotage run that forced the predicate to "always speak" left
   the lock green — the silence came from a missing string, not from policy. A policy you
   cannot falsify is not a policy.
2. **The reason must be a second channel, never a widened result.** `xschem descend`'s
   `"0"`/`"1"` string is load-bearing in seven places, one of which compares it as a string.
   Reason codes go in a new key; the boolean stays a boolean.

**Speak via `statusmsg_hold()`, not `statusmsg()`** — a plain status message is immediately
clobbered by `select.c`'s `n= x= y= w= h=` info line (0248), so an ordinary `statusmsg()` on a
refusal is indistinguishable from not reporting at all.

**Related trap:** a refusal channel documents "empty means success", which makes every
*unreported failure* actively worse than before, because callers now trust the channel.
`descend_symbol()` still drops `load_schematic()`'s result and returns success for a failed
load — see **0369**. When you add a reason channel, audit the failure sites, not just the
refusal sites.

---

## Q41. I netlisted while a label was still riding the cursor. Is the deck safe, and where did my label go?

- **Asked:** 2026-08-09
- **Project state:** branch `open_pdk` @ `825d69ce` + this session — issue **0263**.

**The deck is safe now. The label is gone, deliberately, and the status bar tells you so** —
`Netlist: pending placement abandoned`, held for 5 s. Same for a paste riding the cursor
(`Netlist: pending paste abandoned`).

**What used to happen was much worse than "the label was included".** An undropped label preview is
a real `lab_pin` instance, so the netlister treated it as a label you had dropped and renamed
**the whole net** it happened to be sitting on. A cell that netlists as

```
R1 net1 GND 1k
R2 net1 GND 2k
```

came out as `R1 FOO GND 1k` / `R2 FOO GND 2k` — *both* devices, because it is the net that gets
renamed — in SPICE, Spectre, tedax, Verilog and VHDL alike, with no warning anywhere. And on a
hierarchical netlist the preview was then **silently committed**: the netlister saves the document,
netlists, and restores it, and the restore baked the preview in as an ordinary instance. Three ESCs
could not remove it, the modify flag still read *unmodified*, and the next save wrote it to disk.
The same round trip also turned a `place_symbol` preview into a real device and an undropped input
pin into a **port of the subcircuit**.

**Why the label is thrown away rather than kept.** This is the honest trade and it is written down
as an open question. Keeping the gesture alive across a netlist means preserving five different
pieces of gesture state through a full document save/restore, in five backend drivers. Abandoning
it is two lines at the verb, reuses the teardown every other gesture already uses, and — critically
— *the status quo was not "the gesture survives"*: the hierarchical netlist already destroyed it and
gave you an object you could not delete. So the change trades a silently wrong netlist plus an
undeletable stray object for a cancelled label you were told about.

**What you should do:** drop the label (click) or ESC it before you netlist, exactly as you already
do before saving. A netlist with nothing armed is completely unaffected — the gate is a no-op, and
that is asserted by test, because it is what keeps the committed golden decks byte-identical.

**Still rough** (filed, not fixed): if a *previous* action stripped the gesture bits without tearing
the preview down (issue **0262** — the bare `unselect_all` verb, reachable after a property edit or
from Compare Schematics), the stray object is by then an ordinary instance and the netlist will
still emit it. *(2026-08-11: 0262 has been decided — see Q45 — and this stays true. The repair
brings the canvas back and deletes nothing, so the stray object still reaches the deck, and on a
freshly-saved file `modified` can still read 0 while it does: issue **0398**.)* And pressing **undo** after the abandon brings the preview back as a committed
instance (issue **0361**) — the same thing ESC has always done.

---

## Q40. I started drawing a rectangle, changed my mind and pressed `w`. Both were armed at once and nothing worked until ESC. Fixed?

- **Asked:** 2026-08-09
- **Project state:** branch `open_pdk` @ `6e7f1c55` + this session — issue **0269**, phase 3 of
  `doc/claude/suggestions/plan_modal_gesture_exclusion.md` (the last open phase).

**Yes.** Starting a rectangle, polygon, arc, circle or zoom box and then pressing anything else now
**abandons the shape** and starts what you actually pressed. The status bar says which verb took
over (`Wire: in-progress shape abandoned`), held for 5 s.

**What was happening.** The shape draws were the last gesture family with no teardown at all. Their
state bits were set when you armed them and cleared only when the gesture *finished*, so a second
gesture armed straight on top: `r` then `w` left both live. That is not merely untidy, because the
click handler tests every shape bit **before** the branch that would let a placement or a paste land
— so while a shape is armed no click can complete anything else. With a half-drawn **polygon** it
never resolves at all: every click just adds another polygon point. ESC was the only exit, and it
had to serve two gestures at once.

**What changed for you, concretely.**

- Any draw, placement, paste, insert, undo or redo cancels a live shape draw — including the two
  cadence-mode cases where the shape is armed but you have not clicked yet.
- The reverse too: starting a shape now cancels a live wire draw, a pin/label/symbol/text preview,
  or a paste riding the cursor. It used to cancel only the wire draw.
- A half-drawn **polygon** is discarded when another gesture takes over. Pressing **ESC** on one
  still closes and commits it, exactly as before — that is the gesture's own terminal, and it is
  unchanged deliberately.
- `z` (zoom box) used to do *nothing at all* while another draw was live. It now cancels that draw
  and starts the zoom box.
- Three side defects went with it: arming a polygon no longer marks a clean file modified with
  nothing drawn (**0270**); `Ctrl+V` / File ▸ Merge now cancels a wire you were drawing, which three
  documents claimed it already did and it never did (**0271**); and `xschem circle` /
  `xschem zoom_box` — the scripted forms, whose key and menu twins were already covered — now cancel
  what is live, with `circle` also gaining the read-only refusal its `arc` sibling always had
  (**0272**).

---

## Q47. Why did a digital signal have to be "bridged" to analog before I could plot it — and is that still true?

- **Asked:** 2026-08-08
- **Project state:** branch `fluid-editing` @ `1d776f33` + this session — §C of
  `doc/claude/specs/mixed_signal_signal_browser.md`.

**It was true. As of §C it is no longer true for anything a Verilog block dumps to VCD.**

**Why it was true.** Three separate facts stacked up, and you needed all three to go away:

1. **XSPICE event nodes never enter the `.raw` file.** Not with `save all`, not with an explicit
   `save <node>`. Measured on a 2-node digital chain: `save all dclk dq` produced a raw whose
   variable list was `time i(abr2) v(aq) v(clk) i(vclk)` — both event nodes simply absent.
   ngspice's raw writer only knows about analog nodes.
2. **Under `d_cosim`, only module PORTS cross the shim boundary at all.** The shim walks
   `inputs.h`/`outputs.h`/`inouts.h` and nothing else, so a signal internal to the Verilog never
   reaches ngspice in any form, bridged or not.
3. **xschem could not read VCD.** `src/rawtovcd.c` is an *exporter*; `raw_read()` read spice raw
   and nothing else.

So the only way to see a digital node in a waveform was to give it an analog identity — put any
analog load on it (a plain `robs <net> 0 1meg` inside a code block is enough; no symbol needed) and
ngspice auto-inserts a `dac_bridge`, after which it lands in the raw under its hierarchical name.
That works, but it only ever worked for nodes at the *boundary*. An internal signal of a Verilog
module had nothing to attach a resistor to.

**What changed.** Fact 3 is gone: `src/vcd_read.c` reads a VCD into the same `Raw` structure the
spice parser produces, and registers it in `xctx->extra_raw_arr[]` as an ordinary database. Nothing
downstream knows it came from a VCD — `xschem raw info` lists it, `xschem raw value` reads it, the
Signal Browser's all-databases reader enumerates it. Fact 2 is gone too, on the simulation side:
the patched Verilator shim in `tools/cosim/` dumps the model's full internal hierarchy.

Concretely, on the reference testbench, `phase half prev next_count tc carry` appear **nowhere in
the raw file** and are now browsable.

**What bridging is still for.** Anything you want in the *raw* — because it is part of an analog
measurement, or because you want it on the same trace as an analog signal today. Plotting an analog
and a digital database on one time axis is §D and is not done yet.

**Two things to know when you look at the numbers.** A VCD stores integer ticks scaled by
`$timescale`; the reader converts to seconds once, at read time, so the X axis matches the raw with
no unit juggling. And a digital `0`/`1` reads back as `0.0`/`1.0`, while `X` and `Z` read back as
`0.5` and `0.3` — deliberately *not* `0`, so an unknown can never be mistaken for a low.

---

## Q39. I had the Add Wire Label form open, pressed `Ctrl+A`, then closed the form — and my whole schematic was gone. Is that fixed?

- **Asked:** 2026-08-08
- **Project state:** branch `open_pdk` @ `d9c6a8e5` + this session — issue **0241**.

**Yes, fixed.** And it was as bad as it sounds: no `Delete` key, no ESC, no confirmation, and the
dirty flag said *unmodified* afterwards, so the emptied drawing closed without a "unsaved changes"
prompt and `reload` succeeded silently. One `undo` brought it back in the simple case, but not if
you had edited anything after opening the form.

**Why it happened.** Cancelling a cursor placement removed the preview with an internal delete —
and that delete is *selection-scoped*. It only ever worked because the arm left exactly the preview
selected, and nothing defended that: the Add-Label / Add-Pin / Insert-symbol forms are **modeless**,
so `Ctrl+A`, Edit ▸ Select all and `select_dangling_nets` were all reachable in between, and none
of them knows a placement is armed. It was never a `Ctrl+A` bug — anything that grew the selection
did it.

**What it does now.** The arm records *what the preview is* (per-object durable ids), and the
cancel re-selects exactly that before deleting. Your other objects are deselected but stay in the
drawing. Three more doors were closed with it:

- **the form's own window-close button** (the shortest route — it calls the same cancel);
- **typing one more character in the Name field**, which re-arms and dropped the old preview the
  same way — this one needed no cancel gesture at all;
- **pressing `w`** on a live preview, which used to *refuse* while several objects were selected
  (statusbar: *"finish or ESC the pending placement first"*). That refusal existed only because of
  this bug. It is gone: `w` now abandons the placement and starts drawing like every other verb,
  and what else you had selected survives.

**Paste / merge: scoped too, as of 2026-08-08 (issue 0244 part B).** `Ctrl+V` then `Ctrl+A` then ESC
used to be the same wipe on a sibling code path, and worse — the emptied drawing also reported
itself *unmodified*, so nothing prompted. Both are fixed: the cancel now removes exactly what the
paste brought in, and the `*` stays on the title if the document had unsaved edits before the paste.
One user-visible consequence to expect: **ESC-ing a paste no longer cleans the "unsaved changes"
star**, so Close / Quit / File ▸ New prompt again where they had gone quiet. That is the intent, not
a regression.

---

## Q38. I pressed `w`, started drawing, then pressed `r`. Nothing happened — why, and what does it do now?

- **Asked:** 2026-08-07 (in the GUI, under `src/cadence_style_rc`)
- **Project state:** branch `open_pdk` @ `465223be` + this session — issues **0247** / **0248**,
  phases 1-2 of `doc/claude/suggestions/plan_modal_gesture_exclusion.md`.

**Before:** the rectangle armed but could never start. Measured `ui=65537`
(`STARTWIRE|MENUSTART` + `MENUSTARTRECT`) with `last_command=1`: two modal gestures live at once,
and the click handler tests the wire first, so every click you gave the rectangle went to the wire.
ESC was the only way out. Infix mode had the same dead end with two rubber bands on screen.

**Now:** `r` abandons the in-progress wire and starts the rectangle — the same rule `l` and `p`
already followed (Q35), and `w` in the other direction (Q36): *whatever you just pressed is what
you meant*. Nothing is committed by the abandoned draw (a wire only exists once its second point
lands), and the status bar says `Rectangle: in-progress wire abandoned`.

The rule now covers **every** verb that can arm a second modal gesture on a live wire/line draw:
the shape draws `r`, `Shift+P`, `C`, `Ctrl+C` and their context-menu picks; the placements
`Alt+Shift+L`, `Ctrl+P`, `Ctrl+Shift+P`, `t`, Graphs ▸ Add graph / Add image, context-menu Insert
symbol / Insert text, the `I` and Insert keys, and a screen grab; plus the scripted arms
`xschem rect|polygon|arc [gui]`, `net_label`, `place_text`, `place_symbol`, `add_graph`,
`add_image`. It applies in both interface modes — including `infix_interface 0` (cadence), where
the shape arms on the first CLICK, which is exactly the click the wire was stealing.

Two things it deliberately does NOT do:

- **Coordinate/commit forms are untouched.** `xschem rect x1 y1 x2 y2`, `xschem polygon ...`,
  `xschem arc x y r a b layer`, `add_wire_label -drop`, `add_symbol_pin <x> <y> ...` store an object
  outright and arm nothing, so they leave a live draw alone — they are the replay/test seams.
- **`Ctrl+V` merge is still an exception**, in both directions: a merge preview carries different
  state (`STARTMERGE`) whose teardown needs issues 0242/0244 first.

Note that a follow-up dialog cannot undo the cancel: `t` opens the text dialog and Add image opens a
file chooser *after* the wire has been abandoned, so cancelling the dialog does not bring the wire
back. That matches component insert, which has behaved this way since 2026-08-07.

---

## Q37. The status bar keeps telling me things I never see. Is it lying?

- **Asked:** 2026-08-07
- **Project state:** branch `open_pdk` @ `465223be` — issue **0248**.

It was. `.statusbar.1` (the wide right-hand field) had one writer, `statusmsg()`, and two
high-frequency clobberers: the pointer readout `mouse = x y - selected: N w= h=`, refreshed on any
event once the pointer has moved 8 pixels **and only while a gesture is armed** — which is exactly
when a gate message has something to say — and, for placement verbs, the object-info line
`n=   0 x = ... w = ... h = ...` that the editor prints when it selects the preview it just placed,
one call after the gate message. So `Wire: pending placement abandoned` was written and destroyed
before a hand already in motion could read it. Measured: 25 mouse-motion events after the gate, the
field read `mouse = 150 100 - selected: 0 w=250 h=200`.

Now a gate or prompt message **holds** the field for 5 seconds, or until your next click — the click
releases it deliberately, so the live `w=`/`h=` size readout you use while dragging comes straight
back. An ordinary status line issued while a hold is up is dropped; a newer gate/prompt line
replaces it. Scripts can post their own line with `xschem statusmsg {text}`, which always wins.

The verb-noun prompts got the same treatment: `Move: click an object to move it`,
`Copy: …`, `Stretch: …`, `Rotate: …`, `Flip: …`, `Descend: click the instance to descend into`.

---

## Q36. And the other way round — I pressed `w` while a pin/label preview was stuck to the cursor. What happens?

- **Asked:** 2026-08-07
- **Project state:** branch `open_pdk` @ `bd61efed` + uncommitted — issue **0243** F2/F3 fix.

**The pending placement is abandoned and the wire starts.** Same ratified rule as Q35, applied to
the reverse door: whatever you just pressed is what you meant. The preview instance is removed
without burning an undo entry (the arm's single baseline is the only rollback point), the statusbar
says `Wire: pending placement abandoned`, and you are drawing wire from the cursor.

This closes a genuinely stuck state, not just an untidy one. With both armed, the click handler
tests `STARTWIRE` before the placement, so every click fed the wire and the preview could never be
dropped. Add-Wire-Label had an accidental escape hatch — typing one more character in the form
re-issues its `-place`, which hits the Q35 gate and frees the wire while keeping the preview —
but **Add-Pin had none**: ESC was the only exit and it threw the pin away.

**No exceptions any more.** Until 2026-08-08 the wire verb *refused* when a **multiple selection**
was live (a `Ctrl+A` under the preview, say) and said *finish or ESC the pending placement first*:
the teardown was a delete of the selection rather than of the preview, so abandoning there would
have taken your drawing with it. Issue **0241** scoped the teardown to the preview's own identity,
so the carve-out is gone — the verb abandons the placement and starts drawing no matter what else
is selected, and **what else is selected stays in the drawing**.

Every wire/line verb does it: `w`, Shift+L (graphic line), `W` / cadence `s` (snap wire), the
context menu's Insert wire / Insert line, the Wire and Line menu entries and toolbar buttons, and
scripted `xschem wire gui` / `xschem line gui` / `xschem snap_wire`. The gate is **not** in
`start_wire()` itself, because that function is also what a *click* calls to continue a running
draw (under `persistent_command` every press goes through it) — a teardown there would delete your
pending placement on an ordinary click one event after the keystroke. The scripted coordinate forms
(`xschem wire x1 y1 x2 y2`) commit a wire outright, arm no draw, and are deliberately not gated:
they are the replay/test seams.

Related: ESC now also cleans up properly after the arms that zero wire *command* mode (`r`, `P`,
`t`, …). Before, one ESC could leave `STARTWIRE`/`STARTRECT` set with no owner to erase the band —
the "grey lines of the same dimensions as the wire" of the 0240 report. See issue **0243** F3.

---

## Q35. I pressed `l` while still drawing a wire and everything broke. What does `l` do mid-draw now?

- **Asked:** 2026-08-06
- **Project state:** branch `open_pdk` @ `aabf354e` + uncommitted — issue **0240** fix.

**It cancels the wire you were drawing — or just leaves wire mode if no segment is in progress —
then opens the Add Wire Label form.** That is the
user-ratified behaviour as of 2026-08-06 (the alternatives considered were: ignore `l` with a
statusbar hint, or silently *finish* the wire at the current point). Nothing is committed — an
abandoned draw leaves no copper, burns no undo baseline, and the statusbar says
`Add Wire Label: in-progress wire abandoned`. A wire armed from the **menu** but not yet clicked is
dropped too, and wire *command* mode is left, so the next click does not restart a wire underneath
the new label preview.

That last part matters more than it sounds. After you end a segment with a double-click you are
still in wire mode (the diamond snap cursor is up) even though no wire is in progress — and with
`persistent_command` on (`cadence_style_rc`) the next canvas click is claimed by the wire command
*before* any placement can see it. So arming a label there without leaving the mode meant every
click started a new wire while the label preview kept following the mouse. `l` now leaves the mode
in all three of its states: live draw, menu-armed, and resting.

Why it cannot just let both run: `end_place_move_copy_zoom()` tests `STARTWIRE`
(`callback.c:2809`) **before** the placement arm (`:2864`), so while a wire draw is live every
click is consumed by the wire and the label can never reach its drop gate — exactly the
"XSCHEM wants to keep drawing wire" the report described. Two modal placement gestures at once has
no good meaning; one of them has to yield, and the one you just asked for wins.

The second half of that bug was worse and is also fixed: `ESC` used to *return early* out of
`abort_operation()` to preserve persistent wire mode, skipping the teardown below it. With a label
preview co-armed, that dropped `START_SYMPIN` while leaving `sympin_preview = 1` and the preview
instance committed in the drawing — after which the click-select guard
(`… && !xctx->sympin_preview`, `callback.c:7815`) was false forever and nothing could be selected,
dropped or cancelled again. The grey wire-shaped ghost lines and the dead zoom were the same thing:
the rubber bands are only ever erased while their `ui_state` bit is set. ESC now tears down both
gestures; the two-stage ESC for a *plain* wire draw (first press ends the segment, second leaves
wire mode) is unchanged.

**`p` (Add Pin) and component insert now do the same** (ratified 2026-08-07, issue **0243** F1):
arming either abandons a live wire/line draw, in all three states, through the one shared
`leave_wire_draw_for()` gate. The remaining placement verbs — `t` (text), `r`/`P` (rect/polygon),
`Alt+L`/`Ctrl+P` (`net_label`), graph/image insert, `Ctrl+V` merge — are still ungated and tracked
in 0243. Related open items found while fixing this: **0241**, **0242**, **0244**, **0245**,
**0246**.

---

## Q34. Now a net label follows the wire when I move it, and it rotates with it. What changed, and can I turn it off?

- **Asked:** 2026-08-06
- **Project state:** branch `open_pdk` @ `a72ddb34` + uncommitted — `wire_label_ride.md`
  **S3 (R3 = RIDE)** just landed on top of S0 + S1 + S2.

That is the fix for issue **0237**, and it supersedes Q33 below — read this one first.

Before S3, moving a wire out from under a net label left the label behind and the net silently
reverted to `#netN`. Now the label rides: at move START the gesture records which copper each
*stationary* label is sitting on, and at every drag step (and at release) that label is placed on
its copper's new geometry. Rotating or flipping the wire rotates and flips the **label's own text**
too, which is the Cadence behaviour and the part of R3 that is not just a translation.

Three things worth knowing:

- **It is not a Cadence mode.** 0237 reproduced on stock defaults as well — nothing ever split
  there, so the label was never on an endpoint and nothing ever rescued it. `label_ride` defaults to
  **1** for everybody.
- **It replaces the little rescue wire, it does not add to it.** `connect_by_kissing()` used to mint
  a zero-length stub wherever a moving wire's endpoint coincided with a stationary label's pin, and
  the drag rubber-banded that into a real wire. That is gone for labels (device pins and
  `ipin`/`opin`/`iopin` keep it). The same preference switches both, on purpose: `label_ride 0`
  gives you the old stub **and** no ride, so you get the pre-S3 behaviour exactly rather than a
  label with neither.
- **A label whose copper only PARTLY moves stays put.** If it sits at a crossing or an L-corner and
  only one of the wires is in the move, it is still connected to the one that stayed, so it does not
  travel. Same for a label sitting on a stationary device pin.

Escape hatch: `set label_ride 0`. As with `label_splits_wires` there is no menu entry — it is a
one-release hatch, not a feature toggle.

What is *not* covered, so you know where the edge is: dragging the **label itself** with the
keyboard stretch (`m` / Ctrl-m) still detaches it, because those paths do not arm
`connect_by_kissing` and the leash that would catch it is deliberately gated on that. That is issue
**0238**'s own one-line fix, still open. The mouse connected drag has been leashed since S1.

---

## Q32. Clicking either side of a net label used to select just that piece of wire, and now it selects the whole run. Did something break?

- **Asked:** 2026-08-06
- **Project state:** branch `open_pdk` @ `8fee6129` + uncommitted — `wire_label_ride.md`
  S2 (R2) just landed on top of S0 + S1.

No — that is the feature, and it is the one thing S2 deliberately gives up. `wire_segment_splitting.md`
made xschem split a wire in memory at every **attachment point** so each inter-attachment span became
an independent click target, and it counted a net label's `PINLAYER` rect as an attachment. S2 says a
net label is a **name**, not a terminal: it no longer cuts the wire it taps. A **device** pin still
does, so the resistor-tap case the splitting feature was built for is untouched — on the original
fixture (a run tapped by a label at x=−80 and a resistor at x=0) you now get **2** clickable segments
instead of 3, and the resistor's boundary is still there.

Three things worth knowing about it:

- **It only affects you if Auto Join/Trim Wires is on** (`autotrim_wires`, which `cadence_compat`
  force-enables). With stock defaults nothing ever split at a label, so nothing changes.
- **Nothing on disk changes, and connectivity does not change.** What binds a label to a net is
  `touch()` in `name_attached_inst_to_net()` (`src/netlist.c`), which is interior-inclusive — the
  split was never what made the connection. The save path's coalescer was always pin-blind, so the
  split never reached a `.sch` either.
- **It fixes a real bug in the other direction.** Splitting *both* wires where they cross gives four
  segments a coincident endpoint, and coincident endpoints *are* connectivity. So a label with an
  **empty** `lab=` sitting on a crossing — a label that names nothing at all — silently merged two
  independent nets. Measured: four resistors on one net before, two after.

Escape hatch if you want the old boundaries back: `set label_splits_wires 1`. It restores the pre-S2
behaviour exactly, including the crossing short. ~~There is one other reason you might want it right
now — see Q33.~~ (That second reason was the issue-0237 mask; **S3 removed the need for it the same
day** — see Q34.)

---

## Q33. Since that change, dragging a wire out from under a net label loses the net name. That used to work. Why?

> **SUPERSEDED 2026-08-06 by Q34 above — S3 landed the same day and this no longer reproduces.** The
> answer is kept because the *mechanism* generalises and is worth reading: it is the worked example
> of "removing manufactured endpoint coincidence removes rescues you did not know keyed on it"
> (`WIRING.md` landmine 15). All three rows of the table below now read `strands 0` / `VOUT`, and
> `label_splits_wires 1` is no longer a mitigation for anything.

- **Asked:** 2026-08-06
- **Project state:** branch `open_pdk` @ `8fee6129` + uncommitted — `wire_label_ride.md` S2 landed,
  **S3 not yet**.

It used to work **by accident**, and S2 removed the accident. This is issue **0237**, and until S2 it
only reproduced for stock-config users; now it reproduces for `cadence_compat` users too.

The mechanism is worth understanding because it generalises. Splitting the wire at the label's pin
put the label on a wire **endpoint**, and two entirely separate rescues fire only on endpoint
coincidence:

- `connect_by_kissing()`'s **wire-endpoint arm** (`src/actions.c`) found the stationary label in
  `instpin_spatial_table` at the moving wire's endpoint and minted a tether stub. Interior to a
  single unsplit wire, there is no endpoint there to find.
- `select_attached_nets()`' **ELEMENT arm** (`src/select.c`) fires only on `endpoint_near`, which is
  what used to make a `stretch` drag of a mid-span label carry its wire along (issue **0238**'s
  cell).

Neither was designed to protect a label; both did, as a side effect of geometry the splitter
manufactured. Measured on 0237's own repro — label stationary, wire translates, connected drag:

| config | wires | strands | net |
|---|---|---|---|
| `autotrim_wires 0` (stock default) | 1 | 1 | `#net1` |
| `autotrim_wires 1`, `label_splits_wires 1` (pre-S2) | 3 | 0 | `VOUT` |
| `autotrim_wires 1`, `label_splits_wires 0` (S2) | 1 | 1 | `#net1` |

So no new failure mode was invented — you now get the same result a default-config user has always
had — but if you were relying on the mask, it is gone. The real fix is **S3 (RIDE)**: the label
follows its wire's new geometry, orientation included, for every config at once. Until S3 lands,
`set label_splits_wires 1` restores the mask exactly.

Note what is *not* affected: dragging the **label itself** on a connected drag. That is S1's LEASH,
it is gated on `connect_by_kissing`, and it measures 0 strands in all three configs above — S2 is a
no-op for it, because the leash always resolved its owner as the whole **collinear run** rather than
one wire record, precisely so split points were invisible to it.

---

## Q31. Dragging a net label used to leave a little wire behind, and now it doesn't. What changed, and how is the label still connected?

- **Asked:** 2026-08-05
- **Project state:** branch `open_pdk` @ `74ef1aed` + uncommitted — `wire_label_ride.md`
  S1 (R1 + LEASH) just landed on top of S0's strand oracle.

The little wire was never the connection. It was `connect_by_kissing()`
(`src/actions.c`) dropping a **zero-length `SELECTED1` stub** at every moving instance pin that
started on stationary copper; the drag then rubber-banded that stub into real wire. For a device
pin that is exactly right — the pin *is* a terminal and it must stay wired. For a `type=label`
instance it is an artifact with three costs:

- sliding the label **along** its own wire leaked a duplicate collinear `N` record;
- dragging it **off** the wire left a permanent perpendicular stub, and that stub is a genuine
  third endpoint, so `merge_collinear_wires` refuses to weld across it — one `N` record on disk
  became three;
- under `autotrim_wires` a *nameless* label at a wire crossing silently merged two nets.

What actually binds a label to a net is `touch()`: `name_attached_inst_to_net()`
(`src/netlist.c:1034`) binds an instance pin to any wire whose span contains that pin coordinate,
**interior included**. So a label sitting mid-wire is connected without any split, any stub, or
any endpoint coincidence. Measured on the shipped corpus: split and unsplit produce byte-identical
SPICE across 244 schematics.

S1 therefore skips labels in that kissing arm (`inst_is_netlabel()`, `src/check.c` — deliberately
`strcmp(type,"label")`, so `ipin`/`opin`/`iopin`/`bus_tap` keep every behaviour they have) and
replaces the stub with a **leash**: at move START the gesture records which copper each *selected*
label was sitting on, and at move END a label whose pin left that copper is projected back onto
it, clamped to its endpoints (`label_ride_capture` / `label_ride_apply`, `src/move.c`). So you can
slide a label along its wire, you cannot drag it off, and neither gesture creates copper.

Four scoping facts worth knowing:

- **The rule is "it may not leave its OWN copper", not "it must end up on some copper".** Those
  differ whenever the drag lands on a *neighbouring* wire, a device pin, or another label's anchor:
  under the weak rule the label would quietly desert its net and rename what it landed on. The
  owner never changes (spec R7 / §5.4). The owner is the whole **collinear run** through the
  anchor, so the segment splits `autotrim_wires` introduces are invisible to it — the label slides
  across them freely.
- **It only applies to the connected drag.** The leash is gated on `xctx->connect_by_kissing`, so
  `m` (and every mouse stretch) leashes; Shift-M / the Ctrl+LMB detach do not, and there a label
  still detaches — that is what the modifier means, and it is how you deliberately move a label to
  a different net.
- **A label on a bare device pin is leashed to that pin**, not to a wire. 36 % of shipped labels
  sit on a device pin with no wire under them (the gnd/vdd idiom); without this they would have
  been silently orphaned by the same change.
- **A label that was already off copper is left alone.** The rule is *conservation* — no gesture
  takes a label off copper that was on copper — not prohibition. 91 labels across 21 shipped files
  sit off copper on purpose (`verilog_type=` declaration blocks parked off-sheet, `type=label`
  symbols used as pure graphics, wireless flyline fixtures).

Not yet done: a label does **not** follow its wire when the *wire* moves (that is RIDE, S3, and
issue **0237**'s own repro), and sliding past the end clamps rather than extending the wire
(R6, S5). See `doc/claude/specs/wire_label_ride.md` §7 and §14.

This supersedes the label half of **Q27** (W7's "keep the through-wire, drop one stub"): the
through-wire rule stands, the stub is gone.

---

## Q30. Ctrl+MMB cycles a pin's type (in/out/inout). How do I rebind that gesture to something else?

- **Asked:** 2026-07-19
- **Project state:** branch `fluid-editing` @ `74d1e03f` — the pin-type-editing slice
  (doc/claude/specs/pin_type_editing.md) just landed: `xschem set_pin_type` core verb,
  Ctrl+MMB placed-pin cycle (action id `edit.cycle_pin_type`), and the Edit Pin form.

The gesture is a row in the input action registry, so every generic remap route applies.
Three options, persistent first:

1. **Edit the user binding csv** (survives upgrades; the file-editable route). Copy
   `mousebindings.csv` (or `keybindings.csv` for a key chord) from the share dir to
   `~/.xschem/` and edit — the user copy is loaded after the shipped defaults and wins.
   The shipped row is:

       button,2,ctrl,canvas,edit.cycle_pin_type,

   Change device/code/mods as desired; a key example for `keybindings.csv`
   (`code` = X keysym, `mods` = `ctrl|alt|shift|super` joined by `+`, ctx
   `canvas|graph|global`):

       key,t,0,canvas,edit.cycle_pin_type,

   To *remove* the default chord, set its action column to `-`. Format details are in
   each csv's header comment.

2. **`xschem bind` / `xschem unbind`** — same table, scripted. Works in
   `~/.xschem/xschemrc`, `cadence_style_rc`, or live in the CIW:

       xschem bind key t ctrl canvas edit.cycle_pin_type
       xschem bind wheel up alt canvas edit.cycle_pin_type   ;# Alt+wheel-up cycles
       xschem unbind button 2 ctrl canvas                    ;# drop the default MMB chord

   Usage: `xschem bind <wheel|button|key> <code> <mods> <ctx> <action_id> [idle]`.

3. **Bind the raw verb** anywhere Tk reaches: the core is plain
   `xschem set_pin_type -cycle` (selection-based), and `addpin::cycle_type` is the full
   gesture (adds the pin-under-pointer pick when nothing is selected). A custom menu
   button, toolbar hook, or direct `bind .drw <Key-F9> {addpin::cycle_type}` all work —
   but prefer routes 1/2: registry-bound chords appear in the generated keyboard
   cheat-sheet and are action-logged.

---

## Q29. With the action-log / CIW coverage work in progress, what will a user actually *notice* differently when using the tool right now?

- **Asked:** 2026-07-14
- **Project state:** branch `fluid-editing` @ `e3764a07`. Action-log coverage was
  re-audited this day (`doc/claude/code_analysis/action_log_coverage_audit_and_core_selflog_refactor.md`):
  the "self-log at the C core" migration is ~70% landed, and the **first core-migration
  atom** — double-click connected-select — just shipped (`e3764a07`). This answer is a
  point-in-time snapshot; later atoms will widen what follows.

**Short version: the CIW log pane (and `Xschem.log`) is becoming a live, replayable transcript
of what you do — and each landed slice makes more of your gestures show up in it in real time.**
The value is not a new drawing feature; it is that the tool now *narrates itself* in a language
you can copy, replay, and script.

### What is visibly different today

- **Open the CIW** (the command/interaction window that auto-opens in an interactive session).
  As you work, the upper pane fills with the exact `xschem …` command each action maps to —
  place a wire, move a device, flip, trim, descend, click-select, and now **double-click to grow
  a connected selection** all appear as they happen. Before this atom, the double-click grew the
  selection *silently*; now it writes `xschem select_grow_connected x y` you can watch land.
- **The log is a script.** Those lines are executable. Copy one into the CIW entry to repeat the
  action; `source` the whole `Xschem.log` into a fresh session to replay a sequence. This turns
  "how do I automate this?" into "do it once, read the line it logged." The log doubles as a
  **discoverability tool for the scriptable API** — you learn the command names by performing the
  gestures.
- **Bug reports get a reproducer for free.** The tail of the log is the precise command sequence
  that led to the current state — paste it into an issue instead of describing clicks in prose.

### What a user should *not* yet expect (honest scope)

Coverage is deliberately partial and still climbing, so the log is a **growing transcript, not yet
a complete macro recorder**. As of this HEAD, a handful of common actions still do not appear or
do not replay faithfully — notably **Ctrl-X (cut) and the Delete key**, **Ctrl-E return** on the
keyboard, **Library Manager** create/rename/delete/git operations, and **property-dialog** commits
(logged as a non-replayable `# marker`, not an executable command). Selecting a single object *is*
now logged (`xschem select_at`), which updates the older **[Q24]** answer — descend-to-schematic and
click-select have since moved from "silent" to "logged"; go_back and a few keyboard paths remain the
open cases. Treat the log today as "most standard edit/selection gestures, faithfully, with a known
shrinking list of gaps," and check the coverage audit for the current edge.

### Why this is the shape of the value

Each fix is one C core taught to log itself, which means the action is captured **from every path
that reaches it** — menu, toolbar, keyboard, gesture, script — not just the one the developer
remembered. So the practical user-visible effect of the ongoing work is monotonic: the CIW keeps
getting more trustworthy as a record, gesture by gesture, without changing how you draw. The
double-click atom is the first of several (`delete`, `go_back`, `descend_symbol` are queued next);
each one you will notice simply as "that thing I do now shows up in the log, and I can replay it."

---

## Q28. What are XSCHEM's current move/stretch/rotate keys versus Cadence Virtuoso, and with `cadence_compat=1` loaded, what still doesn't match Cadence?

- **Asked:** 2026-07-09
- **Project state:** branch `fluid-editing` @ `4cc95a99` (fluid-editing default ON; issues 0091–0097 landed).

**Two variables, often confused.** Wire behavior on a move is governed by two independent
Tcl vars:

- `fluid_editing` (default **1**, `xschem.tcl:14715`) — the incremental rip-up/reroute
  *engine*. **On its own it reroutes nothing.** It only runs once `xctx->stretch_select` is
  armed. `stretch_select` is set exclusively inside `select_attached_nets()`
  (`select.c:1589`), and whether that runs at move START is gated on
  `enable_stretch`/Ctrl/`cadence_compat` — **never on `fluid_editing`** (`move.c:5162`,
  `5228`, `5740`).
- `enable_stretch` (default **0**, `xschem.tcl:14673`) — global "grab attached nets on move"
  toggle. Key `y` flips it (`edit.toggle_stretch`, `keybindings.csv:33`).

### Default config (`cadence_compat=0`) — inverted vs Cadence

- **Keyboard** (`m` is hard-coded in C at `callback.c:4715`, *not* in `keybindings.csv`, so it
  can't be remapped there): plain `m` = **disconnected** move (because `enable_stretch=0`);
  **Ctrl+`m`** = stretch/connected (Ctrl inverts `enable_stretch`, `callback.c:6096`);
  `Shift+m`/`M` = kissing-connect (add wires to moved pins), *not* a plain move; Alt+`m` =
  kissing.
- **Drag**: plain LMB-drag = disconnected (`stretch = 0 ^ 0 = 0`); **Ctrl+LMB-drag** =
  connected/reroute; Shift+LMB-drag = copy.
- This is **backwards from Cadence**, where plain drag = stretch and Ctrl+drag = detach.

### `cadence_compat=1` (loaded via `cadence_style_rc`)

`cadence_style_rc` sets `cadence_compat 1` + `fluid_editing 1` + `en_pin_select 1` +
snap/crosshair/orthogonal, and *leaves `enable_stretch` at 0* (its `set enable_stretch 1` is
commented out). The `cadence_compat` flag rewires the Button1 drag branch
(`callback.c:6069-6090`) to the true Virtuoso three-way, independent of `enable_stretch`:

| Gesture | Effect |
|---|---|
| plain LMB-drag | attached move — `connect_by_kissing=2` + `select_attached_nets()` → wires follow/reroute |
| **Ctrl**+LMB-drag | **detached** move — wires left behind |
| Shift+LMB-drag | copy |

It also force-sets `autotrim_wires=1` (`xschem.tcl:15153`), collapses a multi-select to the
clicked item on a no-drag release (`callback.c:6263`), and remaps several keys (`Ctrl+r` →
run simulation, plain `s` → snapped wire, etc.).

### Cadence Virtuoso *schematic* reference (for the diff)

Note the schematic/layout trap: in the **schematic** editor `m` = **Stretch** (keeps wires
attached + reroutes), `Shift+m` = **Move** (rigid, no reroute) — opposite of the layout
editor. Rotate `r` (90° **CCW**); mirror `Shift+r` (L↔R) / `Ctrl+r` (U↕D). Plain drag =
move-with-wires, Ctrl+drag = detach, Shift+drag = copy. Commands are modal/sticky with a
reference point, `F3` opens a live options form (reroute on/off, gravity), and while an
object floats you can press the rotate/mirror key and **the wires stay connected and reroute
live**. (Sources: VT MICS bindkeys tutorial; AnalogHub/miscircuitos hotkey lists; Cadence
forum 38605.)

### Gaps that remain with `cadence_compat=1`

What already matches: the 3-way LMB drag model (plain/Ctrl/Shift), copy-drops-disconnected,
end-of-move cleanup (`maintain_wire_segments` + orphan/loop/reversal cleanup,
`move.c:5778-5816`), single wire-endpoint tip-grab stretch (`callback.c:6024`/`6062`), and
snap/orthogonal defaults. The gaps:

1. **No connected rotate/flip (headline gap).** Cadence keeps a rotated/mirrored component
   wired and reroutes live. In XSCHEM, pressing R/F *mid-stretch* sets `move_rot`/`move_flip`
   ≠ 0, which gates **off** every fluid-reroute stage (`move.c:1167`, `5349`, `5740`, `5790`)
   — the wires still rubber-band-translate but the intelligent reroute dies for the rest of
   the gesture. A *standalone* rotate/flip of a placed wired instance (`callback.c:5003-5011`)
   grabs no attached nets → wires detach/dangle. There is no connected rotate/flip anywhere.
2. **Keyboard verbs inverted — `cadence_compat` does not remap `m`/`M`** (the `m`/`M`
   handlers contain no `cadence_compat` reference). Cadence `m`=stretch, `Shift+m`=move;
   XSCHEM plain `m`=disconnected, connected=**Ctrl+`m`**, and `Shift+m`=kissing (not a rigid
   move). The correct mouse model is undone by wrong keyboard verbs.
   **ADDRESSED 2026-07-09** (uncommitted): with `cadence_compat=1`, `m` is now STRETCH
   (connected, verb-noun + noun-verb) and `Shift+M` is a rigid disconnected MOVE, matching
   Virtuoso. See `doc/claude/specs/cadence_stretch_move_keys.md`. Gaps #1 (connected
   rotate/flip) and #3–#6 remain.
3. **Rotate/mirror keys + direction differ.** Cadence `r` (CCW) / `Shift+r` / `Ctrl+r`;
   XSCHEM `Shift+R` (**CW**) / `Shift+F` (L↔R) / `Shift+V` (U↕D).
4. **`Ctrl+r` collision.** Cadence `Ctrl+r` = mirror vertical; XSCHEM cadence mode rebinds it
   to **run simulation** (`callback.c:4969`).
5. **No `F3` mid-command options form** — reroute on/off, gravity, and route style are not
   user-tunable mid-gesture.
6. **(unverified/softer)** numeric coordinate/delta entry during a move and `Enter`=repeat-
   last / sticky modal repeat — present in Virtuoso, not found on the XSCHEM move path.

Bottom line: `cadence_compat=1` gives correct **mouse** semantics but wrong **keyboard**
semantics, and **no connected rotate/flip** — gap #1 is the real feature hole; #2–#4 are
keybinding/remap fixes.

---

## Q27. When I drag a net-label that taps the *middle* of a wire, why did the whole wire jog into a U-detour instead of leaving the wire in place and dropping a single stub?

- **Asked:** 2026-07-05
- **Project state:** branch `fluid-editing` @ `670ad255` (wire-segment-splitting W0–W6 landed).

**Symptom.** Fixture `SANDBOX/test_wire_splits/`: wire `N -100 -60 110 -60`, a `lab_wire`
net-label tapping it mid-span at `(-80,-60)`, a resistor tap at `0`. Grab the label and drag
it up. Desired (`sch_desired`): the horizontal run stays put, one clean vertical stub joins
the label's new position back to the tap. Actual (`sch_after`): the left half of the run got
rubber-banded into a 4-segment U-detour.

**Root cause — a two-feature interaction.** The **wire-segment-splitting** feature (W1)
breaks the wire at every attachment point into abutting **collinear segments**, so the label
tap at `(-80,-60)` — which used to be *mid-span* on one wire — becomes a shared **endpoint**
of two segments (`-100→-80` and `-80→0`). The **wire-follow-on-move** machinery then grabs
those segments through *two* paths:

1. `select_attached_nets()` (select.c) grabs wires by **endpoint coincidence** with the
   moving pin → it grabs *both* through-segments.
2. Even after (1) is suppressed, `connect_by_kissing()` drops a stub at the tap and
   `compute_wire_slide()` (move.c) **promotes** that stub — its far end (the tap) has
   coincident neighbours, so it looks like a slidable *corner* — and drags the run.

Before the split, the tap was mid-span (not an endpoint) so `select_attached_nets` never
fired and `connect_by_kissing` alone dropped one clean stub. **The split defeated the
correct tap-move semantics.** (Diagnostic lever: with `orthogonal_wiring=0`, kissing already
produced the desired result, which isolated `compute_wire_slide` as the second culprit.)

**Fix (both gated inside the stretch path only).** Two predicates that recognise a *straight
run passing through a point* (two wire endpoints there that are collinear **and**
opposite-direction: `cross==0 && dot<0`, exact because split coords are grid-aligned):

- `select.c wire_through_tap_arm()` — in `select_attached_nets`, **skip** grabbing a wire
  that is one arm of a through-run at the moving pin. Gated on `connect_by_kissing` being
  armed, so a stub always *replaces* the skipped grab (otherwise a stretch-without-kissing
  move would leave the tap disconnected); the arming was reordered before
  `select_attached_nets` at the move/copy/drag sites.
- `move.c point_is_collinear_pass()` — in `compute_wire_slide`, **jog instead of slide**
  when a wire's far end is a straight pass-through of *stationary* wires (so the kiss stub at
  a tap stays a single clean stub, never dragging the run).

A perpendicular L-arm or a lone wire-end has no collinear-opposite partner, so it still
follows normally. Regression coverage: `tests/headless/test_wire_split.tcl` W7/W7b/W7c
(run-intact + single stub; stretch-without-kissing stays connected; 4-way cross stays
connected). See `doc/claude/specs/wire_segment_splitting.md`.

---

## Q26. When I rubber-band a selection box, why does a partially-crossed *line* (or pin/wire endpoint) get grabbed but a partially-crossed *instance* does not — and is `enable_stretch` the reason?

- **Asked:** 2026-07-04
- **Project state:** branch `fluid-editing` @ `8f7e621b`.

**Short version:** two *different* features are in play, and neither is "partial overlap
selects the whole object" the way it first looks. **`enable_stretch`** grabs individual
**sub-parts** (endpoints / corners / vertices) of *decomposable* objects as stretch
handles — it does **nothing** to an instance, which is atomic. The behavior that selects a
**whole** object on partial overlap is a *separate* variable, **`select_touch`** (an
AutoCAD-style crossing-window), and it is gated on the **drag direction**, not on
`enable_stretch`.

**The area-select funnel** is `select_inside()` (`select.c:1524`). Per object type:

| Object | Selected by area when… | Extra when `stretch` on |
|---|---|---|
| instance | **fully enclosed** (`RECT_INSIDE`) only | *nothing* — the partial branch is `#if 0` (select.c:1601) |
| wire / line | both endpoints enclosed | one endpoint inside → that end grabbed (`SELECTED1/2`) |
| rectangle | all 4 corners enclosed | a corner inside → that corner grabbed (`SELECTED1..4`) |
| arc | bbox enclosed | center/endpoint inside → grabbed (`SELECTED1/2/3`) |
| polygon | all vertices enclosed | a vertex inside → that vertex grabbed |

So an instance is **all-or-nothing**: `enable_stretch` cannot make it partial-selectable
because it has no grabbable sub-points. A line looked "partially selected" only because its
*endpoint* (a sub-part) fell in the box while `stretch` was on.

**Window vs crossing is drag direction.** `select_rect()` (`actions.c:4956`) dispatches on
`xctx->nl_dir`, set at press time from the drag direction
(`callback.c:3986`: `mx >= mx_save ? nl_dir=0 : nl_dir=1`):
- **left → right** (`nl_dir=0`) → `select_inside()` — **window**, full enclosure.
- **right → left** (`nl_dir=1`) *and* `select_touch=1` → `select_touch()` — **crossing**,
  partial overlap selects **whole** objects, instances included.

`select_touch` defaults **on** (`xschem.tcl:14669`); `enable_stretch` defaults **off**
(`xschem.tcl:14659`). So: to grab a partially-crossed *instance*, drag **right-to-left**
(that is `select_touch`, not `enable_stretch`). `enable_stretch` is only about grabbing
endpoints/corners for a subsequent stretch-move, and (non-cadence) about instance-move
net-follow. See the fluid-editing spec `doc/claude/specs/fluid_editing.md`, which builds on
this to give first-click tip/edge grab.

---

## Q25. Which `xschem` Tcl commands exist in this fork but not in upstream XSCHEM — and where is the list?

- **Asked:** 2026-07-04
- **Project state:** branch `fluid-editing` @ `6effc201`.

**Short version:** there is a maintained reference doc — **[`doc/new_tcl_commands.md`](../new_tcl_commands.md)**
(at the `doc/` root, not under `doc/claude/`, because it is useful to any user, not just
the internals work). It inventories every `xschem` subcommand added on this branch that was
not present at the upstream fork point.

**At the time of writing:** 220 subcommands upstream → 295 here — **75 new, 0 removed**,
grouped by feature (stable object handles & the `object`/`objects` query API; replayable
interaction `select_at`/`hover`; action logging & input `bind`ings; net-highlight styles /
scope / cross-window sync; the OpenAccess Library/Cell/View manager; pins & wire-stubs;
windows/tabs; backup; property forms; view & wiring toggles).

**How the list is derived (and how to refresh it).** It is the set difference of the
`xschem` subcommands in `src/scheduler.c` between this branch and the fork point
(`f276d0cf`), using the same `grep 'strcmp(argv[1], "…")'` extraction the build uses for
`src/xschem_subcommands.txt`. The doc's final section has the exact regenerate command (and
note: diffing against the *latest* upstream `origin/master` instead of the fork point may
show a few as also-present-upstream if added independently there). **Scope:** top-level
subcommands only — new `xschem get`/`set` sub-targets, object selectors (`@id`, `#index`),
and standalone Tcl procs in `*.tcl` files also grew and are not in that count.

---

## Q24. Why are descend/return (Ctrl-E / Ctrl-X), the E-key descend-options form, and the act of selecting an instance NOT logged to the CIW log pane and the log file, when other actions are?

- **Asked:** 2026-07-03
- **Project state:** branch `fluid-editing` @ `9b854d54`. Action-logging + CIW landed
  (spec `doc/claude/specs/action_logging.md`, checklist `action_logging_checklist.md`);
  hi_descend dialog landed (`doc/claude/specs/hi_descend.md`).

**Short version:** two independent reasons. **(A)** those keys are served by the *legacy
inline key switch* in `callback.c`, which bypasses the only paths that log; and **(B)**
descend-to-schematic and click-select are *non-replayable by design* (the object-reference
gap, issue 0005), so even where a wrapper runs they get at most a `#` marker.

**The logging funnel.** Everything that reaches the file + the CIW pane goes through one C
function, `log_action()` (`util.c:394` — it writes the file line AND mirrors to the pane via
`ciw_echo`). Exactly three callers feed it:
- `dispatch_input_action()` (`callback.c:3454`/`3471`) — the binding-table path; runs the
  action's canonical command then logs it (unless `nolog`, or the core already self-logged).
- `menu_action_logged` (`action_registry.tcl:190`) — menu picks.
- self-log-at-core — specific scheduler commands calling `log_action()` themselves
  (`wire`, `cut`, `copy`, `delete`, `move_objects`, place…).

**Reason A — the keys miss all three.** The default `E`/`Ctrl+E`/`I` descend keys are NOT in
`keybindings.csv`, so `dispatch_input_action()` finds no binding, returns 0, and the event
falls through to the hard-coded switch in `callback.c`, which calls the C functions **directly**:
`descend_schematic()` (`callback.c:4330`), `go_back()` (`4334`, `5425`), `descend_symbol()`
(`4450`). And the underlying scheduler commands `xschem descend` / `go_back` / `descend_symbol`
do **not** self-log at the core (`scheduler.c:1288`/`3014`/`1310` — no `log_action`). So nothing
records them. The **E-key form** is the same story: `E` is a raw Tk `bind … {hi_descend; break}`
(`xschem.tcl:5535`/`5543`) opening the `hi_descend` dialog; the proc does not `log_action`, and a
dialog is not a replayable command anyway — then it descends inline. Neither launch nor result
logs.

**Reason B — descend-to-schematic and click-select are non-replayable by design.** A descend
depends on *which instance* is selected; a click-select depends on *which object* is under the
cursor. The v1 log has no stable object handle to reconstruct that on replay. The spec accepts
the gap: `action_logging.md` principle 4 ("Object-reference gap accepted for v1: click-select
cannot be faithfully [replayed]"); checklist row 17 (click-select "still silent"), row 51
(replayable `xschem select_at x y` **deferred**), row 53 (full causal replay of
selections+descend/go_back **deferred**). So even the right-click context-menu pick for
descend-to-schematic logs only `# … not replayable: needs object reference, issue 0005`
(`callback.c:2538`), and `select.c` has no `log_action` at all.

**Per item:**

| Action | Logs? | Why |
|---|---|---|
| Select instance (click) | no | Reason B — non-replayable by design, deliberately silent |
| `E` → descend-options form | no | Reason A — raw Tk bind to `hi_descend`; dialog, no `log_action` |
| Descend to schematic (E/X) | no | Reason A (inline path) **+** Reason B (object-ref gap) |
| Return / `go_back` (Ctrl-E, Ctrl-X) | no | Reason A only — `go_back` **is** replayable, just misses the log |
| `descend_symbol` (I) | no | Reason A only — also replayable |

**Proof it's the path, not policy (for go_back/descend_symbol):** fire the same actions from the
**Edit menu** (Push schematic / Pop) and they DO log — `menu_action_logged` records
`xschem descend` / `xschem go_back`. Right-click → Pop / Descend-into-symbol logs too
(context table, `callback.c:2539-2540`).

**Fixable subset.** `go_back` and `descend_symbol` are replayable and miss logging only from
Reason A — fix = self-log at the core (add `log_action("xschem go_back")` in the scheduler block,
as `cut`/`delete` do), or bind the keys through `keybindings.csv` to `edit.pop`/`edit.push_symbol`
so `dispatch_input_action()` logs them. Descend-to-schematic, the E-form, and click-select need
Reason B solved first (stable object handles / the deferred `xschem select_at x y`, rows 51/53)
before they can be *replayable*; until then the most they can get is a `#` marker.

---

## Q23. From Tcl in the CIW, can I name a *hierarchical* net (`x1.x2.x3.net`) plus a highlight style (a `net_hilight_style` row index, or an F5-style literal styledef) and have that possibly-buried net highlighted — with every ancestor along the path cued in the most-recent style, Cadence-style?

- **Asked:** 2026-07-02
- **Project state:** branch `fluid-editing` @ `5d4b7e7f`. Net-hilight-styles feature complete
  (style table + `-style N` + `net_hilight_apply` + blink/marching-ants + the `.nhse` editor);
  buried-net cue feature landed (`compute_buried_hilights`). See
  `doc/claude/specs/net_hilight_styles.md` and `doc/claude/specs/buried_net_hilight.md`.

**Short version:** **partial.** Applying a style *by row index* or *by literal styledef* works, and
highlighting a *buried* net with ancestor cues works — but the two do **not** yet compose in a
single call. There is no `hilight <hier-net> -style N` today.

**How styles get applied (all Tcl-drivable, all resolve the net at the *current* level only).**
- By **row index:** `xschem hilight_netname -style N <net>` — sets `hilight_color=N` for this one
  apply, does **not** advance the style cursor (`scheduler.c:3324`).
- By **literal styledef** (the F5-key kind — an 8-col row `{index color width dash angle blink_ms
  anim rate}`): `net_hilight_apply {styledef} ?net…?` (`xschem.tcl:642`) installs the literal row
  (dedups by content) then loops `hilight_netname -style $idx` over the named nets.
- The GUI keys `9`/`8`/`0` (highlight / remove / clear-all) and the `.nhse` style editor ride the
  same core. **Every** path funnels through `hilight_netname()`, which looks the name up in the
  **current** hierarchy level's node hash (`bus_node_hash_lookup` at `currsch`) and stamps the new
  `hilight_table` entry with `sch_path[currsch]` — so the *level you are viewing* decides both
  what resolves and how deep the entry is recorded.

**The hierarchical part.** `hilight_netname` does **not** parse a dotted path: feed
`x1.x2.x3.net` at the top and it is not a top-level net name → lookup fails → returns `0`, nothing
highlights. The working hierarchical route is **`probe_net {fullnet}`** (`xschem.tcl:3778`): it
calls `descend_hierarchy` (walks the dots, descending `x1`→`x2`→`x3`), then `hilight_netname net`
at the leaf level. Because it is now descended, the entry is stamped with the deep path
`.x1.x2.x3.`, which is exactly what drives the buried cue. **Gap:** `probe_net` takes **no**
`-style` — it uses the current style cursor, so "hierarchical net *and* an explicit style" is not
one call. Workarounds: script the pieces yourself
(`descend_hierarchy x1.x2.x3.net 0; xschem hilight_netname -style N net; <ascend>`), or the raw
debug primitive `xschem test 2 <path> <net> <col>` → `hier_hilight_hash_lookup` inserts a
deep-path entry *without* descending — but that is a test hook whose `col` is a raw (negative)
color index on the sim-logic path, **not** a style-table row.

**How robust is the buried cue vs. the Cadence model?** `compute_buried_hilights`
(`hilight.c:1830`, run inside `propagate_hilights` on every highlight change / descend / ascend)
matches the model, with one structural caveat:

- **Per-level, not simultaneous.** A net buried in `x3` flags `x1`'s bbox when you view the top,
  `x2`'s when descended into `x1`, `x3`'s when in `x2` — a recursive prefix-match against the
  current path alone (`hilight.c:1826-1829`). You cannot see `x3`'s rectangle *at the top*: `x3`'s
  bbox does not exist there. Each ancestor is cued at **its own** level.
- **Most-recent style wins:** yes. A monotonic `seq` is stamped per apply and carried across
  descend; the cue takes the most-recently-applied buried net's style (`e->seq >= bseq[k]`,
  `hilight.c:1860`) — so the last highlight action's style is what ancestors show.
- **Rectangle in that exact style:** yes — the four bbox edges draw through `draw_hilight_wire`,
  so color/width/dash **and** blink/marching apply.
- **Other caveats:** `probe_net` leaves you *descended* on success (no auto-ascend), so you must
  ascend to *see* the ancestor cues; an instance that exposes the net at a **pin** shows the pin
  color and gets **no** cue (`buried_inst_pin_hilighted`, `hilight.c:1858`); vector instances are
  matched by base name before `[` (not per-slice); only `unhilight_all` (key `0`) clears the cue
  from above.

**Recommendation / how to fully match Cadence.** To get "name a hierarchical net + pick a style +
have the ancestors cued in that style" in one shot, add a `-style N` passthrough to `probe_net`
(thread it into the wrapped `hilight_netname` call) — the buried-cue machinery already stores and
renders the style, so nothing downstream needs to change.

## Q22. I work on ~10 projects that each need a *different* library setup. How do I set `XSCHEM_LIBRARY_DEFS` (and the library path) on a per-project basis?

- **Asked:** 2026-06-30
- **Project state:** branch `cadence-pin-name-text` @ `8e70fb1b` (follow-up to Q21 and the
  library docs). Full write-up: `doc/library_defs.md` §8.

**Key fact:** `XSCHEM_LIBRARY_DEFS` and `XSCHEM_LIBRARY_PATH` are **Tcl variables set inside an
`xschemrc`**, *not* OS environment variables xschem reads on its own (nothing bridges
`$env(XSCHEM_LIBRARY_DEFS)` → the Tcl global by default — see option C). And xschem selects an
`xschemrc` **per project**. At startup it sources, in order: any `--preinit '<tcl>'` → the
**system** `xschemrc` (always) → then **exactly one** of `--rcfile <file>` (if given) /
`./xschemrc` in the **launch directory** (`getcwd()`, `xinit.c:3059-3072`) / `~/.xschem/xschemrc`.
The system rc runs first, so a project rc *layers on top*.

So there is no single global to keep editing — give each project its own rc. Three styles:

- **A — a directory per project with its own `./xschemrc` (idiomatic).** Put
  `set XSCHEM_LIBRARY_DEFS /path/proj/library.defs` (or build `XSCHEM_LIBRARY_PATH`) in
  `~/proj/chipA/xschemrc`; `cd ~/proj/chipA && xschem` picks it up. Ten dirs → ten setups, no
  flags.
- **B — `--rcfile <proj>/xschemrc`** — explicit, cwd-independent; ideal for a per-project
  launcher or a `xschem-proj <name>` wrapper. Highest precedence over the cwd/personal rc.
- **C — environment-driven (direnv / modules).** A bare `export XSCHEM_LIBRARY_DEFS=…` does
  **nothing** by itself (xschem reads the Tcl var). Add a one-line bridge once to the personal
  `~/.xschem/xschemrc` —
  `if {[info exists env(XSCHEM_LIBRARY_DEFS)]} { set XSCHEM_LIBRARY_DEFS $env(XSCHEM_LIBRARY_DEFS) }`
  — then a per-project `.envrc` (`export XSCHEM_LIBRARY_DEFS=…`) switches libraries on `cd`.

Notes: `XSCHEM_LIBRARY_DEFS` is a `:`-separated list (mix a shared + a project defs file);
`--preinit` runs *before* the rc chain so those can override it (prefer `--rcfile`); and since
`xschemrc` is Tcl, one shared rc could branch on `$env(PROJECT)`/cwd — but a per-dir rc (A) or
`--rcfile` (B) is cleaner. Recommendation: **A** as the baseline, **C** if you already use
direnv/modules.

## Q21. I migrated my old-style libraries (pins whose name text is *not* owned by the pin) into new libraries with the pin-name migration tool. How do I make the Library Manager load the *migrated* libraries when xschem starts?

- **Asked:** 2026-06-30
- **Project state:** branch `cadence-pin-name-text` @ `6b8e6f93`. Pin-owned-name-text P0–P8
  done; migration tool `tools/migrate/migrate_pin_names.py` shipped; user-facing docs
  `doc/pin_name_migration.md` (the tool) and `doc/library_defs.md` (library registration)
  written. Example run: `xschem_libraries_oa` → `xschem_libs_newsym` (342 `.sym`, 239 migrated,
  0 errors), verified all load in xschem + netlist byte-identical.

**Short version:** it is *only* a startup-path question, because the migration is a drop-in.
The migrated tree keeps the same Library/Cell/View names, the same pin `name=`/`dir=`, and the
same connectivity — only display tokens (`show_pinname`, `name_*`) changed and adopted `T`
labels were folded in, so **netlists are identical**. The tool even copied the original tree's
`library.defs` (same `DEFINE` lines). So making xschem "load the correct libraries" means
pointing its startup search at the migrated tree instead of the old one — nothing needs
re-registering by hand.

xschem's startup library set comes from your `xschemrc`: whichever `library.defs` it loads —
explicitly via `XSCHEM_LIBRARY_DEFS`, or **auto-discovered** on `XSCHEM_LIBRARY_PATH` — is what
the Library Manager shows. Two clean ways:

- **Swap the tree on the path (recommended):** in `xschemrc`, put the migrated tree on
  `XSCHEM_LIBRARY_PATH` and drop the old one —
  `append XSCHEM_LIBRARY_PATH :/path/xschem_libs_newsym` (and remove the
  `…/xschem_libraries_oa` line). The migrated tree carries its own `library.defs`, so xschem
  auto-discovers it and the same library names reappear, now with owned pin names.
- **Or point `XSCHEM_LIBRARY_DEFS` at the migrated defs file:**
  `export XSCHEM_LIBRARY_DEFS=/path/xschem_libs_newsym/library.defs` (explicit defs take
  precedence over auto-discovered ones).

**The one trap:** do *not* leave *both* trees on the path with the *same* library names — two
`DEFINE devices …` are deduped by name and precedence/search-order decides the winner, so you
may silently get the old, un-migrated cells. Remove the old tree, or rename its libraries.

**Simplest of all:** because the migration is display-only, netlist-invariant, and idempotent,
you can migrate the *original* tree **in place** (its `.bak`/git is the backup) and skip the
two-tree problem entirely — every `library.defs` entry and schematic reference stays as-is and
each cell just gains owned pin names. Existing schematics never need editing: `C {devices/nmos4}`
resolves through whichever `devices` is registered, so once the migrated one is on the path they
pick up the owned-name symbols automatically.

**Verify at startup:** Tools ▸ Library Manager → pick a migrated cell → **Symbol ▸ Pin names ▸
Show all pin names** shows its names; `xschem get_inst_lcv` on a placed instance reports the
Library/Cell/View it resolved from. Full step-by-step: `doc/library_defs.md` §7.

## Q20. What would it take to animate net highlights (blink + marching ants) in *multiple* open windows at once, not just the front one?

- **Asked:** 2026-06-25
- **Project state:** branch `fluid-editing` @ `c2162eeb`. Net-highlight-styles: Pass 1 + 1.5 +
  2a (blink) + 2b (marching ants, phases A–E) all complete & committed; the animation tick
  animates only the **front** window by design. Plan for this item:
  `doc/claude/suggestions/plan_net_hilight_multiwindow_anim.md`.

> **UPDATE — DONE (2026-06-25, `fluid-editing`).** Implemented as planned, phases A–E. **Now
> every *visible* detached window animates its net highlights (blink + marching) simultaneously;**
> background **tabs** stay front-only (shared canvas, by design). It was exactly the "lift the
> global-front-`xctx` assumption out of four entry points behind one audited context-borrow"
> job described below. What shipped:
> - **`net_hilight_borrow_ctx()` / `net_hilight_restore_ctx()`** (`hilight.c`): the side-effect-free
>   borrow (repoint `xctx` at a window, no raise/focus/title) — A3 audit confirmed the draw path
>   is `xctx`-relative except the file-scope draw batch buffers, which stay safe as long as a
>   borrow wraps one complete, non-reentrant `draw()`.
> - **`xschem get net_hilight_animated <win>`** and **`xschem redraw_hilight_region <win>`** take an
>   optional window and evaluate/draw *that* window via the borrow.
> - **`net_hilight_anim_update()`** fans out to every open window (`net_hilight_anim_update_all`
>   exposes it for the kill-switch); the per-window Tcl tick gates on **`winfo viewable`** (stops
>   iconified windows and background tabs; a `<Visibility>` binding re-arms on restore).
> - **Serialization (E1):** no window animates a frame while the focused window is mid-gesture
>   (`net_hilight_ctx_gesturing()` on the pre-borrow context — a held `semaphore` from a passive
>   modal dialog does NOT freeze other windows). The global wall-clock keeps all windows in phase.
>   See `doc/claude/specs/net_hilight_styles.md` and `doc/claude/specs/multi_window_detach.md`.
>
> Commit chain on `fluid-editing` (each phase RED-first + a `/code-review high` gate): A `00ed9ebd`
> (+review `c85b4751`) → B `4115a27d` (+`fd12f072`) → C `87a36b86` (+`2b7cf900`) → D `4ab92062`
> (+`03597562`) → E `38bf4ea4` (+docs `0f66df43`, +review `ba14af94`). Deferred cleanups logged as
> issues `0030` (dash-period recompute), `0031` (per-window style-table staleness), `0032`
> (anim-update fan-out cost).

**Today it's front-window-only on purpose, but the groundwork is mostly there.** xschem already
keeps a **separate `Xschem_ctx` per window/tab** in the `save_xctx[]` array (`get_save_xctx()`,
`xinit.c:83`); the global `xctx` (`globals.c:236`) just points at the current/front one. Each
context owns its own `window`, `save_pixmap`, cairo surfaces/contexts, `gc[]`/`gc_hilight`,
zoom/pan, object arrays and hilight tables (`xschem.h:1058`+). The catch: **all drawing operates
on the global `xctx`** — to draw window N you must repoint `xctx` at `save_xctx[N]`.

The animation path bakes "front-only" into three spots:
- `net_hilight_anim_update()` (`hilight.c`) arms the Tcl tick only for `xctx->current_win_path`.
- `net_hilight_has_animation()` / `scan_animating_hilights()` / `draw_hilight_region()` all read
  the **global** `xctx`.
- `xschem redraw_hilight_region <win>` (`scheduler.c`) explicitly **returns 0 (stop)** when
  `win != xctx->current_win_path`, so a background window's tick cancels itself.

The one piece already multi-window-ready is the Tcl tick itself: `net_hilight_after` is an array
keyed by window path, so N concurrent self-rescheduling ticks already work.

**What it needs (see the plan doc for the atomic RED-first steps):**
1. A **side-effect-free "borrow context for a draw" primitive** — repoint `xctx` → `save_xctx[N]`,
   regional-redraw into N's pixmap+canvas, repoint back, with **no** focus/raise/title side
   effects (unlike the existing `switch_window()`, `xinit.c:1579`, which is heavyweight). *This is
   the only real risk* — drawing is almost all `xctx`-relative, but it needs an audit for hidden
   global draw state (`bbox()`, `set_clip_mask`, cairo globals).
2. Make the per-window query/frame evaluate window N via that borrow (`get net_hilight_animated
   <win>`, `redraw_hilight_region <win>`); drop the front-window bail.
3. `net_hilight_anim_update` arms **every** animating window (iterate `save_xctx[]`), not just the
   front.
4. Serialize the borrows + never borrow mid-gesture (globalize the `semaphore`/`HILIGHT_ANIM_BUSY`
   checks).
5. Animate only **visible** canvases → this is really a **detached-windows** feature; background
   **tabs share one canvas and aren't visible**, so they correctly stay static (gate on
   `winfo viewable`).
6. The wall-clock (`net_hilight_now_ms`) is already global, so all windows animate in sync — no work.

It is **not a new subsystem** (per-window contexts + per-window ticks already exist); the work is
lifting the "global front `xctx`" assumption out of those four entry points. It's the same
deferral the Pass-2a/2b reviews kept flagging, and a natural sub-item of the broader
**multi-window-detach** work (`doc/claude/specs/multi_window_detach.md`).

---

## Q19. Where are the net-highlight keys `9`/`8`/`0` defined, and how do I reassign them?

- **Asked:** 2026-06-24
- **Project state:** branch `fluid-editing` @ `0934579e`. Net-highlight-styles plan
  (`doc/claude/suggestions/plan_net_hilight_styles.md`): Pass 1 (Phases 1–4) + Pass 1.5 (tilted
  stripes) complete; only Pass 2 (animation) remains. Spec: `doc/claude/specs/net_hilight_styles.md`.

**They are three plain Tk bindings in `src/cadence_style_rc` (lines 81–83), each firing one
`xschem` subcommand:**

```tcl
bind .drw <Key-9> {xschem hilight_net_interactive;   break}   ;# highlight net(s)
bind .drw <Key-8> {xschem unhilight_net_interactive; break}   ;# remove a specific highlight
bind .drw <Key-0> {xschem unhilight_all;             break}   ;# remove ALL highlights
```

| Key | Command | Behavior |
|---|---|---|
| `9` | `xschem hilight_net_interactive` | noun-verb if a net/wire/label is selected (highlight it, advancing the style each press, selection kept); else verb-noun click-to-highlight mode, ESC to end |
| `8` | `xschem unhilight_net_interactive` | remove highlight on the selection, or click-to-remove mode |
| `0` | `xschem unhilight_all` | clear all net highlights |

The trailing **`break` is load-bearing**: it stops the digit from also reaching the C key
dispatcher, where bare `0` toggles pin logic level (`8`/`9` are no-ops there).

**Architectural note — these are NOT in the data-driven action registry.** Unlike the
snap/grid actions of Q17/Q18 (which are registered `ActionDef`s bound via `xschem bind key
<keysym> …`), `9`/`8`/`0` are direct **Tk `bind .drw`** lines (the "Tier A" recipe of Q17).
So `xschem bind` / `xschem bindings dump` / `xschem unbind` neither list nor manage them —
you reassign them by editing the Tk binding, not the registry. (The three *commands* are
real `xschem` subcommands in `scheduler.c`; only the key→command wiring lives in the rc.)

**To reassign — edit the Tk bind in `cadence_style_rc`, your `~/.xschem/xschemrc`, or a
`--script` file:**

1. **Free the old key** (optional): delete or comment out the `bind .drw <Key-9> …` line, or
   re-point it. (To make the old digit do nothing at all, leave a `bind .drw <Key-9> {break}`.)
2. **Bind the new key** to the same command, keeping `break`:
   ```tcl
   # e.g. move "highlight net" from 9 to F5, and "clear all" from 0 to Shift-F5
   bind .drw <Key-F5>       {xschem hilight_net_interactive; break}
   bind .drw <Shift-Key-F5> {xschem unhilight_all;           break}
   ```
3. Re-source the rc (or restart). New/detached windows inherit it automatically —
   `clone_canvas_bindings` (`xschem.tcl:10932`, issue 0020) copies `.drw` bindings to each
   new canvas.

**Gotchas.**
- Bind by the **keysym the chord actually emits**: Shift changes it (on a US layout `Shift-9`
  is `parenleft`, not `9`), so `bind .drw <Key-parenleft> …`, not `<Shift-Key-9>`. Run `xev`
  (or `wish`'s `bind . <Key> {puts %K}`) to read a key's keysym.
- The command is the stable part — you can wire `hilight_net_interactive` to **any** key,
  or even a mouse button (`bind .drw <Button-2> {xschem hilight_net_interactive; break}`) or a
  menu entry; only the trigger changes.
- These bindings live in `cadence_style_rc`, so they exist only when that rc is sourced. To
  have them everywhere, move the three lines into your `~/.xschem/xschemrc`.

**If you instead want them in the remappable registry** (so they show in `bindings dump` and
take CSV rows), that's the Q17 **Tier B** path: register `ActionDef`s wrapping the three
commands in `callback.c`, then `xschem bind key 57 0 canvas net.hilight` (etc.). That needs a
recompile and is only worth it if you want registry-managed remapping; for a personal key
swap, the Tk `bind` edit above is the one-line, no-recompile answer.

---

## Q18. Some keyboard shortcuts stopped working — `g`/`G` (snap), `Ctrl-g`, `Alt-g`, `%` (grid). Where did they go, and how do I get them back?

- **Asked:** 2026-06-23
- **Project state:** branch `fluid-editing`, plan
  `doc/claude/suggestions/plan_keybind_snap_grid_actions.md` Phases 0–2 landed (snap defaults
  removed, the five actions registered, `cadence_style_rc` rebind recipes added);
  Phase 3 (delete the now-dead `case 'g'`/`case '%'`) still pending. Spec:
  `doc/claude/specs/keybind_snap_grid_actions.md`. Background: Q17.

**They didn't disappear — they were turned into *user-bindable actions* that now ship
UNBOUND, so you choose the keys.** The snap / grid / net-highlight operations used to be
hard-wired to specific keys in C. They are now entries in the action registry with **no
built-in default chord**, so every key mapping is yours to set (the whole point: map keys
to functions from Tcl / a loadable script, nothing soldered in C). The *functions* are
unchanged and still on the menus (Options / View).

**Where to get them back: the binding block in `src/cadence_style_rc`** (the
`# --- snap / grid / highlight key actions ---` block, ~lines 128–146). Uncomment the
`xschem bind` line for the shortcut you want:

| Old key | Did | Action id | Recipe in cadence_style_rc |
|---|---|---|---|
| `g` | halve snap | `view.snap_half` | line ~140 (commented) |
| `Shift-g` (`G`) | double snap | `view.snap_double` | line ~141 (commented) |
| `Alt-g` | highlight net → waveform viewer | `hilight.send_to_waveform` | line ~142 (commented) |
| `Ctrl-g` | set snap value (dialog) | `view.set_snap_value` | line ~143 (commented; old `Ctrl-g` is now grid) |
| `%` | toggle grid | `view.toggle_draw_grid` | line ~146 (commented) |

**`CTRL-G` is the one that ships active** — `cadence_style_rc` line ~137 binds it to
`view.toggle_draw_grid`, so under the cadence config **Ctrl-G toggles grid visibility**.

**The general way** (works in any rc / `--script` / the CIW):
`xschem bind key <keysym> <mods> canvas <action>` — keysyms `g`=103, `G`=71, `%`=37,
`s`=115 (run `xev` for others), mods `0|ctrl|alt|shift|super` joined by `+`. List what's
live with `xschem bindings dump`; remove one with `xschem unbind`. Gotcha: Shift changes
the produced keysym (Shift-g → `G`/71), so bind the chord by the keysym it actually emits.
See Q17 for the binding-table internals and `doc/claude/specs/keybind_snap_grid_actions.md` for the
full design.

---

## Q17. What is CTRL-G bound to currently, and what would it take to use it to toggle grid display ON/OFF?

- **Asked:** 2026-06-23
- **Project state:** branch `fluid-editing` @ `2919e381` (just after the 8
  code-review fixes, issues 0019–0026). The relevant substrate is the
  action-registry binding table (`feature/action-registry`): data-driven
  `ActionDef` table, `xschem bind/unbind/bindings`, context-aware dispatch —
  the migration from hardcoded C `case` keys to the table is **partial**.

> **Update (2026-06-23, IMPLEMENTED).** This was built — but the design landed *cleaner*
> than the "Tier B default binding" recommendation below: there is **NO built-in default**.
> The five ops are registered actions (`view.snap_half`, `view.snap_double`,
> `view.set_snap_value`, `hilight.send_to_waveform`, `view.toggle_draw_grid`) that ship
> **UNBOUND**; the `g`/`G` snap defaults were removed and the hardcoded `case 'g'`/`case '%'`
> deleted. Every chord is user-specified — `cadence_style_rc` carries the **active**
> `xschem bind key 103 ctrl canvas view.toggle_draw_grid` (so CTRL-G toggles grid under that
> config) plus commented recipes for the rest. See `doc/claude/specs/keybind_snap_grid_actions.md` and
> Q18 (how to rebind the shortcuts that "disappeared"). The Tier A/B/C analysis below is kept
> as the historical "what it would take" picture.

**CTRL-G currently *sets the snap value*** — it pops an `input_line` dialog
("Enter snap value…") and applies it via `xschem set cadsnap`. It is a
**hardcoded C branch** (`callback.c:3884`, `case 'g':` → `if(rstate==ControlMask)`),
**not** in the data-driven table. For context, the other `g` chords are:

| Chord | Does | Where |
|---|---|---|
| `g` | halve snap factor | `view.snap_half` (table; `keybindings.csv:32`, `act_snap_half` `callback.c:2602`) |
| `Shift-g` (`G`) | double snap factor | `view.snap_double` (table; `keybindings.csv:33`) |
| `Ctrl-g` | **set snap value (dialog)** | hardcoded `callback.c:3884` |
| `Alt-g` | highlight net → waveform viewer | hardcoded `callback.c:3890` |

**Grid toggling today** flips the Tcl var `draw_grid` and redraws. It is reachable
two ways, both hardcoded / not an action:
- the `%` key — `callback.c:4708` `case '%'`;
- Options menu **"Draw grid"** checkbutton (`xschem.tcl:11341`, `-variable draw_grid`,
  `-command {xschem redraw}`, accelerator `%`).

There is **no `view.toggle_draw_grid` action** in the registry yet.

**Key precedence fact.** The binding table is consulted **first**: `handle_key_press`
calls `dispatch_input_action()` at `callback.c:3601` and `return`s early on a match —
so a table entry for Ctrl-g will *shadow* the hardcoded "set snap value" case
automatically (that numeric-snap function then loses its Ctrl-g access; plain `g`/`G`
snap still work). Actions can be **C-backed** (`d->fn`) or **Tcl-backed** (`d->tcl`,
`dispatch_input_action` `callback.c:2994`), which decides whether a change needs a
recompile.

**Three tiers to make Ctrl-G toggle the grid:**

**Tier A — rc one-liner, no recompile (fastest).** A more-specific Tk binding pre-empts
the generic `<KeyPress>`→C dispatch (same trick as the command palette's
`<Control-Shift-Key-P>`). Add to `cadence_style_rc` / xschemrc:
```tcl
bind .drw <Control-Key-g> {set draw_grid [expr {!$draw_grid}]; xschem redraw; break}
```
Propagates to new/detached windows automatically (issue 0020's `clone_canvas_bindings`
fix). Downsides: bypasses the action log and the keybindings table.

**Tier B — data-driven action, the "right" way (needs a rebuild).** Matches the
codebase's migration direction and gives action-log + CSV-remap for free:
1. In `callback.c`, lift the `case '%'` body into `toggle_draw_grid_cmd()` + an
   `act_toggle_draw_grid` wrapper, and register
   `{ "view.toggle_draw_grid", act_toggle_draw_grid, NULL, "Toggle grid display" }`
   in the `ActionDef` table (next to `view.toggle_draw_pixmap`, `callback.c:2694`).
2. Bind the chord — either a default in `init_input_bindings`
   (`set_input_binding(DEV_KEY, 'g', ControlMask, ACTX_CANVAS, "view.toggle_draw_grid");`,
   mirroring `callback.c:2848`) or a CSV row `key,103,ctrl,canvas,view.toggle_draw_grid`.
3. Decide where "set snap value" goes: it's auto-shadowed by the table-first dispatch,
   so either migrate it to its own action + chord, or accept dropping it.
4. (Optional cleanup) point `%` at the same action and delete the dead `case '%'`.

**Tier C — minimal C hack.** Change the `case 'g'` `ControlMask` branch body to toggle
the grid. Quick, but fights the migration and silently drops set-snap.

**Recommendation:** Tier B — ~25 lines, keeps the architecture consistent, and makes the
chord remappable from `keybindings.csv` / `xschem bind` without further code. Tier A is
the instant no-recompile fallback.

---

## Q16. After the wire-prop-preservation fix (`06b08e61`), what difference will a user actually notice?

- **Asked:** 2026-06-19
- **Project state:** branch `fluid-editing` @ `06b08e61` (fix), docs follow-up at
  `d47558f5`. Wire-editing-on-move plan complete through Phase 6; this commit fixes
  **TC12 / R19**, the last RED — the full `tests/headless/wireedit` map (TC0–TC17) is now
  green. Bug-class write-up: `doc/claude/code_analysis/prop_dropped_on_move_tutorial.md`.

**Short answer: stretch-moving a component no longer strips a connected wire's properties
— most visibly, a bus wire stays a bus instead of being silently demoted to a plain
thin wire.** On ordinary unlabeled wires there is **no visible change** (output is
byte-identical).

**Before vs after.** When you rubber-band-stretch a wire by dragging a component it's
connected to, and the drag triggers the colinear-slide path, the move used to re-create
the surviving wire segment with **empty properties** — wiping `bus=` and any other
attribute tokens. A 4-bit bus drawn thick would come back as a plain thin wire on a
different net. After the fix the survivor **inherits the original wire's `prop_ptr`**, so
the bus (and any property) is preserved.

| | drag-stretch a `{bus=4}` wire | result |
|---|---|---|
| before `06b08e61` | saved as | `N 0 70 0 130 {}` — bus lost, wire demoted |
| after `06b08e61` | saved as | `N 0 70 0 130 {bus=4}` — bus preserved |

**When it's visible (all three must hold):**
1. stretch / rubber-band is active (`enable_stretch`, e.g. `cadence_compat` mode);
2. the wire being stretched carries a **persistent attribute** (notably a bus); and
3. the move hits the colinear-slide re-create path (`place_moved_wire()`'s V-H/H-V branch).

Because it was **silent data loss**, users who hit it before likely never traced it to
the move — they'd just notice a bus had gone thin/plain later. This removes that surprise.

**What this is NOT.** It is unrelated to the Phase-6 **exit-stub** feature (`8ba5ddf7`),
which is behind `wire_exit_stub` (default **OFF**) — users notice that one only if they
enable it (Options → "Keep stub out of moved pins"). And the very latest commit
(`d47558f5`) is an internal tutorial doc with **zero** user-facing effect.

**Why the original test premise was wrong (worth knowing).** Phase 1 asserted a wire's
`lab=A[3:0]` token survives the move. It can't — a bare wire's `lab` is a **write-only
derived-net cache** that `prepare_netlist_structs()` overwrites with the auto net name
(`#net1`) move-or-not. The real, user-visible thing to preserve is a *persistent* attribute
(`bus=`) and a real `lab_pin` net-label **instance**, which is what TC12 now tests. See the
tutorial for the full bug class (metadata loss across object re-creation).

---

## Q15. Two instances are placed so that two of their pins sit on the same point (directly connected, no wire). One instance is then moved. The pins must STAY connected — so wire segments need to be generated. What support exists for this, and where is it on the wire-editing plan?

- **Asked:** 2026-06-19
- **Project state:** branch `fluid-editing` @ `bc0fdb66`. Wire-editing-on-move plan
  (`doc/claude/code_analysis/wire_editing_spec_and_plan.md`): Phase 0 (scaffold) + Phase 1
  (TC1–TC15 baseline) + Phase 2 (sub-grid tolerant match) landed; the new
  `cadence_compat` modifier-drag feature is also in (`15dced84`).

**The mechanism already exists — `connect_by_kissing()` (`actions.c:1163`) — but the
drag path doesn't call it.** For each pin of the *moving* instance it scans (before the
move) for a coincident **non-selected instance pin** (true abutment) or a touching
wire; on a hit it inserts a zero-length wire anchored at that point (`storeobject(...,
SELECTED1, ...)`), which the move then stretches into the connecting segment. Verified
headlessly with two abutted `res.sym` pins at `(0,30)`, moving one by `(40,0)`:

| Move | Result |
|---|---|
| `xschem move_objects 40 0 kissing` | one wire `{0 30 40 30}` — **connection kept** |
| `xschem move_objects 40 0 stretch` | **0 wires — connection lost** |

It fires when `xctx->connect_by_kissing == 2`, set by: the **`M`** move command
(`callback.c:4053`) and **Ctrl+M** (`:4067`, move+stretch+kissing), an Alt-move and a
duplicate path (`:4037`/`:3683`), scripted `move_objects … kissing`
(`scheduler.c:3911`), and the **legacy intuitive Shift+drag** path (`:5272`).
`move_objects` consumes it at move END (`move.c:619/1165`).

**The gap:** the plain/stretch drag uses `select_attached_nets()`, which only stretches
*existing* wires — so dragging an abutted instance silently disconnects it. And in
**`cadence_compat`** mode the new drag branch maps plain→stretch, Ctrl→move,
Shift→copy, so **no click-drag gesture sets the kissing flag** — the legacy Shift+drag
that used to is now `copy`. So today this works only via the **`M` command** (or
scripted `kissing`), not by dragging.

**Where on the plan:** it was *not* a pre-existing test case. As of this commit it is
**TC16 (Issue H / R20)**, folded into **Phase 3** — which now routes the plain /
`cadence_compat` drag through `connect_by_kissing()`. Because that one function covers
**both** the T-junction/mid-span case (TC5) and the pin-abutment case (TC16), a single
Phase-3 change is positioned to turn both green *and* restore the kissing behavior
cadence users lost. TC16's baseline test
(`tests/headless/wireedit/test_wireedit_16_pin_abutment.tcl`) is RED on the drag path
today.

---

## Q14. Cadence supports both the verb-noun and noun-verb interaction grammars (like LTspice's verb-noun, plus the modern select-then-act). How big is the gap between XSCHEM and Cadence here?

- **Asked:** 2026-06-15
- **Project state:** branch `library-manager` @ `5661885e`. The relevant
  substrate is the action-registry binding table (branch
  `feature/action-registry`, Phase 3 plan complete) — `xschem bind/unbind/bindings`,
  data-driven `ActionDef`, context-aware dispatch, the `idle_only` semaphore flag.

**Smaller than the question implies — XSCHEM already supports *both* grammars
today.** It just doesn't frame them as "Cadence parity." The gap is qualitative
(polish + unification), not "missing feature," and the *architectural* gap is
small because the bindkey substrate Cadence is built on is exactly what the
action-registry work has been constructing.

**1 — XSCHEM already spans the verb-noun / noun-verb spectrum via four flags.**
There isn't one interaction model; there's a cluster of booleans (defaults in
`xschem.tcl:12037-12043`) that between them cover the range:

| Flag | Default | What it actually controls |
|---|---|---|
| `intuitive_interface` | **1** | The *noun-verb* refinements: click-on-object selects, click-drag a selected object moves it, click-empty deselects (`callback.c:5166-5230`). The modern select-then-act polish. |
| `infix_interface` | **1** | The verb *ordering*. `=1` → pressing `m`/`c`/`C`/`w`… acts **immediately at the cursor** (`copy_objects(START)` grabs where the pointer is). `=0` → the same key sets `MENUSTART \| MENUSTARTCOPY` and **waits for a click to anchor** (`callback.c:3656-3663`). That `=0` path *is* the verb-noun/prefix flow — and it's the path menu invocations already use. |
| `persistent_command` | 0 | The *armed-verb-repeats* behavior — the command stays active across objects until Escape (`callback.c:1892`, `5120`). LTspice's "stay in the tool." |
| `cadence_compat` | 0 | An explicit Cadence-bindkey bundle: Ctrl=simulate, click-on-selected-clears-selection, snap-cursor toggle, etc. (`callback.c:4251, 4584, 5321`). |

So pressing `c` with `infix_interface=1` gives the XSCHEM-native *infix* flow
(point already established by the cursor, verb injected in the middle); set it
`0` and the *same key* becomes prefix/verb-noun (verb first, then click a point).
The `MENUSTART`/`MENUSTART2` bits (`xschem.h:238-263`) are a per-command armed-verb
state machine that already covers move, copy, wire, line, rect, arc, polygon,
zoom, and wire-cut.

**2 — The remaining gap is qualitative.** What Cadence has that XSCHEM's version
doesn't:

1. **A unified command/point-entry kernel.** Cadence's `hiEnterPoint`/`hiGetPoint`
   is one generalized mechanism: a command declares "I need K points," the kernel
   collects them, drives the status-bar prompts ("Point at reference… Point at
   destination"), and allows **typed coordinate entry**. XSCHEM hardcodes the
   prefix flow per-command via `MENUSTART2` bits and scattered
   `if(infix_interface)` branches. No prompt line guiding the points, no
   coordinate typing. **This is the single biggest gap.**
2. **`persistent_command` is narrow.** The menu only exposes it as "Persistent
   wire/line place command" (`xschem.tcl:10962`); Cadence makes nearly *every*
   command persistent/repeating.
3. **No per-command options form.** Cadence's F3 brings up the active command's
   option form mid-gesture; XSCHEM has global toggles, not command-scoped ones.
4. **The modes are four loosely-coupled booleans, not a model.** They interact
   ad-hoc — `callback.c:2842` already notes `cadence_compat`-gated keys "the table
   can't express," and the action-registry work hit `s`/`Ctrl+r` keys that couldn't
   migrate because forward-behavior lives inside a `cadence_compat`-conditioned
   branch.

**3 — Why the *architectural* gap is small.** The substrate Cadence is built on
is bindkeys + a central command dispatcher — exactly what `feature/action-registry`
constructed: `xschem bind/unbind/bindings`, a data-driven `ActionDef` table (Tcl-
or C-backed), context-aware dispatch, an `idle_only` flag mirroring
semaphore-sensitivity. *That is the bindkey half of Cadence.* The missing half is
a **generalized point-entry state machine** layered on the dispatcher — one that
replaces the per-key `MENUSTART2` bit-twiddling and the `if(infix_interface)` forks
with: *"current command C wants N points; here are its prompts; here's whether it
persists; here's its options form."* Build that and the four flags collapse into
one coherent model, with prefix/infix/persistent/cadence behaviors becoming
*configurations* of it rather than separate code paths.

**Bottom line:** feature-wise the gap is modest (both grammars already exist;
what's missing is a prompt/point-entry kernel, generalized persistence, and
command-scoped options); architecturally it's small and shrinking, because the
dispatcher being decomposed is the right foundation and the `MENUSTART` machinery
is a working-but-ad-hoc prototype of the kernel you'd formalize.

---

## Q13. Why doesn't pressing `q` to open the Edit Properties form write `xschem edit_prop` to the action log?

- **Asked:** 2026-06-14
- **Project state:** branch `slick-property-forms` @ `098f4ea1` (the slick
  property form + multi-instance editing + the scope highlight + the modeless
  selection M1 have all landed; the action-logging machinery from
  `feature/action-logging` is present in this lineage).

**Because the action log records *committed effects*, not *user intentions* —
and "open a dialog" is an intention, not an effect.** Pressing `q` is genuinely
unlogged, but the fix is not "log `q`"; understanding *why* teaches three
architecture ideas that outlast this one key.

**1 — The log is opt-in at chokepoints, not an automatic command tap.** It is
tempting to assume the log wraps the one `xschem` dispatcher (`scheduler.c`) and
records every subcommand for free — the way the binding table funnel made key
remapping free (Q7). It doesn't. Logging is a **curated set of hand-placed
`log_action("xschem …")` calls** at specific sites: gesture completions
(wire/line/rect/arc/move/copy in `actions.c`), pan/zoom and placements
(`callback.c`), file open/save (resolved paths). A path with no `log_action()`
writes nothing. The `q` key calls the C function `edit_property(0)` **directly**
(`callback.c:4130`) — it never even goes through the `xschem edit_prop` Tcl
command — and neither it nor `edit_property()` carries a `log_action`. So:
silence, by omission.

> Why opt-in rather than a blanket tap on the dispatcher? Because most `xschem`
> subcommands are **queries** (`get`, `wire_coord`, `objects`, `instance_id`, …)
> — read-only, fired constantly, and meaningless in a replay. A blanket tap would
> drown the signal (the few state-changing commands) in noise (the thousands of
> reads), and would still mis-handle the interactive ones (next point). Curation
> is the cost of a log that is actually *replayable*.

**2 — Log the effect, not the gesture. `edit_prop` is the wrong thing to log
even in principle.** `xschem edit_prop` just **opens a modal dialog**. A log is
only useful if it can be *replayed*, and replaying "open a dialog" would pop a
window and block, waiting for a human — there is nothing deterministic to re-run.
This is the same reason file open/save log the **resolved path**
(`xschem load {…/foo.sch}`) rather than "the open-file dialog appeared." The
replayable thing a property edit produces is the mutation the form issues on
OK/Apply:

```
xschem apply_properties <scope> <displayed_id> <new_prop> <old_prop>
```

That command is deterministic and idempotent-on-replay; `edit_prop` is neither.
So the right design is: **don't log the dialog-open as a *replayable command*; log
the apply.** The general principle — worth carrying to any undo/redo, audit-trail,
or event-sourcing system — is *record the committed transition (old→new state),
not the UI event that led a human to it.* Intentions are infinite and interactive;
effects are finite and replayable.

> **Update (2026-06-14): the launch *is* now recorded — as a non-replayable
> marker, not a command.** Opening the form writes a Tcl-comment line,
> `# xschem edit_prop <scope> — Edit Properties form opened (non-replayable:
> modal)`, emitted at `slickprop::edit_form` (the one point `q`/menu/`xschem
> edit_prop` converge). Because it begins with `#`, `source`-ing the log **skips
> it** — so the audit record of "the user opened the editor" coexists with a
> replayable log, and the modal never re-opens on replay. This is the key
> distinction: *a replay log can carry two kinds of line* — replayable commands
> (the apply) and inert `#` markers for intentions worth recording but not
> re-executing. Don't force an interactive event into a replayable command;
> demote it to a comment.

> This is exactly the **command/query and intent/effect split**. A keystroke, a
> menu pick, and a scripted call can all reach the same effect by different
> routes; logging at the effect captures all three with one instrumentation
> point, while logging at the gesture would need three (and would record the two
> interactive ones unreplayably).

**3 — So where's the bug? Not in `q` — in coverage.** The honest gap was that
`apply_properties` *itself* was **also not logged** (added for the multi-instance
work without a `log_action`). So property edits were absent from the replay log in
*any* form. **(Now fixed — see the placement subtlety below, which is the real
lesson.)**

**3a — The instinct is right, the placement is a trap.** The obvious fix is "one
`log_action` in the **funnel** every Apply/OK passes through —
`apply_instance_properties()` (`editprop.c`)." That is where you'd put *identity*
or *undo* (Q7): one chokepoint, every route covered. **But for a replay log it is
wrong**, and seeing why is the payoff of this question. Look at *who* calls that
funnel:

| caller | reaches `apply_instance_properties()` via |
| --- | --- |
| the form's OK / Apply | `do_apply` → `xschem apply_properties` |
| a CIW-typed command | the CIW → `xschem apply_properties` |
| **replay** (sourcing the log) | `source` → `xschem apply_properties` |
| a script / keybinding | → `xschem apply_properties` |

A `log_action` in the funnel fires for **all four**. Two of them must *not* be
logged from there: the **CIW already logs typed commands itself** (you'd write the
line twice), and **replay must re-execute without re-recording** (logging in the
funnel makes replaying a log *grow a fresh copy of every edit*). This is the exact
trap the engine already documents at `callback.c`: *"hooking move.c instead would
double-log every replay"* — move/zoom log at the **interactive gesture layer**
(`callback.c`), never in the engine (`move.c`) that the `xschem move_objects`
command reuses.

So the correct site is the **interactive layer** — the form's `do_apply`, which
replay/CIW/scripts never call:

```tcl
# slickprop::do_apply, after a successful apply ($did): log the REPLAYABLE
# command itself (built with [list ...] so it re-parses when the log is sourced).
if {$did} {
  slickprop::log_apply [list xschem apply_properties \
    $::slickprop_apply_scope $nav(disp_id) $::tctx::retval $cur(orig)]
}
```

> **The distinction worth internalizing:** *state-mutation* concerns (identity,
> undo, cache invalidation) belong at the **engine funnel** — the one place every
> route mutates. A *replay log* belongs one layer **up**, at the **interactive
> trigger** — because the log's own replay vehicle is the engine command, and a
> recorder that sits on its own playback head records itself. Same codebase, two
> different "right chokepoints," chosen by whether the concern must *not* re-fire
> during replay.

**One caveat the student should not miss: a replay log is only as good as its
*referents*.** `displayed_id` is a **session-stable** id (Q7/Q8) — unique and
durable *within* a run, but minted fresh each session and not written to the
`.sch` file. So a logged `apply_properties … 42 …` replays perfectly in the same
session, but feeding last week's log to a fresh process may have id 42 refer to a
different object (or nothing). This is the known "stable referents" problem
(deferred *issue 0005* in the action-logging spec): a faithful command log still
needs **stable names** for the things its commands point at, or replay across
sessions silently drifts. Logging the command is half the job; making its
arguments mean the same thing tomorrow is the other half.

**Takeaways for an aspiring engineer:**
- A good event/audit/undo log records **state transitions (effects)**, not
  **UI events (intentions)** — effects are deterministic and replayable;
  intentions are interactive and infinite.
- Pick the chokepoint by the **concern**: *state-mutation* concerns (identity,
  undo) go at the **engine funnel**; a **replay log** goes one layer up at the
  **interactive trigger**, or it records its own playback and double-logs.
- **Opt-in beats blanket** for replay logs: most calls are queries; recording
  everything destroys the signal and still botches the interactive cases.
- A log is only replayable if its **referents are stable** across the replay
  horizon you care about (same session vs. across sessions).

---

## Q12. With several schematic windows open, how do you get the wire list of *one specific* schematic?

- **Asked:** 2026-06-13
- **Project state:** branch `feature/stable-object-handles` @ `1c653298`.

**Switch the active context to that window, then query — there is no
"query window X while window Y is active."** Every `xschem` query command
(`get wires`, `wire_coord`, `wire_id`, `selection`, …) reads the **active
context** only (the global `xctx`). The single command that reaches across
windows is `tab_list`, and it returns only filenames. So the procedure is
always *find the window → switch to it → query → (optionally) switch back.*

```tcl
# 1. find the window holding the schematic you want, by filename.
#    tab_list rows are: {win_path} {full_filename}
set target {}
foreach line [split [xschem tab_list] \n] {
  if {[string match *Q1.sch* $line]} { set target [lindex $line 0] }
}
#    -> target is e.g. ".x1.drw"

# 2. make that window the active context
xschem new_schematic switch $target

# 3. the wire queries now refer to THAT schematic
set n [xschem get wires]                 ;# e.g. 19 (Q1's wire count)
for {set i 0} {$i < $n} {incr i} { ... } ;# Q1's wires
xschem selection                         ;# Q1's selection

# 4. (optional) go back
xschem new_schematic switch .drw         ;# main window
```

Verified headless against three open schematics (mos_power_ampli=91,
Q1=19, bus_keeper=8 wires): each switch + `get wires` returned the right
count, and the contexts stay fully isolated.

**Naming the target — two forms, and one trap.** `new_schematic switch`
accepts either:

- a **win_path** — `.drw` is the main window, then `.x1.drw`, `.x2.drw`, …
  This is the robust id; read it from `tab_list`, don't hardcode it.
- a **schematic basename *with extension*** — `xschem new_schematic switch
  Q1.sch`.

The trap (found while verifying): switch-by-name matches the **basename only**
(`get_cell_w_ext`, `xinit.c:1341` `get_tab_or_window_number`), *not* a path.
`xschem new_schematic switch /…/examples/bus_keeper.sch` **silently does
nothing** (stays put). Use `bus_keeper.sch`, or use the win_path. If two
windows hold the same basename, only the win_path disambiguates.

**Nuances worth knowing:**

- **Opening makes it active.** `new_schematic create {} <file>` switches the
  active context *to* the new schematic — after opening several you are "in"
  the last one created, not back in main.
- **You get the level currently shown.** If that window has descended into a
  sub-schematic (hierarchy push), `get wires` returns the *sub-sheet's* wires,
  not the top sheet's. `xschem get currsch` is the depth (0 = top).
- **Wire ids are per-context.** Id 5 in window A is a different wire from id 5
  in window B — each context has its own monotonic `wire_id_counter` (see Q9).
  Collecting handles across windows? Tag each id with its win_path.
- **`switch previous`** works only in tabbed mode; in separate-window mode it
  is a no-op (`xinit.c:1536`).
- **Wire 0** still has the `wire_coord 0` off-by-one — a *complete*
  enumeration loops from index 1 plus the `saveas` ground-truth fallback (see
  `doc/stable_wire_handles.md` §6); the id-based commands (`wire_id 0`,
  `selection`) are not affected.

This is purely about *reading* a chosen context; the underlying multi-window
model (tabbed vs windowed, `MAX_NEW_WINDOWS`, hierarchy vs separate windows) is
Q9.

---

## Q11. Is there a way to iterate over the *selected* objects from a script?

- **Asked:** 2026-06-13
- **Project state:** branch `feature/stable-object-handles` @ `7539fa68`
  (wire stable handles shipped; selection-as-data still a gap).

> **Update (2026-06-13, same day): the gap is now closed.** The
> `xschem selection` command described at the bottom of this answer was
> implemented (TDD, RED commit then GREEN) and is the recommended way to
> iterate the whole selection:
>
> ```tcl
> xschem selection
> ;# -> {text 0 3 7} {wire 0 1 6} {line 0 4 5} ...
> ```
>
> It returns one `{type index col id}` Tcl list element per selected object
> across all seven types — `type` ∈ `wire|instance|rect|line|poly|arc|text`,
> `index`/`col` address the object, and `id` is the session-stable id. **All
> seven drawable types now carry an id** (an `id` of `-1` means a *dangling*
> reference, not a type without ids). So
> `foreach o [xschem selection] { lassign $o type idx col id … }` works, and
> `xschem objects`/`object` give the same data as self-describing dicts plus a
> resolver (`doc/object_query_api.md`). The analysis below is kept as the
> historical "before" picture.

**Partially — and the gap is instructive.** The *complete* selection already
exists inside the engine, but only fragments of it are exposed to Tcl, so a
single generic "for each selected object" loop is **not** possible through the
documented surface today.

**What exists in C.** `rebuild_selected_array()` (`move.c:52`) walks all seven
object types and fills `xctx->sel_array[]` with a `{type, n, col}` triple for
every selected object — texts, instances, wires, then per-layer arcs / rects /
lines / polygons — and sets `xctx->lastsel` to the count. So the full, typed
selection list is assembled and sitting in memory after any selection change.

**What Tcl can actually read** — only pieces of that array:

| Command | Covers | Returns |
| --- | --- | --- |
| `xschem get lastsel` | all types | just the **count** |
| `xschem get first_sel` | all types | only the **first** object: `type n col` |
| `xschem selected_set` | **instances** only | `{name} {name} …` |
| `xschem selected_set rect` | **rects** only | `col n x1 y1 x2 y2` per line |
| `xschem selected_set text` | **texts** only | `n x y rot flip {txt}` per line |
| `xschem selected_wire` | **wires** only | net **labels** — *not* indices/handles |
| lines, polygons, arcs | — | **not exposed at all** |

(`selected_set` is defined at `scheduler.c:5589`; it switches only on `rect` /
`text` and otherwise defaults to instances — `selected_wire` at
`scheduler.c:5632`.)

So concretely, from a script you **can**:

- iterate selected **instances**, **rectangles**, and **texts** (three
  separate `selected_set` calls);
- read the **net labels** of selected wires (`selected_wire`);
- get the **count** (`get lastsel`) and the **first** selected object's
  type+index (`get first_sel`).

And you **cannot**:

- get a selected wire's *index or stable id* (only its label) when more than
  one object is selected — `get first_sel` shows just the first;
- enumerate selected **lines, polygons, or arcs** at all;
- get one unified list of everything selected.

This is the "selection as data" gap from `tcl_introspection_wire.md` §4 and
defect #4 (`selected_set` omits WIRE / LINE / POLYGON / ARC). It is purely a
*missing exposure*, not missing data: `sel_array` already holds the answer.

**Type codes** (for reading `first_sel` / `sel_array`):
`WIRE=1, xRECT=2, LINE=4, ELEMENT=8, xTEXT=16, POLYGON=32, ARC=64`
(`xschem.h:265–271`).

**The natural fix** is one new dispatcher branch — e.g. `xschem selection`
returning `type index col` (plus, for wires, the stable id from the Q7/handle
work) one row per selected object across all seven types — turning the
already-populated `sel_array` into a real, scriptable "iterate every selection"
list. That is the selection half of the planned `xschem object` uniform API,
and it is now more valuable because wires carry stable ids the command could
hand back.

---

## Q10. Can you open a schematic or symbol in *read-only* mode?

- **Asked:** 2026-06-12
- **Project state:** branch `feature/stable-object-handles` @ `10c3f2f8`
  (step 1 of stable handles complete; the wire-handle manual just landed).

**No — XSCHEM has no read-only / view-only open mode today.** Every file you
open is loaded into a fully editable in-memory context. There is no
application-level lock, no flag, and no startup option that makes a loaded
schematic non-editable. Specifically, the searches come back empty on all of
these:

- **No `xschem load` flag for it.** The `load` command
  (`scheduler.c`, the `xschem_cmds_l` group) accepts
  `-nosymbols | -gui | -noundoreset | -nofullzoom | -nodraw | -keep_symbols |
  -lastclosed | -lastopened` — controlling *symbol loading, undo, zoom and
  drawing*, none of them editability. There is no `-readonly`, `-view`, or
  `-noedit`.
- **No command-line flag.** The startup option parser (`options.c`) has
  `-x/--no_x` (headless), `-b/--detach`, output/netlist selectors, etc., but
  nothing like `--readonly` or `--view`. (Note `-r` is already taken — it
  means `--no_readline`, not read-only.)
- **No write-permission awareness at open time.** XSCHEM does not `access(…,
  W_OK)` a file when loading it and does not warn that a file is unwritable.
  The permission check happens only at *save*: `save_schematic()`
  (`save.c:~3470`) just does `fopen(schname, "w")` and, if that fails, pops
  `alert_ {file opening for write failed!}`. So you discover a file is
  read-only on the filesystem only when you try to save it.
- **The `modified` flag is not a lock.** `xctx->modified` (set via
  `set_modify()`) only drives the "save your changes?" prompt on close/reload;
  it never prevents an edit.

**The closest things that *do* exist** (and how you might lean on them):

1. **Per-element `lock` attribute.** Any object can carry `lock=true` in its
   property string; `select.c` (the `select_*` functions, ~lines 896–1226 for
   wire / inst / text / rect / poly / line) refuses to select a locked object
   for editing unless you override with Shift-click. This is *per-object, not
   per-file*, it's bypassable, and it doesn't stop programmatic edits — but it
   is the only built-in "don't touch this" mechanism. A script could stamp
   `lock=true` on everything to approximate a soft read-only.
2. **Filesystem permissions.** `chmod -w file.sch` genuinely protects the file
   on disk — XSCHEM will let you open and edit the in-memory copy, but the
   eventual save fails loudly. Read-only-on-disk plus "don't save" is the
   honest current workaround for "I just want to look."
3. **Headless inspection.** For pure querying with zero risk of mutation,
   `xschem -x -q --script <file>` (or `--pipe`) loads the file and lets a
   script read it via the `xschem` query commands without ever opening an
   editable window.

If a real read-only mode were wanted, the natural shape — given the
stable-handles direction — would be a context-level `read_only` flag checked at
the mutation funnel (the same chokepoint the handle work is building), plus an
`access(W_OK)` probe at load that sets it automatically for unwritable files.
That is not implemented; it is noted here as the obvious place it would go.

---

## Q9. What support is there for multiple open schematics/symbols — windows and tabs?

- **Asked:** 2026-06-12
- **Project state:** branch `feature/stable-object-handles` @ `10c3f2f8`.

**Good support — XSCHEM can hold many schematics/symbols open at once, in
either tabs or separate windows, each with its own fully independent state.**
The key facts:

**Two interchangeable modes, one switch.** The Tcl boolean
`tabbed_interface` (`xschem.tcl`, `set_ne tabbed_interface 1` — **default on**)
chooses between:
- **Tabbed** — all schematics share one top-level X11 window, switchable via a
  tab bar (`create_new_tab` / `switch_tab` / `destroy_tab` in `xinit.c`);
- **Windowed** — each schematic gets its own top-level window
  (`create_new_window` / `switch_window` / `destroy_window`).
`new_schematic()` (`xinit.c`) reads the flag at runtime and dispatches to the
right pair, so the *same commands* drive both.

**Each open schematic is a separate `Xschem_ctx`.** This is the important part
for scripting: every tab/window owns a complete, independent copy of the editor
state — its own `wire[]`, `inst[]`, selection, undo stack, zoom, hierarchy
stack, *and (per the stable-handles work) its own wire-id counter.* They live
in a `save_xctx[MAX_NEW_WINDOWS]` array (`xinit.c`); the global `xctx` always
points at the active one, and switching tabs/windows just repoints it. A wire
id is unique **within one context**, not across contexts — two tabs can both
have a wire with id 5.

**The Tcl commands a script uses** (all verified against `scheduler.c`):

| Command | What it does |
| --- | --- |
| `xschem new_schematic create <win_path> [file]` | open a new tab/window (empty, or with `file` loaded). `win_path` is `{}` for auto, or e.g. `.x1.drw` |
| `xschem new_schematic switch <win_path>` | make that tab/window active (`win_path` may be `previous` or a schematic name) |
| `xschem new_schematic destroy <win_path>` | close one tab/window |
| `xschem new_schematic destroy_all [force]` | close all extra tabs/windows |
| `xschem tab_list` | list every open tab/window as `{win_path} {filename}` rows |
| `xschem get current_win_path` | path of the active tab/window (`.drw` for the main one, `.x1.drw`, `.x2.drw`, …) |
| `xschem get ntabs` | number of *extra* tabs (0 = only the main one) |
| `xschem get schname` / `sch_path` / `currsch` | name / hier-path / hierarchy level of the active context |

**The hard limit is `MAX_NEW_WINDOWS = 20`** (`xschem.h`) — try to open a 21st
and `create_new_window` / `create_new_tab` refuse with "no more free slots."

**Don't confuse "open windows" with "hierarchy depth."** These are two
different stacks:
- *Descending* into a sub-circuit (double-click an instance) pushes onto the
  **hierarchy stack** `sch[CADMAXHIER]` (`CADMAXHIER = 40`) **inside the same
  context and the same window** — `currsch` counts the depth (0 at top). You're
  still in one `xctx`, looking deeper into one design.
- *Opening* a file in a new tab/window allocates a **brand-new `xctx`** with its
  own `currsch = 0`. A genuinely separate design, separate undo, separate
  everything.

So "20" bounds how many separate designs you can have open; "40" bounds how
deep you can drill into any one of them.

---

## Q8. Besides wires, what object types does XSCHEM have?

- **Asked:** 2026-06-12
- **Project state:** branch `feature/stable-object-handles` @ `10c3f2f8`.
  The stable-handle work so far covers **wires only**; this question is about
  what the other types are, since they are the roadmap for the rest of the
  identity work.

**XSCHEM schematics/symbols are built from seven drawable object types, plus
the symbol *definition* that instances point at.** They are all defined
together near the top of `xschem.h` and each lives in its own array on `xctx`.
The type constants (`xschem.h:265–271`) double as a bitmask:

| Const (value) | Struct | `xctx` array | What it is |
| --- | --- | --- | --- |
| `WIRE` (1) | `xWire` | `wire[]` | a net segment (the type the handle work started on) |
| `xRECT` (2) | `xRect` | `rect[layer][]` | rectangle / box — also pins, graphs, embedded images (by layer) |
| `LINE` (4) | `xLine` | `line[layer][]` | a graphical line (by layer) |
| `ELEMENT` (8) | `xInstance` | `inst[]` | a placed **component instance** (a reference to a symbol) |
| `xTEXT` (16) | `xText` | `text[]` | a text label / annotation |
| `POLYGON` (32) | `xPoly` | `poly[layer][]` | a polyline / polygon (by layer) |
| `ARC` (64) | `xArc` | `arc[layer][]` | a circular arc or (via attrs) circle/ellipse (by layer) |

And separately:

- **`xSymbol`** (`sym[]`) — a loaded **symbol definition** (the master). It is
  not a placed object you draw; it is the template an `xInstance` references.
  Editing a `.sym` file edits one of these; placing it in a schematic creates
  an `xInstance` (`ELEMENT`) that points at it.

**Two structural facts a script author should know**, because they shape how
each type is addressed and how much identity work each will need:

1. **Three types are flat arrays; four are per-layer.** `wire`, `text` and
   `inst` are single arrays indexed by one number — hence `xschem select wire
   5`, one index. But `rect`, `line`, `poly` and `arc` are arrays *per drawing
   layer* (`xRect **rect;` = one array per `cadlayers`) — so they are addressed
   by **(layer, index)**: `xschem select rect <color> <n>`. That extra
   coordinate is why their commands look different from wires'.
2. **The scatter the identity work has to tame differs by type.** Instances are
   the planned next target precisely because they have the worst remaining
   lifecycle scatter (`xctx->instances++` happens in `paste.c`, `move.c`,
   `actions.c`, …), the mirror image of the wire situation that Q7 describes.
   The recipe proven on wires — census every birth/death/compaction site,
   funnel them through one family of functions, then stamp a per-context
   monotonic id at the funnel — repeats type by type. Wires were chosen first
   as the simplest specimen; instances, then the per-layer graphical types,
   follow the same playbook.

The asymmetry in *query* support across these types (instances are addressable
by name and have a rich query family; wires and the graphical types are
index-only) is catalogued in `tcl_introspection_wire.md` §3 — that, plus
identity, is what the uniform `xschem object` API is eventually meant to even
out.

---

## Q7. Toward "anything through code": what is the *first* thing to address in the code?

- **Asked:** 2026-06-12
- **Project state:** branch `feature/stable-object-handles` @ `cdf9bd9e`. The
  Tcl-introspection analysis (`tcl_introspection_wire.md`) and the C-vs-C++
  objects tutorial are committed; no design or implementation yet.
- **Context:** the end goal is SKILL-class scriptability — the user can query
  and drive everything from code. Wires were the probe specimen. What's the
  keystone change?

**Not the handles themselves — the fact that the object store has no owner.**
The expectation was that `storeobject()` (`store.c:226`) is the single factory
for wires. Grepping disproved it: `xctx->wires++` also happens at **four
sites inside `check.c`** (236, 520, 595, 685 — the connectivity checker
splits and creates wires directly), and `xctx->instances++` happens in
`paste.c`, `move.c` and `actions.c`. Deletion/compaction is similarly
scattered (`check.c:298,399`, `move.c:147`, `select.c:513`).

Every capability the goal decomposes into — stable ids, coherent caches,
undo-safe references, mutation logging, change events — needs to hook the
same three events: *object born, object died, object moved in memory*. Today
those events have half a dozen doors each. So the first move is a **pure,
behavior-identical refactor: funnel object lifecycle through one chokepoint
per event.** It is the same move that already paid off twice in this
codebase: the `scheduler()` command funnel made action-logging nearly free,
and the binding-table funnel made key remapping free. xschem funnels
*commands*; it has never funneled *state mutation* — that is the missing
half of the architecture.

Build order that falls out by dependency: (1) census + funnel (verbatim,
characterization-tested); (2) identity — stamp a monotonic id at the funnel's
birth point, maintain id→index at death/compact; (3) coherence — cache
invalidation moves into the funnel, killing the stale-query bug class
wholesale; (4) only then the user-visible uniform API (`xschem object @id`,
selection as ids). Constraints carried from day one: both undo backends must
round-trip identity (memory undo copies structs — free; disk undo
round-trips through the `.sch` format — needs a decision), and the drawing
hot path stays untouched (the funnel costs one call on human-speed mutation
only).

---

## Q6. Is it true C is a subset of C++?

- **Asked:** 2026-06-12
- **Project state:** branch `feature/stable-object-handles` @ `cdf9bd9e`,
  right after the C-vs-C++ objects tutorial (`objects_in_c_vs_cpp.md`) landed.

**Almost, but not literally — and the gap runs in three layers** (all
demonstrated live with gcc/g++ during the session):

1. **Valid C that C++ rejects:** `int *new = malloc(n)` fails twice over —
   `new` is one of ~30 extra C++ keywords, and C++ forbids the implicit
   `void *` conversion every C `malloc` call relies on. `char *s = "hello"`
   loses the `const`. Plus implicit function declarations, K&R definitions,
   tentative definitions — the C89 idioms.
2. **Valid C that C++ never adopted:** VLAs, `restrict`, flexible array
   members, `_Generic`, compound literals, full C99 designated initializers.
   Modern C is not contained in modern C++ either.
3. **The dangerous layer — compiles in both, means different things:**
   `sizeof('a')` is **4 in C** (character constants are `int`) and **1 in
   C++** (`char`); file-scope `const` linkage differs; enum conversions
   differ. No diagnostic fires.

What people correctly mean is the pragmatic version: a large common dialect
("Clean C") compiles identically under both, and xschem's C89 is a few
mechanical fixes from it. For the handles work the relevant direction is:
everything in the tutorial — factory functions, deep-copy discipline,
accessor-only mutation, generational handles — is expressible in C89. We
borrow C++'s *design ideas*, not its syntax.

---

## Q5. Is the CIW a full-fledged Tcl interpreter? And what would Ctrl-Backspace word-delete and Up-arrow history take?

- **Asked:** 2026-06-11
- **Project state:** branch `feature/action-logging` @ `094ee4a2`. Phase 0 (log
  file), the CIW (incl. the sash UX rework), Layer A slice 1 (Tcl-backed action
  logging) and `--nolog` are done; Layer A slice 2 is planned.
- **Prompted by an experiment:** the user typed `set a 10`, `set b 20`,
  `expr {$a + $b}` into the CIW and it printed `30`.

**Yes — and it's even better (or scarier) than "a" Tcl interpreter: it is THE
application's own interpreter.** When you press Return, the CIW runs your line
with `uplevel #0 $cmd` — "evaluate this at the top level of the running
program." There is no sandbox, no separate baby interpreter. That has three
consequences worth understanding:

1. **State persists between commands.** Your `set a 10` created a real global
   variable in the live program — that's exactly why `expr {$a + $b}` could see
   it two commands later. You can define procs, run loops, `source` whole
   files.
2. **You share the interpreter with the GUI itself.** Everything xschem's menus
   and dialogs can do, you can do — reconfigure widgets, call any `xschem …`
   subcommand. The flip side: a long-running loop freezes the UI until it
   finishes, because your command runs on the same thread that redraws the
   screen.
3. **Your session is being recorded.** Successful commands are appended to
   `Xschem.log` (that's the design — the file is a faithful, replayable session
   record), so `set a 10` is now part of the log. Failed commands are written
   as `# failed:` comments so replaying the file never aborts.

One honest limitation: each Return must be a **complete** command. The CIW
doesn't (yet) check `info complete`, so you can't type an open
`foreach x {1 2} {` and finish it on the next line — it errors immediately.
Type the whole construct on one line (it wraps in the entry area).

**What the two conveniences take — both are small, pure-Tcl widget bindings in
`ciw.tcl`; no C changes at all:**

*Ctrl-Backspace deletes a word.* Tk's text widget doesn't bind
`<Control-BackSpace>` by default on X11, but its index arithmetic does all the
real work — `{insert -1c wordstart}` literally means "the start of the word
just before the cursor":

```tcl
bind .ciw.c.e <Control-BackSpace> {
  .ciw.c.e delete {insert -1c wordstart} insert
  break    ;# stop the class binding from ALSO deleting one character
}
```

The only refinement worth adding is shell-like whitespace handling (skip the
spaces behind the cursor first, then eat the word) — a few more lines.

*Up/Down recalls history.* Three pieces, ~15 lines:
1. a global list that `ciw_exec` appends each executed command to;
2. `<Up>`/`<Down>` bindings that replace the entry's content with the
   previous/next list item (each ending in `break`, so the cursor-movement
   class binding doesn't fire);
3. the standard nicety: the first Up stashes whatever you'd half-typed, so
   pressing Down past the newest entry brings your draft back.

One design trade-off to know about: because the entry is now a multi-line-
capable text widget, Up natively means "move the cursor up one display line"
inside a tall, wrapped command. Binding it to history steals that. The simple
answer (what terminals and Virtuoso do) is history-always; the fancier version
triggers history only when the cursor is on the first display line.

Both features are listed in the spec's §6 "explicitly not v1" bucket — doing
them is consciously pulling future items forward, justified because they're
cheap and the CIW is a window you type into constantly.

## Q4. So far, how has this work made the code easier to read and maintain?

- **Asked:** 2026-06-08
- **Project state:** branch `feature/action-registry` @ `21ea55f4`. We are partway
  through **Phase 3c** (moving keyboard/mouse handling into the lookup table); the
  scroll wheel, the right-drag zoom gesture, the no-modifier `f` and arrow keys, and
  the graph-routing of six more keys are done. **Phase 3d** (deleting the old
  hard-wired code) has not started.

**The honest headline first: the code is currently a bit *longer*, not shorter.**
This phase is an investment. We added the new "controls list" machinery (the lookup
table, the part that reads it, and the commands to edit it) *before* we could start
removing the old hard-wired handling. So the file grew by roughly 425 lines. That
reverses later, in Phase 3d, when the old code gets deleted now that the new system
can replace it. So far we've only begun that removal (about 30 lines gone in the
most recent step).

**What is genuinely easier to read today:**

1. **Commands have names now.** Before, what a key did was spelled out as raw math
   and function calls buried inside one enormous 1,600-line block. Now each behavior
   is a small, clearly named piece (e.g. "zoom full", "scroll up", "hand this to the
   waveform graph"). You can tell what a key does by its name instead of decoding it.

2. **"Which key does what" is now a plain list, separate from "what it does."**
   Previously those two ideas were tangled together in every case. Now there's an
   editable list of "this input → this command," and you can print the whole list
   with one command to see every shortcut at a glance. That single, readable
   overview simply did not exist before.

3. **A copy-pasted block is being deleted.** The exact same five-line check —
   "if the mouse is over a waveform graph, hand the event to the graph" — had been
   pasted into the code about twenty times. We've removed it from the scroll-wheel
   handling entirely and from six keyboard shortcuts so far, each time replacing the
   duplicated code with a single line in the list. More removals are queued.

4. **One shared path instead of three different ones.** The wheel, the mouse-drag
   gestures, and the keyboard now all flow through the same handling, with one clear
   rule for which binding wins. A maintainer learns one mechanism, not three.

5. **The tricky, easy-to-break details are now written down.** The handful of subtle
   rules that used to be invisible traps (why certain shortcuts must stay as-is, why
   one check has to happen before another) are now explained in comments right where
   they matter, plus a short tutorial and these FAQ entries — so the next person
   doesn't have to rediscover them the hard way.

**Bottom line:** any individual shortcut is clearer (named, self-explaining, with its
reasoning attached), and the system as a whole is now navigable through one readable
list instead of a giant undocumented block. The raw line count is temporarily higher;
it drops below where it started once Phase 3d removes the now-replaceable old code.

---

## Q3. In plain language (high-school level): what are the next couple of steps, and what's the end goal?

- **Asked:** 2026-06-08
- **Project state:** branch `feature/action-registry` @ `cd5b5c9a` (wheel, zoom-rect
  gesture, and the no-modifier `f` + arrow keys are data-driven; Group B sweep next).

**Next couple of steps**

1. **"Group B" keys sweep.** A handful of keys (`a`, `b`, `s`, Ctrl+tab-switch
   arrows, …) each carry a copy-pasted "if the mouse is hovering over a waveform
   graph, hand this to the graph instead" check buried in a 1600-line block of C.
   The next step lifts just that check out into the lookup table (a plain list of
   "this input → does that"). The keys' normal jobs (open a dialog, save a file)
   stay in C; only the graph-routing part becomes data. This deletes a lot of
   duplicate code. (Caveat found while scoping: some of these keys check an
   "are we busy?" counter *before* the graph check, so they must be migrated
   carefully or deferred — see the semaphore-ordering note in the Phase 3c work.)
2. **Let an action run a Tcl command, not just C.** Today the table can only point a
   key at a built-in C function. Most menu items are written in Tcl (the scripting
   layer). Teaching the table to also say "this key runs *this script command*"
   unlocks migrating dozens more keys.

**End goal (the analogy)**

Think of a TV remote whose buttons are *soldered* to fixed jobs — you can't make the
red button do the green button's thing without rebuilding the remote. That's how
XSCHEM's keyboard/mouse handling works today: every shortcut is hard-wired deep in
the code.

We're replacing it with a **"Controls" settings list**, like the rebind-your-keys
menu in a video game. One master list says *"this key / mouse button / scroll does
this action,"* and:

- **You can edit it** in a config file to remap anything — no recompiling. (Already
  true for the scroll wheel and the arrow keys; see Q2.)
- **The help/cheat-sheet builds itself** from that same list, so it can't drift out
  of sync with what the keys actually do.
- Once everything is moved over, the old hard-wired code is **deleted**, leaving the
  program smaller and easier to maintain.

In one line: **turn soldered buttons into a remappable controls menu — for every
key, mouse button, and scroll — and let the help screen generate itself from it**,
done one small, fully-tested batch at a time so nothing breaks.

---

## Q2. Can a user remap the mouse wheel — **Ctrl+wheel = zoom, plain wheel = vertical pan, Shift+wheel = horizontal pan** — via `.xschemrc` / `--script`? (And why didn't the original author's `replace_key` snippet work?)

- **Asked:** 2026-06-08
- **Project state:** branch `feature/action-registry` @ `bfec8793` (Phase 3a wheel
  fully data-driven; 3b gestures; 3c c4/c5 first key `f`). Wheel dispatch goes
  through the in-C binding table (`xschem bind wheel ...`).

**Answer: Yes — fully supported and verified.** Put these in `~/.xschem/xschemrc`
(or `./.xschemrc`, or a `--script` file):

```tcl
# zoom with Ctrl+wheel
xschem bind wheel up   ctrl canvas view.zoom_in
xschem bind wheel down ctrl canvas view.zoom_out
# vertical pan with plain wheel
xschem bind wheel up   0    canvas view.pan_up
xschem bind wheel down 0    canvas view.pan_down
# Shift+wheel already pans horizontally (view.pan_left / view.pan_right) by default
```

Verified against observable state after firing synthetic wheel events
(`xschem callback .drw 4 <mx> <my> 0 <4|5> 0 <state>`; state 0/1/4 = plain/Shift/Ctrl):

| Input | Result | Verdict |
|---|---|---|
| plain wheel | `zoom` unchanged, `yorigin` moves | vertical pan ✅ |
| Ctrl+wheel  | `zoom` changes                   | zoom ✅ |
| Shift+wheel | `zoom` unchanged, `xorigin` moves | horizontal pan ✅ |

`xschem bindings dump` reflects the swap. (Swap `up`↔`down` for the opposite scroll
direction.) Timing is safe: `xschem bind` calls `ensure_input_bindings()`, which
lazily seeds the defaults *then* applies the override; `init_input_bindings()` is
guarded by `input_bindings_initialized`, so it never re-runs and clobbers the user's
rows — order of `.xschemrc` vs GUI bring-up does not matter.

**Why the original author's `replace_key` snippet didn't work.** `replace_key` is a
separate, *older, Tcl/Tk-level* mechanism (`set_replace_key_binding` →
`key_binding`, xschem.tcl:10994/1121). It installs a more-specific Tk binding such
as `<Control-Button-4>` that re-emits an `xschem callback` with a **rewritten
modifier mask** (e.g. mapping `Control-Button-4` → the state of a plain
`ButtonPress-4`), tricking the C wheel handler into seeing a different chord. It is
fragile in ways that bite silently:

- **Tk 8.7 / 9.0 deliver the wheel as `<MouseWheel>`, not `<Button-4/5>`**
  (xschem.tcl:9981 only binds `<MouseWheel>` when `tclversion > 8.7`). On those
  builds the `<Control-Button-4>` overrides never fire — the physical event isn't a
  Button-4 event. **Most likely cause of the failure.**
- Depends on Tk binding-specificity and on which widget (`.drw` vs the toplevel) the
  generic `<ButtonPress>` (xschem.tcl:9996/9998) vs the `replace_key` binding land
  on — subtle, easy to get subtly wrong.
- Piggybacks on the C button-mask stripping (`callback.c:4507`) as an undocumented
  implementation detail.

**Why the binding table is robust instead.** It dispatches **in C, after** the
event is normalized to "wheel up/down + clean modifier mask" — independent of Tk
version or how Tk delivered the event. It is the intended replacement for
`replace_key` for wheel/button/(now) key remapping.

**Caveats.**
1. Over a waveform graph, plain/Shift wheel still routes to the graph
   (`graph.forward` over_graph rows, unchanged); the canvas rebind only affects
   bare-canvas wheeling. Ctrl+wheel stays canvas-zoom even over a graph (its branch
   in `handle_mouse_wheel` forces `ctx=ACTX_CANVAS`).
2. Keep `graph_use_ctrl_key` at its default `0`. Setting it `1` reserves Ctrl+wheel
   for graph interaction, and `handle_mouse_wheel` returns early for Ctrl — so the
   canvas zoom binding won't be reached.

---

## Q1. Can a user remap the zoom-rectangle gesture from RMB-drag to **Ctrl+RMB-drag** with the current code?

- **Asked:** 2026-06-08
- **Project state:** branch `feature/action-registry` @ `898639af` (Phase 3a/3b done,
  Phase 3c c4/c5 first batch — key `f` — done). Mouse buttons: only the *bare*
  Button3 zoom-rect chord is data-driven (Phase 3b).

**Answer: No — not with the code at that commit, even though the binding can be created.**

`xschem bind button 3 ctrl canvas view.zoom_rect` parses and stores a valid row
(`parse_mods("ctrl") → ControlMask`, code 3). But the **press handler never reaches
the table dispatcher for a *modified* Button3 chord.**

`handle_button_press` (`callback.c`) is an `if / else-if` chain, and the data-driven
`dispatch_button_chord()` sits at the *end* of it (`callback.c:4560`). Earlier
`if`/`else if` branches hardcode the modified-Button3 chords and match first:

```c
if     (!excl && button==Button3 && state==ControlMask && semaphore<2) { … select_connected_nets(1); }  // 4522 ← Ctrl+RMB caught HERE
else if(!excl && button==Button3 && EQUAL_MODMASK && …)                { break_wires_at_point(…); }       // 4530/4536  (Alt+RMB)
else if(!excl && button==Button3 && state==ShiftMask && …)             { select_connected_nets(0); }      // 4542  (Shift+RMB)
…
else if(!excl && semaphore<2 && dispatch_button_chord(button, state, mx, my)) return;                      // 4560 ← table only reached here
```

`state` *is* correctly button-mask-stripped at `callback.c:4507`, so
`dispatch_button_chord` would see `mods==ControlMask` and *could* match the row — but
it is never called for Ctrl+Button3 because the hardcoded branch at 4522 wins and the
dispatch is in a later `else if`. Only **bare** Button3 falls through (the plain-RMB
context menu was moved to the release path, freeing the no-modifier slot).

**The completion side is already ready.** On Ctrl+RMB *release*, `state ==
Button3Mask|ControlMask`, so the exact-match context-menu branch
`if(state == Button3Mask)` (`callback.c:4779`) is skipped and the Phase 3b
fallthrough `else if((ui_state & STARTZOOM) && semaphore<2) end_place_move_copy_zoom()`
(`callback.c:4789`) completes the gesture. So only the **initiation** is blocked.

**What it would take** (a natural Phase 3 follow-on, same pattern as the key work):
1. Extract the hardcoded modified-Button3 branches into `act_*` fns
   (`select_connected_nets`, `break_wires_at_point`) + `{button 3 ctrl/shift/alt
   canvas}` rows; **or**
2. Move `dispatch_button_chord` earlier so a user-bound chord pre-empts the hardcoded
   default ("table-first, hardcoded-fallthrough" precedence, like the keys now have).

**UX consequence:** Ctrl+RMB is already a feature (select instance + connected nets,
stopping at junctions), so rebinding it to zoom means relocating that feature to
another chord.
