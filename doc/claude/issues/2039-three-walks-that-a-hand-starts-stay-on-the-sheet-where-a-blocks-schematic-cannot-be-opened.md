# 2039 — Three walks that a hand starts stay on the sheet where a block's schematic cannot be opened

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=4`

Item D of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`walks-that-go-down-without-the-fallback-land-on-an-empty-sheet-for-a-text-too` (issue 2010,
Limits), answered `three` by the user on 2026-12-08. The receipt is
`doc/claude/left_1915_batch/receipts/R10-D-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/D/`. The other two cards of the item are issues 2037 and 2038.

## What a user did and saw

Three walks went down by the typed `xschem descend`, with no flag: a row of the waveform
viewer's signal browser (`wviewer::hier_walk`), the walk of ASE-L's find of a variable
(`ase::ui::var_find_walk`) and the search through the hierarchy (`descend_hierarchy`, under
`select_inst` and `probe_net`). Measured on the code before this issue, on a block `x1` whose
schematic file is a text:

- `descend_hierarchy x1.M1` typed in the Command window answered `M1` and left the window one
  level down on `bandgap.sch (read-only)`, an empty sheet. `select_inst x1.M1` and `probe_net
  x1.vref` went there too, found nothing, went back to the top and said nothing.
- The wave browser's walk into the block answered `ok` with the window one level down on the
  empty sheet; into a block whose schematic is not there it went one level down, failed to
  load, came back and left `Descend: could not load <file>` in the status line.
- The find's walk through a vector instance of such a block answered `ok`, one level down on
  the empty sheet.
- A first name that is on no sheet (`select_inst nosuch.R1`) selected the device `R1` of the
  sheet the walk stood on and answered `R1`.

## What it does now

- The three walks are refused what every door of a hand is refused: the block's schematic is
  not there, cannot be read or is not a schematic. The window stays on the sheet that holds
  the block, the status line has the refusal's short form and the Command window its whole
  sentence, as after the key `e`. Run as typed at 1366x768: `select_inst x1.M1` leaves the
  window on `tb_bandgap.sch` with `x1` selected, the status line reads `Not going down: name a
  schematic in 'schematic' on 'x1' (q). bandgap.sch is there and is not a schematic.` and the
  Command window has the sentence that begins `Descend: not going down. The file of the
  schematic of block 'x1' (bandgap) is there and is not a schematic`.
- The first refusal ends the walk: one sentence for a walk, not one per block. The wave
  browser's walk then goes back to the sheet it started from, as after any refusal, and its
  own line says `descend to '<path>' failed: descend refused at '<block>' ...`.
- The search stops where it did not go down and answers the empty name, so that
  `select_inst` and `probe_net` select or probe nothing: not a device of the same name on a
  sheet above the one that was asked for. The same now holds for a name that is on no sheet.
- Nothing is asked in a walk. A block whose `schematic` attribute names a file that is not
  there is refused with the sentence of issue 2009 (`Not going down: correct or clear
  'schematic' on 'x9' (q). It names gone.sch, which is not there.`), with or without a
  display; the walk never takes the cell's own schematic in that file's place.
- The walks ask this through a form of the verb of their own, `xschem descend -stay`. The
  typed `xschem descend` with no flag and the netlister's own walk are as they were.
- A first name that is on no instance of the sheet ends the search with a sentence of its
  own, in the status line and the Command window: `Search: no instance 'nosuch' on
  tb_bandgap.sch; the walk ends here and nothing was selected.` The sheet it names is the
  one the name was looked for on. For a name further down (`select_inst x1.nosuch.R1`) that
  is the block's sheet (`... on bandgap.sch; ...`), and `select_inst` and `probe_net` then go
  back to the top as they always did, so the sentence is read with the window on the bench.
- The selection a refused walk leaves is a line of the session log, so that what the user
  does next (the Delete key on the block) is replayed on the same selection: `xschem
  unselect_all` and `xschem select instance {x1}`, and still no `xschem descend` line. A
  session of a refused walk and Delete, replayed, ends as the session did.
- One press of ASE-L's `Find in design` or `Find next` says a refusal once. The uses under
  the block that refused are passed over without a walk, and Find's line for the use that
  met the refusal ends `; 4 more uses under xt passed over, not walked to`.
- Two helpers of scripts that call the search: `reroute_inst` ends at the top level after a
  refused walk, as it ended before this issue; `reroute_net` stops when its net was not found
  (its walk was refused, or no net of the name is on the sheet reached): nothing is placed,
  selected or highlighted. Before, where the sheet in view held a net of the same last name,
  `reroute_net xt.IN NEWNET` placed four labels `NEWNET` on the bench, at the devices of the
  bench's own net `IN`. It pushes its undo step only once the net is found: a call that
  finds nothing leaves the undo list alone, so `u` takes back the user's own last step and
  Shift-u still redoes what waited for it, also when a script had switched undo off before
  the call.

## Limits

- The typed command with no flag still lands one level down on an empty sheet for a text
  and answers `load-failed` for a missing file (row K1), by the user's answer to the ninth
  round's card `typed-descend-without-fallback-still-lands-on-an-empty-sheet`.
- Two more walks go down by the bare verb and come back by themselves, as before: the
  hierarchy traversal (`hier_traversal`, `xschem descend 1 6`) and the walks that annotate
  operating points (`src/op_annot.tcl`), which rely on the old landing.
- `select_inst` and `probe_net` go back to the top level when nothing is found, as before;
  `descend_hierarchy` typed alone stays on the sheet that holds the refused block.
- The walk does not go down into the cell's own schematic where an attribute names a missing
  file, also where `e` would offer it: whether the netlist was made from that sheet is not
  known to the walk (issue 1233).
- The wave browser's row was pressed in the user's form with the results of a run, and the
  search was run as typed. ASE-L's find reads the uses of a variable from the sheets it can
  read, so it starts a walk into such a block only when the block's file changed after the
  list was made; on `tb_bandgap` every use of the state's variable is on the bench and Find
  never starts a walk, so its walk was driven through its own procs (rows V and F).
- Find says a refusal once per press: the next press of `Find next` tries the block again
  and says it again.
- A search typed while the window is INSIDE a block goes to the top level first, as it always
  did: after a refusal the window is on the bench, not in the block it started from (the wave
  browser's walk and Find's walk do come back to where they started).
- `reroute_net` after a walk that went down a level and came back: nothing is placed, and
  the bench's undo list is no longer what it was, as before this issue: its walk runs with
  undo switched off, and a way down and up in that state drops the list (found or not).
  It also clears the highlights before it looks, as before.
- Two things a replay of the session log still cannot do after a refused walk. A block
  whose name holds a brace that is not closed (or a backslash) gets no line for its
  selection, so the replay does not select it. And a row of the wave browser that is a
  DEVICE stays on its sheet with the device selected (older): that selection is made by
  another call, after the refused way down, and has no line; a replay ends there with
  nothing selected.
- The log's line names the block by its name, as `xschem descend -inst` does: a name of
  digits alone is read as a number on replay. With the action log on, the two lines are
  also shown in the Command window under the refusal's sentence when the walk was started
  from a window (a row of the wave browser); a search typed in the Command window writes
  them into the log and does not show them.
- After `u`, a `reroute_net` that finds its net places its labels as a new step, which
  drops the steps that waited for Shift-u, as any edit does. One that finds nothing leaves
  them (it dropped them before this issue, with its empty step on top).

## Open (the user's to decide)

1. Nothing is asked in a walk: where `e` asks whether to open the cell's own schematic, a
   walk is refused. The alternative, the card's words taken to the letter: the walks ask for
   the fallback, so on a display the question comes up in the middle of a walk, and without
   one the cell's own schematic is taken unasked.
2. `select_inst`, `probe_net` and `descend_hierarchy` are also what scripts call: they are
   refused now where a hand is. The alternative: a script's call keeps the old landing.
3. A first name that is on no sheet ends the walk with nothing selected and the sentence
   `Search: no instance ...`. Before, the device of the last name on the sheet the walk stood
   on was selected.
4. `reroute_net` places nothing when its net was not found. Before, it placed its labels on
   the sheet in view where that sheet held a net of the same last name.

## Tests

`tests/headless/test_walks_stay_on_the_sheet_2039.tcl`, registered on both arms. Rows W (the
wave browser's walk), V (the find's walk), S (the search; S7 one started inside a block), A
(a `schematic` attribute that names a missing file: refused, nothing asked), B (the bench and
its undo list after a refused walk), R (`reroute_inst` and `reroute_net`), F (one press of
Find: one refusal, one entry with the count), L (the session log and its replay; they need
`run_suites.sh --logdir`), K (kept: the typed command with no flag, the walks into a block
that has its sheet; K5 a name on no sheet).
Row E6 of `tests/headless/test_descend_doors_1228.tcl` pins which walks use which form.
