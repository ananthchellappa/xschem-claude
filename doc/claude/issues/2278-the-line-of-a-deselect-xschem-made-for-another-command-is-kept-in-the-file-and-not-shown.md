# 2278 — The line of a deselect that xschem made for another command is kept in the session log's file and not shown in the Command window

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=1`

Item B, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
The question issue 1620 left open ("Still open", point 2: the Tcl callers of `xschem
unselect_all` each add a line when they deselect a live selection; faithful for a replay, and
noise in the Command window) was the user's by name. The user answered it on the page of
decisions on 12 December 2026; the option taken, word for word:

> Keep every such line in the log's file, so that a replay selects what the session did, and
> do not show the ones xschem made for you in the Command window. A line from your own click,
> press or typed command is shown as now.

Receipt: `doc/claude/left_1915_batch/receipts/R14-B-fix.md`. Suite:
`tests/headless/test_own_deselect_line_2278.tcl` (registered, both lists; rows T and D run on
every arm, rows M, C and R read the session log and the Command window and run with
`--logdir`).

## What a user did and saw

With something selected, a way down through the Descend form, Check and Save's `show`, the
walk to a path (`descend_hierarchy`), a pin's type cycled with no pin selected: each lets the
selection go for its own work, by calling `xschem unselect_all`, and each such call put the
line `xschem unselect_all` into the Command window's pane, between the lines of what the user
had done.

In a window that is busy with another command, the Descend form's `OK` went nowhere, and
still let go what was selected beside the block and wrote `xschem unselect_all` at every
press.

## What it does now

**The line is written into the log's file for every caller, with the same bytes as before**,
so a replay lets go what the session let go (row R1: the log of a way down through the
Descend form, given again in a fresh xschem, ends one level down as the session).

**What is not shown is told at the call: xschem's own callers give the command the word
`own`** (`xschem unselect_all own`, `xschem unselect_all 0 own`). Their line goes to the file
alone, without the word, so the file's bytes are what they were. Every call without the word
is shown as before the issue: typed in the Command window or in Tools > `Execute TCL
command`, run by a key or a menu entry bound to it, read from a file given by `source`, and
also called from a proc of the user's own, from a key or a menu entry bound to such a proc,
from an `after` script, `apply` or `namespace eval` (rows M1 to M7; M5 the Command window,
M6 Tools > `Execute TCL command`, M7 the user's own forms). No word of the file changed;
nothing else of the log is touched.

(Whether the call came from inside a Tcl proc is NOT asked. That was tried and taken out: it
wrote to the file alone the line of a key or a menu entry that the user had bound through a
proc of their own. The user's answer says "a line from your own click, press or typed command
is shown as now"; a press of a key bound through a proc is the user's own press.)

The callers in the tree that give the word, by proc. The list is measured over EVERY Tcl file
the tree ships and sources: `src/*.tcl`, the helpers of `utils/` (which `src/cadence_style_rc`
sources: the Cadence key set) and the helper files of the two process kits
(`sky130A/sky130_procs.tcl`, `ihp-sg13g2/sg13g2_procs.tcl`). Rows T1, T2, T2b and T2c pin it:
each of the fifteen procs of `src/` and of the seven helpers outside it gives the word; none
calls without it but `addpin::cycle_type`, once, where its press only lets the selection go;
no other line of those files gives the word; and a new caller without the word shows there:

| caller | what it is | its line now | row |
|---|---|---|---|
| `descend_hierarchy` | the way to a path | file only | C1 |
| `chksave::show` | Check and Save: select what a finding points at | file only | C2 |
| `addpin::cycle_type` | Ctrl + middle button: a pin's type cycled with no pin to cycle | over an object (the press takes it): file only; over the EMPTY sheet (the deselect is the press's only effect, the user's own press): SHOWN, as before | C3, C3b, C3c, C3d |
| `hi_descend_current` | the Descend form's `OK` | file only; in a busy window no line | C4, R1, D1 |
| `traversal_body` | the hierarchy walk's window (`traversal`) | file only | C6 |
| `reroute_net` | labels a net anew; its call is reached after a walk that left the sheet | none on the roads driven (nothing selected by then) | C7 |
| `slickprop::restore_selection` | the property form puts a selection back | file only (its `xschem select instance <name>` lines as before) | C8 |
| `op_annot::_descend_to` | the operating-point walk's way down | file only when called by itself | C9 |
| `wviewer::hier_stay` | the waveform viewer's walk ending on a device | file only | C10 |
| `open_sub_schematic`, `hi_descend_newwin` | a block into a new tab or window | file only; in a busy window no line; refused: R3, R4 (the form's door), R5, R6 (`open_sub_schematic`) | the file's lines: rows L of `test_new_tab_door_writes_its_line_2171`; the rule: M1 |
| `op_annot::save_cards`, `ase::hier_redescend` | the operating-point cards; ASE-L's trip back down | no line at all, before and after (the call stands inside `xschem log_action -suppress push`) | T3 |
| `ase::ui::var_find_walk`, `ase::ui::var_find_goto` | ASE-L's Find of a variable's use | file only (by the word; not driven) | T1, M1 |
| `select_same_cell` (`utils/select_same_cell.tcl`) | Ctrl-Alt-h of the Cadence key set: every device of the same cell | file only | U1 |
| `cadence::descend_instnames` (`utils/cadence_nav.tcl`) | Alt-X and Ctrl-Alt-D: a remembered path walked down | file only | U2 |
| `find_helper::apply_selection` (`utils/find_helper.tcl`) | the Find form's selection | file only | U3 |
| `aphl::try_apply` (`utils/apply_hilight.tcl`), `toggle_pins_netlabels` (`utils/toggle_pins_netlabels.tcl`: two calls, one inside `xschem log_action -suppress push`), `sky130_sch_expand`, `sg13g2_sch_expand` (the kits' helper files) | a highlight style applied; pins and labels swapped; a kit's netlist walk | file only (by the word; not driven) | T2c |
| the menu entry Highlight > `Compare schematics` | a script at the top level | shown, as before | C5 |

For each caller driven, the row's file lines are the same on the build before and after;
only what the Command window is told differs (on the build before each of C1 to C4, C6 and
C8 to C10 shows the line once).

No key and no menu entry of the tree has deselecting as its own purpose through this
command (searched: the menus of `build_widgets`, `src/action_registry.tcl`, the key cases of
`handle_key_press()`); a key a user binds to `xschem unselect_all` (the note of the setting
`escape_deselects` names that), or to a proc of their own that calls it, is shown (rows M4,
M7).

Shown as before: the line of a click or a press on the sheet (`xschem unselect_all` of a
press on the empty sheet, on a pin or on a wire's end, issue 2242), the line of Escape with
`escape_deselects` on (issue 2251), a rectangle's line, and the typed or bound command.

**The Descend form's `OK` in a busy window lets nothing go and writes no line** (row D1): the
engine refuses that way down before it looks at the selection, so the form no longer drops
the selection for it. In a window that is not busy the `OK` is what it was (row D2). The
same now holds for the form's door to a new tab or a new window where the block's schematic
is not there: in a busy window the busy sentence is the whole answer, nothing is let go, no
tab is made and no line is written (row R4).

**A way down of the form that is refused for another reason leaves a line of what is selected
after it.** Unsaved edits that cannot be carried with the
autosave off, a schematic file that is not there, a device that is not a block: the engine
says such a refusal only after the form let the selection go and took the block. That is as
it was (the selection beside the block is let go; see the Limits). What was missing is the
line: the file held `xschem unselect_all` and nothing that takes the block, so a replay ended
with nothing selected where the session had the block, and the next Delete key took the block
in the session alone. Now the refusal is followed by the two lines a refused walk of a hand
writes, shown: `xschem unselect_all` and `xschem select instance {x1}` (`xschem log_action
-selection`: `descend_stay_log_selection()`, `src/actions.c`; where exactly one device is
selected). The replays end with the block selected as the session (rows R2, R3).

**The door beside the form, `open_sub_schematic` (Open in new tab / window), does the same
where it is refused**: the block's schematic away, or a device that is no block. Its refusal
branch writes the same two shown lines behind its `# declined:` line. Before, the file ended
with `xschem unselect_all` and the session with the device selected, so the Delete key after
it took the device in the session and nothing in the replay (rows R5: the block clicked; R6:
R1 and the block selected, R1 kept). In a busy window that door lets nothing go and writes
nothing, as before.

**Ctrl + middle button over the empty sheet shows its line.** With no pin to cycle the press
lets the selection go and takes what is under the pointer. Over nothing, letting the
selection go is all the press does: it is the user's own press and `xschem unselect_all` is
shown, as before this issue (rows C3, C3b). Over an object the deselect is one xschem made
for the press (file only) and the click's own line is the one shown (row C3c; a pin's type
cycled: row C3d). `addpin::cycle_type` asks `xschem object_at` which of the two it is.

## Limits

- **The menu entry Highlight > `Compare schematics`** lets the selection go by a script at the
  top level (its command is two commands, not a proc), so its line is shown as before (row
  C5). Making it a proc's call would change what the menu's own logger writes into the file
  when nothing is selected, and the file's bytes are kept.
- **`select_same_cell` writes its deselect and none of its selects** (older): the helper's
  `xschem select instance` calls have no line, so a replay of Ctrl-Alt-h ends with nothing
  selected where the session has every device of the cell, and the Delete key after it takes
  them in the session alone. NOT cured here: one call of the pair above (`xschem log_action
  -selection`) does not do it, because that pair is written only where exactly ONE device is
  selected and this key selects several (measured, row U1: the call writes nothing with two
  devices selected). It takes a line for each device, or a line of the key's own. CURED
  SINCE (issue 2311): the helper writes one `xschem select instance <n>` for each device it
  takes, into the log's file alone, and row U1 holds the new lines.
- **A helper outside `src/`, `utils/` and the kits' two files** (a file of a design's own
  kit, an rc file) is not xschem's and is not scanned: its call is shown, as before.
- **A proc of the user's own** (an rc file, a script) that calls `xschem unselect_all` is
  shown, as before the issue (row M7). A script that gives the word `own` itself hides its
  own line: the word is xschem's, and nothing stops a script from giving it.
- **A refused way down of the Descend form still lets go what was selected beside the block**
  where the refusal is the engine's (not the busy window): the form cannot know it before
  it selects the block, and it does not put the selection back. Older; the log now says what
  is selected after it, so a replay ends as the session.
- **An xschem of before this issue** reads `xschem unselect_all own` as `xschem unselect_all
  0` (the word is no number): it deselects without drawing. The word is given only by this
  tree's own Tcl, which runs with this tree's xschem.
- **A line typed in the Command window** was already shown once, as typed; the lines the
  typed command's own procs write were never mirrored into the pane while a typed line runs.
- **Without a display** nothing is mirrored anywhere, as before; the file is the same.
- **A replay** writes no lines and shows none while it runs (the replay keeps its lines out of
  the log), as before.

## Open (the user's to decide)

1. The menu entry Highlight > `Compare schematics` (the Limit above): shown as before
   (built). The other option: file only, with the entry's command made a proc's call; the
   menu's logger then writes that proc's name where it wrote the entry's two commands, on a
   pick with nothing selected.

Not touched: issue 1620's other open points (1, 3 and 4).

## Suite

`tests/headless/test_own_deselect_line_2278.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows T (the callers by name over `src/`, `utils/` and the kits'
helper files; a new caller that is no known proc shows),
D (the Descend form's `OK` in a busy window), M (the rule: with the word and without it, the
file and the pane; M7 the user's own forms), C (nine callers and the menu entry driven; C3 to
C3d Ctrl + middle button over nothing, over a device and over a pin), R (a replay in a fresh
xschem; R2 to R4 a refused way down of the form: unsaved edits, the new-tab door with the
block's schematic away, the same in a busy window; R5, R6 `open_sub_schematic` refused), U
(three helpers of `utils/` driven).
