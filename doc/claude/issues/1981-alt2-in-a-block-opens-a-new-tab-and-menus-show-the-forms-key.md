# 1981 — Alt-2 inside a block opens the other view in a new tab; a menu entry shows the key the form has for it

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=9`

Item A of the eighth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page. `alt-2-one-level-down-what-becomes-of-the-edit` (issue 1954, Open 6), answered
`newtab`: "Below the top level, Alt-2 opens the other view in a new tab." And
`alt-e-shown-in-the-file-menu-is-return-to-top` (issue 1961, Open 4), answered `show`: "The menu
shows the key your form really has for the entry, or none." Receipt:
`doc/claude/left_1915_batch/receipts/R8-A-fix.md`.

## 1. Alt-2 inside a block

### What a designer did and saw

On the bench: a source deleted (the title gets its `*`); the block selected, Ctrl-x (the window
shows the block one level down); Alt-2. The block's symbol replaced what the window showed, at the
top level. The bench was in no window and no tab, its edit only in its autosave file; Ctrl-e
answered `already at top level`, and File > `Quit Xschem` asked nothing. Measured again on the
code before this change in the user's form (`/home/analog/gbs15/R8/A/logs/alt2.B.log`).

Why: `alt2_toggle_view` loaded the other view with `xschem load -gui -inplace`. That road asks
only about the sheet on screen and sets the level to 0.

### What it does now

Below the top level Alt-2 (and the Command palette's `Toggle schematic/symbol view`, the same
proc; no menu has such an entry) opens the other view in a NEW TAB, read-only unless the view was edited in this session; with the tabbed
interface off, in a new window. The first tab stays where it was: inside the block, the bench above
it with its edit, Ctrl-e going up as before. The Command window says, in the user's form:

    opened sky130_tests_ase/bandgap/symbol (read-only) in a new tab; the first one stays inside bandgap.sch

- Alt-2 again, in the new tab: the first tab comes forward (it shows the block's schematic). Alt-2
  there again: the tab with the symbol comes forward. No third tab, no `Already open` box.
- At the top level Alt-2 is as it was: the other view in the same window, with `save file?` when
  the sheet is edited.
- A sheet with no other view: the sentence it had (`no symbol view for <cell>` in the Command
  window, and the status line of issue 1970), nothing opened.
- The line `opened ...` is said only when the view did open: after `Cancel` at a question of the
  load nothing is said (it used to say `opened` there too).

Found on the way and cured, because the new tab needs it: Alt-2 runs inside the engine's key
handler, which marks the window busy for the length of the key. A key whose script puts another tab
in front left that mark on the first tab for good (every key there was dead afterwards: Ctrl-e did
nothing), and the engine refused the switch to a tab that already shows the view, so `activated
existing window for ...` was said and nothing came forward. The mark now moves with the tab in
front (`alt2::unbusy_for`, as the engine's own keys that open a tab do). Only the KEY'S OWN
mark moves: the engine says which window carries it while the key's script runs
(`::key_mark_win`, set in `dispatch_input_action()`). Run from the Command palette, as a typed
command or by a script, the proc lowers no mark: a mark a wait put on the window (a campaign's)
stays on it, and with the view already shown in another tab the engine goes on refusing to
leave a busy tab (as before this issue; the line `activated existing window for ...` is still
said there, which is older). With such a mark on the window no new tab is opened either: the
next paragraph.

With ANOTHER COMMAND UNDER WAY in the window (a key whose dialog is open and waits, such as
Shift+B's `Edit Header/License text`; a campaign's wait), Alt-2 inside a block opens no tab and
says, in the Command window and on the status line (the fixture's words):

    Close the dialog of the command under way first, or let that command end: this window is busy with it, so the symbol view of blk was not opened (toggle view)
    Close the dialog of the command under way first, or let it end (toggle view)

A tab made there left that command's mark on the first tab for good once the command ended:
Ctrl-e was dead, and an edited bench above the block was out of reach (the second reader's
closing find). The cure the sentence names was followed: the dialog closed, Alt-2 again: the
symbol comes in a new tab, and Ctrl-e in the first tab gives the bench with its edit. A key
pressed inside another key's wait leaves the outer key's word about its mark standing.

With every place for a tab or window taken, Alt-2 inside a block opens nothing and says, in the
Command window and on the status line (the fixture's words):

    Close a tab or window first: all 20 are in use, so the symbol view of blk has no tab to open in (toggle view)
    Close a tab or window first: all 20 are in use (toggle view)

The cure it names was followed: one tab closed, Alt-2 again: the symbol comes in a new tab.

### Limits

- Without a display there are no tabs: Alt-2's proc below the top level loads in place, as it did.
- With the tabbed interface off the other view comes in a new window (driven: the first window
  stays inside the block, Ctrl-e there gives the bench with its edit, Alt-2 there again brings
  the symbol's window forward). Alt-2 pressed IN that new window was not driven.
- A script's or a typed `xschem load -gui -inplace` one level down still drops the levels above
  with no question (the look's backstop, the card's option `newtab-ask`, was not chosen).
- A tab that went DOWN from the view Alt-2 asks for holds it above the sheet it shows: the load
  into the new tab then asks issue 1954's `Already open` question (a key is a door a hand uses).
  Read in the code (`already_open_ask()`), not driven.

## 2. The key beside a menu entry

### What a designer saw

In the user's form (`src/cadence_style_rc`) the File menu showed `Alt+E` beside `Open selected
schematic in new window`, and Alt-e there is `Return to top`. Measured over all menus of that
form on the code before this change (`/home/analog/gbs15/R8/A/logs/menu.B.log`): twelve entries
showed a key to which the form gives another job.

Why: the text beside an entry is a fixed string (`actions.csv` for the File menu, `-accelerator`
in `xschem.tcl` for the others); the form gives keys new jobs with bindings on the drawing window
(`bind .drw <Alt-Key-e> {cadence::return_to_top; break}`), and nothing told the menus.

### What it does now

`menukeys::follow` (src/action_registry.tcl) reads the form's key table as it is (the bindings of
the drawing window) and walks every entry of the menu bar. An entry whose shown key the form gave
another job shows the key the form has for the entry's own command, or none. A key the form does
not touch is shown as it was, and the stock form shows what it showed (the walk changes nothing
there). It runs when a `--script` file has been read at the start, at the end of
`src/cadence_style_rc`, and when a new tab or window takes the form's keys
(`clone_canvas_bindings`).

In the user's form, measured (`logs/accels.*.txt`), the entries that changed:

| entry | showed | shows | the key does, in this form |
|---|---|---|---|
| File > Open selected schematic in new window | Alt+E | none | Return to top |
| File > Clear Schematic | Ctrl+N | none | a new blank window |
| File > Clear Symbol | Ctrl+Shift+N | none | the instance's schematic, read-only, new window |
| File > Open last closed | Ctrl+Shift+T | none | toggle pins and net labels |
| File > Save as symbol | Ctrl+Alt+S | none | locate the selection in the Library Manager |
| Edit > Cut | Ctrl+X | none | go down into the instance |
| Edit > Push symbol | I | Ctrl+Y | (i places an instance; Ctrl-y goes down into the symbol) |
| Options > Crosshair > Draw crosshair | Alt-X | none | go down to the place of the last Alt-e |
| Options > No XCopyArea drawing model | Ctrl+$ | none | plot mode |
| View > Set line width | Alt+- | none | the previous highlight style |
| Highlight > Highlight net-pin mismatches on sel. instances | Shift-X | none | check and save |
| Simulation > Send highlighted nets to viewer | Ctrl+Shift+X | none | the instance's schematic, new tab, read-only |

Three keys of the form run a proc of the form that does the entry's job; the form says so in a
table beside its bindings (`::menukeys::same`), and those entries keep their key: Edit > `Pop`
(Ctrl+E), Properties > `Edit` and `Edit with editor` (Q, Shift+Q), Edit > `Make Read Only`
(Ctrl+Shift+2).

### Limits

- Only keys given a new job by a binding on the drawing window are followed. A key moved in the
  engine's table (`xschem bind key ...`, a `keybindings.csv` of the user) is not: the menus show
  the stock key there, as before. (Issue 2003 follows the engine's table too; Open 8 below
  is answered there.)
- An entry whose label changes with the state (Edit > `Make Read Only` / `Make Editable`) is
  followed under the label it has when the walk runs.

## Open (the user's to decide)

1. Eleven entries show no key now (the table). Each of those jobs has no key in the form; give some
   of them a key, or leave them to the menu.
2. `Open selected schematic in new window`: Ctrl-Shift-x opens the selected instance's schematic
   in a new tab, READ-ONLY. It is not the entry's command, so the entry shows none. Show
   `Ctrl+Shift+X` there instead?
3. The three procs of the form named as doing an entry's job (`cadence::return_one_level`,
   `cadence::q_key`, `cadence::make_readonly`): right, or should those entries show none too.
4. The stock form shows `Ctrl+Shift+P` beside two entries (Symbol > `Place schematic output
   port` and Help > `Command palette`); the key opens the palette. Left as it was.
5. A typed or scripted `xschem load -gui -inplace` one level down below an edited bench (Limits
   of part 1): the question every close asks, or leave.
6. Alt-2 inside a block with the tabbed interface off makes a new WINDOW per view; wanted, or a tab
   only.
7. After Alt-2's new tab, File > `Quit Xschem` in the first tab asks about the bench (`Schematic
   "tb_bandgap.sch" has unsaved changes.` / `Save changes before quitting?`), and `Cancel` leaves
   both tabs, the edit and the autosave file as they were (driven once, at 1366x768). Its `Yes` and
   `No` with the second tab open were not driven here. In the NEW tab (the symbol's, in front
   after Alt-2) the quit asks the weaker question (`tb_bandgap.sch: UNSAVED data: want to exit?`,
   `OK` and `Cancel`, no Save; `Cancel` closes the symbol's tab), measured by the second reader:
   older, and handed to the join with the quit's own item.
8. Entries whose job the form reaches by a key of the ENGINE'S table show none: the form moves
   eight keys there (`xschem bind key`: Ctrl+5, Ctrl+G, Alt+Up, Alt+Down, Ctrl with `+` and `-`),
   and Options > `Draw grid`, `Half Snap Threshold`, `Double Snap Threshold`, Edit > `Toggle Case`
   show no key although the form has one (the second reader's finding; no shown key is wrong).
9. Under a campaign's wait, Alt-2 one level down (by the key or from the Command palette) now
   opens nothing and says the sentence above (`Close the dialog of the command under way first,
   or let that command end: ...`): the wait's mark is not the key's own. Before this issue it
   replaced the sheet in place; the first cut of this issue made a tab. To decide: keep the
   sentence there, or let a campaign's wait pass (its mark is taken off its own window by
   issue 1963's rule, so a tab would be safe under it; a key's dialog is not).

## Suite

`tests/headless/test_alt2_new_tab_and_menu_keys_1981.tcl` (both arms; tabs and menus need a
display).
