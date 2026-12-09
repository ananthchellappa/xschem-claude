# 2058 — The Command window's line for a point that did not start says `ase:` once

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-09 fix=taken open=0`

Item K of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`command-windows-line-for-a-point-that-did-not-start-says-ase-twice` -> `once`: "The Command
window's line says `ase:` once"). The receipt is
`doc/claude/left_1915_batch/receipts/R10-K-fix.md`; probes and logs are in `/home/analog/gbs15/R10/K/`.

## What a user did and saw

A point of a campaign did not start (its folder cannot be written; the simulator's file is not
a program). The Command window said, measured on the code before this change:

`ase: campaign shard-0001 did not start: ase: the run directory <…>/campaign/shard-0001 cannot be written: make it writable, or set another in Setup > Run Directory…`

and `ase: campaign shard-0001 did not start: ase: REFUSED — The file <…> is not marked as a program you can run. …`:
`ase:` at the head of the line and again in front of the reason. The lines in view (over the
status bar, above the table, in the Campaign form's note) said it once.

## What it does now

`ase: campaign shard-0001 did not start: the point's folder <…>/campaign/shard-0001 cannot be written: make it writable`

and `ase: campaign shard-0001 did not start: REFUSED — The file <…> is not marked as a program you can run. …`:
`ase:` once, at the head of the line, at both places that say it (`Re-run Point` and
`Run Campaign`; a folder that takes no netlist, and a run that its own checks refuse). The
words of the reason are those of issue 2057 where the folder is the cause.

How: the line leaves the reason's own `ase: ` off (`ase::campaign_reason_bare`, in
`ase::campaign_step`). The reason the product keeps for the windows
(`ase::campaign_nostart`) is as it was raised, so the lines in view read as before, with their
one `ase:`.

**What reads the line**: no suite and no window read the Command window's line with `ase:`
twice (looked for in `tests/` and `src/`); the suites that count lines with `did not start`
(`test_ase_campaign_1462`, `test_ase_number_readers_1941`) match the words and hold. In the
action log the line is a comment (`#! ase: campaign shard-0001 did not start: …`), so a replay
runs nothing for it.

## Limits

- A reason of several lines (a build's output) keeps `ase:` at the head of its further lines:
  each is a line of its own.

## Tests

`tests/headless/test_ase_campaign_nostart_ase_once_2058.tcl` (registered in both lists), with
the fixture `tests/headless/campaign_point_fixture_2016.tcl`. Rows O read what the Command
window is told and run on both arms. No tip-of-the-day question: the change is the look of one
line, and nothing a designer does differently.
