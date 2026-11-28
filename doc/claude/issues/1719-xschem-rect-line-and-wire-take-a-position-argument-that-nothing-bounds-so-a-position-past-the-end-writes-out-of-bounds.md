# 1719 — `xschem rect`, `xschem line` and `xschem wire` take a position argument that nothing bounds, so a position past the end or below -1 writes outside the object array

**STAMP:** `v1 claim=fixed tree=21480dcfc stamped=2026-11-28 fix=taken open=1 by=backlog1128-A`

Found by the selection-look batch's crew in an old fixture of `test_grid_toggle_sel_gc`, which
called `xschem rect 4 0 0 100 100` meaning layer 4. The verb has no layer argument (its usage is
`rect [x1 y1 x2 y2] [pos] [propstring] [draw]`, and the layer is `xctx->rectcolor`), so `100`
became the position and the run aborted at exit with rc 134. The fixture was corrected there; the
product is unchanged. Confirmed and measured while filing, on the base build `e6b38ba83`,
headless. **Present on the base build.** Reached only by a script or the command line (no GUI
path passes a position). Filed, not fixed. Whether upstream xschem shares it was not checked.

## Smallest reproduction

```sh
printf 'xschem rect 0 0 100 100 100\nexit 0\n' > /tmp/r.tcl
env -u DISPLAY ./src/xschem --nogui --pipe -q --nolog --script /tmp/r.tcl     # rc 134
env -u DISPLAY valgrind -q ./src/xschem --nogui --pipe -q --nolog --script /tmp/r.tcl
```

The plain run prints `double free or corruption (!prev)` and exits 134. Under `valgrind -q` (with
`env` first, so valgrind traces xschem and not `env`), the first report is an `Invalid write of
size 8` in `storeobject` (`src/store.c`) called from `xschem_cmds_r` (`src/scheduler.c`), whose
address valgrind places outside any live block (`24 bytes before a block of size 8,000 alloc'd`).

## Measured while filing

Each verb drawn once on an empty sheet at `10 20 110 120` with the position shown, then saved and
the saved records read back. "file" is what the saved sheet holds for that object type:

| call | plain rc | valgrind reports | file |
|---|---|---|---|
| `rect … 1` (layer empty) | 0 | none | `B 4 0 0 0 0 {}`: a zero rectangle, the real one lost |
| `rect … 100` | 134 | 3 invalid writes, 1 invalid read | `B 4 0 0 0 0 {}` |
| `rect … 100000` | 0 | none | `B 4 0 0 0 0 {}` |
| `rect … -5` | 134 | invalid reads and writes (25 reports) | garbage coordinates (`4.56e+257 …`) |
| `line … 1` | 0 | none | `L 4 0 0 0 0 {}` |
| `line … 100` | 134 | 3 invalid writes, 1 invalid read | `L 4 0 0 0 0 {}` |
| `line … 100000` | 1 | invalid reads and writes (8 reports) | not saved |
| `line … -5` | 134 | invalid reads and writes (10 reports) | `L 4 0 0 0 0 {}` |
| `wire … 1` | 0 | none | `N 0 0 0 0 {}` |
| `wire … 100` | 0 | none | `N 0 0 0 0 {}` |
| `wire … 100000` | 0 | invalid reads and writes (16 reports) | `N 0 0 0 0 {}` |
| `wire … -5` | 1 | invalid reads and writes, uninitialised-value jumps (21 reports) | not saved |

So a position inside the array's spare capacity but past its count leaves the slot at the count
unwritten (the file gets a zero object) and stores the real one beyond the count, where it is
lost, with no report from any tool; a position further out, or below -1, writes outside the array.
Valgrind reported that for every such call except `rect … 100000`, where the write landed
somewhere neither the run nor valgrind noticed.

## Cause (by reading code)

- `rect` in `xschem_cmds_r`, `line` in `xschem_cmds_l` and `wire` in `xschem_cmds_w`
  (`src/scheduler.c`) each read the position with a bare `if(argc > 6) pos=atoi(argv[6]);` and
  pass it to `storeobject()`.
- `storeobject()` (`src/store.c`: its LINE and xRECT arms, and `wire_store()` for WIRE) uses it as
  given:
  `if(pos==-1) n=<count>; else { for(j=<count>;j>pos;j--) <shift>; n=pos; }`.
  `check_line_storage()` / `check_box_storage()` / `check_wire_storage()` only make room for one
  more object at the end, so `n` is never checked against the count or the capacity.
- **The missing check:** a position must be `-1` or `0 <= pos <= count`, where count is
  `xctx->rects[xctx->rectcolor]`, `xctx->lines[xctx->rectcolor]` or `xctx->wires`. Nothing enforces
  it, in the verbs or in the store functions.

## Open item (as filed; built on 2026-11-28, see below)

1. Refuse an out-of-range position with a Tcl error in the three verbs (and, defensively, clamp
   or refuse it in `storeobject()` / `wire_store()`, whose other callers pass -1 or an index they
   computed). Built.

## Fixed (2026-11-28, backlog batch, crew A, on `21480dcfc`)

Everything above this heading is the record as filed and describes the tree before the fix.

### What was built

- **The three doors refuse.** `scheduler_insert_pos()` (`src/scheduler.c`) is called by the
  `rect`, `line` and `wire` verbs in place of the bare `atoi()`. A position that is not `-1` and
  not in `0 .. count` is refused before `push_undo()`, before anything is stored and before the
  sheet is marked modified. The error names the cure, for example: *xschem rect: position 100 is
  not in the array of rectangles on layer 4, which holds 0: give -1 to append, or a position from
  0 to 0. Usage: xschem rect x1 y1 x2 y2 [pos] [propstring] [draw] (the layer is the current one:
  xschem set rectcolor <layer>)*. The number goes through `strtol()` into a `long`, so a number
  too big for an `int` is refused instead of wrapping (`4294967295` used to be read as `-1`, an
  append, and `4294967296` as `0`).
- **The store factories clamp.** `store_insert_pos()` (`src/store.c`) is called by
  `storeobject()` (its LINE and xRECT arms), `wire_store()`, `store_arc()` and `store_poly()`. A
  position outside `-1, 0 .. count` is stored as an append, and the factory says so through
  `dbg(0, ...)`. Clamp and not refuse, because every caller goes on to use the object it asked
  for: the count went up by one, `wire_store()` returns the index it stored at, the `rect` verb
  reads slot `count - 1` back. A store that silently did nothing would send those callers to slot
  -1 of an array that did not grow. `place_symbol()` (`src/actions.c`) already appended for a
  position past the count; it now does so for one below -1 too (it used to shift from slot 0
  downwards and write before the array).
- **The index family.** Every other verb of `src/scheduler.c` that hands an insert position to a
  store function passes the constant -1 (`arc`, `polygon`, `instance`, `place_symbol`, the pin
  and label placers; `create_text()` takes no position), so the three verbs above were the only
  doors. The verbs that take an object index, a layer or a level from the command line were
  measured with -5 and 100000000 under valgrind, one process a call (the list is in the
  receipt). Two had the same missing bound and are fixed:
  `xschem select line|rect|arc|poly <layer> <n>` read the count of that layer before it asked
  whether the layer exists (the test is reordered), and `xschem logic_set <n>` /
  `xschem logic_set_net <net> <n>` used the level as an index into the level table of
  `logic_set()` (`src/hilight.c`) with no bound (`scheduler_logic_level()` refuses a level
  outside the documented ones and lists them).
- **Two more doors of the index family, found by the verifier.** `xschem raw value <node>
  <point> <dataset>` and `xschem raw values <node> <dataset>` (their arms in `xschem_cmds_r`)
  read the point count of the dataset before they asked whether the results file holds it. The
  sweep above ran with no results file loaded, where `xschem raw` is refused before any arm,
  so it could not see them. With a file loaded, a dataset just past the last one read inside
  the heap (`raw values` then answered as many zeros as the number it found there) and one
  far out killed the process. Both arms now ask `dataset < raw->datasets` first, as `raw set`
  and `raw points` already did. A dataset the file does not hold answers nothing, with no
  error: that is what `calc::overshoot` (`src/calculator.tcl`) already expects of it.
- **A test seam**, `xschem test_store_pos rect|line|wire|arc|polygon|instance pos at [symbol]`,
  hands a position as given to the store factory of that type. It exists because the doors now
  refuse before a factory is reached and every other caller passes -1, so the factories' own
  bound could not be driven from any verb. It is not bound to a key, a menu or a toolbar item and
  is not logged.
- **A second fixture with the same mistake.** `tests/headless/test_getprop_index_bounds.tcl`, a
  registered suite, drew its rectangle with `xschem rect 4 0 0 50 50` (layer first, so 50 was the
  position). The door now refuses that, so the fixture sets the layer and draws the rectangle the
  plain way. No other script in the tree calls a door with a position past the end.
- The usage text of the three verbs says what a position may be (the comments above the verbs in
  `src/scheduler.c`, and `doc/xschem_man/developer_info.html`).

### The rows

`tests/headless/test_obj_pos_bounds_1719.tcl`, registered in `hcases` and `dcases` of
`tests/run_regression.tcl`; its helper is `tests/headless/obj_pos_bounds_child.tcl`.

- Band **T** is the table above, one process a call: the refusal and its wording, the sheet
  untouched, the saved file holding exactly what was drawn afterwards, the process alive. After
  the table come the same legs for position -2, the doors' lower edge (one below the word that
  appends), which the table does not have.
- Band **S** drives each store factory through the seam after two appends. The positions start
  with the two edges of the bound, 3 (one past the append slot: the first row of the table
  above, at the factory) and -2, then one inside the spare capacity, one past the capacity and
  one further below: the object is appended, the first two stay where they were, the factory
  says so on stderr. A bound that is off by one lets through the edge and nothing else, so the
  rows further out could not hold it.
- Band **F** hands a layer far outside the layer table to `xschem select` and a level far
  outside the level table to `xschem logic_set[_net]`, one process a call.
- Band **R** loads a results file with one dataset (`tests/headless/data/probe_1724_tran.raw`)
  and calls `xschem raw value` and `xschem raw values` with the first dataset the file does not
  hold and with ones further out, one process a call: nothing is answered, the process is
  alive. A dataset the file holds, and -1 for all of them, still answer through both verbs.
- Band **V** runs in the suite's own process: a valid position still inserts where it says (the
  saved file is read back in order), the append slot and -1 append, a refusal costs no undo
  step, the numbers `atoi()` wrapped are refused, the documented logic levels are still taken.
- Band **M** runs every call of T, S, F and R, and the layers just outside the table, in one
  process under valgrind (a `skip:` line where valgrind is not installed). It also holds that
  the results file was loaded when the raw calls were made.

### Still open

1. **A position that is not a number is still read as 0**, as `atoi()` always read it, and so is
   stored at the front. This is kept on purpose: the scripts of `tests/create_save/tests` write
   `xschem wire x1 y1 x2 y2 {lab=...}`, with the attribute string in the position slot, and
   refusing it would turn each of those lines into an error. Whether such a call should be
   refused (or the string taken as the attribute) is the user's decision; row V of the suite
   only holds that the call is still accepted.

### Not part of this issue: filed as issue 1782

Three things seen while building, each with a reproduction in issue 1782 and in
`doc/claude/backlog_1128_batch/receipts/A-fix.md`: the `rect` verb draws a rectangle inserted at
a position with the ellipse attributes of the LAST rectangle of the layer; `xschem logic_set`
without a display prints two `tclvareval(): error executing .statusbar.12 ...` lines a call; and
`xschem logic_set <n> <num>` with a very large `num` does not come back.

### Decisions that are the user's

On the rulings page of 2026-11-28 (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd), each with what is built and the other choices:

1. Text where a position is expected is still accepted and read as position 0 (item 1 of
   "Still open").
2. `xschem raw value` and `xschem raw values` answer nothing, with no error, for a dataset the
   file does not hold. The other choice is a Tcl error naming the datasets it holds;
   `calc::overshoot` (`src/calculator.tcl`) tests for the empty answer.
3. The test-only verb `xschem test_store_pos` ships in the binary. Without it the bound in the
   store functions has no row.
