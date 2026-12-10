# 1930 — Waveform Viewer: a logarithmic axis takes and shows the values themselves, and with Shared X on an X typed for any strip moves every strip that shares it

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=9`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the
user on the afternoon of 2026-12-06 and built in its fourth round. Both are about Graph >
`Axes...` of the Waveform Viewer and the commands that do the same from the keyboard. They
settle Open 8 and Open 9 of issue 1927; what that issue settled otherwise holds (`OK` with a
change is one undo step, an end that is not typed stays where the strip shows it, nothing
typed moves nothing, a field emptied makes that end automatic, an axis whose fields were
not touched keeps its window). The engine (`src/draw.c`, `src/callback.c`) is not touched.
Receipt: `doc/claude/left_1915_batch/receipts/W1-fix.md`.

## Part A: a logarithmic axis counted powers of ten

**What a user did and saw.** On a Bode plot (a strip with Log X) Graph > `Axes...` read `0`
and `6` for a sweep of 1 Hz to 1 MHz, and 1 kHz to 1 MHz had to be typed as `3` and `6`.
`1k` was refused with a sentence about powers of ten (the third round), and a plain `1000`
gave an empty strip. The tick labels of the axis and the readout under the pointer showed
the values all along (`10k`, `100k`, `1MEG`; `x: 26.56k`): only the dialog and the typed
commands spoke in powers.

**The user's answer.** "A logarithmic axis takes and shows the values themselves. `1k` and
`1meg` on a frequency axis, in the dialog and in the typed commands; zero and negative
limits are refused there. A plain `3` then means 3 Hz, not 1 kHz: saved states keep
working, a habit or a script that types powers does not."

**What it does now.**

- **The fields of an axis with Log ticked hold values**, with suffixes as on a linear
  axis. X min `1k`, X max `1meg`, `OK`: the strip shows 1 kHz to 1 MHz. A plain `3` is
  3 Hz. Log Y works the same way (`2` and `10` are 2 and 10).
- **The dialog opened again shows the values**: `1e3` and `1e6` after `1k` and `1meg`,
  `3` and `300` after those. The spelling is the viewer's own: a value from a thousandth
  up to a thousand is written out (`20`, `0.5`), any other as `<mantissa>e<exponent>`
  (`1e3`, `2.5e-9`). Inside a zoom the fields read the values of the two ends on screen
  with all their figures, up to seventeen (`5.616200450361345e3`). (Since issue 1942 a
  field holds eight figures, more only where eight cannot tell the two ends apart; an
  end nobody typed is still handed on as the stored number.)
- **An end nobody typed is not moved by the conversion.** A field that still says what
  the dialog put in it is handed on as the stored number itself, so X max typed alone
  inside a box leaves X min on the text the strip held; the dialog opened and `OK`
  pressed ten times moves nothing and is no step (rows LX4, LX5). That holds also for
  an end whose value cannot be written so that it reads back as the same end: ten to a
  power and the logarithm of that are not inverse to the last bit for every number
  (about one stored end in fifteen of a search; row LX5b uses one).
- **Zero and negative limits are refused** and the dialog stays up: `X min: '0' cannot be
  a limit of a logarithmic axis, which has no zero and no negative values. Type a value
  above zero such as 1, 1k or 1meg, or leave the field blank for an automatic axis.` A
  limit that is not finite is refused with the sentence of any axis. The sentence of the
  third round about powers of ten is gone.
- **The typed commands take values too**: `wviewer::axes_apply <token> <strip> {x1 1k x2
  1meg}`, `wviewer::apply_range <token> <strip> 2k 200k {} {}`, `wviewer::zoom_to <token>
  {<strip> {x1 5k x2 50k}}`. A plain number typed by hand in the Command window is a
  value there (`x1 3` is 3 Hz); in a command that is read from a file it is the power, as
  it always was (see "The session's log"). A zero or a negative end is refused by each in
  one sentence:
  `wviewer::axes_apply: x1 '0' cannot be an end of a logarithmic axis, which has no zero
  and no negative values; give a value above zero such as 1, 1k or 1meg. Nothing was
  changed.`
- **The Log tick and limits in one `OK`**: the limits have the unit of the axis AFTER
  that `OK`. Log X ticked with `1k` and `1meg` typed: 1 kHz to 1 MHz on the logarithmic
  axis. Log X unticked with `10` and `500k`: 10 to 500k on the linear one. The fields
  are values on either scale, so nothing has to be converted by hand.
- **The Log tick alone** (the fields not touched) keeps the stored range as the window
  it was: 10 to 500k on a linear axis is 10 to 500k on the logarithmic one, and back.
  Before, the stored numbers stayed and were read in the other unit (a linear 1 to 1e6
  became 10 to 10^1000000; the powers 1 to 4, unticked, became 1 to 4). A stored end
  that has no place on a logarithmic axis (zero or less) becomes automatic. This also
  cures the second reader's note T2 of issue 1927 (Log X ticked and X min emptied left a
  linear number in the model of the logarithmic axis).

**What is stored did not change.** The model of a strip, its rect and a saved state hold
the ends of a logarithmic axis as powers of ten, as before; only the doors that take or
show text convert. So a state or a session saved before this change comes back on the
same windows (rows LX14; a snapshot made by the viewer before the change, restored by the
one after: the same rect and model, and the dialog reads `100` and `1e5` for the stored
powers 2 and 5). The box zoom, the drag over the axis numbers, the wheel and Fit on a
logarithmic axis, and their undo steps, are as they were (the same windows, models and
depths before and after the change over a sequence of them; row LX15).

**The session's log.** The lines the viewer writes for a logarithmic axis name an end in
a marked form, `10^<power>`, the stored number itself: `wviewer::axes_apply <token> 0 {x1
10^3 x2 10^6}`, `wviewer::zoom_to <token> {0 {x1 10^3.6989700043360187 x2
10^4.698970004336019}}`. Given again, such a line ends on the same rect texts, model and
undo depth (rows LX12, LX16). The marked form can be typed, in the commands and in the
dialog.

**A log or a script written before this change replays as it was written** (the close
pass, after the second reader replayed a session of the build before and saw nine of its
ten steps land on other windows). Such a file holds, for a logarithmic axis, the power as
a plain number (`x1 2 x2 5` for 100 Hz to 100 kHz), and nothing in the line tells it from
the same words typed today. What tells them apart is where the command is read from:
- a plain number given for a logarithmic axis by a command that is being READ FROM A FILE
  (a session log given again with `source`, a script the user sources or passes with
  `--script`) is the power of ten, as it always was;
- the same words typed by hand (the Command window, a `--command` string) and the fields
  of the dialog are values;
- a value with a suffix (`1k`) and the marked form (`10^3`) mean the same everywhere;
- a file whose plain numbers are values says so once, `wviewer::log_plain_powers 0`;
- the first time in a file that a plain number is read as a power, one line says so, once
  for that file: `wviewer: old_session.log: '2' given there for an end of a logarithmic
  axis is read as the power of ten (100), as a session log or a script written before
  this version means it; the same number typed by hand is the value. Spellings that mean
  one thing everywhere: 10^2 for the power, a value with a suffix (1k). A file whose
  plain numbers are values says wviewer::log_plain_powers 0 first.`
Row LX16: a session of the build before (a Log tick, a dialog range, a box, `u`, a range
with a power below zero, Log Y with a range) given again from its file ends every step on
the windows it ended on then, to the last digit.

## Part B: Shared X Axis on, X typed for a strip that is not the first

**What a user did and saw.** With Graph > `Shared X Axis` on, the strips of a subwindow
follow the X of its first strip. An X range typed in the dialog of another strip moved
nothing on screen and was an undo step (since the third round), so the next `u` changed
nothing a designer could see. The range went into that strip's own model: when Shared X
was switched off afterwards, that strip came up on the typed range and the first strip
on the whole sweep. The dialog of such a strip read its own hidden numbers, not the
window on screen.

**The user's answer.** "X typed in any strip sets the X of every strip that shares it.
The strips of its subwindow move together. One undo step."

**What it does now.**

- X limits typed in the dialog of ANY strip of a subwindow set the X of that subwindow:
  every strip of it shows the typed window and keeps the Y it showed. One undo step; `u`
  puts every strip back exactly and `U` gives the change again.
- The dialog opened on a strip that is not the first shows in its X fields what the
  strip shows, the shared window, also when that strip stored another range for itself
  before Shared X was switched on; and an end typed alone there is an end of the shared
  window (rows SX12 to SX14).
- The confirmed rules apply to the shared axis: an end typed alone leaves the other end
  where the strips show it; a field emptied makes that end automatic for the subwindow
  (the axis is fitted); nothing typed moves nothing and is no step; both fields emptied
  inside a box fit the subwindow's X again.
- The Y fields typed in the same `OK` are that strip's alone.
- **Shared X switched off afterwards**: each strip still shows the window it just
  showed. The typed range is written into every strip of the subwindow, the first
  included.
- **The typed commands naming any strip** do the same: `wviewer::axes_apply` (one step),
  `wviewer::zoom_to` (one step; with Shared X on, an X window named for one strip is
  given to the strips of its subwindow the command names no X for, and the line it
  writes names them all), `wviewer::apply_range` (no step, as ever for that command).
- **Two subwindows**: the X typed for a strip of one subwindow moves that subwindow and
  not the other (row SX11). **Two viewer windows**: each has its own dialog, its own
  Shared X and its own undo, as before (row AX20 of issue 1927).
- **Log X and Shared X together**: the limits are values, as in Part A. A Log X tick
  given in the dialog of any strip goes to every strip of the subwindow with the X, as
  the Linear/Log choice of the axis menu already does.
- **A logarithmic and a linear strip in one subwindow** (after landing; until issue 1942
  Graph > `Split Strip` on an AC plot gave the new strip a linear X beside the
  logarithmic one; since then such a subwindow is one made on purpose). The
  typed range reaches every strip in THAT strip's own unit: X min `1k`, X max `1meg` typed
  in the dialog of either strip shows 1 kHz to 1 MHz on both, the logarithmic strip
  storing the powers 3 and 6 and the linear one 1e3 and 1e6; the dialog opened on either
  afterwards reads `1e3` and `1e6`. One step; `u` and `U` put both strips back and
  forward exactly. One end typed alone and an emptied end go the same way. A value that
  cannot stand on a logarithmic strip of the subwindow (zero or less, typed for the
  linear strip) refuses the `OK` as a whole and nothing moves: `X min: '0' cannot be a
  limit of strip 0, which shares this X (Shared X Axis is on) and is logarithmic: such
  an axis has no zero and no negative values. Type a value above zero such as 1, 1k or
  1meg, or leave the field blank for an automatic axis.` The typed commands do the same
  (`wviewer::axes_apply: x1 '0' cannot be an end of strip 0, which shares this X and is
  logarithmic: ...`). As it landed, the first cut wrote the typed strip's NUMBERS into
  every strip: typed for the linear strip, the logarithmic one got 1e3 and 1e6 as powers
  and went blank (found by the rehearsal of the look steps). The same hand-over of the
  window, not the numbers, now holds when Shared X is switched on and after `u` and `U`
  (`wviewer::shared_graphs`, `wviewer::sharedx_keep`, `wviewer::x_unit`): before, a
  linear strip below a logarithmic first strip showed the powers as values (`0 .. 12`
  for a sweep to 1e12), on the build before this round as well. Rows MX1 to MX11.
- **Shared X switched on while the strips show different X windows** is not changed:
  the strips take the window the first strip shows, each keeps its own stored one, and
  switching Shared X off gives each its own back.

## Rows

`tests/headless/test_wave_axes_dialog_1927.tcl` (in both lists of
`tests/run_regression.tcl`). LG (both arms): the conversion and its spelling
(`wviewer::log_pow`, `wviewer::log_val`), the reader of an end (`wviewer::log_read`), what
the fields read (`wviewer::axes_shown`), what a change comes to on a logarithmic axis and
with a Log tick (`wviewer::axes_judge`), the windows of a typed zoom, and
`wviewer::axes_apply` under Shared X with its callees replaced by recorders. LX (display
arm): the real dialog and the three commands on strips with Log X and Log Y. SX (display
arm): Shared X on, the dialog of the strip that is not the first, the three commands, two
subwindows.

Rows of issue 1927 that stated what this issue changes, brought along: AJ6 and AX28 (a
suffix refused on a logarithmic axis; AX28's place is taken by LX1 to LX11), the third leg
of AJ1 (an end the change does not name, with a Log tick), the model leg of AX29 (under
Shared X the range is in every strip of the subwindow).

## Limits

- **"Read from a file" is the script language's own notion** (`info script`; measured
  with `/home/analog/gbs15/R4/W/is_a.tcl`). A file given with `--script`, a file sourced
  from the Command window or from another file, a proc of that file called while the file
  is being read, and a timer or a binding that fires while a file is still being read
  (the file called `update` or waits): a plain number is the power. A `--command` string,
  a proc that a file defined and that is CALLED BY HAND later, and a timer that fires
  once no file is being read: a plain number is the value. So a helper proc of the
  user's own that types plain powers means them while its file runs and means values
  when it is called from the Command window afterwards; write `10^3` or `1k` in it, which
  mean one thing in both.
- **What is typed in the Command window is typed by hand at every moment** (the third
  pass): also while a script that was sourced sits in the event loop (it waits for a run
  or a window). Before, `x1 3 x2 6` typed there during such a wait was 1 kHz to 1 MHz
  with no word (the second reader's S1). The Command window and the Execute TCL dialog
  mark what they evaluate (`typed_mark_on`, `typed_by_hand` in `src/xschem.tcl`); a
  `source` typed there is a file again while it is read (row LX17). Not covered: the
  prompt of the terminal xschem was started from (the script language's own, in C) and
  commands piped to xschem's standard input: there a plain number is a value, except
  during such a wait. And a file sourced from the Command window a second time while it
  is itself waiting reads its plain numbers as values.
- **An old log PASTED by hand into the Command window is values**: other windows on
  every step, and only a power of zero or less says anything (measured by the second
  reader, `/home/analog/gbs15/R4/Wv/second/logs/p2_g4wv.out`). Given with `source` it is
  right. `wviewer::log_plain_powers 1` typed by hand makes plain numbers powers for what
  is typed by hand, and stays so until `0` is typed.
- **The line about a file's plain numbers is said once for a file in a session**: the
  same log given a second time says nothing.
- **Steps whose `u` shows nothing, older** (measured by the second reader on this build
  and on the one before, `/home/analog/gbs15/R4/Wv/logs/la_*.out`, `lr.tcl`): limits
  typed the larger first that equal what the strip holds (one step, nothing moved; the
  same on a linear axis); and both fields emptied after one of them was emptied (the
  stored end leaves the model, the strip already showed the whole axis).
- **Under Shared X, `U` after X and Y typed in one `OK` fits the automatic Y of the other
  strips again** over the new X (`1.2 .. 1.4` where they showed `1 .. 2`). Older for the
  first strip; since this issue the other strips' X moves too, so it reaches them. With X
  alone `U` is exact for every strip (the reader's `sb2.tcl`, B6, both builds).
- **Shared X switched on in the middle of a session** is no undo step (older): `u` back
  past steps taken before it shows the strips on the first strip's X.
- **Inside a zoom the fields of a logarithmic axis are long**: up to seventeen figures
  (Open 1; settled by issue 1942: eight figures). An end typed AS the field shows it (the same text, or the same number in
  another spelling) is that end untouched; the same value typed at a command
  (`wviewer::axes_apply`) is converted, and for the ends described above lands one step
  of the last figure beside the stored one. The log's own lines use the marked form and
  do not.
- **One end automatic, the other fixed, is not shown as such** (issue 1927's limit): a
  stored zero that Log ticked makes automatic leaves the axis fitted whole, with the
  other end kept in the model.
- **The engine's own gestures in a subwindow with a logarithmic and a linear X, older**
  (measured on this build and on the Tcl before this round, `/home/analog/gbs15/R5/W/x1.tcl`,
  `logs/x1_old.out`, `logs/x1_new.out`): a right-button box writes the same numbers onto
  every strip, so the strip of the other scale is misplaced (a box on the logarithmic
  strip puts the linear one on the powers, `1.5 .. 2.7`; a box on the linear strip gives
  the logarithmic one `249814 .. 457294` as powers: blank). The same on both builds; the
  drag on the axis numbers is the engine's too and was not measured. `u` takes it back,
  and Fit shows both whole. NOT the same as before: the wheel's X zoom and X pan go
  through the stored range, so since the repair above the strip of the other scale
  shows the same window as the first (before, the first strip's numbers). Open 11.
- **`Split Strip` on an AC plot gives the new strip a linear X**, and the strip it was
  split from keeps Log X and gets its window stored (`0 12`). Older: the same on the Tcl
  before this round (`u2.tcl`, `logs/u2_old.out`). Open 10; settled by issue 1942: the
  new strip takes the axis kind of the strip it was split from.
- `wviewer::apply_range` takes no undo point, with Shared X as without (issue 1927's
  limit); the wheel's Y pan calls it.
- With Shared X on, the X each strip of the subwindow stored for itself before is
  replaced by the typed range (Open 6).
- The rows drive synthetic events on a private display. The card was also driven as the
  user starts xschem (`sky130A/run.sh` on the bench `test_ac` of `sky130_tests_ase`, its
  transient switched off in memory so that the viewer shows the AC result; nothing was
  saved), on 1920x1080 and on 1366x768.

## Open

1. **What a field of a logarithmic axis shows.** SETTLED by the user's answer of the late
   evening of 2026-12-06, built as issue 1942: eight figures in the field. As it stood: built: the value in the viewer's own
   spelling (`1e3` after `1k`), and inside a zoom all the figures of the value. The
   alternative: fewer figures there (six, say); the end nobody typed would still not
   move, because an untouched field is handed on as the stored number.
2. **A plain number in a file.** Built in the close pass: read from a file it is the
   power, so every session log AND every script written before this change keeps
   working; typed by hand it is the value. The answer's own words were "a habit or a
   script that types powers does not [keep working]": a habit does not, a script does.
   The alternative: values everywhere, and an older log or script lands on other windows
   unless it is given with `wviewer::log_plain_powers 1`.
3. **The marked form** `10^<power>` in the log's lines, and that it can be typed in the
   dialog too.
4. **The Log tick alone.** Built: the stored range stays the same window in the new
   unit. The alternative: the axis becomes automatic, which is what Linear/Log of the
   axis menu (a right click on the axis numbers) does today; the two doors now differ.
5. **The Log X tick under Shared X.** Built: it goes to every strip of the subwindow, as
   the axis menu's choice does. The alternative: that strip's alone, as before.
6. **What a strip stored for itself before sharing.** Built: an X typed under Shared X
   replaces it in every strip of the subwindow, so that switching Shared X off shows
   what the strips just showed. The alternative: each strip keeps its own, and switching
   off brings those back.
7. **`wviewer::apply_range` under Shared X** moves every strip of the subwindow and is
   no undo step. The alternative: refuse an X there, or take a step.
8. **A stored end that has no place on a logarithmic axis** (zero or less) when Log is
   ticked alone. Built: that end becomes automatic and the axis is fitted. The
   alternative: refuse the tick with a sentence.
9. **The words** of the new sentences (quoted above), and of the command
   `wviewer::log_plain_powers`.
10. **`Split Strip` on an AC plot.** SETTLED by the user's answer of the late evening of
    2026-12-06, built as issue 1942: the new strip takes the axis kind of the strip it was
    split from. As it stood (older, not built): the new strip comes up with a
    linear X beside the logarithmic one it was split from. The alternative: the new strip
    takes the axis kind of the strip it was split from.
11. **A box zoom or a drag on the axis numbers in a subwindow with a logarithmic and a
    linear X** (older, not built): the engine writes one pair of numbers onto every
    strip, which misplaces the strip of the other scale. The alternative: the viewer
    converts the window for such a strip after the gesture, as the typed doors now do.
    **Answered by issue 2141**: the engine hands each strip the window in that strip's own
    scale at a box, a pan and the drags (not at the viewer's own wheel and arrow keys).
