# 2384 — The editor's own symbols are found through the library registry; where one is not found the command does nothing and says why

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-23 fix=taken open=3`

The symbols the editor itself places (the net labels `lab_pin`, `lab_wire`, `lab_show`, the
pins `ipin`, `opin`, `iopin`, `generic_pin`, the `launcher`) were looked up by a walk of the
library path alone. In a session whose libraries come from a `library.defs` file alone that
walk is a walk of the folder xschem was started in. Now the library `devices` of the registry
is asked first, and a command whose symbol is found nowhere does nothing and says one
sentence. Suite: `tests/headless/test_own_symbols_through_the_registry_2384.tcl` (registered,
both lists).

## What a designer did and saw

A workarea whose configuration file sets `library_registry_defs_only 1` and an empty
`XSCHEM_LIBRARY_PATH` (the tree's `sky130A/cadence_style_rc` does) has its libraries from a
`library.defs` file. An empty library path becomes the folder xschem was started in
(`set_paths`), and `find_file_first` walks that folder.

- Started in a folder that holds no symbols: an instance with open pins selected, the Space
  key: no stub, the sheet panned, nothing was said. `xschem add_pin_stubs` in the Command
  window: nothing added, nothing said. Symbol > `Place net wire label` with a block selected:
  no label came, the BLOCK rode the pointer, and Escape deleted it (one `u` brought it back).
- Started in the tree's root, which is where `./sky130A/run.sh` is typed: the walk took the
  first `lab_pin.sym` it met, the copy under `xschem_libraries_oa/devices`. The workarea's
  registry does not name that library, so every stub label was saved as
  `xschem_libraries_oa/devices/lab_pin/symbol/lab_pin.sym`, a reference that resolves only
  when xschem is started in that folder.
- The registry, which defines the library `devices`, was never asked.

## Why

Every site asked `find_file_first <name>.sym` (`add_pin_stubs()`, `attach_labels_to_inst()`,
`place_net_label()`, `place_sch_pin()`, `place_wire_label()` in `src/actions.c`;
`create_sch_from_sym()` in `src/save.c`; `pin_label`, `create_pins`, `add_lab_no_prefix`,
`add_lab_prefix` and the entry `Add waveform reload launcher` in `src/xschem.tcl`).
`place_net_label()` did not read what `place_symbol()` answered: with nothing placed, the
selection stayed as it was and the move it started next took THAT selection into the hand.
`act_add_pin_stubs()` (`src/callback.c`) treats "no stub was made" as "the key is not mine",
so the Space key fell through to its pan.

## What it does now

- `own_symbol_path` (`src/xschem.tcl`) is the one lookup of these files. Where a
  `library.defs` file defines a library `devices`, that library is asked first, the way a
  sheet's own reference `devices/<name>` is resolved, and its answer is taken when the file
  is there. In every other case the walk of the library path answers, as before.
  - A session with a library path and no `library.defs` is answered exactly as it was: the
    saved text of a sheet with stubs is the same bytes as before.
  - The registry defines no library `devices`: the walk.
  - That library does not hold the file: the walk.
  - Two `library.defs` files define `devices`: the one the registry itself keeps (the file
    read last) is the one asked.
- In a registry-only session the stubs, the labels and the pins are saved with the
  registry's reference (`devices/lab_pin`), wherever xschem was started.
- A command whose symbol is found nowhere does nothing to the sheet, the selection or the
  hand, pushes no undo step, and says one sentence, whole in the Command window (on stderr
  where there is none) and short on the status line:

  `Add pin stubs + labels: nothing was placed. The symbol file 'lab_pin.sym' was not found: the library 'devices' of the library registry (<its folder>) does not hold it, and neither does a folder of the library path. Make the line DEFINE devices of your library.defs file name the library that holds lab_pin.sym, or add that library's folder to XSCHEM_LIBRARY_PATH, then do it again.`

  and, where no `library.defs` file defines `devices`:

  `<command>: nothing was placed. The symbol file 'lab_pin.sym' was not found: no library.defs file defines a library 'devices', and no folder of the library path holds it. Add the folder that holds lab_pin.sym to XSCHEM_LIBRARY_PATH, or define the library 'devices' in a library.defs file that XSCHEM_LIBRARY_DEFS names, then do it again.`

  Status line: `Not done: add the folder of 'lab_pin.sym' to XSCHEM_LIBRARY_PATH, or DEFINE devices in library.defs (Add pin stubs + labels)`
- The Space key with something selected whose stubs cannot be made for that reason says the
  sentence and does not pan. Where it makes no stubs for another reason (nothing selected, a
  read-only view, nothing to stub, a move under way) it does what it did.
- `xschem add_pin_stubs` answers a script as it did (no error, an empty result) and says the
  sentence. Its line is not written live into the session log: the menu's entry leaves the
  comment `# declined: xschem add_pin_stubs`, a typed line becomes its comment. The same
  holds for a label or a port that was not placed (`# declined: xschem net_label 0`) and for
  the launcher (`# declined: place_reload_launcher`): given again in a session that finds
  the symbol, a live line would place what the session never had.
- A label or port that was not placed is never followed by a move of what is selected:
  `place_net_label()` starts the move only for an instance that was placed. That also holds
  in a symbol view, where an instance cannot be placed, and for `xschem net_label` with a
  number that names no label.
- The Add Wire Label form and the Add Pin form ask for their symbol before they let the
  selection go and push their undo step.
- `Attach net labels to component instance` and `Make schematic from symbol` say the sentence
  where they showed a box that named no file and no cure
  (`attach_labels_to_inst(): location of schematic labels not found`).
- `Create pins from highlight nets` and the two `Create labels from highlight nets` entries
  write and paste nothing where the symbol is found nowhere; they pasted instances of a
  symbol that was not found.

## Limits

- Sheets saved before this change keep their references. Of the tree's committed sheets, 3
  (counted on 2026-12-23) reference these symbols through a folder that is a library of no
  registry (`xschem_library/devices/<name>.sym`); none was changed. A sheet a designer saved from a
  workarea started in the tree's root may carry stub labels of the form
  `xschem_libraries_oa/devices/lab_pin/symbol/lab_pin.sym`; it resolves as it did.
- A library `devices` of the registry that is a flat folder (`<folder>/lab_pin.sym`, no
  `lab_pin/symbol/`) is found, and the instance is then saved with the file's full path:
  that is how `rel_sym_path` names any symbol of a flat library in a registry-only session.
- The three list helpers and `Make schematic from symbol` take the folder of the other pins
  and of the label from where `ipin.sym` was found. Found by the walk in a library of
  cell folders that no registry names, that folder is the pin's own and the others are not
  in it, as before.
- The Add Wire Label and Add Pin forms stay open where their symbol is found nowhere; the
  sentence is in the Command window and on the main window's status line, not in the form.
- At a main window 1366 pixels wide the status line cuts the END of the short form for the
  two longest command names (`Attach net labels to component instance`, `Add waveform reload
  launcher`): the way out is whole, the command's name in brackets is cut. At 1920 it is whole.
- `reroute_inst` and `reroute_net` (script helpers) still go on with their own steps where
  the label was not placed; the sentence is said once a call.
- `xschem attach_labels` and `xschem print_hilight_net` (the three list entries) write
  their line into the session log as they did where nothing was attached or pasted.
- A library path written with its qualified name (`set ::XSCHEM_LIBRARY_PATH ...`) still
  does not set the folders of the walk (`trace_set_vars` compares the name as it was
  written). Row T1 states it.
- In a symbol view the label and port commands do nothing and say nothing, as
  `xschem add_sch_pin` and `xschem add_wire_label` do there.

## Open

1. `trace_set_vars`: compare the name without a leading `::`? In this tree most suites that
   make a registry-only session write the qualified name and today keep the stock folders of
   the walk; each would walk the folder it was started in (the dated count is in the receipt).
   No configuration file of a user that was looked at writes it.
2. The stub labels a workarea session saved with a reference into a library no registry names:
   a utility that lists them (and, asked, rewrites them to `devices/<name>`)?
3. The rows of issue 0241 that fenced the filter of `select_placement_preview()` for a
   partial selection used this fault as their road (`net_label 0` with the symbol not
   found). They now hold that nothing is armed; the filter has no row of its own.

## Rows

`tests/headless/test_own_symbols_through_the_registry_2384.tcl`, on the three arms. The
registry is a `library.defs` of the suite's own in a folder outside the tree.

- A: what the lookup answers in each kind of session, and the sentence's second wording.
- B: a real Space key in the registry-only session: the stubs, their reference, the saved
  text, the line of the session log.
- C: the file in no library: nothing changes, the sentence in both places, no pan, no live
  line; the two cures followed.
- D: a real Space key where it makes no stubs for another reason.
- E: Symbol > `Place net wire label` with an instance selected, by a real press on `Symbol`
  and a real press on the entry; the siblings; a symbol view.
- F: the other commands. G: the stock session. M: the lookup with one part taken out.
- T: the limit of the qualified name. Z: no box of the product on any of these roads.
