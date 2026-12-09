# 2052 — An ASE-L session that changed after its No is asked about again by the same Quit

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item J of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`session-changed-after-no-at-save-state-is-not-asked-about-again` of the batch's decision page,
answered by the user on 2026-12-08 with `ask` (issue 1998, Limits and Open 2). The receipt is
`doc/claude/left_1915_batch/receipts/R10-J-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/J/`.

## What a user did and saw

Two ASE-L sessions with unsaved changes, File > `Quit Xschem`: `No` at `Save State?` for the
first, `Yes` for the second. The form `Save State` of the second holds no grab; the first
session changed under it (a temperature typed in its window), then `OK` in the form: xschem
ended, and the change of the first session went with its `No`, with no second question. A
sheet in the same place was asked about a second time since issue 1998.

Why: `quit_ask_all` kept a list of the sessions answered `No` and never looked at them again.

## What it does now

What a session is at its `No` is noted (its state as Session > `Save State` would write it).
When the last question is answered Quit looks again, and a session that is no longer what it
was at its `No` is asked about a second time, with the box `Save State?`:

`Simulation state “ngspice_state1” of “bench” (ASE-L window 4) has changed since you answered No for it.`

`Save changes before closing?`

`Yes` opens the form `Save State` for it, `No` drops its changes, `Cancel` ends the Quit with
every window, tab, session and autosave file as it was. It holds at the close button of the
last window too (it takes Quit's road).

Asked about once, as before: a session in which nothing changed after its `No`, and one whose
change was taken back again before the look (it is what the `No` was given for).

Outside a Quit the box reads as ever (`... has unsaved changes.`).

Procs: `quit_ask_all` (src/xschem.tcl); `ase::ui::close_ask_each`, `ase::ui::askclose_words`,
and the new `ase::ui::askclose_mark`, `ase::ui::askclose_no_stands` (src/ase_window.tcl).
Suite: `tests/headless/test_session_asked_again_2052.tcl` (both arms; the boxes on a display).

## Limits

- "Changed" is what Session > `Save State` writes: the session's state. A change that the
  state does not hold (a window moved, a pane resized) is not one.
- A session whose state is changed by something else than a hand between its `No` and the
  look (a run of that session that ends meanwhile and notes its results) is asked about a
  second time as well, with the same sentence.
- A session closed and opened again under the same state name during the Quit is compared by
  its state: asked about again only when it differs from what the `No` was given for.
- A session that keeps changing look after look ends the Quit at the bound of its looks, with
  the line issue 1978 gave that case.

## Open (the user's to decide)

1. The sentence of the second question (`... has changed since you answered No for it.`, as
   for a sheet); the alternative is the first question's own sentence.
2. A change taken back is not asked about; a sheet in the same case is (its count of edits
   moved). Left as it is: the session's content is what was answered.
