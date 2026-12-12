# 2161 — Waveform Viewer: one key keeps only the strips of the selected waveforms

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=4`

Item N1 of the twelfth round of the batch `doc/claude/left_1915_batch/`: the user's own wish
of 10 December 2026, the first of the round. The receipt is
`doc/claude/left_1915_batch/receipts/R12-N1-fix.md`; the probes, logs and the rehearsal of the
look card are in `/home/analog/gbs15/R12/N1/`.

## What the user asked

"Waveform Viewer : give me a shortcut (Ctrl-Shift-D is fine if available) that works as : if
one (or more) waveforms is selected (nothing selected? then do nothing)), then when user
presses the shortcut, leave only those strips hosting the selected waveforms and delete
everything else (why? sometimes, user is interested in only one waveform that gets plotted
automatically based on setup. So, she just hits Run button and now waits and deletes the
clutter easily to focus on the waveform of interest)"

Ctrl-Shift-D was taken (Graph > `Clear SubWin`). The user then chose the key: "use
Alt-Shift-D if it is available (concern - we want chord to fit one hand easily ...). If
Alt-Shift-D already taken in Waveform Viewer, then use Ctrl-Alt-D".

## The key: Alt-Shift-D, and how it was shown to be free

Measured with real key presses in a viewer window before anything was changed
(`/home/analog/gbs15/R12/N1/probe_key_today.before.log`), with stock settings and with the
user's (`src/cadence_style_rc`), the same answer in both:

- **Alt-Shift-D did nothing in a viewer.** No shortcut of the viewer matched it, the viewer
  hands no key with Alt on to the editor, and Tk's own Alt handling found no letter in the
  viewer's menu bar. The same with Caps Lock on, and for Alt-d without Shift. So the key is
  **Alt-Shift-D**, the user's first choice.
- The fallback, Ctrl-Alt-D, was **not** free: in a viewer it was already Clear All (a
  shortcut matches a key that carries more modifiers than it names, and Ctrl-D is Clear
  All), and Clear All makes no undo step. It was not needed as this issue's key. It no
  longer clears: see "Ctrl-D with Alt is no key of the viewer" below.
- On the schematic window the user's settings give the same chords jobs of their own:
  Alt-Shift-D is ASE-L's Plot Difference and Ctrl-Alt-D writes or follows the location
  note. Both are shortcuts of the schematic window, not of the viewer, and both do after
  this change what they did before it (rows N2161-D).

## What it does now

In a Waveform Viewer window, **Alt-Shift-D**, or Graph > `Keep Selected Only` (the entry
shows the key and stands right above `Clear SubWin`):

- **Every strip of the tab in view that holds no selected waveform is taken away. A strip
  that holds at least one selected waveform stays whole**: its other waveforms stay too. The
  strips that stay keep their order, the X and Y windows they showed (a zoom is kept), their
  markers and their selection.
- **A strip nobody zoomed stays automatic.** The key writes no X or Y window into a strip
  that stays, so the next run, read into it, is shown whole, also when it is longer or
  higher than the one before. (Graph > `Delete...` wrote the windows of the strips it
  left, and such a strip then showed a longer run cut off where the old one ended:
  measured in `/home/analog/gbs15/R12/N1/logs/probe_pin.log`, and the reason the removal
  goes as `Close SubWin`'s does. Since issue 2221 a delete goes that way too.)
- **Nothing selected: nothing changes**, and one sentence says so and names the cure, on the
  viewer's status line and in the Command window:
  `Keep Selected Only: click a waveform first`
- Every strip holds a selected waveform: nothing changes, and the line reads
  `Keep Selected Only: nothing else to remove`
  A key held a moment too long ends on this line too: its first press took the other
  strips away (the one undo step), and each repeat finds a selected waveform on every
  strip that is left (row N2161-K, the key held).
- **`click a waveform first` comes down once it has been followed**: the click that leaves
  a waveform selected takes the sentence off the status line. A click on an empty place of
  the plot selects nothing, and the sentence stands (rows N2161-P).
- Both are short on purpose: a viewer as it opens on a 1366 pixel screen is 683 pixels wide,
  and the sentence stands there together with the pointer's readout (row N2161-P, run at
  1366x768 and at 1920x1080).
- **One press is one undo step.** `u` gives every strip back with its waveforms, its zoom
  and its markers; `U` takes them away again. A press that changed nothing makes no step.
- **The next run plots the setup again, and selects nothing.** A strip the setup made goes
  like any other, and the plot of the next run brings the setup's strips back as they were
  (row N2161-R). The run's plot also drops the selection, so the waveform is clicked again
  at every run: run, click the waveform of interest, Alt-Shift-D, each time. That is the
  use the user described.
- **A strip a saved state brought of its own does not return at a run.** It is not one of
  the setup's outputs and a run does not plot it: once the key took it, `u` gives it back
  and the next run does not (measured on the bench of the look card).
- **Only the window with the keyboard, and only its tab in view.** A selected waveform in
  another tab or in another viewer window does not count, and neither is changed.
- With several sub-windows, a sub-window none of whose strips holds a selected waveform goes
  with its strips.
- **The target strip** (the marked one): when it stays it is still the target. When it goes,
  the target is the strip that took its place: the next strip left below it, or the last
  strip left when there is none below.
- **The session log** gets one line per press that removed something,
  `wviewer::keep_strips {<the strips that stay, by number>} <viewer>`. The strips are
  named by number, so a replay keeps the same strips whatever is selected when it runs, and
  ends on the same strips (row N2161-L4). A press of the key that changed nothing writes no
  line. A pick of the menu's entry that changed nothing writes the entry's own command,
  `wviewer::keep_selected_strips <viewer>`, as every menu pick that logged nothing does
  (`menu_invoke_logged`); a replay selects no waveform, so that line changes nothing there
  either (rows N2161-L5 and L6).
  `wviewer::keep_strips` is a command of its own: typed, it keeps the strips it is given.
- Ctrl-Shift-D is still `Clear SubWin`, Ctrl-D still Clear All, Ctrl-Alt-Shift-D still the
  editor's dimming switch.

## Ctrl-D with Alt is no key of the viewer

In the user's settings Ctrl-Alt-D is the location note of the sheet (`bind .drw
<Control-Alt-Key-d>` of `src/cadence_style_rc`), and it is the fallback key the user named
for this issue. Pressed while the pointer rested over a Waveforms window it was the
viewer's Clear All: every strip gone, and Clear All makes no undo step.

- **A press of Ctrl-D that carries Alt takes no strip away in a viewer.** It does there
  what a key with no shortcut does: nothing. With the keyboard in the plot, and with the
  keyboard left in the schematic window while the pointer rests over the plot (the user's
  road); with stock settings and with the user's; with Num Lock on (rows N2161-C, and
  N2161-D with the user's settings).
- **With Caps Lock on, no strip goes either, and the two chords change places** by the
  viewer's older rule of the letter as typed (issue 1769): Ctrl and Alt and the D key
  with NO Shift types the capital and is the editor's dimming switch, as before; the same
  three WITH Shift types the lower-case letter and is the press that does nothing now
  (it was Clear All). The rows press the form with Shift; row N2161-K presses both.
- **Ctrl-D alone, Graph > `Clear All`, Ctrl-Shift-D and Ctrl-Alt-Shift-D are as they
  were** (rows N2161-C and N2161-K).
- **The location note on the sheet is as it was**: with the pointer over the sheet,
  Ctrl-Alt-D runs it once (row N2161-D). With the pointer over a viewer it does not run,
  as before: the viewer takes every key typed in that state.
- How: `wviewer::install_default_binds` binds three sequences that name the Alt, so that
  they are the closer match for such a press, to a script that only lets the key go on. A
  settings file that binds one of the three on the viewer's tag itself keeps its own.
- **A settings file that binds Ctrl-D on the viewer's tag itself keeps what it had.** The
  three sequences are installed only beside the default of Ctrl-D; where the settings
  bind `<Control-Key-d>` themselves, a press that carries Alt runs the settings' own
  script, as before this issue (row N2161-C, the settings file).
- That Clear All makes no undo step is not changed here.

The key is the viewer's wherever a viewer key is: with the keyboard in the viewer's plot;
with the keyboard on the viewer's window and the pointer over its plot; and, as for every
key of the viewer, with the pointer resting in the viewer's window while the keyboard was
left in the schematic window. In that last state the user's Alt-Shift-D did not start Plot
Difference before this change either (the viewer took the key and had no use for it).

## Limits

- The sentence of a press that changed nothing stands on the status line until the next
  edit of the viewer that makes an undo step, or the next `u` or `U` that shows something:
  the rule of the word `u: nothing to undo`. `click a waveform first` comes down earlier,
  at the click that selects a waveform; `nothing else to remove` has no such click and
  stands by the rule alone.
- **A viewer dragged narrower than the sentence.** Where a viewer was made too narrow for
  the sentence and the pointer's readout together, the readout stays while the pointer
  rests on a waveform and the sentence is not on the status line at all: it is in the
  Command window alone (the status line's older rule, `wviewer::status_fits`). A viewer as
  it opens on a 1366 pixel screen is wide enough; one dragged to 400 pixels is not (row
  N2161-P, the narrow viewer).
- **After a run the keyboard is on the ASE-L window.** No key of the viewer answers from
  there, this one included: with the pointer over the plot and no click, Alt-Shift-D
  changes nothing and says nothing. A click on a waveform (the way to select it) puts the
  keyboard on the plot, so the user's road, run, click the waveform, Alt-Shift-D, works;
  the press with nothing selected says its sentence only once the plot was clicked. Found
  by the rehearsal of the look card (measured for this key; by the code it is so for every
  key of the viewer, whose door stands on the schematic windows only). Not changed here.
- With Caps Lock on, the chord is still Alt and Shift and the D key (as Alt-Shift-P is).
  Caps Lock with Alt and the D key and no Shift is not this key.
- With Caps Lock on, Ctrl and Alt and the D key with NO Shift is the editor's dimming
  switch, as it was (issue 1769: with Caps Lock on that press types the capital). It takes
  no strip away.
- A form left up on a strip the key takes away (Graph > `Axes...`): the form stays up and
  its `OK` answers `no such graph '<n>'` and changes nothing, exactly as after Graph >
  `Delete...` of that strip. That is issue 2142's open thing; it is not cured here and not
  made worse (row N2161-F).
- The dialog of Graph > `Delete...` left up while the key takes strips away: the dialog
  stays up with the rows it read when it opened, and its `OK` then deletes by those
  numbers. With its first row picked that is "graph 0", which is now the strip the key
  kept: the viewer is left with no strip (one undo step, `u` gives it back). The same
  happens when the strips under the dialog go by any other way. The dialog acts by the
  numbers it read; not cured here and not made worse.
- **Beside issue 2187 (the wheel and the arrow keys where a sub-window holds two scales;
  the join of the two, 11 December).** Nothing had to be changed. The strips the key leaves
  are strips like any other for a step: where a logarithmic and a linear strip are left in
  one sub-window, a Shift-wheel notch, a Ctrl-wheel notch, the keys Left and Right and
  View > `Zoom In` step the strip under the pointer and hand its
  window to the other, either way of the pointer, with Shared X off and on; a kept strip
  of another result (a noise result beside the transient) stays apart. The strip under the
  pointer is the one that lies there AFTER the key: the strips are laid out anew, and a
  pointer that rested over the fourth of four strips is over the second of the two that
  are left, without being moved. The key itself is no step of X: every kept strip stays
  on the window it showed, so a strip that stood apart before the key stands apart after
  it. `u` brings the strips back on their windows and a step after it hands again; the
  key typed between two Ctrl-wheel notches of one burst ends the burst (the second notch
  is an undo step of its own). In the session log the key's line names the strips that
  stay and a notch after it names its strip by the number it has after the key; the two
  lines given again end on the same windows. Rows `K2187-J1` to `K2187-J7` and `K2187-JL`
  of `tests/headless/test_wave_wheel_two_scales_2187.tcl`.
- The trace highlights (the `9` key) are no part of an undo step anywhere in the viewer:
  the highlight of a strip that went does not come back at `u`.
- A viewer with no display does not exist; the command typed without one answers nothing
  and says `wviewer: no waveform viewer window to keep the selected waveforms' strips in`.

## Open

1. **CONFIRM: the strip stays whole.** A strip that holds a selected waveform keeps its
   other waveforms too (built, the driver's ruling of the user's words "leave only those
   strips hosting the selected waveforms"). The other reading: only the selected waveforms
   stay and the unselected ones of a kept strip go too.
2. **CONFIRM: your Plot Difference key, with the pointer over the Waveforms window.**
   Alt-Shift-D is the user's Plot Difference on the schematic window. With the pointer
   resting over a Waveforms window, also when the keyboard was left in the schematic
   window, the chord is the viewer's key now; before, it did nothing there (Plot
   Difference never started in that state). A waveform selected earlier is all it takes
   for strips to go; one `u`, the pointer still there, gives them back. Built so because
   every key of the viewer goes by the pointer. The other way: the key answers only with
   the keyboard in the viewer (after a click in it), and would be the one key of the
   viewer that does not answer by the pointer.
3. **CONFIRM: a press with a selected waveform on every strip says a sentence**
   (`Keep Selected Only: nothing else to remove`). The user's words name the sentence of
   "nothing selected" alone. Built because a press that shows nothing says so everywhere
   else in the viewer (issue 1971). The other way: that press is silent.
4. **CONFIRM: Ctrl-Alt-D does nothing in a Waveforms window.** It was Clear All there
   (with no undo), and it is the user's location note on the sheet. Built: a press of
   Ctrl-D that carries Alt takes no strip away in a viewer; Ctrl-D alone is Clear All as
   before. The other way: leave Ctrl-Alt-D as Clear All in a viewer.

## How it is checked

`tests/headless/test_wave_keep_selected_2161.tcl` (in both lists of the regression): the key
with real key presses, nothing selected, one and two strips kept, every strip selected, a
waveform selected by a real click, the zoom, `u` and `U`, the target strip, two sub-windows,
the markers, Shared X, a strip nobody zoomed and a longer run after the key,
another tab, another window, the menu's entry, a run before and after, the form left up,
the sentence in view, the sentence coming down at the click that follows it, a viewer
dragged narrower than the sentence, the key held, a Ctrl-click across two strips, Ctrl-D
with Alt in its five forms (the keyboard in the plot, and left in the schematic window),
the session log and its replay, and the user's settings with the two schematic keys. The
key beside the steps of issue 2187 (the wheel and the arrow keys on the strips it leaves):
bands `K2187-J1` to `K2187-J7` and `K2187-JL` of
`tests/headless/test_wave_wheel_two_scales_2187.tcl`. The viewer's guide (`doc/waveform_viewer_guide.html`, its table of keys) has
the key's row, and a tip-of-the-day question (`wv-keep-selected-only`) teaches it.
