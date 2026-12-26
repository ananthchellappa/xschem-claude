# R15-B10e: with a second window open, the echo of a typed line ends with the sheet it is carried out on (issue 2379)

Procs changed or added, by full name: `ciw_line_target` (new, `src/ciw.tcl`), `ciw_exec` (one line of
it, `src/ciw.tcl`). No C function. No other proc.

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
  names one window. Else three spaces and, in brackets, the file name of the sheet in front in the
  current window; a Waveforms window by its title (the viewer's own record, as `notify_window_active`
  asks it); `window <n>, <name>` where another open sheet has the same file name (the sheet a
  Waveforms window keeps is not counted). It calls nothing of Tk.
- `ciw_exec`: the echo is `> <line><words>`. The words are read on the line before the echo, under a
  `catch`, before the line is evaluated. The history, the evaluation and the session log's line get
  the typed line as before.

## Every choice built that the request does not spell out

1. Two open sheets of one file name are told apart by the window's number before the name
   (`[window 5, sheetB.sch]`), the number the title bar shows in brackets and the Command window's
   line `window 5 activated:` says. The other option: the number on every echo, or the folder. The
   cards show the name alone and say nothing of twins.
2. The sheet's name is its file name without the folder, as the title bar shows it.
3. A Waveforms window is named by its title, as the line `window <n> activated:` names it since
   issue 2123, not by the sheet of no name its context keeps.
4. A sheet in a tab that is not in front counts as a twin too (the rule reads every open sheet).
5. A line that fails is echoed with the words like any other; a line refused while another is under
   way has no echo, as before.
6. The words share the echo's blue; they are part of the one echo line.

## Rows, and how each was seen red

A new suite, `tests/headless/test_typed_line_echo_names_its_sheet_2379.tcl`, registered in both lists
(the Command window's own suite has no bench of two windows and no real pointer). Red on the code
before: the suite run through that tree's launcher from this copy's file, on the three arms. Rows H1
to H8 are red there for want of the proc; P1, P2, P3, P4, S1, S2, T1, W1 and L1 are red because the
echo ends with nothing; C1, C2, P0, P5 and L2 are green there and are the controls (one window as
before, the pointer's own road, the refusal as before, the replay as before).

Mutants, each written into `src/ciw.tcl`, the suite run, the text put back and compared:

| mutant | rows red |
|---|---|
| the words whatever the number of windows | H1 H2 C1 C2 |
| no words | H3 H4 H5 H6 H7 P1 P2 P3 P4 S1 S2 T1 W1, L1 with the log |
| the echo written after the line was carried out | H8 P3 |
| no number for two sheets of one name | H4 H5 H6 S1 |
| the sheet a Waveforms window keeps counts as a twin | H5 |
| a Waveforms window named by the sheet it keeps | H5 W1 |
| the rule counts sheets, not windows | H2 C2 |
| the words in the session log's line | L1 L2 (with the log only) |
| the words made part of the line itself | P1 P2 P3 P4 S1 S2 L1 L2 T1 W1 |

With the words in the session log's line the display arm stays green: the log's line is guarded by
rows L1 and L2, which run with the session log on (the whole regression's display lane).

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
Not tried: a window one level down (the name is then the block's sheet, by `xschem get schname`), a
second ASE-L session window (it holds no sheet a typed line can act on), a campaign under way.

## Gaps I know of

- The words tell; they do not stop the line. The wider cure of card 994 is not built.
- Tools > `Execute TCL command` has no echo of this kind and gets nothing.
- With the session log on, the pane already shows the log's own line of a window
  (`xschem new_schematic switch <window> <file>`) after the answer of the first line typed in another
  window; that line stays as it is, so the sheet can be read twice there.

## Join

- `src/ciw.tcl`: one new proc above `ciw_exec`, and in `ciw_exec` the two lines that end with
  `ciw_echo "> $cmd$where_" input`. The join's grep: `/usr/bin/grep -c 'ciw_echo "> \$cmd\$where_" input' src/ciw.tcl`
  answers 1, and the line stands before `set code [catch {uplevel #0 $cmd} res]`.
- `tests/run_regression.tcl`: one line after `"headless/test_ciw_names_waveforms_window_2123"` in each
  list. `doc/claude/issues/NUMBERING.md`: one line after the line of 2397; the pointer line untouched.
  `src/startup_quiz_bank.tcl`: the question `ciw-echo-names-sheet` after `ciw-close-log`, in a topic
  of its own (`CIW and windows`).
- A row of another item that reads the WHOLE echo of a typed line while a second window, a detached
  tab or a Waveforms window is open must expect the words at its end.
