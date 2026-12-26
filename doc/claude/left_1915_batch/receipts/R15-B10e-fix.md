# R15-B10e: with a second window open, the echo of a typed line ends with the sheet the line started on, and a line that moved is followed by the sheet it ended on (issue 2379)

Procs changed or added, by full name: `ciw_line_target`, `ciw_line_place` and `ciw_waves_name` (new,
`src/ciw.tcl`), `ciw_exec` (the echo's line and the tag after the line's answer, `src/ciw.tcl`). No C
function. No other proc.

## What was asked

The user, 26 December 2026: "Card 994: a typed line in the Command window acts on the last crossed
sheet (with card 1137)". Card 994's chosen option: the echo of a typed line names the window and the
sheet it was carried out on, so a wrong target is seen at once. Card 1137's: only when the line could
have gone elsewhere (a second schematic window, a detached tab or a Waveforms window is open); with one
window, tabs or not, the echo is exactly as today; the words stand at the end of the echo, for example
`> xschem netlist   [sheetB.sch]`; the session log's line is unchanged; the words name the window that
was current when the line started.

## "Today", measured first on the code before

On the tree at `5c4b0a0c4`, a private display, a real pointer: the main window (sheetA.sch) above, a
second window (sheetB.sch) below, the Command window to the right. A click in the lower window's
drawing area; the pointer up across the upper window's sheet, then to the Command window's line;
`xschem get schname` typed there answered the path of sheetA.sch, and by a road round the upper window
the path of sheetB.sch. The echo was `> xschem get schname` both times. A typed line also acts on a
Waveforms window's own context once the pointer went into that window last (`xschem get schname`
answered a sheet `untitled.sch` that nobody made).

How the editor tells that a line could go elsewhere, measured: `xschem windows` gives one row per
sheet, and the second word of a row is the window the sheet is in: the tabs of one window share it; a
second window, a detached tab and a Waveforms window each have their own.

## What changed

- `ciw_line_target` (new): the words the echo ends with. Empty while every row of `xschem windows`
  names one window. Else three spaces and, in brackets, the file name of the sheet the current window
  shows (the tab in front, at the level the window is at); a Waveforms window by the word Waveforms
  and its cell (`ciw_waves_name`, from the viewer's own record); `window <n>, <words>` where another
  open sheet goes by the same words (the sheet a Waveforms window keeps is not counted). Two
  Waveforms windows of one cell are named by their title bars' own words, state's name and all
  (`ciw_waves_name <context> 1`), and by the number only where the two titles read the same too.
  Asked as `ciw_line_target end` it answers the same words with an arrow before them, however many
  windows are left. It calls nothing of Tk.
- `ciw_line_place` (new): the place a line is compared by, the window's number, the level and the
  file.
- `ciw_exec`: the echo is `> <line><words>`. The words and the place are read before the echo, under
  a `catch`, before the line is evaluated: they are where the line STARTED. When the line has come
  back, its answer or its error is written as before, and the session log's lines of the line; then,
  only where the echo carried the words and the place is another one, one more tag is written:
  `   [-> <words>]`, where the line ENDED. It comes after the log's lines so that it is the pane's
  last line also where the log writes its own line of a window when the line is logged (a typed load
  after work in another window). The history, the evaluation and the session log's file get the
  typed line as before.

## What the first build did not hold, measured on it before the change

On the commit of the first build (`0920f6194`), a private display, two windows, the suite's new rows
red there first:

- a line of several commands that moves the place itself and then acts was echoed with the sheet it
  did NOT act on: `xschem load <sheetE>; xschem netlist` typed with sheetB current was echoed
  `[sheetB.sch]` and wrote `sheetE.spice` (row G1); `xschem select instance x1; xschem descend;
  xschem netlist` was echoed `[top2379.sch]` and wrote `blk2379.spice` (G3); `xschem go_back; xschem
  get schname` was echoed `[blk2379.sch]` and answered the upper sheet's path (G5); `xschem
  new_schematic switch <the other window>; xschem netlist` was echoed `[sheetA.sch]` and wrote
  `sheetB.spice` (G7);
- a typed `xschem load <file>` with the second window current was echoed `[sheetB.sch]` and its
  sheet came up as a tab of the MAIN window (G2);
- the words of a Waveforms window carried the state's name (`[Waveforms test_nfet_final
  (ngspice_state1)]`), long enough to break in the pane (H5, W1);
- no row held the level the window is at (K1 holds it now).

The echo's words stay what they were: where the line started. What is new is the second tag.

## Every choice built that the request does not spell out

1. Two open sheets of one file name are told apart by the window's number before the name
   (`[window 5, sheetB.sch]`), the number the title bar shows in brackets and the Command window's
   line `window 5 activated:` says. The other option: the number on every echo, or the folder. The
   cards show the name alone and say nothing of twins.
2. The sheet's name is its file name without the folder, as the title bar shows it.
3. A Waveforms window is named by the word Waveforms and its cell, not by the sheet of no name its
   context keeps and without the state's name or `(unsaved)` that its title bar adds. Two Waveforms
   windows of one cell are told apart by their titles' own words (a Waveforms window's title bar shows
   no number); by the number only where the two titles read the same.
4. A sheet in a tab that is not in front counts as a twin too (the rule reads every open sheet).
5. A line that fails is echoed with the words like any other; a line refused while another is under
   way has no echo, as before.
6. The words share the echo's blue; they are part of the one echo line. The tag of the end is a
   line of its own in the same blue.
7. The place is compared as it is (the window's number, the level, the file), not by the words: a
   line that closes the twin's window changes the words of its own window and moves nowhere.
8. The tag of the end names the place however many windows are left: a line that closes its own
   window, the last beside the main one, is followed by the main window's sheet.
9. A line that gives the sheet another file name counts as a move.

## Rows, and how each was seen red

A new suite, `tests/headless/test_typed_line_echo_names_its_sheet_2379.tcl`, registered in both lists
(the Command window's own suite has no bench of two windows and no real pointer).

The first build's rows, red on the code before it (`5c4b0a0c4`), the suite run through that tree's
launcher from this copy's file, on the three arms: rows H1 to H8 red there for want of the proc; P1,
P2, P3, P4, S1, S2, T1, W1 and L1 red because the echo ends with nothing; C1, C2, P0, P5 and L2 green
there, the controls (one window as before, the pointer's own road, the refusal as before, the replay
as before).

The rows of the second tag, red on the first build (`0920f6194`: this copy's suite text, `src/ciw.tcl`
as committed there): H5 (the Waveforms words), H6 (two views of one file are two places), E1, E2, P3,
G1, G2, G3, G5, G10, G6, G7, G8, G9 and W1 with a display, H5, H6, E1 and E2 without one, and L3 with
the session log on. Green before and after, the controls: K1 (the first build named the level
already; no row held it), G4 (a line that moves nowhere), C1 and C2 (one window: no tag at either
end), P2 and P4 (no tag of an end after a line that moved nowhere), L1 and L2.

One window, the pane compared whole: a probe that types nine lines in one window (a typed load that
makes a tab, a line that changes the tab and asks, a load and a question in one line, a line that
fails, a line that prints) wrote the same pane text, byte for byte, on the code before the item
(`5c4b0a0c4`), on the first build and on this text.

Mutants of the repaired text, each written into `src/ciw.tcl`, the suite run, the text put back and
compared:

| mutant | rows red |
|---|---|
| no tag of the end | E2 P3 G1 G2 G3 G5 G6 G7 G8 G9 W1, L3 with the log |
| the tag of the end whether the place moved or not | P2 P4 G4 |
| the tag of the end also where the echo carried no words | C2 |
| the tag of the end written before the line's answer | G1 G3 G5 G7 G8 |
| the tag of the end empty when one window is left | G9 |
| the tag of the end without its arrow | E1 P3 G1 G2 G3 G5 G6 G7 G8 G9 W1 |
| the tag of the end in the session log too | L3 (with the log) |
| the tag of the end in the line's history too | G8, L3 with the log |
| a Waveforms window named as its title bar names it | H5 W1 |
| the place without the level and the file | E1 G3 G5 G10 |
| the place without the window | H6 |
| the words whatever the number of windows | H1 H2 (no display) |
| no words | H3 H4 H5 H6 H7 K1 E1 P1 P2 P3 P4 S1 S2 G1 to G9 T1 W1 |
| the echo's words read after the line was carried out | H8 P3 G1 G2 G3 G5 G6 G7 G8 G9 W1 |
| no number for two sheets of one name | H4 H5 H6 (no display) |
| the sheet a Waveforms window keeps counts as a twin | H5 |
| a Waveforms window named by the sheet it keeps | H5 |
| the rule counts sheets, not windows | H2 (no display) |
| the echo's words in the session log's line | E2 L1 L2 (with the log) |
| the words made part of the line itself | P1 P2 P3 P4 S1 S2 L1 L2 L3 G1 to G9 T1 W1 (with the log) |
| the words name the window's TOP sheet, not the level it is at | K1 E1 G3 G4 G5 |

Added last, each made in the running program (the proc redefined, then the suite's own text): the
tag of the end in an answer's colour, E3 red; the end told by the echo's words instead of the place,
S3 red; the tag of the end written before the session log's lines again, E2 red (with the log); two
Waveforms windows of one cell by the number, H9 red; two whose titles read the same by the title all
the same, H10 red. On the commit before these rows' code, H9 is red on the three arms and E2 with the
log (there the tag stood before the log's two lines); S3, E3 and H10 are green before and after. Row
E2 in the table above is the row of that name as it was then: it read the proc's text for where the
tag is asked. It reads the pane with the session log on now, and the text the log's file gained,
which is the same before and after.

The last line of the table is another hand's mutant, which redefines the proc in the running program and then
runs the suite's own text; its file was taken with two lines changed (where its note goes; the proc's
argument list, since the proc has one now). Row G10 was added after these runs and was run under the
mutant of the place alone.

## In the user's form

The user's start line on the tree's bench `tb_bandgap` (read only), a copy of the user's settings in
a throwaway home, the Command window's line typed key by key, a real pointer, 1920x1080 under openbox:

- one window: `> xschem get instances`, answer 26;
- `xschem load <the block's sheet>` typed: the user's settings keep tabs, so the block's sheet came
  up as a second tab; the echo stays `> xschem get instances` (answer 101);
- the tab detached by a typed `xschem new_schematic detach .x1.drw`, the block's window below the
  bench: a click in the block's window, the pointer up across the bench's sheet to the Command window:
  `> xschem get instances   [tb_bandgap.sch]`, answer 26; by the road round the bench:
  `> xschem get instances   [bandgap.sch]`, answer 101;
- Tools > Launch ASE-L, Session > Load State, Simulation > Netlist and Run (the Waveforms window is up
  from the state): with the pointer in the Waveforms window last,
  `> xschem get instances   [Waveforms tb_bandgap (unsaved)]`, answer 0; with the bench current,
  `[tb_bandgap.sch]`, answer 26.

Not driven by keys and clicks there: the tab's own menu entry that detaches it (the typed command
stood for it), a second window made by the Library Manager or by a descend into a new window, a
screen of 1366x768 (the item adds no form; the words end a line of the pane, which wraps).

## Neighbouring states tried

Two tabs in one window (nothing added); a second window closed again (nothing added again); a tab
detached; two files of one name in two folders; one file in two windows (a second view); a real
Waveforms window from a saved state; a line that makes another window current; a line that fails; a
line while another is under way; the session log on; no display (the rule answers, no echo exists).
Tried with the second tag: a window one level down and up again; a load, a way down, a way up and a
switch, each followed by a netlist or a question in the same line; a typed load alone; a line that
moves and then fails; a line that closes its own window, with two windows left and with one; one
window with two tabs and a line that changes the tab; two Waveforms windows of one cell.
A line that saves the sheet under another name (row G10).
Not tried: a second ASE-L session window (it holds no sheet a typed line can act on), a campaign
under way, a line that closes the Command window itself, a line that waits at a box while the
pointer goes into another window.

## Gaps I know of

- The words tell; they do not stop the line. The wider cure of card 994 is not built.
- A line of several commands is one line to the two tags: they do not say which command acted where,
  and a line that goes away and comes back (`xschem descend; xschem netlist; xschem go_back`) gets no
  tag of an end. Work a line delays (`after 1500 {xschem netlist}`) is done on the window current
  then, and no tag knows of it. A tag at the end of a line longer than the pane is wide can break
  inside its brackets (the pane's wrapping is as it was).
- The in-the-user's-form drive below is the first build's: its Waveforms line reads
  `[Waveforms tb_bandgap]` now. The second tag was not driven in that form.
- Tools > `Execute TCL command` has no echo of this kind and gets nothing.
- With the session log on, the pane already shows the log's own line of a window
  (`xschem new_schematic switch <window> <file>`) after the answer of the first line typed in another
  window; that line stays as it is, so the sheet can be read twice there.

## Join

- `src/ciw.tcl`: three new procs above `ciw_exec` (`ciw_waves_name`, `ciw_line_place`,
  `ciw_line_target`); in `ciw_exec` the three lines that end with `ciw_echo "> $cmd$where_" input`,
  and the block that writes the tag of the end, after `ciw_log_outcome $code $cmd $res`, the last
  thing the proc does. The join's greps: `/usr/bin/grep -c 'ciw_echo "> \$cmd\$where_" input' src/ciw.tcl`
  answers 1 and the line stands before `set code [catch {uplevel #0 $cmd} res]`;
  `/usr/bin/grep -c 'set end_ \[ciw_line_target end\]' src/ciw.tcl` answers 1 and the line stands
  after it.
- `tests/run_regression.tcl`: one line after `"headless/test_ciw_names_waveforms_window_2123"` in each
  list. `doc/claude/issues/NUMBERING.md`: one line after the line of 2397; the pointer line untouched.
  `src/startup_quiz_bank.tcl`: the question `ciw-echo-names-sheet` after `ciw-close-log`, in a topic
  of its own (`CIW and windows`).
- A row of another item that reads the WHOLE echo of a typed line while a second window, a detached
  tab or a Waveforms window is open must expect the words at its end; one that reads the LAST line
  the pane gained after such a line must expect the tag of the end there when the line moved the
  place (a load, a descend, a go_back, a switch, a window closed).
