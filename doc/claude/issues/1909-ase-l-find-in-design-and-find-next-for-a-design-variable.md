# 1909 — ASE-L: Find in design and Find next for a design variable

**STAMP:** `v1 claim=fixed tree=2812f3cfe stamped=2026-12-05 fix=taken open=2`
The user, 2026-12-04: "One very powerful one we need to put in to close the gap with
Cadence: in ASE-L, right-click on a variable in the Design Variables pane and pick "Find in
design" (currently we only have Add, Edit, Delete) and, next thing, the schematic (if it's
not open, it will be opened - like Session > Design Window) and Xschem will descend to
necessary level and select the element containing this variable (the first of them). If
user leaves this one selected, she may, then, in ASE-L, right click on same variable, and
choose "Find next" (normally greyed out) and she will be taken to next one".

Later the same evening, on asking the netlist: "follow your plan, but, yes, let's add
support for : netlist does contain it (through a symbol's default, for example)".

## What is built

**The menus.** The right-click menu of the Design Variables pane reads Add…, Edit…,
Delete, a separator, `Find in design`, `Find next` (`ase::ui::build_pane`); the menu bar's
Variables menu has the same two entries, acting on the first selected row. A right-click on
a row that is not part of the selection selects that row alone before the menu is posted,
in all four panes (`ase::ui::pane_ctx_prepare`, called by `ase::ui::pane_ctx_post`); on a
selected row or on no row the selection stays. `Find in design` is greyed out with no
variable selected. `Find next` is greyed out unless the last Find of the session was for
the same variable, found more than one use, and its instance is still the one selection
of the design window, on that sheet (`ase::ui::var_find_next_ok`,
`ase::ui::var_find_menu_state`).

**The engine.** `xschem hier_instances [<top schematic file>]` (`hier_instances()` in
`src/spice_netlist.c`, the branch in `src/scheduler.c`) lists every schematic of the
hierarchy with its instances: name, symbol reference, type, the schematic a descend into
it loads (empty where a SPICE netlist does not expand it), attribute string, the symbol's
template, and the SPICE format the netlister writes it through
(`spice_format_of_instance()` in `src/token.c`, which is `resolve_netlist_format()`). It
rides the walk of `hier_psprint()` with that walk's own save and restore pair under the
undo shield, descends where `global_spice_netlist()` and `spice_block_netlist()` expand a
subcircuit (`hier_instances_expands()` cites each condition), calls no `zoom_full`, draws
nothing, and leaves the window as it was. The selection is parked and put back
(`hier_sel_park()`, `hier_sel_unpark()`), so `unselect_all()` never runs with something
selected. It refuses, naming the way out, while a command, a placement, a move or a
drawing is under way in the window, and when the top it is given is not a readable
schematic file (a symbol, a directory, no file); a top that is the sheet shown under
another spelling is listed once, from memory.

Added by the crew's close agent, after the verifier's findings:

- *The Redo history is kept* (finding 2). The walk's `push_undo()` writes the sheet into
  the slot the undo pointer stands on, which already holds that sheet when edits were
  undone, so the slots a redo reads are untouched; the sheet is read back with
  `pop_undo(2, 0)`, which moves nothing, and the three undo pointers are put back by hand
  (the tail only upwards). All of it inside `hier_instances()`. The other walks
  (`xschem list_hierarchy`, a netlist) still end the Redo history.
- *The Netlist and Simulate buttons keep their colours* (`sim_buttons_keep()`): every
  sheet the walk brings back resets them as an edit does (`delete_netlist_structs()` ends
  in `set_modify(-2)`), and on the tree as the fix agent left it every Find turned a green
  Netlist button grey.
- *The header text* is kept on the memory undo engine too (issue 1914), and *the time
  the file was read at* by the other walks too (issue 1913).

`xschem selection_park` and `xschem selection_unpark <value>` (`selection_park()`,
`selection_unpark()`, `src/spice_netlist.c`) are the same parking as a value in Tcl's
hands, for a caller that must run a command that unselects. `xschem netlist -internal`
writes a netlist that is the program's and not the user's: the Netlist button keeps its
colour and the user's `netlist_postprocess` hook is not run. `xschem get
netlist_format_attr` reads the format attribute the last netlist of the window was
written through. `xschem get view` and `xschem set view <value>` read and put back the
origin and the zoom exactly.

`xschem window_selection <win_path>` (`src/scheduler.c`) reads what is selected in another
window without making it the current one; the Variables menu's `-postcommand` needs that,
because a context switch while a menu is posting can unpost it.

**The search** is pure Tcl over that list (`src/ase_window.tcl`): `ase::ui::var_find_word`
(a whole word), `ase::ui::var_find_inst_use` (on the instance; through its symbol's
template; through its symbol's format), `ase::ui::var_find_order` and
`ase::ui::var_find_uses` (the top sheet first, then depth first; a schematic used several
times is searched once, through the first path to it).

**Going there** is `ase::ui::var_find_goto`: the design window raised and made current as
`wviewer::browser_descend_to` does it (`ase::ui::var_find_reach`: `ase::ui::design_window`,
the context read back, `wviewer::hier_origin_ok`), then `wviewer::hier_walk` and nothing
else (`ase::ui::var_find_walk`; a vector instance on the way is entered through its first
element with `xschem descend 1`), the instance selected by index and the selection read
back, and the CIW sentence `ase: Find in design — <variable>: 1 of 5, <instance> at <the
top level | path>` with, for a use through the symbol or the netlist, the words that say
the variable is not written on the element (`ase::ui::var_find_how`).

A use whose sheet cannot be opened is named with its reason and passed over
(`ase::ui::var_find_try`); a refused way up (Cancel at the editor's question) ends the
search where the window stands.

**The netlist is asked** only when no instance explains the variable
(`ase::ui::var_find_netlist`, `ase::ui::var_find_netlist_write`,
`ase::ui::var_find_netlist_lines`, `ase::ui::var_find_netlist_uses`,
`ase::ui::var_find_line_inst`): a scratch SPICE netlist under `$TMPDIR`, removed
afterwards; never the run directory's, and nothing ASE-L captures from that one. The
three outcomes are R-FIND7 of the spec.

**The design window is exactly where it was after that netlist** (the verifier's finding
3, a blocker): `ase::ui::var_find_hold` parks the selection of every kind and takes the
highlights and pin markers before it, `ase::ui::var_find_release` gives them back
(`xschem selection_park`, `xschem hilight_snapshot` and their counterparts); the netlist
is written with `-internal`, so the Netlist button and the user's hook are left alone;
the netlister keeps the time the file was read at (issue 1913). When the window stands on
a lower sheet the view is put back as well (`xschem get view`, `xschem set view`): the
round trip to the top sheet ends in a descend that shows the sheet whole.

**The action log** gets one line per Find, Find's own: `ase::ui::var_find <session> <0|1>
<variable>`. It names the variable, and the third argument is the replay form: it selects
that variable's row first (`ase::ui::var_find_pick`). Everything Find does on the way is
held out of the log (`ase::ui::var_find` holds it around `ase::ui::var_find_run`); what
Find says is written under its line as comments (`ase::ui::var_find_say`).

**The reader of the netlist** joins a continuation line with blanks before its `+`, goes
on with the outer `.subckt` after the `.ends` of one written inside it, and gives the
lines of a `.control` block to no instance. The sentence for a stop found through the
netlist is `the netlist names <variable> on the line of this element, and it is written
on no instance`: true also when the word is a net or a subcircuit of that name.

**What is not a use** (the driver's choice of 2026-12-04, not the user's ruling):
attributes that name a thing and give no value, `name`, `lab`, `spiceprefix`, `model`,
`schematic`, `symname`, `footprint`, `device`, `type` (`ase::ui::var_find_naming`), on the
instance and in the symbol's template; a comment line of a code block, a line whose
first character that is not a blank is `*` (`ase::ui::var_find_code_text`); and, since
2026-12-05, an attribute the symbol's format writes as a node of a subcircuit call, a
bare `@token` before `@symname` (`ase::ui::var_find_node_tokens`): its value is a net's
name. The driver found it rehearsing the look steps on `tb_bandgap` of
`sky130_tests_ase`, started as the user starts it: most "uses" of the variable `VCC` were
gates that carry the supply net on an attribute (`VCCPIN=VCC`).

**When the design does not name the variable** the sentence goes on with where the
session does (`ase::ui::var_find_session_uses`): the value of another variable, a field
of an analysis, an output, a measurement, the value of an option; or it says that nothing
else in the session names it. On the same bench `ABSVAR` is held by the value of
`VCCGAUSS` alone, and `VCCGAUSS` by `VCC`.

The rule for a use, the letter case, the order, the view and the refusals are written
down in `doc/claude/specs/ase_l.md`, "Find in design, Find next (issue 1909)", R-FIND1 to
R-FIND11.

## Rows

`tests/headless/test_ase_find_var_1909.tcl`, registered in both lists of
`tests/run_regression.tcl`.

- W: the whole-word rule. U: one instance. E: what the engine lists, where it descends,
  what it refuses. P: a row for each word of "the window is as it was" on both undo
  engines, with a control row on `xschem list_hierarchy`. O: the fixture's uses in Find's
  order. N: the netlist's text. S: `xschem window_selection`. V: a vector instance.
- On the display arm, M: the menus, the right-click in all four panes and a real one. F:
  Find and Find next in a design window Find opens; what greys Find next out; the view; a
  sheet with an unsaved change. X: the three outcomes of asking the netlist. G: a pick
  mode, two sessions.
- Added by the close agent: U, the attributes that name a thing and a code block's
  comment lines; E, a top that is no schematic file, and the sheet shown under another
  spelling; P, the header text and the format attribute; R, the Redo history read on the
  sheet on both engines, the title after the next save, the Netlist and Simulate
  buttons; D, `xschem selection_park` and `xschem selection_unpark`; N, the reader's
  three cases and the sentence; A, no dialog from Find's netlist; M, the right-click
  clears the other panes at once; F, Find's one line in the action log and the replay
  form; X, a row for each word of "the design window is where it was" in the four
  outcomes, read after a redraw; G, a design window opened on an ancestor of the
  session's design, and Find next with the design window closed. The rows that read the
  action log file run when the run has one (`run_suites.sh --logdir`, the regression's
  display arm) and print a `skip:` line otherwise.
- `tests/headless/test_walk_keeps_file_time_1913.tcl` and
  `tests/headless/test_mem_undo_header_1914.tcl` hold the rows of the two defects found
  on the way.
- Rows of older suites brought to the new menu and the second netlist site: W1c of
  `tests/headless/test_ase_window.tcl`, BN10 and the new BN10c of
  `tests/headless/test_ase_core.tcl`.

## Limits

- An instance name with a dot in it cannot be walked to: the walker splits a path at dots.
- After `xschem hier_instances` a polygon of which only some points were selected was
  unselected. Lifted under issue 1923: the parked selection carries the points.
- An instance the netlist leaves out (`spice_ignore`) counts as a use when it names the
  variable; so does a code block with `only_toplevel=true` on a lower sheet.
- When the netlist is asked, the Redo history of the design window ends, as with any
  netlist (`xschem hier_instances` itself keeps it).
- The naming attributes are a fixed list; a symbol that keeps an expression in an
  attribute called `model` or `device` is not found through it.
- A net given on an attribute of a device that is no subcircuit call (a transistor's bulk)
  still counts as a use when a variable carries the net's name: on such a line a bare
  token may be the device's value.
- The session's includes and the commands run before the simulation are not read for the
  variable (they hold file paths).
- A design window opened on an ancestor of the session's design is refused, as the Signal
  Browser's "Descend to here" refuses it.

## Open

1. A use on an instance the netlist leaves out is not told apart in the CIW.
2. Not put to the user: whether a `;` comment counts as a use. (A comment line of a code
   block, first character `*`, does not count; that part is ruled, below.)

Found while measuring and cured in the same change, each with its own record: issue 1913
(a hierarchy walk forgets when the file was read) and issue 1914 (the memory undo engine
loses the sheet's header text).

## The user's rulings of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap). Confirmed as built:

- A right-click selects the row under the pointer, in all four panes of ASE-L.
- Find next after the last use goes to the first use again.
- The order of the uses: the top sheet first, then each block depth first; a schematic
  used several times is searched once.
- The view on arrival: another sheet is shown whole; on the sheet already shown the view
  is kept when the element is wholly inside it.
- While Ctrl-4 or Select On Design is up, Find refuses and names Esc; it does not end the
  mode.
- Letter case does not tell two variables apart.
- Attributes that name a thing are not uses, and a comment line of a code block does not
  count.
- One line per Find in the action log.
- The memory undo engine's header text follows the undo history (issue 1914).

Decided:

- A net with the same name as the variable: "As built: a net on a subcircuit call is not a
  use". The other choice was to count every attribute that holds the word.
- Find in design and the Redo history: "Leave it". A netlist ends Redo, as before, and so
  does a Find that has to ask the netlist. The other choice was to repair it for every
  netlist; it is item 2 of issue 1915, which this ruling leaves.

The look is paid. The user did the steps of the card "Find in design and Find next" on
their own screen and answered "I see it as described", with no note.
