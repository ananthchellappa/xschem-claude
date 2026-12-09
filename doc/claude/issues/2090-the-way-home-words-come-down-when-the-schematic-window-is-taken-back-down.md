# 2090 — The words `the schematic window is left on ...` come down when the window is taken back down

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item W of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`way-home-words-stay-above-the-table-after-the-window-was-taken-back-down` -> `down`: "The
words come down when the schematic window is no longer on the sheet they name. It needs the
editor to tell the session window of a way down, which is not there today"; issue 2018, Limits
and Open 2). The receipt is `doc/claude/left_1915_batch/receipts/R10-W-fix.md`; probes and logs
are in `/home/analog/gbs15/R10/W/`.

## What a user did and saw

After a `Re-run Point` from inside a block that ran no point (the bench edited and not saved,
its autosave file not writable), the line above the table of Campaign Results says in front of
the reason that the schematic window was left on the bench:

`File > Save first (autosave file not writable): the schematic window is left on 'bench.sch', not back in 'x1'. ase: point shard-0001 of the campaign did not start: ...`

The user then takes the window back down into the block by hand (after the save, or with the
autosave file made writable). The words stayed above the table although they were no longer
true, until a point of the table was clicked or the table was painted anew: nothing told the
session window that the schematic window had changed its sheet.

## What it does now

When the schematic window that the words name is no longer on the sheet they name, the words
come down and the reason stays: the line reads the reason alone, as it would if the trip had
come home.

- **At every door by which the window leaves that sheet**: the way down into the block (row
  W2090-D1), the way into the block's symbol (row W2090-D9), another sheet loaded into the
  window (File > `Open`, a typed `xschem load`: row W2090-D10), the way up where the bench is
  itself a block of a sheet above (row W2090-D12), and the close of the window or tab the
  words name (row W2090-D11).
- **Above the table of Campaign Results** (`Re-run Point`): the status word and the line over
  the status bar are as they were; no window is raised, the keyboard stays where it is. A
  click on a point then gives the line back to the table as before (row W2090-D6).
- **In the Campaign form's note** (`Run Campaign` whose netlist could not be written, issue
  2018): row W2090-D4.
- **Over the status bar** (Netlist > `Recreate`, issue 2089): row W2090-D5; the entry that
  then works lifts the reason and gives the status word of before. When another sentence
  stood over the words at that moment, the line that is given back when that sentence is
  lifted is the reason alone too (row W2090-D8).
- **The words stay while the window is on that sheet**: a way down that is refused (row
  W2090-D2), a way down or a switch in another schematic window (row W2090-D3), a netlist
  made from the bench, whose walk through the blocks writes no title, and the same sheet
  loaded again (row W2090-D13).
- Words written anew by a later press come down again at the next such door (row W2090-D7).

## The cause, and what was added

Nothing told ASE-L that a schematic window had changed its sheet. `set_modify()`
(`src/actions.c`) now makes ONE call where it writes a window's title:
`ase::ui::home_words_down` (`src/ase_window.tcl`). Every door above passes there: a sheet
loaded with a title, and the window or tab that becomes current when another is closed. The
call has that block's own guards (a display, a title that is written: the netlister's walk
and a walk that goes down quietly write none), it is under `catch`, and it writes nothing to
the session log.

The session keeps a mark of each line that carries the words (`ase::ui::home_mark`): the
schematic window by its NUMBER (`xschem get window_number`) and its sheet by the file's NAME,
both read at the press, right after the trip (`ase::ui::home_at`, `ase::ui::home_here`), with
the words and the reason. `ase::ui::home_words_down` asks `xschem windows` on which sheet each
open window is: a mark whose window is on another sheet, or is not there any more, has its
line rewritten as the reason alone, and only while the line still reads what was put there.
For the line over the status bar the records that would give it back (`doorwas`, `statwas`,
`keptwhy`) are rewritten the same way. The proc is there at every start and returns at its
first test while no words stand.

## Limits

- **While a point runs** the short form stands in front of the point's line above the table,
  and the whole way-home sentence over the status bar; both go when the point ends, as before,
  and are not taken down by a way down made meanwhile.
- **The whole way-home sentence over the status bar** (`ase: this window is left on
  'bench.sch', above the sheet you were on ...`, issues 1957 and 1983: Netlist > `Recreate`
  that wrote its netlist, Netlist and Run, Export for Optimizer) is not taken down: it goes at
  the next change of the status, as before.
- A walk of a script that goes down with a title and comes back up takes the words down
  although the window is on the bench again when the walk has ended (the Command window
  keeps the sentence).
- The window's sheet saved under another name (File > `Save as`) counts as another sheet: the
  words name the file.
- **Where the line is read.** At 1366x768 the user's schematic window is taller than the
  screen: clicked for the way down, it comes in front of Campaign Results and of the session
  window. The line above the table is read after a click on Campaign Results (measured in the
  user's form).

## Open (the user's to decide)

1. **The same words in the Campaign form's note and over the status bar at `Recreate` come
   down too.** The card names the line above the table; the other two lines carry the same
   words for the same cause. The other way: above the table only.
2. **A look is owed**: driven off screen in the user's form; the user's own eyes on their own
   screen have not seen it.

## Tests

`tests/headless/test_ase_way_home_words_come_down_2090.tcl` (registered in `dcases`: the trip of
the netlist is made only with a display; without one it prints a `skip:` line). The
tip-of-the-day question is `way-home-words-come-down`. Row W2090-D14 is the join with issues
2057 and 2058: the product's own point that did not start (the other rows use a stand-in that
raises), the words in front of that point's sentence and the sentence alone after the way down,
word for word.
