# 2220 — After a run started in the ASE-L window, a key of the Waveforms window answers with the pointer on the plot and no click

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=3`

Item NA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
one card of the round's decision page, taken by the user on 10 December 2026 with its
recommendation (`older-after-a-run-the-keyboard-is-on-the-ase-l-window-and-no-key-of-the-waveforms-window-answers-until-the-plot-is`,
option `build`; first written down as finding F4 of item N1, issue 2161). Receipt:
`doc/claude/left_1915_batch/receipts/R12-NA-fix.md`. Suite:
`tests/headless/test_ase_viewer_keys_2220.tcl`.

**Taken on 11 December 2026 under the user's words of that evening, as the round's driver
passed them on ("keep following your recommendation on any decision point, but, be sure
to capture (so I can overrule if needed) those in a web-artifact"): it is a card of the
round's page of decisions and can be overruled there.** The owed rule
`viewer_keys_focus_elsewhere` STAYS OPEN with the user: this card builds one answer for
the frame of the ASE-L window and does not answer the rule, which is not cleared and not
touched. It comes out again by reversing the patch
(`git apply -R /home/analog/gbs15/R13/NA/N2-ready/N2.patch`: `ase::ui::viewer_keys` and
its one call at the end of `ase::ui::build`, two comments in `src/wave_viewer.tcl`), with
the suite and its two registration lines, the tip `ase-run-then-viewer-key-no-click` and
this file. (The patch is the card as it was taken in; the second repair pass of the item
changed `wviewer::key_door`, `wviewer::foreign_key` and `wviewer::key_filter` after it, so
that a key the viewer has no use for goes on to the session window: the receipt's
`## Second repair pass`. With the card out, that change does nothing: no toplevel carries
the tag.)

## What a designer did and saw

The strip's `N&>`, or Simulation > `Netlist and Run`, in the ASE-L session window. The run
ends and its plot is in the Waveforms window. The pointer is taken onto the plot and a key
of the viewer is typed with nothing clicked: Alt-Shift-D, `u`, Ctrl-G.

Nothing happened and nothing was said. The keyboard was on the ASE-L window, where the run
left it (issues 2121 and 2122: a run leaves the windows and the keyboard as they are), and
the key went there, where it means nothing. One click in the plot cured it.

Measured in the user's form (the bench `tb_bandgap`, Session > `Load State`, a run of about
13 seconds, 1366x768, the window manager openbox), where the keyboard is after a run:

| the run was started with | the keyboard after it | a viewer key, the pointer on the plot, no click |
|---|---|---|
| the strip's `N&>`, the Waveforms window there | the ASE-L window (its frame) | went to the ASE-L window: nothing |
| Simulation > `Netlist and Run`, the Waveforms window there | the ASE-L window | nothing |
| `N&>`, the run bringing the Waveforms window up | the ASE-L window (given back, issue 2121) | nothing |
| the run key (Ctrl+Alt+Shift+R) on the sheet | the sheet | answered (the sheet hands it on) |
| Tools > `Netlist and Run (ASE-L)` of the schematic window | the sheet | answered |
| `N&>` after a click on a row of the Outputs pane | the Outputs pane | went to the pane: nothing |

## What it does now

The ASE-L session window hands a viewer key on to the Waveforms window the pointer rests
in, as the schematic window does: with the keyboard on the session window (its frame, where
a run started with `N&>` or the menu leaves it) and the pointer in a Waveforms window whose
plot it has crossed, a key of the viewer is the viewer's. Ctrl-G switches its grid, `u` and `U` walk its
undo list, `f` fits, Alt-Shift-D with nothing selected says its sentence on the viewer's
status line. The keyboard is not moved and no window is raised.

A key typed while the keyboard is in the Temp entry, in a pane or in a form of the session
window stays there, whatever is under the pointer.

The session window's toplevel carries the binding tag every schematic canvas carries
(`ase::ui::viewer_keys`, called by `ase::ui::build`; `wviewer::key_door_attach`,
`wviewer::key_door`).

## Limits

- **The keyboard in a pane** (a row of Design Variables, Analyses or Outputs clicked before
  the run): the key stays with the pane, as before; one click in the plot is needed. Open 1.
- **While the pointer rests in the Waveforms window, a key typed on the session window's
  frame that a binding of the viewer takes is the viewer's and goes no further**, the
  session window's own Ctrl-w (close) included: it closes a tab of the viewer, or says
  there is only one, and the session window stays. By the rule of the schematic window;
  not pressed here.
- **A key the viewer has no use for goes on to the session window, as before this issue**:
  Tab takes the keyboard to the Temp entry, F10 reaches the window's menu, and so does
  every other key no binding of the viewer takes (`wviewer::key_door` stops a key on a
  toplevel only when `wviewer::foreign_key` found a binding that took it; a schematic
  window's road is as it was). Escape is the viewer's, as on the sheet.
- **The Simulation Log window and the other windows of a session** hand nothing on.
- **Which window gets the keyboard is the window manager's choice** (issue 2121, Limits).
  Measured off screen under openbox; a look on the user's own X server is owed.

## Open

1. With the keyboard in a pane of the session window (a row clicked before the run), a
   viewer key typed with the pointer on the plot stays with the pane. Options: leave (one
   click in the plot); or the panes hand a key on too, and then a Delete typed for a row of
   the pane while the pointer rests over the Waveforms window is the viewer's.
2. The owed ruling `viewer_keys_focus_elsewhere` (batch of 21 November 2026, item 03b)
   holds the sentence "keys typed in ASE-L, the Calculator or the Signal Browser's search
   box stay there". This issue changes it for the session window's frame. THE RULING IS
   STILL THE USER'S.
3. A look on the user's own X server: after `N&>`, the pointer onto the plot, Ctrl-G with
   no click.

## How it is checked

`tests/headless/test_ase_viewer_keys_2220.tcl`, registered for both arms: the run that
brings the Waveforms window up and a later run, Ctrl-G, Alt-Shift-D and `u` typed with the
keyboard on the session window and the pointer on the plot; the pointer elsewhere; the
keyboard in the Temp entry and in a pane. Rows K8 to K10 (the second repair pass): with the
keyboard on the frame and the pointer on the plot, F10 reaches a binding of the session
window (counted by a binding put there for the row: a posted menu is not driven off
screen), Tab puts the keyboard in the Temp entry, and Ctrl-G typed after them still
switches the viewer's grid with the keyboard where it was.
