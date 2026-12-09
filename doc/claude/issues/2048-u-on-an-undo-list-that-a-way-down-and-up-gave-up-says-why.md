# 2048 — `u` on an undo list that a way down and up gave up says why

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item H of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`nothing-is-said-when-u-finds-the-undo-list-empty-after-a-way-up`, option `say`; issue 2008,
Open 2). The receipt is `doc/claude/left_1915_batch/receipts/R10-H-fix.md`; the probes and
logs are in `/home/analog/gbs15/R10/H/`.

## What a user did and saw

Since issue 2008 `u` works after a look into a block. Where the bench's undo list is given
up, `u` after the way up did nothing and nothing was said: click a source, Delete; go down
into the block, change something there and save it; Ctrl-e; `u`: nothing changes, the status
line and the Command window are silent. A designer who has seen `u` work after one look and
do nothing after the next was not told which case it was.

## What it does now

`u` pressed on such a list says one sentence. The status line of the schematic window gets
the short form, the Command window (and stderr) the same with the sheet's name and one
sentence more:

- status line: `Undo: nothing to take back after going down and up: a sheet below, or its file, was changed.`
- Command window: `Undo: nothing to take back on tb_bandgap.sch after going down and up: a sheet below, or its file, was changed. Edits made from now on can be undone.`

The reason is one of five, each said only where it is the case:

| said after `... going down and up:` | when |
|---|---|
| `a sheet below, or its file, was changed.` | a sheet one or more levels down was saved, or its file was written, replaced or removed by something else, while the window was inside it |
| `something was in hand at the way down.` | a move or a copy was under way at a typed way down, or a thing in hand whose one step could not be taken back alone (issue 2049) |
| `this sheet may not be as it was left.` | it could not be proved that the sheet came back as it was left: its file or its autosave file was written by something else meanwhile, or did not hold the sheet at the way down |
| `it went into an embedded symbol.` | the way down went into a symbol that the instance carries itself |
| `the undo was switched while below.` | Options > `Undo buffer on Disk` was switched inside the block, or the undo was off at the way up |

It is said **only while it is true**:

- only for `u` (the key, Edit > `Undo`, a typed `xschem undo`), not for Shift-u;
- only when the list held a step that `u` could have taken back before the way down; a
  sheet with no step, or with steps that only Shift-u could walk, says nothing;
- only on the sheet that came back, and only until something is put on its list: after an
  edit of one's own `u` takes that edit back and says nothing, and `u` at the end of that
  new list says nothing;
- never when the list was kept (a look with nothing changed below; an edit below taken back
  or given up, issue 2047): `u` works there;
- never after the list was emptied for another reason since: a second look, File >
  `Reload`, File > `Open`, a new sheet in the window, the close of the last tab.

`u` pressed again while nothing has changed says it again: it is still true. A walk that
the editor makes by itself into a block and back (the annotations' walk) leaves the list as
it is, and the sentence with it.

## How

The way down notes, for the level it leaves, whether its list holds a step `u` could take
back and what would be said if it does not come back (`xctx->undo_why[]`,
`undo_park_level()`, `src/save.c`). The way up turns that into a note on the sheet that came
back (`undo_park_leave()`, `undo_park_back()`, `undo_park_gone()`: `xctx->undo_gone` with
the sheet's name). Everything that empties or deletes the list takes the note off
(`undo_park_cleared()`, `undo_park_drop_all()`, called by both kinds' `clear_undo` and
`delete_undo`). `undo_park_say()` is called for the user's `u` in `run_core()`
(`src/scheduler.c`) just before the pop and says the sentence through `undo_say()` (issue
1973's way: the short form held in the status line, the whole in the Command window) when
the note stands, the sheet is the one named and the list is still empty.

## What else changed, measured against the code before

- stderr gets the whole sentence each time it is said (as the other sentences of the undo).
- Nothing else: where nothing is said the status line, the Command window and the action log
  are as they were (`xschem undo` is logged as before).

## Limits

- **A new sheet made over an UNTITLED sheet** (File > `Clear Schematic`, Ctrl-n): on this
  issue's code alone, when the sentence stood on the untitled sheet, `u` on the new empty
  sheet said it too, though that sheet never went down (the two sheets have the same name).
  Together with issue 2031 it is silent there: every clear that happened ends with
  `last_sheet_given_up()` (`clear_schematic()`, src/actions.c), the undo's own delete, whose
  first call (`undo_park_drop_all()`) takes the note off. Rows J1 and J2 of the suite, both
  undo kinds, both arms; red with that call taken out of `clear_schematic()`.
- **With a line, a wire or a shape begun, or a thing in hand, the first `u` only gives it up**
  (issues 2007, 2045, 1976, 1977) and says that issue's own word; the sentence of this issue
  comes at the next `u`. In `run_core()` the call of `undo_park_say()` stands after every
  give-up's return (rows J-1 to J-3 of `test_u_gives_up_a_line_or_a_shape_2045`).
- A `u` that only says the sentence is written to the session log as `xschem undo`, as any
  `u` and as before; a replay of the log takes nothing back there either.

- The short forms fit the status line at the editor's own window width (row P1 of the suite
  measures all five with the line's font). In a window made narrower the line is cut at its
  end; the Command window has the whole sentence.
- The status line is in view only when the schematic window fits the screen (issue 1988's
  limit, older).
- `this sheet may not be as it was left` does not name the file that was written; the
  editor knows only that the proof failed.
- A list given up by a look and then a second look with nothing on the list: nothing is
  said after the second (it gave nothing up).
- After the window's undo was deleted while below by a write that failed (a full disk: the
  undo goes to memory, issue 1973) the reason said is `the undo was switched while below`.
  Read, not driven.

## Open

1. The sentence is said at every `u` while it is true. The other way: once.
2. Shift-u on such a list says nothing (the card names `u`).
3. `this sheet may not be as it was left` could name the file; not built.

## Tests

`tests/headless/test_u_says_why_after_a_way_up_2048.tcl`, registered for both arms; every
group runs with the undo on disk and in memory; with a display it also reads what the
Command window was told and measures the five short forms against the status line. A
tip-of-the-day question (`undo-says-why-after-a-way-up`, topic `Undo and blocks`).
