# 2183 — ASE-L: a tip wider than the screen wraps to the screen's width

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=1`

Item J of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`the-tip-over-the-save-options-cell-is-one-line-wider-than-the-screen` of the batch's decision
page, answered on 2026-12-10 with `repair` ("The tip wraps to the width of the screen") under
the user's words "just go with your recommendation for all". Found at the rehearsal of the
eleventh round's look cards (part b, F1), on issue 2129's own work. Receipt:
`doc/claude/left_1915_batch/receipts/R12-J-fix.md`. Suite:
`tests/headless/test_ase_tip_wraps_2183.tcl`.

## What a designer did and saw

Saves tab, `Add…`, `i(@m.x1[1].m1[id])`, `Save` ticked, Return. The row's `Save Options` cell
shows `not saved:` and the first words of the sentence that says why the row will hold
nothing (issue 2129); the whole sentence is the cell's tip. Hold the pointer over the cell:
the tip was ONE line, 2531 pixels wide (measured: `2531x24+0+381` on a 1920x1080 screen, row
J2183-U1 on the code before this issue). Its last quarter at 1920x1080, and nearly its last
half at 1366x768, was off the screen, with the second cure in it.

## What it does now

- The tip is given to the balloon in lines that fit the screen: line ends are put in at
  blanks, measured in the balloon's own font, so that no line is wider than the screen less
  a small margin (`ase::ui::tip_wrapped`, asked by `ase::ui::tip_show`). The sentence above
  comes up in 2 lines at 1920x1080 (`1795x44+0+361`, the pointer at 770,425) and in 2 lines
  at 1366x768 (`1327x44+0+361`), whole inside the screen, clear of the pointer, with every
  word of the sentence (row J2183-U1, run on both screen sizes). In the user's form (their
  start line on a scratch workarea, a copy of their settings, off screen under openbox):
  `1795x44+0+822` at 1920x1080 and `1327x44+0+510` at 1366x768, 2 lines, inside the screen.
- A tip that fits the screen is given as it is: one line, the size of its text, 20 pixels to
  the right of the pointer and level with it, as before (row J2183-U2, green before and
  after).
- Every tip of the ASE-L window that goes through `ase::ui::tip_show` is wrapped by the same
  rule: the cells of the panes and of the Saves tab, the segments of the status bar, the
  notes and hints armed with `ase::ui::tip_attach` (row J2183-W4: a cell, beside the
  pointer; a label, under the label).
- The path tip of the Results dialogs (`ase::ui::rsel_tip_show`: the full path of the row
  under the pointer) is wrapped by the same rule. A path has no blank: it is cut where the
  room ends, and the lines put together are the path (row J2183-W3).
- Where and when a tip comes up is not changed: `balloon_show` (`src/xschem.tcl`) is as it
  was and places the text it is given (near the pointer for a cell, under the widget for a
  label, pulled back on to the screen, clear of the pointer).

## Rows

`tests/headless/test_ase_tip_wraps_2183.tcl`, both lists. Red on the code before this issue
(the suite with a copy of that source folder as `XSCHEM_SHAREDIR`): J2183-G1, W1, W2, W3 (no
such proc), W4 (the balloon was handed one line), U1 (`{1 0 0 1 1}`: the tip not inside the
screen, one line). J2183-U2 is a guard. Without a display only G1 runs (the text is answered
as it is); one `skip:` line names the others.

## Limits

- **The tips of the ASE-L window only.** The other tips of the program (the main window's
  status bar, the file browser, the Results Display Window, the Waveforms window) go to
  `balloon_show` directly and are as they were: a tip wider than the screen there is still
  one line, pulled back to the screen's left edge.
- **Wrapped to the SCREEN's width, as the card says**, not to a narrower column: a long
  sentence is two or three long lines.
- **A tab** in a tip of the ASE-L window becomes a blank, before the line is measured (the
  balloon draws a tab wider than the font measures it, so a tabbed line that measured as
  fitting was drawn wider than the screen; rows J2183-W5, W6, the repair passes of 11
  December 2026). A tip that held a tab so reads with blanks, also when it fits; no tip of
  the ASE-L window is known to hold one.
- The lines are measured in the font the balloon draws in (`fixed`). A session with no
  display has no tip and the text is answered as it is (row J2183-G1).
- The rendered tip is driven by a row only where the pointer can be put over the table (a
  private X server does this; the row prints a `skip:` line where it cannot).

## Open (the user's to decide)

1. **A look is owed**: driven off screen at 1920x1080 and at 1366x768 under openbox; the
   tip's picture on the user's own screen has not been seen (issue 2129, Open 4, is the same
   look).
