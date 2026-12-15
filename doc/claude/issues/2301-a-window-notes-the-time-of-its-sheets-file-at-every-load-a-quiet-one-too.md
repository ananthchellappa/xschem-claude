# 2301 — A window notes the time of its sheet's file at every load, a quiet one too

**STAMP:** `v1 claim=fixed tree=330153c7f stamped=2026-12-14 fix=taken open=2`

Item U of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`. One
card of the round's decisions page (`earlier-work-lost-after-a-quiet-walk-and-a-new-file-time`),
which the user has NOT answered: built on the driver's recommendation, under the user's
standing delegation, and open for the user on that page. It was a limit of issue 2291 (its
Open 7). The other two cards of the item are issue 2300. The receipt is
`doc/claude/left_1915_batch/receipts/R14-U-fix.md`; probes and logs are in
`/home/analog/gbs15/R14/U/`.

## What a user did and saw

It took four things together. An earlier session left unsaved work in the autosave file beside
a sheet, and the user was never asked about it. The window then made a quiet walk through the
hierarchy and came back to the sheet: the operating point's walk in ASE-L, a hierarchy
listing, the cell view dialog. The sheet's file got a new time on the disk (a touch, a
checkout, another program's save). Then the first edit: the earlier work was written over,
nothing kept, nothing said.

A window notes the time of its sheet's file when it reads the sheet, and "is the earlier work
newer than the sheet's file" is asked of that time (issue 2291). A quiet load noted none: the
loads that keep the undo list (`xschem go_back 2`, a quiet way down, `xschem load
-noundoreset`) left the window with no time of its cell, and the question fell back to the
file's time on the disk at the edit, which was the new one.

Measured on the code before (`/home/analog/gbs15/R14/U/logs/2301_arm--nogui_before.log`, rows
`U2301-Q1` to `Q4`): after `xschem go_back 2`, after `xschem load -noundoreset`, one level
down after a quiet way down, and after a whole quiet walk the earlier work was in no file of
the folder after the edit.

## What it does now

Every load notes the time of the file it read (`load_schematic()`, `src/save.c`), a quiet one
as a hand's. After a quiet walk the window holds the time of its sheet's file as it was when
the walk read the sheet again, and the earlier work is compared with that: it is kept aside
at the first edit, as after a hand's way down and up (rows `U2301-Q1` to `Q4`).

**What else reads that time is now the same after a quiet walk as after a hand's load**, which
a designer can notice in two places (rows `U2301-Q5`, `Q6`):

- a sheet whose file gets a new time on the disk is marked changed at the pointer's next
  motion in the window. After a quiet walk it was not.
- File > Save over a file that got a new time asks `Has been changed since opening. Save
  anyway?`. After a quiet walk it did not ask and wrote over the file.

Two more readers of that time follow the same way (measured by the review's probe
`/home/analog/gbs15/R14/Uv/probes/extra.tcl`, rows `E1` and `E2`, not by a row of the
suite): with every symbol older than the bench, `xschem check_symbols` said `newer than
schematic` after a quiet walk on the code before and does not say it now; and `xschem
get file_gone` (the box `Ask Save`, issue 2053), after a quiet walk and the bench's file
removed, answered nothing before and names the level now, as after a hand's load.

No quiet road gives a false `Has been changed since opening`: the review's probe
`roads.tcl` (its rows `Q-`) drove the quiet roads with the files untouched (the netlisters, the hierarchy listings, the quiet
ways down and up, `xschem load -noundoreset` on the sheet and through the symbol, the symbol's
way down and up, `xschem check_symbols`); after each the sheet is unmarked at the pointer's
motion and the save asks nothing, on the code before and now.

The netlisters read other sheets through the window and put the window's own time back
(issue 1913): after a netlist of the hierarchy the window holds its bench's time, not a
block's (row `U2301-Q9`).

The suite is `tests/headless/test_quiet_load_notes_file_time_2301.tcl`.

## Limits

- A sheet that had no file when it was read has no time; the earlier work beside it is kept
  as before (issue 2291: it stands beside a sheet with no file).
- An earlier file OLDER than the sheet's file as the window read it is not kept (row
  `U2301-Q8`; issue 1959, Open 2).
- The time is the one the quiet load read. A quiet walk that reads the sheet from the disk
  again after another program saved it shows that program's sheet and notes its time, as a
  hand's way up does.

## Open (the user's to decide)

1. **The quiet roads note the time as a hand's load does**, so the two things above that read
   the time (the mark at the pointer's next motion, the question at File > Save) now happen
   after a quiet walk too. The other way: a note of its own that only the keeping aside of
   earlier work reads, with the mark and the question after a quiet walk as they were.
2. **Every load notes the time**, the quiet way down too (the level a quiet walk stops on, as
   ASE-L's way home does). The other way: only `xschem go_back 2` and `xschem load
   -noundoreset`, the two roads the card's measurement named.
