# 2207 — Waveform Viewer: four small things of Graph > `Axes...`, the drag under the X axis and the pans

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=7`

Item V of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: two
cards of the batch's decision page, answered by the user on 2026-12-10 with their recommendation
(`four-older-small-things-of-the-viewers-axes-form-and-its-drags`, option `build`: "Build the
four"; `a-shift-wheel-notch-and-an-arrow-key-write-no-line-in-the-session-log`, option `build`:
"The pan writes a line, as a zoom notch does"; first written down as Open 4 and 5 of issue 2141,
Open 2 and 3 of issue 2142 and Open 6 of issue 2187). The second card is the first card's fourth
thing by another gesture: one repair, filed here; issue number 2237 is not used. Receipt:
`doc/claude/left_1915_batch/receipts/R12-V-fix.md`; probes and logs in `/home/analog/gbs15/R13/V/`.

## What a user did and saw

1. **Graph > `Axes...` dragged shorter cut its buttons.** The form could be made any size by its
   border; 60 pixels shorter, `OK` and `Cancel` ended 54 pixels under its lower edge. A refusal of
   several lines in a form held at a size did the same.
2. **A middle-button drag under the X axis of a `Log X` strip of a transient emptied the strip.**
   The drag under the X axis places the window along the run by where the pointer is. A transient
   starts at time zero, which has no place on a logarithmic axis; the engine laid the strip's width
   over the decades from ten to the minus 35th up to the run's end, and the window landed among
   them: from the whole run on the powers -23.3 to -21.7, from a box on 0.91 ns to 3.3 ns on -22.8
   to -22.2. The linear strips beside it showed the same span. `f` fitted them again.
3. **`Axes...` left up while its strip was deleted answered `OK` with `no such graph '2'`.** The
   form stays up while you work in the viewer. With the strip its box `Graph:` names deleted, `OK`
   wrote nothing, kept the form up and said the engine's word, which names nothing to do.
4. **A pan wrote no line in the session log.** A Shift-wheel notch, the keys Left and Right, the
   plain wheel, the keys Up and Down, a middle-button drag in a plot and one under the X axis moved
   the windows and wrote nothing, while every zoom wrote its line. A session log given again
   (Tools > `Replay action log...`) after a pan ended on other windows than the session had.

## What it does now

1. **The form has a smallest size**: the one it asks for when it comes up. It can be dragged wider
   and taller, not smaller, so `OK` and `Cancel` stay in view (`wviewer::axes_minsize`, set when
   the form is first shown). A form you sized by hand follows the tree's rule for a form whose
   rows come and go (issue 1925): its height is the larger of what you set and what the form asks
   for. It grows for a refusal's sentence, moving up where the screen leaves no room below, and
   goes back to the height you set when the sentence goes (`wviewer::axes_fit`; the first build
   of this issue showed one line of a sentence of five there). Where the screen has no room for
   the whole sentence, the sentence's row gives way and the row of buttons does not.
2. **The drag under the X axis of a `Log X` strip stays on the run.** Where the sweep starts at
   zero or below, the strip's width stands for the run from its first value above zero to its end,
   which is where `f` starts that strip. The same drag from the whole run now leaves the strip on
   the powers -9.66 to -8.06 (0.22 ns to 8.7 ns), from the box on -9.14 to -8.58, and the linear
   strips beside it on the same real span (`waves_callback()` in `src/callback.c`). The engine's
   drag is the same for a graph drawn on a sheet, which had the same fault (a logarithmic graph
   over a result from time zero landed on the powers -21.7 to -20.7) and has the same cure
   (-8.99 to -7.99).
   **A sweep with no value above zero** (a DC sweep of a negative supply, -5n to 0) has no place
   on a logarithmic axis at all: the drag under such a strip does no positioning and the window
   stays as it is, in the viewer and on a sheet. Before, xschem NEVER CAME BACK from the first
   motion of that drag: both ends of the sweep became the same power of ten, the division was by
   zero and the window written was not a number. That fault is older than this issue and was
   found by its second reading; no window that is not a finite number is written by this drag
   any more.
3. **`OK` for a strip that was deleted moves the form to a strip there is** and says
   `that strip was deleted: pick another in Graph:`. The box `Graph:` lists the strips that are
   left, the fields are filled again for the strip the form moved to, and NOTHING is written: what
   was typed was typed for the strip that is gone and goes to no other. Picking a strip in
   `Graph:` takes the sentence down; a range typed then and `OK` writes that strip and closes the
   form (`wviewer::axes_ok`, `wviewer::axes_moved`, `wviewer::axes_load`).
   **Where the strips changed and the form's number still names one** (a strip deleted ABOVE the
   form's strip gives the strips below it new numbers; a strip DRAGGED to another place does
   too, with the count of strips unchanged), `OK` writes nothing either, fills the fields again
   and says `the strips changed: pick the strip again in Graph:`. Before, the typed range went
   into the strip that took the number, a strip you did not name, with no word. The form tells
   it by the count of strips and by what its strip showed (its list of curves) when the fields
   were filled (`wviewer::axes_strip_shows`).
4. **Every pan writes one line**, as a zoom notch does, and is still no step of the undo:

   | gesture | the line |
   |---|---|
   | a Shift-wheel notch, the keys Left and Right | `wviewer::pan_x <session> up\|down <strip>` |
   | the plain wheel, the keys Up and Down | `wviewer::apply_range <session> <strip> {} {} <y1> <y2> pan` |
   | a middle-button drag in a plot, over the Y numbers, under the X axis | `wviewer::zoom_to <session> {<strip> {x1 <v> x2 <v>} ...} pan`, once, at the release |

   The wheel's and the keys' lines are the step itself, with the strip it resolved to; a drag's
   line holds the windows the drag ended on, for the strips and the axes it moved, as the strips
   read after it (an end of a logarithmic axis as `10^<power>`). The word `pan` at the end of a
   `wviewer::zoom_to` line is new: the windows are written as for a zoom and no undo step is taken,
   as the pan took none. A middle press let go where it was writes no line. A session of zooms and
   pans given again on a viewer built the same way ends on the session's windows, X and Y, strip
   for strip, and on its count of undo steps, with Graph > `Shared X Axis` off and on; measured in
   one xschem (the suite) and in a fresh one (`/home/analog/gbs15/R13/V/p2.tcl`).
   A third word that is neither `zoom` nor `pan` is refused:
   `wviewer::zoom_to: 'sideways' is neither zoom nor pan; leave the word out for a zoom, or write pan for the windows a pan ended on (no step of the undo). Nothing was changed.`

Rows: `tests/headless/test_wave_pan_line_axes_form_2207.tcl` (bands `V2207-A`, `V2207-1` to
`V2207-9`, `V2207-U`), registered on both arms; the bands that read the log (`V2207-4` to
`V2207-6`) run with the session log on (`tests/headless/run_suites.sh --logdir`). The two states
of band `V2207-8` that never came back before run each in a child xschem under `timeout`, so a
hang is a named red of its row.

## Limits

- **The form's smallest size is the size it asks for with no sentence up.** A form grows for a
  sentence, sized by hand or not; where the screen has no room for the whole sentence above or
  below the form, the sentence shows as many of its lines as there is room for.
- **A sweep with ONE value above zero lands as before**: its `Log X` strip shows `-35 .. -9` at
  the whole run, and the drag under its axis leaves the window among the powers below the run.
- **A middle CLICK under the X axis with no drag moves the window** (the place is the pointer's,
  on linear strips too, as before) **and writes its one line.**
- **The drag under the X axis only.** The
  middle-button pan IN a plot towards times below the run's first step still leaves the `Log X`
  strip behind (issue 2187, Open 5 and 7), and the box and the pan that hand a time window to a
  strip of another result are as they were (the same Open 5).
- **The form cannot follow its strip**: a strip has no identity beyond its place. The form tells
  that the strips changed by their COUNT and by WHAT ITS STRIP SHOWS, the list of its curves
  (Open 5). Two strips that show the same curves are not told apart: where such a strip takes
  the form's number, `OK` writes there.
- **The refusal is once, also where the form's number still names its strip**: a strip ADDED
  while the form is up, a strip deleted BELOW the form's strip, and a curve added to or taken
  from the form's own strip each refuse the next `OK` once.
- **After a refusal `Graph:` shows the strip the form now picked** (the strip worked on last,
  else the last one; after a strip was added that can be the new, empty strip), with that
  strip's fields, and a second `OK` writes THERE: pick the strip first, as the sentence says.
- In a viewer with no strip left `OK` still answers `no such graph '0'`: there is nowhere to
  move to.
- **One line per notch and per key**, as the zoom keys write: a key held down writes a line at
  every repeat.
- **A pan's line names strips by their number**, as a zoom's does: given again on a viewer with
  other strips it moves those, or is refused in the words of `wviewer::zoom_to`.
- **A middle-button drag that ends on a window whose two ends read the same number writes no
  line** (`wviewer::zoom_to` would refuse it); the windows stay as the engine left them.
- **A session log written before this issue holds no pan**: it replays as it did.
- **A session log that holds a pan's line is read only by a build that has this issue**: an older
  build stops the replay at a drag's line (`wviewer::zoom_to ... pan`: `wrong # args`).

## Open

1. **CONFIRM: where the drag under a `Log X` strip starts.** Built: the strip's width stands for
   the run from its first value above zero, the start `f` gives that strip, so the drag reaches
   every part of the run from any zoom. The card's words are "the strip's shown window as the base
   of the drag": read as "the window shown at the press is the start of the range", the drag could
   not go left of what the strip showed when the button went down; read as "the window shown now",
   the range moves under the pointer at every motion and the strip runs away to the left again.
2. **CONFIRM: the same cure on a graph embedded in a schematic** (band `V2207-7`). The engine's
   drag is shared by the Waveforms window and by graphs drawn on a sheet, and the fault was there
   too. The other way: the Waveforms window alone.
3. **CONFIRM: the Y pans write a line too** (the plain wheel, the keys Up and Down, a middle-button
   drag over the Y numbers). The cards name the pans of X; a session with a Y pan was not given
   again onto its Y windows either. The other way: the X pans alone.
4. **CONFIRM: what the lines are.** Built: the wheel and the keys write the step
   (`wviewer::pan_x`, `wviewer::apply_range ... pan`), as a zoom notch writes its step; a drag
   writes the windows it ended on, by `wviewer::zoom_to` with the new last word `pan`. The other
   way: a command of its own for a pan's windows.
5. **CONFIRM (built fail safe in the repair pass): a strip deleted above the form's strip.**
   `Axes...` on strip 1 of three, strip 0 deleted, a range typed, `OK`: the range went into the
   strip that took the number 1 (the same before this issue). Built: the form notes how many
   strips there were and what its strip showed when its fields were filled, and `OK` over
   another count, or over a strip of that number that shows other curves (a strip dragged to
   another place), writes nothing,
   fills the fields again and says `the strips changed: pick the strip again in Graph:` (a
   sentence of its own, since "was deleted" is not true where a strip was added). The other ways:
   as it was; or an identity for strips, so that the form follows its strip (a new thing in the
   viewer's model, not invented here).
6. **CONFIRM: the fields are filled again for the strip the form moved to**, so what was typed for
   the deleted strip is gone from the form; and picking a strip takes the sentence down. The other
   way: the typed values stay in the fields, where a second `OK` would write them into the strip
   the form moved to.
7. **CONFIRM: a form sized by hand grows for a sentence and goes back when it goes** (the rule of
   issue 1925, built in the repair pass). The other way: the form keeps the height you set and
   the sentence gives way (the first build: one line of a sentence of five in view).
