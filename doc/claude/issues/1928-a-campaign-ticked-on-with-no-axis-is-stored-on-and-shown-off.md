# 1928 — A campaign ticked on with no axis is stored on and shown off

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=3`

Item S2 of the third round of the batch `doc/claude/left_1915_batch/`. The user's answer of
6 December 2026 to the card about it: "The tick needs an axis: with no axis the tick cannot
be set, and a sentence in the form says to add an axis first." Receipt:
`doc/claude/left_1915_batch/receipts/S2-fix.md`; probe and logs: `/home/analog/gbs15/R3/S/`.

## What a user did and saw

ASE-L, Simulation > `Campaign…`, on a bench with no campaign. The box `Run this bench as a
campaign` could be ticked while the table of axes was empty. `OK` stored the campaign as on
with no axes. The form opened again showed the box unticked, and `OK` then stored it as off.
With an axis in the table and the box ticked, `Delete` on that axis left the box ticked, and
`OK` stored on with no axes again. All the while the form said "No axes yet. Without one this
bench runs once, as it does today." (Reproduced in the user's form before the change:
`/home/analog/gbs15/R3/S/logs/camp_before.txt`.)

## Why

A campaign counts as switched on only when it has an axis: that is what every reader asks
(`ase::campaign_enabled`), and the form reads its box from that answer when it opens. The
form's writer did not ask the same question: `ase::ui::camp_form_state`, the state `OK` stores
and `Run Campaign` reads, stored the box as it stood, and nothing looked at the box when the
last axis went. So the box could say on while the bench ran once.

## What it does now

- **With no axis the box cannot be set.** It is greyed and does not answer a click
  (`ase::ui::camp_sync`). The note under the table names the cure
  (`ase::ui::lbl_camp_noaxes`): "No axes yet. Press Add… to add one: "Run this bench as a
  campaign" can be ticked once the campaign has an axis. Without one this bench runs once, as
  it does today." That sentence is there whenever there is no axis, also under a refusal of
  the seed (it used to give way to one).
- **Deleting the last axis while the box is ticked clears the box**, and the note says so
  above that sentence: ""Run this bench as a campaign" was cleared: a campaign needs an
  axis." (`ase::ui::lbl_camp_cleared`). It stays until the campaign has an axis again. The
  box is not ticked again by itself when an axis comes back: the user ticks it.
- **A bench already stored as on with no axes** (the form before this wrote that) runs once,
  as it always did, for every reader. The form shows it with the box clear and says: "This
  bench is stored with its campaign switched on and no axis. It runs once; OK stores the
  campaign as switched off." `OK` then stores what the form shows; `Cancel` and merely
  loading the state rewrite nothing.
- **The scripted road.** `ase::ui::camp_form_state` never answers on with no axes, whoever set
  the box's variable, so the form's `OK` (`ase::ui::camp_ok`) and its `Run Campaign` cannot
  store it; a script that sets the variable and syncs the form sees the box cleared and the
  sentence. There is no `ase::campaign_*` setter of the switch. A script that writes the whole
  state itself (`ase::session_update`) can still store on with no axes: it is stored as given
  and counts as off everywhere, as the stored bench above.
- **Nothing changes for a campaign that has an axis**, nor for a seed typed before any axis
  (it is kept, with the campaign stored off).

## Rows

`tests/headless/test_ase_campaign_tick_needs_axis_1928.tcl`, registered on both arms. N1 to
N3 need no window: what the form's writer stores when a script sets the tick with no axis,
what the readers answer for a bench stored as on with no axes, a campaign with an axis as
before. T1 to T6 click the form: the box with no axis, with an axis added through `Add…`,
the last axis deleted with the box ticked, the bench stored the old way (Cancel, then OK),
the variable set by a script, and what must not change. Each reads the box and the note
after the click, what `OK` stored, and the form opened again.

Rows GR13, GS4 and GS5 of `tests/headless/test_ase_campaign_gui_1464.tcl` were written for the old form:
they emptied the list of axes by script with the box ticked, filled it again and expected
the box still ticked (GR13's second leg, GS5), or expected the refusal of a seed to stand
alone in the note with no axis (GS4). They now tick the box again after putting an axis
back, as a user must, and GS4 reads the refusal as the first line with the sentence about
`Add…` under it.

## Limits

- The words of the sentences are new and are the user's to change (Open 1).
- A bench stored as on with no axes is not repaired when it is loaded, only when the user
  presses `OK` in the form (Open 2).
- `Run Campaign` in the form was already greyed with no axis (no point to run) and still is.

## Open (the user's to decide)

1. **The sentences** quoted above.
2. **A bench stored as on with no axes is rewritten only by `OK` in the form.** Chosen so
   that loading a state or pressing `Cancel` never changes a state file. Other way: rewrite
   it when the state is loaded.
3. **After the last axis was deleted and another one added, the box stays clear** until the
   user ticks it. Other way: tick it again, since the user had ticked it before.
