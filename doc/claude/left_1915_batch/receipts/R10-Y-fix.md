# R10-Y: ASE-L and the netlist file: a netlist of one level says what it is, and `Run` names it (issue 2094); a Saves row of a device's current writes the save line the simulator takes (issue 2095)

Builder of item Y, tenth round. Read and planned on 2026-12-08 from 19:36 MST with no run
(COMMON.md, point 56); stopped; built on 2026-12-09 from 02:31 to 03:08 MST (of the
coordinator's 100 minutes; 60 seconds of them waiting on load). First cut: no second reader
yet. Copy `/home/analog/g10y`, a linked worktree at `70c93099c`, NOT committed. Cards
`netlist-of-the-current-level-then-run-fails-and-nothing-names-the-key` -> `say` (issue 2094)
and `saves-row-of-a-devices-current-with-save-ticked-writes-a-line-the-simulator-does-not-take`
-> `write` (issue 2095). Both issue numbers are used. Probes and logs:
`/home/analog/gbs15/R10/Y/` (`logs/` the suites, `reh/` the user's form, `ng/` the simulator
decks, `src0/` and `p1/xschem` the code before the change).

**Procs and C functions changed or added (full names):**

- `src/spice_netlist.c`, added: `netlist_one_level_note` (static). Changed:
  `global_spice_netlist` (one line: `if(!global) netlist_one_level_note(fd, lvs_ignore);`
  right after the `** sch_path:` line).
- `src/xschem.tcl`, added (a block of its own right BEFORE the comment `## Issue 1989: A DEVICE
  WHOSE NETLIST LINE ...`): `netlist_one_level_marker`, `netlist_one_level_comment`,
  `netlist_one_level_read`, `netlist_one_level_words_for`, `netlist_one_level_file_why`.
  Changed: nothing.
- `src/ase_window.tcl`, changed: `ase::ui::netlist_lacks_why` (its last line became: the
  one-level question first, then issue 1989's as before); in the repair pass also
  `ase::ui::run_finished` (one echo in its failure arm) and `ase::ui::do_run_existing` (one
  clause on its echo). Added in the repair pass: `ase::ui::one_level_why`.
- `src/ase.tcl`, added: `ase::output_card_spelling`. Changed: `ase::output_card_sources` (the
  card of a plain row and of an expression's read goes through `ase::output_card_spelling`).
- `src/startup_quiz_bank.tcl`: two questions, `netlist-one-level-says-it` (topic `Netlist of
  one level`, new) and `ase-save-device-current-spelling` (topic `ASE-L saves`, new; a false
  statement), before the block `This quiz`.
- `tests/run_regression.tcl`: `headless/test_one_level_netlist_says_it_2094` and
  `headless/test_ase_save_device_current_2095` in `hcases` AND `dcases`, before
  `headless/test_no_untitled_litter`.
- `doc/claude/TEST_LESSONS.md` (repair pass): one bullet at the end of section 4 (a suite
  loads its scratch sheets with the plain `xschem load`).
- `tests/headless/test_ase_outputs_eval.tcl`: row OE5's expectation and name (an old state
  with the row `-i(@m1[id])`: its deck's line is now `.save @m1[id]`; the row pinned the line
  the simulator ignores, `.save -i(@m1[id])`).
- New files: `tests/headless/test_one_level_netlist_says_it_2094.tcl`,
  `tests/headless/test_ase_save_device_current_2095.tcl`,
  `doc/claude/issues/2094-a-netlist-of-one-level-says-what-it-is-and-run-names-it.md`,
  `doc/claude/issues/2095-a-saves-row-of-a-devices-current-writes-the-save-line-the-simulator-takes.md`,
  this receipt.

## What is built

### Issue 2094: a netlist of one level says what it is, and `Run` names it

**What the user saw, and why.** In an ASE-L session with no run directory of its own, the key
for a netlist of the current level (Shift-N in the schematic window at the top) writes the
sheet on screen alone into the session's own netlist file; Simulation > `Run` then ends in a
red `Error` with the simulator's `unknown subckt` line, and nothing names the key. Measured
again on the code before this change, in the user's form at 1920x1080
(`reh/logs/y1_today_none.txt`): after `Netlist and Run` (`Status: Ready` on green, 13 s) the netlist is 14601 bytes, 278
lines, 8 `.subckt` lines; after Shift-N it is 406 bytes, 12 lines, no `.subckt` line, and the
session window shows what it showed; `Run` ends after 1.7 s in `Status: Error` on red, with
NO line over the status bar, nothing of ASE-L's in the Simulation Log, the schematic window's
status line reading the pointer's place, and in the Command window
`ase: the simulator's first error line: Error: unknown subckt: x1 start clk en_n vbg vcc vss bandgap`.
The card's `Today` holds. (The whole netlist is 14601 bytes on the code before and after: in
the same scratch path length, the same bytes; see also the byte comparison below.)
Cause: the `N` arm of `callback()` and `xschem netlist -nohier` call
`global_spice_netlist(0, 1)`, which writes `<netlist folder>/<cell>.spice`, the whole
netlist's own name and folder; `ase::run_existing` simulates `ase::run_netlist_file`, which
for a state with no run directory is that file (`ase::rundir` answers the netlist folder).
The file did not say what it was.

**What changed.**

1. *The file says it* (`netlist_one_level_note()`, called by `global_spice_netlist()` when
   `global` is 0): ONE comment line, the file's second line, under the `** sch_path:` title
   line: `* NETLIST OF ONE LEVEL: the netlist of this sheet alone, the blocks placed on it are
   not expanded here` (the repair pass's words: what the file IS, with no claim that a
   definition is missing; the first cut said `the blocks on this sheet are not in this
   file`). Written only when the sheet holds a block that the whole netlist would expand and
   this one does not; the test is the whole netlist's own (an
   instance `skip_instance()` does not skip, of a symbol of type `subcircuit` that is not
   `spice_primitive`, of a library `check_lib(1, ...)` lets through). The words are the Tcl
   proc `netlist_one_level_comment`'s (the writer and the reader share them); no brace, no
   quote, shorter than the width at which `src/break.awk` breaks a line. With no such Tcl
   proc (a share directory older than the binary) no line is written. SPICE only.
2. *The door reads it* (`netlist_one_level_file_why`, asked first by
   `ase::ui::netlist_lacks_why`): the file's second line is compared with the writer's line,
   whole, whatever the case. Everything else is the machinery issues 1989, 1970 and 2011 built
   for a notice about the netlist file, untouched: `ase::ui::do_run_existing` says the
   sentence in the Command window, `ase::ui::nocards_show` puts it over the status bar at
   every change of the status and keeps it for `ase::ui::log_notice` (the Simulation Log, at
   the run's start and end), `ase::ui::nocards_again` says it at a session window's opening,
   `ase::ui::lacks_field_again` says the short form on the schematic window's status line at
   the end of a run.
3. *Said only beside a run that FAILED, one sentence per door* (the repair pass:
   `ase::ui::one_level_why`). The sentence is answered when the file is of one level, no run
   of the session is under way (`ase::ui::run_busy`) and the run whose result is in view
   failed (`ase::run_failed`); then it stands alone, in the long and the short form, also
   when the file holds issue 1989's comments. In every other state issue 1989's question is
   asked as before (a run of such a file that ends well may have gone on without a device).
   So: at the START of a `Run` nothing of mine (the first cut said it there, before the
   outcome was known, and over a run that ended well); at its failed END the line goes up
   with the red `Error` (`ase::ui::set_status` asks `ase::ui::nocards_show`), the Simulation
   Log gets it as its last lines (`ase::ui::log_notice`), the schematic window's status line
   the short form (`ase::ui::lacks_field_again`), and the Command window one line right
   after `ase: simulation failed ...` (the new echo in the failure arm of
   `ase::ui::run_finished`, form `onelevel`; `ase::ui::do_run_existing` leaves this sentence
   out of its echo at the start). The forms `campaign`, `results` and the export's have no
   words of this kind and ask issue 1989's reader as before.
4. *The short form starts `The netlist lacks `*, as issue 1989's short forms do, so that the
   rule of `netlist_unworked_end()` (a netlist asked from that window that lacks nothing takes
   a status line that starts so down) takes it down too, with no change in `src/token.c`.

**The sentences, as the product prints them after the last pass** (copied from the
as-typed run `reh/logs/typed3_Y1.txt`; the cure as a condition and the key as Help > `Keys`
names it: `## Last pass`, S2):
- over the status bar, in the Simulation Log and in the Command window:
  `The netlist tb_bandgap.spice is of one sheet alone: the key that Help > Keys lists as Top level only netlist (shift 'N'), or the command xschem netlist -nohier, wrote it, and the blocks on that sheet are not expanded in it. If the simulator stopped at a block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it.`
- on the schematic window's status line at the end of the failed run:
  `The netlist lacks the expansion of its blocks (it is of one sheet alone): if a block is not defined, ASE-L's Simulation > Netlist and Run writes the whole netlist`
(The first cut's words, which the logs of its own runs below hold, were `... a netlist of the
current level (Shift-N) wrote it, and the blocks on that sheet are not in it ...` and `The
netlist lacks its blocks: it is of one sheet alone. ...`.)

**"Today" of the card against the product.** The card's `Today` is right (measured above).
Of the doors the card's `Chosen` names, only `Run` uses the netlist file as it stands; nothing
was built at the others (COMMON.md, point 24). Measured in the user's form after Shift-N, on
the repaired code (`reh/sc/y3.tcl`, `reh/logs/y3_doors.txt`; the code of these doors is not
changed):
- *The run key* (Ctrl-Alt-Shift-R in the schematic window, which is `Netlist and Run`): the
  whole netlist is written again (8 `.subckt` lines, no comment), `Status: Ready` on green
  after 10 s, no line.
- *Export for Optimizer*: it writes a whole netlist of its own into a folder of its own
  (`ase::optexport_compose`); the exported deck holds 8 `.subckt` lines and no comment. The
  session's netlist file stays as the key left it, and nothing is said at the export (it
  changes no status); the session's next `Run` says the sentence.
- *A campaign*: `Run Campaign` cannot be pressed in a session with no run directory of its
  own (the form's note: `this bench names no run directory, so a campaign would build its
  shards in the directory every other cell shares: set one in Setup > Run Directory…`), and
  with a run directory of its own the key does not write the session's netlist. So a
  campaign, and `Re-run Point` with it, do not meet the case; when they run they write the
  whole netlist first (`ase::ui::camp_netlist_text` calls `ase::netlist`; read, not driven).
The Campaign form's note, the Campaign Results line and the export's last line get no words.

**In the user's form, the FIRST CUT** (their start line on a scratch workarea with a copy of
their settings, `ngspice_state1`; `reh/y1.sh`, `reh/sc/y1.tcl`; the simulator is the copy
`/home/analog/gbs15/R9/simbin/ngspice`, 2 threads asked in the throwaway HOME's `.spiceinit`).
What the repair pass changed in these pictures: the words; the line is no longer up while
the run goes on, it comes with the red `Error`; the Simulation Log holds the sentence once,
as its last lines; the Command window's line comes after the simulator's failure. The last
state is in the cards' as-typed runs (`## Repair pass`, `## Cards`).
- *No run directory of its own, 1920x1080* (`reh/logs/y1_after_none.txt`). `Netlist and Run`:
  `Status: Ready` on green after 15 s, `VBG 1.178`, the netlist 278 lines with 8 `.subckt`
  lines and no such comment. Shift-N in the schematic window: the same file is 13 lines, no
  `.subckt` line, its second line the comment; the session window shows what it showed (no
  line; nothing is said at the key). `Run`: `Status: Running`, with the line over the status
  bar from the start (46 ms after the entry), then after 1.8 s `Status: Error` on red; the
  line over the status bar in view, two lines high, wrapped; the Simulation Log, in front,
  holds ASE-L's head line and the sentence as its first lines and again as its last; the
  Command window holds the sentence once, before the simulator's
  `Error: unknown subckt: x1 start clk en_n vbg vcc vss bandgap`; the schematic window's
  status line reads the short form. The cure, `Netlist and Run`: green `Ready` after 13 s,
  `VBG 1.178`, no line, the netlist whole again (the same size as before the key). The key
  again, then a change of the session window's status: the line is up. `Run` again: as the
  first. Netlist > `Recreate`: the line goes, the netlist is whole; `Run`: green `Ready`.
- *The same at 1366x768* (`reh/logs/y1_after_none_1366.txt`): every step as above. After the
  `Run` the Simulation Log window stands over the session window's status bar (the line is
  there, under it: `covered-by(.ase4.logwin.t)`), and the sentence is in view as the log's
  last lines; that is the case issue 1970 put the notice into the log for. Nothing of mine
  moves a window.
- *A run directory of its own, 1920x1080* (`reh/logs/y1_after_own.txt`): after the key the
  session's netlist in its run directory is as `Netlist and Run` left it (8 `.subckt` lines,
  no comment, the same time); the key's file is in the netlist folder and holds the comment;
  `Run` ends `Status: Ready` on green with `VBG 1.178`, no line. As before.
- The simulator ran with 2 threads (`ps -o nlwp=` read during a run).

**The simulator takes the line**: every `Run` above is a run of ngspice on a deck that holds
it (it fails for the block, as before, not for the comment); row Y2094-W5 runs a netlist of
one level whose block is defined beside it to the green `Ready`.

**The cure followed, right after the failure** (COMMON.md, points 9 and 37): Simulation >
`Netlist and Run` in the same window: the whole netlist is written (the comment gone), the run
ends `Status: Ready` on green with `VBG 1.178`, the line is gone. Also Simulation > Netlist >
`Recreate` and then `Run`: the line goes at `Recreate` (the red `Error` of the failed run
stays until the next run, the standing rule), `Run` ends on green.

### Issue 2095: a Saves row of a device's current writes the save line the simulator takes

**What the user saw, and why.** A Saves row typed as the results name a device's current,
`i(@m1[id])`, with its Save ticked made ASE-L write `.save i(@m1[id])`. The simulator does not
take that line. Measured with both simulators this tree supports, the user's build
(`ngspice-54`: the copy `/home/analog/gbs15/R9/simbin/ngspice`, byte for byte the user's
link's target at the time of the ninth round) and the stock one of this machine
(`/usr/bin/ngspice`, `ngspice-45.2`), on a bench of one transistor
(`/home/analog/gbs15/R10/Y/ng/run.sh`, tables `ng/ver54/table.txt` and `ng/stock/table.txt`;
the two builds give the same vectors for every deck):

| save lines | the results hold |
|---|---|
| `.save i(@m1[id])` | nothing (`Error: no data saved for Transient analysis; analysis not run`) |
| `.save v(d)`, `.save i(@m1[id])` | `v(d)` |
| `.save all`, `.save i(@m1[id])` | `v(d) v(g) i(vdd) i(vg)`: no current of the device |
| `.save all`, `.save -i(@m1[id])` | the same |
| `.save @m1[id]` | `i(@m1[id])` |
| `.save v(d)`, `.save @m1[id]` | `i(@m1[id]) v(d)` |
| `.save all`, `.save @m1[id]` | `i(@m1[id]) v(d) v(g) i(vdd) i(vg)` |
| `.save v(@m1[vgs])`, alone or beside `.save all` | `v(@m1[vgs])` (this wrapper IS taken) |

ASE-L puts `.save all` above a save of the Outputs pane (`ase::saves_all_forced`), so through
a session the third row is what happened: a ticked Save that saved nothing, in silence.
Cause: `ase::output_card_sources` wrote a plain row's signal as its card word for word.

**What changed.** `ase::output_card_spelling` (new): a signal `i(@<device>[<parameter>])`, the
wrapper in either case, with or without one leading `-`, gives the card
`@<device>[<parameter>]`; everything else is the card it was. `ase::output_card_sources` asks
it for a plain row's card and for an expression's read. The row's text is not rewritten.

**The simulator, on what ASE-L now writes:**
- *Device kinds, a device inside a block, a multiplier* (`ng/t_l.cir`, both builds): a
  transistor in a block with `m=4` (`.save @m.x1.m1[id]`), one at the top, a resistor
  (`@r1[i]`), a diode (`@d1[id]`), a bipolar transistor (`@q1[ic]`), each on a save line of
  its own beside `.save all`. The results hold `i(@m.x1.m1[id]) i(@m2[id]) i(@r1[i])
  i(@d1[id]) i(@q1[ic])`. At 6 ns: 129.6 uA in the block's transistor, 4 times the single
  one's 32.4 uA; 1.14146 mA in the resistor and in the diode in series with it; 1.02513 mA
  in the bipolar transistor; the five add up to the supply's 2.32859 mA (`i(vdd)` reads
  -2.32859 mA). The same deck with the wrapper on every save line (`ng/t_m.cir`): none of the
  five in the results, on both builds.
- *Through ASE-L's own launch* (row Y2095-R1; `ngspice` on PATH, which here is the user's
  link `~/.local/bin/ngspice`): the deck on the disk holds `.save @m1[id]`, the run does not
  fail, the results hold `i(@m1[id])` beside `v(d)`. On the code before: the deck holds
  `.save i(@m1[id])` and the results hold no such current. The same row once more with the
  STOCK build first on PATH (`/home/analog/gbs15/R10/Y/stockbin/ngspice`, which notes each
  start and runs `/usr/bin/ngspice`, `ngspice-45.2`): the launch
  `/usr/bin/ngspice -b <run directory>/tb_ase.spice` is in `logs/stock_calls.txt`, and the
  suite passes all its rows, R1 among them with no `skip:`
  (`logs/stock_nogui_test_ase_save_device_current_2095.txt`).
- *In the user's form, a sky130 device inside the bench's block* (`reh/y2.sh`,
  `reh/sc/y2.tcl`): the bench `tb_bandgap`, the row
  `i(@m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id])` (a transistor three blocks down; the name
  the operating point's results give it) added to the state's outputs with its Save ticked
  (through the state, not typed in `Add…`: the card Look Y2 types it), then `Netlist and
  Run`, one run each. Code before (`reh/logs/y2_today.txt`): the deck holds
  `.save i(@m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id])`, `Status: Ready` on green, and the
  results of the transient hold 410 vectors and NOT that current (the operating point holds
  it before and after: ASE-L's own operating-point cards ask for every device there). Now
  (`reh/logs/y2_after.txt`): the deck holds
  `.save @m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id]`, `Status: Ready` on green, and the
  transient's results hold 411 vectors, among them
  `i(@m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id])`.

## Rows, and how each was seen red

(THE FIRST CUT's rows and reds. The repair pass changed rows F8, F9, F10, W1, W3 and W5 and
added F11, W6 and W7 and Y2095-R2; the suite now holds 11 rows without a display and 18 with
one, the other suite 7: see `## Repair pass` for those rows and how they were seen red.)

The code before the change is kept: `/home/analog/gbs15/R10/Y/p1/xschem` (the binary of the
copy at `70c93099c`, byte for byte `/home/analog/gopw/src/xschem`) and
`/home/analog/gbs15/R10/Y/src0/` (the whole `src/` of the copy as it was built, taken before
any change: that binary beside the unrepaired Tcl). Every red was taken with the suites of
this copy run against it, the exact spelling:
`env -u DISPLAY AUDIT_DISPLAY=private XSCHEM=/home/analog/gbs15/R10/Y/src0/xschem XSCHEM_SHAREDIR=/home/analog/gbs15/R10/Y/src0 tests/headless/run_suites.sh [--nogui] <suite>`
(`/home/analog/gbs15/R10/Y/rs.sh` with `BEFORE=1`; logs `logs/red_*.txt`, `logs/red2_*.txt`).
So the C rows and the Tcl rows are both red on the code before the change; no row needs the
C change without the Tcl one.

`test_one_level_netlist_says_it_2094` (10 rows without a display, 15 with one):
- RED before (both arms): Y2094-F1 (the command: no such second line: `{1 {0 0 0 1}}`), F2 (the
  key: the same), F7 (the reader: `invalid command name "netlist_one_level_file_why"`), F8
  (the session's question of its file: nothing said), F9 (issue 1989's sentence in place of
  this one).
- RED before (display): Y2094-W1 (the card: `{Status: Error} red`, no line, said 0 times, not
  in the log: the card's `Today`), W3 (a second session window: no line), W4 (red only in the
  file the key wrote, which had no line; the session with a run directory of its own was
  green before and after), W5 (no notice).
- GREEN before and after: F3 (the whole netlist), F4 (a sheet with no block), F5 (a block not
  netlisted, a primitive), F6 (Spectre, Verilog, VHDL, tEDAx), F10 (a netlist of one level
  written before the change says nothing), W2 (the cure).
`test_ase_save_device_current_2095` (6 rows on both arms; R1 needs `ngspice` on PATH and
prints a `skip:` without one):
- RED before: Y2095-S1 (`invalid command name "ase::output_card_spelling"`), S2 and S3 (the
  card and the deck's line were `i(@m1[id])`), S5 (two cards for one current), R1 (the deck
  held `.save i(@m1[id])` and the results no such current).
- GREEN before and after: S4 (the spellings that stay).

## Join with X

(As it stands after the repair pass; the second reader's section 3
(`/home/analog/gbs15/driver/verify10_Y.md`) checked it against X's commit `e4fd49a37` and ran
X's binary on its sheets.)

- **No function or proc is touched by both.** `src/spice_netlist.c`: X `spice_block_netlist`
  (one call, `netlist_unworked_block`); Y `global_spice_netlist` (one line after the
  `** sch_path:` line) and the new static `netlist_one_level_note`. `src/xschem.tcl`: X
  `netlist_unworked_comment`, `netlist_unworked_read`, `netlist_unworked_file_why` and new
  procs inside issue 1989's block; Y five procs of its own BEFORE that block's head comment
  (`netlist_one_level_marker`, `netlist_one_level_comment`, `netlist_one_level_read`,
  `netlist_one_level_words_for`, `netlist_one_level_file_why`). `src/ase_window.tcl`: Y alone
  (`ase::ui::netlist_lacks_why`, the new `ase::ui::one_level_why`, one echo in the failure arm
  of `ase::ui::run_finished`, one clause in `ase::ui::do_run_existing`). `src/ase.tcl`: Y
  alone (`ase::output_card_sources`, the new `ase::output_card_spelling`). `src/token.c`,
  `src/xschem.h`, `src/spectre_netlist.c`: X alone.
- **X writes nothing at the head of the file.** Its comments stand where a block's definition
  or a device's line would be; mine is the file's SECOND line and the reader looks nowhere
  else. A netlist of one level never reaches `spice_block_netlist`, so it can hold X's device
  and value comments and not its block comment. The two markers differ (`NOT IN THIS
  NETLIST`, `NETLIST OF ONE LEVEL`): `netlist_unworked_read` skips my line. I make no entry
  in X's list and no kind of its own, and my comment is not written through
  `netlist_unworked_more` or `netlist_unworked_note`: it counts nothing in
  `netlist_unworked_n`.
- **`tests/run_regression.tcl`: keep both**, the litter suite last. Both items add their
  suites at the same two places, before `"headless/test_no_untitled_litter"]` (the reader's
  `git apply --check` of my diff on X's tree: every other file applies). The quiz bank's
  hunks are apart (mine before the block `This quiz`).
- **One sentence per door (D3, as built, with the repair pass's rule).** At the netlist's own
  doors (the key, the menu's Netlist, `Netlist and Run`, a campaign) X's sentence alone; I say
  nothing there. For a file that is of one level: beside a run that FAILED my sentence alone,
  long and short form (`ase::ui::one_level_why`); in every other state `ase::ui::netlist_lacks_why`
  asks `::netlist_unworked_file_why $nlf $form` exactly as before, so X's sentence is said as
  for any file (a run of a one-level file that ends well may have gone on without a device).
  The Campaign form's note, the Campaign Results line and the export: X's, as before. THE JOIN
  KEEPS the tail of `ase::ui::netlist_lacks_why` as written: `one_level_why` first, then X's
  question with whatever forms X has.
- **`netlist_unworked_end()`** (`src/token.c`; X's and issue 2011's) is not changed by me. My
  short form starts `The netlist lacks ` on purpose, so that rule takes it down too.
- **Issue 1989's rule is the ground of R3, and it is X's and 1989's**: a notice about the
  netlist file is asked again only at a change of that session window's status
  (`ase::ui::nocards_show`), so a sentence stays up after another window, or the editor's own
  Netlist, has made the file whole. My sentence joins that rule and does not change it (issue
  2094, Limits and Open 5).
- **`ase::ui::log_notice`** (issues 1970's; X does not touch it): three lines of mine in its
  `end` arm (the last pass, S1). THE JOIN KEEPS them after the loop that adds the new lines.
- **JOIN ROWS to add in the merged tree** (none exists; no merged tree was built):
  - J1. A sheet with a block AND a device X cannot work out, `xschem netlist -nohier`: line 2
    is my comment, X's comment below it at the device's place; `netlist_unworked_read` of
    that file answers X's entry and not my line; `ase::ui::netlist_lacks_why` answers my
    sentence alone, long and brief, beside a run that failed, and X's sentence beside a run
    that did not fail (the row needs a stand-in for `ase::run_failed`, as row Y2094-F9 has
    it: `t_failed`); `campaign` and `results` answer X's in both.
  - J2. The whole netlist of the same sheet: no line of mine; X's sentence.
  - J3. At the key the sentence said is X's and nothing of mine. At the next `Run` of that
    file, in this order: at its START X's sentence (the Command window; the line over the
    bar while the run goes on; the first block of the Simulation Log). At its FAILED END,
    after `ase: simulation failed ...`, my sentence ALONE at every place: over the bar, in
    the Command window once, on the schematic window's status line in its short form, and
    in the block at the END of the Simulation Log (ONE sentence there: `ase::ui::log_notice`
    says what stands over the bar when my sentence is among it, and does not say again what
    the run was started with; before the last pass that block held X's sentence and mine).
    So the log of such a run holds ASE-L's head line twice, X's sentence once (its first
    lines) and mine once (its last). Row Y2094-W7 reads all of it but the line over the bar
    WHILE the run goes on: that needs a stand-in simulator that takes seconds (the suite's
    ends at once; the second reader measured it with a slow one,
    `/home/analog/gbs15/R10/Yv/p/adv2.tcl`, T1a and T1b).
  - J4. A sheet whose block's format X cannot take (issue 2091), one level: my comment and no
    block comment of X's.
  - J5. The schematic window's status line: my short form at the end of the failed `Run` goes
    down at the next netlist from that window; X's count comes up when the whole netlist
    still lacks something.
  Of my suite, the rows that would catch a wrong join today: Y2094-F1 and F2 (my line is the
  second line), F3 (the whole netlist holds no line of mine), F9 (a file with my line and
  issue 1989's comment: mine alone beside a failed run, issue 1989's beside one that did not
  fail, the `campaign` form names the device), F11 (a real simulator), W1 and W6 (said ONCE
  in the Command window at the failed `Run`).
- Other committed items that edit the same files (A `8fe0da022`, E, J, B, C, F): my procs
  are the ones listed at the top. Item A owns the first lines of the netlist's doors (the
  `netlist` arm of `xschem()` and the `N` arm of `callback()`): I changed neither. Item S
  hands a row `@device[parameter]` to the viewer as `i(@device[parameter])`: the other
  direction of the same pair; `ase::output_card_spelling` touches only the save card.

## Decisions that are the user's

(As they stand after the repair pass. Rulings of the driver, delegated by the user, are
marked; they go to a review card.)

1. **Such a `Run` is STARTED and the line is said beside its failure** (the option as
   written; the card's own open question, no note). KEPT by the ruling R4 (delegated): a
   refusal would stop a bench that both simulators run (a sheet that defines its block
   itself: row Y2094-F11). The other way: a `Run` of a file that says it is of one level
   starts nothing. (Issue 2094, Open 1; confirm card R4a.)
2. **The line is written only when the sheet holds a block.** The card says "a netlist of
   one level gets one comment line"; a sheet with no block (or whose blocks are not
   netlisted, or are primitives) gives a netlist of one level that is the whole netlist,
   byte for byte. KEPT by the ruling R4 (delegated). The other way: every netlist of one
   level gets the line. (Issue 2094, Open 2; confirm card R4b.)
3. **The sentence is said only beside a run that FAILED** (ruling R1; the first cut said it
   at every `Run` of such a file and at every change of the status, also over a green
   `Ready`). Beside a run that ends well nothing is said. (Confirm card R1.)
4. **One sentence when the file is of one level AND lacks a device** (issue 1989's comment):
   beside the failed run mine alone at every place, the Simulation Log's end block among
   them (the last pass, S1); issue 1989's at the start of that run, as for any earlier
   netlist, and again when the whole netlist is written and still lacks it. The other way:
   both at the failed end, issue 1989's first.
5. **SPICE only.** No door of ASE-L runs a netlist of another format. The other way: the same
   comment in Spectre, Verilog and VHDL netlists of one level (tEDAx has no comments).
6. **Nothing is said at the key** (the card's option `key` was not chosen).
7. **The key is named as Help > `Keys` names it** (ruling S2 of the last pass, after R5):
   `the key that Help > Keys lists as Top level only netlist (shift 'N')`, the words and the
   key read from that table's own line (`netlist_one_level_key`), beside the command. The
   key is the editor's own arm of `callback()`, no row of the key table (`src/actions.csv`)
   and in no menu, so Help's table is where a designer can look it up. The other ways: no
   key named (the repair pass), or `(Shift-N)` written into the sentence (the first cut).
8. **The short form goes to the schematic window's status line at the end of the failed
   run** (issue 2011's rule, which this notice joins with no code of its own).
9. **Issue 2095: every current of a device, not `id` alone** (`i(@r1[i])`, `i(@q1[ic])`): the
   same wrapper, the same refusal by the simulator (measured). The other way: `[id]` alone.
10. **Issue 2095: a negated row `-i(@m1[id])` saves the current without the sign** (the
    simulator takes no sign there: measured, `ng/t_k.cir`). The other way: the Saves tab's
    door refuses such a row.
11. **Issue 2095: `v(@m1[vgs])` is left as it is**: the simulator takes that line (measured on
    both builds).
12. **Issue 2095: a device under an instance of a bus is NOT said by the product** (ruling
    R2, its stop rule): a Limits line with the two cures that were run, and a defect card.
    The other way: one sentence where the save lines are made and in the row's cell.

## Cards

(As rewritten in the repair pass, ruling R8.) Steps as the user types them: their start line,
menus by their labels, the one key (Shift-N in the schematic window: the key for a netlist
of the current level in the stock key set and in the user's). EVERY CARD WORKS IN A SCRATCH
WORKAREA made anew, with a netlist folder of its own: nothing is written into the tree, into
`~/.xschem/simulations` or into the recent list; xschem remembers the window's place
(`~/.xschem/geometry`), as after any start. Each card carries its own start lines and ends
with its step to leave.

EVERY CARD WITH STEPS WAS RUN AS TYPED, off screen, at 1366x768 with the user's key set: the
card's terminal lines, verbatim, by a shell in a throwaway HOME (a copy of the user's
settings), xschem through the tree's `gated_xschem.sh` on a private display, nothing added
to the start line (`/home/analog/gbs15/R10/Y/reh/typed.sh`, item J's launcher with my
paths; the lines in `reh/typed/lines_y.txt`, `lines_y2.txt`, `lines_r4b.txt`; the steps
pressed by the scripts of `reh/sc/`, sourced from the HOME's `~/.xschem/colors`). In those
runs the key is sent to the schematic window after the keyboard is put on it (no click on
the sheet is made), and a card's later terminal lines are run by a shell at their step. Logs
of the last pass's state: `reh/logs/typed3_Y1.txt` (Look Y1 and Confirm R4a, with the last
words of the sentence), `typed3_R2bus.txt` (Defect R2's terminal lines, the deck as the card
prints it); of the repair pass's build: `reh/logs/typed2_Y1.txt`, `typed2_Y1b.txt`
and `typed2_R4b.txt` (Confirm R4b), `typed2_R1.txt` (Confirm R1), `typed2_R3.txt` (Defect
R3), `typed2_R2.txt` (Defect R2); of the first cut's build, whose code these cards' doors
still run: `typed_Y2.txt` (Look Y2), `typed_O1.txt`, `typed_O3.txt`. What a card says is seen
is what its log holds. Each log ends with what the run left: no recent list before or
after, `~/.xschem/geometry` the only file of the settings newer than the start,
`~/.xschem/simulations` NOT made, the copy's `sky130A` byte for byte the tree's, `git status`
of the tree's `sky130A` empty, no autosave file and no `untitled` file in the tree.

### Look Y1 (issue 2094): after Shift-N, the failed `Run` says that the netlist is of one sheet alone, with the cure

What it does now: a netlist of one level says what it is in its file, and when `Run` of that
file fails ASE-L says one sentence with the cure where the red `Error` is: over the status
bar, as the last lines of the Simulation Log, and in the Command window after the
simulator's failure. Before: the red `Error` with the simulator's line, and nothing named
the cause.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`: after about a quarter of a minute `Status: Ready` on green,
   `VBG` reads `1.178`.
4. Click an empty place of the schematic window and press Shift-N. Nothing is said (as
   before); the session window shows what it showed.
5. In the session window, Simulation > `Run`: within a few seconds `Status: Error` on red, and
   over the status bar:
   `The netlist tb_bandgap.spice is of one sheet alone: the key that Help > Keys lists as Top level only netlist (shift 'N'), or the command xschem netlist -nohier, wrote it, and the blocks on that sheet are not expanded in it. If the simulator stopped at a block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it.`
   The Simulation Log, in front, ends with `--- ASE-L about this run (not simulator output;
   not in the log file) ---` and the same sentence, once (on a small screen the log stands
   over the session window's status bar: read it there). The Command window's last lines
   are `ase: the simulator's first error line: Error: unknown subckt: x1 start clk en_n vbg vcc vss bandgap`,
   `ase: simulation failed (exit 1); log: ...` and the sentence.
6. Simulation > `Netlist and Run`: `Status: Ready` on green, `VBG 1.178`, the line is gone.
7. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`
   (older: defect O3); in the second terminal `rm -r ~/r10try_wa`.

### Confirm R4a (issue 2094; a ruling of the driver, delegated): such a `Run` is started, not refused

The choice: the `Run` of a netlist of one level is STARTED and the sentence is said beside
its failure. A refusal would also stop a bench that both simulators run (a sheet that brings
its block's netlist in itself: Confirm R1). The other way: `Run` starts nothing.
Steps (run as typed with Look Y1: the same seven steps):
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`: `Status: Ready` on green.
4. Click an empty place of the schematic window and press Shift-N.
5. In the session window, Simulation > `Run`: THE CHOICE: the run is started (`Status: Running`
   shows for a moment), ends in `Status: Error` on red as before, and the sentence of Look Y1
   stands over the status bar and in the Simulation Log.
6. Simulation > `Netlist and Run`: `Status: Ready` on green, the line is gone.
7. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`
   (older: defect O3); in the second terminal `rm -r ~/r10try_wa`.

### Confirm R4b (issue 2094; a ruling of the driver, delegated): the comment line only when the sheet holds a block

The choice: the comment line is written into a netlist of one level only when the sheet holds
a block; a netlist of one level of a sheet with no block is the whole netlist, byte for byte.
The other way: every netlist of one level gets the line (issue 2094, Open 2).
Part A (a sheet with a block), steps:
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
   Then Tools > `Launch ASE-L`; in the session window Session > `Load State`, click
   `ngspice_state1`, `OK`.
2. Simulation > `Netlist and Run`; then click an empty place of the schematic window and press
   Shift-N: the session window shows `Status: Ready` on green and no line.
3. In the second terminal: `head -2 ~/r10try_wa/sim/tb_bandgap.spice`: the second line reads
   `* NETLIST OF ONE LEVEL: the netlist of this sheet alone, the blocks placed on it are not expanded here`.
4. Simulation > `Netlist and Run`; then `head -2 ~/r10try_wa/sim/tb_bandgap.spice` in the
   second terminal: the second line reads `**.subckt tb_bandgap` (no such comment).
5. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`
   (older: defect O3); in the second terminal `rm -r ~/r10try_wa`.
Part B (a sheet with no block: the bench `test_diode`, xschem alone), steps:
1. In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_diode/schematic/test_diode.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Click an empty place of the schematic window and press Shift-N. In the second terminal:
   `cp ~/r10try_wa/sim/test_diode.spice ~/r10try_wa/sim/one.spice && head -2 ~/r10try_wa/sim/one.spice`:
   the second line is no comment of this kind.
3. Press `Netlist` in the menu bar of the schematic window (the whole netlist). In the second
   terminal: `cmp ~/r10try_wa/sim/test_diode.spice ~/r10try_wa/sim/one.spice && echo same`
   prints `same`.
4. To leave: File > `Quit Xschem`; in the second terminal `rm -r ~/r10try_wa`.

### Confirm R1 (issue 2094; ruling R1): over a run that ends well nothing is said

The choice: the sentence is said only beside a run that FAILED. A netlist of one level that
brings its blocks in itself runs, and its `Run` says nothing (the first cut said the
sentence over its green `Ready`). The file still says what it is. The other way: the
sentence at every `Run` of such a file.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`: `Status: Ready` on green. In the second terminal:
   `cd ~/r10try_wa/sim && sed -n '/^\.subckt /,/^\.ends/p' tb_bandgap.spice > blocks.inc && grep -c '^\.subckt' blocks.inc`
   prints `8` (the blocks' definitions, kept in a file).
4. Click an empty place of the schematic window and press Shift-N. In the second terminal:
   `cd ~/r10try_wa/sim && sed -i '2a .include blocks.inc' tb_bandgap.spice && head -3 tb_bandgap.spice`
   prints the title line, the comment `* NETLIST OF ONE LEVEL: ...` and `.include blocks.inc`
   (the file of one level now brings its blocks in itself).
5. In the session window, Simulation > `Run`: after about ten seconds `Status: Ready` on green,
   `VBG` reads `1.178`. No line over the status bar, no line of ASE-L's in the Simulation
   Log, no sentence in the Command window.
6. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`
   (older: defect O3); in the second terminal `rm -r ~/r10try_wa`.

### Look Y2 (issue 2095): a Saves row typed `i(@device[id])` with its Save ticked brings the current into the results

What it does now: ASE-L writes `.save @device[id]` for such a row, the line the simulator
takes, and the transient's results hold the current under the row's own name; the Waveforms
window shows its strip. Before (the second reader's as-typed run on the code before,
`/home/analog/gbs15/R10/Yv/reh/logs/rdY2b.txt`): the line written was `.save i(@device[id])`,
the run ended on the green `Ready`, the transient's results held no such current, the
Waveforms window had no strip for the row, and the Command window said
`ase: cannot auto-plot 'i(@m...[id])': unknown token ...; 'i(@m...[id])' is not in the results of this run though the row's Save is ticked: check the name against the design`
(a line with the wrong cure: the name was right).
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. In the Outputs part of the session window, the tab `Saves`: right-click in the list,
   `Add…`. Type `i(@m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id])`, tick `Save` and `Plot`,
   press Return.
4. Simulation > `Netlist and Run`: `Status: Ready` on green. The Waveforms window comes up
   with a strip named `i(@m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8[id])` at its head, the
   current's trace over `time` in it (picture
   `/home/analog/gbs15/R10/Y/reh/shots/typed_Y2_saves.png`); the Command window holds no
   `cannot auto-plot` line for the row.
5. In the second terminal:
   `grep -c '^\.save @m.x1.x1.x1.xm1.msky130_fd_pr__nfet_01v8\[id\]' ~/r10try_wa/sim/tb_bandgap_ase.spice`
   prints `1` (the deck's line, without the wrapper), and
   `grep -c 'save i(@' ~/r10try_wa/sim/tb_bandgap_ase.spice` prints `0`.
6. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`
   (older: defect O3); in the second terminal `rm -r ~/r10try_wa`.

### Confirm Y2 (issue 2095): every current of a device; a negated row; a device's voltage is left

The choices: (a) the wrapper is taken off for every current of a device (`i(@r1[i])`), not for
`id` alone; (b) a negated row `-i(@m1[id])` saves the current without the sign; (c) a row
`v(@m1[vgs])` is written as before (the simulator takes it). The other ways are under
"Decisions that are the user's", 9 to 11. These are seen in the suite's rows (Y2095-S1, S4,
R2) and in the simulator's tables (`/home/analog/gbs15/R10/Y/ng/`), not in a window: no steps.

### Defect R3 (older rule, MEDIUM; not built): the sentence stays up after the file is whole again, until that window's next change of status

What is seen: the sentence is asked of the file again only when the session window's status
changes (the rule of issue 1989's notice, `ase::ui::nocards_show`; issue 1989's own sentence
does the same, before this round too). After the failed `Run`, when something else writes the
whole netlist, the window still reads `Status: Error` on red (its last run: true) and the
sentence (no longer true of the file); its next `Run` ends on green and takes the line down.
Following the stale sentence costs one more netlist and run. Issue 2094, Limits and Open 5.
Road 1, the schematic window's own Netlist (run as typed: `reh/logs/typed2_R3.txt`), steps:
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`: `Status: Ready` on green.
4. Click an empty place of the schematic window and press Shift-N.
5. In the session window, Simulation > `Run`: `Status: Error` on red and the sentence over the
   status bar.
6. Press `Netlist` in the menu bar of the schematic window: the netlist file is whole again
   (in the second terminal `grep -c '^\.subckt' ~/r10try_wa/sim/tb_bandgap.spice` prints `8`).
   THE DEFECT: the session window still reads `Status: Error` on red with the sentence.
7. Simulation > `Run`: `Status: Ready` on green, the line is gone.
8. To leave: File > `Quit Xschem`; in the box `Save State?` press `No`; in the second terminal
   `rm -r ~/r10try_wa`.
Road 2, two session windows on one netlist file: THE PROBE'S ROAD ONLY, no steps for a hand.
The bench `tb_bandgap` has ONE saved state (`ngspice_state1`), and two session windows of one
cell need two states of it; a card would have to save a second state into its copy first,
and those steps were not run as typed, so they are not written. What the road shows is
measured by the second reader's probe at 1366x768 and 1920x1080
(`/home/analog/gbs15/R10/Yv/p/doors.tcl`, log `Yv/logs/doors_after_1366.txt`, rows A2 to
A5): with two session windows of one cell open (no run directory of their own), the key,
`Run` in window 2 (red, the sentence), `Run` in window 1 (the same there), then `Netlist and
Run` in window 2 (green, its line gone, the file whole): window 1 still reads `Status: Error`
with the sentence until its own next `Run`.

### Defect R2 (older, HIGH by the reader's brief; not built: the ruling's stop rule): a Saves row of a device's current under an instance of a bus saves nothing, in silence

What is seen: a block placed as a bus (`x1[1:0]` on the sheet) gives instances `x1[1]`,
`x1[0]` in the netlist. A Saves row `i(@m.x1[1].m1[id])` with its Save ticked is written as
typed, both simulators ignore the line without a word, and they ignore the name without the
wrapper too (they read a device's name up to its first `[`): the row holds nothing, and
nothing says why. In ASE-L this was measured by the second reader on a scratch sheet
(`/home/analog/gbs15/R10/Yv/wa/bus.sch`, log `Yv/logs/cards_after_user.txt`, line `CARD
m_bracket`; Before = After). No bench of the tree has a block placed as a bus, and the bench
`tb_bandgap` cannot be made one by hand without breaking its state (tried as typed,
`reh/logs/typed2_R2.txt`: with the block renamed `x1[1:0]` the run is refused, because nine
rows of the state name `x1.` and the netlist then holds `x1[1]` and `x1[0]`). So the hand
steps show the simulator's part and the two cures, on a small deck (run as typed with the
deck as the card prints it, the user's `ngspice` on PATH and then the stock one:
`reh/logs/typed3_R2bus.txt`; a longer deck on both builds: `/home/analog/gbs15/R10/Y/ng2/run.sh`).
Steps (a terminal alone; the deck is written out here, so the card needs no file of the
round's folders):
1. In a second terminal: `mkdir -p ~/r10try_bus && cd ~/r10try_bus`, then paste these lines
   (they write the deck `t_bus.cir`: a block placed twice as `xb[1]` and `xb[0]` and once
   under a name of its own, `xd1`; in the block a transistor `m1` behind a 0 V source `vin`;
   save lines for the transistor under `xb[1]` in both spellings and under `xd1`):

   ```
   cat > t_bus.cir <<'EOF'
   * a device under an instance of a bus: what saves its current
   vdd d 0 1.8
   vg g 0 1.8
   xb[1] d g 0 sub
   xb[0] d g 0 sub
   xd1 d g 0 sub
   .subckt sub d g s
   vin d di 0
   m1 di g s s nm w=1u l=1u
   .ends
   .model nm nmos level=1
   .save all
   .save @m.xb[1].m1[id]
   .save i(@m.xb[1].m1[id])
   .save @m.xd1.m1[id]
   .op
   .control
   run
   write t_bus.raw
   quit
   .endc
   .end
   EOF
   ```
   (typed into a terminal the lines start at the left edge; the indent here is the card's).
2. `ngspice -b t_bus.cir > log.txt 2>&1; echo "simulator ended with $?"` prints
   `simulator ended with 0`.
3. `grep -a -c 'm.xb\[1\].m1\[id\]' t_bus.raw` prints `0`: THE DEFECT, neither
   `.save @m.xb[1].m1[id]` nor `.save i(@m.xb[1].m1[id])` brought the current, and `log.txt`
   holds no word about it.
4. The two cures: `grep -a -c 'i(v.xb\[1\].vin)' t_bus.raw` prints `1` (a 0 V source in
   series with the device, inside the block: a source's current IS saved under a bus
   instance), and `grep -a -c 'i(@m.xd1.m1\[id\])' t_bus.raw` prints `1` (the same block
   under a name of its own). The second reader followed both through ASE-L as well, on both
   simulators (the deck as a session's netlist, Saves rows with Save ticked:
   `/home/analog/gbs15/R10/Yv/logs/cards_r2_userbin.txt`, `cards_r2_stockbin.txt`): the bus
   device's row reads nothing, the rows of the cures read 32.4 uA.
5. To leave: `cd && rm -r ~/r10try_bus`.

### Defect O1 (older, low; not built): on a small screen the Waveforms window and the Simulation Log stand over the session window's status bar after a run

What is seen: at 1366x768, after a run that plots, the Waveforms window and the Simulation Log
come up over the session window; its status bar (at y 575 to 599 of 768) and the line over it
are under them. A notice is in the Simulation Log too (issue 1970 put it there for this), so
nothing is lost. Run as typed: `reh/logs/typed_O1.txt` (the status word reads
`covered-by(.x1.drw)`, the Waveforms window; the log window stands at 857x484+507+246), and
in the as-typed runs of Look Y1 (the line over the bar `covered-by(.ase4.logwin.t)`).
Steps (on a screen of 1366x768):
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`: when the run has ended, the windows `Waveforms tb_bandgap`
   and `Simulation Log — tb_bandgap` stand over the session window's status bar.
4. To leave: File > `Quit Xschem`; in the box `Save State?` press `No`; in the second terminal
   `rm -r ~/r10try_wa`.

### Defect O2 (older, low; not built): the whole netlist of a sheet whose block is switched off still defines that block

What is seen: with `spice_ignore=true` on the only instance of a block, the whole netlist
still holds the block's `.subckt`, which nothing calls. Harmless to a run. Measured on a
scratch sheet of that shape (`/home/analog/gbs15/R10/Y/ign/p.tcl`: one `.subckt mblk` line, no
line that calls `x1`). No bench of the tree has such a block, so there are no steps for a
hand that leave the tree unedited.

### Defect O3 (older, low; not built): Quit asks `Save State?` for a state that was only loaded

What is seen: after Session > `Load State` into a session window that has no state name,
File > `Quit Xschem` asks `Save State?`: `The simulation setup of "tb_bandgap" (ASE-L window
4), which has no state name yet, has unsaved changes.` with `Yes`, `No`, `Cancel`, though
nothing was changed by hand (the session window's title ends in `*` right after the load).
Run as typed: `reh/logs/typed_O3.txt`; seen at the leave step of every other card too.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2.
   Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. File > `Quit Xschem` in the schematic window: the box `Save State?` comes up.
4. To leave: press `No` (xschem ends); in the second terminal `rm -r ~/r10try_wa`.

## Runs on the last state

Every run through `/home/analog/gbs15/R10/Y/rs.sh`: ONE suite at a time,
`nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
[--nogui|--logdir] <suite>`, the load read before each start (above 14: 60 s and again).
Logs `/home/analog/gbs15/R10/Y/logs/<tag>_<arm>_<suite>.txt`. My two suites ran last, once
per arm, after the last change of a file of `src/` and of the suites (tag `last`); the
family, the fences and the suites of the procs I changed ran on the state before two repairs
that touch nothing they read (the quiz question's length, row OE5's expectation), and the two
suites those repairs are about ran again after them (tag `x`).

| suite | arm | verdict (the launcher's line) |
|---|---|---|
| `test_ase_core` | no display | PASS: ALL PASS (696 checks) |
| `test_ase_netlist_display` | display | PASS: ALL PASS (6 checks) |
| `test_ase_netlist_display` | no display | PASS: ALL PASS (5 checks) ; 1 skip line(s) |
| `test_ase_outputs_eval` | no display | PASS: ALL PASS (73 checks) |
| `test_ase_plot_row_cure_2023` | display | PASS: ALL PASS (32 checks) |
| `test_ase_plot_row_cure_2023` | no display | PASS: ALL PASS (12 checks) ; 1 skip line(s) |
| `test_ase_preflight` | no display | PASS: ALL PASS (381 checks) |
| `test_ase_probe_deck_1724` | no display | PASS: ALL PASS (230 checks) |
| `test_ase_run_says_no_netlist_1984` | display | PASS: ALL PASS (18 checks) |
| `test_ase_run_says_no_netlist_1984` | no display | PASS: ALL PASS (2 checks) ; 1 skip line(s) |
| `test_ase_run_writes_and_deletes_1968` | display | PASS: ALL PASS (30 checks) |
| `test_ase_save_device_current_2095` | display | PASS: ALL PASS (6 checks) |
| `test_ase_save_device_current_2095` | display, action log on | PASS: ALL PASS (6 checks) |
| `test_ase_save_device_current_2095` | no display | PASS: ALL PASS (6 checks) |
| `test_ase_saved_results_1705` | no display | PASS: ALL PASS (79 checks) |
| `test_ase_simchoice_1395` | no display | PASS: ALL PASS (31 checks) |
| `test_ase_status_bar_says_it_1948` | display | PASS: ALL PASS (48 checks) |
| `test_auto_specialize_1201` | display | PASS: ALL PASS (85 checks) |
| `test_auto_specialize_1201` | no display | PASS: ALL PASS (85 checks) |
| `test_edited_sheets_say_it_1950` | display | PASS: ALL PASS (33 checks) |
| `test_edited_sheets_say_it_1950` | no display | PASS: ALL PASS (12 checks) ; 3 skip line(s) |
| `test_fluid_capture_1817` | no display | PASS: ALL PASS ; 1 skip line(s) |
| `test_home_isolation` | display | PASS: ALL PASS (123 checks) |
| `test_home_isolation` | no display | PASS: ALL PASS (123 checks) |
| `test_issue_stamp` | display | PASS: ALL PASS (102 checks) |
| `test_issue_stamp` | no display | PASS: ALL PASS (102 checks) |
| `test_netlist_holds_window_1924` | no display | PASS: ALL PASS (17 checks) ; 10 skip line(s) |
| `test_netlist_keeps_selection_1923` | display | PASS: ALL PASS (159 checks) |
| `test_netlist_keeps_selection_1923` | no display | PASS: ALL PASS (146 checks) ; 6 skip line(s) |
| `test_netlist_lacks_said_at_run_end_2011` | display | PASS: ALL PASS (15 checks) |
| `test_netlist_lacks_said_at_run_end_2011` | no display | PASS: ALL PASS (4 checks) ; 1 skip line(s) |
| `test_netlist_log` | no display | PASS: ALL PASS |
| `test_netlist_unworked_line_said_1989` | display | PASS: ALL PASS (26 checks) |
| `test_netlist_unworked_line_said_1989` | no display | PASS: ALL PASS (19 checks) ; 2 skip line(s) |
| `test_no_untitled_litter` | display | PASS: ALL PASS (21 checks) ; 1 skip line(s) |
| `test_no_untitled_litter` | no display | PASS: ALL PASS (21 checks) ; 1 skip line(s) |
| `test_notice_in_log_and_status_field_1970` | display | PASS: ALL PASS (11 checks) |
| `test_notice_in_log_and_status_field_1970` | no display | PASS: ALL PASS (3 checks) ; 3 skip line(s) |
| `test_one_level_netlist_says_it_2094` | display | PASS: ALL PASS (15 checks) |
| `test_one_level_netlist_says_it_2094` | display, action log on | PASS: ALL PASS (15 checks) |
| `test_one_level_netlist_says_it_2094` | no display | PASS: ALL PASS (10 checks) ; 1 skip line(s) |
| `test_probes_to_saves_1901` | display | PASS: ALL PASS |
| `test_probes_to_saves_1901` | no display | PASS: ALL PASS |
| `test_registered_banner_1626` | no display | PASS: ALL PASS (10 checks) |
| `test_run_says_stale_netlist_1969` | display | PASS: ALL PASS (16 checks) |
| `test_run_says_stale_netlist_1969` | no display | PASS: ALL PASS (7 checks) ; 3 skip line(s) |
| `test_signal_short_nohier_0230` | no display | PASS: ALL PASS (11 checks) |
| `test_startup_quiz` | display | PASS: ALL PASS (588 checks) |
| `test_startup_quiz` | no display | PASS: ALL PASS (503 checks) |
| `test_walks_leave_window_1916` | display | PASS: ALL PASS (212 checks) |
| `test_walks_leave_window_1916` | no display | PASS: ALL PASS (151 checks) ; 23 skip line(s) |

Two reds on the way, both mine, both repaired and run again (in the table: their last run):
`test_startup_quiz` row A9 (my question was 255 characters, the budget is 240: shortened to
231) and `test_ase_outputs_eval` row OE5 (it expected the old line `.save -i(@m1[id])`; see
"What changed that nobody asked for"). `tclsh /home/analog/gbs15/R10/check_lists.tcl
/home/analog/g10y`: both lists well formed, each ends at `test_no_untitled_litter`, no entry
twice, the quiz bank complete with no id twice. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `test_issue_stamp` and `test_home_isolation` pass in the
linked worktree.

Load: the load was read before every start. One wait of 60 seconds in all (before
`test_startup_quiz` without a display, the load above 14); every start was made at 14.0 or
below, one process tree at a time. Two of my own starts were ended by their pid before their
time was up, each standing at a box: the first "today" start of the user's form (the kept
copy of `src/` had no `utils/` beside it: a startup error box; a link cured it) and the first
as-typed run of Look Y1 (the box `Save State?` of its leave step, which the card now names).
The first run of my display rows on the code before the change ended in the launcher's
`TIMEOUT` after 200 s (my suite loaded its scratch sheets with `xschem load -gui`; changed to
the plain `xschem load`, then red as listed).

## What changed that nobody asked for (against the code before)

- The schematic window's status line at the end of a `Run` of a one-level netlist reads the
  short form (Decisions, 7). Before: the pointer's place.
- A netlist of one level of a sheet with a block is one line longer (the comment). A script
  that counts the lines of such a file, or reads its second line, sees it. The whole netlist,
  and a netlist of one level of a sheet with no block, are byte for byte what they were:
  measured between the two builds on seven sheets of `xschem_library/examples`
  (`/home/analog/gbs15/R10/Y/nlcmp/run.sh`, `table.txt`): the four sheets with no block give
  the same files, whole and of one level; the three with blocks give the same whole netlist
  (once the two folder names of the comparison itself are put back: the library reached
  through my link, and the netlist folder an `.include` line names) and a netlist of one
  level that differs in that one line.
- The pre-flight's list of names it cannot judge (`unknown`) no longer holds the row
  `i(@m1[id])`: its card `@m1[id]` has no `v(`/`i(` name in it. It never refused a run for
  such a name (`ase::netlist_map_resolve` answers `unknown` for any name with `@`), and I
  found no proc that reads that list to say anything (searched `src/ase.tcl` and
  `src/ase_window.tcl` for a read of the scan's `unknown`).
- A state saved BEFORE the change with a row `i(@m1[id])` or `-i(@m1[id])` and its Save
  ticked loads as it was written (row OE5 of `test_ase_outputs_eval`, its first check; row
  Y2095-R1), and its next run writes `.save @m1[id]` where it wrote a line the simulator
  ignored: the current is then in the results. That is the card's cure reaching an older
  state; row OE5's third check pinned the old line and was changed with this issue.
- Nothing else: no window is raised or moved, no status word is written, no file is written
  by the reader, the row's text in the state is as typed (row Y2095-R1).

## The states beside the item (COMMON.md, points 10, 32, 39)

- *A second session window on the same netlist file*, opened after the key and a `Run` that
  failed: says the sentence at its opening (it shows that failed result), its status word as
  it was (row Y2094-W3); opened on a result that did not fail it says nothing. One that is already open when the key is pressed
  shows what it showed until its own next change of status or its own `Run` (read in
  `ase::ui::nocards_show`, the rule of issue 1989's notice; not driven with two windows open
  at the key).
- *A session with a run directory of its own*: as before (row Y2094-W4; the user's form).
- *A netlist written before the change* (no line): says nothing; its `Run` is as before (row
  Y2094-F10). *A saved state with the row*: loads, keeps the row as typed, runs (Y2095-R1).
- *No display*: rows F1 to F10 and S1 to R1 on the arm without one; the reader asks Tk nothing.
- *The key again after the cure, `Run` twice, Netlist > `Recreate` then `Run`*: the user's
  form, above.
- *A flat netlist of one level*: the flattener drops the comment, so nothing is said, as
  before (`nlcmp/table.txt`; issue 2094, Limits).
- *The run key, Export for Optimizer, the Campaign form after the key*: driven in the user's
  form (above: "Today" of the card against the product).
- NOT driven: a campaign and `Re-run Point` with the netlist folder set to the session's own
  run directory by hand (the one way such a session's file could be written by the key); the
  key inside a block (it writes `<block>.spice`, which is a session's file only for a session on
  that block); a second tab; `local_netlist_dir`; a run directory that cannot be written
  (the netlister's `fopen` fails before my line; nothing of mine runs); a read-only sheet or
  library (the key netlists them as before); two xschem on one bench (the file is read at
  every question; nothing is kept in memory); Spectre and Xyce as the session's simulator.
- Undo, something in hand, something selected at the key: the `N` arm of `callback()` is not
  changed and `netlist_one_level_note` only reads the instances; the suites of that arm were
  run as fences (`test_netlist_keeps_selection_1923`, `test_walks_leave_window_1916`,
  `test_netlist_holds_window_1924`).

## Gaps I know of

- A campaign and `Re-run Point` were not run after the key: the Campaign form does not let a
  session without a run directory of its own run one (measured), and the corner where the
  netlist folder is set by hand to the session's run directory was not driven.
- Look Y2's "before" in a window was not looked at (the results were read: no such current).
- COMMON.md point 55 asks a new suite to be tried with eight copies at once on the display
  arm; point 57 forbids side-by-side process trees, so it was not done. The display rows poll
  with a bound and use no timer that clicks.
- `doc/claude/TEST_LESSONS.md`: the lesson about `xschem load -gui` in a suite is written
  there (repair pass, ruling R7). The other lesson of the first cut is a harness matter and
  stays here: a kept copy of `src/` started from outside the tree needs `utils/` and
  `xschem_library/` beside it (a startup error box stands until the timeout otherwise:
  `cadence_style_rc` reads `$XSCHEM_SHAREDIR/../utils/lib_mgr_helpers.tcl`).

## Findings

### F1 (older, low): after a run at 1366x768 the Waveforms window and the Simulation Log stand over the session window's status bar
The notice is in the log (issue 1970 put it there for this), so nothing is lost; the line over
the bar is under the log window (`covered-by(.ase4.logwin.t)` in
`reh/logs/y1_after_none_1366.txt`), the status word under the Waveforms window
(`reh/logs/typed_O1.txt`). Defect card O1. Not built.

### F2 (older, low): the whole netlist of a sheet whose block is `spice_ignore`d on the instance still writes that block's `.subckt`
Nothing calls it. Measured on a scratch sheet of that shape
(`/home/analog/gbs15/R10/Y/ign/p.tcl`, `out.txt`): the whole netlist holds one `.subckt mblk`
line and no line that calls `x1`; the netlist of one level holds neither, and no comment of
mine. Harmless to a run. Defect card O2. Not built.

### F3 (older, low): File > `Quit Xschem` after Session > `Load State` into a session window with no state name asks `Save State?`
`The simulation setup of "tb_bandgap" (ASE-L window 4), which has no state name yet, has
unsaved changes.` though nothing was changed by hand (the window's title ends in `*` right
after the load). The cards say to press `No`. Defect card O3, run as typed
(`reh/logs/typed_O3.txt`). Not built.

## What the driver must decide

(After the repair pass.)
- R2 was NOT built (its stop rule): the product still says nothing for a device's current
  under an instance of a bus; issue 2095 has the Limits line with the two cures that were
  run on both simulators, Open 1, and the defect card R2. Building it is a card for the user.
- R3 was not built (as ruled): issue 2094's Limits and Open 5, defect card R3. A repair is a
  change of issue 1989's rule (`ase::ui::nocards_show`), X's and 1989's ground.
- The join with X: J3 reads differently after R1 (issue 1989's sentence at the START of a
  `Run` of a one-level file that also lacks a device, mine at its failed END): row Y2094-W7
  holds it in this tree.

## Repair pass

On the second reader's report (`/home/analog/gbs15/driver/verify10_Y.md`) and the driver's
rulings (`/home/analog/gbs15/R10/rulings10_Y.md`, R1 to R9), 9 December 2026, 07:52 to
08:14 MST. Nothing committed; `sh /home/analog/gbs15/R10/snap.sh Y 2` taken. The first
cut's binary was kept first: `/home/analog/gbs15/R10/Y/p2/xschem`.

**Procs and C functions changed or added in this pass:** `src/ase_window.tcl`:
`ase::ui::netlist_lacks_why` (changed), `ase::ui::one_level_why` (new),
`ase::ui::run_finished` (one echo in its failure arm), `ase::ui::do_run_existing` (one clause
on its echo). `src/xschem.tcl`: `netlist_one_level_comment`, `netlist_one_level_words_for`
(words; the block's head comment). `src/spice_netlist.c`: the comment over
`netlist_one_level_note` (no code). `src/startup_quiz_bank.tcl`: the question
`netlist-one-level-says-it` (its `why` and proof). `doc/claude/TEST_LESSONS.md`: one bullet.
The suites: `test_one_level_netlist_says_it_2094` (rows F8, F9, F10, W1, W3, W5 changed; F11,
W6, W7 new), `test_ase_save_device_current_2095` (row R2 new). Not touched in this pass:
`src/ase.tcl`, the C code.

- **R1, built.** (a) ASE-L says the sentence ONLY beside a run that FAILED:
  `ase::ui::one_level_why` answers the file's sentence when no run of the session is under
  way (`ase::ui::run_busy`) and the run whose result is in view failed (`ase::run_failed`);
  `ase::ui::netlist_lacks_why` asks it first and else asks issue 1989's question as before.
  The Command window's line moved from the START of `Run` (`ase::ui::do_run_existing` leaves
  this sentence out of its echo) to its failed END (`ase::ui::run_finished`, right after
  `ase: simulation failed ...`). Over a run that ends well nothing is said. (b) The comment
  line says what the file is:
  `* NETLIST OF ONE LEVEL: the netlist of this sheet alone, the blocks placed on it are not expanded here`
  and the sentence says `the blocks on that sheet are not expanded in it`. Row Y2094-W5 turned
  (green `Ready`, no line, nothing said); row Y2094-F11 is the bench that defines its block
  itself (a sheet of the suite's own, the reader's `Yv/wa/include.sch` rebuilt), through a
  real simulator.
- **R2, NOT built: the stop rule.** One sentence in the Command window AND in the row's cell,
  with a row, is more than about twelve lines (the row's cell is filled by the results'
  reader, another place than the save lines). Built instead, as ruled: the Limits line of
  issue 2095 and the defect card R2. The cures the line names were FOLLOWED on both
  simulators before they were written (`/home/analog/gbs15/R10/Y/ng2/t_bus.cir`, `run.sh`;
  the user's `ngspice-54` copy and stock `ngspice-45.2`, the same results): with
  `.save @m.xb[1].m1[id]` and `.save i(@m.xb[1].m1[id])` beside `.save all` neither build
  writes that current; a 0 V source in series reads the device's 32.4 uA, at the top level
  (`i(vsense)`) and inside the block under the bus instance (`i(v.xb[1].vin)`: a source's
  current IS saved there); the same block under a name of its own gives `i(@m.xd1.m1[id])`
  = 32.4 uA.
- **R3, not built** (as ruled): issue 2094's Limits (when the line goes up and that it stays
  until the window's next change of status) and Open 5; the defect card R3, its first road
  run as typed.
- **R4, stand** (delegated): the `Run` is started; the comment only when the sheet holds a
  block. Confirm cards R4a and R4b; D2 is issue 2094's Open 2.
- **R5: NO KEY IS NAMED** (as built in this pass; the last pass, S2, names it as Help > `Keys`
  does). The key for a netlist of the current level is the engine's own arm
  of `callback()` (`case 'N'`), not a row of the key table: `src/actions.csv` holds no action
  for it, and the menus' accelerators are painted from that table, so no call gives the key
  a user's key set puts it on. The sentence says `the key for a netlist of the current level
  (or the command xschem netlist -nohier)`.
- **R6, rows.** Y2094-F11 runs a REAL simulator (`ngspice` on PATH; `skip:` without one) on
  two netlists of one level with the comment at line 2 and reads that line 1 is still the
  title (the simulator's own `Circuit: ** sch_path: ...` line), the run's result (`v(in)`
  reads 1) and which run fails. Y2095-R2 reads VALUES: a transistor inside a block with four
  in parallel (129.6 uA) and a resistor (1.8 mA), beside the voltage. Y2094-W6 (`Run` twice:
  said once per failed run, once in its log), W7 (a file of one level that also lacks a
  device: which sentence when).
- **R7, papers.** Issue 2095's Limits: the expression row (older) and the bus instance.
  Issue 2094 and the quiz question's `why`: the key writes into the netlist folder; a session
  whose run directory is that folder is reached like one with none. Both stamps read
  `stamped=2026-12-09`. Card Look Y2's "Before" says what the reader saw. F6 (the sentence
  twice in a short Simulation Log): GONE with R1, so no Limits line: the sentence is the
  failed end's alone and stands once in the log (rows Y2094-W1 and W6 count it; the as-typed
  Look Y1: `the sentence 1 time(s)`). `doc/claude/TEST_LESSONS.md`, section 4: one bullet on
  `xschem load -gui` in a suite.
- **R8, cards**: `## Cards`. Run as typed at 1366x768 on this pass's build: Look Y1 and
  Confirm R4a (`typed2_Y1.txt`), Confirm R4b (parts A and B: `typed2_Y1b.txt`,
  `typed2_R4b.txt`), Confirm R1 (`typed2_R1.txt`), Defect R3's first road
  (`typed2_R3.txt`), Defect R2's terminal steps (`typed2_R2bus.txt`). NOT run as typed:
  Defect R3's second road (two session windows: the bench has one saved state; the
  reader's probe measured it) and the ASE-L part of Defect R2 (no bench of the tree has a
  block placed as a bus; an attempt on `tb_bandgap` is in `typed2_R2.txt`). Look Y2, Defect
  O1 and O3 stand as run on the first cut (their doors' code is not changed by this pass).
- **R9**: `## Join with X`, with the reader's rows J1 to J5 written out; J3 restated for R1.

**Rows red first, and on what.** The first cut was put back together from its kept binary
and its snapshot, by links (`/home/analog/gbs15/R10/Y/src1/`: every file of the pre-item
`src0/`, the four Tcl files of `/home/analog/gbs15/R10/snap_Y1/src/`, the binary
`p2/xschem`), and the changed suite run against it, the exact spelling:
`env -u DISPLAY AUDIT_DISPLAY=private XSCHEM=/home/analog/gbs15/R10/Y/p2/xschem XSCHEM_SHAREDIR=/home/analog/gbs15/R10/Y/src1 tests/headless/run_suites.sh [--nogui] test_one_level_netlist_says_it_2094`
(`/home/analog/gbs15/R10/Y/rs1.sh`; logs `logs/red4_nogui_*.txt`, `logs/red4_disp_*.txt`).
Red there: Y2094-F8 (the sentence beside a run that did not fail), F11 (the bench that
defines its block itself: the run ends well, `v(in)` reads 1, and the sentence was said),
W5 (the sentence over the green `Ready`), W6 and W1 (the sentence twice in the Simulation
Log), W3; and, for the words alone, F1 F2 F7 F9 W4. (W7, added last, was taken red there too:
`logs/red5_disp_*.txt`: issue 1989's sentence was not said at the start of that `Run`.) Y2095-R2 was seen red on the code before the item
(`BEFORE=1 rs.sh`: the unrepaired `src0/`; `logs/red3_nogui_test_ase_save_device_current_2095.txt`):
the deck held the lines with the wrapper and the rows had no value; on the first cut it is
green (the cure is the first cut's).

**Runs on the pass's build** (one at a time through `rs.sh`; the binary rebuilt for the
comment's change, `make` serial and niced; logs `logs/p2_*`, `p3_*`, `q_*`):

| suite | arm | verdict (the launcher's line) |
|---|---|---|
| `test_ase_core` | no display | PASS: ALL PASS (696 checks) |
| `test_ase_netlist_display` | display | PASS: ALL PASS (6 checks) |
| `test_ase_netlist_display` | no display | PASS: ALL PASS (5 checks) ; 1 skip line(s) |
| `test_ase_outputs_eval` | no display | PASS: ALL PASS (73 checks) |
| `test_ase_plot_row_cure_2023` | no display | PASS: ALL PASS (12 checks) ; 1 skip line(s) |
| `test_ase_run_says_no_netlist_1984` | display | PASS: ALL PASS (18 checks) |
| `test_ase_run_says_no_netlist_1984` | no display | PASS: ALL PASS (2 checks) ; 1 skip line(s) |
| `test_ase_run_writes_and_deletes_1968` | display | PASS: ALL PASS (30 checks) |
| `test_ase_save_device_current_2095` | display | PASS: ALL PASS (7 checks) |
| `test_ase_save_device_current_2095` | display, action log on | PASS: ALL PASS (7 checks) |
| `test_ase_save_device_current_2095` | no display | PASS: ALL PASS (7 checks) |
| `test_ase_saved_results_1705` | no display | PASS: ALL PASS (79 checks) |
| `test_ase_simchoice_1395` | no display | PASS: ALL PASS (31 checks) |
| `test_ase_status_bar_says_it_1948` | display | PASS: ALL PASS (48 checks) |
| `test_ase_window` | display | PASS: ALL PASS (392 checks) |
| `test_edited_sheets_say_it_1950` | display | PASS: ALL PASS (33 checks) |
| `test_edited_sheets_say_it_1950` | no display | PASS: ALL PASS (12 checks) ; 3 skip line(s) |
| `test_home_isolation` | no display | PASS: ALL PASS (123 checks) |
| `test_issue_stamp` | no display | PASS: ALL PASS (102 checks) |
| `test_netlist_keeps_selection_1923` | no display | PASS: ALL PASS (146 checks) ; 6 skip line(s) |
| `test_netlist_lacks_said_at_run_end_2011` | display | PASS: ALL PASS (15 checks) |
| `test_netlist_lacks_said_at_run_end_2011` | no display | PASS: ALL PASS (4 checks) ; 1 skip line(s) |
| `test_netlist_unworked_line_said_1989` | display | PASS: ALL PASS (26 checks) |
| `test_netlist_unworked_line_said_1989` | no display | PASS: ALL PASS (19 checks) ; 2 skip line(s) |
| `test_no_untitled_litter` | display | PASS: ALL PASS (21 checks) ; 1 skip line(s) |
| `test_no_untitled_litter` | no display | PASS: ALL PASS (21 checks) ; 1 skip line(s) |
| `test_notice_in_log_and_status_field_1970` | display | PASS: ALL PASS (11 checks) |
| `test_notice_in_log_and_status_field_1970` | no display | PASS: ALL PASS (3 checks) ; 3 skip line(s) |
| `test_one_level_netlist_says_it_2094` | display | PASS: ALL PASS (18 checks) |
| `test_one_level_netlist_says_it_2094` | display, action log on | PASS: ALL PASS (18 checks) |
| `test_one_level_netlist_says_it_2094` | no display | PASS: ALL PASS (11 checks) ; 1 skip line(s) |
| `test_probes_to_saves_1901` | no display | PASS: ALL PASS |
| `test_registered_banner_1626` | no display | PASS: ALL PASS (10 checks) |
| `test_run_says_stale_netlist_1969` | display | PASS: ALL PASS (16 checks) |
| `test_run_says_stale_netlist_1969` | no display | PASS: ALL PASS (7 checks) ; 3 skip line(s) |
| `test_startup_quiz` | display | PASS: ALL PASS (588 checks) |
| `test_startup_quiz` | no display | PASS: ALL PASS (503 checks) |

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10y`: both lists well formed, each
ends at `test_no_untitled_litter`, no entry twice, the quiz bank complete with no id twice.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**What changed in this pass that nobody asked for** (against the first cut): the line over
the status bar is no longer up while a `Run` of such a file goes on (it comes with the red
`Error`); the sentence is longer (three lines at the session window's width, where it was
two; the window keeps its size, measured in the as-typed runs); the Simulation Log holds it
once, at the end; the Command window's line comes after the simulator's failure and not at
the start. A second session window opened on such a file says nothing unless the result it
shows failed.

**The user's form on the pass's build** (`reh/y1.sh`, 1920x1080, a session with no run
directory of its own; `reh/logs/y1_pass2_none.txt`): `Netlist and Run` green, no line; the
key; `Run`: `Status: Error` on red after 2 s, the line over the status bar in view, three
lines high, the window at the size it had (1047x546); the Simulation Log holds the sentence
once under ASE-L's head line; the schematic window's status line reads the short form as the
issue file quotes it; `Netlist and Run`: green `Ready`, no line.

**Load.** Read before every start; no wait in this pass (every reading was below 14). One
process tree at a time.

## Last pass

On the closing read (`/home/analog/gbs15/driver/verify10_Y2.md`, C1 to C5: 0 HIGH, 0 MEDIUM, 5
LOW) and the driver's rulings (`/home/analog/gbs15/R10/rulings10_Y2.md`, S1 to S4), 9 December
2026, 08:30 to 08:35 MST. Nothing committed; `sh /home/analog/gbs15/R10/snap.sh Y 3` taken.
The repair pass's binary was kept first (`/home/analog/gbs15/R10/Y/p3/xschem`); this pass
changes Tcl only, so the binary of the copy is that one still.

**Procs changed or added in this pass:** `src/ase_window.tcl`: `ase::ui::log_notice` (three
lines in its `end` arm). `src/xschem.tcl`: `netlist_one_level_words_for` (words),
`netlist_one_level_key` (new). The suite `test_one_level_netlist_says_it_2094`: the words'
constants (the key read from `src/keys.help`, as the product reads it) and row W7.

- **S1, built** (three lines and their comment in `ase::ui::log_notice`). For a file of one
  level that also lacks a device, the Simulation Log's block at the failed END now holds the
  new sentence ALONE, as the bar, the Command window's end and the schematic window's status
  line do: when the one-level sentence is among what stands over the bar at the run's end,
  the block says what stands there and not again what the run was started with. The log of
  such a run: ASE-L's head line twice, issue 1989's sentence once (its first lines, the
  start), the new sentence once (its last). Row Y2094-W7 reads the log: the count of the
  head line, of each sentence, and of each sentence in the end block.
- **S2, built** (words). The cure is a condition, and the key is named as Help > `Keys`
  names it, read from that table's own line (`netlist_one_level_key`: the key column of the
  line `Top level only netlist` of `src/keys.help`; with no such line no key is named). The
  sentence as it reads now (copied from the as-typed run `reh/logs/typed3_Y1.txt`):
  `The netlist tb_bandgap.spice is of one sheet alone: the key that Help > Keys lists as Top level only netlist (shift 'N'), or the command xschem netlist -nohier, wrote it, and the blocks on that sheet are not expanded in it. If the simulator stopped at a block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it.`
  and the short form on the schematic window's status line:
  `The netlist lacks the expansion of its blocks (it is of one sheet alone): if a block is not defined, ASE-L's Simulation > Netlist and Run writes the whole netlist`
  Three lines high over the status bar at the session window's width, the window at the
  size it had (measured in the as-typed run).
- **S3, papers.** Issue 2094's Limits: the clause for a failed result that is older than the
  key (a session window opened then reads `Status: Ready` with the sentence over it); "not
  driven" taken out for the stopped run (the reader drove it); the bullet for a file that
  also lacks a device says what each place holds. `## Join with X`: J3 as S1 leaves it, J1's
  need of a stand-in said, `ase::ui::log_notice` named.
- **S4, cards.** Defect R3's Road 2 says plainly that it is the probe's road only (the bench
  has one saved state) and gives the reader's probe. Defect R2's deck is written out ON the
  card; its terminal lines were run again as the card prints them, with the user's `ngspice`
  on PATH and with the stock one first on PATH (`reh/logs/typed3_R2bus.txt`: `simulator ended
  with 0`, `0`, `1`, `1` on both; the log holds no word about `xb[1]`). Look Y1 and Confirm
  R4a carry the last words and were run as typed once more (`typed3_Y1.txt`).

**Red first.** The changed suite on the repair pass's state (this copy before the Tcl change
of this pass; binary `p3/xschem`), display arm, `logs/red6_disp_*.txt`: Y2094-W7 red in its
new counts (issue 1989's sentence twice in the Simulation Log and once in its end block),
and F7 F8 F9 F11 W1 W3 W6 for the words.

**Runs on the last state** (one at a time through `rs.sh`; logs `logs/l_*`):

| suite | arm | verdict (the launcher's line) |
|---|---|---|
| `test_ase_save_device_current_2095` | display | PASS: ALL PASS (7 checks) |
| `test_ase_save_device_current_2095` | display, action log on | PASS: ALL PASS (7 checks) |
| `test_ase_save_device_current_2095` | no display | PASS: ALL PASS (7 checks) |
| `test_ase_window` | display | PASS: ALL PASS (392 checks) |
| `test_netlist_unworked_line_said_1989` | display | PASS: ALL PASS (26 checks) |
| `test_netlist_unworked_line_said_1989` | no display | PASS: ALL PASS (19 checks) ; 2 skip line(s) |
| `test_notice_in_log_and_status_field_1970` | display | PASS: ALL PASS (11 checks) |
| `test_notice_in_log_and_status_field_1970` | no display | PASS: ALL PASS (3 checks) ; 3 skip line(s) |
| `test_one_level_netlist_says_it_2094` | display | PASS: ALL PASS (18 checks) |
| `test_one_level_netlist_says_it_2094` | display, action log on | PASS: ALL PASS (18 checks) |
| `test_one_level_netlist_says_it_2094` | no display | PASS: ALL PASS (11 checks) ; 1 skip line(s) |
| `test_startup_quiz` | display | PASS: ALL PASS (588 checks) |
| `test_startup_quiz` | no display | PASS: ALL PASS (503 checks) |

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10y`: both lists well formed, each
ends at `test_no_untitled_litter`, no entry twice, the quiz bank complete with no id twice.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**Not done / left behind.** The leave step of Defect R2's card (`cd && rm -r ~/r10try_bus`)
was not run again in this pass: the session's own safety check refused my shell a removal
through a script, and I did not go round it (the same line was run as typed in the repair
pass). So two small scratch folders of this pass are left in my probe folder, for a hand to
remove: `/home/analog/gbs15/R10/Y/reh/h3bus_user` and `h3bus_stock`. Load: read before every
start; no wait in this pass.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/spice_netlist.c
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_ase_outputs_eval.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2094-a-netlist-of-one-level-says-what-it-is-and-run-names-it.md
?? doc/claude/issues/2095-a-saves-row-of-a-devices-current-writes-the-save-line-the-simulator-takes.md
?? doc/claude/left_1915_batch/receipts/R10-Y-fix.md
?? tests/headless/test_ase_save_device_current_2095.tcl
?? tests/headless/test_one_level_netlist_says_it_2094.tcl
```
(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before I began and is
not mine.) Nothing committed. `sh /home/analog/gbs15/R10/snap.sh Y 1` taken after the first
cut, `snap.sh Y 2` after the repair pass, `snap.sh Y 3` after the last pass.
