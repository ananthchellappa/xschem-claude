# R8-X: a device whose netlist line cannot be worked out is said in the netlist and at the netlist (issue 1989)

Builder of item X, eighth round, 2026-12-07 23:32 to 2026-12-08 00:15 MST. One pass, with a
repair of its own work after the rehearsal in the user's form (section "What the user's form
showed"); no second reader yet. Copy `/home/analog/g8x` at `7d7b1da00`, not committed. Card
`sky130-resistor-with-stray-brace-in-ns-missing-from-the-netlist` -> `say`. Probes and logs:
`/home/analog/gbs15/R8/X/`. Issue number 1989 is used.

**A second pass followed (the reader's findings, the driver's rulings): section `## Pass 2`,
near the end, and after it `## Pass 3` (the reader's closing read) are the last state.** Pass 2 replaced the record per sheet by the netlist FILE
(`netlist_unworked_why` and `::netlist_unworked_last`, named below, are gone), changed the
comment's and the sentence's words, and added the doors that use a netlist. The sections
before it describe the first pass as it was handed back.

**Procs and C functions changed or added (full names):**

- `src/token.c`, added: `netlist_unworked_reads` (static), `netlist_unworked_begin`,
  `netlist_unworked_end`, `netlist_unworked_note` (static), `netlist_unworked_hook` (static);
  four static variables `netlist_unworked_on`, `netlist_unworked_n`, `netlist_unworked_ever`,
  `netlist_unworked_quiet`; a forward declaration of `format_uses_token`.
- `src/token.c`, changed: `text_unworked_say` (one guard, before the record is asked),
  `print_spice_element`, `print_spectre_element`, `print_vhdl_primitive`,
  `print_verilog_primitive` (each: its `tcl_hook2(result)` now goes through
  `netlist_unworked_hook`).
- `src/xschem.h`: two declarations. `src/scheduler.c`: the `netlist` branch of `xschem()` (two
  calls around the driver). `src/callback.c`: `handle_key_press`, the current level's netlist
  key (two calls). `src/xinit.c`: `Tcl_AppInit`, the command line's `-n` (two calls).
- `src/xschem.tcl`, added: `netlist_unworked_begin`, `netlist_unworked_note`,
  `netlist_unworked_end`, `netlist_unworked_why`; changed: `tclpropeval2` (one line: Tcl's words
  of a script that failed go into `::tclpropeval2_err`). `netlist_unworked_note` writes into
  issue 1972's arrays `::text_unworked_said` and `::text_unworked_names`.
- `src/ase_window.tcl`, changed: `ase::ui::nocards_show` (one more cause asked, seven lines).
- New: `tests/headless/test_netlist_unworked_line_said_1989.tcl` (registered in `hcases` and
  `dcases`), two questions in `src/startup_quiz_bank.tcl` (`netlist-lacks-device-said`,
  `netlist-lacks-device-ase-line`, a new topic `Netlist`), the issue file
  `doc/claude/issues/1989-a-device-whose-netlist-line-cannot-be-worked-out-is-said-in-the-netlist-and-at-it.md`.

## What is built

**"Today", measured first** (the unrepaired code, without a display, `p0.tcl`,
`p0_before.log`): SPICE netlist of a sheet with a sky130 resistor `RD1`. `ns=3`: 3 lines name
it. `ns={2}`: a comment and one line. `ns=3}` and `ns=2*{N`: 0 lines, no comment.
`ns=a}{b`: a line `?` (finding F1). `ns=3[`: a comment and one line (the symbol's own check).
Nothing said at any of them. Spectre and tEDAx never hold the resistor (it has no line in
those formats); VHDL and Verilog hold its component line whatever `ns` is. So for the sky130
resistors the door is the SPICE netlist.

**The cause** (by name): `print_spice_element` hands the finished line to `tcl_hook2`; a line
that starts with `tcleval(` goes to Tcl as one braced word (`tclpropeval2`). A brace without
its partner breaks the word: the answer is empty (`tcl_hook2_unworked` is set since issue
1972). Braces that pair in number but not in order pass, the script fails inside
`tclpropeval2`, whose `catch` answers `?`.

**The change.**

- `netlist_unworked_hook` stands for `tcl_hook2` in the four element printers that evaluate
  their line. For a line Tcl could not take, or one that came back as `?` with
  `::tclpropeval2_err` set by this call AND a stray brace in an attribute's value,
  `netlist_unworked_note` writes ONE comment line first (`*` SPICE, `//` Spectre and Verilog,
  `--` VHDL): instance, attribute, value (found as issue 1972 finds it; cut at a whole letter,
  one line). What was written before follows as before (nothing, or the `?`). A line that
  worked is untouched: the hook then only adds one `Tcl_UnsetVar` per evaluated line.
- `netlist_unworked_begin(quiet)` / `netlist_unworked_end` stand around the netlister at its
  three doors. The end asks the Tcl proc `netlist_unworked_end` for the ONE sentence (count
  and the first three when several): Command window (`ciw_echo ... error`), terminal
  (`puts stderr`), `::netlist_unworked(msg)`, short form on the status line
  (`statusmsg_hold`) and in `(brief)`; `(count)` counts the sentences. Free until the first
  such device of the session.
- **A tool's own netlist is quiet** (`netlist -keep_symbols` or `-internal`: the scratch
  netlist of the OP save cards that `ase::op_cards_capture` has written right after ASE-L's
  own, Find's, the walks of `src/xschem.tcl` that keep the symbols): the comment is in its
  file, nothing is said and nothing kept. Row NU7b.
- `::netlist_unworked_last(<sheet file>)` keeps the sentence of the sheet's LAST netlist and
  loses it at the sheet's next netlist that holds every device. `netlist_unworked_why` answers
  it, and `ase::ui::nocards_show` asks it as one more cause of the notice line (the one rule
  of the sixth round's join: asked at every lift and every change of the status, never
  compared as text; no new way to put a line up).
- **Which sentence comes when** (the brief's question): ONE CAUSE, ONE SENTENCE. (a) The sheet
  was drawn first: issue 1972's sentence came at the draw; the netlist says the netlist's, at
  every netlist. (b) A netlist meets the value first (a block never drawn): only the
  netlist's sentence. Two things hold that: `text_unworked_say` stays silent while a netlist
  is written for an instance whose netlist line (in the format under way) starts with
  `tcleval(` and reads the attribute (`netlist_unworked_reads`), and `netlist_unworked_note`
  enters the device and its `attr=value` in issue 1972's record, so a later walk of the same
  press (the OP save cards' walk) or the way down says nothing more about that value. It is
  said again as issue 1972 forgets (the value applied anew, a hand loads the sheet).
  Rows NU2b, NU7, NU11.
- **Which devices** (the brief's question): the change is in the printers, not per symbol.
  List the tree's symbols of the shape with
  `/usr/bin/grep -l 'format="tcleval(' -r sky130A/xschem_libs xschem_libs_newsym xschem_library --include=*.sym`;
  the suite drives a symbol of its own with `format`, `spectre_format`, `verilog_format` and
  `vhdl_format` of the shape (row NU8a). tEDAx evaluates nothing (`print_tedax_element` has no
  `tcl_hook2`).

**Byte for byte.** `p1.tcl` netlists (SPICE) every bench of `sky130A/xschem_libs/sky130_tests_ase`,
`sky130_tests`, `sky130_fd_pr`, and `xschem_libs_newsym/examples` and `analyses` (184 sheets)
with `/home/analog/gopw/src/xschem` (before) and with this copy (after): every file is the
same but for the probe's own folder names and, in one file, the path of the binary's own
tree (`p1_before.log`, `p1_after.log`, `work/p1_before/nl`, `work/p1_after/nl`). The "after"
side was written again on the last state and compared again: the same.

**What the user's form showed** (`start.sh`, `r1.tcl`, `logs/r1.txt` 1920x1080, `logs/r2.txt`
1366x768: the start line on a scratch copy of the workarea in `wa/`, block `bandgap`'s `R12`
given `ns=3\}` in the scratch file, a copy of the settings, Tools > `Launch ASE-L`, Session >
`Load State`, `ngspice_state1`, Simulation > Netlist > `Recreate`). The first cut said the
netlist's sentence TWICE and issue 1972's once for one Recreate (the OP save cards' own
netlist and walk). Repaired (the quiet netlist, the record). Last state, both sizes: one
netlist sentence, no text sentence; `Status: Ready`; the line over the bar three lines tall,
inside the session window (lower edge 1075 of 1080, 763 of 768); the design window's status
line `The netlist lacks R12: stray { or } in ns (see the Command window)`; the netlist holds
the comment; a second Recreate says it again and the line stands; the way down into
`bandgap` (Ctrl-x) says nothing more. Right after the first Recreate the design window stood
over part of the session window's line (finding F4).

**Rows** (`test_netlist_unworked_line_said_1989`), each seen red by running the suite's file
with the unrepaired binary and its Tcl (`XSCHEM=/home/analog/gopw/src/xschem
tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script ...`): without a display
`RESULT: 10 FAILED, 3 passed` (`s6_red--nogui.log`), with one `RESULT: 12 FAILED, 3 passed`
(`s6_red.log`). Red there: NU2a, NU2b, NU2c, NU3, NU4, NU5, NU6, NU7, NU7b, NU8a, NU10, NU11.
Held rows that pass on both by design: NU1 (a right sheet), NU8b (right in every format),
NU9 (a line that fails for another reason is as before).

| row | what it reads |
|---|---|
| NU1 | `ns=3`: three lines, no comment, no sentence, nothing kept |
| NU2a/b/c | `ns=3}`: one comment line with instance, attribute, value; one sentence, the short form on the status line, issue 1972's not again; the Command window holds it once in the error colour (display) |
| NU3 | the cure followed (`ns` made 3), netlist again: three lines, nothing said, nothing kept |
| NU4 | `ns=a}{b`: the comment, then the `?` as before; one sentence |
| NU5, NU6 | two and five devices: ONE sentence with the count; `and 2 others` |
| NU7 | a block walked through: one sentence at the press, none about the text then or at the way down |
| NU7b | a tool's own netlist: the comment in its file, nothing said, what is kept stands |
| NU8a/b | SPICE, Spectre, Verilog, VHDL comment forms; right sheets clean in five formats |
| NU9 | held: a line failing for another reason is `?`, no comment, no sentence |
| NU10 | what is kept is the sheet's own |
| NU11 | display: ASE-L Netlist > Recreate: one sentence for the press; over the status bar, wrapped and inside the window, `Status: Ready`, through `running` and `ok`; down after the cure and the next Recreate |

**Runs on the last state** (each through `tests/headless/run_suites.sh`, `env -u DISPLAY
AUDIT_DISPLAY=private`):

- the new suite: `--nogui` `ALL PASS (13 checks)`; display `ALL PASS (15 checks)`; `--logdir`
  `ALL PASS (15 checks)`; display at `AUDIT_SCREEN=1366x768x24` `ALL PASS (15 checks)`.
- `--nogui` (`f5_nogui.log`): `test_unworked_text_said_1972` (15), `test_sky130_multiplier_shown_1943`
  (21), `test_startup_quiz` (418; first red on row A9, the texts' budgets: shortened),
  `test_registered_banner_1626` (10), `test_issue_stamp` (102), `test_ase_saved_results_1705`
  (79), `test_sky130_res_series` (23), `test_netlist_keeps_selection_1923` (146): all PASS.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- display, last state (`f6_display.log`): `test_unworked_text_said_1972` (18),
  `test_sky130_multiplier_shown_1943` (29), `test_ase_op_cards_on_edited_bench_1938` (28),
  `test_ase_status_bar_says_it_1948` (48), `test_ase_core` (696): all PASS.
- `--nogui`, last state (`f6_nogui.log`, `f7_nogui.log`): `test_home_isolation` (123),
  `test_ase_core` (696), `test_ase_op_cards_on_edited_bench_1938` (26),
  `test_ase_status_bar_says_it_1948` (8), `test_netlist_holds_window_1924` (17),
  `test_netlist_log`, `test_sky130_fet_pin_voltage` (17), `test_sky130_geometry_cleanup`,
  `test_sky130_geometry_guards`, `test_sky130_model_bins`, `test_sky130a_libmgr` (22),
  `test_suite_watchdog_1403` (40): all PASS.
- display, last state (`f7_display.log`): `test_netlist_holds_window_1924` (133),
  `test_netlist_keeps_selection_1923` (159), `test_sky130_geometry_guards`,
  `test_sky130_res_series` (34): all PASS.
- Not run on the display arm: `test_netlist_log`, `test_sky130_fet_pin_voltage`,
  `test_sky130_geometry_cleanup`, `test_sky130_model_bins`, `test_sky130a_libmgr` (each is
  registered in one list only), `test_home_isolation`, `test_startup_quiz`,
  `test_issue_stamp`, `test_registered_banner_1626`, `test_ase_saved_results_1705`.
- No suite timed out; the load average was 17 to 47 through the pass.

**What changed that nobody asked for** (against the code before):

1. A value the netlist's sentence has named is not said again by issue 1972 (neither by a
   netlist's walk, where it was said before, nor at the way down).
2. The terminal gets one line per netlist that lacks a device, with a display too.
3. The design window's status line holds the short form after such a netlist.
4. `tclpropeval2` leaves `::tclpropeval2_err` set after a script that failed (a variable
   nobody else reads; texts drawn as `?` are as before).
5. A netlist with `-keep_symbols` or `-internal` writes the comment and says nothing.

**States beside the item that were tried:** a block one level down (NU7, the user's form);
two and five devices (NU5, NU6); the sheet drawn before the netlist and not drawn (NU2,
NU7); the action log on (`--logdir`); no display (the whole suite); 1366x768 (NU11, `r2`);
a second sheet's netlist between (NU10); a value that fails for another reason (NU9); a
second Recreate (`r1`); the way down in the user's form in browse mode (the block opens
read-only there).

## Gaps I know of

- **Not driven:** a run from ASE-L (only Netlist > `Recreate`); the current level's netlist key
  (`handle_key_press`) and the command line's `-n` (`Tcl_AppInit`): the same two calls, read
  not run. A second ASE-L session window on the same bench (`ase::ui::nocards_show` asks by
  the design's path, so it should show the notice at its next change of the status; not
  measured); a campaign under way; `Re-run Point`; a run directory that cannot be written.
- **The cure through `q`** (the resistor's own form) was not followed by hand; the suite
  follows it with `xschem setprop` (NU3, NU11).
- **What the simulator says** for the missing device was not measured (the brief asked for
  what a designer reads there). The issue file says so under Limits.
- The byte-for-byte comparison is of SPICE netlists; the benches were not netlisted in the
  other formats (the fixture's right sheets are clean in five formats, row NU8b).
- **Suites of every file touched:** `src/ase_window.tcl` and `src/xschem.tcl` have many
  registered suites; only the ones named under "Runs" ran.
- The line over the ASE-L status bar was measured with no other notice standing; with the
  no-cards notice and a run-stale notice too it is three sentences, not measured.
- A flat netlist (`flat_netlist`) and a netlist started from inside a netlist (a
  `netlist_postprocess` hook that netlists) were not driven: the first may count a block's
  device once per use of the block, the second would lose the outer netlist's sentence.
- `doc/claude/TEST_LESSONS.md` was not read in this pass (time); the suite follows the shape
  of `test_unworked_text_said_1972`.
- A value entered in issue 1972's record by a netlist of window A is keyed by A's window
  number: the same sheet drawn in another tab or window says its own sentence there (as
  issue 1972 does). Not measured.

## Findings

### F1 LOW (the card's "Today"): `ns=a}{b` does not lose the line, it leaves a line `?`

Measured on the unrepaired code (`p0_before.log`, `work/p0/nl/mid_spice.net`). Built for it
all the same: the comment stands before the `?`.

### F2 MEDIUM (older, beside the item, not cured): a netlist line that fails for another reason is `?` and nothing says so

With the PDK's `SKYWATER_MODELS` not set (a session that does not read
`sky130A/cadence_style_rc`), the corner's `.lib` line (`TT_MODELS`) of the sky130 benches is
written as `?`. Seen by netlisting the benches with the first cut of this item, which said it
(`p1.tcl`; that cut gave 39 sentences over the 184 sheets and the comment
`* TT_MODELS : NOT IN THIS NETLIST: its line cannot be worked out (Tcl: can't read "::SKYWATER_MODELS": no such variable)`);
taken out again because it adds a line to every such netlist and would stand over every ASE-L
session of such a session. Row NU9 holds today's behaviour. Issue 1989, Open 1.

### F3 LOW (sibling, not built): the `.subckt` line of a block

`print_spice_subckt_nodes` and `print_spectre_subckt_nodes` hand a format to `tcl_hook2` the
same way; a failure there is not said. Not measured. Issue 1989, Open 2.

### F4 MEDIUM (older rule, met in the user's form): after Recreate the design window stands over the notice

`logs/r1.txt`, `logs/r2.txt`, line `R1 over the status bar: ... covered-by(.drw)`: Recreate
brings the design window forward; a notice does not bring the session window back (the
join's rule; issue 1938's notice behaves the same). At 1366x768 the design window covers the
session window. What is in view then is the short form on the design window's status line.
Issue 1989, Open 6.

## What the driver must decide

1. F2: say every failing line (small: the branch that was taken out), or only the stray brace
   (built).
2. One cause, one sentence (built): a value the netlist named is not said again as a text
   that is not drawn, also not at the way down. The other way: the block's first draw says
   its own sentence too.
3. F4: the session window comes forward for this notice, or the short form on the design
   window's status line is enough (built).
4. The `?` line is kept after the comment; the terminal line comes with a display too (both
   built; the other ways are in the issue file, Open 4 and 5).
5. The doors under Gaps (a run from ASE-L, the key, `-n`, a second session window, a
   campaign) were not driven: a second reader's first work.

## Pass 2

Repair pass on the driver's rulings (`/home/analog/gbs15/R8/rulings8_X.md`) over the second
reader's report (`/home/analog/gbs15/driver/verify8_X.md`), 2026-12-08 00:56 to 01:33 MST.
Copy `/home/analog/g8x`, not committed. Probes and logs: `/home/analog/gbs15/R8/X/p2/`,
`/home/analog/gbs15/R8/X/logs/pa.txt` to `pd.txt` (the user's form), `p2common.tcl`, `p2a.tcl`,
`p2b.tcl`, `start2.sh`, `p2flat.tcl`. **Where this section differs from the sections above
(the record per sheet, `netlist_unworked_why`, `::netlist_unworked_last`, the comment's
words, the sentence's words, the counts of the suite) this section is the last state.**

**Procs and C functions changed or added in pass 2 (full names):**

- `src/xschem.tcl`, added: `netlist_unworked_marker`, `netlist_unworked_words`,
  `netlist_unworked_unwords`, `netlist_unworked_comment`, `netlist_unworked_read`,
  `netlist_unworked_words_for`, `netlist_unworked_file_why`; changed: `netlist_unworked_end`
  (the words come from `netlist_unworked_words_for`, nothing is kept); REMOVED:
  `netlist_unworked_why` and the array `::netlist_unworked_last`. New array
  `::netlist_unworked_seen` (what a file said, per state of the file).
- `src/token.c`, changed: `netlist_unworked_note` (the comment's words are asked of
  `netlist_unworked_comment`; the cell is set before it), and two comments (no counts of call
  sites).
- `src/ase_window.tcl`, added: `ase::ui::netlist_lacks_why`, the array `ase::ui::lackswas`;
  changed: `ase::ui::nocards_show` (asks the session's netlist file; repaints an open
  Campaign form's note when the answer changes), `ase::ui::nocards_again` (a window that is
  opening asks too), `ase::ui::do_run_existing` (the sentence in the Command window),
  `ase::ui::camp_note` (a `campaign:` line), `ase::ui::campres_run_line` (the Results line),
  `ase::ui::optexport` (the export's last line).
- `src/startup_quiz_bank.tcl`: `netlist-lacks-device-said` and `netlist-lacks-device-ase-line`
  rewritten to the last state (their proofs too), `netlist-lacks-device-campaign` added.
- The suite: rows NU12 to NU18 added; NU1, NU2a, NU3, NU4, NU7b, NU8a, NU10, NU11 read the
  netlist's file and the new words.

### What was repaired, finding by finding

- **F1 HIGH (a `Run` of an earlier netlist said nothing).** The record is the netlist FILE.
  `netlist_unworked_file_why <file>` reads the comments back (`netlist_unworked_read`, which
  joins a comment the line breaker continued on `*+` lines and reads a flat netlist's
  capitals) and answers the sentence with the file's name; read once per state of the file
  (its time and size). `ase::ui::netlist_lacks_why` asks it of the file `Run` simulates
  (`ase::run_netlist_file`), and `ase::ui::nocards_show` asks that at every lift and every
  change of the status, by the one rule: so the notice, and with it the Simulation Log's
  lines (issue 1970), come at `Run`, `Netlist and Run`, `Re-run Point` and the run key (each
  changes the status; `Re-run Point` and `Run Campaign` also write the netlist anew).
  `ase::ui::do_run_existing` says the sentence in the Command window too. **One definition
  of the marker**: the proc `netlist_unworked_marker`; the comment's writer
  (`netlist_unworked_comment`, asked by `netlist_unworked_note()`) and its reader are side by
  side in `src/xschem.tcl`. Rows NU12 (the marker), NU14 (nothing left in memory: a new
  xschem), NU15 and NU16 (another netlist of the same sheet between; the status goes to
  running).
- **F2 MEDIUM (the notice in a session where it is not true).** By the same cure: a session
  with no netlist file has no such notice. Row NU17 (three session windows).
- **F3 MEDIUM (the comment changed how later lines are broken).** The comment holds no brace
  and no quote: `netlist_unworked_words` says them in words (`(closing brace)`,
  `(opening brace)`, `(quote)`), `netlist_unworked_unwords` turns them back for the sentence.
  The marker now starts the comment, so the breaker cannot part it. Row NU13 (two netlists
  of one sheet, bad and made right, with two long lines that hold a quoted expression after
  the resistor: the other lines are the same).
- **F4 MEDIUM (a campaign and the export).** `ase::ui::camp_note`: a first `campaign:` line;
  `ase::ui::campres_run_line`: the line above the Results table ends with the sentence of
  the campaign's own deck; `ase::ui::optexport`: one more last line. Row NU18 (the form's
  note with the form open, gone after the cure; the words of the two other lines from the
  file and that their procs ask). The Results line and the export's line are DRIVEN only in
  the user's form (below), not by a row that opens those windows.
- **F5 LOW.** The long form names the steps: `a read-only sheet needs Edit > Make Editable
  first and File > Save after`. The status line's short form is unchanged (whole at 1366x768
  by the reader's measure). The quiz question says it too.
- **F6 LOW.** `ase::ui::nocards_again` (asked when a session window is filled) asks the file.
  Row NU17.
- **F7 LOW.** A Limits line in the issue file. The flat form's comment after F3:
  `p2flat.tcl`, `p2/flat.log`, a block with the bad resistor placed three times. Hierarchical:
  one comment, no brace and no quote in it, read back as `RK1 blk.sch ns 3}`. Flat: three
  comments in capitals (`* NOT IN THIS NETLIST: RK1 ON BLK.SCH. ITS LINE CANNOT BE WORKED OUT:
  THE VALUE OF NS, 3(CLOSING BRACE), HAS A BRACE WITHOUT ITS PARTNER`, the last word on a `*+`
  line), no brace and no quote, read back as three devices; the sentence at the netlist
  names the cell's one device, the flat file's own sentence counts three.
- **F8 LOW.** The issue file says what the simulator does (the reader's figures, as the
  reader's); the two comments in `src/token.c` name the printers and the doors without a count.

### The user's form, both sizes, the real simulator as a copy

`start2.sh` (the start line's arguments on the scratch workarea `wa/`, block `bandgap`'s `R12`
with `ns=3}`; a copy of the settings, 2 threads; `bin/ngspice` ->
`/home/analog/opx_spike/bin/ngspice_v54`; private display under openbox).

- **`Netlist and Run`** (`logs/pa.txt` 1920x1080, `logs/pc.txt` 1366x768; lines `A`): one
  sentence in the Command window (`The netlist of tb_bandgap.sch lacks R12 on bandgap.sch:
  ...`); the run ends `Status: Ready` on green with `VBG 1.573`, `Icc 15.36u`; over the status
  bar `The netlist tb_bandgap.spice lacks R12 on bandgap.sch: ...`, four lines tall, inside
  the session window (lower edge 1075 of 1080, 763 of 768), partly under the design window;
  the Simulation Log's last lines hold the sentence, in view at three points measured along
  it at 1920x1080 and at two of three at 1366x768 (its start is under the design window
  there, as the reader found for the first cut).
- **F4, a campaign of two points** (lines `F`): the Campaign form's note holds the `campaign:`
  line first, before the run and after it, beside `2 of 2 done — 2 ran, 0 failed`; the form
  is 943x724 with its lower edge at 1031 of 1080 and 943x699 with its lower edge at 719 of
  768, no button out of view at either size (the note line wraps: asked width 603 in 943);
  one netlist sentence for the campaign. Campaign Results (667x768 and 667x690): the line
  above the table reads `The run written ...: 2 of 2 points ran, 0 failed. The netlist lacks
  R12 on bandgap.sch (a brace without its partner in ns): these points ran without it.`,
  wrapped inside the window (651 wide, asked 646), `Re-run Point` and `Close` in view.
- **F4, Export for Optimizer** (lines `X`): the LAST line in the Command window is `ase:
  Export for Optimizer: the netlist lacks R12 on bandgap.sch (a brace without its partner in
  ns): the exported circuit is without it. Correct the value, save the sheet and export
  again.`
- **F1, a NEW xschem** (`logs/pb.txt` 1920x1080, `logs/pd.txt` 1366x768: a second process on
  the run directory the first one left; this xschem has written no netlist: its count of
  netlist sentences stays 0). At the opening, before the run directory is set, no line (the
  default run directory holds no netlist). Once the session's run directory is the one with
  the netlist: the line stands. `Simulation > Run` (no netlist): `Status: Ready` on green,
  `VBG 1.573`; the sentence over the status bar (four lines, inside the window), at the end
  of the Simulation Log (in view), and in the Command window.
- **F1, another netlist of the same sheet between** (lines `2`, `3`): Shift-N in the design
  window at the top writes the design window's own netlist (382 bytes, no comment); the
  session's netlist is untouched (14274 bytes, the comment, no `XR12` line); `Run` again:
  the same three places say the sentence.
- After the last change of the pass (the session's netlist file is named without making
  its folder) the new-xschem rehearsal was run again at both sizes (`logs/pb2.txt`,
  `logs/pd2.txt`): the same three places say the sentence at both `Run`s, `VBG 1.573`.
- **The run key** (`logs/pe.txt`, lines `K`: Ctrl+Alt+Shift+R in the design window, a new
  xschem on that run directory): it is `Netlist and Run`: one netlist sentence in the
  Command window, `Status: Ready` on green, the line over the bar, the sentence at the end of
  the Simulation Log in view.
- **`Re-run Point`** (`logs/pf.txt`, lines `R`: a campaign of two points, Campaign Results,
  the first row, `Re-run Point`, in the session that ran the campaign): the point runs again
  (exit 0), one netlist sentence in the Command window (the netlist is written anew), the
  line stands over the status bar, and the line above the table still ends with the
  sentence. In a NEW xschem (`logs/pe.txt`, lines `R`) the Results window of the earlier
  campaign shows the same line from the campaign's deck, and `Re-run Point` is refused there
  with the product's own sentence (`this session has no campaign set up ...`): older, not
  this item's.
- In every one of these rehearsals the line over the status bar is partly under the design
  window (`covered-by(.x1.drw)`): the stacking the reader measured as older (issue 1989,
  Open 6). What is in front at the end of a run is the Simulation Log, whose last lines say
  it.

### Rows seen red first

The new rows were written before the code and run on the pass-1 build: without a display
`RESULT: 8 FAILED, 9 passed`, with one `RESULT: 13 FAILED, 9 passed` (`p2/red_pass1--nogui.log`,
`p2/red_pass1.log`). The new rows' answers there: NU12 `{no proc netlist_unworked_marker} {0 1
1}` (the old words stayed in the comment); NU13 `{1 3 0 1}` (three braces in the comment, the
other lines differ); NU14 `{}`; NU15 `{0 0 {}}`; NU16 `NOT-SHOWN` twice; NU17 the second
window `NOT-SHOWN` at its opening and the third window showing the sentence; NU18 `{0 0 0 0
0}`. Red there too for their new words: NU2a, NU2b, NU2c, NU4, NU8a, NU11.

### Runs on the last state

Each through `tests/headless/run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`. The
lists were derived from the two registration lists of `tests/run_regression.tcl` by name
(`p2/lists.txt`: the netlist, sky130, campaign, export, run and notice suites, the item's
family and the fences).

- `--nogui` (`p2/fam_nogui.log`): **39 of 39 PASS**: `test_ase_campaign_1462` (177),
  `test_ase_campaign_form_and_close_1966` (2), `test_ase_campaign_gui_1464` (78),
  `test_ase_campaign_relative_include_1929` (34), `test_ase_campaign_says_why_1947` (7),
  `test_ase_campaign_stop_and_front_1946` (18), `test_ase_campaign_stop_entries_1965` (9),
  `test_ase_campaign_supply_line_1967` (6), `test_ase_campaign_tick_needs_axis_1928` (3),
  `test_ase_campaign_while_running_1939` (13), `test_ase_core` (696),
  `test_ase_cosim_sentence_and_tran_wrap_1949` (8), `test_ase_number_readers_1941` (37),
  `test_ase_op_cards_on_edited_bench_1938` (26), `test_ase_optexport` (70),
  `test_ase_recreate_own_window_1933` (2), `test_ase_run_campaign_checks_1932` (5),
  `test_ase_run_key_1764` (4), `test_ase_saved_results_1705` (79),
  `test_ase_status_bar_says_it_1948` (8), `test_edited_sheets_say_it_1950` (12),
  `test_home_isolation` (123), `test_issue_stamp` (102), `test_netlist_holds_window_1924` (17),
  `test_netlist_keeps_selection_1923` (146), `test_netlist_unworked_line_said_1989` (17),
  `test_notice_in_log_and_status_field_1970` (3), `test_registered_banner_1626` (10),
  `test_run_says_stale_netlist_1969` (7), `test_sky130_fet_pin_voltage` (17),
  `test_sky130_geometry_cleanup`, `test_sky130_geometry_guards`, `test_sky130_model_bins`,
  `test_sky130_multiplier_shown_1943` (21), `test_sky130_res_series` (23),
  `test_sky130a_libmgr` (22), `test_startup_quiz` (419), `test_suite_watchdog_1403` (40),
  `test_unworked_text_said_1972` (15).
- display (`p2/fam_display.log`): **29 of 29 PASS**: `test_ase_campaign_form_and_close_1966`
  (25), `test_ase_campaign_form_follows_1940` (44), `test_ase_campaign_gui_1464` (164),
  `test_ase_campaign_relative_include_1929` (38), `test_ase_campaign_says_why_1947` (17),
  `test_ase_campaign_stop_and_front_1946` (38), `test_ase_campaign_stop_entries_1965` (30),
  `test_ase_campaign_supply_line_1967` (11), `test_ase_campaign_tick_needs_axis_1928` (10),
  `test_ase_campaign_while_running_1939` (22), `test_ase_cosim_sentence_and_tran_wrap_1949`
  (28), `test_ase_number_readers_1941` (59), `test_ase_op_cards_on_edited_bench_1938` (28),
  `test_ase_recreate_own_window_1933` (10), `test_ase_run_campaign_checks_1932` (25),
  `test_ase_run_key_1764` (18), `test_ase_saved_results_1705` (92),
  `test_ase_status_bar_says_it_1948` (48), `test_edited_sheets_say_it_1950` (33),
  `test_netlist_holds_window_1924` (133), `test_netlist_keeps_selection_1923` (159),
  `test_netlist_log`, `test_netlist_unworked_line_said_1989` (22),
  `test_notice_in_log_and_status_field_1970` (11), `test_run_says_stale_netlist_1969` (16),
  `test_sky130_geometry_guards`, `test_sky130_res_series` (34), `test_startup_quiz` (504),
  `test_unworked_text_said_1972` (18).
- No suite timed out or was skipped on either arm; the load average was about 15.
- Not run: the other registered suites of `src/ase_window.tcl` and `src/xschem.tcl` (the
  lists above are the ones whose names match the doors this pass touched), and the full
  regression, which is the driver's.
- the suite with the action log on (`--logdir`, `p2/s4_logdir.log`): `ALL PASS (22 checks)`;
  at `AUDIT_SCREEN=1366x768x24` (`p2/s4_1366.log`): `ALL PASS (22 checks)`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **Right netlists unchanged, after the last change**: `p1.tcl` again (184 sheets as SPICE
  with the unrepaired build and with this copy, `p2/p1_after.log`): every file the same once
  the probe's own folder names and the two trees' paths are masked; no netlist sentence for
  any of them.

### Gaps I know of (pass 2)

- NU18 reads the Campaign Results line's and the export line's WORDS from the file and that
  their procs ask; the two windows are driven in the user's form only.
- The cure the sentence names (Edit > `Make Editable`, `q`, File > `Save`, netlist again) was
  followed by hand by the second reader on the first cut (their F5) and not again in this
  pass; rows NU3 and NU11 follow it with `xschem setprop`.
- With `local_netlist_dir` on and no run directory of the session's own, the folder asked is
  the netlist folder as it was last set (see "What the driver must decide", 2). Not driven.
- The Campaign Results line asks the campaign's deck (`ase::campaign_deck_path`): results of
  a campaign whose deck was since written anew by another campaign follow the new deck.
- The file is read again whenever its time or size changes; a netlist of many megabytes is
  read once per change, at the next change of a status.
- A netlist in a form other than SPICE is read by the same reader (the marker is found; a
  continuation is joined only in SPICE's `*+` form).

### What the driver must decide (pass 2)

1. The Campaign Results line and the export's last line have no row that opens their window
   (NU18 reads their words and that their procs ask; both were driven in the user's form at
   both sizes): enough, or rows of their own.
2. `ase::ui::netlist_lacks_why` names the session's netlist file WITHOUT `ase::rundir` (which
   makes a run directory that is not there, and for the default folder can raise a box): so
   nothing is made at a window's opening. With `local_netlist_dir` on and no run directory
   of the session's own, the folder asked is the netlist folder as last set. Say if the
   exact folder of `ase::rundir` is wanted there.
3. (no longer open: `Re-run Point` and the run key were pressed at the end of the pass, see
   the user's form above.)
4. The user's: a run without a device ends `Status: Ready` on green; the count per cell or
   per placed device (issue 1989, Open 7 and 8).
5. Cards, by the rulings: other failing lines (`?`), `.subckt` lines, the design window over
   the notice after `Recreate` (issue 1989, Open 1, 2, 6).

## Pass 3

Repair pass on the reader's closing read of pass 2 (`/home/analog/gbs15/driver/verify8_X.md`,
section "Closing read of pass 2") and the driver's points, 2026-12-08 01:55 to 02:03 MST.
Copy `/home/analog/g8x`, not committed. Probes and logs: `/home/analog/gbs15/R8/X/p3/`,
`p3perf.tcl`, `p3x.tcl`, `logs/px.txt`. **Where this section differs from `## Pass 2`
(what the export asks, what the reader takes for a device, the suite's counts) this section
is the last state.**

**Procs changed in pass 3 (full names):** `netlist_unworked_read` (`src/xschem.tcl`),
`ase::ui::optexport` (`src/ase_window.tcl`: the five lines pass 2 put at its end). Nothing
else: `ase::ui::nocards_show`, `ase::ui::nocards_again`, `ase::ui::line_back`,
`ase::ui::line_stands`, `ase::ui::run_finished` and every C file are as pass 2 left them.
The quiz question `netlist-lacks-device-campaign`: its proof follows the export's new lines.
The suite: rows NU19 to NU22 added; NU18 lost its two looks into proc bodies (NU21 and NU22
read the windows).

### Point by point

- **C1 REPAIR (the export's last line).** `ase::ui::optexport` asks the deck it has just
  written (`[dict get $r dir]`, the first of `[dict get $r files]`) through
  `netlist_unworked_file_why <deck> export`, not the session's netlist file. Row NU21, both
  ways, through the menu's own proc with the folder dialog answered by the row: (1) the
  sheet made right in memory while the session's netlist file still lacks the resistor:
  the export is made, its deck holds no comment, the last line is not about a device; (2)
  the session's file right, the sheet with the stray brace: the deck holds the comment and
  the LAST line is the sentence. Red on the pass-2 build: `{1 0} 1 {1 1} {ase: Export for
  Optimizer: this session has unsaved changes; it was exported as currently shown}` (the
  false line in the first way, nothing in the second). In the user's form: `logs/px.txt`
  (`p3x.tcl`, 1920x1080: the start line, Launch ASE-L, Load State, a run directory that
  holds no netlist, Tools > `Export for Optimizer…`): the session has no netlist file before
  and after, the exported `tb_bandgap_ase.spice` holds the comment, one netlist sentence,
  and the Command window's LAST line is `ase: Export for Optimizer: the netlist lacks R12 on
  bandgap.sch (a brace without its partner in ns): the exported circuit is without it.
  Correct the value, save the sheet and export again.` (pass 2 said nothing there). The
  right export beside a bad session file was driven by the row only.
  The reader's side remark (the Campaign form's note still names the device after the value
  is corrected and saved, until `Run Campaign` writes the netlist anew) was not in the
  driver's points and is not changed: a Limits line in the issue file.
- **C2 REPAIR (the marker anywhere in a line).** `netlist_unworked_read` takes only a whole
  line of the writer's shape: a comment leader (`*`, `//`, `--`) and the marker and nothing
  before them, then `: <name> on <sheet>. Its line cannot be worked out: ...`; any other
  line that holds the words is no device (the stand-in answer `a device on its sheet` is
  gone). Row NU19: a right netlist with a user's own comment that holds the words, with a
  title line that holds them, and with the netlister's very words after a device on its
  line, each answers nothing; the netlist with the real comment answers its sentence. Red
  on the pass-2 build: the first two said `The netlist user.spice lacks a device on its
  sheet: ...`, the third `lacks R77 on x.sch`.
- **C3 NOT BUILT (the schematic window's short form at the run's end).** Not small in the
  time: `xschem::field_say` speaks in the window the editor is on, which at a run's end is
  not always the design's (the Waveforms window is one of the editor's windows and
  `ase::ui::run_finished` plots into it right after), and its row needs a run with a
  stand-in simulator, which this suite does not have. One Limits line in the issue file; a
  card.
- **C4**: no build; a Limits line (`local_netlist_dir`).
- **C5**: two Limits lines (a netlist written before this change runs in silence until it is
  written again; an included netlist is not read).
- **C6, the two rows.** NU22 opens Campaign Results on a campaign of two points on the disk
  (its index and its deck written by the row, the deck a copy of the netlist with the
  comment): the line above the table ends with the sentence and is wrapped inside the
  window; it still does after the session's netlist was written anew and right (the
  campaign's own deck is asked); with a deck that holds every device the words are gone.
  NU21 reads the export's last line. NU22 was NOT red on the pass-2 build (it reads what
  pass 2 built and no row read).
- **The driver's own point (what an asking costs).** `p3perf.tcl`, `p3/perf.log`, a netlist of
  5.3 MB (46000 device lines), load average about 10:

  | netlist | first asking (the file is read) | asked again, nothing moved | after its time moved (read again) |
  |---|---|---|---|
  | holds every device | 28.8 ms | 8.5 microseconds | 21.8 ms |
  | holds one comment | 56.1 ms | 4.7 microseconds | 42.6 ms |

  So a reading costs well over 5 ms, and the answer is remembered by the file's name, time
  and size, as pass 2 built it (`::netlist_unworked_seen`): `ase::ui::nocards_show` at a
  change of a status costs the three questions about the file (a few microseconds) unless
  the file moved. Row NU20 pins it: with the file's bytes changed and its time and size as
  they were the remembered answer comes; with its time moved the file is read again.
  `ase::ui::line_back` and `ase::ui::line_stands` are untouched; `ase::ui::nocards_show`
  holds nothing beyond what pass 2 put there.

### Runs on the last state

Each through `tests/headless/run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`.

- the suite: `--nogui` `ALL PASS (19 checks)`, display `ALL PASS (26 checks)`, `--logdir`
  `ALL PASS (26 checks)` (`p3/s2_arm*.log`); display at
  `AUDIT_SCREEN=1366x768x24` `ALL PASS (26 checks)` (`p3/s2_1366.log`). The new rows on the pass-2 build
  (`p3/red_pass2--nogui.log`, `p3/red_pass2.log`): `1 FAILED, 18 passed` (NU19) and `2 FAILED,
  24 passed` (NU19, NU21); NU20 and NU22 pass there (they pin what pass 2 built).
- **Right netlists unchanged**: `p1.tcl` once more (184 sheets as SPICE, the unrepaired build
  against this copy, `p3/p1_after.log`): every file the same with the probe's folder names
  and the two trees' paths masked; none holds the marker; no netlist sentence.
- display, the reader's suites (`p3/fam_display.log`): `test_unworked_text_said_1972` (18),
  `test_ase_op_cards_on_edited_bench_1938` (28), `test_ase_status_bar_says_it_1948` (48),
  `test_notice_in_log_and_status_field_1970` (11), `test_ase_campaign_says_why_1947` (17):
  5 of 5 PASS.
- `--nogui`, the five fences and two more (`p3/fam_nogui.log`): `test_issue_stamp` (102),
  `test_home_isolation` (123), `test_startup_quiz` (419), `test_ase_saved_results_1705` (79),
  `test_registered_banner_1626` (10), `test_ase_optexport` (70, the export's own suite),
  `test_unworked_text_said_1972` (15): 7 of 7 PASS.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Not run in this pass: the campaign suites and the rest of pass 2's family (the pass
  changed the reader's proc and the last five lines of the export's door).

### Gaps I know of (pass 3)

- C3 is not built (above).
- The reader's row list for Campaign Results also names "the buttons in view at 1366x768":
  NU22 reads that the line is wrapped inside the window, not where the buttons are; pass
  2's rehearsal measured them in view at both sizes (`logs/pa.txt`, `logs/pc.txt`).
- NU22's campaign is written on the disk by the row (index and deck); no simulator ran.
- An instance or sheet name that itself holds a brace or a quote is written in words with
  blanks in them; such a comment is read for the instance (blanks allowed) but not for a
  sheet name with a blank. Not driven.

### What the driver must decide (pass 3)

1. C3 as a card (the short form again in the schematic window at the run's end).
2. The Campaign form's note after the value is corrected and saved, before `Run Campaign`:
   it still names the device (the reader's remark under C1; not in the points): leave, or
   other words.
3. Cards as before: `local_netlist_dir` (C4), other failing lines, `.subckt` lines, the
   design window over the notice.

## Files changed (`git status --short`)

```
 M src/ase_window.tcl
 M src/callback.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1989-a-device-whose-netlist-line-cannot-be-worked-out-is-said-in-the-netlist-and-at-it.md
?? doc/claude/left_1915_batch/receipts/R8-X-fix.md
?? tests/headless/test_netlist_unworked_line_said_1989.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this pass.
The scratch workarea `/home/analog/gbs15/R8/X/wa` (18 MB) and `work/` are probe folders; the
driver may delete them.)
