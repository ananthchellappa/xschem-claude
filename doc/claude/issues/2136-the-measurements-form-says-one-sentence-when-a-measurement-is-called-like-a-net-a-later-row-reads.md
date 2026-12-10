# 2136 — The Measurements form says one sentence when a measurement is called like a net that a later row reads through `v( )`

**STAMP:** `v1 claim=fixed tree=de78822f8 stamped=2026-12-10 fix=taken open=4`

Item M of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`measurement-of-a-net-reads-a-dash-behind-a-measurement-called-like-that-net` -> `say`: "One
sentence in the Measurements form when a measurement's name is a net that a later row reads
through `v( )`"; issue 2056, Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R11-M-fix.md`; probes and logs are in
`/home/analog/gbs15/R11/M/`.

## What a user did and saw

In Outputs > `Measurements…`: `vbg` = the average of `v(vbg)`, listed first; `top` = the maximum
of `v(vbg)`; `e` = `2*v(vbg)` (Kind `Expression over other measurements`). After a run `top` read
`-` and `e` read twice the MEASUREMENT `vbg`, with nothing said. Naming a measurement like its
net is the commonest naming.

## Why (the simulator's own reading; it is not changed)

A measurement's result is kept as a vector called by the measurement's name, and `v(x)` reads a
vector called `x`. Once the measurement `vbg` stands, `v(vbg)` in a row behind it is the
measurement, not the net. Measured on 2026-12-10 with the lines ASE-L writes for these rows
(`meas tran vbg AVG v(vbg)`, `meas tran top MAX v(vbg)`, `let e = 2*v(vbg)`) over a net `vbg`
that swings between 0 and 1 (average 0.5005), one run each:

| row | the user's build of the simulator | a stock one (45.2) |
|---|---|---|
| a maximum of `v(vbg)` IN FRONT of `vbg` | 1 (the net) | 1 (the net) |
| `vbg`, the average | 0.5005 | 0.5005 |
| `top`, the maximum of `v(vbg)`, behind it | no value (`meas ... failed`): `-` | 0.5005: the average, a wrong figure |
| `e` = `2*v(vbg)`, behind it | 1.001: twice the average | 1.001: twice the average |

So on a stock simulator the row behind reads a FIGURE of the measurement where the net was
meant, not `-`.

## What it does now

- The form says one sentence, in the note under the form where a row's refusal is said, when the
  row shown is a measurement whose name IS A NET OF THE BENCH and a row BEHIND it reads that
  net through `v( )` (`ase::meas_name_shadows`, `ase::meas_name_shadow_line`,
  `ase::ui::meas_note`). For the rows above, at the row `vbg`:
  `ase: 'top' below reads v(vbg), and behind a measurement called vbg the simulator takes that for this measurement's result, not for the net vbg (it then reads - or a figure of this measurement): to read the net there, give this measurement another name`
- It names the first such row and says how many more there are (`'top' below (and 1 more)`).
  It is said for rows that reach the simulator (switched on, not refused) and read the same
  analysis; capitals and blanks aside.
- **Only where the bench has a net of that name**, asked of what ASE-L already knows of the
  bench's nets: `ase::output_known_nodes`, the top-level nodes and the globals of the netlist
  ASE-L has in hand for the bench (`ase::netlist_facts_cached`, which never netlists). Nothing
  is netlisted when a field is left. A name that is no net (`m1` = the average of `v(out)`, then
  `d` = `2*v(m1)`) is a measurement that a later row USES, which is right as it stands: nothing
  is said.
- **Where no current netlist is in hand** (before the bench's first netlist in the session,
  which is when a designer types the measurements, or after the sheet was edited since) **the
  drawn sheet is asked** (`ase::ui::meas_shadows`, `ase::ui::meas_sheet_nets`: `xschem nets`, as
  the Saves pick asks it in `ase::ui::sod_hi_saved`), only when the sheet the editor shows IS
  the bench's own sheet at its top, and only when a row behind does read `v(<name>)`. Nothing
  is netlisted and nothing is written; the sheet is read as drawn, saved or not. With another
  design in front, or a block of the bench descended into, and no netlist in hand, nothing is
  said. Any error of the asking reads as "no nets known". A netlist in hand wins over the
  sheet.
- **A row of the Kind `Expression over other measurements` is not counted and not named**: for
  that Kind the measurement is what `v(<name>)` is for (the row `e` above reads twice the
  measurement on both simulators, and the cure of the sentence would turn it to `-`).
- The name is not refused: the row's verdict is as before, OK takes the list.
- It is said when the row is shown and when the Name field is left
  (`ase::ui::meas_name_left`), never at a key: the name typed letter by letter says nothing
  until the keyboard leaves the field for another field of the form. It goes the same way when
  the name is changed.
- **The form does not move and keeps its size at a leave of the Name field**: the note keeps the
  height it has (`ase::ui::label_keep_height`). A sentence that needs more lines than the note
  has shows its first line there, and the note's tip holds the whole (`ase::ui::tip_attach`,
  `ase::ui::label_tip_text`); the next rebuild of the form (another row shown, a Kind picked)
  gives the note the height of its text and fits the form, as it always did. When the keyboard
  only goes to another window nothing is done at all.
- A row's own refusal stands alone: the sentence is said only where the row has none.
- The cure followed: the name changed to `vbg_avg`, the field left: the note is empty (the
  suite's row `M2136-F3`, and typed into the form in the user's form). With the simulator, on
  the decks ASE-L renders for the rows: with the measurement called `vbg_avg`, `top` reads 1,
  the net's maximum, on the user's build and on a stock one.
- Driven in the user's form off screen (their start line on a scratch copy of the bench
  `tb_bandgap`, a copy of their settings, the rows typed into the form, 1366x768): before a
  netlist of the bench is in hand, AS TYPED the editor stands on the Waveforms window that
  ASE-L opened at `Load State` (it shows `untitled.sch`) and the note is empty at the row
  `vbg`; once the pointer has been over the schematic window the drawn sheet is asked (8 nets,
  `vbg` among them; one asking 0.95 ms, 0.27 ms repeated) and the sentence stands at the row
  `vbg`, naming `top`; a campaign of two points
  with the real simulator reads `1.16865e+00` under `vbg`, `-` under `top` and `2.337292e+00`
  under `e` (the card's figures); the form opened again, the sentence stands under it when the
  row `vbg` is shown, naming `top`, in view, the form's `OK` in view; the name changed and the
  field left, the note is empty and the form stands where it stood.

Suite: `tests/headless/test_ase_meas_name_like_net_2136.tcl` (rows `M2136-N` on both arms, rows
`M2136-F` in the form, rows `M2136-S` the drawn sheet). No row starts a simulator; the table above was measured by hand.

## Limits

- Said at the row whose NAME it is, not at the row that reads `v( )` (see Open 1).
- Only the form `v(<name>)` is looked for: not `v(a,b)`, `i( )`, `vdb( )` and the like, and not
  the measurement's bare name (an expression made of a measurement means that measurement).
- A row behind that reads ANOTHER analysis is not named (what the simulator does there was not
  measured).
- With no netlist in hand AND the bench's sheet not the one shown at its top (another tab or
  window in front, a block descended into), the nets are not known and nothing is said until a
  netlist is made or the bench's sheet is shown again and the row is shown again. **"Shown"
  is the window the editor is on**, as for the Saves pick: right after `Load State` that is the
  Waveforms window ASE-L itself opens, so a designer who goes straight from there to the
  Measurements form reads nothing until the pointer has been over the schematic window
  (measured in the user's form). The window that holds the bench is not stepped into for the
  asking (see Open 4).
- The drawn sheet names a net as it is drawn (`VBG`, or `#net3` for a wire with no label); the
  netlist names what the simulator gets. A measurement called like a label that the netlister
  renames is judged by the drawn name before the first netlist and by the netlist after it.
- The list of nodes is every token of a top-level device line (`ase::netlist_facts`): a
  measurement called like a value on such a line (`dc`, `1k`) counts as a net.
- A net inside a block (`v(x1.vbg)`) is not looked at: no measurement can be called so.
- An Expression row behind a like-named measurement reads the MEASUREMENT (twice the average
  above), which is what that Kind is for; a designer who meant the net's curve there reads no
  word (the net is a curve, an Expression needs a figure).
- The sentence names a row whose `v( )` holds blanks (`v( vbg )`); the simulator refuses such a
  row for its blanks, before and after the cure.
- The note's tip needs the pointer over the note: it is not drivable from a script (the tip
  family's declared limit); the rows read the text the tip would show.
- The Measures tab, the Outputs pane and the campaign's table say nothing; their cells read
  what the simulator gave (`-`, or the figure of the measurement).
- The note under the form is written when a row is shown, when the row's Analysis or its
  Enable changes, and now when the Name field is left. It is NOT written anew when another
  field is left (older: after `Signal` is typed the note still reads `'vbg' needs a value for
  Signal` until the row is shown again); so the sentence does not come or go at the moment the
  READING row's `v( )` is typed.
- Rows the simulator never sees say nothing: the measurement switched off (then `v( )` behind it
  IS the net), the reading row switched off or refused.

## Open

1. The sentence stands at the row called like the net. A designer who adds `top` AFTER `vbg`
   is on the row `top` when the clash arises, and sees nothing until the row `vbg` is shown
   again. Say it at the reading row too (`v(vbg) here reads the measurement 'vbg' above, not the
   net`)? Not built (the card's words: "when a measurement's name is a net that a later row
   reads"); recommended: yes, the same sentence at both rows.
2. On a stock simulator the row behind shows a wrong FIGURE under a green `Ready`, not `-`
   (the table above): an older defect, not built. Four ways, sized in the batch's receipt
   (Defect M4 there): the sentence as built; the sentence at both rows (Open 1); ASE-L itself
   shows `-` with the cause in the reading row's cell on every simulator where the name is a
   net of the bench; ASE-L writes each measurement to the simulator under a name of its own.
   Recommended: the third.
3. The words of the sentence.
4. Before the bench's first netlist in the session. Built: the drawn sheet is asked for its
   net names when the bench's sheet is the one the editor is on, so the sentence is said while
   the measurements are typed there. The other way: nothing is said until a netlist is in hand
   (no reading of the sheet at all). A third way, not built: when the editor is on another
   window (the Waveforms window after `Load State`), step into the window that holds the bench
   for the asking and back, as the annotation after a run does
   (`ase::ui::annot_refresh_after_run`).
