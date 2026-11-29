# 1786 — T1 lanes: what the review of the hand-off measured and left

**STAMP:** `v1 claim=open tree=182821d19 stamped=2026-11-28 fix=untried open=11 by=lanes-review`

`T1_LANES` (the display arm of the regression in a second process, commit `182821d19`) came
as a hand-off from the private tree on 2026-11-28. It was reviewed here before it was gated:
three lenses (the verdict, what the two arms share, the fences and the words), each re-read
by a second reader, with experiments on driver copies. What the review found and what was
repaired is in the commit after `182821d19`: a lost case that could be scored as a pass, a
wait with no bound, the `runs alone` declaration ignored for headless cases, a lane out of
step with its run, six rows that could not fail or did not exist, suites that wrote into
the other arm's directories, and `CLAUDE.md` over its size limit. This file lists what was
measured and LEFT. None of it changes a verdict in a default run of this tree today.

## 1. The stuck-lane bound reads the wall clock

`t1_lane_await` stops a lane whose record has not moved for `T1_CASE_TIMEOUT` + 140 s,
comparing `clock seconds` with the record's mtime. A system clock that steps forward by
more than that (a WSL2 guest after its host slept) stops a healthy lane, and every display
case left is a counted failure that says "recorded nothing". Produced by putting the
record's mtime back one hour; the real trigger was not produced. A one-lane run has no
wall-clock comparison. Cure by reading: count the run's own polls since the record last
changed. Row `VL16` is built on the mtime and would need to follow.

## 2. A suite listed twice in `dcases` is red with two lanes and green with one

The per-run log name is the suite's name, and the run scores it long after the lane wrote
it: the lane's second run of the suite rewrites the log the run has not scored yet. The
registered lists hold no duplicate. Cure by reading: refuse a duplicate at start.

## 3. Stdout no longer says which display case is running

With two lanes `Start X (display arm)` is printed when the run SCORES the case; the lane
prints `lanes: display arm ran X (exit N)` only when the case has ended. A long or hung
display case is named nowhere while it runs.

## 4. What a killed run, or a dead lane, leaves running

The lane stops before its next case; the case it was in runs on to its own end or timeout
on the lane's display. The case a dead lane was running does the same. Neither is
announced to a run started meanwhile (the lane has no `results.<pid>.log`), so "zero
live-peer lines" says less than it did. A killed one-lane run already left one such case.

## 5. Rows TD1 to TD12 of `test_t1_display_arm` are all pinned to one lane

Only TD8, TD10a and TD10b need the pin (measured: the rest pass with two). The default
configuration is held by TDL1 to TDL4 alone.

## 6. Row VL8 is a scan of two spellings

It flags `git ... status --short|--porcelain` and `find ... -newer`. Other ways to compare
the whole checkout are not seen, and `git -C <scratch repository> status --porcelain`
would be flagged. No registered suite compares the whole checkout today.

## 7. No row holds that the run waits for its lane to exit

`t1_lane_finish`: a fixture cannot see it from outside (the `exec` of a driver copy returns
only once the lane closed the shared stdout). Said in the header of section VL.

## 8. `t1_lane_is_mine` may answer 0 for a live process (not verified)

Seen once by the builder of the rows, right after a spawn: believed to be the instant
inside `execve` when `/proc` shows neither environment nor command line. In the driver the
first question comes after the first headless case. If it could happen there, the display
cases would be scored lost while the lane ran on.

## 9. Two hygiene rows watch a directory xschem does not start in

`test_calc_pick` (`pg_untitled_pre`) and `test_rdw_keys_1245` (`S1_ROOT0`) glob the
repository root for `untitled*`. Under T1 and `run_suites.sh` the startup directory is
another one, so by reading these rows cannot fail there; older than the lanes. They want
`test_startup_dir`.

## 10. The emergency-save sweep of `test_hier_pdf_links_1333`

It now leaves the directories that were there before it started. One that another run
makes for the same two cells while the suite runs is still deleted: the suite's children
do not say which directory is theirs (`test_suite_watchdog_1403` shows how:
`em_announced`, `em_reap`).

## 11. Three edges of the repairs themselves (their own review)

- In a lost-case or out-of-step block the driver's line stands AFTER the case's held-back
  `RESULT:` line, where every other block has `RESULT:` just above `Total num fail:`.
  No reader in `tests/` depends on the position.
- If the case's log can be neither opened nor created, `summarize_all` takes its "missing"
  branch and drops the driver's line: the block is still counted (1), but it says the case
  produced no log, not that the lane was lost. By reading.
- A place whose record line has vanished is reported as "the lane ran `` there ... the
  driver changed": counted, with the wrong cause named.

## Also measured, nothing to do

- The 67 suites registered in both lists, each run in both lanes at the same moment: the
  same verdicts. Their scratch directories carry the pid.
- A case that declares it runs alone runs on the headless arm's private display, with the
  run's HOME and startup directory, not on the display the rest of the display arm used.
- Display cases run slower beside the headless arm; nothing went red with the run pinned
  to two CPUs.
- A child that a display suite starts through a shell gets the working directory as `$PWD`
  again, whatever the lane handed its parent. Of the three display suites that do this,
  only `test_del_negative_arg` wrote there (repaired).
