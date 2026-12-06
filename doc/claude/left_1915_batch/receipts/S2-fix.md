# S2 — fix receipt: the box that switches a campaign on needs an axis (issue 1928)

Third round of the batch, item S2. Agent S, copy `/home/analog/g3s` (base `cd35ea035`), 6 December
2026. Probes and logs: `/home/analog/gbs15/R3/S/` (`p6.tcl`, `p7.tcl`, `logs/camp_*`). Nothing
committed. The user's choice on the card: "The tick needs an axis: with no axis the tick cannot
be set, and a sentence in the form says to add an axis first."

## What the user saw, and why

**Reproduced first, in the user's form** (their start line from the copy, a copy of their
settings in a throwaway HOME, Launch ASE-L, Load State `ngspice_state1`, Simulation >
`Campaign…`; clicks as Enter, press, release). Probe `p6.tcl`, before the change,
`logs/camp_before.txt`:

```
1 form opened: tick=0 box-state=normal axes=0 note={No axes yet. Without one this bench runs once, as it does today.}
2 the box clicked with no axis: tick=1 …
3 OK: sweep={enabled 1 axes {}} campaign_enabled=0
4 form opened again: tick=0 …
5 OK again: sweep={} campaign_enabled=0
8 the axis deleted with the box ticked: tick=1 … axes=0
9 OK: sweep={enabled 1 axes {}} campaign_enabled=0
```

**The cause.** Every reader asks `ase::campaign_enabled`, which answers off for a campaign
with no axes, and `ase::ui::campaign_dialog` sets the box from that answer. The writer,
`ase::ui::camp_form_state` (what `ase::ui::camp_ok` stores and `ase::ui::camp_run` reads), stored
the box as it stood; `ase::ui::camp_sync` never looked at the box, so `ase::ui::camp_axis_delete`
left it ticked over an empty table.

## What changed (`src/ase_window.tcl`)

- `ase::ui::camp_sync`: with no axis the box is disabled; a tick that is set then (the last
  axis has just been deleted, or a script set the variable) is taken off and remembered in
  `dlg(<key>,camp,cleared)` until the campaign has an axis again. With an axis the box is set
  to `normal` and nothing else is touched.
- `ase::ui::camp_note`: with no axis the sentence that names the cure is always there, last;
  above it the sentence that the box was cleared, when it was. It used to give way to a
  refusal of the seed.
- `ase::ui::lbl_camp_noaxes` (new words, built from the labels of `Add…` and of the box) and
  `ase::ui::lbl_camp_cleared` (two sentences: cleared by the form; stored that way).
- `ase::ui::camp_form_state`: never on with no axes.
- `ase::ui::campaign_dialog`: a bench stored as on with no axes opens with the `stored`
  sentence.

After the change, the same probe (`logs/camp_after.txt`): the box is `disabled` with no axis,
a click leaves `tick=0`, OK stores `sweep={}`; with the axis added the box is `normal`,
clicked `tick=1`; the axis deleted: `tick=0`, `disabled`, note = `"Run this bench as a
campaign" was cleared: a campaign needs an axis.` over the no-axes sentence; OK stores
`sweep={}`. Picture of the form with no axis: `logs/camp_noaxis_crop.png`.

**Decided here, and said in the issue:** `OK` in the form rewrites a bench stored as on with
no axes to what the form shows (off, or no campaign when there is no seed either); `Cancel`
and loading a state rewrite nothing. A script that writes the state itself
(`ase::session_update`) can still store on with no axes: stored as given, off for every
reader. There is no `ase::campaign_*` setter of the switch (the writers of `sweep` in
`src/ase.tcl` touch `point` and `index` only), so `src/ase.tcl` is unchanged.

## Rows

`tests/headless/test_ase_campaign_tick_needs_axis_1928.tcl`, new, 9 checks on the display arm,
3 without a display (one `skip:` naming T1 to T6); in `hcases` and `dcases`.

**Red first**, on the unrepaired code as for S1 (`XSCHEM_SHAREDIR=/home/analog/gbs15/R3/S/base_src`,
`ase_window.tcl` from `git show HEAD:`), both arms: `logs/red_1928_base.log` (`5 FAILED (4
passed)`), `logs/red_1928_base--nogui.log` (`1 FAILED (2 passed)`).

| row | what it reads | on the unrepaired code |
|---|---|---|
| N1 | `camp_form_state` asked by a script, the tick's variable set: no axis, an axis, the variable cleared | red: `{enabled 1 axes {}}` for the first |
| N2 | a bench stored on with no axes: `campaign_enabled`, refusals, notes, and what is stored | green: the readers already answered so (what must not change) |
| N3 | a campaign with an axis, stored on and off | green (what must not change) |
| T1 | no axis: the box, a click on it, the sentence, OK, the form opened again | red: `{0 1} {1 1} 0 0 {enabled 1 axes {}} …` |
| T2 | an axis added through `Add…`, the box clicked, OK, opened again | green (what must not change) |
| T3 | the last axis deleted with the box ticked | red: the box stayed ticked, no sentence |
| T4 | the bench stored the old way: the form, Cancel, OK | red: no sentence, box can be set |
| T5 | the variable set by a script and the form synced | red: `{1 1} 0 {enabled 1 axes {}}` |
| T6 | a seed typed with no axis; with an axis the box toggles and OK stores each side | green (what must not change) |

**Existing rows adapted** (`tests/headless/test_ase_campaign_gui_1464.tcl`; it went
`5 FAILED (159 passed)` on the display arm with the change, 164 green after):

- GR13's loop and the lines after it, and GS5: the script emptied `dlg(…,camp,axes)` with the
  box ticked, filled it again and expected the campaign still on. The form now takes the tick
  off with the last axis, so the script ticks the box again after it puts an axis back, as a
  user must. (GT2 and GT3b went red only as a consequence: GR13's second leg, no longer
  refused, ran a campaign and left its column in the index.)
- GS4: with no axis and a seed that is refused, the note was expected to be the refusal
  alone. It is now the refusal first and the sentence about `Add…` under it; the row reads
  both.

No other row of any suite changed.

## What was run (one at a time, low priority, `AUDIT_DISPLAY=private`), all `PASS`

| suite | display | no display |
|---|---|---|
| test_ase_campaign_tick_needs_axis_1928 | 9 | 3 (+1 `skip:`) |
| test_ase_campaign_gui_1464 | 164 | 78 |
| test_ase_campaign_1462 | 177 | 177 |
| test_ase_real_sim_1920 | 93 | 89 |
| test_ase_conv_gui_1460 | 105 | 45 |
| test_ase_converge_1459 | 77 | 77 |
| test_ase_effective_1442 | 102 | 102 |
| test_ase_events_1465 | 88 | 88 |
| test_ase_optexport | 70 | 70 |
| test_ase_run_seed | 14 | 14 |
| test_ase_rundir_1704 | 62 | 40 |
| test_ase_saved_results_1705 | 92 | 79 |
| test_ase_simwin_variant_1471 | 23 | 12 |
| test_ase_variant_1470 | 80 | 80 |
| test_ase_trnoise_1466, test_ase_window | 91, 392 | 91, 72 |
| test_startup_quiz, test_issue_stamp | 415, 102 | 330, 102 |

The new suite four times on the display arm (8/8 with S1's), once with `AUDIT_WM=none` and
once on 1366x768: pass. The full regression was not run.

Tip question: `campaign-tick-needs-axis` (topic `ASE-L campaigns`; a myth, answer false, so
the share of false questions that row A11 of `test_startup_quiz` asks for is kept). The
existing `campaign-no-seed` is still right. Spec: `doc/claude/specs/ase_l.md`, "The box that
switches a campaign on needs an axis (issue 1928)".

## Files

As listed in `S1-fix.md` (one `git status` for both items): for this item
`src/ase_window.tcl`, `src/startup_quiz_bank.tcl`, `doc/claude/specs/ase_l.md`,
`doc/claude/TEST_LESSONS.md`, `tests/run_regression.tcl`,
`tests/headless/test_ase_campaign_gui_1464.tcl`,
`tests/headless/test_ase_campaign_tick_needs_axis_1928.tcl`, the issue file and this receipt.

## Decisions that are the user's

1. The words of the sentences (quoted in the issue file).
2. A bench stored as on with no axes is rewritten only by `OK` in the form. Other: when the
   state is loaded.
3. After the last axis was deleted and another one added, the box stays clear until the user
   ticks it. Other: tick it again.

## New defect met beside the item (not cured)

**`Run Campaign` with the box clear and an axis in the table runs the campaign, without the
checks a ticked campaign gets.** `ase::campaign_refusals` and `ase::campaign_notes` answer
nothing for a campaign that is not switched on, so the form's note is empty and the button is
live. Probe `p7.tcl` (`logs/p7_run_unticked.log`; the same on the unrepaired code,
`logs/p7_run_unticked_base.log`): axis `{kind var name temp values {1 2}}`, box ticked: button
disabled, note `'temp' is not a parameter in this simulator, …`, `camp_run` answers `refused`;
box clear: button `normal`, note empty, `camp_run` answers `done` (it ran both points). Whether
`Run Campaign` should run a campaign whose box is clear at all is the user's to say; that it
skips the refusals then is a defect either way.

## What is left

Nothing of the item. The throwaway HOME of the probes was removed at the end; the share
directory of the unrepaired code (`/home/analog/gbs15/R3/S/base_src`) is kept for seeing the
reds again.

## Close pass (after the second reader, its finding 4: R4)

6 December 2026, on top of `af53cce37`, uncommitted.

**What the reader found.** My decision 3 (the box stays clear after an axis comes back) made
the form reach by itself a state that took an untick to reach before: box ticked, axis
deleted, another added: box clear, note empty, `Run Campaign` live, and there `Run Campaign`
runs without the refusals of a ticked campaign (the older defect; on the user's bench it ran
two points into the shared directory that the ticked box refuses).

**Changed.** `ase::ui::camp_sync` remembers a tick the user set while the form is open
(`dlg(<key>,camp,want)`, set when the form takes the tick off for want of an axis, cleared by
`ase::ui::campaign_dialog`). With no axis the box is clear and greyed with the sentence, as
before; when an axis is there again the box is ticked again and the note is the ticked
campaign's, refusals included. A box the user cleared stays clear (it can only be cleared
while there is an axis, and nothing is remembered then). A bench stored as on with no axes
opens with the tick remembered too, so an axis added in that form ticks the box. `OK` with no
axis still stores off (`ase::ui::camp_form_state`, unchanged). The two sentences of
`ase::ui::lbl_camp_cleared` say that the box is ticked again when the campaign has an axis.
The unticked `Run Campaign` itself is NOT changed; it is Open 1 of the issue, as the reader
measured it.

**In the user's form** (probe `p13.tcl`, `logs/r4_new.txt`, 1366x768): axis, box ticked:
`tick=1`, the note `this bench names no run directory, so a campaign would build its shards
in the directory every other cell shares`, Run greyed; the axis deleted: `tick=0`, box
greyed, the cleared sentence over the no-axes sentence; an axis added again: `tick=1`, the
same refusal in the note, Run greyed. The box cleared by the user, the axis deleted and added
again: `tick=0`, box can be set.

**Rows.** T7, new, in `test_ase_campaign_tick_needs_axis_1928` (now 10 checks on the display
arm): the tick comes back with the axis, the note says what the campaign will run, `OK`
stores it on; a box the user cleared stays clear through the same delete and add. Red on the
first cut: `{{0 0} {0 1} 0 0 1 {0 1}}` (`logs/red_cut1_test_ase_campaign_tick_needs_axis_1928.log`).
Rows GR13 and GS5 of `test_ase_campaign_gui_1464` follow: the lines that ticked the box again
by script are taken out, the rows are as they were before the issue, with a comment that the
tick comes back by itself. GS4 stays as adapted (the refusal first, the sentence about `Add…`
under it).

**Run again:** as in the table of `S1-fix.md`'s close pass: this suite 10 (display), 3 (no
display), also on 1366x768 and with no window manager; `test_ase_campaign_gui_1464` 164 and
78; `test_ase_real_sim_1920` 93 and 89; `test_startup_quiz` 415 and 330 (the explanation of
`campaign-tick-needs-axis` now says the box is ticked again when an axis is back);
`test_issue_stamp` 102 and 102.

**Decisions that are the user's now** (the issue's Open list): the unticked `Run Campaign`;
the sentences; a stored on-with-no-axes rewritten only by `OK`; the form 40 pixels taller.
The old decision 3 is gone.
