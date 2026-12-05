# Crew B, verify agent — Stage B: Find in design, Find next (issue 1909)

Tree under test: `/home/analog/gopa` with the stage's uncommitted change; base build
`/home/analog/gb07` (run only). I changed no product code and no suite in the clone; this
receipt is my only write there. Probes and logs are in `/home/analog/gbs/B/verify/`; the
throwaway copy is `/home/analog/gopax` (left in place: it holds the trial cure of defect (1)
and eleven guards taken out, so it is a broken build on purpose).

Every probe ran through `env -u DISPLAY AUDIT_DISPLAY=private timeout <n>
tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script <probe>` from a clone's
root, valgrind as the brief spells it. Nothing ran on `:0`, `:99` or the user's screen.

## What I measured

### The suite

`tests/headless/run_suites.sh --nogui test_ase_find_var_1909`: PASS, 127 checks, 8 `skip:`
lines. Without `--nogui` (private Xvfb, openbox): PASS, 184 checks, no skip. Logs
`suite_nogui.log`, `suite_gui.log`. I ran no other suite.

### A. The engine command (`xschem hier_instances`, `xschem window_selection`)

Fixture of my own (`vh.tcl`): a top sheet with a licence text in its header, a block with
another licence text, a block in a second library, an instance with `schematic=`, a block
with no schematic file, a vector instance, a block that instantiates itself, two blocks that
instantiate each other, file names with a space and with a brace. The state compared before
and after (`st` in `vh.tcl`) is: the sheet's text (`xschem fluid_trace write`), `schname`,
`current_name`, `current_dirname`, `currsch`, `sch_path`, `modified`, the counts of
instances, wires, texts and symbols, the symbol names, `lastsel`, the selection lists, the
origin and the zoom, `header_text`, `format`, `netlist_type`, `netlist_name`, `readonly`,
`ui_state`, `semaphore`, `current_win_path`, `top_path`, `first_sel`, the highlights, the
schematic's own netlist property, and the count of "newer than schematic" warnings.

- `a1.tcl` (no display, both engines). Disk engine: the state is the same after the command
  with two unsaved edits; on a lower sheet with an unsaved edit, with and without the top
  file; after `go_back` the parent is as it was before the descend and its own undo still
  takes its wire; with undo switched off; with the top file missing, a symbol, the sheet
  shown, a directory, relative, spelled with `..`, with a space, with a brace, empty. Undo
  after the command takes the last edit, the next one the edit before, a third does nothing,
  three redos bring both back. Recursion ends (12 ms disk, 4 ms memory) and lists each file
  once. Memory engine: the same, except `header_text` (finding 1).
- `a2.tcl` (no display; run in the clone with the command, and in `/home/analog/gb07` with
  `VWALK=none`, `list_hierarchy` and `netlist` as controls). Embedded symbols
  (`xschem_library/pcb/pcb_test1_embed.sch`, a copy), a sheet of symbol generators
  (`xschem_library/generators/test_generators.sch`, loaded and not edited), an instance with
  `schematic=colib/alt2.sch` (row gives `alt2.sch`, and it is listed), a file deleted from
  disk after loading (5 schematics listed, state the same, undo takes the wire), an untitled
  sheet with two instances placed (listed first as `untitled.sch`, state the same). 220 calls
  in a row on the fixture: 16.2 ms per call for calls 21 to 40 and 15.0 ms for calls 201 to
  220 on the disk engine, 6.9 and 8.7 ms on the memory engine; resident memory 30480 kB
  after 20 calls and 30480 kB after 220.
- `av.tcl` under valgrind (`--leak-check=full`, no display), once with one call per case and
  once with four (`av_1.log`, `av_4.log`): both engines, a selection of an instance, a wire
  and a pin, a lower sheet with and without the top, top a symbol, a directory, missing, an
  undo before the command and a redo after, the two refusals, recursion, embedded symbols,
  `window_selection` with a bad name. No invalid read or write, no use of an uninitialised
  value. The leak records are the same two in both runs (fontconfig and cairo, 320 and 353
  bytes); none names a function of xschem, and four calls leak what one call leaks. I did
  not see the 70 bytes of the fix receipt's defect 3 in this probe.
- `a3.tcl` (display arm, tabbed interface on and off: `a3_tab1.log`, `a3_tab0.log`). Pixels:
  `xschem window_snapshot` before, right after the command, and after a redraw: 0 pixels
  differ both times, 0 draws during the command; the title (`xschem [3] - tb.sch*`) and the
  tab label (`tb.sch*`) are the same. A second window on the same file and a third on another
  file with an unsaved wire: the command in the first leaves both as they were (read without
  switching by `xschem windows` and `xschem window_selection`, and by switching to them and
  comparing the whole state); the current window after the command is the one before; the
  third window's own undo still takes its wire. A wire being drawn (real `w` key and motion
  on the canvas, `ui_state` 1) and a move under way (`m`, `ui_state` 40): refused, the
  sentence names Esc; after Esc the counts are the file's and the command answers. From a Tk
  binding on the canvas and from a `-postcommand` of the main window's File menu the
  semaphore reads 0 and the command runs; the refusal on a raised semaphore is the suite's
  row (`xschem set semaphore 1`). A rubber-band selection under way (`ui_state` 16) is not
  refused; the command ran and the state was the same. Read-only window: state and title the
  same. `xschem window_selection`: a window in another tab is read right (`2 x1`); a window
  just closed, an empty name, `.` and `.drw.x` are errors ("no such window"); no argument is
  an error ("window path required").
- `a4.tcl`: a block whose schematic is unreadable garbage (an unbalanced brace, NUL bytes)
  and a block whose schematic is a generator that exits 3: the command answers in 11 ms
  (disk) and 5 ms (memory), the state is the same, level 0. `a5.tcl`: `::xschem_libs` that is
  no pattern and no list, `::lvs_ignore` that is no boolean, both `lvs` variables unset: the
  command answers, the state is the same, the pseudo level is gone.
- By reading `hier_instances()`: the only returns before the end are the two refusals, and
  both come before anything is saved or changed, so no error path leaves one of the hand
  restored fields behind. What it does not put back is in findings 1 and 2.

### B. The rule for a use and the netlist reader (`b1.tcl`, `b2.tcl`, no display)

`ase::ui::var_find_word`: 50 of my 51 cases came out as I expected and the 51st was my
mistake (`émwn`: the character before is `m`). Held: a prefix and a suffix of a longer name,
`1m`, `2.5u`, `1e-3`, `3k`, `1meg` (not uses), `3*k`, `1.5*m`, `10*meg` (uses), `'2*wn'`,
`{wn}`, `"wn"`, `tcleval(wn)`, a value over several lines, names with a dot, brackets, a plus
(taken literally, no pattern), an empty name (never a use), letter case both ways. As the fix
receipt says: `[expr {$wn}]`, `@wn` and `.wn` are not uses. `nokey`: `wn=3` and `wn = 3` are
not uses, `wn==3` and `w=wn` are. One instance: a name alone and a `lab` alone are not uses;
an instance with the token twice (`value=wn value=3`) is one use naming the token twice, and
`value=3 value=wn` is no use; a parameter of the same name passed a number (`wn=3` on a
block) is no use; a template default the instance overrides is no use. Prefix names over one
list: `w` finds R1 and R3, `wn` finds R2, R3 and R4, and `wn`, `WN` and `Wn` find the same.

### C. The user's path (`c1.tcl` with tabs on and off, `c2.tcl`, `c3.tcl`; display arm)

The probes read the suite's own fixture and helpers out of the suite file and drive an ASE-L
window with a real right-click (press and release on the row) each time; the entry is then
invoked by its command, because generated pointer events on the posted menu did not reach
the entry under Xvfb (measured: nothing was invoked). Same results with the tabbed interface
on and off (`c1_tab1.log`, `c1_tab0.log`).

- Design not open: Find opens it in a new tab or window, read-only, R1 selected, "1 of 3".
  Find next by a second real right-click goes into the block ("2 of 3, R1 at x1").
- Design in a tab that is not the current one: Find next is enabled (read through `xschem
  window_selection`), goes on, and the design's tab becomes the current one.
- An unsaved change on a lower sheet that Find must leave, answered Save (`ask_save` stood
  in, answering `yes`): asked once, the sheet is saved, Find arrives on the top sheet.
  Cancel and No are the suite's rows.
- Design window closed: Find next is greyed out; asked all the same it refuses and names
  Find in design; Find in design opens the design again.
- Direct Plot up: Find next refuses ("Direct Plot is picking on the design; end it with Esc,
  then ask again"), the window is where it was, the mode is still up. Select On Design is the
  suite's row.
- A run in flight (the session's run lock and its pipe set by hand, `ase::ui::run_busy`
  answers the lock): Find and the Find that asks the netlist both work, and the run is still
  in flight afterwards. No simulator ran.
- The other three panes: with row 0 selected, a real right-click on row 1 makes row 1 the
  selection, and Delete takes that row and keeps row 0 (Analyses, Outputs, Saves). Variables:
  with rows 1 and 2 selected, a right-click on row 2 keeps both and a right-click on row 5
  selects row 5 alone; with row 0 selected, a right-click on row 4 then Edit… opens the
  dialog on row 4's variable.
- When the netlist is asked: the run directory (a netlist put there beforehand: name, size
  and time) is untouched, the session's state dictionary is byte for byte the same,
  `::netlist_dir` is the same afterwards, no scratch folder is left. What is not the same is
  finding 3.
- The action log (run without `--nolog`, `c2.tcl`): a Find that opens the design logs
  `xschem load -gui {<file>}` and `xschem set readonly 1`; a Find next that descends logs
  `xschem descend -inst x1`; a Find that asks the netlist logs no `xschem netlist` line (the
  hold works) and one line `ase::ui::var_find <key> 0` (finding 6).

### D. Guards taken out in `/home/analog/gopax` (`x_g_nogui.log`, `x_g_gui.log`)

Eleven at once, rebuilt, the suite on both arms.

- `nokey` on a netlist line (`var_find_netlist_lines`): rows "N the lines that name it ..."
  and "N the place, for a sentence" red.
- The file half of the identity Find next looks its last use up by (`var_find`): rows "F
  Find next: the block inside the block", "F after the last use: the first again, said so"
  red, and four rows after them as a consequence.
- No row turned red for: the held action log (`xschem log_action -suppress push` and `pop`
  in `var_find_netlist`); `-noalert` in `var_find_netlist_write`; the origin guard in
  `var_find_reach`; "the first listing wins" in `var_find_order`; the call of
  `ase::ui::pane_selected` in `pane_ctx_prepare` (row "M selecting in one pane still clears
  the others" stays green without it, so it passes for another reason: the tree's own
  selection event clears them at the next `update`); and in C the restore of
  `prev_set_modify`, the restore of `xctx->format`, and `hier_sel_walk(NULL, 0)` in
  `hier_sel_unpark()` (it only matters when the population differs, which the walk's restore
  never produces).

### E. The fix agent's defect (1)

`e1.tcl` (no display): load a copy of the top sheet; walk; another writer adds a resistor to
the file on disk and its time moves; the user adds a wire and saves, with `ask_save` standing
in and answering Cancel.

- Base, no walk: the question "Has been changed since opening. Save anyway?" comes once and
  the other writer's resistor is still in the file. Base after `xschem list_hierarchy` or
  `xschem netlist`: the question does not come, the file is overwritten, the resistor is
  gone; `xschem check_symbols` goes from 0 to 7 warnings. Both engines.
- Clone after `xschem hier_instances`: the question comes, the resistor stays.
- On the user's path (`c1.tcl`): after a Find that asked the netlist, the same save asks 0
  times and the other writer's resistor is gone. After a Find that did not ask the netlist
  the question comes. So Find's scratch netlist does leave the design window in that state.
- The cure tried in `/home/analog/gopax`: `time_t save_mtime_v = xctx->time_last_modify;`
  beside `save_prev_mod`, and `xctx->time_last_modify = save_mtime_v;` after
  `xctx->prev_set_modify = save_prev_mod;`, in `hier_psprint()`, `global_spice_netlist()` and
  the Spectre, Verilog, VHDL and tEDAx netlisters. It builds with no new warning. `e1.tcl`
  then gets the question and keeps the resistor after `list_hierarchy` and after `netlist`,
  both engines, and the fix agent's `p7.tcl` answers 0 warnings after both walks
  (`e1_cure.log`). Only the SPICE netlister and `list_hierarchy` were run; the other four
  were compiled and not run. With the cure the suite's two control rows "P disk control:
  `xschem list_hierarchy` ... forgets when the file was read" and "P memory control ..."
  turn red (`x_cure_nogui.log`: got `{1 0 1 0}`, expected `{1 0 1 1}`), because they assert
  the base defect: they must change with the cure.

## Findings

1. **blocker by the brief's rule (a changed sheet); memory undo engine only.** With
   `undo_type memory`, `xschem hier_instances` empties the sheet's header text
   (`xschem get header_text`: the licence lines after the version record), and the next save
   writes the file without it. `a1.tcl`: state differs in `header_text` and the sheet's text
   after every call on the memory engine; `a2.tcl`: the file saved afterwards no longer holds
   "TOP LICENCE TEXT". The disk engine keeps it. What weighs against the grade: the memory
   engine is not the default, and the base loses the header the same way after `xschem
   list_hierarchy`, after `xschem netlist` and after one plain undo (`a4.tcl` in
   `/home/analog/gb07`: 21 characters, then 0). The promise "the window is as it was" is
   false in that word all the same. Not tried: keeping `xctx->header_text` across the walk in
   `hier_instances()`.
2. **should.** The redo history is cut, on both engines. Two edits, Undo, the command, Redo:
   nothing comes back (`a1.tcl` "undo, command, redo", `a2.tcl`). The base walks do the same
   (`a2_base_list_hierarchy.log`, `a2_base_netlist.log`); with no walk the redo works
   (`a2_base_none.log`). The command's comment in `src/scheduler.c` says the undo history is
   untouched, and the suite's row "and a redo brings one back" undoes after the command, so
   it cannot see this. The user meets it as: undo twice in the schematic, right-click Find in
   design in ASE-L, and Redo does nothing.
3. **blocker.** When the netlist is asked, the design window is not where it was, although
   the plan's sentence and the suite's row say so. On a clean design window with R1 selected
   and no highlight (`c3.tcl`), after a Find for a variable used nowhere: `xschem get
   hilight_nets` goes from 0 to 1 and the highlight snapshot grows from 129 to 761
   characters, with the fixture's unnamed nets in it (`#net1`, `#net2` and on: the
   netlister's own marks on unconnected nets); 247 pixels differ after a redraw; the
   Netlist button of the design window goes from `#888888` to `red`; View > unhighlight all
   brings the pixels back. A plain `xschem netlist` on the same window leaves the same marks,
   so they are the netlister's. In `c1.tcl`, same Find with an unsaved wire, two instances
   and a wire selected: the wire is not selected again (`lastsel` 3 to 2), the time the file
   was read at is zeroed (part E above: the save question is gone and another writer's work
   is overwritten), and the user's `netlist_postprocess` hook ran once, seeing
   `::netlist_dir` as the scratch folder and `xschem get netlist_name fallback` as `tb.spice`
   while the file written is `find.spice`. The suite's row "X and the design window is where
   it was: sheet, selection, view, modified flag" reads none of these. On a design with no
   ERC mark the highlights would not appear, and the button would turn green with no netlist
   written where the user expects one; I did not run that case.
4. **should.** The rule counts attributes that are no expression. `b2.tcl`: a variable called
   `x` is "used" by every device that carries `spiceprefix=X` (M1 with a numeric width is
   found), `nfet` by `model=nfet`, `true` by `footprint=TRUE`, `alt2` and `colib` by
   `schematic=colib/alt2.sch`. Same family as the `name` and `lab` exception. Also a comment
   line inside a code block counts (`b1.tcl`, `code-comment`, `code-semicolon`), and so does
   an attribute the format never writes (`comment=wn`). Which attributes count is the user's
   to say.
5. **should.** Eight guards no row holds, and one row that passes for another reason: the
   list under D above.
6. **note.** The action log line of a Find that asks the netlist and moves nothing is
   `ase::ui::var_find <key> 0`: it names no variable, so a replay acts on whatever row is
   selected then. A Find that moves logs only its moves, not the selection (`c2.tcl`).
7. **note.** `xschem hier_instances <top>`: a top that is a symbol file or a directory is
   loaded and listed as a schematic, with no error (`a1.tcl`, "top=symbol", "top=dir"); a top
   spelled otherwise than the window's path (`lib2/../tb.sch`, a symbolic link) is listed a
   second time from disk. Find is right all the same, since `var_find_order` normalises and
   takes the first listing (`b2.tcl`: the unsaved edit of R2 is found), but that is the guard
   with no row in 5.
8. **note.** The netlist reader (`b1.tcl`): after the `.ends` of a `.subckt` inside a
   `.subckt` the rest of the outer one is placed at "the top level"; lines of a `.control`
   block count (`print wn`, `alter R1 = wn`; `let wn = 3` does not, being a key); a
   continuation line with blanks before its `+` is not joined; a net called like the variable
   (`R2 a wn 1k`) and an X line whose subcircuit is called like it (`Xwn a b wn`) become
   stops of Find, with the sentence "reaches this element through the netlist", which is not
   so for a net name. The first sentence does say "names". All of this only when no instance
   uses the variable.
9. **note.** Find next asked after the design window was closed answers "the element found
   last is not the one selection of the design window any more"; it does not say the window
   is closed. The cure it names is right (`c1.tcl`).
10. **note.** A rubber-band selection under way is not among the refusals of
    `hier_instances()`; the command ran and left the state the same (`a3.tcl`).

## New defects beside the stage (for the driver to file)

- The memory undo engine drops the sheet's header text on any undo: `a4.tcl` in
  `/home/analog/gb07`, `undo_type memory`, one wire, `xschem undo`: `header_text` goes from
  21 characters to 0 and a redo does not bring it back; the next save writes the file
  without its licence lines. Finding 1 is this defect reached through the new command.
- The fix agent's defect (1), measured as what the user meets: part E above.

## Decisions that are the user's

Which attributes count as a use (finding 4). Whether a Find that has to ask the netlist may
run the user's `netlist_postprocess` hook and colour the Netlist button (finding 3).

## Autosave files and what I left

`git status --short --ignored | /usr/bin/grep '~'` before and after, in the clone and in
`/home/analog/gb07`: the same lists, nothing new (`tilde_*_before.txt`, `tilde_*_after.txt`).
Three of my display runs were killed by their timeout on a question of my own probe (a
modal "UNSAVED data" box after I used a command that does not clear the modified flag); they
left two `/tmp/xschem_emergencysave_trec_*` folders and my fixture folders, which I removed,
with the action log `/tmp/Xschem.log.9` of the one run without `--nolog`. I stopped one of
my own background tasks, no other process. `/home/analog/gopax` is left in place.

## Not measured

- `xschem window_selection` for the preview context and the Waveform Viewer's context.
- A simulator really running (the run lock was set by hand).
- The entry chosen with the pointer on the posted menu, and the editor's real save dialog
  (`ask_save` stood in for Save; Cancel and No are the suite's).
- The Spectre, Verilog, VHDL and tEDAx walks with the cure of defect (1) (compiled only).
- Find on the user's path with the memory undo engine; `c2.tcl` and `c3.tcl` with the tabbed
  interface off (only `a3.tcl` and `c1.tcl` ran both ways).
- A cure for findings 1, 2 and 3.
- The suites that name a changed function, other than the new one; the full regression;
  anything on `:0`.
