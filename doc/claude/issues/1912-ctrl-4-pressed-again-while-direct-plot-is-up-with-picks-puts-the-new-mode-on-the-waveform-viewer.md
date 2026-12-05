# 1912 — Ctrl-4 pressed again while Direct Plot is up with picks puts the new mode on the Waveform Viewer

**STAMP:** `v1 claim=fixed tree=2812f3cfe stamped=2026-12-05 fix=taken open=2`
Found by the verifier of issues 1907 and 1908 (probe `pC_reenter.tcl`), on the plan's
interleaving "the mode ended by another mode instead of Esc". No words of the user's. The
tree before issue 1907 does the same.

## What was wrong

Direct Plot is up and nets are picked. Ctrl-4 is pressed again in the schematic. The mode
that is up is ended first (`ase::ui::select_on_design` calls `ase::ui::sod_end`), and its
end plots the queue: the Waveform Viewer opens or is raised, and the plot leaves the
viewer's window as the editor's current one. The new mode was then entered "on the window
the design is in", which Ctrl-4 takes to be the current window (`do_raise` 0, so that the
design window does not flash), and that was now the viewer: the mode was seized on the
viewer's canvas (`ase::ui::sod_canvas`). On the schematic ESC did nothing, a click picked
nothing, the plot's colours were not set aside, and the status line of the schematic
showed no prompt, while the mode was on record as up.

## What is built

`ase::ui::select_on_design` notes the current window before it ends the mode that is up
and makes it current again afterwards (`xschem new_schematic switch`), before anything is
read from "the current window". The rest of the entry is unchanged.

## What the user sees now (measured: probe `p1912.tcl`, row R1)

Ctrl-4, a rectangle round A and B, Ctrl-4 again:

- The two queued traces ARE plotted, as at any end of the mode: the viewer comes up with
  v(a) and v(b), and the CIW says "Direct Plot — 2 trace(s) queued".
- The new mode is up on the schematic, with an empty queue. The keyboard is on the
  schematic's canvas (read, not forced), so ESC typed next ends the mode.
- While it is up the colours of the plot just made are set aside, and the CIW says so
  ("the highlights that were on the schematic are set aside; they come back if the mode
  ends with nothing plotted"), then the mode's entry sentence.
- ESC with nothing picked: the colours of A and B come back. A pick and ESC: that plot's
  colours stay and the earlier plot's are let go (issue 1906's rule for any plot).

With the queue empty at the second Ctrl-4 nothing is plotted and the viewer is left as it
is (issue 1908), as before this change.

## Rows

`tests/headless/test_sod_rect_toggle_1907.tcl`, display arm: R1, by the real key on the
canvas (the Cadence profile's binding, made by hand as the test home has no profile).
Seen red: the suite run with the base build, and the statement that switches back taken
out in a throwaway copy.

## Limits

- Measured with the design in the main window's first tab and the tabbed interface on.
  A design in a second tab or in a window of its own was not driven.
- The viewer is raised by the plot and stays in front of the schematic if it covers it;
  nothing was changed about that, it is what ESC does too.

## Open

1. Not measured: Ctrl-4 again with the design in a tab that is not the first.
2. Not looked at on a screen: where the two windows stand after the second Ctrl-4.

## The user's ruling of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap): a second Ctrl-4 with picks queued, "Plot what is queued, then start again", as built.
The other choice was to drop them.
