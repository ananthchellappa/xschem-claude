# R15-P: a sentence said in the Command window while it is out of view is also said, short, where you look (issue 2321)

Item P of the fourth batch of the twelfth round. Builder's receipt, 17 December 2026. Base
`941fe1bf4`; the issue file's stamp names `87d1c663c` (the user's tree as it stands: `941fe1bf4`
is not yet an ancestor of `fluid-editing`). Probes, logs and pictures:
`/home/analog/gbs15/R15/P/`. Nothing is committed.

**Procs added:** `xschem::ciw_in_view`, `xschem::short_say` (`src/ciw.tcl`); `flat_netlist_short`,
`flat_netlist_file_why`, `replay_short_say` (`src/xschem.tcl`); `wviewer::logy_zero_short`
(`src/wave_viewer.tcl`).
**Procs changed:** `flat_netlist_say`, `replay_action_log_run`, `replay_runs_say`
(`src/xschem.tcl`: one call each, two in `replay_action_log_run`; no argument list changed);
`wviewer::zero_flush` (`src/wave_viewer.tcl`: one call); `ase::ui::netlist_lacks_why` (a form
`flat`, one line), `ase::ui::nocards_show` (one more cause, three lines) (`src/ase_window.tcl`).
`ase::ui::status_why`, `ciw_echo`, `wviewer::echo`, `ase::echo`, `xschem::notify` and
`xschem::field_say` are as they were. No C file changed; the copy was not built again.
**Other files:** `src/startup_quiz_bank.tcl` (three questions), `tests/run_regression.tcl` (one
line in each list), `tests/headless/test_short_line_where_you_look_2321.tcl` (new),
`doc/claude/issues/2321-*.md` (new), `doc/claude/issues/2195-*.md` and `1619-*.md` (one limit
sentence each).

## What is built

One proc, `xschem::short_say <short> ?-win <window>? ?-viewer <session>?`, says `<short>; see the
Command window` in ONE place, and only while `xschem::ciw_in_view` answers 0. Four doors call it
or stand beside it:

| door | proc | where the short form stands | the words, read off the running program |
|---|---|---|---|
| the flat netlist's warning | `flat_netlist_say` | the status line of the window that netlisted | `The flat netlist was written with a warning; see the Command window` |
| the same, in ASE-L | `ase::ui::nocards_show` (asked of the netlist file: `flat_netlist_file_why`) | the line over the session window's status bar, through the run and after it; the Simulation Log with the other notices | `The flat netlist s08_three_top.spice holds 3 warning lines: the comment lines in it that begin with ** flat netlist: (said in the Command window when the netlist was written).` (one line: `holds one warning line: the comment line in it that begins with ...`) |
| a log that was not replayed | `replay_action_log_run` | the status line of the window the editor is on | `The log was not replayed: it cannot be read; see the Command window` and `The log was not replayed; see the Command window` |
| the lines a replay did not carry out | `replay_runs_say` | the same | `The replay did not carry out 1 request; see the Command window` |
| the Waveforms window's curve that cannot be drawn | `wviewer::zero_flush` | that window's own status row, six seconds against the readout | `'z1' is not drawn; see the Command window` (several: `6 curves are not drawn; see the Command window`) |

### What was measured first (Today, the code before the change)

The user's start line (`./sky130A/run.sh <sheet> --norecent` from the copy's root, started in
place of the binary by `tests/headless/gated_xschem.sh`), a copy of the user's settings as HOME,
tabs on, a private Xvfb with openbox, 1366x768 and 1920x1080; the Tcl of `HEAD` as a share
directory (`/home/analog/gbs15/R15/P/base_share`, `XSCHEM_SHAREDIR`). Runner
`/home/analog/gbs15/R15/P/reh/run.sh`, probe `reh/sc/p.tcl`, logs `reh/logs/today_768.txt`,
`today_1080.txt`, `today2_768.txt`, `today2_1080.txt`. Menu entries were invoked by their labels;
the chooser of Tools > `Replay action log...` was answered by a stand-in (no person can press in
it off screen).

| door, as the user does it | Today, both sizes | built? |
|---|---|---|
| `Flat netlist` ticked, `Netlist` in the menu bar; the Command window as the start leaves it (lowest, the schematic window over its pane) | the pane alone; status line empty, nothing on the error output | yes |
| the same, Command window minimized or closed | the pane and the error output once; nothing in a window | yes |
| Tools > `Replay action log...`, a log whose line is held (`xschem netlist`) | the end sentence in the pane alone | yes |
| the same door, a log whose second line fails | **the Command window comes forward, in front of every window, also from closed** (issue 2252, `replay_stop_front`) | **no: measured as in view, left** |
| a sentence by `wviewer::echo`, Command window under the schematic window | the pane alone | yes, for the one sentence the card names |
| the same, Command window closed | the pane, and 25 characters of it in the red field of the status bar (`wviewer: 'z1' has no valu...`), the older fallback of `xschem::notify` | yes, as above |
| a sentence by `ase::echo` (tag `error`), Command window closed | the same fallback (`ase: a sentence of ASE-L'...`) | no: see "ASE-L's own" below |

**The card of seq 243 says the stopped replay's sentence is where nobody looks: on this code that
is no longer so** (the stop brings the Command window forward since issue 2252). Nothing was
built for the stop; `replay_short_say` is not called there.

**ASE-L's own sentences.** A line of a replay that ASE-L holds is already said over the session's
status bar (`ase::ui::replay_held_said` calls `ase::ui::door_refused`), a run refused under a run
brings the Command window forward (`ase::run_refuse`), a door of the session window that does
nothing says its sentence over the bar (`ase::ui::door_refused`), and a plot not made has its
short form (`ase::ui::plot_why`). What ASE-L got from this item is the flat netlist's line over
its status bar. Its other sentences are in the table at the end.

### "Out of view": what the proc can tell

Driven on the display arm (row `P2321-V1`) and in the user's form (52 lines of the rehearsal logs
where the probe's own measure of the pane and the proc's answer stand side by side: no
disagreement):

| state | answer | driven |
|---|---|---|
| the pane closed (the window withdrawn) | out of view | yes |
| the window minimized | out of view | yes (openbox) |
| the pane open, a window of xschem above it over a part of the pane | out of view | yes |
| the window lowered but clear of every window | in view | yes |
| in front | in view | yes |
| a window of another program over the pane | in view (cannot be told) | no |
| the window on another workspace | in view (cannot be told) | no |
| no Command window at all (`--nolog`), no display | nothing is said short; the older ways stand | yes (row `P2321-N5`) |

### Where the short line is on the screen, and how long it stands

Pictures looked at: `/home/analog/gbs15/R15/P/reh/shots/after_768_A1.png`,
`after_1440_A1.png`, `fit_768_A1.png`, `fit_1080_A1.png`. Logs `reh/logs/after_768.txt`,
`after_1080.txt`, `after_1440.txt`, `fit_768.txt`, `fit_1080.txt`.

| screen | the schematic window | its status line (the short form) |
|---|---|---|
| 1366x768, the user's window places | 1307x1040+51+30 | rows 1099 to 1120 of 768: PAST the screen's lower edge |
| 1920x1080, the user's window places | 1307x1040+605+30 | rows 1099 to 1120 of 1080: PAST the screen's lower edge |
| 2560x1440, the user's window places | 1307x1040+844+183 | rows 1252 to 1273: whole on the screen, the words whole |
| 1366x768, the window sized to the screen by the probe | 1300x640+20+20 | rows 689 to 710: whole, the words whole |
| 1920x1080, the window sized to the screen by the probe | 1300x940+300+20 | rows 989 to 1010: whole, the words whole |

The label lies over no button and no field of its window at any size (read from the widgets'
places), no window was raised, none was made, the keyboard stayed where it was.

**ASE-L in the user's form** (not driven by the reader of issue 2247; the scratch sheet is a
library of the throwaway HOME through a personal `library.defs` there, nothing of the tree):
`Flat netlist` ticked, Tools > `Launch ASE-L`, Simulation > `Netlist and Run` (the simulator is
the copy `/home/analog/gbs15/R9/simbin/ngspice`, two threads; the run ends well in about two
seconds). Logs `reh/logs/ase_768.txt`, `ase_1080.txt`; picture `reh/shots/ase_768_D1.png`, looked
at.

| screen | the line over the ASE-L status bar | after the cure (`Flat netlist` unticked, `Netlist and Run` again) |
|---|---|---|
| 1366x768 | the sentence, right after the press and after the run; 1047x46 at 318,689 in the session window 1047x546+317+162: on the screen, over no button; the Simulation Log in front says it too | gone |
| 1920x1080 | the same; 1047x46 at 872,1001 in the session window 1047x546+871+474: on the screen, over no button | gone |

**The Waveforms window's row in the user's form** (added after the first whole pass; logs
`reh/logs/noise_768.txt`, `noise_1080.txt`, and `noise_768_long.txt`, `noise_1080_long.txt` for
the first wording; pictures `reh/shots/noise_768_E2.png`, `noise_1080_E2.png` and the same with
`_long`, the rows cut out as `*_row.png`, looked at). The user's start line, Tools > `Launch
ASE-L`, a noise analysis with its contributors and one plotted output put into the session by the
session's own procs (`ase::session_update`, `ase::ui::populate`; NOT by the forms), Simulation >
`Netlist and Run` on the scratch bench (its source given `ac 1`), the Waveforms window comes up
with the run's logarithmic strip; then the share `onoise_r.x1.r1_1overf` (zero at every
frequency) put on that strip by `wviewer::add_trace` (NOT by a hand's gesture), the Command
window lowest under the schematic window.

| screen | the Waveforms window | the row, first wording (`... is not drawn on this logarithmic Y (no value above zero); see the Command window`) | the row, as built now |
|---|---|---|---|
| 1366x768 | 683x652+60+60 | words 1020 wide in a row 683 wide: **cut after `(no value`, the pointer at the Command window not seen** | `Plot: single    'onoise_r.x1.r1_1overf' is not drawn; see the Command window`: words 653 wide, whole |
| 1920x1080 | 960x918+60+60 | words 1020 wide in a row 960 wide: **cut inside `see the Command w`** | the same words, 653 wide in a row 960 wide, whole |

The row lies over no button of its window and is whole on the screen at both sizes (rows 741 to
765 of 768; 1007 to 1031 of 1080). Seven seconds later, with nothing pressed, the row still reads
the short form (the six seconds are its time against the pointer's read-out; it goes at the
row's next word or at an edit that takes an undo point). This is why the short form was cut
down to the curve's name and `is not drawn`: see F4.

**Time and memory** (`/home/analog/gbs15/R15/P/timing.tcl`, the proc's own text in a tclsh): a
netlist of 23 MB with 50,000 such comment lines: the first question 0.16 s, every later one
while the file is as it was 3 microseconds; the tclsh's peak 78 MB. Before the change the file
was not read for this.

### Rows, and how each was seen red

`tests/headless/test_short_line_where_you_look_2321.tcl`, registered in `hcases` and `dcases`
before `test_no_untitled_litter`. Red first: the same suite file run with the Tcl of `HEAD` as
share directory (`BASE=1 run1.sh`, logs `/home/analog/gbs15/R15/P/logs/base_*`).

| arm | before the change | after |
|---|---|---|
| `--nogui` | 6 FAILED (1 passed) | ALL PASS (7 checks) |
| display | 17 FAILED (5 passed) | ALL PASS (22 checks) |
| `--logdir` | 16 FAILED (4 passed) | ALL PASS (20 checks) |

(The figures are of the suite as it stands at the end, logs `logs/ybase_*` and `logs/y_*` of the
last pass; an earlier state of it, without the group `P2321-S`, had 20 and 18 checks.)

Red before for the behaviour: `P2321-F1` (under and closed: the status line was not written),
`F3`, `R1`, `R2`, `R3`, `W1`, `S1` (a session window and its Waveforms window on the fixture
`tests/headless/data/noise_zero_shares_2208.raw`: the row of the real window is read, and that
its words up to `see the Command window` fit a window 683 wide), `A1`, `A2`, `N5`. Red before only because the proc is new:
`N1` to `N4`, `V1`, `F4`, `W3`. Green before and after (controls): `F2` (a held line of other
words stays), `R4`, `W2` and `S2` (the Command window in front: nothing written; `S2` also holds that an edit
which takes an undo point takes the short form off the row), `N6`. **Two rows were red on the
repaired code while I wrote them, and both were my row's fault, not the product's:** `S2` first
expected the second curve's adding to take the first short form off (it does not:
`wviewer::add_trace` takes no undo point; the row now calls `wviewer::push_undo` as a hand's edit
does); the fit part of `S1` was not seen red by itself in the suite (the cut it guards was seen
in the user's form, the table above).
Skips read: `--nogui` skips `P2321-V`, `F`, `R`, `W`, `S` and `A2` (no display); `--logdir` skips
`N5` and `N6` (that run has a display and a Command window). On the plain display arm the suite
makes the Command window itself (the arm starts with `--nolog`) and destroys it at its end.

## Choices of mine that no card spells out (each a confirm card)

1. **Asked:** when is the short form said. **Chosen:** only while the Command window's pane is
   out of view as far as the program can tell, as the card of seq 243 words it. **The other
   option:** always, as `xschem::field_say` (issue 1970) and issue 2276's line do; it would also
   cover a window of another program over the pane and another workspace. **Undo:** take the line
   `if {[xschem::ciw_in_view]} { return {} }` out of `xschem::short_say` (rows `F1` front, `R4`,
   `W2` then turn).
2. **Asked:** a part of the pane under a window. **Chosen:** out of view, whichever part.
   **The other option:** only when the pane's last line is covered. **Undo:** the rectangle test
   in `xschem::ciw_in_view`.
3. **Asked:** how the line gets into the schematic window's status line. **Chosen:** the
   editor's held line, polite (`xschem statusmsg -hold -polite -win`), as issue 2276's and issue
   2011's lines: a held line of other words stays, nothing is written with something in hand.
   **The other option:** not polite (it always writes, over a held sentence). **Undo:** drop
   `-polite` in `xschem::short_say`.
4. **Asked:** how long the line stands and what removes it. **Chosen:** the place's own rule and
   no timer of mine: the editor's reading time, then the next click, the next line of the editor
   or a move of the pointer; on the Waveforms window's row six seconds against the readout
   (`wviewer::status_hold_ms`), then the row's next word or the viewer's next edit. **The other
   option:** a line that stands until a click on it. **Undo:** none needed.
5. **Asked:** "in ASE-L's status bar". **Chosen:** a standing notice asked of the session's
   netlist FILE (one more cause in `ase::ui::nocards_show`, the house's one way; it is up when
   `Netlist and Run` turns the status to `Running` and stands through the run), whether or not
   the Command window is in view. **The other option:** a short form at the moment of the
   netlist only; it goes at once when the run starts. **Undo:** the three lines of issue 2321 in
   `ase::ui::nocards_show` and the one line in `ase::ui::netlist_lacks_why`.
6. **Asked:** the words. **Chosen:** `The flat netlist was written with a warning` (`warnings`
   for more than one sentence), not a count of places; `The replay did not carry out <n>
   request(s)` (the door's count holds a hand's own refused request too, so not "lines"); `The log was not replayed`. **The other option:** the sentence's own
   first words, clipped. **Undo:** `flat_netlist_short`, the three literals in `src/xschem.tcl`.
7. **Asked:** with no Command window at all (`--nolog`). **Chosen:** nothing short (nothing was
   said in the Command window, and most suites start that way). **The other option:** the short
   form without its pointer. **Undo:** the second line of `xschem::short_say`.
8. **Asked:** which window, for the replay door. **Chosen:** the window the editor is on when the
   sentence is said. **The other option:** the window the door was pressed in. **Undo:** give
   `replay_short_say` the door's window and pass it on as `-win` (the door notes the window it
   was pressed in in `replay_action_log_run`).
9. **Asked:** the stop at the log's quit line and the log whose first bytes cannot be set
   aside. **Chosen:** not built (not driven). **The other option:** the same one call each.
   **Undo:** nothing to undo; to build, one `replay_short_say` after each of the two `ciw_echo`
   lines in `replay_action_log_run`.

## Gaps I know of

- **Not driven in the user's form** (their start line, keys and clicks): the Waveforms window's
  row was read there after a real noise run, but the analysis was put into the session by the
  session's own procs and the curve was added by `wviewer::add_trace`, not through the Choose
  Analyses form and not by a hand's gesture; the form for several curves (`6 curves are not
  drawn`) was read in the suite only; a log that cannot be read and a log that is not the
  one its line names (suite only); a separate schematic window with tabs off; a second ASE-L
  session window on the same bench; a design in a tab that is not in view; a campaign; ASE-L's
  Netlist > `Recreate`; the netlist shown in a text window (`show`); the Command window under
  another program's window or on another workspace (cannot be made off screen).
- **ASE-L was driven on a scratch bench of three resistors**, not on the user's `tb_bandgap`
  with `ngspice_state1` (its flat netlist was not tried; whether the flatten step says a
  sentence for it is not known).
- **Driven by menu invoke, not by clicks**: every menu entry of the rehearsal; the replay door's
  chooser was a stand-in.
- **One key further on** was read, not pressed: the short form writes the status line (or the
  Waveforms window's row) and nothing else: no undo step, no selection, no line in the session
  log (the logs of the rehearsal, `/home/analog/t15/p/Xschem.log*` while they stood, held no
  `statusmsg` line: a log given again is as before).
- The Campaign form's note, Campaign Results and Export for Optimizer do not say the flat
  netlist's line.
- `doc/claude/TEST_LESSONS.md` was not added to.

## Findings

### F1 MEDIUM, older (issue 2276 measured the same): in the saved window places on a screen of 1080 lines or fewer the schematic window's status line is past the screen's lower edge

The settings' window place is 1307x1040; on 1366x768 and on 1920x1080 the foot of the window,
with the status line, is off the screen (`after_768.txt`, `after_1080.txt`, the picture
`after_768_A1.png`). Every short form said there (this item's, and those of issues 1970, 1988,
2174, 2276) is then not in view. On 2560x1440, and with the window sized to the screen, it is
whole. Cure's size: a window that is restored larger than the screen could be cut to the screen
at start (a few lines where the geometry is restored; a designer would notice). Not built.

### F2 LOW, a paper: the card of seq 243 describes a state the code no longer has

Since issue 2252 a replay that stops brings the Command window forward. See "What was measured
first".

### F3 LOW, older, a paper: issue 1619's Open 4 says "`ciw_echo` no-ops" with the pane closed

It writes into the withdrawn pane (the header of `src/ciw.tcl` says so). I added one sentence to
that item and left its words.

### F4 MEDIUM, mine, cured: the first wording of the Waveforms window's short form was cut before the words that point at the Command window

Found by the rehearsal in the user's form after the first whole pass (the suite's rows read the
label's text, which was whole, so they were green over it). At 683 and at 960 wide the row cut
`'onoise_r.x1.r1_1overf' is not drawn on this logarithmic Y (no value above zero); see the
Command window` before or inside its last words. Cure: `wviewer::logy_zero_short` now says
`'<name>' is not drawn` (or `<n> curves are not drawn`); the cause and the cure are in the whole
sentence. A name longer than 24 characters is clipped in its middle (twelve first, nine last:
the end tells one share of a device from another; row `P2321-N4`). The measured name has 21
characters and takes 653 of 683; a name of 24 was not measured there (by the font's average it
takes about 680). Row `P2321-S1` holds the fit at 683 wide with the fixture's name. **The other option:**
the longer form where the row is wide enough, the short one otherwise (one `font measure` in
`wviewer::zero_flush`); not built. A window dragged narrower than about 650 still cuts the end.

## What the driver must decide

1. Choice 1 (only while out of view, or always).
2. Choice 5 (the standing line over the ASE-L status bar).
3. F1 (the status line off the screen in the saved window places): a card, or leave.
4. F4 (the Waveforms window's short form no longer names the cause): keep the short words, or a
   longer form where the row is wide enough for it.

## Join

- `src/ase_window.tcl`: my lines are inside `ase::ui::netlist_lacks_why` (right after `set nlf`)
  and `ase::ui::nocards_show` (after the `unw` block, before `variable lackswas`); nothing of the
  transient form. `src/ase.tcl`, `src/callback.c`, `src/opa*.tcl`: not touched.
- `src/startup_quiz_bank.tcl`: three questions under the topic `Refusals in the status line`
  (then five of six), placed after `refused-quit-line-goes-at-apply`, before the comment `# Issue
  1994.`: `flat-netlist-warning-short-line`, `replay-lines-not-carried-out-short-line`,
  `short-line-not-with-command-window-in-view` (false: the bank's share of false statements).
- `tests/run_regression.tcl`: `"headless/test_short_line_where_you_look_2321" \` before
  `"headless/test_no_untitled_litter"]` in both lists.
- The suite sources `tests/headless/ase_rows_lib.tcl` and stands in for nothing; it calls
  `ciw_create` on the display arm where the run has no Command window.

## What I searched before building (kept questions)

`doc/claude/issues/0659-*.md` (a covered Command window reaches no visible sink: open since
August; its file says to build no stacking test "before that ruling comes back"; the ruling it
waited for is issue 1970's second choice of 7 December, "The schematic window's own status field
says it too", built there for named doors), `0660`, `1619` (Open 4 a written limit; Open 5 and the
owed entry are the user's: the menu wording and where a replay runs, neither touched), `2195`,
`2247`, `2175`, `2123`, `2276`, `2252`. `tests/headless/owed.sh show` could not be read under
`sh` (it needs bash: `Bad substitution`); I did not run it another way. No mark `THE RULING IS
STILL THE USER'S` or `for me` in those files.

## About my own runs

- **How every start was made:** `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3
  env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private ...`, one process tree at a time, the
  suites through `tests/headless/run_suites.sh` (runner `/home/analog/gbs15/R15/P/run1.sh`, logs
  `/home/analog/gbs15/R15/P/logs/`), the user's form through `tests/headless/gated_xschem.sh`
  (runner `reh/run.sh`), `TMPDIR=/home/analog/t15/p`. No bare `./src/xschem`, nothing on the
  user's screen, no `kill`, no commit, no sub-agent, no full regression.
- **The guard:** it never waited until 05:58; in the runs after that it waited seven times, 600 s in
  all (`logs/waits.log`: six of 60 s, one of 180 s). In the starts of the user's form it never
  waited (`reh/logs/waits.log` is empty).
- **`/tmp/Xschem.log*`:** no start of mine wrote one. The newest there before my first start was
  `16 22:30:27 /tmp/Xschem.log.7`; it was the newest at every later check and at the end.
- **Autosave files** (`*~.sch`, `*~.sym`) in the copy: 0 at the start, 0 at the end.
- **TMPDIR:** the session logs my starts in the user's form wrote there (`Xschem.log`,
  `Xschem.log.1` and so on) were removed by their full paths; the folder is empty at the end.
- **The simulator:** only the copy `/home/analog/gbs15/R9/simbin/ngspice`, started by ASE-L in the
  rehearsal (two threads, runs of about two seconds, in the throwaway HOME).
- **Product files edited after a whole pass, and what was run again:** a comment in `src/ciw.tcl`
  (then the pass `close.sh`, 17 of 17); the words of `wviewer::logy_zero_short` (then the pass
  `last2.sh`, 21 of 21: the suite on three arms, the suites of issues 2208, 2335, 2147, 2276 and
  1970, `test_wave_grid`, `test_startup_quiz` on two arms, `test_registered_banner_1626`,
  `test_issue_stamp`, `test_home_isolation`, `test_no_untitled_litter`); the middle clip of a
  long name in the same proc (then the pass `last3.sh`: the suite on three arms, 22, 20 and 7 checks, and red on the unrepaired
  Tcl on the same three, 17, 16 and 6 failed; the suites of issues 2208, 2335 and 2147,
  `test_wave_grid` and `test_startup_quiz` on two arms, `test_registered_banner_1626`,
  `test_issue_stamp`, `test_no_untitled_litter`: 16 of 16 pass).
- **Not run:** the full regression; `tests/headless/owed.sh show` (it needs bash); the suites of
  the table below were not all run again after the two last edits of `wviewer::logy_zero_short`
  (only those named above, the ones that read `src/wave_viewer.tcl` or the bank).
- **Time:** started 05:09:17 on 17 December; the last run ended 06:27:00, the papers a few minutes later: about 80
  minutes by the clock, ten of them the guard's waits.

Checks counted `PASS` in the pass `final.sh` (the suite's own row is of the last pass):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_short_line_where_you_look_2321` | 7 | 22 | 20 |
| `test_flat_netlist_param_scan_2175` | 182 | 175 | 176 |
| `test_replay_says_refused_run_lines_2195` | 2 | 11 | 11 |
| `test_replay_end_sentence_names_each_kind_2299` | 6 | 6 | 6 |
| `test_ciw_names_waveforms_window_2123` | 1 | 5 | 5 |
| `test_dp_refused_short_2276` | 4 | 27 | - |
| `test_notice_in_log_and_status_field_1970` | 3 | 11 | - |
| `test_noise_spectra_log_y_2208` | 11 | 34 | - |
| `test_netlist_unworked_line_said_1989` | 19 | 26 | - |
| `test_ase_notice_asked_at_netlist_2126` | 2 | 10 | - |
| `test_one_level_netlist_says_it_2094` | 15 | 25 | - |
| `test_netlist_lacks_said_at_run_end_2011` | 4 | 15 | - |
| `test_wave_selected_to_schematic_2335` | 62 | 133 | - |
| `test_replay_holds_editor_simulate_and_netlist_2298` | 2 | 13 | 13 |
| `test_replay_door_1619` | 63 | 65 | 65 |
| `test_put_down_selects_2303` | 27 | 127 | 431 |
| `test_replay_door_asks_once_over_unsaved_work_2240` | 7 | 44 | 54 |
| `test_log_writes_name_once_2254` | 9 | 10 | 10 |
| `test_edited_sheets_say_it_1950` | 12 | 33 | - |
| `test_ase_way_home_sentence_comes_down_2127` | 2 | 16 | - |
| `test_sel_away_short_form_2236` | 6 | 44 | - |
| `test_more_sentences_in_status_line_1988` | pass | pass | - |
| `test_ase_log_seam_0207` | skipped by the launcher | 49 | - |
| `test_noise_run_plots_2147` | 64 | 88 | - |
| `test_issue_stamp` | 102 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_startup_quiz` | 816 | 901 | - |
| `test_ase_saved_results_1705` | 85 | - | - |
| `test_registered_banner_1626` | 10 | - | - |
| `test_wave_grid` | 525 | 782 | - |
| `test_no_untitled_litter` | 30 | 31 | - |


## Every other caller (the table)

A scan of `src/*.tcl` (`/home/analog/gbs15/R15/P/callers.tcl`, its output `callers_after.tsv`,
the rows below `cand.tsv`): every proc that calls `ciw_echo`, `wviewer::echo`, `ase::echo`,
`xschem::notify`, `replay_say` or `ase::ui::replay_held_said` on a line tagged `error` or `note`,
or with words of a refusal on the line. It reads each proc's own text: a short form said by the
caller is not seen (most of `src/ase.tcl`: the session window's door says it), and a sentence
built in another proc is not seen (`wviewer::zero_flush` is not in it).

| file | procs that say such a sentence | of them with a way in view in the same proc | with none |
|---|---|---|---|
| `src/action_registry.tcl` | 2 | 2 | 0 |
| `src/alt2_toggle_view.tcl` | 1 | 1 | 0 |
| `src/ase.tcl` | 37 | 1 | 36 |
| `src/ase_window.tcl` | 87 | 14 | 73 |
| `src/ciw.tcl` | 2 | 0 | 2 |
| `src/cmdmode.tcl` | 2 | 0 | 2 |
| `src/property_form.tcl` | 11 | 9 | 2 |
| `src/wave_viewer.tcl` | 72 | 4 | 68 |
| `src/xschem.tcl` | 54 | 30 | 24 |

| file | proc | sites | tags | a way in view in the same proc |
|---|---|---|---|---|
| action_registry | `export_selection` | 1 | error | alert_, xschem statusmsg |
| action_registry | `export_not_written` | 1 | error | xschem statusmsg |
| alt2_toggle_view | `alt2_toggle_view` | 7 | error | xschem::field_say |
| ase | `ase::plot_dest_default` | 1 | error | none seen |
| ase | `ase::plot_after_sim_default` | 1 | error | none seen |
| ase | `ase::sim_features_at` | 1 | error | none seen |
| ase | `ase::sim_capabilities_path` | 1 | error | none seen |
| ase | `ase::variant_frame` | 1 | error | none seen |
| ase | `ase::cosim_shim_notes` | 1 | error | none seen |
| ase | `ase::sim_load_conf` | 1 | error | none seen |
| ase | `ase::probe_report` | 2 | note,error | none seen |
| ase | `ase::ckpt_report` | 1 | note | none seen |
| ase | `ase::run_precheck` | 4 | error,note | none seen |
| ase | `ase::preflight_notes` | 3 | error,note | none seen |
| ase | `ase::preflight_fix_includes` | 6 | error,note | none seen |
| ase | `ase::include_blocked_said` | 1 | - | none seen |
| ase | `ase::preflight_commit_both` | 2 | note | none seen |
| ase | `ase::preflight_fix_all` | 3 | error,note | none seen |
| ase | `ase::preflight_fix_session` | 1 | note | none seen |
| ase | `ase::preflight_session_commit` | 2 | - | none seen |
| ase | `ase::preflight_gate` | 29 | error | none seen |
| ase | `ase::op_cards_capture` | 7 | error | none seen |
| ase | `ase::edited_elsewhere_say` | 1 | note | none seen |
| ase | `ase::with_design_current` | 1 | error | none seen |
| ase | `ase::netlist` | 1 | error | none seen |
| ase | `ase::run_refuse` | 1 | note | ase::run_ciw_raise, ase::ui::ciw_front |
| ase | `ase::run_deck` | 6 | error | none seen |
| ase | `ase::run_done` | 5 | error,note | none seen |
| ase | `ase::cosim_supply_say` | 1 | error | none seen |
| ase | `ase::attach_dbs` | 2 | error,note | none seen |
| ase | `ase::cosim_scope_for_f1` | 1 | note | none seen |
| ase | `ase::open_state` | 2 | error | none seen |
| ase | `ase::design_of_current` | 1 | error | none seen |
| ase | `ase::no_session_notice` | 3 | error | none seen |
| ase | `ase::plot_mode_for_current` | 2 | - | none seen |
| ase | `ase::show_in_browser_for_current` | 9 | error,note | none seen |
| ase | `ase::window_number_for_current` | 1 | error | none seen |
| ase | `ase::campaign_run` | 2 | error | none seen |
| ase | `ase::campaign_rerun` | 2 | - | none seen |
| ase | `ase::stimuli_nvec` | 7 | error,note | none seen |
| ase_window | `ase::ui::delete_selection` | 1 | - | none seen |
| ase_window | `ase::ui::bus_saves_say` | 2 | error | none seen |
| ase_window | `ase::ui::sod_case_mode` | 1 | - | none seen |
| ase_window | `ase::ui::temp_commit` | 1 | error | none seen |
| ase_window | `ase::ui::fit_layout` | 1 | error | none seen |
| ase_window | `ase::ui::fit_height` | 1 | error | none seen |
| ase_window | `ase::ui::add_variable_ok` | 2 | error | none seen |
| ase_window | `ase::ui::variable_editor_ok` | 1 | error | none seen |
| ase_window | `ase::ui::output_editor_ok` | 2 | error | none seen |
| ase_window | `ase::ui::select_on_design` | 3 | error | none seen |
| ase_window | `ase::ui::sod_drop` | 1 | error | none seen |
| ase_window | `ase::ui::sod_end` | 5 | error | raise_activate_toplevel |
| ase_window | `ase::ui::sod_click` | 4 | error | none seen |
| ase_window | `ase::ui::sod_up` | 3 | - | none seen |
| ase_window | `ase::ui::sod_rect` | 5 | error | none seen |
| ase_window | `ase::ui::sod_terminal_pick` | 9 | - | none seen |
| ase_window | `ase::ui::sod_unqueue` | 1 | - | none seen |
| ase_window | `ase::ui::dp_unqueue` | 1 | - | none seen |
| ase_window | `ase::ui::repair_currents` | 2 | - | none seen |
| ase_window | `ase::ui::dp_finish` | 7 | error | ase::ui::plot_why |
| ase_window | `ase::ui::dp_opened_close` | 1 | - | none seen |
| ase_window | `ase::ui::pd_click` | 2 | error | none seen |
| ase_window | `ase::ui::pd_end` | 2 | - | none seen |
| ase_window | `ase::ui::pd_finish` | 8 | error | ase::ui::plot_why |
| ase_window | `ase::ui::plot_difference` | 4 | error | none seen |
| ase_window | `ase::ui::annot_ensure_loaded` | 2 | error | none seen |
| ase_window | `ase::ui::annot_apply` | 2 | error | none seen |
| ase_window | `ase::ui::open_viewer` | 1 | error | none seen |
| ase_window | `ase::ui::sel_away_unread_say` | 1 | error | none seen |
| ase_window | `ase::ui::sel_away_say` | 2 | error | none seen |
| ase_window | `ase::ui::rsave_replay` | 2 | error | none seen |
| ase_window | `ase::ui::edit_variable_first` | 1 | - | none seen |
| ase_window | `ase::ui::edit_output_first` | 1 | - | none seen |
| ase_window | `ase::ui::edit_analysis_first` | 1 | - | none seen |
| ase_window | `ase::ui::chana_show` | 1 | error | none seen |
| ase_window | `ase::ui::chana_ok` | 3 | error | none seen |
| ase_window | `ase::ui::chana_stale_close` | 1 | error | ase::ui::door_refused |
| ase_window | `ase::ui::nz_traced` | 1 | error | none seen |
| ase_window | `ase::ui::chana_options` | 1 | error | none seen |
| ase_window | `ase::ui::chana_x_add` | 2 | error | none seen |
| ase_window | `ase::ui::chana_x_ok` | 2 | error | none seen |
| ase_window | `ase::ui::setup_dialog` | 1 | error | none seen |
| ase_window | `ase::ui::setup_add` | 1 | error | none seen |
| ase_window | `ase::ui::setup_ok` | 2 | error | none seen |
| ase_window | `ase::ui::matrix_dialog` | 1 | error | none seen |
| ase_window | `ase::ui::meas_tpl_ok` | 1 | error | none seen |
| ase_window | `ase::ui::design_ok` | 2 | error | none seen |
| ase_window | `ase::ui::rundir_refuse` | 1 | error | its own form's status label (`$w.status configure -text`): in view (corrected in the repair pass: the scan did not know that way) |
| ase_window | `ase::ui::incdlg_add_ok` | 1 | error | none seen |
| ase_window | `ase::ui::gopt_ok` | 2 | error | none seen |
| ase_window | `ase::ui::opt_refused` | 1 | error | none seen |
| ase_window | `ase::ui::listdlg_edit_first` | 1 | - | none seen |
| ase_window | `ase::ui::listdlg_ok` | 2 | error | none seen |
| ase_window | `ase::ui::listdlg_delete` | 1 | - | none seen |
| ase_window | `ase::ui::save_all_report_discard` | 1 | - | none seen |
| ase_window | `ase::ui::do_load_state_from` | 1 | error | none seen |
| ase_window | `ase::ui::save_state_ok` | 2 | error | ase::ui::confirm |
| ase_window | `ase::ui::do_save_state_as` | 7 | error | none seen |
| ase_window | `ase::ui::door_refused` | 1 | error | ase::ui::refusal_ciw_front, ase::ui::set_status, ase::ui::status_front, ase::ui::status_why |
| ase_window | `ase::ui::show_log` | 2 | error | none seen |
| ase_window | `ase::ui::do_netlist_recreate` | 4 | note,error | ase::ui::ciw_front, ase::ui::door_refused, ase::ui::entry_refused, ase::ui::set_status |
| ase_window | `ase::ui::set_plot_dest` | 1 | error | none seen |
| ase_window | `ase::ui::set_plot_after_sim` | 1 | error | none seen |
| ase_window | `ase::ui::plot_params` | 1 | note | none seen |
| ase_window | `ase::ui::reload_undrawn` | 1 | error | none seen |
| ase_window | `ase::ui::evaluate_outputs` | 2 | error | none seen |
| ase_window | `ase::ui::plot_outputs` | 7 | error,note | none seen |
| ase_window | `ase::ui::auto_plot` | 8 | error | ase::ui::plot_why |
| ase_window | `ase::ui::run_finished` | 4 | error,note | ase::ui::set_status |
| ase_window | `ase::ui::repair_apply` | 1 | error | none seen |
| ase_window | `ase::ui::repair_confirm_ok` | 1 | error | none seen |
| ase_window | `ase::ui::run_for_current` | 2 | - | none seen |
| ase_window | `ase::ui::no_session_said` | 1 | error | none seen |
| ase_window | `ase::ui::replay_held_said` | 1 | note | ase::ui::door_refused |
| ase_window | `ase::ui::replay_run_held` | 1 | - | none seen |
| ase_window | `ase::ui::run_for_window` | 3 | error | PER SENTENCE (corrected in the repair pass): the editor is busy, and a campaign's refusal: `ase::ui::ciw_front`, in view; no session (`ase::no_session_notice`): NONE until the repair pass, now the short line; `could not switch to the design window`: none (Limits) |
| ase_window | `ase::ui::optexport` | 3 | note | ase::ui::entry_refused, ase::ui::kept_refusal |
| ase_window | `ase::ui::do_run_existing` | 2 | note | none seen |
| ase_window | `ase::ui::do_stop` | 4 | - | none seen |
| ase_window | `ase::ui::conv_ok` | 1 | error | none seen |
| ase_window | `ase::ui::remedy_apply` | 1 | error | none seen |
| ase_window | `ase::ui::camp_ok` | 1 | error | none seen |
| ase_window | `ase::ui::camp_axis_editor` | 1 | error | none seen |
| ase_window | `ase::ui::camp_axis_ok` | 1 | error | none seen |
| ase_window | `ase::ui::runquit_say_stopped` | 1 | - | none seen |
| ase_window | `ase::ui::camp_busy_line` | 1 | error | ase::ui::status_why |
| ase_window | `ase::ui::camp_run` | 2 | error | ase::ui::ciw_front, ase::ui::door_refused, ase::ui::entry_refused, ase::ui::set_status |
| ciw | `ciw_capture_puts` | 3 | result,error | none seen |
| ciw | `ciw_exec` | 4 | error,input,result | none seen |
| cmdmode | `cmdmode::suspend_all` | 1 | error | none seen |
| cmdmode | `cmdmode::resume_all` | 1 | error | none seen |
| property_form | `slickprop::do_apply` | 1 | error | slickprop::, tk_messageBox |
| property_form | `slickprop::unwritten_say` | 1 | error | slickprop::, xschem::field_say |
| property_form | `slickprop::unkept_say` | 1 | error | none seen |
| property_form | `slickprop::alone_say` | 1 | note | none seen |
| property_form | `slickprop::left_out_say` | 1 | note | xschem::field_say |
| property_form | `slickprop::count_emptied_say` | 1 | note | slickprop::, xschem::field_say |
| property_form | `slickprop::stays_elsewhere` | 1 | error | slickprop::, xschem::field_say |
| property_form | `slickprop::refused_say` | 1 | error | xschem::field_say |
| property_form | `slickprop::closed_say` | 1 | error | xschem::field_say |
| property_form | `slickprop::lcv_compose_symbol` | 2 | error | slickprop:: |
| property_form | `devlim::say` | 1 | note | xschem::field_say |
| wave_viewer | `wviewer::open` | 4 | error | raise_activate_toplevel |
| wave_viewer | `wviewer::owned_clear` | 1 | error | none seen |
| wave_viewer | `wviewer::reload` | 9 | error | none seen |
| wave_viewer | `wviewer::one_point_say` | 1 | error | none seen |
| wave_viewer | `wviewer::undrawn_say` | 2 | error | none seen |
| wave_viewer | `wviewer::overlay_latest` | 6 | error | none seen |
| wave_viewer | `wviewer::expr_remake` | 1 | error | none seen |
| wave_viewer | `wviewer::attach_raw` | 1 | error | none seen |
| wave_viewer | `wviewer::restore` | 2 | error | none seen |
| wave_viewer | `wviewer::new_subwin` | 1 | error | none seen |
| wave_viewer | `wviewer::close_subwin` | 2 | error | none seen |
| wave_viewer | `wviewer::clear_subwin` | 1 | error | none seen |
| wave_viewer | `wviewer::keep_strips` | 2 | error | none seen |
| wave_viewer | `wviewer::keep_selected_strips` | 3 | error | wviewer::status_note |
| wave_viewer | `wviewer::set_plot_mode` | 4 | error | none seen |
| wave_viewer | `wviewer::set_target_strip` | 2 | error | none seen |
| wave_viewer | `graph_marker_changed` | 2 | error | none seen |
| wave_viewer | `wviewer::marker_changed` | 2 | error | none seen |
| wave_viewer | `wviewer::move_strip` | 5 | error | none seen |
| wave_viewer | `wviewer::strip_drag_release` | 2 | error | none seen |
| wave_viewer | `wviewer::move_trace` | 7 | error | none seen |
| wave_viewer | `wviewer::move_traces` | 11 | error | none seen |
| wave_viewer | `wviewer::move_trace_to_new_strip` | 10 | error | none seen |
| wave_viewer | `wviewer::split_strip` | 8 | error | none seen |
| wave_viewer | `wviewer::history_step` | 4 | error | wviewer::status_note |
| wave_viewer | `wviewer::clear_all` | 2 | error | none seen |
| wave_viewer | `wviewer::grid_apply` | 4 | error | none seen |
| wave_viewer | `wviewer::default_text_size` | 1 | - | none seen |
| wave_viewer | `wviewer::legend_textmag_retired` | 1 | - | none seen |
| wave_viewer | `wviewer::set_text_size` | 4 | error | none seen |
| wave_viewer | `wviewer::browser_sea_plot_idx` | 3 | error | none seen |
| wave_viewer | `wviewer::browser_plot_ids` | 3 | error | none seen |
| wave_viewer | `wviewer::browser_descend_path` | 6 | error | raise_activate_toplevel |
| wave_viewer | `wviewer::browser_say` | 2 | error | none seen |
| wave_viewer | `wviewer::browser_toggle` | 4 | error | none seen |
| wave_viewer | `wviewer::delete_all_markers` | 2 | error | none seen |
| wave_viewer | `wviewer::delete_all_markers_at` | 2 | error | none seen |
| wave_viewer | `wviewer::delete_empty_strips` | 2 | error | none seen |
| wave_viewer | `wviewer::delete_items` | 10 | error | none seen |
| wave_viewer | `wviewer::set_wave_hilights` | 2 | error | none seen |
| wave_viewer | `wviewer::hilight_traces` | 10 | error | none seen |
| wave_viewer | `wviewer::unhilight_traces` | 4 | error | none seen |
| wave_viewer | `wviewer::unhilight_all` | 2 | error | none seen |
| wave_viewer | `wviewer::apply_style_traces` | 6 | error | none seen |
| wave_viewer | `wviewer::hilight_traces_at` | 2 | error | none seen |
| wave_viewer | `wviewer::unhilight_traces_at` | 2 | error | none seen |
| wave_viewer | `wviewer::unhilight_all_at` | 2 | error | none seen |
| wave_viewer | `wviewer::apply_style_traces_at` | 2 | error | none seen |
| wave_viewer | `wviewer::set_case_mode` | 2 | error | none seen |
| wave_viewer | `wviewer::log_plain_note` | 1 | - | none seen |
| wave_viewer | `wviewer::apply_range` | 5 | error | none seen |
| wave_viewer | `wviewer::x_lost_say` | 1 | - | none seen |
| wave_viewer | `wviewer::zoom_to` | 6 | error | none seen |
| wave_viewer | `wviewer::atok_report` | 1 | error | none seen |
| wave_viewer | `wviewer::axes_apply` | 3 | error | none seen |
| wave_viewer | `wviewer::key_filter` | 4 | error | none seen |
| wave_viewer | `wviewer::select_tab` | 4 | error | none seen |
| wave_viewer | `wviewer::new_tab` | 3 | error | none seen |
| wave_viewer | `wviewer::close_tab` | 6 | error | none seen |
| wave_viewer | `wviewer::close_tab_ask` | 1 | error | none seen |
| wave_viewer | `wviewer::close_tab_answer` | 2 | error | none seen |
| wave_viewer | `wviewer::close_window_ask` | 1 | error | none seen |
| wave_viewer | `wviewer::close_window_answer` | 1 | error | none seen |
| wave_viewer | `wviewer::close_window_go` | 2 | error | none seen |
| wave_viewer | `wviewer::close_window_door` | 1 | error | none seen |
| wave_viewer | `wviewer::copy_traces` | 5 | error | none seen |
| wave_viewer | `wviewer::paste_traces` | 6 | error | none seen |
| wave_viewer | `wviewer::paste_payload` | 1 | error | none seen |
| wave_viewer | `wviewer::new_tab_at` | 1 | error | none seen |
| wave_viewer | `wviewer::close_tab_at` | 2 | error | none seen |
| wave_viewer | `wviewer::copy_traces_at` | 1 | error | none seen |
| wave_viewer | `wviewer::paste_traces_at` | 1 | error | none seen |
| xschem | `flat_netlist_say` | 2 | note | BUILT: the status line; ASE-L by the netlist file |
| xschem | `relay_sim_case_collisions` | 1 | note | none seen |
| xschem | `descend_busy_other_say` | 1 | error | xschem statusmsg |
| xschem | `descend_busy_say` | 1 | error | xschem statusmsg |
| xschem | `newwin_busy_say` | 2 | error | xschem::field_say |
| xschem | `newwin_form_typed_say` | 2 | error | xschem::field_say |
| xschem | `newwin_refused_first` | 2 | error | none seen |
| xschem | `newwin_refuse` | 1 | error | xschem statusmsg |
| xschem | `form_other_tab_say` | 1 | error | xschem::field_say |
| xschem | `form_up_say` | 1 | error | slickprop::, xschem::field_say |
| xschem | `form_line_say` | 1 | error | slickprop::, xschem::field_say |
| xschem | `newwin_no_place` | 1 | error | xschem::field_say |
| xschem | `newwin_descend_failed` | 1 | error | none seen |
| xschem | `hi_descend_no_place` | 1 | error | none seen |
| xschem | `hi_descend_target_inst` | 2 | error | none seen |
| xschem | `hi_descend_nameless_refuse` | 1 | error | xschem statusmsg |
| xschem | `hi_descend_finish` | 3 | error | xschem::field_say |
| xschem | `hi_descend_current` | 1 | - | none seen |
| xschem | `hi_descend_do_body` | 4 | error | none seen |
| xschem | `hi_descend_pick_arm` | 2 | error | none seen |
| xschem | `hi_descend_other_tab_say` | 1 | error | xschem::field_say |
| xschem | `backup_offer_unread_say` | 1 | error | xschem statusmsg |
| xschem | `backup_offer_changed_say` | 1 | error | xschem statusmsg |
| xschem | `setglob` | 1 | error | none seen |
| xschem | `make_symbol_dialog` | 1 | error | xschem::field_say |
| xschem | `tclcmd_ok_button` | 1 | note | none seen |
| xschem | `text_unworked_rest` | 1 | error | none seen |
| xschem | `netlist_unworked_end` | 1 | error | none seen |
| xschem | `save_unwritable_alert` | 1 | error | alert_ |
| xschem | `save_write_failed_alert` | 1 | error | alert_ |
| xschem | `save_not_in_place_alert` | 1 | error | alert_ |
| xschem | `save_other_tab_alert` | 1 | error | alert_ |
| xschem | `save_saved_elsewhere_ask` | 1 | note | none seen |
| xschem | `save_over_other_tab_say` | 1 | note | none seen |
| xschem | `autosave_failed_say` | 1 | error | xschem statusmsg |
| xschem | `autosave_aside_say` | 1 | note | xschem statusmsg |
| xschem | `autosave_left_say` | 1 | note | xschem statusmsg |
| xschem | `other_write_failed_alert` | 1 | error | alert_ |
| xschem | `hierarchy_saves_can_write` | 1 | - | none seen |
| xschem | `way_up_file_lost_stop` | 1 | - | alert_ |
| xschem | `load_refused_say` | 1 | error | alert_ |
| xschem | `quit_ask_all` | 2 | - | none seen |
| xschem | `waves_gate_blocked` | 1 | error | alert_ |
| xschem | `fluid_trace_start` | 3 | error | none seen |
| xschem | `fluid_trace_stop` | 3 | result | none seen |
| xschem | `build_widgets` | 3 | error | alert_ |
| xschem | `replay_of_itself` | 1 | note | none seen |
| xschem | `replay_action_log` | 1 | error | none seen |
| xschem | `replay_action_log_run` | 8 | error | BUILT for a log not replayed; the stop brings the Command window forward |
| xschem | `replay_editor_held` | 1 | note | none seen |
| xschem | `replay_runs_say` | 1 | note | BUILT: the status line |
| xschem | `replay_quit_line_force` | 1 | error | none seen |
| xschem | `replay_unsaved_ask` | 4 | note | none seen |
| xschem | `replay_action_log_dialog` | 1 | error | none seen |

## Repair pass (17 December)

After the second reading (`/home/analog/gbs15/driver/verify15_P.md`) and the driver's eleven
rulings on it (`/home/analog/gbs15/R15/rulings15_P.md`; the driver's, each a card on the live
page). Nothing is committed. Where this section and the sections above differ, this section is
the state of the copy. The driver's snapshot of the first state: `/home/analog/gbs15/R15/snap_P1/`.

**Procs added:** `flat_netlist_short_down`, `hi_descend_no_views_say` (`src/xschem.tcl`);
`ase::ui::load_refused_say`, `ase::ui::load_refused_down` (`src/ase_window.tcl`).
**Proc removed:** `xschem::ciw_in_view` (`src/ciw.tcl`).
**Procs changed:** `xschem::short_say` (`src/ciw.tcl`); `netlist` (one line), `quit_ask_all` (two
calls), `hi_descend_do_body`, `hi_descend_dialog_body` (the sentence through
`hi_descend_no_views_say`) (`src/xschem.tcl`); `wviewer::zero_flush` (`src/wave_viewer.tcl`);
`ase::ui::do_load_state_from` (two lines) (`src/ase_window.tcl`); `ase::no_session_notice` (two
calls) (`src/ase.tcl`, a file the first state did not touch). No argument list changed. No C file
changed; the copy was not built again.
**Other files:** `src/startup_quiz_bank.tcl` (the first question's last sentence; the third
question replaced), the suite, the issue file. `tests/run_regression.tcl` is as it was (the two
lines of the first state).

### What is built, ruling by ruling

| ruling | built | rows |
|---|---|---|
| 1 always | the test of the view is out of `xschem::short_say`; `xschem::ciw_in_view` is gone (`/usr/bin/grep -rn ciw_in_view src utils tests`: before the edit `src/ciw.tcl`, the bank's proof and the suite; after it the bank's proof alone, which names the proc on purpose: `![P_proc ::xschem::ciw_in_view]`, so the question is wrong the day the proc comes back) | `F1` (front), `R4`, `W2`, `S2` turned |
| 2 a press that did nothing | `ase::no_session_notice` says `No ASE-L session for this design; see the Command window` in the schematic window's status line, for all six doors of that sentence; `ase::ui::do_load_state_from` says the file's sentence and `-- nothing was loaded: the setup in this window is as it was.` over the session window's status bar; `quit_ask_all` says `Quit stopped: nothing was closed` and `Quit stopped: a window with unsaved changes is busy`; the way down with no view says `No views found for <instance>` where it was pressed | `K1`, `K2`; `L1`, `L2`, `L3`; `Q1`, `Q3`; `Q2` |
| 3 a tool armed, a wire in hand | in the window the editor is on, `xschem::short_say` writes the held line unless a move, a copy (a stretch), or a placement is under way or a line of other words is held | `K3`, `K4`, `K5`; `F2` stays |
| 4 the line comes down | `proc netlist` asks `flat_netlist_short_down` before it writes | `K6` |
| 5 the window taller than the screen | nothing; the Limit with the measured figures | - |
| 6 the ASE-L line stands | nothing; the issue says that the two places count differently | - |
| 7 several strips in one turn | one word a turn, the curves counted across the strips (six lines in `wviewer::zero_flush`: built, not a Limit) | `W4` |
| 8 the rows | the guard of `replay_short_say` (`R5`); a second window, and a line for a window the editor is not on (`K7`); rulings 3 and 4 (`K3` to `K6`); `W1` reads the row's text (the model now has a status row) | |
| 9 the papers | the issue's "What it does now" 1 says what takes the line down as measured; the three limits of source comments are in the issue's Limits; the reason for the clipped name is corrected in the source comment and in the issue; cards 8 and 9 above have their undo; the table's rows of `ase::ui::rundir_refuse` and `ase::ui::run_for_window` are corrected | |
| 10 the three doors left | nothing; in the Limits | - |
| 11 the whole list | below | |

### The rows that asserted silence while in view: what each proves now

| row | before | now |
|---|---|---|
| `P2321-V1` | what `in view` is, in five states | REMOVED with the proc |
| `P2321-F1` | under and closed: said; in front: the status line left as it was | under, in front and closed: the short form, held, in all three; the pane holds the sentence once each time; closed, the error output has it once |
| `P2321-R4` | in front: the refusal writes no short line | in front: the refusal's short form is in the status line |
| `P2321-W2` | in front: the row is given nothing | in front: the row reads the short form |
| `P2321-S2` | in front: a second share gets no short form | an edit that takes an undo point takes the first short form off the row; in front, the second share's short form is on the row |
| `P2321-N5` | no Command window: the view is asked and answers 0, nothing written | no Command window: nothing written, the sentence on the error output (the asking is gone) |

### Rows first, seen red

The suite as it stands at the end, run on the copy's Tcl as it stood BEFORE this pass (a frozen
share folder, `/home/analog/gbs15/R15/P/now_share`: links to the copy's `src/` and copies, made
before my first edit, of `ciw.tcl`, `xschem.tcl`, `wave_viewer.tcl`, `ase_window.tcl`, `ase.tcl`
and `startup_quiz_bank.tcl`), given as `XSCHEM_SHAREDIR` (logs `logs/red3_*`):

| arm | on the Tcl before the pass | on the copy |
|---|---|---|
| display | 16 FAILED (20 passed) | ALL PASS (36 checks) |
| `--logdir` | 16 FAILED (18 passed) | ALL PASS (34 checks) |
| `--nogui` | ALL PASS (7 checks): this arm has no row of the pass (no display, no short line) | ALL PASS (7 checks) |

Red before the pass, each for its behaviour: `F1`, `R4`, `W2`, `S2` (the turned rows), `W4`,
`L1`, `L2`, `Q1`, `Q3`, `K1`, `K2`, `K3`, `K4`, `K6`. Red before the pass because the proc is new
or the answer changed with it: `R5` (its control half: with no log under replay the door's short
form is written, which before the pass needed the Command window out of view), `Q2`. **Green
before and after (controls, not seen red):** `L3` (a state that loads well leaves no line),
`K5` (a move under way: nothing written; before the pass the polite rule kept it out, now the
proc's own), `K7` (the second window: both halves held before the pass too, the Command window
being under the main window), `F2`. So `K5` and `K7` hold a rule and do not tell the pass from
its base; `m`-shares as the reader made them were not made by me.
**A row of mine that stood, and why:** the first run of the new rows stood for its whole
`SUITE_TIMEOUT` (400 s) with nothing printed (the launcher keeps a suite's output until it
ends). I gave the suite line-buffered output, a closer for a form or a box that a step brings
up (`p_closer`), and ran it with a short watchdog; the next run ended by itself. What stood was
not named by the run; the Descend form on a current source is the one I found afterwards (it
comes up modal: that instance lists views).

### Driven first, as ruling 2 orders

- **`quit_ask_all`, the bound** (`Quit: stopped; nothing was closed ...`): driven in the suite
  with `hierarchy_ask` stood in for (every look asks again): the proc answers `cancel`, the pane
  gains the sentence, and before the pass the status line stayed blank. Built.
- **`quit_ask_all`, the busy window** (`Quit: a window with unsaved changes is busy ...`): the
  switch is refused when the window Quit is pressed in is busy (`switch_window`, `switch_tab` in
  `src/xinit.c` ask the current window's count). Driven in the suite: a second window with an
  unsaved wire, the main window's count raised by `xschem set semaphore 1`, the boxes stood in
  for: `cancel`, the sentence in the pane, the status line blank before the pass. Built; the
  short form goes to the window Quit was pressed in.
- **`hi_descend_do_body` / `hi_descend_dialog_body`, `no views found`:** NOT REACHED BY A PRESS.
  `hi_descend_dialog` on a current source and on an instance whose symbol file is not there
  both find views (`hi_descend_enum_views` lists the symbol and a schematic beside it by name,
  whether or not the files are there) and the Descend form comes up. The sentence is reached by
  a name that is no instance, which a press cannot give. Built all the same, small: the sentence
  is in one proc now (it was written twice), with the short form only where the way down was
  pressed (`::hi_descend_pressed`, the rule of issue 1988); row `Q2` is on the worker.
- **The table per sentence:** `/home/analog/gbs15/R15/P/sentences.tcl` (output `sentences.tsv`,
  450 sentences that are a refusal, a stop or something not done; 382 of them, in 196 procs,
  with no way in view near the call) replaces the per-proc scan for the issue's Limits, which now
  name each by proc AND by the sentence's first words. None of these was driven. Of the
  sentences the second reading named, all are built except `ase: could not switch to the design
  window` of `ase::ui::run_for_window` and the session that is gone at `ase::ui::load_state_commit`
  (both in the Limits by name and sentence).

### In the user's form, real keys and a real pointer

`/home/analog/gbs15/R15/P/reh/repair.sh` (probe `reh/sc/p.tcl`, proc `stepR`; keys and pointer by
XTEST, `reh/sc/xt.py`): the start line `/home/analog/g15p/sky130A/run.sh <scratch sheet>
--norecent`, typed from the scratch folder `/home/analog/gbs15/R15/P/reh/work` (empty after every
run: nothing could be saved into the copy's root), a copy of the user's settings as HOME
(`persistent_command=1`, the Cadence keys, tabs on), a private Xvfb under openbox. Logs
`reh/logs/rep_768.txt`, `rep_1440.txt`; pictures `reh/shots/rep_*`, the lines cut out as
`reh/shots/c_1440_lines.png`, `c_768_L1.png`, `c_1440_L1.png`, `c_768_A6_half.png`, looked at.

| step (real unless said) | 2560x1440 (status line rows 1252 to 1273: in view) | 1366x768 (status line rows 1099 to 1120: BELOW the screen) |
|---|---|---|
| a click on the sheet, Ctrl+Alt+Shift+R, no session | `No ASE-L session for this design; see the Command window`, held; read off the picture | the record reads the same; nothing of it on the screen |
| Tools > `Netlist and Run (ASE-L)` (the entry invoked, not clicked) | the same | the same record |
| `Flat netlist` ticked (invoked); a click, `n` | `The flat netlist was written with a warning; see the Command window`, held | the same record; the picture shows the sheet running off the screen's lower edge and no word |
| `w` (armed, `ui_state` 65536), `n` | said, held; read off the picture | the same record |
| a click, a move, a click (one wire, `ui_state` 1), `n` | said, held; read off the picture | the same record |
| `Flat netlist` unticked (invoked), a click on the window's title bar, `n` | the netlist file holds 0 warning lines and the status line reads the pointer's place: the short form is gone; read off the picture | the same record |
| Tools > `Launch ASE-L`, the worker of the Load State browser's OK on a file that is no state | over the session window's status bar, two rows, rows 1361 to 1407 of 1440: the file's sentence and `-- nothing was loaded: the setup in this window is as it was.`; `Status: Ready`; read off the picture | the same, rows 527 to 573 of 768: on the screen; read off the picture |
| the same on a file that is gone | `ase: state file not found: ... -- nothing was loaded: ...` | the same |

Not in the user's form: the Quit's two lines (their boxes cannot be pressed off screen: the
suite's stand-ins); the way down (no press reaches it); two strips in one turn (suite row `W4`
on the viewer's model); the Load State browser itself (its worker was called, as the second
reading did); the menu entries were invoked, not clicked.

### Choices of mine inside the rulings (each a confirm card)

10. **Asked (ruling 2):** where the no-session short line is called. **Chosen:** inside
    `ase::no_session_notice`, so every door that says that sentence says the short line (six;
    two driven). **The other option:** only the branch of `ase::ui::run_for_window`. **Undo:**
    move the two calls out of `ase::no_session_notice` into that branch.
11. **Asked (ruling 2):** how the state that did not load is said. **Chosen:** the Command
    window's sentence as before (word for word, once), and `ase::ui::door_refused` with the
    status word KEPT and a sentence that adds `-- nothing was loaded: the setup in this window
    is as it was.`; the session window comes to the front, as `door_refused` does for every
    door; a state that then loads well takes the line down where it still stands
    (`ase::ui::load_refused_down`). **The other option:** plain `ase::ui::door_refused $key $st`
    (`Status: Error` and the file's sentence alone). **Undo:** the one line in
    `ase::ui::do_load_state_from`.
12. **Asked (ruling 2):** the way down with no view. **Chosen:** built though no press reached
    it, short form only where pressed. **The other option:** the Limits only. **Undo:** the
    three lines in `hi_descend_no_views_say`.
13. **Asked (ruling 3):** where the rule lives. **Chosen:** in Tcl, in `xschem::short_say`, for
    the window the editor is on (it reads `xschem get ui_state`, `statusmsg_hold` and
    `statusmsg`, then writes the held line without `-polite`); no C change and no build. A line
    asked for ANOTHER window keeps the C polite rule (an armed tool there keeps it out: in the
    Limits; no door asks for another window). **The other option:** a third flag in the
    `statusmsg` branch of `src/scheduler.c` (a build; it would cover `-win`). **Undo:** the arm
    `if {$win eq $here}` of the proc.
14. **Asked (ruling 3):** which states keep the line out. **Chosen:** exactly a move, a copy (a
    stretch is a move), and a placement (a symbol, a text, a pin or a label, a paste); a shape in
    hand, a selection box and a pan do not. **The other option:** only an armed tool and a wire
    let it through. **Undo:** the mask in the proc.
15. **Asked (ruling 4):** when the line comes down. **Chosen:** at the head of `proc netlist`,
    before the file is written, for every netlist format, where the window's record still reads
    the flat netlist's short form; a netlist that then fails INSIDE `proc netlist` has taken it
    down too (one that fails before `proc netlist` is asked, the netlist folder not made, has
    not: the issue's Limits). **The other
    option:** after a write with no warning only; or the refusal's own way (`-refusal`, `-down`:
    a fifth cause in C). **Undo:** the one line in `proc netlist`.
16. **Asked (ruling 1):** the tip question that said "only while out of view". **Chosen:**
    replaced by a false statement of another kind (`waveforms-row-short-form-not-whole-sentence`:
    the row does NOT hold the whole sentence), so the bank keeps its false one; the first
    question's last sentence now names the next netlist. **The other option:** a true statement.
    **Undo:** the bank's entry.
17. **Asked (the suite):** the user's key set. **Chosen:** the last band sources the tree's
    `src/cadence_style_rc` and keeps the profile's libraries beside its own scratch library; it
    is the last band, so the earlier rows run on the suite's plain settings as before. **The
    other option:** a second suite. **Undo:** the band `P2321-K`.

### Gaps of the pass

- Not driven at all: the four other doors of `ase::no_session_notice`; `ase::run_refuse`; the
  382 sentences of the Limits list.
- The rows `K1` to `K6` press keys through `xschem callback` (the editor's own door of a key),
  the rehearsal through XTEST.
- **F5 LOW, older, met in the rehearsal:** after `n` on a sheet with a loose wire the ERC's Info
  window has the keyboard: the next key (`Escape`, `n`) does nothing on the sheet until a click
  on the schematic window. With the wire tool in hand a click on the sheet starts a wire, so I
  clicked the title bar. Not made by this item.
- `doc/claude/TEST_LESSONS.md` was not added to (the lesson: a suite's rows are not printed by
  the launcher while it stands; line-buffer the suite's output and run a new row with a short
  watchdog).

### What the driver must decide (repair pass)

1. Card 13: the rule of ruling 3 lives in Tcl for the window the editor is on; a line for
   another window keeps the C polite rule (no door asks for one).
2. Card 11: the state that did not load keeps `Status: Ready` and brings the session window to
   the front.
3. Card 12: the way down with no view is built though no press reached its sentence.
4. Rows `K5` and `K7` are controls that were green before the pass too.
5. F5 LOW, older: the ERC's Info window takes the keyboard after a netlist with a loose wire.

### The whole list on the copy as it stands, three arms

Runner `/home/analog/gbs15/R15/P/whole.sh` (logs `logs/w_<arm>_<suite>.out`, one line a run in
`logs/whole.out`): 54 suites on three arms, then the item's suite once more on three: 165 runs,
**163 pass, 0 fail, 2 skipped by the launcher** on `--nogui` (`test_ase_log_seam_0207`,
`test_cmdmode_descend_0201`: the launcher runs neither without a display). In the list, as the
ruling names them: `test_ase_log_seam_0207`, the suites of issues 1970, 2174, 2195, 2232, 2252,
2276 and 2335, `test_startup_quiz`, `test_home_isolation`, `test_no_untitled_litter`; and the
suites that call the procs the pass changed (the run key 1764, 0168, 1727; the three of 2257,
2128; the Quit 1978, 2105, 2106, 2113; the way down `test_hi_descend`, 0201, 2009, 2037, 2234;
`test_ase_window`, `test_ase_view`, `test_ase_dialogs`).

After the whole list three things were edited (a comment above `replay_short_say` in
`src/xschem.tcl`; one sentence each in the issue files 1619 and 2195: "while the Command window
is out of view" is no longer so). Then `fin.sh`, 10 of 10 pass: the item's suite on three arms
(36, 34 and 7 checks), `test_replay_says_refused_run_lines_2195` (11), `test_replay_door_1619`
(65), `test_flat_netlist_param_scan_2175` (175) and `test_quit_asks_first_1978` (38) on the
display arm, `test_issue_stamp` (102), `test_registered_banner_1626` (10) and
`test_startup_quiz` (816) on `--nogui`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok
(0 problems)`.

Checks counted `PASS` in the whole list (`pass`: the suite prints no count):

| suite | display | `--nogui` | `--logdir` |
|---|---|---|---|
| `test_short_line_where_you_look_2321` | 36 | 7 | 34 |
| `test_flat_netlist_param_scan_2175` | 175 | 182 | 176 |
| `test_replay_says_refused_run_lines_2195` | 11 | 2 | 11 |
| `test_replay_end_sentence_names_each_kind_2299` | 6 | 6 | 6 |
| `test_ciw_names_waveforms_window_2123` | 5 | 1 | 5 |
| `test_dp_refused_short_2276` | 27 | 4 | 27 |
| `test_notice_in_log_and_status_field_1970` | 11 | 3 | 11 |
| `test_noise_spectra_log_y_2208` | 34 | 11 | 34 |
| `test_netlist_unworked_line_said_1989` | 26 | 19 | 26 |
| `test_ase_notice_asked_at_netlist_2126` | 10 | 2 | 10 |
| `test_one_level_netlist_says_it_2094` | 25 | 15 | 25 |
| `test_netlist_lacks_said_at_run_end_2011` | 15 | 4 | 15 |
| `test_wave_selected_to_schematic_2335` | 133 | 62 | 138 |
| `test_replay_holds_editor_simulate_and_netlist_2298` | 13 | 2 | 13 |
| `test_replay_door_1619` | 65 | 63 | 65 |
| `test_put_down_selects_2303` | 127 | 27 | 431 |
| `test_replay_door_asks_once_over_unsaved_work_2240` | 44 | 7 | 54 |
| `test_log_writes_name_once_2254` | 10 | 9 | 10 |
| `test_edited_sheets_say_it_1950` | 33 | 12 | 33 |
| `test_ase_way_home_sentence_comes_down_2127` | 16 | 2 | 16 |
| `test_sel_away_short_form_2236` | 44 | 6 | 44 |
| `test_more_sentences_in_status_line_1988` | pass | pass | pass |
| `test_ase_log_seam_0207` | 49 | skipped by the launcher | 49 |
| `test_noise_run_plots_2147` | 88 | 64 | 88 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 901 | 816 | 901 |
| `test_ase_saved_results_1705` | 98 | 85 | 98 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_wave_grid` | 782 | 525 | 782 |
| `test_no_untitled_litter` | 31 | 30 | 31 |
| `test_refusal_line_comes_down_2174` | 22 | 22 | 22 |
| `test_log_lines_replay_as_the_session_went_2232` | 8 | 9 | 62 |
| `test_tab_line_that_makes_none_stops_replay_2252` | 38 | 12 | 38 |
| `test_ase_run_key_1764` | 18 | 4 | 19 |
| `test_ase_hier_plot_0168` | 31 | 31 | 31 |
| `test_ase_plot_difference_1727` | 209 | 53 | 211 |
| `test_ase_load_and_rundir_write_answer_2257` | 11 | 7 | 18 |
| `test_ase_replay_starts_no_simulation_2257` | 9 | 6 | 27 |
| `test_ase_results_save_select_write_answer_2257` | 2 | 2 | 15 |
| `test_quit_asks_first_1978` | 38 | 23 | 38 |
| `test_ase_load_reads_unchanged_2128` | 12 | 6 | 12 |
| `test_hi_descend` | 26 | 26 | 26 |
| `test_cmdmode_descend_0201` | 130 | skipped by the launcher | 130 |
| `test_descend_form_marks_refused_file_2037` | 29 | 21 | 29 |
| `test_descend_line_names_view_and_copy_2234` | 28 | 26 | 29 |
| `test_way_down_form_and_attribute_2009` | 36 | 16 | 36 |
| `test_quit_without_display_2106` | 7 | 13 | 7 |
| `test_tab_close_under_quit_form_2105` | 16 | 0 | 17 |
| `test_move_given_up_at_quit_and_way_up_2113` | 231 | 203 | 238 |
| `test_reload_row_with_no_curve_2021` | 63 | 19 | 63 |
| `test_ase_dialogs` | 408 | 38 | 408 |
| `test_ase_view` | 36 | 32 | 36 |
| `test_ase_window` | 392 | 72 | 392 |

### About the runs of the pass

- **How every start was made:** as in the first state (`sh /home/analog/gbs15/R15/ok_to_run.sh &&
  nice -n 15 ionice -c 3 env -u DISPLAY -u WAYLAND_DISPLAY AUDIT_DISPLAY=private ...`, one
  process tree at a time, through `tests/headless/run_suites.sh` and
  `tests/headless/gated_xschem.sh`, `TMPDIR=/home/analog/t15/p`). No bare `./src/xschem`, nothing
  on the user's screen, no `kill`, no commit, no sub-agent, no full regression, no build.
- **Where xschem was started:** the suites from the copy's root, as the launcher does (each
  loads or makes its sheets in its own scratch folder; the rows of the pass save none); the
  user's form from the scratch folder `/home/analog/gbs15/R15/P/reh/work` with the start script
  by its whole path. That folder is empty after every run, and the copy's root holds no `.sch`
  and no `.sym` file.
- **One run stood:** the first run of the new rows (`logs/red1_display_*`), for its whole
  `SUITE_TIMEOUT` of 400 s; it ended by its timeout. See "Rows first".
- **The guard** waited five times in this pass, 420 s together (`logs/waits.log`, its last five
  lines); in the starts of the user's form it never waited.
- **The simulator:** none was started by me in this pass (the rehearsal's steps run no
  simulation; what the suites of the list start is their own, through the launcher). The bare
  `ngspice` (`/home/analog/.local/bin/ngspice`): sha256 `61cbb11735aecd26` before my first run of
  the pass and after my last.
- **`/tmp/Xschem.log*`:** no start of mine wrote one: the newest is still `16 22:30:27
  /tmp/Xschem.log.7`.
- **Autosave files** in the copy: 0 at the end. **TMPDIR:** the nine session logs the starts of
  the user's form wrote there were removed by their whole paths; the folder is empty. Those
  logs held no `statusmsg` and no `short_say` line.
- **The suite's own scratch:** `tests/headless/.scratch` is empty after the runs.
- **Not run:** the full regression; `test_home_isolation` and the others only as far as the
  three arms of the launcher; the first state's rehearsals (`after_*`, `fit_*`, `ase_*`,
  `noise_*`) were not made again on the code of the pass (the noise rehearsal's row words are
  as before; the suite's rows `S1`, `S2`, `W1` to `W4` and `A1`, `A2` hold them).
- **Time:** 08:07:19 to about 09:10 by the clock, seven minutes of it the guard's waits.

## Last small pass (17 December)

After the closing read (`/home/analog/gbs15/driver/verify15_Pc.md`) and the driver's rulings 18
to 25 on it. Begun 11:19:22. The Tcl as it stood before this pass is frozen in
`/home/analog/gbs15/R15/P/now2_share` (the rows are run on it first); the suite as it stood is
`/home/analog/gbs15/R15/snap_P2/tests/headless/test_short_line_where_you_look_2321.tcl`.

### What changed, by ruling

| ruling | what was done | rows |
|---|---|---|
| 18 one short form gives way to the next | one condition in `xschem::short_say` (below) | `P2321-K8` new; `P2321-F2` as it was |
| 19 a second `Netlist and Run` under a run | **nothing built: the door already does it** (below, and the hand-back's first line to decide) | `P2321-K9` new, a row of the doors as they are |
| 20 a netlist that fails before `proc netlist` | the issue ("What it does now" 1 and a Limit) and card 15 above narrowed | - |
| 21 the netlist key gives a gesture up | a Limit in the issue | - |
| 22 controls, a copy and a paste | the suite's head names `K5`, `K5b`, `K5c` and `K7` as controls; a row each for a copy and a paste | `P2321-K5b`, `P2321-K5c` new |
| 23 the "Not driven" lines | the issue: the doors of `ase::no_session_notice` as pressed, the browser's own answer, the Quit, the way down with its three presses, the long list's date and its entries that name no sentence | - |
| 24 the Quit and the way down stay as built | the same Limit says no press that was tried reaches them | `Q1`, `Q2`, `Q3` as they were |
| 25 | not this item's | - |

### Every changed line of source (`src/ciw.tcl`, nothing else under `src/`)

The other five Tcl files of the item are byte for byte the frozen ones (`cmp` against
`now2_share`: `xschem.tcl`, `ase.tcl`, `ase_window.tcl`, `wave_viewer.tcl`,
`startup_quiz_bank.tcl`). In `xschem::short_say`, one line replaced by two:

    -      set other [expr {[xschem get statusmsg_hold] && [xschem get statusmsg] ne $text}]
    +      ## (a held line that is itself a short form of this proc gives way to the next one)
    +      set other [expr {[xschem get statusmsg_hold] && ![string match {*; see the Command window} [xschem get statusmsg]]}]

(the new test holds the old one: a line equal to the one asked for ends the same way). In the
comment over the proc, two lines replaced by five:

    -#   WHAT KEEPS THE LINE OUT of a schematic window's status line: a line of other words
    -#   that the window still holds in its reading time; and, in the window the editor is on,
    +#   WHAT KEEPS THE LINE OUT of a schematic window's status line: a line of another door
    +#   that the window still holds in its reading time (in the window the editor is on, a
    +#   held short form of this proc gives way: the newer one is about the press just made;
    +#   in a window the editor is not on it stands, by the polite rule below); and, in the
    +#   window the editor is on,

The suite: 64 lines added and 3 replaced, in four places (`diff` against the snapshot, kept as
`/home/analog/gbs15/R15/P/logs/lsp_suite.diff`): the head (band K's words and a paragraph
`Controls`), rows `P2321-K5b` and `P2321-K5c` after `K5`, row `P2321-K8` after `K6`, row `P2321-K9` after `Q2`.

### Ruling 19: why nothing is built

The closing read pressed the SESSION WINDOW's Simulation > `Netlist and Run` a second time
(its script, `/home/analog/gbs15/R15/Pv/r2/uc.tcl`, `stepS`: `mgo $::AW.mb {Netlist and Run}`)
and read the bar 0.9 s after the press (`mgo` settles 900 ms). That entry is
`ase::ui::do_run`, which under a run calls `ase::ui::busy_said`: `ase::run_refuse` (the
Command window's sentence) AND `ase::ui::entry_refused ... 1` (the sentence over the status
bar, the status word left, the session window in front), and `ase::ui::busy_line_note`, by
which the line goes when that run ends (issues 1948 and 1968). Row `X6` of
`test_ase_status_bar_says_it_1948` fences it: "Netlist and Run in the session window: the
sentence over the status bar, Running left; the run ends: green Ready, no line". What the
reader's log shows is the state after the run's end: `Status: Ready` (under a run the word is
`Running`), no line, and in the same log 0.4 s after a first press "run under way ``"
(`/home/analog/gbs15/R15/Pv/r2/logs/ucS.txt`, rows `S1`, `S3`): the bench's run is shorter
than the reader's wait. The stacking the reader notes (`.ciw` just under `.ase4`) is itself
the trace of `ase::ui::door_refused`: its `ase::ui::status_front` raised the session window
over the Command window that `ase::run_refuse` had just brought forward.

The one caller that says `ase::run_refuse` bare is the run key of the SHEET (`runfrom` is
`sheet` in `ase::ui::do_run`). I made that one line call `ase::ui::busy_said` too, then took
it back (the file is byte for byte the frozen one): row `X6` of issue 1948 holds, by name,
that the key "says it in the Command window alone" (a rule of that issue's second pass), and
for that key the Command window comes in front of the sheet with the keyboard left on the
sheet (issue 2068, row `R1` of `test_ase_run_key_refused_keyboard_2068`), so the
sentence is in view where the key was pressed. Row `P2321-K9` holds the three facts in this
item's suite, on a model of a run (the product's own lock, `ase::run_lock_set`, with a
stand-in for the simulator's pipe): the key of the sheet, the session window's entry, the
run's end. It is green before and after by design: it is a row of older doors as they are.
The issue's list of doors that "need nothing" keeps the entry, said exactly (two doors, two
places), and a Limit names what the reader met: under a run that ends at once the line is up
for that long, and the Command window lies just under the session window.

**To build it all the same** (the driver's choice): in `ase::ui::do_run` replace
`if {$runfrom eq {sheet}} { ase::run_refuse $busy } else { ase::ui::busy_said $key $busy }`
by `ase::ui::busy_said $key $busy`; row `X6` of issue 1948 then has to turn (its fourth
value, the line after the key, becomes the sentence), and the session window comes in front
of the sheet at that key, as it does for the key's other refusals.

### Rows seen red first

The suite with its new rows on the Tcl frozen before the pass (`XSCHEM_SHAREDIR` =
`now2_share`, display arm; log `/home/analog/gbs15/R15/P/logs/lred_display_test_short_line_where_you_look_2321.out`):
`RESULT: 1 FAILED (39 passed)`. The one red is `P2321-K8`: after the netlist key and then the
run key with no session the status line still read `The flat netlist was written with a
warning; see the Command window` where the row asks for `No ASE-L session for this design; see
the Command window`. `P2321-K5b`, `P2321-K5c` and `P2321-K9` are green there, as they are meant
to be: two controls, and the row of the older doors as they are (the key of the sheet under a
run: the sentence once, the Command window in front of the main window, no line over the bar;
the session window's entry: the sentence over the bar; the run's end: the line down).
`P2321-F2` (a held line of another door stays) is green before and after.

### Runs on the copy (one runner behind the guard, `/home/analog/gbs15/R15/P/lsp.sh`, log `logs/lsp.log`)

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_short_line_where_you_look_2321` | 40 | 38 | 7 |
| `test_ase_log_seam_0207` | 49 | 49 | skipped by the launcher |
| `test_notice_in_log_and_status_field_1970` | 11 | 11 | 3 |
| `test_refusal_line_comes_down_2174` | 22 | 22 | 22 |
| `test_replay_says_refused_run_lines_2195` | 11 | 11 | 2 |
| `test_log_lines_replay_as_the_session_went_2232` | 8 | 62 | 9 |
| `test_tab_line_that_makes_none_stops_replay_2252` | 38 | 38 | 12 |
| `test_dp_refused_short_2276` | 27 | 27 | 4 |
| `test_startup_quiz` | 901 | 901 | 816 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_no_untitled_litter` | 31 | 31 | 30 |
| `test_ase_status_bar_says_it_1948` (its row `X6`) | 48 | - | - |

Every figure is the suite's own `RESULT: ALL PASS (<n> checks)`: 34 runs, 33 pass, none
fails, one skipped by the launcher. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok
(0 problems)`. Every changed Tcl file and the suite read as whole commands (`info complete`,
`/home/analog/gbs15/R15/P/complete.tcl`: `COMPLETE: 0 not whole`). Both text checks went
behind the guard too.

### About the runs

- **The guard** waited once, 3000 s (the driver's whole regression held every start from
  11:14 to about 12:21); the runs themselves took from 12:23 to 12:30:32. A first runner,
  started before the session window's file was put back and still asleep in the guard, was
  stopped by its task and replaced by a smaller one (no suite of it had started).
- **One start outside the guard, by mistake:** a bare `tclsh` that printed one line (11:32);
  it read and wrote no file.
- **ngspice** (`/home/analog/.local/bin/ngspice`): sha256 begins `61cbb11735aecd26` before and
  after. **`/tmp/Xschem.log*`:** the newest is `17 12:11:44 /tmp/Xschem.log.9`, written while
  every start of mine was held: not mine. **TMPDIR** empty; no autosave file in the copy;
  `tests/headless/.scratch` empty; `git status --short` of the copy: twelve lines, as before
  the pass.
- **Not run:** the full regression; the rehearsal in the user's form was not made again (the
  one changed line is reached by row `P2321-K8` with the product's own keys; the closing
  read's `ucN.txt` V3 is the same press with real keys, before).
- **Time:** 11:19:22 to about 12:35 by the clock, 50 minutes of it the guard's wait.

### What the driver must decide (last small pass)

1. **Ruling 19: nothing built.** The door the reader pressed says the sentence over the
   session window's bar already (issue 1948), and the line goes with the run (issue 1968):
   the reading was made after a run shorter than the reader's wait. Leave it so, or make the
   run key of the sheet say it there too (the one line named above; row `X6` of issue 1948
   turns, and the session window then comes in front of the sheet at that key).
2. **The issue's "need nothing" entry was kept and said exactly** (two doors, two places,
   their rows), not struck, with a Limit for a run that ends at once. To strike it: the
   sentence that begins "`Netlist and Run` and `Run` of the session window asked while".
3. **Row `P2321-K9`** is a row of older doors in this item's suite, on a model of a run. It
   is what shows ruling 19's premise; if the driver would rather not hold another issue's
   doors here, it goes (26 lines) and row `X6` of issue 1948 stays the fence.
4. **Ruling 18 holds in the window the editor is on.** In a window the editor is not on a
   held short form still keeps the next one out (the editor's polite rule, in C); no door of
   this issue asks for another window. A Limit; nothing built.

