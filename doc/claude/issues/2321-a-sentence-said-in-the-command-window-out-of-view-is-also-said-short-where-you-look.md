# 2321 — A sentence said in the Command window while that window is out of view is also said, short, where you look

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=4`

Item P of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`. Three things of
the live decisions page, each decided by the driver under the user's standing words of 11 December
2026 ("keep following your recommendation on any decision point"): the flat netlist's sentence
under the main window (seq 217), the stopped replay's and the refused run's sentences (seq 243, on
which the user answered ok), and the viewer's sentence with the Command window closed (card H13 of
the third batch's cap). The receipt is `doc/claude/left_1915_batch/receipts/R15-P-fix.md`; the
probes, their logs and the pictures are in `/home/analog/gbs15/R15/P/`. The suite is
`tests/headless/test_short_line_where_you_look_2321.tcl`.

**Built for the doors named below, not for every sentence** that is said in the Command window
alone: see Limits and Open 3. After the second reading the driver ruled (17 December 2026, under
the same standing words; the user can overrule each): the short line is said ALWAYS, not only
while the Command window is out of view; the presses that did nothing and were said nowhere in
view get the same call; the line is said also with a tool armed or a wire in hand; it comes down
when it is no longer true. After the closing read, the same day: in the window the editor is on,
one short form of this issue gives way to the next.

## What a user did and saw

Measured on the code before this change with the workarea's start line, a copy of the user's
settings (so their window places), tabs on, off screen under openbox
(`/home/analog/gbs15/R15/P/reh/logs/today_768.txt`, `today_1080.txt`, `today2_768.txt`,
`today2_1080.txt`). At both screen sizes the Command window is the lowest window and the schematic
window lies over its pane.

1. **Options > Netlist format / Symbol mode > `Flat netlist`, then `Netlist`**, on a sheet whose
   block holds its own parameter in a value: the flatten step's sentence (`flat netlist: at 3
   places this flat netlist can give the simulator another value than the hierarchical netlist
   does ...`) went into the Command window's pane, under the schematic window. The status line
   stayed empty, nothing was written on the error output, no box. With the Command window
   minimized or closed the sentence was also on the error output (the terminal xschem was started
   from), and still nowhere in a window.
2. **Tools > `Replay action log...`** with a log whose line is not carried out (`xschem netlist`: a
   replay writes no netlist): the end sentence (`# replay of {...}: 1 netlist was not written. A
   replay starts no simulation, stops none and writes no netlist.`) was in the pane alone, under
   the schematic window.
3. **A replay that stops at a line that fails**: the Command window came forward, in front of every
   window, also when it had been closed (issue 2252). The card's "nothing in view says that the
   replay stopped" was no longer so on this code: nothing is built there.
4. **A sentence the Waveforms window says by its own way** (`wviewer::echo`, as for a curve with
   no value above zero on a logarithmic Y) with the Command window under the schematic window:
   the pane alone. With the Command window closed: the pane, and the first 25 characters of the
   sentence in the red field at the right of the status bar of the window the editor is on
   (`wviewer: 'z1' has no valu...`), an older fallback (issue 0650). The same for a sentence said
   by ASE-L's own way (`ase::echo`).

## What it does now

One proc says a short form that ends `; see the Command window` in ONE place where the designer
looks (`xschem::short_say`, `src/ciw.tcl`), **whether or not the Command window is in view**, as
`xschem::field_say` (issue 1970) and the line of issue 2276 do. (The first build said it only
while the program took the Command window to be out of view. The second reading measured states
in which the program answered "in view" and the sentence could not be read: the pane past the
screen's lower or right edge, and the pane's last lines under the title and the menu bar of the
window above; and a window of another program or another workspace cannot be told at all. The
test is gone.) The whole sentence stays in the Command window, word for word as before. No box,
and no window is made.

1. **The flat netlist's warning** (`flat_netlist_say`): the status line of the window that
   netlisted says

       The flat netlist was written with a warning; see the Command window

   (`warnings` where the flatten step said more than one sentence). It is said also while a tool
   is only armed (key `w`, nothing drawn) and while the next wire is in hand, which with the
   tool kept in hand after every wire (`persistent_command`) is the state of a designer who has
   just wired. **What takes it down, as measured:** it stands through its reading time whatever
   the pointer does (a click on the empty sheet, a move of the pointer); after that time the
   pointer's readout takes its place when the pointer next moves in the sheet, and with the
   pointer at rest (over the menu bar, say) it stands on. **The next netlist of that window takes
   it down** (`flat_netlist_short_down`, asked by `proc netlist` before it writes; a netlist that
   is then written with a warning says it again, and one that fails inside `proc netlist` has
   taken it down; one that fails before `proc netlist` is asked has not: Limits): `Flat netlist`
   unticked and `Netlist` again leaves the pointer's readout. A short form that the same window
   is told next (the run key with no session, say) takes its place at once: the newer sentence
   is about the press just made (row `P2321-K8`). What the editor is told to say next (a command's own line)
   stands in its place at once.
2. **In ASE-L, the line over the session window's status bar** says, for as long as the session's
   netlist file is a flat netlist that holds such comment lines:

       The flat netlist s08_three_top.spice holds 3 warning lines: the comment lines in it that begin with ** flat netlist: (said in the Command window when the netlist was written).

   It is asked of the netlist FILE at every change of the status (`ase::ui::nocards_show`, the
   one way a notice stands there: issues 1938, 1989), so it is up when `Netlist and Run` turns
   the status to `Running`, stands through the run and after it, is true in a second session
   window and in a new xschem, and comes down at the first change of the status after a netlist
   into that file that holds no such line. The Simulation Log says it with the other notices
   (issue 1970). **The two places count differently for one netlist:** the schematic window says
   `written with a warning` for ONE sentence of the flatten step, and this line counts the
   file's comment lines, one for each place (three, for the bench above).
3. **The replay door** (`replay_action_log_run`, `replay_runs_say`): a log that cannot be read, a
   log that is not the one its line names, and the end sentence of the lines a replay did not
   carry out say, in the status line of the window the editor is on (the count is the door's
   own: every request held or refused while it counted, a hand's own press too):

       The log was not replayed: it cannot be read; see the Command window
       The log was not replayed; see the Command window
       The replay did not carry out 1 request; see the Command window

   A stop at a line that fails is as it was: the Command window comes forward. A door line
   inside a log that is itself being given again writes no short line (`replay_short_say`).
4. **The Waveforms window's word of a curve it cannot draw** (`wviewer::zero_flush`): that
   window's own status row is given

       'z1' is not drawn; see the Command window

   ONE word for a turn, whatever the number of strips the turn reached: for several curves
   their number (`2 curves are not drawn; see the Command window`), counted across the strips;
   the Command window keeps one sentence for each strip. A name longer than 24 characters is
   clipped in its middle. It has the row for six seconds against the pointer's readout and goes
   at the row's next word and at the viewer's next edit that takes an undo point.
5. **A key or a menu entry of the schematic window that needs an ASE-L session, where there is
   none** (`ase::no_session_notice`, the one sentence of six doors: the run key
   Ctrl-Alt-Shift-R and Tools > `Netlist and Run (ASE-L)`, `ase::ui::run_for_window`; and
   `ase::direct_plot_for_current`, `ase::plot_difference_for_current`,
   `ase::plot_mode_for_current`, `ase::show_in_browser_for_current`,
   `ase::window_number_for_current`): the status line of the schematic window says

       No ASE-L session for this design; see the Command window

   Before, the press did nothing that could be seen: the sentence was in the Command window
   under the sheet. Pressed with real keys in the user's form, each saying the line (held, the
   keyboard left on the sheet, no window coming up): Ctrl-Alt-Shift-R and its menu entry,
   Ctrl-4, Ctrl-Shift-4, Alt-Shift-D and Ctrl-Alt-V (Tools > `Show in Signal Browser`).
   `ase::window_number_for_current` has no key and no menu entry (a query for a typed line):
   there is nothing to press.
6. **A state that did not load** (Session > `Load State`; `ase::ui::do_load_state_from`): the
   file's own sentence, and that the old setup stands, over the session window's status bar:

       ase: malformed state file (not a Tcl list): <file> -- nothing was loaded: the setup in this window is as it was.
       ase: state file not found: <file> -- nothing was loaded: the setup in this window is as it was.

   said as the session window's other doors say a refusal (`ase::ui::door_refused`: the session
   window comes to the front), with the status word left as it is (`Status: Ready` stays: the
   session is as it was). A state that then loads well takes the line down.
7. **A Quit that stopped** (`quit_ask_all`, two sentences): the status line of the window Quit
   was pressed in says

       Quit stopped: nothing was closed; see the Command window
       Quit stopped: a window with unsaved changes is busy; see the Command window

8. **A way down into an instance that has no view** (`hi_descend_no_views_say`, the one
   sentence of `hi_descend_do_body` and `hi_descend_dialog_body`), where the way down was
   pressed: `No views found for <instance>; see the Command window`. A way down that was typed
   is answered in the Command window alone, as issue 1988's refusals are.

**Doors that already said a short form where you look, and need nothing** (each built before
this change): the refused Direct Plot (`ase::ui::dp_refused_short`, issue 2276); a plot that is
not made and a selected result that is not read (`ase::ui::plot_why`, issues 2147 and 2236); a
refused Shift-E in the Waveforms window (`wviewer::wave_sch_tell`, with `wviewer::wave_sch_more`
for the Command window's line: issue 2335); a held line of ASE-L in a replay, said over the
session's status bar (`ase::ui::replay_held_said`); `Netlist and Run` and `Run` of the session
window asked while a run of the session goes on, said over that window's status bar until the
run ends (`ase::ui::busy_said`, issues 1948 and 1968; row `X6` of
`test_ase_status_bar_says_it_1948`, and row `P2321-K9` here; see the Limits for a short run);
the run key of the sheet in that state, and that key pressed while the editor is busy, for
which the Command window comes in front of the sheet with the keyboard left on the sheet
(`ase::run_refuse`, `ase::ui::ciw_front`, issue 2068); a run directory that is refused, said in its own
form's status label (`ase::ui::rundir_refuse`); the doors of issues 1970, 1988 and 2174
(`xschem::field_say`).

**Where the short line is on the screen**, measured in the user's form (the workarea's start
line, a copy of the user's settings, tabs on, a private Xvfb under openbox; real keys and a real
pointer in the logs `rep_768.txt` and `rep_1440.txt`, the earlier ones `after_*.txt` and
`fit_*.txt`, in `/home/analog/gbs15/R15/P/reh/logs/`; the pictures in `reh/shots/`). The status
line lies over no button and no field of its window at any size (it is the label at the foot of
the schematic window, left of the red field).

| screen | the schematic window | its status line |
|---|---|---|
| 1366x768, the user's window places | 1307x1040+51+30, taller than the screen | rows 1099 to 1120 of 768: past the screen's lower edge |
| 1920x1080, the user's window places | 1307x1040+605+30 | rows 1099 to 1120 of 1080: past the screen's lower edge |
| 2560x1440, the user's window places | 1307x1040+844+183 | rows 1252 to 1273 of 1440: whole on the screen, the words whole |
| 1366x768, the window sized to the screen (1300x640+20+20) | whole on the screen | rows 689 to 710 of 768: whole on the screen, the words whole |
| 1920x1080, the window sized to the screen (1300x940+300+20) | whole on the screen | rows 989 to 1010 of 1080: whole on the screen, the words whole |

At 2560x1440 each line of the schematic window was read off the picture after the real key: the
run key with no session, `n`, `w` then `n`, a wire drawn and `n` with the next wire in hand; and
after `Flat netlist` unticked and `n` again the pointer's readout. At 1366x768 the program's
record holds the same lines and none of them is on the screen (Limits). The line of a state that
did not load is over the session window's status bar, whole and on the screen, at both sizes
(two rows of text; rows 527 to 573 of 768, and 1361 to 1407 of 1440).

**ASE-L, in the same form** (the scratch sheet in a library of the throwaway HOME, `Flat netlist`
ticked, Tools > `Launch ASE-L`, Simulation > `Netlist and Run`; logs `ase_768.txt`, `ase_1080.txt`,
the picture `reh/shots/ase_768_D1.png`): the line over the session window's status bar holds the
sentence right after the press and after the run has ended (two lines of text, over no button of
that window, on the screen at both sizes); the Simulation Log, which comes up in front, says it
under `--- ASE-L about this run (not simulator output; not in the log file) ---`; the schematic
window's status line holds its own short form. The cure followed (`Flat netlist` unticked,
`Netlist and Run` again): the line over the status bar is gone.

## Limits

- **A window that is restored taller than the screen has its status line below the screen's
  edge**, and with it every short form said there (this issue's, and those of issues 1970, 1988,
  2174 and 2276). With the saved window of 1307x1040 the line is in view from a screen of about
  1150 lines up (measured whole at 1200 and at 1440 lines); on screens of 768 and of 1080 lines
  the doors that write the schematic window's status line (the flat netlist, the replay door,
  no ASE-L session, the Quit, the way down) say their line where it cannot be seen. The line
  over the ASE-L status bar and the Waveforms window's row are in view at both. Not cured here
  (Open 1); cured by issue 2339, which cuts the main window to the screen when it is restored.
- **No Command window at all** (a start with `--nolog`) and **no display**: nothing is said short;
  the door's older way stands (the flat netlist's sentence and the replay's end sentence go to the
  error output; row `P2321-N5`).
- **What keeps the short form out of a schematic window's status line** (the Command window has
  the sentence all the same): a line of ANOTHER door that the window still holds in its reading
  time (row `P2321-F2`; a held short form of this issue gives way to the next one, row
  `P2321-K8`); and, in the window the editor is on, a move, a copy, a stretch or a placement
  (a symbol, a text, a pin or a label, a paste) under way: the status line is that gesture's
  readout (rows `P2321-K5` for a move, `P2321-K5b` for a copy, `P2321-K5c` for a paste; a stretch, a text, a
  pin, a label and a symbol being placed are named by their bits in `xschem::short_say` and
  were not driven by a row). Nothing else: an armed tool, a wire or a shape in hand do not
  (rows `P2321-K3`, `P2321-K4`).
- **With the netlist key the warning of a flat netlist is read in the Command window only
  where a move, a copy, a paste or a placement was under way.** The netlist key gives that
  gesture up before the netlist is made and says so in the status line (`Move given up, as
  Escape does: the netlist is made from the sheet as drawn`, `Netlist: pending paste abandoned`
  and their kind: an older rule). That line stays, the short form is not said over it and is
  not said later; the status line has no word of the warning. The state of rows `P2321-K5`,
  `P2321-K5b` and `P2321-K5c` (the gesture still under way when the short form is asked for) is met by a
  door that does not give the gesture up: a key that needs an ASE-L session, pressed with a
  move in hand; the rows reach it by `proc netlist`, not by the netlist key.
- **A netlist that fails before `proc netlist` is asked leaves the line standing.** The flat
  netlist written (the line up), then a netlist folder that cannot be made (a name under a
  file) and the netlist key: a box says `can't create directory ...`, and under it the status
  line still reads the short form of the netlist before. A failure inside `proc netlist` takes
  it down. Nothing built.
- **`Netlist and Run` of the session window under a run that ends at once.** The sentence over
  the status bar goes when that run ends (issue 1968), so under a run of a fraction of a
  second it is up for that long; the Command window has the sentence, and it came forward to
  just under the session window the entry was pressed in, where that window can lie over the
  sentence (measured in the user's window places). Nothing built: the door is older and as it
  was.
- **A window the editor is not on.** A line asked for another window (`-win`) follows the
  editor's own polite rule there: nothing is written while anything is in hand in that window,
  an armed tool too. A tab that is not in view gets the line when it comes in front, not where
  the person looks at that moment. Where the window is a Waveforms window the line goes on its
  status row. A held short form of this issue stands there too until its reading time is
  over (it gives way only in the window the editor is on). No door of this issue asks for
  another window.
- **With the Command window in view the sentence is said twice**, there and short.
- **The three doors of the replay that are left**: a stop at a line that fails (the Command
  window comes forward, issue 2252: in view), a stop at the log's quit line, and a log whose
  first bytes cannot be set aside: the last two say their sentence in the Command window alone,
  as before; not driven, not built.
- **The line over the ASE-L status bar goes up at the session window's next change of status**,
  not at the moment the menu bar's `Netlist` of the schematic window wrote the file (issue 2126's
  rule for a notice that begins with a netlist), and it counts the comment lines of the file: a
  hand-written comment line that begins `** flat netlist: ` counts too. The file is read once
  per state of the file (its time and its size): the same file written again inside the same
  second with the same size keeps the old answer.
- **The Campaign form's note, Campaign Results and Export for Optimizer** do not say the flat
  netlist's line; the Simulation Log does.
- **The Waveforms window's row.** A clipped name need not tell two curves apart: the shares of
  two transistors of one model of the tree's PDK clip to the same words (the row points at the
  Command window, which has the name). The row is cut where the window is narrower than its
  words: whole at 683 wide (the window as it comes up on a screen of 1366) and at 960, cut
  below about 650 (row `P2321-S1` holds the row whole at 683 wide with the fixture's name).
- **A state that did not load is said where the session has a window.** A state loaded into a
  session that is gone (`ase::ui::load_state_commit`: `ase: no ASE-L session is open under
  '<key>'; the state was NOT imported.`) has no window to say it in; the Command window alone,
  as before.
- **Not driven by a press, by name** (their sentences exist in the product, and the short forms
  stay as built; no press that was tried reaches them):
  - **The way down with no view** (`hi_descend: no views found for <instance>`): three presses
    tried. A current source, and an instance whose symbol is not there, both list views and the
    Descend form comes up; an instance whose schematic is a generator (Ctrl-X, `e`, Shift-E,
    Ctrl-E and Edit > `Push schematic`) lists the symbol itself as a view and the form comes up
    too, and with that symbol's file gone the key says issue 1988's line. The short form is
    held by a row on the door's worker (row `P2321-Q2`).
  - **The Quit's two sentences** (rows `P2321-Q1`, `P2321-Q3`, with the Quit's boxes stood in
    for). At the real boxes (Ctrl-Q with a second tab that holds an unsaved wire: the box `Ask
    Save`, a click on its `Cancel`) nothing is said, rightly: the designer chose. `Quit stopped:
    a window with unsaved changes is busy` needs the pressed window's own busy count raised (a
    property form that is up does not raise it); `Quit stopped: nothing was closed` needs fifty
    looks whose answers keep changing.
  - **A state file that is gone, at the Load State browser.** Pressed there with real clicks, a
    file that is no state says the line of door 6 and a good state next takes it down. A view
    whose file was taken away before the OK is answered by the browser's own line (`no <view>
    view for <lib>/<cell>`, in view) and the browser stays: `ase: state file not found: <file>`
    is reached by a script, a replayed line (`ase::ui::load_state_replay`) or the question
    about unsaved edits answered after the file went (row `P2321-L2` is on the worker).
- **`ase::ui::run_for_window`'s `ase: could not switch to the design window <window>`** is said
  in the Command window alone: not driven, not built.
- **Every other sentence said in the Command window alone is as it was.** The list below is
  what a scan of the source gave on 17 December 2026; nothing in the tree makes it again, so
  it is a record of that day and not a fence. Where an entry reads `"$msg"`, `"$m"`, `"$l"`,
  `"$head"` or `"[lindex` it names no sentence: the sentence is built elsewhere and the scan
  shows the variable. The scan went per sentence (every call of `ciw_echo`,
  `wviewer::echo`, `ase::echo`, `xschem::notify`, `xschem::notify_safe` and `replay_say` whose
  sentence is a refusal, a stop or something not done; it reads text, so a short form said by
  the proc's caller is not seen, and of a sentence built elsewhere it shows the variable) names
  these, by proc and by the sentence's first words, as having no way in view in the three
  lines before the call and the eight after it:

  - `src/ase.tcl`:
    - `ase::plot_dest_default`: "ase: bad ase_plot_dest '$raw', using Replace (use append, replace, newsubwin or newwin)"
    - `ase::plot_after_sim_default`: "ase: bad ase_plot_after_sim '$raw', using 1 (use 1 or 0)"
    - `ase::sim_features_at`: "ase: asking $resolved what it has raised: [lindex [split $ans"
    - `ase::sim_capabilities_path`: "ase: measuring $p raised: $zerr"
    - `ase::variant_frame`: "ase: describing what $sim can do raised: $notes"
    - `ase::cosim_shim_notes`: "ase: checking the co-simulation files for $sim raised: $v"
    - `ase::sim_load_conf`: "$ase_seed_serr"
    - `ase::probe_report`: "[lindex"
    - `ase::run_precheck`: "$msg"
    - `ase::preflight_notes`: "ase: checking the command lines for $sim raised: $notes"; "$msg"
    - `ase::preflight_fix_includes`: "ase: pre-flight — nothing was rewritten in the include files of session '$key': applied al"; "ase: [dict get $r why]"; "ase: pre-flight — nothing was rewritten in the include files of session '$key': the $nblk"; "ase: pre-flight — nothing was rewritten in the include files of session '$key': no .nodese"
    - `ase::include_blocked_said`: "ase: include file '[dict get $f path]' is not edited: [dict get $f why]. $verb [ase::inclu"
    - `ase::preflight_fix_all`: "ase: [dict get $c why]"; "ase: pre-flight — nothing was rewritten for session '$key': the pre-flight found nothing i"
    - `ase::preflight_session_commit`: "ase: pre-flight — nothing was rewritten in session '$key': [expr {$nskip ?"
    - `ase::preflight_gate`: "ase: the [lindex $eb 0] analysis [lindex $eb 1]"; "$l"; "$head"
    - `ase::op_cards_capture`: "ASE: save_op_params is on but op_annot::save_cards is not available in this session; no de"; "$msg"; "ASE: no device OP save cards were added — $block"; "ASE op cards: [string map [list \n { } \r { }] $w]"; "ASE: no device below this cell produced an OP save card — no registered op_annot PDK descr"
    - `ase::with_design_current`: "$berr"
    - `ase::netlist`: "$::ase::left_above_note"
    - `ase::run_deck`: "ase: d_cosim model '$cm': $cdetail"; "ase: d_cosim model '[dict get $e model]' is instantiated [llength [dict get $e insts]] tim"; "ase: left out of the VCD, because the export command cannot take these digital node names:"
    - `ase::run_done`: "ase: *** CO-SIMULATION PROBLEM ($dcode, $dn occurrence[expr {$dn == 1 ? {} : {s}}]): $dmsg"; "[ase::lbl_run_first_error"
    - `ase::cosim_supply_say`: "$n"
    - `ase::attach_dbs`: "ase: NOT ATTACHED -- [file tail $rawfile]: [dict get $verdict why]"
    - `ase::open_state`: "ase: no '$view' view for $lib/$cell"; "$err"
    - `ase::design_of_current`: "$r"
    - `ase::plot_mode_for_current`: "ase: no waveform viewer open for $key -- open it first (ASE-L Tools > Waveform Viewer, or"
    - `ase::show_in_browser_for_current`: "ase: could not switch to the design window $win"; "ase: the simulation data is read below this session's design; cannot map the schematic pos"; "ase: no waveform viewer could be opened for $key"; "ase: signal browser: $m"; "ase: signal browser: $nm"
    - `ase::window_number_for_current`: "ase: session $key has no ASE-L window open"
    - `ase::campaign_step`: "ase: campaign $tok ran longer than [ase::campaign_shard_timeout] s and was stopped; the ca"
    - `ase::campaign_run`: "$l"
    - `ase::campaign_rerun`: "ase: [ase::campaign_shard_id $idx] was stopped while it ran again: that point is shown as"
    - `ase::stimuli_nvec`: "ASE: this deck was rendered from a netlist artifact that carries no captured OP save cards"; "ase: [dict get $s why]"; "ase: result -- this log says the simulator ran with casemode=distinguish although the run"; "$clash"
  - `src/ase_window.tcl`:
    - `ase::ui::delete_selection`: "ase: nothing selected"
    - `ase::ui::bus_saves_say`: "$mo"; "$m"
    - `ase::ui::sod_case_mode`: "ase: cannot resolve this session's requested case mode ($m) — writing FOLDED expressions"
    - `ase::ui::temp_commit`: "ase: temperature must be numeric"
    - `ase::ui::fit_layout`: "ase: $err"
    - `ase::ui::fit_height`: "ase: $err"
    - `ase::ui::add_variable_ok`: "ase: variable name must not be empty"; "ase: variable '$name' already exists"
    - `ase::ui::variable_editor_ok`: "ase: variable name must not be empty"
    - `ase::ui::output_editor_ok`: "ase: output expression must not be empty"; "ase: $ex"
    - `ase::ui::select_on_design`: "ase: no design canvas to select on ($ctx)"
    - `ase::ui::sod_drop`: "$msg"
    - `ase::ui::sod_end`: "[ase::ui::dp_gone_words"
    - `ase::ui::sod_click`: "[ase::ui::sod_elsewhere_notice"; "ase: Plot Difference — this click could not be read ($err); click again, or press ESC to l"; "ase: the pin test of this click failed ($term) — the click is treated as one on a wire or"; "ase: nothing to queue there — click a wire or a net label for a voltage, an instance pin f"
    - `ase::ui::sod_up`: "ase: [ase::ui::sod_mode_name $key] — the rectangle was ended by another command before the"; "ase: [ase::ui::sod_mode_name $key] — the rectangle could not be read ($err); drag again, o"; "ase: [ase::ui::sod_mode_name $key] — this click could not be read ($err); click again, or"
    - `ase::ui::sod_esc`: "ase: [ase::ui::sod_mode_name $key] — rectangle cancelled, nothing taken"
    - `ase::ui::sod_rect`: "[ase::ui::sod_elsewhere_notice"
    - `ase::ui::sod_hi_take`: "ase: $what — the highlights that were on the schematic are set aside; they come back if th"
    - `ase::ui::sod_terminal_pick`: "ase: cannot name the terminal current of $iname pin $pname — [dict get $nm why]; place an"; "ase: nothing queued for $iname pin $pname — $why; rename the instance or the port, or plac"; "ase: nothing queued for $iname pin $pname — $why; rename the instance, or place an ammeter"
    - `ase::ui::repair_currents`: "ase: current '$old' is not in the results database — plotting its own spelling '$new'"; "ase: current '$old' is not in the results database and [llength $cands] names in it match"
    - `ase::ui::dp_finish`: "ase: op results have no sweep — nothing to plot"; "ase: cannot open the waveform viewer for $key"; "[ase::ui::lbl_plot_picked_unread"; "ase: cannot plot '$ex': $err$nz2148$from"; "$ns2276"
    - `ase::ui::dp_opened_close`: "ase: Direct Plot — nothing was plotted, so the Waveform Viewer it had opened is closed aga"
    - `ase::ui::pd_click`: "ase: $s"
    - `ase::ui::pd_end`: "ase: Plot Difference cancelled — nothing plotted"; "ase: Plot Difference — the plot failed ($r); nothing plotted. Press the key and click the"
    - `ase::ui::pd_finish`: "$h — $what not plotted: cannot open the waveform viewer for $key; open it from the session"; "$h — $what not plotted: the session's results file is gone; run again, then press the key"; "$h — $what not plotted: [file tail $pf], the file picked in Results > Select, no longer ho"; "$h — $what not plotted: the session's results no longer hold the [ase::diff_word $an] anal"; "$h — $what not plotted: the waveform viewer could not be switched to the results in $rf, a"; "$h — $what not plotted: [dict get $r msg]"; "$h — $what not plotted: $why"
    - `ase::ui::plot_difference`: "ase: Plot Difference — nothing armed: the trace is made by the Calculator, and this xschem"; "ase: Plot Difference — no simulation results yet — run first, then press the key again"; "[dict"
    - `ase::ui::annot_ensure_loaded`: "ase: [file tail $path] is from an earlier run than the circuit now on screen, so it was no"; "[ase::ui::annot_fail_msg"
    - `ase::ui::annot_apply`: "ase: this session's design window is not open, or switching to it was refused, so there is"; "ase: transient annotation is not available in this installation. The helper it needs was n"
    - `ase::ui::open_viewer`: "ase: the waveform viewer could not be opened: $err"
    - `ase::ui::sel_away_unread_say`: "ase: $say; nothing was read in its place, the Waveform Viewer shows what it showed"
    - `ase::ui::sel_away_say`: "wviewer: $say; the last run was read instead: $lab"; "wviewer: $say; $lab was read instead"
    - `ase::ui::rsave_replay`: "ase: the replay did not save the results as '$name' again ($why); it goes on, and Results"
    - `ase::ui::edit_variable_first`: "ase: nothing selected"
    - `ase::ui::edit_output_first`: "ase: nothing selected"
    - `ase::ui::edit_analysis_first`: "ase: nothing selected"
    - `ase::ui::chana_show`: "ase: $_nzerr"
    - `ase::ui::chana_ok`: "[ase::analysis_commit_refusal"; "[dict"; "ase: [lindex $_nzw 1]"
    - `ase::ui::nz_traced`: "ase: $err"
    - `ase::ui::chana_options`: "[ase::analysis_commit_refusal"
    - `ase::ui::chana_x_add`: "ase: option name must not be empty"; "[dict"
    - `ase::ui::chana_x_ok`: "[ase::analysis_commit_refusal"; "[dict"
    - `ase::ui::setup_dialog`: "[ase::analysis_commit_refusal"
    - `ase::ui::setup_ok`: "[ase::analysis_commit_refusal"; "ase: [lindex $worst 2]"
    - `ase::ui::matrix_dialog`: "[ase::analysis_commit_refusal"
    - `ase::ui::design_ok`: "ase: Library, Cell and View are all required"; "ase: '$v' is not a schematic view of $l/$c"
    - `ase::ui::incdlg_add_ok`: "ase: Include Files: $st"
    - `ase::ui::opt_refused`: "$msg"
    - `ase::ui::listdlg_edit_first`: "ase: nothing selected"
    - `ase::ui::listdlg_ok`: "ase: '[lindex [dict get $cfg heads] 0]' must not be empty"; "$why; nothing was set."
    - `ase::ui::listdlg_delete`: "ase: nothing selected"
    - `ase::ui::save_all_commit`: "ase: no ASE-L session is open under '$key'; the Save All settings were NOT applied."
    - `ase::ui::load_state_commit`: "ase: no ASE-L session is open under '$key'; the state was NOT imported."
    - `ase::ui::save_state_ok`: "ase: Library, Cell and View are all required"; "[ase::ui::save_as_not_a_state_msg"
    - `ase::ui::do_save_state_as`: "ase: no ASE-L session is open under '$key'; the state was NOT saved to $l/$c/$v."; "[ase::ui::save_as_not_a_state_msg"; "ase: cannot save $l/$c/$v: $err"; "ase: cannot create view $l/$c/$v: $err"; "ase: created view $l/$c/$v did not resolve"; "ase: cannot write $target: $err"
    - `ase::ui::show_log`: "$err"
    - `ase::ui::set_plot_dest`: "ase: bad plot destination '$req' (use Append, Replace, New SubWin or New Win)"
    - `ase::ui::set_plot_after_sim`: "ase: bad value '$req' for auto plot after simulation (use 1 or 0)"
    - `ase::ui::reload_undrawn`: "ase: no curve for $whos: $why"
    - `ase::ui::evaluate_outputs`: "[ase::ui::lbl_run_failed"; "[ase::ui::lbl_plot_outputs_none]"
    - `ase::ui::plot_outputs`: "[ase::ui::lbl_plot_picked_gone"; "ase: the waveform viewer could not be opened: $err"; "[ase::ui::lbl_plot_picked_unread"
    - `ase::ui::auto_plot`: "[ase::ui::plot_refused_line"; "$line"; "ase: op results have no sweep — nothing to auto-plot"; "ase: no raw file from the run — nothing to auto-plot"
    - `ase::ui::run_finished`: "[ase::ui::lbl_run_failed"; "[ase::ui::lbl_conv_failed_nodes $_nc]. [ase::ui::lbl_conv_door_hint]"
    - `ase::ui::repair_apply`: "$n"
    - `ase::ui::no_session_said`: "ase: no ASE-L session named $key is open in this xschem; the line was not carried out."
    - `ase::ui::run_for_window`: "ase: could not switch to the design window $win"
    - `ase::ui::do_stop`: "ase: Stop is not available on Windows"
    - `ase::ui::conv_ok`: "ase: [lindex $l 2]"
    - `ase::ui::remedy_apply`: "ase: [lindex $l 2]"
    - `ase::ui::camp_ok`: "ase: [lindex [lindex $bad 0] 2]"
    - `ase::ui::camp_axis_editor`: "ase: $msg"
    - `ase::ui::camp_axis_ok`: "ase: [lindex $bad 0]"
    - `ase::ui::runquit_say_stopped`: "[ase::ui::lbl_button_run_stopped"
  - `src/ciw.tcl`:
    - `ciw_capture_puts`: "[lindex"
    - `ciw_exec`: "A command is still under way (a box may be waiting for its answer): answer it first. This"; "$res"
  - `src/cmdmode.tcl`:
    - `cmdmode::suspend_all`: "cmdmode: suspend of '$key' failed: $r"
    - `cmdmode::resume_all`: "cmdmode: resume of '$key' failed: $r"
  - `src/wave_viewer.tcl`:
    - `wviewer::open`: "wviewer: unknown ASE session '$token'"; "wviewer: [lindex $v 1]"
    - `wviewer::owned_clear`: "wviewer: no waveform viewer window to replace a plot in"
    - `wviewer::reload`: "wviewer: no waveform viewer window to reload"; "wviewer: a simulation of this session is running; reload when it has finished"; "wviewer: nothing to reload: [file tail $gone] is no longer in [file dirname $gone]; the vi"; "wviewer: nothing to reload: no result file is attached to this window"; "wviewer: could not reload [file tail $rf]: nothing was read[expr {$type ne {} ?"; "wviewer: $g_say; the last run was read instead: [wviewer::db_label $rf $type]"; "wviewer: $g_say; [wviewer::db_label $rf $type] was read instead"; "wviewer: [wviewer::result_name $rf] ends early: its file holds fewer points than its heade"
    - `wviewer::one_point_say`: "wviewer: $what holds one point[expr {$nd > 1 ?"
    - `wviewer::undrawn_say`: "wviewer: [expr {$many ? {traces} : {trace}}] $whos [expr {$many ? {have} : {has}}] no curv"; "wviewer: [expr {$many ? {traces} : {trace}}] $exw [expr {$many ? {have} : {has}}] no curve"
    - `wviewer::overlay_latest`: "wviewer: no waveform viewer window to overlay a result in"; "wviewer: a simulation of this session is running; overlay its result when it has finished"; "wviewer: nothing to overlay: no result file is attached to this window"; "wviewer: could not overlay [file tail $rf]: nothing was read[expr {$type ne {} ?"
    - `wviewer::expr_remake`: "$msg"
    - `wviewer::attach_raw`: "ase: digital database not attached (missing or unreadable): $v"
    - `wviewer::restore`: "wviewer: results database not re-attached: $p ($t) — [join $vs {, }] will draw NOTHING (th"; "wviewer: results database not re-attached: $p ($t)"
    - `wviewer::new_subwin`: "wviewer: no waveform viewer window to add a subwindow to"
    - `wviewer::close_subwin`: "wviewer: no waveform viewer window to close a subwindow in"; "wviewer: only one subwindow -- nothing to close"
    - `wviewer::clear_subwin`: "wviewer: no waveform viewer window to clear a subwindow in"
    - `wviewer::keep_strips`: "wviewer: no waveform viewer window to keep strips in"; "wviewer: bad strip index '$gi' (0..[expr {$n - 1}])"
    - `wviewer::keep_selected_strips`: "wviewer: no waveform viewer window to keep the selected waveforms' strips in"; "wviewer: Keep Selected Only: the viewer cannot be read while another command is under way,"
    - `wviewer::set_plot_mode`: "wviewer: no waveform viewer window to set the plot mode on"; "wviewer: bad plot mode '$req' (use single, multi or invert)"
    - `wviewer::set_target_strip`: "wviewer: no waveform viewer window to set the target strip on"
    - `graph_marker_changed`: "wviewer: marker push failed: $e"
    - `wviewer::marker_changed`: "wviewer: marker push skipped (rects=$nrect model=[llength $gs])"
    - `wviewer::move_strip`: "wviewer: no waveform viewer window to reorder strips in"; "wviewer: bad strip index '$v' (0..[expr {$n - 1}])"; "wviewer: strips $from and $to are in different subwindows -- a strip moves within its own"
    - `wviewer::strip_drag_release`: "wviewer: marker drag refused: $emk"
    - `wviewer::set_drag_cursor`: "wviewer: this X cursor theme has no \"
    - `wviewer::move_trace`: "[wviewer::land_why"; "wviewer: no waveform viewer window to move a trace in"; "wviewer: bad strip index '$v' (0..[expr {$n - 1}])"; "wviewer: bad trace index '$from_ti' on strip $from_gi (0..[expr {$nt - 1}])"
    - `wviewer::move_traces`: "[wviewer::land_why"; "wviewer: no waveform viewer window to move traces in"; "wviewer: bad strip index '$to_gi' (0..[expr {$n - 1}])"; "wviewer: bad trace pair '$p' (expected {gi ti})"; "wviewer: bad strip index '$gi' (0..[expr {$n - 1}])"; "wviewer: bad trace index '$ti' on strip $gi (0..[expr {$cnt - 1}])"
    - `wviewer::move_trace_to_new_strip`: "[wviewer::born_why"; "wviewer: no waveform viewer window to move a trace in"; "wviewer: bad strip index '$from_gi' (0..[expr {$n - 1}])"; "wviewer: bad trace index '$from_ti' on strip $from_gi (0..[expr {$nt - 1}])"; "wviewer: strip $from_gi has nothing to separate (one drawn trace)"
    - `wviewer::split_strip`: "[wviewer::born_why"; "wviewer: no waveform viewer window to split a strip in"; "wviewer: bad strip index '$gi' (0..[expr {$n - 1}])"; "wviewer: strip $gi is already split (one drawn trace)"
    - `wviewer::history_step`: "wviewer: no waveform viewer window to $dir in"
    - `wviewer::clear_all`: "wviewer: no waveform viewer window to clear"
    - `wviewer::grid_apply`: "wviewer: no waveform viewer window to toggle the grid in"; "wviewer: bad grid state '$want' (expected 0/1 or {})"
    - `wviewer::default_text_size`: "wviewer: wviewer_text_size '$::wviewer_text_size' is not an integer $lo..$hi; using 14"
    - `wviewer::set_text_size`: "wviewer: no waveform viewer window to set the font size in"; "wviewer: bad font size '$pt' (expected an integer $lo..$hi)"
    - `wviewer::browser_sea_plot_idx`: "signal browser: nothing selected to plot"; "signal browser: $errs"; "signal browser: [lindex $e 0]: [lindex $e 1]"
    - `wviewer::browser_plot_ids`: "signal browser: nothing selected to plot"; "signal browser: $errs"; "signal browser: [lindex $e 0]: [lindex $e 1]"
    - `wviewer::browser_descend_path`: "signal browser: could not reach the design window"; "signal browser: $m"
    - `wviewer::browser_say`: "signal browser: $m"
    - `wviewer::browser_toggle`: "wviewer: no waveform viewer window to toggle the signal browser in"; "wviewer: bad signal browser state '$want' (expected 0/1 or {})"
    - `wviewer::delete_all_markers`: "wviewer: no waveform viewer window to delete markers in"
    - `wviewer::delete_all_markers_at`: "wviewer: delete all markers refused: $res"
    - `wviewer::delete_empty_strips`: "wviewer: no waveform viewer window to delete empty strips in"
    - `wviewer::delete_items`: "wviewer: no waveform viewer window to delete in"; "wviewer: bad strip index '$gi' (0..[expr {$n - 1}])"; "wviewer: bad trace pair '$p' (expected {gi ti})"; "wviewer: bad trace index '$ti' on strip $gi (0..[expr {$cnt - 1}])"
    - `wviewer::set_wave_hilights`: "wviewer: no waveform viewer window to highlight traces in"
    - `wviewer::hilight_traces`: "wviewer: no waveform viewer window to highlight traces in"; "wviewer: select a trace first (click it, or its legend name)"; "wviewer: bad highlight style '$style'"; "wviewer: $nm is $why — highlighting is analog-only"; "wviewer: at most [wviewer::wave_hilight_cap] highlighted traces"
    - `wviewer::unhilight_traces`: "wviewer: no waveform viewer window to un-highlight traces in"; "wviewer: select a trace first (click it, or its legend name)"
    - `wviewer::unhilight_all`: "wviewer: no waveform viewer window to un-highlight traces in"
    - `wviewer::apply_style_traces`: "wviewer: ad-hoc styles need utils/apply_hilight.tcl sourced (see cadence_style_rc)"; "wviewer: cannot parse highlight style: $row"; "wviewer: cannot install highlight style: $idx"
    - `wviewer::hilight_traces_at`: "wviewer: highlight refused: $e"
    - `wviewer::unhilight_traces_at`: "wviewer: un-highlight refused: $e"
    - `wviewer::unhilight_all_at`: "wviewer: un-highlight refused: $e"
    - `wviewer::apply_style_traces_at`: "wviewer: highlight refused: $e"
    - `wviewer::set_case_mode`: "viewer: could not set the case mode (no database loaded?)"
    - `wviewer::apply_range`: "wviewer::apply_range: [wviewer::log_why $k $v] (or {} to leave that end as it is). Nothing"; "wviewer::apply_range: $k '$v' is not a finite number; [wviewer::num_cure] (or {} to leave"; "wviewer::apply_range: $ka '[wviewer::log_say $lgs_ $va value]' and $kb '[wviewer::log_say"; "wviewer::apply_range: $ka and $kb are the same number ([wviewer::log_say $lgs_ $va value])"; "wviewer::apply_range: $k '$v' cannot be an end of strip [lindex $shl_ 0], which shares thi"
    - `wviewer::zoom_to`: "wviewer::zoom_to: '$how' is neither zoom nor pan; leave the word out for a zoom, or write"; "wviewer::zoom_to: no waveform viewer window is open for '$token' (it was closed, or the to"; "wviewer::zoom_to: the strips of this viewer cannot be read just now (it is being redrawn,"; "wviewer::zoom_to: [lindex $lw_ 1]. Nothing was changed."; "wviewer::zoom_to: $why. Nothing was changed."; "wviewer::zoom_to: the viewer's window could not be written just now (another window holds"
    - `wviewer::axes_apply`: "wviewer::axes_apply: no waveform viewer window is open for '$token' (it was closed, or the"; "wviewer::axes_apply: strip '$gi' is not in this viewer (it has [llength $gs] strips, count"; "wviewer::axes_apply: [wviewer::axes_why $j]. Nothing was changed."
    - `wviewer::key_filter`: "wviewer: delete refused: $edel"; "wviewer: marker key refused: $emk"
    - `wviewer::select_tab`: "wviewer: no waveform viewer window"; "wviewer: no tab '$id'"; "wviewer: cannot switch to the viewer window (context busy)"
    - `wviewer::new_tab`: "wviewer: no waveform viewer window"; "wviewer: cannot switch to the viewer window (context busy)"
    - `wviewer::close_tab`: "wviewer: no waveform viewer window"; "wviewer: only one tab - nothing to close"; "wviewer: no tab '$id'"; "wviewer: cannot switch to the viewer window (context busy)"
    - `wviewer::close_tab_ask`: "wviewer: tab '$name' was not closed: no window can ask here. [lindex [split $msg"
    - `wviewer::close_tab_answer`: "wviewer: tab '[lindex $said 0]' is not there any more: nothing was closed"; "wviewer: close tab refused: $up"
    - `wviewer::close_window_ask`: "wviewer: the Waveforms window was not closed: no window can ask here. [lindex [split $msg"
    - `wviewer::close_window_answer`: "wviewer: close refused: $up"
    - `wviewer::close_window_go`: "wviewer: close refused: $e"
    - `wviewer::close_window_door`: "wviewer: close refused: $up"
    - `wviewer::copy_traces`: "wviewer: no waveform viewer window"; "wviewer: cannot switch to the viewer window (context busy)"; "wviewer: nothing selected to copy"
    - `wviewer::paste_traces`: "wviewer: no waveform viewer window"; "wviewer: cannot switch to the viewer window (context busy)"
    - `wviewer::paste_payload`: "[wviewer::land_why"
    - `wviewer::new_tab_at`: "wviewer: new tab refused: $e"
    - `wviewer::close_tab_at`: "wviewer: close tab refused: $up"; "wviewer: close tab refused: $e"
    - `wviewer::copy_traces_at`: "wviewer: copy refused: $e"
    - `wviewer::paste_traces_at`: "wviewer: paste refused: $e"
  - `src/xschem.tcl`:
    - `newwin_refused_first`: "$rawline ($why)"
    - `newwin_descend_failed`: "[lindex"
    - `hi_descend_target_inst`: "hi_descend: no such instance: $inst"
    - `hi_descend_finish`: "hi_descend: view type '$vtype' does not descend; open it from the Library Manager"
    - `hi_descend_current`: "hi_descend: cannot select $instname"
    - `hi_descend_do_body`: "hi_descend: no view \"; "hi_descend: cannot derive lib/cell for the state view of $instname"
    - `hi_descend_pick_arm`: "hi_descend: select an instance to descend into"
    - `setglob`: "The folder $dir cannot be read: its list is empty. Choose another folder (file dialog)"
    - `text_unworked_rest`: "$m"
    - `netlist_unworked_end`: "$m"
    - `hierarchy_saves_can_write`: "$door: stopped before anything was $done or dropped. '[file tail $f]', a sheet above the o"
    - `quit_xschem`: "Quit: a window is busy, a dialog of the command under way in it is waiting for its answer."; "Quit: a window is busy, a netlist, a print or a list of its hierarchy is under way in it."
    - `waves_gate_blocked`: "$msg"
    - `fluid_trace_start`: "FLUID trace STARTED -> $path (a refused move will be saved as a test case beside it)"; "FLUID trace: could NOT open $fn"
    - `fluid_trace_stop`: "FLUID trace STOPPED -> $path"; "FLUID trace stopped (no file was open)"
    - `replay_of_itself`: "# replay: {$file} is being replayed already; its line that replays it again was not carrie"
    - `replay_action_log`: "# replay stopped at the quit line of {$file}: $res"
    - `replay_action_log_run`: "# replay: {$path} was not replayed ($why_)."
    - `replay_quit_line_force`: "$msg"
    - `replay_unsaved_ask`: "# replay of {$path} not started: answer the question that is already up."; "# replay of {$path} not started: this session holds unsaved work, and the question could n"; "# replay of {$path} not started: this session holds unsaved work. Save it, or start a fres"; "# the typed line held more than the replay: the whole line is in the session's log as a co"
    - `replay_action_log_dialog`: "# replay: the file chooser failed and nothing was replayed ($err). To give the file by nam"

## Open (the driver's choices, which the user can overrule; and what is the user's to decide)

1. **A window restored taller than the screen** (the first limit above): on a screen of 768 or
   1080 lines, in the saved window size, the status line is below the screen's edge. The driver
   keeps it out of this item and puts a card on the live page: a window restored larger than the
   screen is cut to the screen at the start, as a small item of its own.
2. **The line over the ASE-L status bar stands whether or not the Command window is in view**, as
   the notice of issue 1989 does (the driver's ruling: it stands). The other option: no standing
   line, a short form at the moment of the netlist only. To change: take the three lines of
   issue 2321 out of `ase::ui::nocards_show`.
3. **Every other sentence said in the Command window alone** (the list under Limits): one rule for
   all of them is not built. For the Waveforms window's and ASE-L's own ways the one place would
   be `xschem::notify`, and it would then write a short form for every sentence, the records too.
4. **Always, or only while the Command window is out of view?** Built now: always (the driver's
   ruling after the second reading). The other option, as first built: only while the program
   takes the pane to be out of view, which cost the states it cannot tell. To change back: a
   test at the head of `xschem::short_say`.
