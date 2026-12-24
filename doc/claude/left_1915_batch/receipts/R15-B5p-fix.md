# R15 batch 5, item p: the editor's own symbols are found through the library registry; where one is not found the command does nothing and says why (issue 2384)

Asked for by the user on 23 December 2026 ("Can you look at ... FIX_find_file_first_registry_only_session.md and
incorporate it - it should boost UX"); it has the root of the older fault "Place net wire label with a block
selected takes the block in hand". Built on `785b782e3`; the code before it is `5b01cb08e`. The full record of
the measurements, the probes and the logs are kept with the batch's papers, outside the tree.

**Procs and functions changed or added**

- added, `src/xschem.tcl`: `own_symbol_path`, `own_symbol_library`, `own_symbol_missing_say`,
  `place_reload_launcher`
- changed, `src/xschem.tcl`: `pin_label`, `reroute_net`, `create_pins`, `add_lab_no_prefix`, `add_lab_prefix`, the
  command of the entry Simulation > Graphs > `Add waveform reload launcher` (in the proc that builds the menus)
- added, `src/actions.c`: `sch_pin_symbol_ask()` (static), `sch_pin_symbol_found()`, `wire_label_symbol_found()`
  (both declared in `src/xschem.h`)
- changed, `src/actions.c`: `add_pin_stubs()` (answers -1), `attach_labels_to_inst()`, `place_net_label()`,
  `place_sch_pin()`, `place_wire_label()`
- changed, `src/callback.c`: `act_add_pin_stubs()`
- changed, `src/scheduler.c`: the `add_pin_stubs` arms of `run_core()` and `core_log_action()` (a new static
  `pin_stubs_no_symbol`), the `-place` arms of `add_sch_pin` and `add_wire_label` in `xschem()`
- changed, `src/save.c`: `create_sch_from_sym()`
- suites: new `tests/headless/test_own_symbols_through_the_registry_2384.tcl` (both lists); turned rows in
  `tests/headless/test_add_wire_label.tcl` (0241 H7), `tests/headless/test_left_form_and_thing_in_hand_2373.tcl`
  (D5, D8, D9, F1, F2) and `tests/headless/test_put_down_selects_2303.tcl` (six `W-` rows of the session log)
- papers: the issue file, `NUMBERING.md`, a question in `src/startup_quiz_bank.tcl` (topic `Labels and pins`,
  which held five)

## What was added in the third commit

Measured first, on the second commit, with the session log and a private display:

- `xschem attach_labels 1` typed in the Command window in a session that finds the three labels and no pin; while
  its form waited, a script asked for an input pin (`xschem net_label 2`: the sentence, nothing in hand); the form
  answered OK. The two labels WERE attached and the log held `# declined: xschem attach_labels 1`, no live line.
- Three typed lines of a wire or two and one of `xschem print_hilight_net 0`, `4`, `2`, the symbol found nowhere:
  the wires were drawn, the log held no live line of them and the comments `# declined: create_pins` (or
  `add_lab_no_prefix`, `add_lab_prefix`) and `# declined: xschem print_hilight_net`. That log given again where
  the symbol is found ended with 6 wires where the session had ended with 10.

What is built:

- **A verb answers for itself.** The three cores that can return for want of their symbol answer by the value
  they return (`add_pin_stubs()`, `attach_labels_to_inst()`, `show_unconnected_pins()`); the verb's own arm in
  `run_core()` writes that answer into a variable local to `src/scheduler.c`, which nothing outside that file
  can write. `perform_action()` starts it for the verb it runs and puts the outer verb's back after it, so a
  verb carried out inside another's wait takes nothing of that one's answer and leaves nothing in it. The
  session's count (`own_symbol_said()`) is read only round `print_hilight_net()`, whose core waits for nothing.
  After: the labels attached, `xschem attach_labels 1` a LIVE line.
- **The list helpers.** `create_pins`, `add_lab_no_prefix` and `add_lab_prefix` tell the wrapper of the press only
  where their own name is a command of the wrapper's line (`own_symbol_helper_declined`, `src/xschem.tcl`); inside
  `xschem print_hilight_net ...` that command tells the wrapper itself. After: each wire a LIVE line, the door
  `# declined: xschem print_hilight_net`, and the log given again ends with the session's 10 wires. Typed by its
  name a helper is still its comment.
- **`dispatch_input_action()`** (`src/callback.c`) reads as in the first commit: the lines the second commit added
  there were reached by no key and driven by no row.
- **Rows.** P1 (the first shape above, with the stubs asked for and refused in the same wait: red on the second
  commit), P2 (the mirror: the outer verb does nothing, another carried out before it returns does its work), L1
  and L2 (the three lines, and their log given again: red on the second commit), K4 (a registry whose `devices`
  holds the file as a cell folder, started where the walk finds another copy: the registry's file, saved as
  `devices/lab_pin`), R1 reads the selection too, M6 follows the count to the one place that still reads it (a
  typed `xschem print_hilight_net 0`).
- **Mutants of this commit.** The session's count back in `perform_action()` (built): P1 red. The helper tells
  again: L1 and L2 red. The walk's file always taken where the walk finds one: K4 red (and M5, whose own text is
  then not found).
- **Papers.** The comment over `own_symbol_path` and the issue file say what is asked of the registry's file (a
  name of its library), with the limit of a DEFINE line the registry cannot name; the issue file says "no live
  line" for the door typed alone, by its entry and by its key, and that a proc, `catch` or `source` round a door
  stays live as typed; the limit of the status line names the entries the sentence now carries; the stamp's day
  is the day of this commit.
- Where the section below says that `perform_action()` and the key dispatch read the count, this section holds.

## What was added in the second commit

Measured first, on the first commit: a session that found no symbol left LIVE lines in its session log at
seven doors (`xschem attach_labels`, `xschem show_unconnected_pins`, `xschem make_sch`,
`xschem print_hilight_net 0` and `4`, `xschem add_sch_pin -place`, `xschem add_wire_label -place`, typed or by
the menu's entry, and a typed `create_pins`); that log given again where the symbol is found ended with 13
instances, 6 selected and a paste in hand where the session had ended with 2 instances and nothing in hand.

- **Every door declines.** `own_symbol_missing_say` counts its calls (`::own_symbol_missing_said`); C reads the
  count (`own_symbol_said()`, `src/actions.c`) before and after a command at the places that write its line:
  `perform_action()` (the stubs, `attach_labels`, `show_unconnected_pins`), the `print_hilight_net` arm, and the
  key dispatch for an action carried out in C (`dispatch_input_action()`, `src/callback.c`). Where it moved, the
  wrapper of the press is told (`own_symbol_declined()`): the comment of a door that did nothing, never a live
  line. `create_sch_from_sym()`, the two `-place` arms and the three list helpers tell the wrapper themselves.
  The static `pin_stubs_no_symbol` of the first commit is gone: the stubs go by the same count. After: the same
  session's log holds its own four live lines, and given again it ends as the session ended (2 instances, 2
  wires, nothing selected, nothing in hand).
- **Never worse than the walk.** `own_symbol_path`: where the registry's file has no name of its library
  (`lib_qualified_rel` answers nothing: a flat folder) and the walk finds the file, the walk's file is taken. A
  session with the stock library path and a registry whose `devices` is a flat folder outside that path saves the
  bytes it saved before the first commit; a registry alone with a flat `devices`, started where the walk finds
  nothing, takes the flat file as before this commit.
- **The Highlight entry.** `show_unconnected_pins()` (`src/netlist.c`) asks `attach_labels_symbols_found()` under
  its own name before it selects: found nowhere, the selection is as it was and the sentence names
  `Show labels on unconnected instance pins`.
- **The sentence.** For a registry that has a library `devices`: the folder on the library path first, then the
  cell put into that library; no word of pointing `DEFINE devices` elsewhere. The other wording is as it was.
- **Rows.** New in the suite: C13 (every door, typed and by its entry), C14 and C14b (real keys, and the
  control), C15 (by a script), R1 (a session's log given again), C8 and C8b (the way out each wording names
  first, and the second one of the first wording), F13 and F14 (the Highlight entry), K1 to K3 (the flat
  folder), M5 and M6 (two more mutants). `test_put_down_selects_2303` holds the exact name
  `devices/lab_wire`.
- Where the earlier sections of this receipt say otherwise, this section holds: choice 4 now covers every door;
  the rows C7 and C8 follow the folder on the library path; finding F4 is narrowed to a session where the walk
  finds nothing.

## What the user saw, and why

Measured on BEFORE first, on a private display, with a real Space key, a real Escape and a real pointer.

| start | real Space, an instance with open pins selected | Symbol > `Place net wire label`, an instance selected |
|---|---|---|
| a registry only, a folder outside the tree | no stub, the sheet pans, nothing said | nothing placed, the instance rides the pointer, Escape deletes it |
| a registry only, the tree's root | stubs, saved as `xschem_libraries_oa/devices/lab_pin/symbol/lab_pin.sym` | a label in hand |
| stock (a library path) | stubs, saved as `lab_pin.sym` | a label in hand |

The same with the tree's own `sky130A/cadence_style_rc` (the user's start line runs it from the tree's root): the
stub labels are saved with a reference into `xschem_libraries_oa`, a library the workarea's registry does not name.

Cause: every site asked `find_file_first <name>.sym`, a walk of `pathlist`, which is the start folder where the
library path is empty (`set_paths`). `place_net_label()` did not read `place_symbol()`'s answer and started a move
of whatever was selected. `act_add_pin_stubs()` treats "no stub" as "not my key".

## What is built

See the issue file's "What it does now". In one line each:

- `own_symbol_path`: the registry's library `devices` first (a library.defs file must define it; the file must be
  there), then the walk. In Tcl, beside `find_file_first`, because the registry is Tcl and every site asked Tcl.
- Found nowhere: nothing is done and `own_symbol_missing_say` says the sentence (Command window or stderr, and the
  status line), in the form of `bar_press_refused_say` (issue 2375).
- The root of the block in hand is one place, `place_net_label()`: the move starts only for an instance that was
  placed. Siblings that had the same root and are cured with it: the pin label, the two ports, a type that names
  no label, and a symbol view (all four measured on BEFORE: the selection went into the hand).
- Space does not pan where the stubs could not be made for that reason; its other declines are as they were.

## Rows, red first

`tests/headless/test_own_symbols_through_the_registry_2384.tcl`.

- BEFORE (a copy of the suite in my records, run through BEFORE's launcher): with the session log 41 rows red and
  12 green (the controls C3, C4, D1 to D5, G1 to G4, T1); on the display arm, an earlier cut of the suite, 32 red
  and 12 green. Row E1 there, by a real press on `Symbol` and a real press on the entry: the instance in hand, 1
  instance of 2 after a real Escape.
- On my copy with the binary still the old one and the new Tcl (before `make`): the rows the C code carries were
  red: B1, B3, C1, C2, C5, C8, E1, E2, E4, E5, E6, E7, F1, F2, F3, F4, F7 (five of six commands), F8, F9, F11, F12,
  M0, Z1. That run is the mutant "the C sites do not ask the lookup, and the old fall-through into the move and
  the pan" (`rows_oldbin_display.txt`; four more rows were red there for a fault of the suite's own fixture,
  repaired since: C4, C7, D4, G1).
- After: display 49 rows, no display 43, with the session log 57; the `skip:` lines name the rows an arm cannot
  run. Once more in a home that already held another suite's files (`XSCHEM_TEST_HOME`): 49, green.
- Mutants inside the suite (each puts the proc back and row M4 holds that the roads are whole again):
  M1 the registry not asked (the registry-only session makes no stubs: B1's reason); M2 the file's being there
  not checked (the sheet is changed with the file in no library: A2, C1); M3 the sentence dropped (C2, E2, F7).
- The stock session: `saved_stock.sch` written by the same probe on BEFORE and on my copy is the same bytes
  (md5 `f50765e80c21...`); rows G1 to G4.

## Rows of other suites that held the opposite, turned in the same change

1. `tests/headless/test_add_wire_label.tcl`, rows 0241 H7: they reached "a placement armed over the user's own
   partial selection" by `net_label 0` with the label's symbol made unresolvable, which is this fault.
   `0241 H7 partial: armed` (expected 1) is now `nothing is armed (issue 2384)` (0), with a new row that the three
   wires are still grabbed; the two "wires survive" rows stay. What it protected, the filter of
   `select_placement_preview()` for a partial selection, has no row of its own any more (the issue file's Open 3).
2. `tests/headless/test_left_form_and_thing_in_hand_2373.tcl`, rows D5, D8, D9, F1, F2 (red on the display arm
   after the cure): its session has a registry that defines `devices` and writes the library path by its
   qualified name, so the walk still went over the stock folders and the labels and pins were named
   `lab_wire.sym`, `ipin.sym` and so on. They are named through the registry now (`devices/lab_wire`; the rows
   read the last part, `lab_wire`). Eight literals turned, the reason written in the proc `brief`.

3. `tests/headless/test_put_down_selects_2303.tcl`, six rows that run with the session log only
   (`W-user-label-key-*`, `W-stock-label-key-*`, `W-user-label-on-wire-*`): they matched the put-down's line of a
   net label as `xschem instance *lab_wire.sym ...`; in their session, which has a registry, the line now reads
   `xschem instance devices/lab_wire ...`. Three literals turned to `*lab_wire*`, the reason written above the
   table of the rows. Everything else those rows hold (the count of lines, the selection, the replay) was green.

Any suite whose session has a registry that defines `devices` and that pins the NAME of a label or pin the editor
placed sees the same change: that is the item's own effect. Searched for: the suites whose session has such a
registry (their own `DEFINE devices`, or one of the shared fixtures that write one) and that name one of the
eight files; of those, the ones that place through one of these commands are the two last above,
`test_op_annot`, `test_own_deselect_line_2278` (both green as they are) and the new suite.

In this tree's registry library `xschem_libs_newsym/devices` the files `ipin`, `opin`, `iopin` and `lab_show`
differ from the stock ones (attributes of the pin's rectangle); a registry session now places the registry's
copy, the one its sheets' own references resolve to.

## Step 3 (`trace_set_vars`): not built, by the brief's stop rule

264 files under `tests/` (263 under `tests/headless`; 296 lines, 272 of them `set ::XSCHEM_LIBRARY_PATH {}`) and
one generated script (`tools/migrate/ase_migrate.py`) write the qualified name. Today each keeps the stock folders
of the walk; with the cure each would walk its start folder. The user's `xschemrc` writes neither name; the
design workarea's two rc files write the plain name once each and the qualified name never. Counted on 23
December 2026 at 20:36. Row T1 states the limit.

## Step 4 (existing sheets): 3

3 of the tree's 4756 tracked `.sch` and `.sym` files reference these symbols as
`xschem_library/devices/<name>.sym` (12 lines), a folder that is a library of no registry. None changed.

## Choices I made that the brief does not spell out

1. "A session that has a registry" is read as: a library.defs file defines a library `devices`
   (`library_defs_registry`). The libraries a stock session finds by the names of its path's folders are not asked,
   so a stock session is byte for byte what it was. The other reading: any library named `devices`, also one found
   on the path.
2. The registry's `devices` wins over a copy on the library path where both hold the file (the brief's "asks the
   registry first").
3. `add_pin_stubs()` answers -1 for "no symbol"; the Space key is then TAKEN (no pan) and writes no line.
4. `xschem add_pin_stubs` with no symbol writes no live line into the session log (the menu's entry leaves
   `# declined: xschem add_pin_stubs`, a typed line becomes its comment). The other reading of "its answer stays
   what it was": the live line stays too; a replay in a session that finds the symbol would then make stubs the
   session never had. The same for a typed `xschem net_label <n>`, for the menu's label and port entries
   (`# declined: xschem net_label 0`; they wrote no line before) and for the launcher's entry.
5. The two boxes of `Attach net labels to component instance` and `Make schematic from symbol` are replaced by the
   sentence (they named no file and no cure). The other option: keep the box and add the sentence.
6. The lookups of `Attach net labels` (three files) and `Make schematic from symbol` (four) are a chain: the first
   file not found is said and the others are not asked.
7. The same sentence is not written into the Command window a second time while it is the last line there (a
   form places its symbol anew at every key). The status line carries the short form each time.
8. `place_net_label()` asks for the symbol BEFORE it ends a wire, a shape, a placement or a paste under way; a
   symbol view and a type that names no label return at once, silently.
9. The entry `Add waveform reload launcher` runs a proc, `place_reload_launcher`; the session log's line of that
   pick is the proc's name.
10. `NUMBERING.md`: 2384 is recorded as taken ahead of the pointer, and the pointer stays at 2377 (2377 to 2383,
    2385 and 2386 are still kept for the batch's other items).
11. The add-wire-label and add-pin forms: the check is at their `-place` command; the form itself still opens.

## Join

- `src/scheduler.c`: the `add_pin_stubs` arm of `core_log_action()` keeps its three pinned lines once each
  (`const char **aps = my_malloc`, `aps[j] = argv[j];`, `log_action_argv(argc, aps);`), now inside an `else`; the
  arm of `run_core()` assigns `pin_stubs_no_symbol` from the call.
- `tests/run_regression.tcl`: one line in each list, before `"headless/test_stdin_tcp_log"`.
- `src/startup_quiz_bank.tcl`: one entry appended at the end, `own-symbols-through-the-registry`.
- A tree that has its own placing door for these symbols calls `own_symbol_path <name>.sym {<command's name>}`
  in the place of `find_file_first <name>.sym`; that is the one call.

## Gaps I know of

- Driven by a hand: the Space key, Escape, the `m` key, and Symbol > `Place net wire label` by a real pointer.
  NOT driven by their own keys and forms, only by the command each gives: the Add Wire Label form, the Add Pin
  form, Ctrl+P, Ctrl+Shift+P, Alt+Shift+L, Shift+H, Ctrl+L, the three list entries, the launcher's entry (by
  `invoke`), the Command palette's rows, the Cadence key file's keys.
- Not tried: two windows or a detached tab (which status line carries the sentence), the Command window closed,
  a second ASE-L session window, Windows.
- A FLAT library `devices` in the registry: measured once by a probe (F4), no row.
- `reroute_inst`, `reroute_net`: by their proc `pin_label` only.
- No mutant binary was built for the C part; the run on the old binary stands for it.

## Findings

### F1 (older, on the item's road, MEDIUM): the user's own start saves stub labels into a library no registry names
`./sky130A/run.sh` from the tree's root, Space on an instance: BEFORE the labels are saved as
`xschem_libraries_oa/devices/lab_pin/symbol/lab_pin.sym`. Cured for new stubs. Sheets saved so far keep it; a
count of the user's own sheets was not taken (their workareas are not mine to read into).

### F2 (older, LOW): `find_file_first` answers a Tcl list
A path with a blank comes back in braces and the C sites take it as the path. Not touched (the stock answer must
not move). To see it: a library path folder with a blank in its name, Space on an instance.

### F3 (older, LOW): the three list helpers take the other pins' folder from `ipin.sym`
Where the walk finds `ipin.sym` in a library of cell folders that no registry names, `opin.sym` is looked for in
`ipin`'s own folder. With the registry asked first this no longer happens in a workarea session.

### F4 (older, LOW): a symbol of a FLAT registry library is saved with its full path
A registry-only session whose `DEFINE devices` names a flat folder (`<folder>/lab_pin.sym`), started outside the
tree: the lookup finds the file and the stubs are made (BEFORE: none), and each label is saved as the file's full
path, while the sheet's own resistor reads `devices/res.sym`. `lib_qualified_rel` names nested libraries only;
that holds for every symbol placed from a flat registry library, not for these eight alone. Not touched: a cure
there moves what a stock session saves. Measured by a probe (`after_probe4.txt` in the records); the issue file's
Limits say it.

## What the driver must decide

1. Step 3 (`trace_set_vars`): leave, or build it with a sweep of the 264 test files.
2. The 0241 H7 rows lost their road (Open 3 of the issue file): accept, or ask for a row of the filter by another
   road.
3. Choice 4 (no live line for stubs not made) and choice 5 (the two boxes replaced).
