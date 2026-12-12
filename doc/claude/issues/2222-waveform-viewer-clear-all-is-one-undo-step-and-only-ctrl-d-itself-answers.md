# 2222 — Waveform Viewer: `Clear All` is one undo step, and only Ctrl-D itself is `Clear All`

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=2`

Item NA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
one card of the round's decision page, taken by the user on 10 December 2026 with its
recommendation (`older-clear-all-in-the-waveforms-window-makes-no-undo-step-and-ctrl-d-with-super-or-altgr-held-is-still-clear-all`,
option `build`; first written down as findings F2, F3 and F5 of item N1, issue 2161, Open
4). Receipt: `doc/claude/left_1915_batch/receipts/R12-NA-fix.md`. Suite:
`tests/headless/test_wave_clear_all_undo_2222.tcl`.

## What a designer did and saw

**No way back.** Ctrl-D, or Graph > `Clear All`, empties the Waveforms window: one empty
strip is left. `u` pressed next brought nothing back; if anything had been edited before,
`u` took THAT edit back instead and the strips were still gone. Every other removal of the
viewer (a delete, `Close SubWin`, `Clear SubWin`, `Keep Selected Only`) can be taken back.
A slip of the key took every strip made by hand: an expression, a zoom, the markers.

**A stray chord.** The first batch of this round took Ctrl-D with Alt held away from `Clear
All` (issue 2161: it is the location note of the Cadence-style settings). Ctrl-D with
another extra key held was still `Clear All`: pressed in a real viewer with Mod4 (the Super
or Windows key) and with Mod5 (AltGr on most keyboard maps), plain, with Num Lock and with
Caps Lock, the four strips of the fixture became one empty strip at every press, with the
keyboard in the plot and with the keyboard left in the schematic window and the pointer in
the plot. A key binding answers a press that carries more modifiers than it names.

## What it does now

- **`Clear All` makes one undo step.** `u` gives the strips back as they stood: their
  waveforms, their markers, the waveform that was selected, and the window of a strip
  somebody had zoomed. A strip nobody zoomed comes back automatic, so a later, longer run
  is shown whole in it. `U` empties the window again. With an edit made before the `Clear
  All`, the first `u` gives back exactly what the `Clear All` took and the second takes the
  edit back.
- **A window that is already one empty strip** gets no step from a second `Clear All`: a
  `u` that showed nothing would be a step of nothing.
- **Only Ctrl-D itself answers.** With Mod4 or Mod5 held (and with Alt, since issue 2161)
  the chord takes nothing away and makes no step: the key goes on to whatever else binds
  it, which in a viewer is nothing. Num Lock changes nothing: Ctrl-D with Num Lock on is
  `Clear All`. With Caps Lock on the letter as typed decides, as for every chord of the
  viewer.
- **The capital too (the repair pass).** Ctrl-Shift-D is `Clear SubWin`, a key of its own;
  with Mod4 or Mod5 held it takes nothing away either, and so with Caps Lock on, where
  Ctrl and the D key with no Shift type the capital: until the repair pass that press with
  one of the two modifiers held cleared the target sub-window. Ctrl-Shift-D itself, with
  Num Lock or without, and with Caps Lock on Ctrl and the D key, is `Clear SubWin` as it
  was; Ctrl-Alt-Shift-D is the editor's dimming switch as it was, with one of the two
  modifiers held as well. With Caps Lock on too (the second repair pass): until it,
  Ctrl-Alt-Shift-D pressed with Caps Lock on and Mod4 or Mod5 held emptied the window
  (the server then gives the small letter, and the sequence of the Caps Lock chords,
  which names fewer modifiers, was chosen); one sequence for each of the two modifiers
  that names all five takes nothing away and makes no step.
- **A settings file that binds Ctrl-D on the viewer's tag itself keeps every chord it
  had**: the new sequences are installed only beside the default, as the Alt ones are.

The step is taken in `wviewer::clear_all` before the window is emptied (the selection and
the markers folded into the step, the windows the engine alone knew beside it:
`wviewer::step_holds_view`); the chords are in `wviewer::install_default_binds`. The line
of the session log is the one it was.

## Limits

- **What is outside every undo step of the viewer stays outside this one**: the waveforms
  highlighted with a colour are not marked again after `u` (the viewer's rule for every
  step, `wviewer::history_step`), and the plot mode, Shared X and the grid are not part of
  a step.
- **A session log written before this change** that holds a `Clear All` and then a `u`
  replays to another end: the `u` now takes the `Clear All` back, where in that session it
  took back the edit before it.
- **Mod3 is not looked at**: no key of an ordinary keyboard map is on it (Open 1).
- **Which keys of a keyboard are Mod4 and Mod5 is the X server's keyboard map.** Measured
  off screen with generated presses that carry the modifier bit; on the user's own X
  server a look is owed (Open 2). On Windows 10 and 11 the Windows key with Ctrl-D is the
  system's own chord (a new virtual desktop) and may never reach the X server.
- **The step takes one of the fifty places of the undo list**, as every step does: with
  the list full, the oldest step leaves one edit earlier than it did (measured by the
  second reader: 49 strips added, `Clear All`, one more edit, `u` to the end: 5 strips
  where the code before ended on 4).
- **The results an older run drew stay loaded while the step of the `Clear All` holds its
  waveforms**, as they do for every other step of the undo history (issue 1780). On the
  road Run, plot, `Clear All`, a newer run, plot, measured by the second reader: 1 result
  loaded before this issue, 2 now, and with five runs each plotted and cleared up to 3;
  `u` pressed twice after the plot from the newer run shows the cleared strips again,
  kept on the older run, each legend name ending in that run's time (before: an empty
  strip, nothing came back). No line of issue 1780 changed and none of its choices is
  built or changed here; whether the undo history keeps a run loaded is a choice of
  `rule 1780`, the user's, and this step follows what ships for every other step.

## Open

1. A press that carries Mod3 and Ctrl-D is still `Clear All`. Options: leave (it can be
   taken back with `u` now); bind it away too. Not built: the card names Super and AltGr.
2. A look on the user's own X server (the Windows one). Its steps, typed from the first
   line off screen in the user's form at 1366x768 (the two modifiers as generated
   presses):
   1. In a scratch copy of a workarea, start with the bench's schematic and
      `--norecent` (the rehearsal: `./sky130A/run.sh
      sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`).
   2. Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`, the state
      `ngspice_state1`; Simulation > `Netlist and Run`; wait for `Status: Ready`: seven
      strips stand in the Waveforms window.
   3. Take the pointer onto the plot of the Waveforms window and CLICK NOTHING. (Since
      issue 2220 a key typed after a run started in the ASE-L window reaches the
      Waveforms window with the pointer on its plot and no click: the keyboard stays on
      the ASE-L window and that window hands the key on. Should issue 2220 be taken out
      again, click on a waveform in the plot here.)
   4. Hold AltGr and press Ctrl-D: nothing is taken away. On Windows 10 and 11 the
      Windows key with Ctrl-D is the system's own chord (a new virtual desktop), so the
      step that can be pressed there is the AltGr one.
   5. Ctrl-D alone: one empty strip is left.
   6. `u`: the seven strips are back as they stood. `U` empties the window again, `u`
      brings them back.
   Only that keyboard map can say which modifier AltGr is there (it may arrive as Ctrl
   with Alt, the chord issue 2161 took away already; then step 4 holds by that issue).

## How it is checked

`tests/headless/test_wave_clear_all_undo_2222.tcl`, registered for both arms: the chords
with real key presses on the plot and on the user's road, Ctrl-D alone and with Num Lock,
a settings file's own Ctrl-D; the capital D with Mod4 and with Mod5 in every form a
server gives it, on both roads, and Ctrl-Shift-D itself; Ctrl-Alt-Shift-D with Caps Lock
on and Mod4 or Mod5 held, with Num Lock and without (band NA2222-F, the four key states;
it stands before the band that binds a settings file's own Ctrl-D, because binding nine
sequences again changes which one Tk chooses and hid the fault); the step by the menu's entry and by the key, `u` and `U`, a
zoom and a selection that come back, an edit before, a window already empty, the undo
list at its limit; with the
session log on, the line and a replay with `u`. Rows of three suites held `Clear All` to
the old way and turned: row AF3 of `tests/headless/test_wave_add_graph_undo.tcl` (its map
of the Graph menu said `Clear All` takes no undo point), the list `gx_exempt` of
`tests/headless/test_wave_grid.tcl` (rows GX1 and GX2: `Clear All` folds the strips now,
because its step holds what the fold reads), and the two rows `OV30 ...real u until ... is
back` of `tests/headless/test_wave_overlay_latest_1780.tcl` (they pressed `u` back across
a `Clear All` and landed one step further back; the `u` that crosses it now shows the
strips that stood before it).
