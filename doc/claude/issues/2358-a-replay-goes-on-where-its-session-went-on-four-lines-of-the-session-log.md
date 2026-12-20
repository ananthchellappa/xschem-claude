# 2358 — A replay goes on where its session went on: four lines of the session log

**STAMP:** `v1 claim=partial tree=9b493e7ff stamped=2026-12-19 fix=taken open=6`

Four lines of the session log at which a replay stopped, or did something else than the
session, where the session itself had gone on: a marker set in a Waveforms window, the
close of a Waveforms window, the line of a window whose name is another one in a fresh
xschem, and a close that was answered at its box. Each was measured first on the code
before (real keys and a real pointer on a private display, the tabs on, the Cadence key
file, the log given again in a second, fresh xschem). The first two are cured here (the
replay passes them and goes on). The third is not: a replay does not go on at a window
whose name is another one in a fresh xschem; it stops there and says so, and from the first
passed line on a line that names a window is carried out only where a window's line of the
log has proven that name here. The fourth is not built in this part (its own heading below
says why). The receipt is
`doc/claude/left_1915_batch/receipts/R15-O-fix.md` (its part on issue 2358); the suite is
`tests/headless/test_a_replay_goes_on_where_its_session_went_on_2358.tcl`.

## What a designer did and saw

1. **A marker.** With the pointer over a waveform in a Waveforms window the key `m` sets a
   marker. The log got the engine's line `xschem graph_marker add_at 0 0 0 <point> <x> <y>`,
   which names no window. Given again in a fresh xschem (no Waveforms window there: a
   replay starts no simulation) the line was carried out by the sheet in front, with no
   word; with a Waveforms window open and the sheet in front it set no marker there; on a
   read-only sheet the replay stopped with `xschem graph_marker: schematic is read-only
   (use Edit > Make Editable to enable editing)`.
2. **The close of a Waveforms window.** Closed by Ctrl-q, by File > `Close Window` or by
   the corner, the log got `xschem new_schematic destroy .x1.drw` (Ctrl-q also wrote
   `wviewer::close <name>` after it). Given again in a fresh xschem the replay stopped at
   that line: no window of that name. Worse, where the session had opened a second
   schematic window after the Waveforms window, that second window has the name `.x1.drw`
   in a fresh xschem: the close line closed THE SCHEMATIC WINDOW, the wire drawn after it
   went into the main window's sheet, and the replay answered 1 with no word.
3. **A window whose name is another one in a fresh xschem.** Windows and tabs are named by
   their place (`.x1.drw`, `.x2.drw`). A Waveforms window takes a place and no line of the
   log opens it, so a schematic window or a tab made after it is `.x2.drw` in the session
   and `.x1.drw` in a fresh xschem. The window's line `xschem new_schematic switch .x2.drw
   <sheet>` stopped the replay with `... no tab or window of that name is open here, so
   the lines after this one would land on another sheet. Nothing was changed by this
   line. Open the tabs as the session that wrote the log had them, then give the log
   again.` (issue 2313's second Limit; the advice could not be followed).
4. **A close that was answered.** A second window (Ctrl-n) or a second tab (`+`) with an
   unsaved wire, closed and the box answered so that the window goes: the log got the bare
   `xschem new_schematic destroy .x1.drw`, and the log given again stood at the box
   `t2.sch: UNSAVED data: want to exit?`. Measured at every door:

   | door | box | answer | the log held | given again |
   |---|---|---|---|---|
   | second window, Ctrl-w | `Schematic "t2.sch" has unsaved changes.  Save changes before closing?` | No | the bare destroy line | stood at `UNSAVED data: want to exit?` |
   | | | Cancel | nothing | ends as the session |
   | | | Yes | the window's line, `xschem save`, the destroy line | ends as the session |
   | second window, File > `Close schematic` | `t2.sch: UNSAVED data: want to exit?` | OK | the bare destroy line | stood at the box |
   | | | Cancel | `# declined: xschem exit` | ends as the session |
   | second window, its corner | the same box | OK | the bare destroy line | stood at the box |
   | | | Cancel | nothing | ends as the session |
   | second tab, Ctrl-w | the `Save changes before closing?` box | No | the tab's line and the bare destroy line | stood at the box |
   | | | Cancel / Yes | as for the window | ends as the session |
   | second tab, the tab menu's `Close tab` | the `UNSAVED data` box | OK | the tab's line and the bare destroy line | stood at the box |
   | | | Cancel | nothing | ends as the session |
   | second tab, File > `Close schematic` | the `UNSAVED data` box | OK | the tab's line and the bare destroy line | stood at the box |
   | | | Cancel | `# declined: xschem exit` | ends as the session |
   | File > `Quit Xschem` with the second window unsaved | `Schematic "t2.sch" has unsaved changes.  Save changes before quitting?` | No | `xschem exit closewindow force` | asks the quit's box (issue 2169's rule) |
   | | | Cancel | `# declined: quit_xschem` | ends as the session |
   | | | Yes | the window's line, `xschem save`, `xschem exit closewindow force` | saves and ends xschem |

## What it does now

1. **The marker's line names its Waveforms window**: `wviewer::marker <name> add_at 0 0 0
   <point> <x> <y>` (and `anchor`, `label`, `delete`, `delete -all` the same way). On a
   sheet with a graph the line is `xschem graph_marker ...` as it was. Given again where
   that Waveforms window is open, the marker is set THERE, whatever window is in front, and
   the window in front stays in front. Where it is not open the line is passed and the
   replay goes on; the Command window says
   `# replay: this line was passed: wviewer::marker <name> add_at ...: the Waveforms window
   it names is not open here, so it did nothing. Open that window (a run or a plot of the
   session), then give the line by hand.`, the end sentence counts it
   (`# replay of <log>: 1 line of a Waveforms window was passed (that window is not open
   here).`) and the short line where the designer looks says `The replay did not carry out
   1 request; see the Command window`. Typed by hand after the window is opened, the line
   sets the marker.
2. **The close of a Waveforms window is one line, the viewer's own**: `wviewer::close
   <name>`, whatever road the window goes by: Ctrl-q, File > `Close Window`, the corner,
   the ASE-L window closed, a script's call, the engine's close of its place. The engine
   writes that line where it closes such a window (`wviewer::close_line`) and no line of
   its own, so no line names the window's place any more. Given again where the window is
   open it closes it; where it is not, the line is passed with the note
   `# replay: this line was passed: wviewer::close <name>: the Waveforms window it names is
   not open here, so it did nothing.` and the replay goes on.
3. **No line is carried to another window than the one of its name, and a window's line
   proves its place.** In an xschem where a Waveforms window took a place, a window's or a
   tab's line ends with the word `sheet`: `xschem new_schematic switch .x2.drw <file>
   sheet`. At a replay (Tools > `Replay action log`, a line of the log itself) such a line
   goes to the tab or window of its name where that one shows that file (a never-saved
   sheet for a never-saved sheet), as a window's line always did. Where that name is not
   open here, or shows another sheet, THE REPLAY STOPS THERE, with the sentence it had:
   `xschem new_schematic switch <window>: no tab or window of that name is open here, so
   the lines after this one would land on another sheet. ...` or `... the tab of that name
   holds <sheet> here, and held <file> in the session that wrote the log, ...`. Where the
   place of the line's name shows the file and NO OTHER tab or window shows it, the line
   PROVES that place for the lines after it (thing 4); where another one shows it too, the
   proof of that place is forgotten. A session that never had a Waveforms window writes
   its window's lines as it did, byte for byte. Since issue 2363 a log that says which
   name a new tab or window got is carried to that tab or window instead of stopping here
   (`doc/claude/issues/2363-a-replay-goes-on-at-a-tab-or-window-whose-name-is-shifted.md`).
4. **After a line the replay passes, a line that names a window needs its proof.** Things
   1 and 2 let a replay go on where it stopped before. From the first passed line on, for
   that replay, the names of the tabs and windows here are no longer taken on trust:
   - a window's line is carried out only where it proves its place (thing 3). Else:
     `<the line as the log has it>: the line was not carried out. The replay has
     gone on at a line of a Waveforms window that could not be given again, so a tab or
     window can have another name here than in the session that wrote the log, and
     <reason>. Nothing was closed, drawn or changed by this line. Do this step yourself in
     the tab or window it was meant for, then give the lines after this one by hand.` The
     reason is `<place>, which showed <file> in the session that wrote the log, is not open
     here`, or `<place> shows <sheet> here, and showed <file> in the session that wrote the
     log`, or `<n> tabs or windows here show <file>, the sheet that <place> showed in the
     session that wrote the log`;
   - any other line that names a place (`xschem new_schematic switch <place>` with no
     sheet or with no word `sheet`, the short `xschem switch <place>`, `destroy <place>`,
     `detach <place>`, `switch_no_tcl_ctx <place>`) is carried out only where a window's
     line has proven that place, or where the line goes to the main window: `.drw` is the
     same window in every xschem, so a `switch` to it goes by its name as it always did (a
     close or a `detach` of that name needs its proof like any other). Else the
     same sentence with the reason `<place> shows <sheet> here, and nothing proves that it
     is the window the session had at that name: this line carries no proof of its window
     (it names no sheet with the word sheet: a close, a line of the place alone, or a line
     of a log written before sheets were named), and no line of the log before it has
     proven <place>` (`<place> is not open here, and ...` where it is not open);
   - a line that names no window and goes by the order of the places or of the visits
     (`xschem exit`, `xschem exit force`, `xschem destroy_all`, `xschem new_schematic
     destroy_all`, `xschem new_schematic switch previous`, `next_tab`, `prev_tab`) is
     carried out only where one schematic tab or window is open here. Else: `<line>: the
     line was not carried out. The replay has gone on at a line of a Waveforms window that
     could not be given again, so the tabs and windows can stand in another order here
     than in the session that wrote the log, and this line goes by that order with <n>
     schematic tabs or windows open here. Nothing was closed or changed by this line. Do
     this step yourself in the tab or window it was meant for, then give the lines after
     this one by hand.`
   The Command window comes in front with the stop, and the short line where the designer
   looks says `The replay stopped at a line that names a window; see the Command window`
   (`... a line that names no window ...` for the third kind). A proof is forgotten at a
   close or a `detach` of its place, at a window's line of its place that does not prove
   it, all proofs at a line that goes by the order, and all with the flag when a log is
   given at the door again. UP TO THE FIRST PASSED LINE EVERY LINE GOES BY ITS NAME, as
   before the item.

## The answered close is not built in this part

A close that was answered at its box so that the window or tab goes (thing 4 of the list
above) writes the line it wrote before, `xschem new_schematic destroy <place>` with no word
more, and that line asks its box wherever it is carried out: as a line of a replayed log
(after a passed line only where its place is proven, thing 4 of What it does now), typed in the Command window, from a script, from a
sourced file, from a procedure, at an idle moment. Answered there as in the session, the
replay ends as the session did; answered Cancel, the replay stops with nothing closed. A
word after the place changes nothing of that. A word on the line that lets the
window go without its question was built first and taken out again, because it is a loss of
work: the line names a place, the place can be another window in a fresh xschem, and then
the unsaved work of a window the session never closed goes with no question; and the word
typed by hand or run from a script closes over unsaved work with no box. A box is the safe
side. This is the `build` side of issue 2232's Open 3, which
that issue leaves to the user "until a line can name its window AND carry the answer". It
becomes a piece of its own later, built on a map of the names (Limits): the answer
honoured only as a direct line of a replayed file at the replay's own door, and only for
the window whose sheet the line names. `xschem exit force` and the lines of issue 2231 are
as they were.

## What a log written before does with the new code

- A marker's line `xschem graph_marker ...`: as before (carried out by the window in
  front; refused on a read-only sheet, where the replay stops).
- A Waveforms window's close written as `xschem new_schematic destroy .x1.drw`: by its
  name, as before the item. Where no window of that name is open here the replay stops at
  it (`closed no tab or window`); where that name is a schematic window here (the session
  opened a second window after the Waveforms window) that window is closed (its box is
  asked if it holds unsaved work) and the lines after it land in another sheet, with no
  word (row `P3`). A log written from this change on has no such line.
- A window's line without the word `sheet`: by its name as before; it stops where that
  name is not open or holds another sheet, with the sentence it had. After a passed line
  (a log written before does not pass a close, but it can hold a marker's line of a
  later hand) such a line of the main window `.drw` still goes by its name; of any other
  place it is refused, because it carries no proof of its window (thing 4).
- The bare destroy line over unsaved work: asks its box, as before.

## Limits

- **A replay at a window whose name is shifted: see issue 2363**
  (`doc/claude/issues/2363-a-replay-goes-on-at-a-tab-or-window-whose-name-is-shifted.md`).
  What it did: a schematic tab or window made while a Waveforms window held a place has
  another name in a fresh xschem; at its window's line the replay stopped and said so
  (thing 3). What it does now: in such a session the log says which name each new tab or
  window got (`xschem new_schematic made <name>`, right after the line of the door that
  made it); the replay keeps the session's name beside the name the tab or window gets
  here and carries the lines that name it there. A log written before, and a tab or window
  whose name the log does not say, stop as they did (rows `N2b`, `N8b`, `B3b`).
- **Before any passed line a line that names a place with no sheet goes by its name**, as
  before the item (a close, a line of the place alone, `xschem exit`). Where a Waveforms
  window had taken a place before that window was made, the line can act on another window
  than the session's: measured in a session of three windows after a Waveforms window, the
  third made by Ctrl-n pressed in the second, the second closed by the window manager's
  button while the third was in front (no window's line stands above `xschem new_schematic
  destroy .x2.drw`): given again, the THIRD window is closed (rows `P1`, `P2b`; row `P3`
  holds an older log's close by its name). Where the log says which name the window got
  (issue 2363) the close is carried to the window the session closed (row `P2`).
- **After a passed line a close of a window that no window's line has proven is refused**,
  though it may be the right window: a window made, worked in and closed at once (rows
  `R5a`, `R6`). Nothing is lost; the sentence says what to do. Where the log says which
  name the window got (issue 2363) the close is carried out (rows `R5c`, `R6b`).
- **Two windows that show the same sheet stop a window's line after a passed line** (two
  never-saved windows count as the same sheet), also where the one of the line's name is
  the session's (row `R3b`). Before any passed line the line goes by its name and proves
  nothing (row `R10`).
- **A tab's close by the door that writes `xschem exit`** is refused after a passed line
  while another schematic tab or window is open (the main window always is): a stop.
- **A tab made a window of its own (`detach`) and then closed, after a passed line**: the
  close is refused though the tab keeps its name, because a `detach` line forgets its
  place's proof. Nothing is lost; the sentence says what to do.
- **A key of the hand that runs `next_tab` or `prev_tab` while a replay waits at a box**:
  driven at the close's box (`UNSAVED data: want to exit?`) with a real Ctrl-Tab: the key
  does nothing and nothing is said, the box holds the grab. Only at a box that held no
  grab could such a key be taken for a line of the log; none was found.
- **The viewer's whole family.** Every other line a Waveforms window writes (strips,
  waveforms, zoom, pan, axes, tabs, undo, `xschem graph_axis_zoom`: the list `FAM` of the
  suite, rows `FW` and `FRO`) already went on where its window is not open, with no note;
  they are left as they are, no note is said for them, and they are no passed line.
- **An older log's close of a Waveforms window** (`xschem new_schematic destroy .x1.drw`)
  goes by its name, as before the item (What a log written before does).
- **File > `Quit Xschem` answered `No` with a second unsaved window** writes `xschem exit
  closewindow force`; a replay asks the quit's question at that line (issue 2169's rule).
  Measured, not changed: the quit line's questions are open in issues 2169 and 2297.
- **A window made under the pointer before the session's first line of work** (Ctrl-n as
  the very first thing of a session) gets a window's line in front of the line that makes
  it, and the replay stops at that line. Older (issue 2313's writer); a session whose
  first line is anything else is not touched by it. Not cured here.
- **A sheet never saved** (untitled) is taken for the line's sheet where the place shows
  a never-saved sheet, whatever its name; any other never-saved sheet open here counts as
  one more window that shows it.
- **Without a display** there are no windows: the passed lines and their notes are driven
  there (the note goes to the output, xschem ends at status 0); the rest needs a display,
  and a close line is not asked about there.

## Open (the user's to decide)

1. **A replay that goes on at a window whose name is shifted.** Not built: the replay
   stops there. The other way is a piece of its own: a map of the names (Limits).
   The other way is built as issue 2363, chosen within the batch that built it.
2. **An answered close given again without its question.** Not built (its heading above).
   The other way is a piece of its own: a line that names the window's sheet and carries
   the answer, honoured only at the replay's own door.
3. **The count of passed lines in the short line** (`The replay did not carry out 1
   request; see the Command window`). The other way: a passed line is noted in the Command
   window only.
4. **Two or more windows with the sheet, after a passed line**: the replay stops. The
   other way: the one of the line's name.
5. **The other lines of the viewer's family** go on with no note. The other way: a note
   for each.
6. **A close line whose place is not proven, after a passed line**: the replay stops. The
   other way: close the one window that shows the sheet the log named for that place.

## Tests

`tests/headless/test_a_replay_goes_on_where_its_session_went_on_2358.tcl`, registered in
both lists of `tests/run_regression.tcl`. Row `X1` runs on every arm (no display); the
other rows need a display and real keys. Rows `N` hold a window's line whose name is
shifted: the replay goes on where the log says which name the window got (issue 2363) and
stops as before where it does not (rows `N2b`, `N8b`); rows `P` the close line before any
passed line (by its name, row `P2b`; to the session's window where the log says its name,
row `P2`),
rows `R` the rule after a passed line (the proof, the lines that go by the order, the
forgetting), rows `C` the one line of a Waveforms window's close by five roads, rows `B`
that an answered close writes the line it wrote and asks its box wherever it is carried
out. Rows of other suites were turned, each with its
reason beside it: `VA`, `VD`, `VS`, `VB`, `VC` of
`tests/headless/test_window_line_at_change_of_front_2313.tcl` (the word `sheet` beside a
Waveforms window; `VC`, a stand-in: see its rows), `T5`,
`T6` of `tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl` and `V8`
of `tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl` (the word `sheet`),
`SZS8`, `SZS9` of `tests/headless/test_wave_snap.tcl` (the marker's one writer), `D2306-L6`,
`D2306-L7` of `tests/headless/test_wave_close_tab_asks_2306.tcl` (the close's one line after
the window's question; they read the session log, so they run with `--logdir` only),
`T2344-V1`, `T2344-V3` of `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl` (the
word `sheet`; display only). `tests/headless/test_snprintf_fmt_1608.tcl` links `src/util.c`
alone against its own stand-in functions: it gained one for `wave_viewer_was_open()`, which
`log_front_due()` now asks.
