# 1965 — Simulation > `Stop` stops the session's campaign; the form's `Stop` is live during `Re-run Point`; three older things of `Re-run Point`

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=12`

Three cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 and built in its seventh round (item K):
`stop-entry-during-a-campaign` (option `stop`), `rerun-point-cannot-be-stopped-by-hand` (option
`live`) and `rerun-point-three-older-things` (option `repair`). They come from issue 1946 (its
Open 8, 12, 14, 16 and 17). Receipt: `doc/claude/left_1915_batch/receipts/R7-K-fix.md`. Suite:
`tests/headless/test_ase_campaign_stop_entries_1965.tcl` (registered, both arms).

## What a designer did and saw

1. **Simulation > `Stop` during a campaign.** With a campaign running (Simulation > `Campaign…`,
   `Run Campaign`), Simulation > `Stop` in the menu of the ASE-L window (and the `!` button of
   its strip) said `ase: no simulation running for this session` in the Command window, under a
   status that read `Status: Running`. The campaign and its simulator went on. The same while a
   point was run again with `Re-run Point`.
2. **`Re-run Point` could not be stopped by hand.** While a point ran again, `Stop` in the
   Campaign form was greyed. The one way a hand had to stop it was to close xschem and answer
   `Stop it and close`.
3. **Three things of `Re-run Point`.**
   - A campaign ended with a failed point (`Status: Error`); that point was selected in Campaign
     Results and run again, and ended well. Campaign Results read `0 failed`; the ASE-L window
     still read `Status: Error` on red, with no sentence.
   - With a table on disk that has more points than the session's campaign (another session ran
     it, or the campaign was changed since), `Re-run Point` of a row past the campaign's last
     point said `ase: campaign has no point 1`: it counted from 0 where the table counts from
     1, and named no cure.
   - `Re-run Point` brought the schematic window forward, over Campaign Results: the line above
     the table and the buttons were covered while the point ran.

## What it does now

1. **Simulation > `Stop` stops what runs for the session**: a single run as before, the
   session's campaign, or a point of it that is being run again. It goes through the form's own
   `Stop`, so everything reads as after that one: the form's line says `stop asked` at once and
   then `stopped after 1 of 4 — 0 failed, 1 stopped`; the point under way is a stopped point
   (its row reads `-` in the index file and in Campaign Results, it is named in the index file's
   comment line `# stopped while it ran (shown as not run): shard-0002`, its log closes
   `=== stopped after … s ===`); the Command window is told `ase: simulation stopped, log: …`
   and `ase: the campaign was stopped: 1 of its 4 points ran, and shard-0002 was stopped while it
   ran: that point is shown as not run (-), not as failed`; the session window reads `Status:
   Ready` (`Status: Error` when a point failed before the stop). A campaign of the session that
   a script started (no form) is stopped the same way.
   In ANOTHER session's window the entry stops that session's own run only; with nothing running
   it says `ase: no simulation running for this session`, as before.
2. **The Campaign form's `Stop` is live while `Re-run Point` runs its point, and in reach.**
   An open form is brought in front and kept there as during a campaign (issue 1946): raised
   after the window the press brings forward and after a refusal said meanwhile, with the same
   limits (below). Campaign Results is raised above it, unless it would then lie over the form's
   `Stop`: there the form is the upper one. A form opened meanwhile has a live `Stop` too.
   The form's line reads `point 1 of 2 — running again` for that time, then `point 1 of 2 —
   running again   stop asked`. When the point has ended the line follows the table, in the
   words of a campaign's end: `stopped after 1 of 2 — 0 failed, 1 stopped` after a stop,
   `2 of 2 done — 2 ran, 0 failed` after a point that ran, `2 of 2 done — 1 ran, 1 failed` after
   one that failed.
   With the form closed, the line above the table of Campaign Results says for that time
   `Point 1 of 2 is being run again; to stop it pick Simulation > Stop in the session window, or
   press Stop in Simulation > Campaign…`, also through a repaint of the window (a pick of the
   Scatter's X or Y); when the point has ended it is the table's line again.
   A sentence that refuses another entry meanwhile names the form's `Stop`:
   `ase: a point of this session's campaign is being run again, so Netlist and Run starts nothing
   now: wait for it to end, or press Stop in Simulation > Campaign…, then press Netlist and Run
   again`. The stopped point reads as every stopped point does: its row is `-`, Campaign Results
   says `1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -).`, the Command window is
   told `ase: shard-0001 was stopped while it ran again: that point is shown as not run (-), not
   as failed`, and the session window reads `Status: Ready` (or `Status: Error` when another point
   of the table failed).
3. **`Re-run Point`.**
   - After every `Re-run Point` that ran, the status word follows the table: `Status: Error` on
     red while a point of it failed, else `Status: Ready` on green, with no line over the bar:
     what the bar reads when `Run Campaign` ends with that table.
   - A row past the last point of the session's campaign is refused before anything is brought
     forward or written, over the status bar and above the table of Campaign Results:
     `ase: the table's point 2 is not a point of this session's campaign, which has 1 point now,
     so it cannot be run again: set the campaign up as it ran in Simulation > Campaign… and press
     OK (the table has 2 points), then press Re-run Point again; or press Run Campaign there for a
     new table, select a point of it and press Re-run Point`.
     Both cures were followed as written, at both screen sizes. With the campaign set up as it ran
     and OK pressed the sentence goes from both windows at once and the point then runs (the
     form's axes are the session's only after OK, which is why the sentence names OK). `Run
     Campaign` writes a new table with no row selected, which is why the sentence says to select
     a point of it; that point then runs.
     A session with no campaign set up at all (no axis: one that did not run the campaign itself)
     is told so for every row, the first too (it was `ase: campaign has no point 0`), with the
     one cure it has, since `Run Campaign` is greyed in its form:
     `ase: this session has no campaign set up, so the table's point 1 cannot be run again: set
     the campaign up as it ran in Simulation > Campaign… and press OK (the table has 2 points),
     then press Re-run Point again`.
   - Campaign Results is raised again after the window its point's run brings forward, and after
     a refusal said meanwhile (where it would not lie over the sentence), and at no other time.

## Limits

- Campaign Results has no `Stop` of its own: the ways to stop a point that is run again are the
  Campaign form's `Stop`, Simulation > `Stop`, the `!` button, and the box at the close. Its line
  names the first two while the point runs.
- The form and Campaign Results in front: a plain raise each. They do not take the keyboard; a
  window brought over them by hand stays over them until the next refusal; a minimized window
  stays minimized; a box that asks (one that holds the pointer, or the box at the close) is put
  back above them; neither is laid over the sentence of a refusal just said (it then stays where
  the refusal left it).
- With the user's saved window places Campaign Results lies over the right part of the open
  form, at both screen sizes, and both lie over the schematic window. The form's `Stop` is at
  the form's left and was under no window in every flow driven (a new xschem over an earlier
  table with the form open; after a campaign run from the form). The session window stays where
  it is (at 1366x768 under the schematic window); it comes forward when it says a refusal.
- The sentence about a point the campaign does not have is said for a row PAST the campaign's
  last point only (see Open 9).
- The schematic window has no Simulation > `Stop` entry and the entry has no key; nothing was
  added there.

## Not measured

- The user's own screen (a Windows X server): the stacking was read under openbox on a private
  display at 1920x1080 and at 1366x768, with a copy of the user's window places.

## Open (the user's to decide)

1. **The form's line while a point runs again** (`point 1 of 2 — running again`). Not on the
   card; added so that a live `Stop` does not stand beside `not running`. The other way: leave
   the line alone during the run.
2. **`Ready` on green after a `Re-run Point` that ended well**, also where the bar read the grey
   resting `Ready` before (as after `Run Campaign`). The other way: write the word only when it
   would change.
3. **The status after `Re-run Point` follows the table, whatever stood before, in both
   directions.** A red `Error` left by a failed Netlist and Run becomes `Ready` when the table
   has no failed point. And a green `Ready` becomes a red `Error`, with no line over the bar,
   after a point that ENDED WELL when ANOTHER row of the table had failed: that is what the bar
   reads when `Run Campaign` ends with that table (measured: `Status: Error` on red, no line).
   The other ways: keep a word the table did not cause; or a line that says why for both
   (`Run Campaign`'s end and `Re-run Point`'s), which neither has today.
4. **A stopped point that was run again reads `-`**, as issue 1946 built it and as the card says.
   Its earlier results went when the run started (a point run again that FAILS also loses them,
   and its row takes the new exit code). The other way would show results the folder no longer
   holds.
5. **The refusals name the form's `Stop` only**, as the card asks. Simulation > `Stop` stops the
   same thing; the sentence could name it instead or as well (the line above the table of
   Campaign Results names both).
6. **A campaign of the session that a script started** is stopped by Simulation > `Stop` too.
   The other way: only a campaign the form started.
7. **The sentence for a point the campaign does not have comes before the design window is
   brought forward and before a netlist is written** (it came after both).
8. **No `Running` while a point runs again** (older, the same before): the bar keeps the word
   that stood (`Status: Ready` on green over a point that is running). The batch's rule is
   "never `Ready` over a run". Not changed here.
9. **`Re-run Point` of a row over a table of a LARGER campaign rewrites the table** (older, the
   same before): with a table of three points and the session's campaign set to two, `Re-run
   Point` of row 1 writes the index file anew with the campaign's two rows, Campaign Results
   then reads `2 of 2` where it read `3 of 3`, the folder of the third point and its results
   stay on disk, and nothing is said. Not changed here.
10. **Tab work during a re-run's wait leaves the busy mark wrong** (older, the same before): a new
    tab made and a sheet opened while the point runs, the point ending with that tab current:
    the new tab's mark reads `-1`, the first tab cannot be made current, and the next `Re-run
    Point` says `ase: design tb_bandgap is not open in this window; Session > Design Window did
    not open it`. The mark is the wait's (`ase::campaign_wait`), which another item of this round
    repairs; Simulation > `Stop` reaches it by one more door.
11. **At 1366x768 the form's line can lie under Campaign Results while its `Stop` is in view**
    (the user's saved places, after a campaign run from the form: 243 of the line's 247 pixels).
    `point 1 of 2 — running again`, `stop asked` and the outcome are then read in Campaign
    Results: its line above the table names the point and the two ways to stop it while it runs,
    and counts the stopped point afterwards. At 1920x1080, and with the form opened again in a
    new xschem, the line is under no window. The other way: the form above Campaign Results for
    that time; by the two places it would then cover the table at that size.
12. **At 1366x768 the open Campaign form, 943 pixels wide, comes over the schematic window at the
    press of `Re-run Point`**, so the sheet is nearly covered while the point runs. It follows
    from `Stop` in reach (the form is kept in front as during a campaign). The other way: the
    form left where it is, with its `Stop` under the schematic window.
