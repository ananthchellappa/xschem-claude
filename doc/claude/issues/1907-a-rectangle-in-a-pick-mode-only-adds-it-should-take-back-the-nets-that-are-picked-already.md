# 1907 — A rectangle in a pick mode only adds; it should take back the nets that are picked already

**STAMP:** `v1 claim=fixed tree=2812f3cfe stamped=2026-12-05 fix=taken open=2`
The user, 2026-12-04: "The select for save and for direct-plot, where we added support for
selection rectangle - we DO want to be able to take-back using select as well. That is,
there are some currently selected (for save or plot, irrelevant) and user may draw another
selection rectangle and - now, those that WERE selected will be taken-back and those that
weren't will be added."

## What is built

In Direct Plot (Ctrl-4) and in both Outputs flavours of Select On Design, every net a
rectangle takes goes the way a click on it goes. Until now a rectangle only added (issue
1902) and only a click took back (issue 1903).

- **One rule for the click and the rectangle**: `ase::ui::sod_toggle`, called by
  `ase::ui::sod_click` for the object clicked and by `ase::ui::sod_rect` for each net of
  the rectangle. A net all of whose signals are picked is taken back
  (`ase::ui::sod_take_back`): in Direct Plot the trace leaves the queue with its colour
  and its cue; in an Outputs flavour the row goes back to what it was before the mode
  picked it, and a row that was saved before the mode comes back whole, its name with it
  and in its place, when the net is taken again. Any other net is added.
- **One rectangle may do both**, and the same rectangle drawn again leaves the queue or
  the rows as they were before the first.
- **A bus** follows the click's rule for the bits chosen in its dialog: all of them
  picked, they are taken back; only some, the rest is added and the sentence counts the
  others as picked already. Cancel leaves the bus out and toggles nothing.
- **One signal is toggled once in a rectangle**, however many of its nets name it: a bus
  label and a wire of one of its bits, two names the session's case mode folds into one.
  Without this the second net would take back what the first had just queued.
- **A picked net whose colour was cleared from the sheet** (`xschem unhilight_all`) is
  shown again and not taken back, as a click does it (`ase::ui::sod_cue_lost`). A
  rectangle used to pass such a net over without putting its colour back.
- **The colours** (issue 1906): Direct Plot takes the colour off with the trace
  (`ase::ui::dp_unqueue`); an Outputs flavour brings the nets of the rectangle in line
  with their rows (`ase::ui::sod_hi_sync`).
- **What is said**: the rectangle's one sentence counts both
  (`ase::ui::sod_rect_words`), for example `the rectangle took 3 nets: 2 traces queued,
  1 taken back — draw it again to put it back`; the prompt of a drag ends `(a picked one
  is taken back)` (`ase::ui::sod_band_words`); the mode's entry sentence reads `click a
  picked one again, or drag a rectangle over it, to take it back`
  (`ase::ui::sod_entry_gestures`).
- **As before**: nets only (a pin and a source are a click's); ESC with the button down
  cancels the rectangle, which now also means nothing is taken back; the difference
  flavour takes one net per click and no rectangle (`ase::ui::sod_takes_rect`): a drag
  there does what it did.

## Rows

`tests/headless/test_sod_rect_toggle_1907.tcl`, in both lists of
`tests/run_regression.tcl`: W1 and W2 (the sentences), T1 to T7 (Direct Plot: the same
rectangle twice, one rectangle doing both, a label and a wire of one net, one signal
once, a bus, a cleared colour, nets only), O1 to O4 (the two Outputs flavours, the rows
and the colours read from the engine's highlight table, the mode's last sentence), D1 (a
rectangle on a lower sheet, names measured from the session's design), G1 (real pointer
events; display arm). Rows R7, R8, R12, R12b, G4, G5 and G10 of `test_sod_rect_1902` were
rewritten from "a rectangle only adds" to the new rule, and the tip-of-the-day question
`direct-plot-take-back` was corrected; `pick-rectangle-takes-back` is new.

Added by the close of the stage: T5b (a picked bit of a partly picked bus is passed over
by a rectangle without a line of its own; seen red with the pass-over of
`ase::ui::sod_toggle` taken out). The empty-list guard of `ase::ui::sod_toggle` is gone:
no caller hands it an empty list (`ase::ui::sod_click` returns on no token,
`ase::ui::sod_rect` passes over a net of which nothing is left, and says so there).

## Limits

- The pane is told at once (`ase::ui::populate`, called by `ase::ui::sod_queue` and
  `ase::ui::sod_unqueue`); the suite counts that call and does not read the pane's
  widget.
- A net of a rectangle that is taken back prints its own CIW line as a click does, before
  the rectangle's sentence.
- In Direct Plot a net queued again after a take-back gets the first colour that is free
  then, which need not be the one it had (issue 1903's rule for a click).

## Open

1. Not put to the user, so not ruled: the two sentences the mode says when the ASE-L window
   was closed under it (`ase::ui::dp_gone_words`).
2. Three limits that stand and were not put to the user either: two tabs on one design keep
   the colour in the other tab after a take-back (issue 1903's); in To Be Saved a take-back
   on a row that has Plot and Save leaves the row with Plot; a row taken back in one mode
   and picked in the next comes back without its name.

## The user's rulings of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap):

1. The rectangle's sentence stays as built (card "What the CIW says after a rectangle").
2. The look is paid. The user did the steps of the cards "The rectangle takes back" and
   "A pick taken back, then Esc: no empty strip" on their own screen and answered "I see it
   as described" on both, with no note.
