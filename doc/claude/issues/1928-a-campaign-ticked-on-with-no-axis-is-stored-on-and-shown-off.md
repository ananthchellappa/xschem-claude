# 1928 — A campaign ticked on with no axis is stored on and shown off

**STAMP:** `v1 claim=fixed tree=cd35ea035 stamped=2026-12-06 fix=taken open=4`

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
  axis. It is ticked again when the campaign has one." (`ase::ui::lbl_camp_cleared`).
- **A tick the user set is remembered while the form is open.** When the campaign has an
  axis again the box is ticked again as the user left it, and the note is the ticked
  campaign's own, refusals included. A box the user cleared stays clear. (The first cut left
  the box clear after the second `Add…`, with an empty note and `Run Campaign` live; the
  second reader showed that the form then reached by itself a state that took an untick to
  reach before, see Open 1.) `OK` with no axis still stores the campaign as off.
- **A bench already stored as on with no axes** (the form before this wrote that) runs once,
  as it always did, for every reader. The form shows it with the box clear and says: "This
  bench is stored with its campaign switched on and no axis. It runs once. OK stores the
  campaign as switched off; with an axis added first the box is ticked again." `OK` then
  stores what the form shows; `Cancel` and merely loading the state rewrite nothing.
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
the variable set by a script, what must not change, and (T7) the tick coming back with the
axis while a box the user cleared stays clear. Each reads the box and the note
after the click, what `OK` stored, and the form opened again.

Row GS4 of `tests/headless/test_ase_campaign_gui_1464.tcl` was written for the old form: with
no axis it expected the refusal of a seed to stand alone in the note. It now reads the
refusal as the first line with the sentence about `Add…` under it. Rows GR13 and GS5 empty
the list of axes by script with the box ticked and fill it again; they are as they were
(the tick comes back with the axis), with a comment that says why they still hold.

## Limits

- The words of the sentences are new and are the user's to change (Open 2).
- A bench stored as on with no axes is not repaired when it is loaded, only when the user
  presses `OK` in the form (Open 3).
- `Run Campaign` in the form was already greyed with no axis (no point to run) and still is.

## Open (the user's to decide)

1. **`Run Campaign` with the box clear** (older than this issue, the same on the build
   before; not changed here). As the second reader measured it on the user's bench
   (`/home/analog/gbs15/R3/Sv/logs/f_new.txt`, `f_old.txt`): axis `temp` as a design
   variable, values `1 2`. Box ticked: `Run Campaign` greyed, the note says `this bench names
   no run directory, so a campaign would build its shards in the directory every other cell
   shares` and `'temp' is not a parameter in this simulator, so sweeping it as a design
   variable would run every point at the same temperature and say nothing`. Box clear: the
   note is empty, `Run Campaign` is live; pressed, it ran `2 of 2 done — 2 ran, 0 failed`
   (21 s; 26 s on the build before) and wrote `campaign/index.tsv` with two shards in the
   shared simulations directory. Both refusals skipped. What a designer sees: a campaign
   that "worked", in the directory the form would have refused, sweeping nothing. To decide:
   whether `Run Campaign` may run a campaign whose box is clear at all, and that it gets the
   checks of a ticked one if it may.
2. **The sentences** quoted above.
3. **A bench stored as on with no axes is rewritten only by `OK` in the form.** Chosen so
   that loading a state or pressing `Cancel` never changes a state file. Other way: rewrite
   it when the state is loaded.
4. **The Campaign form opens 40 pixels taller** (`943x424`, before `943x384`, the reader's
   measure): the longer sentence for a campaign with no axis.
