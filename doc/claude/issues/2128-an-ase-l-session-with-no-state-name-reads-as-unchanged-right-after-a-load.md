# 2128 — An ASE-L session with no state name reads as unchanged right after a load; Quit asks `Save State?` only after a change by hand

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item J of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`quit-asks-save-state-for-a-state-that-was-only-loaded`, option `clean-after-load`; first
written down as defect card O3 of item Y of the tenth round). Receipt:
`doc/claude/left_1915_batch/receipts/R11-J-fix.md`; probes and logs in `/home/analog/gbs15/R11/J/`.
Suite: `tests/headless/test_ase_load_reads_unchanged_2128.tcl`.

## What a designer did and saw

Tools > `Launch ASE-L` on a bench, then Session > `Load State` and a saved state. Nothing is
changed by hand. The session window's title ended in `*` right after the load, and File >
`Quit Xschem` asked `Save State?`:

`The simulation setup of “bench” (ASE-L window 1), which has no state name yet, has unsaved changes.`

with `Yes`, `No`, `Cancel`. Session > `Close` asked the same, and a second Load State asked
`Discard unsaved edits of this session and load ...?` although there were none. Measured on
the code before this change (rows J2128-W1, W4, W5: the title ends in `*`, one question at
Quit, one at Close, the box at the second load).

Why: Load State puts the chosen file's content into the session
(`ase::ui::do_load_state_from`). A session that Launch ASE-L opened has no state file of its
own, so what "unchanged" was measured against (`saved`, read by `ase::session_dirty`) was
still the blank setup of the launch.

## What it does now

- **A session with no state name reads as unchanged right after a load.** When the whole load
  has ended well, the loaded state becomes what the session is measured against
  (`ase::session_loaded`, called last by `ase::ui::do_load_state_from`). The title has no `*`
  (it still says `(unsaved)`: the session has no state name), File > `Quit Xschem` asks no
  `Save State?` for it (the main window's close button goes the same road, `quit_xschem`;
  that door is read here, not driven), Session > `Close` and the session window's own close
  button (one proc, `ase::ui::close_request`, which row J2128-W5 calls) close it without a
  question, and a second Load State loads without the box about unsaved edits.
- **After a change of the SETUP made by hand it asks, as before** (an analysis, a variable,
  a row, the temperature, the run directory: what the session window's panes and forms
  write): the title ends in `*`, and Quit asks `Save State?` once, in the words above. A
  change taken back reads as unchanged again, against the state that was loaded.
- **Work in the Waveforms window alone is not such a change** (a zoom, a curve added or
  taken away by hand, the plots a run draws anew): the title gets no `*` and no door asks.
  So it has always been for a session WITH a state name: the mark of a changed session
  (`ase::session_dirty`) compares the setup, and the Waveforms window's part enters the
  state only when Save State writes it (`ase::ui::viewer_snapshot`). Before this issue a
  loaded session with no state name asked at every door, so work done there was asked
  about by accident; now it reads like a session with a state name. A Save State keeps
  that work; Session > `Close`, the close button, File > `Quit Xschem` and a second Load
  State let it go without a question (the reader's probes, in the user's form: Limits). Issue 2052's rule (a session changed after its `No` is
  asked about again) is as it was.
- **A session that WAS changed and then loads another state** still gets the box
  `Discard unsaved edits of this session and load <library>/<cell>/<state>?`; `OK` loads, and
  the session then reads as unchanged.
- **A load that fails leaves the session as it reads.** A file that cannot be read loads
  nothing. A load that raises on its way (after the state was taken: the panes, the viewer)
  never reaches the mark, so the session reads as changed.
- **A second session window** is not touched: Quit after a load in the first asks about a
  second, changed session alone, by its own name.

## Rows

`tests/headless/test_ase_load_reads_unchanged_2128.tcl`, both arms. Without a window: the
load into a session with no state name (M1), a change and its taking back (M2), a session
with a state name of its own (M3: changed, as before), a file that is not there (M4), a load
that raises half way (M5), the mark itself (M6). On a display, with the real browser and the
real boxes: the card (W1), a change by hand (W2), the changed session's load and its box
(W3), the unchanged session's second load (W4), Session > `Close` (W5), a second session
window (W6).

## Limits

- **After a mere load, work done by hand in the Waveforms window is closed, quit and loaded
  over without a question** (above). Measured in the user's form by the second reader: one
  wheel notch over a strip, or a curve added, or `Netlist and Run` alone, then Session >
  `Close`, File > `Quit Xschem` or a second Load State: no box, where the code before asked
  `Save State?` or `Discard unsaved edits ...?`. Making the doors ask the Waveforms window
  too would change every session, also one with a state name, and needs a choice of which
  gestures count: it is the user's (the receipt's confirm card C5), and is not built.
- **The title carries `*` between the load's start and its end**: the mark is the last step
  of the load (`ase::ui::do_load_state_from`), so on a slow load (a Waveforms window that
  opens) the title can read `(unsaved) *` for a moment; nothing is asked meanwhile.
- **A session that has a state name of its own** (opened from a saved state, or saved once)
  and loads ANOTHER state's content still reads as changed, with `*`, and Quit asks: its
  content is not what its own file holds, and `Save State` (prefilled with its own name)
  would write the other state's content over that file. That is the rule Load State was
  built with, and it is left (Open 1).
- `Session > Revert` is no menu entry; the scripting entry `ase::ui::revert_state` goes back
  to what the session is measured against, which after a load into a session with no state
  name is now the loaded state, not the blank setup of the launch.
- Export for Optimizer's record of the session (`dirty` in its `meta`) follows: `0` right
  after such a load, where it was `1`.
- A state written before this change loads as it did; nothing in a state file changed.

## Open (the user's to decide)

1. **A session with a state name that loads another state's content** (Limits, first point).
   Kept as it was: `*` and the question at Quit. The other ways: it reads as unchanged too
   (the bar then says `State: <its own name>` over another state's content, with no mark),
   or the window takes the loaded state's name.
2. **A look is owed**: driven off screen on a scratch bench with the real browser and the
   real boxes; the user's own eyes on their own screen have not seen it.
