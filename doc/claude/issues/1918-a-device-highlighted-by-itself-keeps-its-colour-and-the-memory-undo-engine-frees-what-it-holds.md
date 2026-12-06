# 1918 — A device highlighted by itself keeps its colour, and the memory undo engine frees what it holds

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=0`

Stage C of the batch `doc/claude/left_1915_batch/` (the repairs of issue 1915). It cures
items 4 and 8 of issue 1915 and Open 2 of issue 1914. Minted by the driver. The user's
ruling that brought it is the one recorded in issue 1915: "Repair all fourteen".

## The defects, as measured on the base build (`63d9e547f`)

A device whose symbol or instance carries `highlight=true` takes the colour of a net it
sits on when the option `en_hilight_conn_inst` is on. The highlight table had one kind of
row for an instance, so it could not tell that from the user's own highlight of the
instance. On a sheet with a resistor `R1` carrying `highlight=true`, the option on:

1. **Item 4.** `R1` highlighted by itself, then any net highlighted and unhighlighted (a
   net `R1` does not sit on is enough): `R1` is drawn plain, its row is gone and the
   engine says no highlight is present. Both undo engines.
2. The same after every reload of the sheet, where the colours are set again from the
   nets alone: a descend and the way back (both engines); an edit and its undo, a
   netlist, `xschem list_hierarchy`, `xschem hier_instances` (disk engine; the memory
   engine's slot brought the colour back by accident, see 6). On a lower sheet too.
3. While a net of `R1` was highlighted in another colour, `R1` showed the net's colour,
   and lost its own for good when the net was unhighlighted.
4. A pick mode's entry and end (`xschem hilight_snapshot -clear`, `xschem
   hilight_restore`) lost it as well.
5. Same family, a device lit **through its net**: every pass that sets and clears at once
   (`propagate_hilights(1, 1, ...)`, which each reload runs) set its colour and took it
   off again, with its row. After an edit and its undo the net was still highlighted and
   the device on it was plain. A net label found by a search on its name (the search
   highlights what it finds) lost its colour at the next net cleared.
6. **The memory undo engine and highlights.** Its slot holds each instance whole, with
   the colour it had when the slot was filled, and nothing set the colours from the table
   afterwards. A plain device highlighted after the last edit was drawn plain after an
   undo while the table still held it; a device whose highlight had been taken off since
   the edit was drawn in it again after an undo, with an empty table.
7. **Item 8 and Open 2 of issue 1914**, settled with valgrind (`--leak-check=full`, no
   display, the memory engine, a sheet whose six property strings hold 181 bytes):

   | run | definitely lost in `mem_serialize_slot()` |
   |---|---|
   | one edit | 181 bytes, 6 blocks |
   | three edits | 543 bytes, 18 blocks |
   | one edit, one `xschem list_hierarchy` | 362 bytes |
   | one edit, four `xschem list_hierarchy` | 362 bytes |
   | one edit, one netlist, the lower sheet with property strings too | 544 bytes |
   | one edit, four netlists, the same | 544 bytes |
   | disk engine, one edit, four walks | none |

   So **a hierarchy walk loses nothing per walk**. What is lost is the six property
   strings (`gptr`, `vptr`, `sptr`, `fptr`, `kptr`, `eptr`) of every slot the engine ever
   filled, because `mem_delete_undo()` freed none of them. A walk fills slots like an
   edit does: its own push, and on the base build one more above it (`mem_pop_undo()`
   pushed before it read back, for `redo == 4` as for 0; the stacks through
   `mem_pop_undo` in the last two runs are that slot), and it fills the same ones again
   the next time. The "seventy bytes per walk" of issue 1915 were one slot's strings on
   that fixture.
8. **That second push is a defect of its own, and a worse one.** Found while measuring 7.
   At the end of a walk the window holds the sheet the walk loaded last, a lower one, with
   its symbols removed. `mem_pop_undo()` pushed that sheet into the slot above the walk's
   own. Once the undo history is full, that slot is the oldest step of the history. With
   `undo_type memory`: more edits than the history holds, a hierarchical netlist or
   `xschem list_hierarchy`, then undo as far as it goes: the last step puts the lower
   sheet into the window with no symbol bound (`save_inst(): WARNING: inst 0 .ptr = -1`)
   and the program dies with signal 11. The disk engine pushes for `redo == 0` only and
   never had it; `xschem hier_instances` reads its slot back another way and did not
   either.

## What is built

**Whose a row is.** `Hilight_hashentry` has a field `own` (`src/xschem.h`).
`hilight_inst_own()` (`src/hilight.c`) is what the three places call where the user
highlights an instance by itself: `hilight_net()` for a selected instance, the dispatcher
branch `hilight_instname`, and `search()`. It enters the row as before and marks it; a row
that stood there because of a net becomes the user's, in the user's colour.

**The user's own highlight stands.** `propagate_hilights()` asks first whether the
instance has a row of the user's own (`hilight_inst_own_value()`): then its colour is that
row's and no arm that follows a net touches it. `drill_hilight()` asks the same before it
paints a device it passes. A row that follows a net behaves as before (issue 1911: it goes
with the net).

**Taking it off.** `unhilight_net()` and `unhilight_instname()` take a net label's or a
pin's own highlight with the net's; `instname_hilighted()` answers for it. A device whose
own highlight is taken off while a net it sits on is highlighted takes the net's colour
in the same pass (`propagate_hilights()`, its clear-only pass).

**A device lit through its net** keeps its colour in a pass that sets and clears at once
(`propagate_hilights()`: a highlighted net of the device counts in both).

**Every copy of the table carries the mark:** `copy_hilights()`,
`net_hilight_copy_table_from()`, and the value of `xschem hilight_snapshot`.

**The value reads in a build without this change, and that build's value here** (the
user runs another build of the tool beside this one). A window's record has a key of its
own for the mark, `own {{<path> <token>} ...}`, written after `markers`
(`hilight_snapshot_ctx()`): the rows of `nets` that are the user's own. The rows of `nets`
keep their six words. Measured in the base build's reader before the form was chosen:
`hilight_snapshot_parts()` there skips a key it does not know, and
`hilight_snapshot_record_ok()` there refuses a row of `nets` that has not exactly six
words, which is why the first form of this change (a seventh word in each row) was
refused by that build with nothing put back. Here `hilight_snapshot_parts()` hands `own`
out, `hilight_snapshot_record_ok()` reads a record with or without it and refuses a row
of `own` that is not a path and a token, `hilight_snapshot_apply()` marks the rows it
names among those it has just put, and `hilight_restore_snapshot()` passes it for a window
the value has a record for and for one it has none for. A record with no `own` is put
back with its rows as nobody's own. Probe `c_snap.tcl` of the batch (receipt `C2-fix.md`):
a value written here is put back by the base build, answer 1, with the net, its label and
the plain device's highlight; a `highlight=true` device's row is there with the option
off and is dropped by that build's own pass with the option on, as it drops its own.

**The colour of an instance with a row of the user's own is that row's after every pass**
of `propagate_hilights()`, one that only clears included (the first form set it only in
a pass that sets; no state told the two apart and no row held the condition, so it is
gone).

**The memory undo engine** (`src/in_memory_undo.c`): `mem_pop_undo()` resets the
instances' colours after the slot is read back and sets them from the table, as the disk
engine's `pop_undo()` does after it reads its file; it pushes for `redo == 0` only, as
the list of its `redo` values says and as the disk engine does (defect 8);
`mem_delete_undo()` frees the six strings of each slot. After the change valgrind shows no block lost in a function of
xschem in any of the runs of the table above (the two records of fontconfig and cairo
remain, as on the disk engine). Nothing in `pop_undo()`, `push_undo()` or `delete_undo()`
of the disk engine is touched.

## Rows

`tests/headless/test_own_hilight_stays_1918.tcl`, registered in both lists of
`tests/run_regression.tcl`. A row reads what the user sees: the SVG export of the sheet,
where a highlighted instance is drawn in its highlight's layer, and the editor's own
"select what is highlighted"; the table beside them. Bands K, L, R and P run on the disk
engine and on the memory engine.

- K: the user's own highlight and a net lit and cleared (by command and by the editor's
  gesture on a wire), its own net, a second highlight, taking it off by both doors, the
  highlight command on the selected device, a label found by a search and taking that off,
  the drill, the own highlight taken off under a lit net; controls for a plain device and
  for the option off. **K12, the option off (the default):** a net label found by a search
  on its name keeps the search's colour while its net is highlighted in another colour
  and after that net is unhighlighted, until `xschem unhilight_instname` takes it.
- L: a device lit through its net across an edit and undo, a redo, a descend and back;
  then highlighted by itself.
- R: descend and back; edit, undo, redo; the highlight made after the edit; a highlight
  taken off since the edit; a netlist, `xschem list_hierarchy`, `xschem hier_instances`;
  a device of a lower sheet.
- P: `xschem hilight_snapshot -clear` and `xschem hilight_restore` (P1); the form of the
  value (P2: six words in every row of `nets`, the mark in the key `own`); a value with no
  `own`, as a build without the change writes it, a row of `nets` with a seventh word, a
  row of `own` that does not read, a row of `own` for a row the value does not hold (P3).
- W (with a window): a tab opened by a descend, for the copy of the table made at the
  descend and the one a later highlight in the tab above sends down; the tab below goes
  back up to the top sheet with what it was given. W3: a tab the value of
  `xschem hilight_snapshot` has no record for, filled by `xschem hilight_restore`.
- V: child processes with an allocation log and `src/track_memory.awk`: four edits leave
  at exit what one leaves, a netlist leaves no more than none, four netlists what one.
- U: child processes: more edits than the history holds, a walk (a netlist,
  `xschem list_hierarchy`, `xschem hier_instances`), undo as far as it goes: the oldest
  step is what it is with no walk, on both engines.

Seen red on the base build on both arms: every row except the fixtures, the controls, the
rows about taking a plain highlight off, the disk-engine rows of defect 6 and the
memory-engine rows of defect 2 (which that engine did not have), V3, which is the
settling of item 8 and holds on the base build as well, and the `xschem hier_instances`
row of band U. In band U the base build's child dies and the row says so. Each guard of
the change was also taken out by itself or with others in a throwaway copy, and a row
turned red for each (the batch's receipt `C-fix.md` names them).

The rows of the closing pass, red first (receipt `C2-fix.md`): K12, P2 and P3 on the base
build; P2 and P3 on the build of the first form (the seventh word); in a throwaway copy,
P3 with the check of a row of `own` taken out and with a seven-word row let through, W3
with the marks not passed for a window that has no record, P1 with the rows `own` names
not marked.

## Limits

- A device with `highlight=true` that the user highlighted by itself no longer follows a
  net it sits on while that highlight stands. Before, it showed the net's colour while the
  net was highlighted.
- **With the option off one thing changes, and the option is off by default**
  (`set_ne en_hilight_conn_inst 0`): a net label or a pin found by a search on its name
  keeps the search's colour while its net is highlighted in another colour and after that
  net is unhighlighted, until the user takes it off. Before, the label took its net's
  colour and was plain, with an empty table, once the net was unhighlighted. It is defect
  5 above and is meant; row K12 holds it; decision 3 below. A device is coloured only by
  its own row with the option off, as before.
- **A deleted device keeps its row, on purpose:** delete and undo bring the colour back,
  redo and undo again the same (the verifier's probe `v_own.tcl`, lines F1 to F4). The row
  goes with `xschem unhilight_all`.
- **A renamed device leaves its row behind under the old name. Not cured.** Measured
  (`v_own.tcl`, lines E1 to E5, the same after this pass): R1 highlighted by itself and
  renamed to R77 is still drawn in the colour until the next reload of the sheet, then
  plain; the row ` R1` stays and the engine says a highlight is present with nothing
  drawn; `xschem instname_hilighted R77` answers 0; a new device given the name R1 is
  drawn in the colour at the next reload. The base build does the same for a plain
  device; for a `highlight=true` device the row went at the next net cleared and now
  stays until `xschem unhilight_all`. Why it was not started: an existing instance gets a
  new name through `new_prop_string()` from five places (`apply_symbol_prop()`, the verbs
  `reset_inst_prop` and `replace_symbol` of `run_core()`, the dispatcher branch `setprop`,
  `check_unique_names()`), and the same function names every new instance
  (`place_symbol()`, `copy_objects()`, `merge_inst()`, `place_merged_pin_inst()`), where
  the slot already carries the source's name, so inside it a rename and a copy look alike
  and a row moved there would leave the original for its copy. And an undo of the rename
  puts the old name back by reading the whole sheet (`pop_undo()` of `src/save.c`, which
  this stage does not touch, and `mem_pop_undo()`), where nothing but the name says which
  instance is which: a row moved at the rename would not come back with the name. Open 3.
- `xschem hilight_instname -fast` on a device that has a row of the user's own, in a
  second colour, draws the device in the new colour while the row keeps the first; it
  goes back to the first at the next reload (`v_own.tcl`, lines A7 and A8). The base
  build does the same for a plain device.

## Decisions that are the user's

1. **The user's own highlight of a device against the colour of a net it sits on.** Was:
   the device showed the net's colour while the net was highlighted, and lost its own for
   good afterwards. Is: the device stays in the user's colour while both are there. The
   other choice: the net's colour while the net is highlighted, the user's own back
   afterwards; one arm of `propagate_hilights()`.
2. **The memory undo engine and highlights.** Was: an undo on that engine could draw a
   device in a highlight that had been taken off, with an empty table, and draw a
   highlighted one plain. Is: the highlights are no part of the undo history, as on the
   disk engine, which the user's setup runs. The other choice: leave that engine as it
   was.
3. **A label found by a search, in the default setting** (the option
   `en_hilight_conn_inst` off). Was: a net label or pin found by a search on its name took
   the colour of its net when the net was highlighted, and was plain once the net was
   unhighlighted. Is: it keeps the search's colour through both, until the user takes it
   off. The other choice: what a search found follows its net as before, and only a
   device (not a label or pin) keeps a highlight of its own; `search()` would then enter
   a label's row without the mark.
4. **Whether a renamed device should take its highlight along** (the Limit above): it
   needs the five places that rename and a hook where an undo reads the sheet back.

## Open

Nothing. The four decisions above were ruled on 2026-12-05.

## The user's rulings of 2026-12-05, on the page of the repair batch

Entered on the page of the repair batch (https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn).

1. The user's own highlight of a device against the colour of a net it sits on: confirmed
   as built (the device stays in the user's colour while both are there).
2. The memory undo engine and highlights: confirmed as built (highlights are no part of
   the undo history, as on the disk engine).
3. A label found by a search, in the default setting: **"As built: what a search found
   stays until you clear it"**. The other choice was a label that follows its net as
   before.
4. A renamed device and its highlight: **"Leave it as a limit"**. The other choice was a
   highlight that moves with the name. The Limit above stands by this ruling.
