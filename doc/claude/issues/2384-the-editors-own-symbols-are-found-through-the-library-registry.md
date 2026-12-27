# 2384 — The editor's own symbols are found through the library registry; where one is not found the command does nothing and says why

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-24 fix=taken open=3`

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
  - Never worse than the walk. What is asked of the registry's file is the name it is
    saved under, `devices/<cell>`. A file that has that name is taken, whatever the walk
    finds (a library of cell folders, started in a folder where the walk meets another
    copy: the registry's file, saved as `devices/lab_pin`). A file that has no such name
    would be saved under its path on this machine: a library `devices` that is a flat
    folder (`<folder>/lab_pin.sym`) gives none. Where the walk finds the file too, the
    walk's file is then taken, as before: a session with the stock library path and such
    a registry saves the bytes it always saved. Where the walk finds nothing, the
    registry's file is taken.
- In a registry-only session the stubs, the labels and the pins are saved with the
  registry's reference (`devices/lab_pin`), wherever xschem was started.
- A command whose symbol is found nowhere does nothing to the sheet, the selection or the
  hand, pushes no undo step, and says one sentence, whole in the Command window (on stderr
  where there is none) and short on the status line:

  `Add pin stubs + labels: nothing was placed. The symbol file 'lab_pin.sym' was not found: the library 'devices' of the library registry (<its folder>) does not hold it, and neither does a folder of the library path. Add the folder that holds lab_pin.sym to XSCHEM_LIBRARY_PATH, or put the cell 'lab_pin' into that library, then do it again.`

  and, where no `library.defs` file defines `devices`:

  `<command>: nothing was placed. The symbol file 'lab_pin.sym' was not found: no library.defs file defines a library 'devices', and no folder of the library path holds it. Add the folder that holds lab_pin.sym to XSCHEM_LIBRARY_PATH, or define the library 'devices' in a library.defs file that XSCHEM_LIBRARY_DEFS names, then do it again.`

  Status line: `Not done (Add pin stubs + labels): add the folder of 'lab_pin.sym' to XSCHEM_LIBRARY_PATH, or the cell to the library devices`; where no `library.defs` file defines `devices`: `Not done (<command>): ... or DEFINE devices in library.defs`. The command that was not done comes first and the way out after it: the status line cuts a line that is too long at its end (the Limits say what stands at which width).

  The way out that takes nothing away is named first: the folder added to the library
  path. A registry that has a library `devices` is not told to point it elsewhere (that
  would take away every cell its sheets have from it).
- The Space key with something selected whose stubs cannot be made for that reason says the
  sentence and does not pan. Where it makes no stubs for another reason (nothing selected, a
  read-only view, nothing to stub, a move under way) it does what it did.
- `xschem add_pin_stubs` answers a script as it did (no error, an empty result) and says the
  sentence.
- A command that said the sentence and did nothing writes no live line into the session
  log, for the door typed alone, by its entry and by its key: the menu's entry leaves the
  comment `# declined: <its command>`, a line typed in the Command window becomes its
  comment, a call by a script writes nothing, a key writes no line. Given again in a
  session that finds the symbol, a live line would make what the session never had
  (labels, a pin or a paste in hand, a schematic file).
  The commands: `xschem add_pin_stubs`, `xschem net_label <n>`, `place_reload_launcher`,
  `xschem attach_labels`, `xschem show_unconnected_pins`, `xschem make_sch`,
  `xschem print_hilight_net 0`, `2` and `4` (the three list entries; `create_pins`,
  `add_lab_no_prefix` and `add_lab_prefix` typed by their names too), and the two forms'
  commands `xschem add_sch_pin -place` and `xschem add_wire_label -place`. The log of
  such a session, given again where the symbol is found, ends as the session ended.
- A line of several commands typed in the Command window that holds one of these doors is
  taken apart: the line's other commands are live lines, the door is its comment. That
  holds for the three list commands too (`xschem wire ...; xschem print_hilight_net 0;
  xschem wire ...`): the list helper tells the wrapper of the press only where its own
  name is a command of the typed line, so the comment names the command that was typed
  (it named `create_pins`, and the wires of the line were in no live line: the log given
  again lacked them).
- Each command answers for itself. `xschem add_pin_stubs`, `xschem attach_labels` and
  `xschem show_unconnected_pins` are written as a door that did nothing only where their
  own core returned for want of its symbol. `xschem attach_labels 1` waits at its form:
  a sentence that another command says while the form waits (a script, the command port)
  leaves the line of the labels that were attached a live line (it was written as
  `# declined:` although the labels were attached).
- Highlight > `Show labels on unconnected instance pins` asks for its symbols before it
  touches the selection: found nowhere, what was selected stays selected and the sentence
  names that entry (it named `Attach net labels to component instance`, whose work it
  shares, and the selection was let go).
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
  `lab_pin/symbol/`), in a session where the walk finds nothing (a registry alone, started
  in a folder that holds no symbols): the file is found, and the instance is saved with
  the file's full path. That is how `rel_sym_path` names any symbol of a flat library
  there. Before, such a session made no stub at all.
- The lookup does not ask what kind of symbol `devices/<name>` is. A designer's own
  library `devices` whose `lab_pin` has another shape is taken as it is: its stubs may
  name no net, and nothing is said.
- In a registry session the eight files have three spellings: `devices/<name>` (what the
  editor places), `devices/<name>.sym` (the three list helpers, and a pin whose direction
  is changed), and whatever a sheet held. All resolve.
- The three list helpers and `Make schematic from symbol` take the folder of the other pins
  and of the label from where `ipin.sym` was found. Found by the walk in a library of
  cell folders that no registry names, that folder is the pin's own and the others are not
  in it, as before.
- The Add Wire Label and Add Pin forms stay open where their symbol is found nowhere; the
  sentence is in the Command window and on the main window's status line, not in the form.
- The status line cuts the END of a short form that is longer than its field. The command's
  name comes first, so what is cut is the end of the way out; the whole sentence is in the
  Command window. Measured on 26 December 2026 (the stock font, a private screen 1920 wide
  and one 5120 wide, both forms) for `Reroute`, `Add pin stubs + labels`, `Attach net labels
  to component instance` and `Create labels from highlight nets with 'i' prefix`:
  at the main window's stock size (1110 pixels wide on either screen, a status field of 677)
  the name is whole for all four, the second way out is cut for all four (`... or the cell
  to th` for the shortest name) and, for the two longer names, the first too (`... to XSCHEM`,
  `... to XS`); at a main window 1366 wide the line is whole for the two shorter names and
  loses the end of the second way for the two longer; at 1920 and wider it is whole; at 700
  wide the two longer names themselves are cut. With the way out first, as the line was
  written before, the stock window lost the name in brackets whole for every command and
  showed the way out up to `... the library d` (`... devices in libra` where no file defines
  the library).
- A library `devices` of cell folders whose DEFINE line is written so that the registry
  cannot name its files (an absolute path with a doubled slash: the folder is compared as
  the line writes it) counts as a library whose files have no name: where the walk finds
  a copy, the walk's copy is taken, as before the registry was asked; where it finds
  none, the registry's file is taken and saved under its full path.
- A typed line that is not the door itself stays a live line as typed: a proc that calls
  the door, `catch {xschem attach_labels}`, `source <file>` (the rule of issue 2171).
- `reroute_inst` and `reroute_net` (script helpers) still go on with their own steps where
  the label was not placed; the sentence is said once a call.
- A line `reroute_net <old> <new>` typed in the Command window stays a live line (the
  helper goes on with its own steps).
- The keys of these commands write no line at all where nothing was done (the Space key,
  Shift+H, Ctrl+L and Ctrl+P, by real keys), where the menu's entry leaves its comment.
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
3. The rows of issue 0241 that fenced the filter for a partial selection
   (`stamp_placement_preview()`, `src/select.c`: an object that is not wholly selected is
   left out of the stamp) used this fault as their road (`net_label 0` with the symbol not
   found). They now hold that nothing is armed. No road reaches the filter any more, so no
   row holds it: every arm lets the selection go before it makes its thing. Measured with
   three wire ends grabbed, on six arms: `xschem place_text`, the key `t`,
   `xschem net_label 0`, `xschem place_symbol`, `xschem add_sch_pin -place` and
   `xschem add_wire_label -place`; after each the three ends were still grabbed and the
   new thing alone was selected. The filter stays in the code.

## Rows

`tests/headless/test_own_symbols_through_the_registry_2384.tcl`, on the three arms. The
registry is a `library.defs` of the suite's own in a folder outside the tree.

- A: what the lookup answers in each kind of session, and the sentence's second wording.
- B: a real Space key in the registry-only session: the stubs, their reference, the saved
  text, the line of the session log.
- C: the file in no library: nothing changes, the sentence in both places, no pan, no live
  line at any door (typed, by the menu's entry, by a script, by real keys); the way out
  each wording names first is followed.
- P: `xschem attach_labels 1` with its labels found, and in its form's wait a pin and the
  stubs asked for where their symbol is found nowhere: the labels attached, the line live;
  the mirror (the outer command does nothing, another carried out before it returns does
  its work). L: three typed lines of a wire or two and a list command: the wires live, the
  door its comment, and that log given again ends as the session ended.
- D: a real Space key where it makes no stubs for another reason.
- E: Symbol > `Place net wire label` with an instance selected, by a real press on `Symbol`
  and a real press on the entry; the siblings; a symbol view.
- F: the other commands; the Highlight entry with an instance selected. G: the stock
  session. K: a library `devices` that is a flat folder, with the stock library path and
  without; a library of cell folders started where the walk finds another copy. R: the log
  of a session that found no symbol, given again where it is found (the selection too).
  M: the lookup with one part taken out.
- T: the limit of the qualified name. Z: no box of the product on any of these roads.

A row of another suite stood on the fault and is turned with it: row C5 of
`tests/headless/test_doors_write_their_line_2359.tcl` took an armed state with nothing placed
for a thing in hand (the Command palette's `Place schematic input port` where the suite's
library path held no `ipin.sym`) and now measures the instance where the symbol is found (the
sheet gained one, it is the pin's symbol, it alone is selected, the sheet is as before after the
abort), and row C5b beside it holds the same entry where the symbol is found nowhere.
