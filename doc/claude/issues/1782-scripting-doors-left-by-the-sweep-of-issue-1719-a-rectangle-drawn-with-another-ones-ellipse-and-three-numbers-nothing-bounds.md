# 1782 — scripting doors left by the sweep of issue 1719: a rectangle drawn with another one's ellipse, and three numbers nothing bounds

**STAMP:** `v1 claim=open tree=21480dcfc stamped=2026-11-28 fix=untried open=4 by=backlog1128-driver`

Found on 2026-11-28 by crew A of the backlog batch while it bounded the insert position of
`xschem rect|line|wire` (issue 1719). None of the four has that issue's cause, so they were
handed to the driver instead of being repaired there. Receipts with the measurements:
`doc/claude/backlog_1128_batch/receipts/A-fix.md` and `A-verify.md`.

## 1. `xschem rect` draws a rectangle inserted at a position with the LAST rectangle's ellipse

After `storeobject(pos, ...)` the `rect` arm of `xschem_cmds_r` (`src/scheduler.c`) reads
`xctx->rect[c][xctx->rects[c]-1]` for `ellipse_a` and `ellipse_b`: the last rectangle of the
layer, not the one just stored at `pos`.

Reproduction, on a display:

```
xschem rect 0 0 100 100 -1 {ellipse=0,360}
xschem rect 200 0 300 100 0
```

The second rectangle (plain, stored at position 0) is drawn as an ellipse until the next
redraw. Found by reading the code; nobody has looked at the pixels. The read is inside the
array, so nothing is corrupted: it is a wrong picture until the next redraw.

Cure, not tried: index with `pos == -1 ? xctx->rects[c]-1 : pos`.

## 2. `xschem logic_set` and `xschem logic_set_net` without a display print two errors a call

```
xschem logic_set_net X 1        ;# under --nogui
```

prints, twice a call, `tclvareval(): error executing .statusbar.12 configure -text {*BUSY*}:
invalid command name ".statusbar.12"` (and the same with `{}`). The verb works; the status bar
it tells does not exist without a display. Same on the base at `21480dcfc`.

Cure, not tried: the busy mark tests `has_x` like the other writers of the status bar.

## 3. `xschem logic_set <level> <num>` with a very large `num` does not come back

`xschem logic_set 1 100000000` on `xschem_library/examples/poweramp.sch` with instance 0
selected was still running after 170 s under valgrind. `num` is a repeat count the caller asked
for, not an index, so nothing is read outside an array; the verb has no upper bound on it and
no way to stop.

## 4. `xschem set hilight_color <n>` stores a negative `n`

The verb folds `n >= cadlayers` back to a valid layer and tests nothing below 0. Seen by reading;
what a later highlight draws with a negative colour index was not measured.

## Not measured by the sweep

The index sweep of issue 1719 made 158 call spellings with two bad values each, one process a
call under valgrind, with no results file loaded and no graph on the sheet. The graph verbs
(`get graph_*`, `graph_marker`, `wave_hilight`, `cursor`) were therefore not reached with data
behind them; `xschem raw value` and `raw values` were, by the verifier, and are repaired in
issue 1719.

## The user's ruling of 2026-11-28

On the rulings page (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd), card "Defects the crews found beside the three":
"Repair (a) and (b)", which are items 1 and 5 of issue 1783. Everything in this file is left
filed.
