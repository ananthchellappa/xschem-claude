# 1906 — A pick mode mixes its colours with the highlights that stood, and Select On Design colours no net

**STAMP:** `v1 claim=fixed tree=da17fbd26 stamped=2026-12-04 fix=taken open=2`
Asked for by the user on 2026-12-04, as a gap against Cadence ADE-L and one step past it:
"when we select signals to plot, we draw ellipses for terminals (pins) and highlight nets
(voltages). when we select signals to save, we draw ellipses for terminals but we are not
coloring the nets (which is what Cadence does). So, can you add the coloring of nets when
user is selecting nets for saving? Here, we want to be better than Cadence - we want to
save the prevailing (erstwhile, what it was at the time) highlights of nets BEFORE we
enter "the" mode (be it selecting for save or selecting for plot) - and remove all, and
now highlight/draw-ellipses one at a time (or multiple if user does multiple net select
using selection rectangle) and, when user exits this mode after being satisfied with
selection, we revert to the prevailing highlights. Actually, this is true only for
selecting for saving. For the plotting thing, there is no going back, because, after we
press ESC to exit select-to-plot mode, the waveforms get plotted, and we do want those
colors of the plots on the schematic. But, we start afresh from no highlight each time we
do Ctrl-4 - with ONE CAVEAT - if user does Ctrl-4 to enter select-for-direct-plot mode and
then presses ESC without selecting any to plot, then we DO RESTORE PREVAILING HIGHLIGHTS!"

This is also the answer to the ruling issue 1903 left open (whether Select On Design
should colour the nets and sources a session saves).

## What is built

- **Both modes start from a clear schematic.** Entering Direct Plot (Ctrl-4) or either
  Outputs flavour of Select On Design sets aside the highlights that stand -- the net and
  instance colours of every sheet of the window, its pin ellipses, and those of every
  other window of the same design -- and clears them. When there was anything to set
  aside, one sentence in the CIW says so and says when it comes back.
- **Select On Design colours what a click would take back.** A net and a source carry the
  colour of the saved pins' ellipses while the mode is up, exactly when their row carries
  the flavour's flags. What the session saves already shows from the moment To Be Saved
  is entered; a pick colours its net, a rectangle colours the nets it took, a second click
  uncolours. A bus shows the colour while any of its bits is picked; a wire of one of its
  bits shows it for that bit alone. On a block's sheet the nets are named as a click
  there names them, so a net that reaches the sheet above through a port shows on both.
  The sheet follows the Outputs pane: a row added, changed or deleted there shows within
  a moment.
- **Select On Design gives the highlights back.** When the mode ends -- ESC, another mode
  entered, the session window closed -- its colours go and the highlights are as they
  stood, on every sheet and in every window of the design.
- **Direct Plot keeps its plot's colours.** A plot leaves the colours of its picks on the
  schematic and lets the earlier highlights go. ESC with nothing picked puts them back.

Engine: `xschem hilight_snapshot [-clear]` hands the highlights of the windows of a design
over as one value, `xschem hilight_restore` puts them back from it, `xschem get
hilight_nets` says whether a window carries any (`hilight_snapshot()`,
`hilight_clear_design()`, `hilight_restore_snapshot()`, `hilight_fill_levels()`,
`unhilight_all_linked()` in `src/hilight.c`). Mode: `ase::ui::sod_hi_take`,
`sod_hi_saved`, `sod_hi_object`, `sod_hi_restore` in `src/ase_window.tcl`. Spec:
`doc/claude/specs/ase_l.md`, "The mode shows its own colours and nothing else".

## Choices made here, for the user to rule on

The request leaves these open. Each is a small change.

1. **What the session already saves is coloured at entry**, not only what is picked while
   the mode is up. The saved pins have shown their ellipses at entry since issue 1901,
   and a click on a saved net takes it back, which the sheet must show beforehand.
2. **One colour for "saved"**: the green of the saved pins' ellipses, for every net and
   source. The alternative is a different colour per net, as a plot has.
3. **A Direct Plot that draws nothing gives the highlights back**, as ESC with nothing
   picked does: operating-point results, a viewer that will not open, a picked results
   file that cannot be read, every picked trace refused by the viewer. The user's reason
   for keeping a plot's colours is that the waveforms are plotted; here none are.
4. **In To Be Plotted a net and a pin do not say the same thing.** A net is coloured when
   its row has Save and Plot, which is when a click takes it back. A pin's ellipse says
   the session asks for its current, with Save or Plot or through a measurement, as it
   has since issue 1901; so a pin whose row has Save alone shows an ellipse there and a
   click on it adds Plot. One rule for both would change what the ellipse has meant.

## What changed for what was there

- Direct Plot used to leave the highlights that stood on the sheet and add its own to
  them (issue 0153: "existing highlights are deliberately not wiped on entry"). They are
  set aside now.
- **A consequence of the request, not a choice:** Direct Plot appends to the viewer (the
  ruling of 2026-11-16), so the traces of an earlier plot stay in the viewer while the
  next Ctrl-4 that plots takes their nets' colours off the schematic.
- In the Outputs flavours a net and a source showed nothing. A pick whose colour the
  clear-all key took is not taken back by the next click but shown again
  (`ase::ui::sod_cue_lost`), as in Direct Plot; left alone, the colours come back within
  a tick of the mode's timer.
- A pin that carried Direct Plot's ellipse kept it through an Outputs flavour. It shows
  the saved mark while the mode is up and has Direct Plot's again afterwards.
- A highlight or a pin marker made while an Outputs flavour is up, by the user or by a
  script, goes when the mode ends: the windows of the design go back to what stood at
  its entry. While the mode is up it is left alone.
- A mode dropped because its window went used to say that the picks' colours stay until
  the highlights are cleared. The highlights are put back in the windows that are left,
  and the sentence says only how many traces were not plotted.
- `xschem unhilight_all` is unchanged; its body moved to `unhilight_all_linked()` so the
  mode's clear is the same clear without a line in the action log.

## Limits

- A pin's mark does not follow the Outputs pane while the mode is up (issue 1901); the
  nets' colours do.
- A window that shows a sheet above the one it showed when the mode was entered gets its
  highlights back as they stood; a net that was highlighted only on the lower sheet shows
  on the sheet above after the next descend and return, as it would without the mode.
- A row is its net's row when its expression is what a click writes, `v(<net>)` or
  `i(<source>)`. A row typed as a bare net name, a negated current or any other
  expression is not coloured, and a click on that net adds a row of its own, as before
  this issue. The tree's `tb_bandgap` bench has five such rows.

## Review

Two independent reviews before the gate, 2026-12-04, one of the engine and one of the
mode, each in a copy of the tree. Fifteen findings; none on the plain path of a pick and
ESC in one window. Repaired, each with a row:

- The put-back cleared a window of the design that the value did not name (a second tab
  on the same level). The value now covers every window of the design (row `E12`).
- Put back on a lower sheet than it was taken on, a net highlighted above did not show
  on the port of the sheet shown until the next descend (row `E10`).
- A window opened by a descend during the mode was cleared, or missed when it had gone
  back up; it gets what a window opened now would show (rows `H4`, `H5`).
- A value with a number that does not read was taken; the largest negative number took
  the editor down at the next draw (row `E5b`). The drill setting was lost (row `E11`).
- An ellipse tagged `save` that stood at the entry came back at every end (row `O14`).
- The sheet did not follow the Outputs pane, so a row added there took two clicks to take
  back (row `O13`). A net the user highlighted during the mode lost its colour at the
  next sheet change (row `O15`). A sheet above the session's design kept the colour the
  editor carried up (row `O16`).
- A plot of which the viewer refused every trace counted as a plot (row `OV37` of
  `test_wave_overlay_latest_1780`).
- Stale sentences in the spec, two proc headers and the quiz question.

Recorded as choice 4 above: the pin and the net in To Be Plotted.

A third review, of those repairs, the same day. Seven findings, repaired with a row each
where there is something to assert:

- The value kept a list of the windows that were open, to tell a window opened since. A
  tab closed during the mode gives its path to the next tab, which then counted as an old
  one and kept the mode's colours. The list is gone: every window of the design has a
  record, so one without a record is new (row `E14`).
- With the mode's own tab closed nothing was left to fill a new window from, and it kept
  the mode's colours. It is filled from the record (row `H6`).
- A pin of several bits on a net with no name was not coloured when the value came back
  on the block's sheet (row `E13`).
- A plot that draws nothing while another mode is entered under it would have put the
  highlights back over that mode (found by reading; row `P10`).
- The sentence of a dropped mode, a bound on two numbers, and the wording of "only its
  own colour": a highlight a script puts up in the saved layer's plain colour counts as
  the mode's.

## Tests

`tests/headless/test_sod_colours_1906.tcl` (registered, display arm): the engine (rows
E), Direct Plot (rows P), the Outputs flavours (rows O), a descend and windows of one
design (rows H). Rewritten to the new behaviour, in suites that pinned highlights or
markers surviving the mode's entry: `SM11a`, `SM11b` of `test_ase_sod_saved_marks_1901`;
`TPL6`, `TPL7` of `test_ase_terminal_pick_1724`; `T4`, `G4`, `PD1`, `PF1`, `PF2`, `P8d`
of `test_pin_marker_1724`; `TO8` of `test_sod_take_back_1903`.

## Open

1. **Ruling.** The four choices above. Owed ledger: `rule` 1906.
2. **Look debt.** The colours have been seen by suites only. Owed ledger: `look`
   pick_mode_own_colours_1906.
