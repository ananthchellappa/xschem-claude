# Batch of 2026-12-04 — the rectangle takes back, Find in design, one-axis zoom

Driver: the session of the public tree. Shape: one crew per stage of at most three agents (fix,
verify, close), the crews ONE AT A TIME, all in the clone `/home/analog/gopa` (started at
`7f86348f4`); the driver checks each receipt, enters it in `LEDGER.md`, makes a local commit in
the clone, and starts the next crew. After the last crew: one full regression, the commits in
the user's tree, a patch for the private tree. Rules for the crews: `CREW_BRIEF.md`.

## The request (the user's words, 2026-12-04)

> Use batch mode ( you orchestrate and hand off to sub-agent task crews one at a time and
> collect recipts onto ledger) to implement the following
>
> 1. The select for save and for direct-plot, where we added support for selection rectangle -
> we DO want to be able to take-back using select as well. That is, there are some currently
> selected (for save or plot, irrelevant) and user may draw another selection rectangle and -
> now, those that WERE selected will be taken-back and those that weren't will be added. The
> other issue I found here - do Ctrl-4 in a linked schematic, select a signal, click again to
> take-back, press ESC - you get an empty strip added in Waveform Viewer
>
> 2. One very powerful one we need to put in to close the gap with Cadence: in ASE-L,
> right-click on a variable in the Design Variables pane and pick "Find in design" (currently
> we only have Add, Edit, Delete) and, next thing, the schematic (if it's not open, it will be
> opened - like Session > Design Window) and Xschem will descend to necessary level and select
> the element containing this variable (the first of them). If user leaves this one selected,
> she may, then, in ASE-L, right click on same variable, and choose "Find next" (normally
> greyed out) and she will be taken to next one
>
> 3. Other small things - already available, but need better UX:
>
> In Waveform Viewer, to zoom (only) horizontally, we have to move mouse pointer to x-axis and
> Ctrl-scroll (wheel). Please implement support for same with Mouse pointer IN the graph area
> and Ctrl-Shift-scroll_wheel
>
> And, in Waveform Viewer, like above request, do similar for vertical zoom - where,
> currently, user has to move pointer to y-axis area and Ctrl-scroll - ensure that vertical
> (only) zoom is available with pointer IN the graph area and Alt-Shift-Scroll_wheel

Later the same evening, on Find in design. The user proposed searching the netlist text instead
of the schematics; the driver recommended asking the netlister's own walk for the instances and
their attributes, and offered one thing from the netlist: "when no instance names the variable
but the netlist does contain it (through a symbol's default, for example), Find could say so
instead of 'not used'". The user's answer:

> follow your plan, but, yes, let's add support for : netlist does contain it (through a
> symbol's default, for example)

What is marked **driver's choice** below is not in those words: build it as written, and name
it in the receipt as a decision the user has not taken.

---

## Stage A — the rectangle takes back; no empty strip (issues 1907 and 1908)

Fix time box: about 60 minutes. Suite: `tests/headless/test_sod_rect_toggle_1907.tcl`.

Where: `src/ase_window.tcl`, the block headed "The rectangle and the take-back (issues 1902 and
1903)": `ase::ui::sod_rect`, `ase::ui::sod_click`, `ase::ui::sod_take_back`, `ase::ui::sod_has`,
`ase::ui::sod_end`, `ase::ui::dp_finish`, and issue 1906's colours (`ase::ui::sod_hi_sync`,
`ase::ui::sod_hi_object`). Spec: `doc/claude/specs/ase_l.md`. Issue files 1902, 1903 and 1906
say what stands.

**1907 — a rectangle in a pick mode only adds.** Wanted: every net a rectangle takes follows
the rule a click on it follows. A net that is picked (Direct Plot: every signal of it is a
trace of the queue; the Outputs flavours: its row carries every flag of the flavour, the rows
the session saved before the mode was entered included) is TAKEN BACK, exactly as the second
click takes it back (`ase::ui::sod_take_back`: the trace or the row goes, the colour goes, a
row the mode had changed is put back as it was). A net that is not picked is added, as today.
One rectangle may do both, and the CIW says in one sentence how many were queued and how many
taken back. A bus of which only some bits are picked follows the click's rule for it. The
rectangle still takes nets only (not pins, not sources), and mode `diff` is as it was: say in
the receipt what it does.

Family to sweep in the same pass: a rectangle on a lower sheet after a descend (the base level
of the session); a rectangle that takes back the last picked net, then Esc (Direct Plot plots
nothing and the highlights that stood come back, issue 1906); the same rectangle drawn twice
(everything as before the first); a net shown through a label and a wire in one rectangle
(one net, toggled once); the Outputs pane following within a moment; the colours of issue 1906
after each step, read on the sheet (`xschem hilight_snapshot`), not from the mode's own tables.

**1908 — Direct Plot: a pick taken back, then Esc, adds an empty strip to the Waveform
Viewer.** The user's steps: Ctrl-4 in a linked schematic, click a signal, click it again, Esc.
Reproduce it first on the base build and say where the strip comes from. Wanted: a Direct Plot
that ends with nothing to plot leaves the Waveform Viewer exactly as it was: no strip, no tab,
not opened and not raised if it was not open. Family: the same after a rectangle took back
everything; every ending where `ase::ui::dp_finish` answers that nothing was drawn (results of
an operating point, every trace refused, the results file not read): none may leave a strip;
Ctrl-4 then Esc with nothing ever clicked (check it stays clean). With a viewer that already
shows strips: their count, their traces and the tab are the same after as before.

Interleavings for the verifier: a second tab on the same design while the mode is up; a
descend and a way back up between two rectangles; the mode ended by another mode instead of
Esc; the ASE-L window closed while traces are queued; a rectangle while the bus dialog of an
earlier one is open.

---

## Stage B — Find in design, Find next (issue 1909)

Fix time box: about 120 minutes. Suite: `tests/headless/test_ase_find_var_1909.tcl`.

**What the user gets**

1. The right-click menu of the Design Variables pane (`ase::ui::build_pane`, pane `vars`) reads
   Add…, Edit…, Delete, a separator, `Find in design`, `Find next` (the user's spelling). The
   menu bar's Variables menu gets the same two entries, acting on the first selected row.
2. A right-click on a row that is not part of the selection selects that row alone, so the
   menu acts on the variable under the pointer; a right-click on a selected row or on no row
   leaves the selection. **Driver's choice:** this holds in all four panes
   (`ase::ui::pane_ctx_post`), because Edit and Delete have the same need.
3. `Find in design` (enabled when there is a variable to act on): raises the session's design
   window, opening it if it is not open, as Session > Design Window does
   (`ase::ui::design_window`); finds every instance of the design's hierarchy that uses the
   variable; goes to the sheet of the first; selects that instance alone; and says in the CIW
   which it is, where, and how many there are, in the form
   `ase: Find in design — <variable>: 1 of 5, <instance> at <the top level | path>`.
4. `Find next` is greyed out unless the last Find of this session was for the same variable AND
   the instance it found is still the one selection of the design window, on that sheet, AND
   there is more than one use. It goes to the next use. **Driver's choice:** after the last use
   it goes to the first again and says so.
5. A variable that no instance names, neither on itself nor through its symbol (below): **the
   netlist is asked** (the user's word of this evening). Find writes the design's SPICE
   netlist to a scratch file and looks for the variable there.
   - The netlist names it: the CIW says so, with the place (the top level or the subcircuit,
     and the first word of the line); the lines whose instance can be found on its sheet are
     the uses, and Find and Find next go through them as through any other, each time saying
     that the variable reaches this element through the netlist and is written on no instance.
     A line that belongs to no instance (text of a code block, a line no instance answers to)
     is named in the CIW and is not a stop of Find next.
   - The netlist does not name it either: one CIW sentence saying that no instance of the
     design and no line of its netlist uses the variable, with how many schematics were read;
     the design window is where it was.
   - The netlist cannot be written: the CIW says that no instance names the variable and that
     the netlist could not be asked, with the netlister's reason.

**What counts as a use (driver's choice, the crew sharpens it and writes the rule down):**

- *On the instance:* the variable's name as a whole word (not inside a longer identifier, not
  the unit letter of a number) in the VALUE of an attribute of an instance; the instance's own
  `name` and a net name (`lab`) do not count; a netlist code block counts.
- *Through its symbol* (the user's example, "a symbol's default"): the netlister takes a token
  the instance does not carry from the symbol's template, and writes the symbol's format as it
  stands. So an instance also uses the variable when (a) a token of its symbol's template
  names it, the instance does not carry that token, and the symbol's netlist format refers to
  the token; or (b) the format itself names it. The CIW says which, so the user knows the
  variable is not written on the element they are looking at.
- *In the netlist only* (item 5): the variable's name as a whole word on a line of the netlist,
  not as the first word of the line, not on a comment, `.subckt` or `.ends` line, and not as
  the key in front of an `=`. A net of the same name can be such a word: say "names", not
  "uses", in that sentence, and never mix these lines with the uses found on instances.

Letter case: the rule ASE-L itself uses to decide that two variable names are the same (find
it and cite it by symbol).

**Order (driver's choice):** the design's top sheet first, in instance order; then depth
first. A schematic that is instantiated several times is searched once and reached through the
first path to it.

**How it is built**

- The search does not walk the user's window. A new engine command lists the hierarchy:
  `xschem hier_instances [<top schematic file>]` answers one element per schematic,
  `{<schematic file> {{<instance name> <symbol reference> <type> <the schematic file a descend into it loads, or empty> <attribute string> <the symbol's template> <the symbol's SPICE netlist format>} ...}}`
  (the last two as the SPICE netlister reads them; cite where it does):
  the sheet shown first, read from memory (so an edit that is not saved counts), then the top
  file when it is given and is another one, then every schematic under them, each once. Build
  it on the walk `hier_psprint()` (`src/spice_netlist.c`) does for `xschem list_hierarchy`:
  the same save and restore pair (`undo_shield_push`, `push_undo`, `pop_undo(2, 0)`, the
  pseudo level, `pop_undo(4, 0)`), `get_additional_symbols`, `get_sch_from_sym()` for the file
  of each instance, and descend where a SPICE netlist of the design would expand a
  subcircuit (`global_spice_netlist()` and `spice_block_netlist()` have the conditions; cite
  the ones you take). It calls no `zoom_full` and draws nothing.
  **The promise, with a row for each word of it:** after the command the window is as it was:
  the sheet's objects (an unsaved edit included), the modified flag and the title, the
  hierarchy level and path, the zoom and the origin, the highlights and pin markers, the
  read-only flag, and the undo history (an undo after it undoes the user's last edit). Both
  undo engines (`undo_type` disk and memory). Say in the receipt what it does to the
  selection; if it clears it, Find puts back the selection it found when nothing is found.
  Measure its time on the largest hierarchy of this tree and write the figure in the receipt.
- From that list, Tcl computes the uses and a path to each (`ase::ui::var_find_*`, or a
  namespace of your choice in `src/ase_window.tcl`): pure procs, tested without a window.
- Going there reuses what `wviewer::browser_descend_to` (`src/wave_viewer.tcl`) does: the
  design window raised, the context checked by reading it back, the origin guard
  (`wviewer::hier_origin_ok`), then `wviewer::hier_walk` to the sheet. Do not write a second
  walker. Then the instance is selected by name and the selection read back.
  A use under a vector instance (`x1[3:0]`), which the walk refuses: descend into its first
  element if that needs no dialog; if it does, the CIW names the sheet and why it was not
  opened, and Find next goes on.
- **The netlist of item 5** is written only when the instances give no use. It goes to a
  scratch file that is removed afterwards. It must not replace or touch the run directory's
  netlist, nor what ASE-L captures from that one (`ase::netlist_in_place`,
  `ase::facts_capture`, `ase::op_cards_capture`); reach the design the way `ase::netlist` does
  (`ase::with_design_current` when the window stands on a lower sheet), with no alert window.
  If a test fences where ASE-L may call `xschem netlist`, extend the fence with the reason, do
  not go round it. A line is brought to its instance with what the Signal Browser uses for a
  simulator's path that ends in a device (`wviewer::hier_walk` with `leaf` on,
  `wviewer::hier_device`); the subcircuit's schematic is the netlist's own `** sch_path:` line.
  Pure procs for the reading of the netlist (continuation lines joined), tested on text.
- `Find next` reads the hierarchy again (the design may have changed), finds the use it stands
  on, and goes to the one after it; when that use is gone it starts from the first and says so.
- **Driver's choice, the view:** arriving on another sheet shows it whole, as a descend does.
  On the sheet already shown the view is kept when the instance lies wholly inside it;
  otherwise the whole sheet is shown.
- A sheet with unsaved changes that Find must leave: the editor's own question (save, discard,
  cancel) appears as for any descend; Cancel leaves the window where it is and the CIW says
  that the search stopped there.
- The action log: what `wviewer::browser_descend_to` leaves there is the model; do not invent a
  second form.

Family: a variable used on the top sheet only, in a sub-block only, in both, in a block used
twice, in a code block, in an expression (`'2*wn'`, `{wn}`), in two attributes of one instance
(one use), through a symbol's template default only, through a symbol's format only, in the
netlist only, nowhere (not in the netlist either), in a design whose netlist cannot be
written; a variable whose name is a prefix of another (`w` and `wn`), or is a unit
letter (`m`, `u`); a design window that is not open, is open on a lower sheet, is open in a tab
that is not current, is read-only, has an unsaved change; two ASE-L sessions on two designs
(the state of Find is per session); the tabbed interface on and off.

Interleavings for the verifier: Find, the user descends by hand, Find next (greyed); Find, the
user selects a second instance too (greyed); Find, the design window closed, Find next; Find in
one session, Find in another session on another design, Find next in the first; a pick mode
(Select On Design, Direct Plot) up while Find runs: Find must not start under it, or must end
it cleanly; say which and why; a simulation running.

---

## Stage C — one-axis zoom with the pointer in the graph (issue 1910)

Fix time box: about 45 minutes. Suite: `tests/headless/test_wave_wheel_axis_1910.tcl`.

Where: `src/wave_viewer.tcl`: the wheel binds of `wviewer::strip_bindings` (the block "wheel =
GRAPH pan/zoom"), `wviewer::wheel_bind`, `wviewer::wheel`, `wviewer::wheel_zoom` (its `axis`
argument, issue 0191), `wviewer::axis_wheel_window`.

Wanted, in the Waveform Viewer, with the pointer anywhere in a strip (the plot area and its
margins alike):

- **Ctrl-Shift-wheel** zooms X only, anchored at the pointer: what Ctrl-wheel does today in
  the X axis margin (every strip of the subwindow, so the stack stays aligned).
- **Alt-Shift-wheel** zooms Y only, on the strip under the pointer, anchored at the pointer:
  what Ctrl-wheel does today in the Y axis margin.
- Wheel, Shift-wheel and Ctrl-wheel are byte for byte what they are today (a row holds each).
- Both spellings of the wheel are bound (`<Button-4>`/`<Button-5>` and `<MouseWheel>`), and
  the more specific chord wins over the two it contains.

The window comes from the engine as in the margins (`xschem get graph_axis_wheel_map`): check
that it answers for a pixel inside the plot area, anchored there (a row: the value under the
pointer is the same before and after, to a tolerance you justify). A strip with a logarithmic
axis, a digital strip, a strip with a frozen range, two subwindows, the X axis shared or not.

The viewer's own list of gestures (menu hints, Help, the spec `doc/claude/specs/` of the
viewer, the tutorial if it lists wheel gestures) names the two chords.

Not in this stage, report only: what the same two chords do today on a graph embedded in a
schematic (the engine's `waves_callback`), and on the schematic canvas under
`src/cadence_style_rc`; whether Alt reaches Tk as `Alt` on an X server of Windows (the user's
screen is one) cannot be measured here: say what the bind assumes.

Interleavings for the verifier: the chord while a drag (pan, cursor, strip reorder) is held;
the chord over the Signal Browser and over the tab bar (nothing happens); the chord in a
viewer with no results; two viewers open.

---

## After the crews (the driver)

Merge is not needed (one clone). The driver re-runs the verifiers' probes, runs the full
regression once, files what the receipts hand over (issue numbers, `NUMBERING.md`, the owed
ledger), commits per issue, brings the commits to the user's tree and rebuilds there, and cuts
one patch for the private tree that carries issue 1906 and this batch.

## Driver log

| when | what |
|---|---|
| 2026-12-04 18:25 | numbers 1907 to 1910 checked free in every clone; base copy `/home/analog/gb07`; probes under `/home/analog/gbs/` |
| 2026-12-04 18:29 | crew A, fix agent started |
| 2026-12-04 18:40 | Stage B: the netlist is asked when no instance names the variable, and a use through the symbol is a use (the user's word) |
| 2026-12-04 19:06 | crew A: fix receipt in (37 min), verify agent started |
| 2026-12-04 19:30 | crew A: verify receipt in (23 min), no blocker; numbers 1911 and 1912 checked free; close agent started |
| 2026-12-04 20:07 | crew A: close receipt in (35 min); driver ran the four pick suites (green); checkpoint commit in the clone; crew B fix agent started |
| 2026-12-04 21:02 | crew B: fix receipt in (54 min); verify agent started |
| 2026-12-04 21:29 | crew B: verify receipt in (24 min), two blockers; numbers 1913 and 1914 checked free; close agent started |
| 2026-12-04 23:06 | crew B: close receipt in (about 95 min); driver read the C and ran 18 suite runs (green); the pixels of the receipt's defect 2 are the pointer's mark, not Find's; checkpoint commit in the clone; crew C fix agent started |
| 2026-12-04 23:34 | crew C: fix receipt in (24 min); driver ran its suite on both arms (green); verify agent started |
| 2026-12-04 23:55 | crew C: verify receipt in (20 min), no blocker; the driver's cure for the plot box that changes height is measured in a copy; close agent next |
| 2026-12-05 00:09 | crew C: close agent started (the row rule that reads no window, the release with Shift or Alt down, rows) |
| 2026-12-05 00:36 | crew C: close receipt in (24 min); driver ran its suites on both arms (green); checkpoint commit in the clone |
| 2026-12-05 00:47 | the driver's own pass: two repairs to Find from the look rehearsal, issue 1915 and `NUMBERING.md`; full regression next |
| 2026-12-05 01:17 | the gate, first run: one row red (W7 of `test_ase_window`, the simulator's first byte under load; red on the base build too); its wait made 120 s; second run started |
| 2026-12-05 01:50 | the gate, second run: green (`cases=301 blocks=300 counted_failures=0 skips=151`) |
| 2026-12-05 01:55 | commits in the user's tree (`2137716b2` to `ef0e89368`), built; look steps rehearsed there; owed ledger; the page; the patch for the other tree cut |
