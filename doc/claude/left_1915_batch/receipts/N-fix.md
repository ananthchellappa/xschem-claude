# N-fix: a walk of the hierarchy holds the window it was started in (issue 1924)

Fix agent of item N of the second round. Clone `/home/analog/gopn`, branch
`guard-netlist-abort`, on `6db32a636`; the work is left uncommitted. Reference build
`/home/analog/gopa` (read only, its binary through its own `gated_xschem.sh`). Probes,
fixtures and logs: `/home/analog/gbs15/N/`. Every run went through `nice -n 15 ionice -c 3`
on a private Xvfb (`env -u DISPLAY AUDIT_DISPLAY=private`), one xschem at a time.

## What was built

`src/scheduler.c`: three static functions above `xschem_cmds_a()`.
`window_hold()` raises `xctx->semaphore` and answers the context. `window_release()` lowers
the count on that context (not on `xctx`), and when another context is current and the held
one still exists (`window_ctx_exists()`, a look through `get_save_xctx()`), goes back to it
with `new_schematic("switch", ...)`; when that is refused it says so on stderr and leaves
`xctx` where it is. A context that was closed meanwhile is not touched.

The `netlist` arm of `xschem_cmds_n()` calls `window_hold()` right after its "no window"
answer and `window_release()` on the line before the user's `netlist_postprocess` hook. The
arm is straight-line code between the two, so every road passes both: the five formats, the
"no netlisting mode" box, `-nohier`, `-keep_symbols`, `-noalert`, `-internal`, `-messages`,
`-erc`, a file name, and the netlist directory that cannot be made. The hook, the restore of
the netlist directory, the action log and the answer run after the release, as before.

## The siblings, each with what was done

- `xschem hier_psprint` and `xschem list_hierarchy` (`hier_psprint()`): hold and release
  around the walk, in their arms.
- `xschem hier_instances`: hold and release around `hier_instances()`. The function refused a
  busy window itself; with the count raised by its caller it would refuse every call, so the
  refusal moved into the arm (its only caller), with the same sentence and the same answer,
  and the function carries a note. Reading: this walk loads with no alert and skips a
  schematic that is not there, so I found no dialog on its road; the hold costs nothing.
- `xschem print`: does NOT walk the hierarchy in this tree (it calls `ps_draw()`,
  `print_image()` or `svg_draw()` for the sheet shown; `hier_psprint()` has two callers, the
  two arms above). Left alone.
- The `n` key and the Shift-N key: inside `callback()`, which holds the semaphore. Left.
- The command line's `-n` netlist (`src/xinit.c`): before any script, one window. Left.
- `xschem descend`, `descend_symbol`, `go_back`: single steps that refuse a busy window; not
  walks that come back. Read, not probed, not changed.

## The probes, before and after

`runp.sh <clone> <log> <bound> VAR=val ...` runs `p3.tcl` (the investigator's, with three
additions: `P_SEL=1` selects x1 first, `P_STEP=resize`, `P_START=list|print` with
`P_SUBSCH=1` for a schematic that cannot be read) or `PROBE=p1.tcl`.

| variant | reference build (`gopa`) | guarded build (`gopn`) |
|---|---|---|
| tabs off, no visit (control) | alive, netlist written (M1: `p3_w_none.log`) | alive, written (`after_p3_w_none.log`) |
| tabs off, pointer enters the other canvas | rc=134, `free(): invalid pointer` (`red_gopa_p3_w_enter.log`, my run) | alive, written, first window current (`after_p3_w_enter.log`) |
| tabs off, enters and clicks | rc=134 (M1) | alive, written (`after_p3_w_click.log`) |
| tabs on, detached tab, pointer enters | rc=134 (M1) | alive, written (`after_p3_t_enter_menu.log`) |
| tabs on, no visit | alive (M1) | alive (`after_p3_t_none_menu.log`) |
| tabs off, `xschem netlist`, pointer enters | rc=134 (M1) | alive, written (`after_p3_w_enter_script.log`) |
| tabs off, `n` key, pointer enters | alive (M1) | alive; count 2 while the alert is up, 0 after (`after_p3_w_enter_key.log`) |
| focus only, `mouse_follows_focus` 1 | alive (M1) | alive (`after_p3_w_focus.log`) |
| focus only, `mouse_follows_focus` 0 | rc=134 (M1) | alive, written (`after_p3_w_focus_mff0.log`) |
| pointer enters, a key typed there (`P_STEP=key`, not run in M1) | not run | alive, written (`after_p3_w_key.log`) |
| x1 selected, pointer enters | not run (aborts as above) | alive; x1 selected afterwards (`after_p3_w_enter_sel.log`) |
| `xschem list_hierarchy`, unreadable sheet, pointer enters | comes back in the OTHER window, `currsch=-1`, then `FATAL: signal 11`, rc=1 (`red_gopa_p3_w_enter_list.log`) | alive, first window current, `currsch=0` (`after_p3_w_enter_list.log`) |
| `xschem hier_psprint`, the same | the same end, rc=1 (`red_gopa_p3_w_enter_print.log`) | alive (`after_p3_w_enter_print.log`) |
| other window resized while the alert is up, `-d 1` | alive; the two Exposes are served by a visit that comes back (`ref_gopa_p3_w_resize.log`) | alive; the two visits are refused, see below (`after_p3_w_resize.log`) |
| step 2, menu-bar route (`p1.tcl`, `P_TOP=top.sch P_MOVE=1 P_VISIT=0 P_CLICK0=0`) | rc=134 (`ref_gopa_p1_detach_only.log`) | alive, netlist written; the state of step 1 is as before (`after_p1_detach_only.log`: `current=.x1.drw front=.drw widget=0`) |

## What holding the semaphore changed

1. Verbs that refuse a busy window. None is called from inside the hold: the Tcl hook
   `netlist` the driver calls (`proc netlist`, `src/xschem.tcl`) calls no gated verb, and the
   user's `netlist_postprocess` hook runs after the release (row S2 asks `xschem
   hier_instances` from it: answered). ASE-L's Netlist and Run, Recreate with the OP capture
   behind it, Find in design, `ase::netlist_in_place` and the cell view's silent netlists are
   the roads of the suites listed below; all green. What does change: while the alert of a
   menu-started netlist is up, a gesture that asks a gated verb (`hi_descend`, the file
   choosers, ASE-L's Netlist and Run key, `xschem descend`, `go_back`, a tab switch) is
   refused, as it always was under a key-started netlist. Before, such a gesture ran in the
   middle of the walk.
   **One road did refuse, and it was a suite's:** `test_netlist_keeps_selection_1923` went
   red on both arms (4 rows, bands H and W). Its stand-ins replace the Tcl proc `netlist`
   with one that asks `xschem descend` or `xschem new_schematic switch` from inside the
   driver, to make the netlister "come back" on another sheet or in another window and
   hold the guards of `netlist_sel_back()`. Under the hold both verbs refuse. I changed the
   two stand-ins (they set the count to 0 for their own step) and the W rows: the driver
   still ends in the other window (read inside the stand-in), the parked selection is still
   freed and not handed over, and the window the netlist was asked in is current again
   afterwards with its count at 0, which is `window_release()`'s way back and its only row.
   A user's own replacement of that proc that asks such a verb would be refused the same
   way; the shipped proc asks none.
2. A nested call leaves the count as found: row S4, and the `n` key probe (2 while the alert
   is up, 0 after).
3. The alert is answered and the netlist written: every probe above, rows W0 and T0.
4. `netlist_sel_keep()` / `netlist_sel_back()`: the selection is back after every walk (rows
   W and T, the `P_SEL` probe, `test_netlist_keeps_selection_1923` on both arms).
5. **The other window's own redraw during the alert does NOT happen any more.** The brief
   expected a borrow; it is refused. `switch_window()` (`src/xinit.c`) answers "busy" to a
   redraw-only visit when the current window's count is up, and `callback()` then serves the
   event in the current window. Measured with `-d 1` (the resize probe): on the reference
   build the two Exposes of the resized window are served by a visit that comes back; on the
   guarded build the same two lines are printed and the visits are refused. The window is
   usable afterwards: it takes the pointer, a full zoom and a redraw draw it (rows W11, T11).
   Its uncovered part stays unpainted until its next redraw. This is what a key-started
   netlist and every dialog that raises the count have always done. The cure is in
   `callback()` and `switch_window()`, which this item may not touch: Open 2 of issue 1924.
   A decision for the user.
6. Seen beside it, the same on both builds: after that resize the engine's width of the
   other window reads 500 with the canvas at 620 when the pointer enters it (Open 3).

## One thing I tried and did not do

Midway I read a red of my own suite (the selection gone after a visit) as the product's: an
Enter of the other window served in the held window, starting a paste there. I tried to add
a line to `callback()` that drops an event whose window could not be visited. The
permission system refused that edit, and I did not make it another way. The red was my
suite's (it deleted and undid without selecting again); the paste arm of
`handle_enter_notify()` needs a selection file, which only a copy under way writes.
`src/callback.c` is unchanged. The idea is Open 2 of issue 1924, for the user.

## Red first

The suite on the reference build, display arm (`red_gopa_suite_gui.log`, rc=134, taken
before row S10 existed): S1, S4 and S5 FAIL (the count is not raised), W0 passes (the
control), W1 FAILs (`.x1.drw` is current while the alert is up) and the process dies at W2
with `free(): invalid pointer`. Rows W2 to T16 cannot be shown red by the suite: the probes
above are their red. Without a display (`red_gopa_suite_nogui.log`): S1, S4, S5 and S10
FAIL, 7 pass; S10 reads 0 inside each of the list, the print and `hier_instances`, so each
sibling's hold has its row. The way back of `window_release()` is held by row W of
`test_netlist_keeps_selection_1923`, red on the reference build
(`red_gopa_suite1923_nogui.log`: 1 FAILED, the asked window is not current again).
No hold was taken out one at a time in a throwaway copy: the reference build stands in for
all of them out.

## Suites

All through `tests/headless/run_suites.sh` (`suites.sh` in the probe folder; logs in
`/home/analog/gbs15/N/suites/`), one at a time. "h" is `--nogui`, "d" a private Xvfb with
openbox. Every line is ALL PASS; the figure is the check count, then the `skip:` lines.

- `test_netlist_holds_window_1924`: h 11 checks, 6 skips; d 95 checks, 0 skips, three runs of three.
  Before row S10 was added: h 10, d 94 three times of three.
  As the regression driver starts it (`e_t1.sh`, copied and pointed at this clone, list
  `/home/analog/gbs15/N/list_n.txt`): arm h `T1-PASS`, 11 checks, 6 skips;
  arm d `T1-PASS`, 95 checks, nothing written into the tree (`e_t1_Nh2.txt`, `e_t1_Nd2.txt`).
- `test_netlist_keeps_selection_1923`: h 146 / 6, d 159 / 0, after its two stand-ins were
  adapted (before that: 4 FAILED on each arm, see above).
- `test_walks_leave_window_1916`: h 151 / 23, d 212 / 0.
- `test_ase_find_var_1909`: h 184 / 11, d 296 / 7.
- `test_placement_preview_doors`: h 210 / 2, d 212 / 0.
- `test_hier_pdf_links_1333`: h 89, d 89. `test_ps_valid_1350`: h 28 / 1, d 28 / 1.
- `test_issue_stamp`: h 102, d 102. `test_registered_banner_1626`: h 10, d 10.
  `test_no_untitled_litter`: h 21 / 1, d 21 / 1.
- `test_raw_read_dispatch`: h 139. **On a display it now ends ALL PASS (139 checks), three
  runs of three**; before the guard it died there (exit 134, Open 1 of issue 1919). It is
  NOT registered in `dcases` (the brief; Open 8 of issue 1919 still stands).
- The ASE-L suites that netlist, on the arms they are registered on: `test_ase_core` h 695,
  `test_ase_preflight` h 381, `test_ase_probe_deck_1724` h 230, `test_ase_unnamed_net` h 29
  and d 29, `test_ase_hier_pick_0161` h 22 and d 22, `test_ase_terminal_pick_1724` h 272 and
  d 272, `test_ase_cosim` h 342 / 1 and d 342 / 1, `test_ase_campaign_gui_1464` h 78 and
  d 163, `test_ase_trnoise_gui_1467` h 19 and d 65.
- The other suites that name a verb whose arm changed: `test_mem_undo_header_1914` h 20 and
  d 20, `test_own_hilight_stays_1918` h 72 / 1 and d 75, `test_vhdl_component_index_1611`
  h 18, `test_walk_keeps_file_time_1913` h 38 and d 38.
- `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. `git status --short`: no `~`
  file. `wc -m CLAUDE.md`: 39991. Build: serial `make -C src`, no warning in the two files
  touched (`make.log`, `make2.log`).

The full regression was not run (the driver gates).

## Not done, not measured

- No break-on-purpose build (each hold taken out in turn); see Red first for what stands in.
- `window_release()`'s refusal line (the way back refused, said on stderr) has no row.
- A window opened from inside a walk (by a hook) while the first is held: not probed.
- `xschem descend` and `go_back` with an alert and a visit: read only.
- Valgrind: not run.

## Decisions that are the user's

- The other road (steps 1 and 2 of the investigation): Open 1 of issue 1924.
- Whether an Expose of another window should be served while a window is held: Open 2.

## New defects

- Open 3 of issue 1924 (the engine's size of a window that is not current), both builds.
- On the reference build the list and the print with a visit leave the other window at
  level -1 (cured here; recorded because the investigation had only the netlist).

## Files changed

`src/scheduler.c` (`window_ctx_exists()`, `window_hold()`, `window_release()`; the `netlist`,
`hier_instances`, `hier_psprint` and `list_hierarchy` arms), `src/spice_netlist.c`
(`hier_instances()`: the busy refusal is its caller's), `tests/headless/test_netlist_holds_window_1924.tcl`
(new), `tests/headless/test_netlist_keeps_selection_1923.tcl` (two stand-ins, the W rows),
`tests/run_regression.tcl` (both lists, before `headless/test_no_untitled_litter`),
`doc/claude/issues/1924-*.md` (new), `doc/claude/issues/1919-*.md` (Open 1 and 7, stamp
`open=7`), `doc/claude/issues/NUMBERING.md` (1924 taken, the pointer at 1925; the two checks
of CLAUDE.md run first: no band, no file or reservation of that number in any clone),
`doc/claude/TEST_LESSONS.md` (three lessons in section 4), this receipt. No tip-of-the-day
question (nothing new on screen). `src/callback.c`, `src/xinit.c` and CLAUDE.md are unchanged.

Time: 06:36 to 07:16, 40 minutes of the 50.

## Close pass

After the verifier (`/home/analog/gbs15/driver/verify_N.md`, on commit `f3ccdcdb7`). 07:33 to
08:01 (28 minutes of the 40). Work left uncommitted. Probes of this pass: `/home/analog/gbs15/N/vq.tcl`, `vq3.tcl`,
`vq4.tcl` (the verifier's, pointed at my folder, `vq.tcl` with two steps more: File > Close
and Quit), logs in `/home/analog/gbs15/N/cp/` (`before_*` on the committed build, `after_*`).

**M1, the close button of the netlisting window: CURED.** On the committed build, each with
rc=134: the close button of a second window that netlists, from the menu and from the `n`
key; of the main window that netlists, tabs off and on. File > Close and Quit during the
alert: alive, nothing closed (their walk up the hierarchy is refused by `xschem go_back`).
Built: `window_close_refused()` (`src/xinit.c`) answers 1 for a context whose count is up
and puts one line in the session window (`ciw_echo`; stderr without a display):
"Close: this window is busy, a dialog of the command under way in it is waiting for its
answer. Answer the dialog first, then close the window." It is asked at the very top of
`destroy_window()` and `destroy_tab()` (through `window_path_ctx()`, the context a path
names) and at the top of the `exit` arm of the dispatcher. There is no one door: the `exit`
arm swaps the main window's sheet into another window before it reaches
`destroy_window()`, and ends the process without reaching it. After: all four alive, the
window there, the netlist written. Quit during the alert: closes nothing, says nothing,
alive, as before (rows W24, T24). Not probed: Quit while an alert is up at the top sheet;
the tab menu's Close (same arm). `destroy_all_windows()` / `destroy_all_tabs()` unchanged.

**M2, the other window unpainted after the netlist: CURED for the menu road.**
`switch_window()` notes the window whose redraw-only visit it refuses (`redraw_owed[]`);
`windows_redraw_owed()` (`src/xinit.c`), called by `window_release()` after the count is
lowered, sends each such window one Expose of its whole canvas through `callback()`: the
engine's own visit, the saved picture copied, the context back. Not while the current
window is still busy, not from a tab that is not in front. The verifier's pixel probe
(`cp/after_q3_menu.log`): `same_as_before=1` after the alert and after the pointer enters
(0 on the committed build); still 0 WHILE the alert is up. **Key road
(`cp/after_q3_key.log`): unchanged, 0 afterwards**, as on both builds before: that walk
ends inside `callback()` with its count up, so the debt stays noted. One call of
`windows_redraw_owed()` at the end of `callback()` would serve it; not made, as told.

**M3, the release has a row: DONE.** Row S11 (both arms): a replacement of the proc
`netlist` opens a window, so another context is current when the driver returns; the count
is lowered on the held window, which is current again, and the opened window's count is 0.
Mutants, each a temporary edit of `window_release()` undone and checked with `cmp` against
the kept copy (`scheduler.c.keep`), then rebuilt: A, no way back and no owed redraw: S11 red
on both arms, WP2 and TP2 red; B, the count lowered on `xctx`: S11 (and S12) red. The W row
of `test_netlist_keeps_selection_1923` no longer claims the count (its stand-in zeroes it).

**Low.** L3: every visit is read back before its row claims it (`ptr_win`, `[focus]`, the
size, the covered picture), CURED. L5: the `skip:` lines say what is true now. L1: LEFT with
a row: inside the hold `xschem descend` answers 0 and `xschem get descend_error` says `busy`
(row S12); making it raise the sentence would change its documented answer (1 or 0). L2 (a
window opened inside the walk costs the selection): LEFT, Open 5 of issue 1924.

**Seen on the way.** The picture rows sit before the resize rows: a window resized while it
is not the current one keeps the engine's old size (Open 3), and its picture after an
Expose is then not the one from before.

**Suites of the close pass** (all ALL PASS; h = `--nogui`, d = private Xvfb; logs
`/home/analog/gbs15/N/suites/*.K.log`, `*.L.log`): `test_netlist_holds_window_1924` h 14
checks (8 skips), d 124 checks three runs of three; as the regression driver starts it
(`e_t1_Kh.txt`, `e_t1_Kd.txt`): h `T1-PASS` 14, d `T1-PASS` 124.
`test_netlist_keeps_selection_1923` h 146, d 159. `test_walks_leave_window_1916` h 151,
d 212. `test_ase_find_var_1909` h 184, d 296. `test_placement_preview_doors` h 210, d 212.
`test_raw_read_dispatch` h 139, d 139. `test_issue_stamp` h 102, d 102.
`test_registered_banner_1626` h 10. `test_no_untitled_litter` h 21, d 21.
Every registered suite that names a close door (`xschem exit`, `new_schematic destroy`,
`close_schematic_window`, `quit_xschem`, `WM_DELETE_WINDOW`, `main_window_close`; the list
with its arms is `/home/analog/gbs15/N/close_suites.txt`), on the arms it is registered on:
31 runs on a display and 19 without, beside the ones named above, none red, none timed
out. The 25 suites of that list that no list registers were not run.
`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`; issue 1924's stamp is `open=5`.
`git status --short`: no `~` file. `wc -m CLAUDE.md`: 39991. Build: serial `make -C src`
after the header change (`make3.log`), no warning beyond the tree's `discards 'const'` ones;
after the mutants `src/scheduler.c` is byte for byte the kept copy (`cmp`) and was rebuilt
(`make4.log`).

Files of the close pass: `src/xinit.c` (`redraw_owed[]`, the note in `switch_window()`,
`window_close_refused()`, `window_path_ctx()`, `windows_redraw_owed()`, the first line of
`destroy_window()` and of `destroy_tab()`), `src/xschem.h` (two prototypes),
`src/scheduler.c` (the `exit` arm, `window_release()`), the two suites, issue 1924,
`doc/claude/TEST_LESSONS.md`, this receipt. `src/callback.c` unchanged.

## Repair of the close pass

After the verifier's second look (`verify_N.md`, "Second look: the close pass", on
`0afb7f7d2`). 08:15 to 08:50 (35 minutes of the 40). Uncommitted. Probes: `vc2.tcl` (the verifier's `c2.tcl`
pointed at my folder), `vq.tcl` (steps more: `forceexit`, `forcequit`, a second Quit after
the alert, `P_ONE=1` for one window); logs `/home/analog/gbs15/N/rp/after_*.log`; the
"before" of each state is the verifier's own log of the close-pass build
(`/home/analog/gbs15/Nv/logs/n_c2_*.log`) and of the reference build (`a_c2_*.log`).

**What was wrong.** `window_close_refused()` asked the window's count. The count is up
under every dialog and every foreground wait, so Quit and the close button were refused
during a foreground simulation, an ASE-L wait, a file dialog and the text dialog, with a
sentence about a dialog that was not there (H1); `quit_xschem` closed the other windows
before its last step was refused (M4); a script's forced exit with the count up no longer
ended the process (M6).

**H1 CURED.** A mark of its own: `xctx->walk_hold` (`src/xschem.h`, zeroed where the
context is made), raised by `window_walk_begin()` and lowered by `window_walk_end()`
(`src/xinit.c`) on the context it was raised on (the walks nest; the contexts are kept in
the order they began, so a caller needs no variable). Raised on both roads:
`window_hold()` / `window_release()` call the pair, and the Shift-N arm of `callback()` got
two lines, one after `netlist_sel_keep()` and one before `netlist_sel_back()`, and nothing
else (the `n` key goes through the dispatcher's arm). The edit of `src/callback.c` was
accepted by the permission system. `window_close_refused()` asks the mark alone.

The verifier's five states, close-pass build then repaired build (the reference does what
the repaired one does in each):
1. Foreground wait (`execute_wait`): Quit refused, the second window closed, the main one
   left; now the process ends (`after_ew_quit.log`). Main close button, one window: refused;
   now ends (`after_ew_wmmain.log`). Close button of the waiting second window: refused;
   now closed (`after_ew_wm2.log`).
2. ASE-L `ase::wait`: Quit refused and half closed; now the process ends
   (`after_ase_quit.log`).
3. File dialog (Ctrl-O): main close button refused; now ends (`after_open_wmmain.log`); the
   second window's button refused; now closed (`after_open_wm2.log`).
4. Text dialog (key t): main close button refused; now ends (`after_text_wmmain.log`).
5. `xschem set semaphore 1; xschem exit closewindow force`: went on; now ends
   (`after_script_exit_held.log`).
The four aborting gestures stay refused and alive, each with the dialog sentence and the
netlist written (`after_closeself_x1_menu.log`, `after_closeself_x1_key.log`,
`after_closeself_main_menu.log`, `after_tabs_closeself_main.log`).

**The sentences.** With a dialog of the walk up (`.alert`, or a box that holds the grab):
"Close: this window is busy, a dialog of the command under way in it is waiting for its
answer. Answer the dialog first, then close the window." A walk can also wait with no
dialog (the pdf conversion of a hierarchical print, a hook that waits); then: "Close: this
window is busy, a netlist, a print or a list of its hierarchy is under way in it. Close the
window when that has ended." Quit: "Quit: a window is busy, a dialog of the command under
way in it is waiting for its answer. Answer the dialog first, then quit." and "Quit: a
window is busy, a netlist, a print or a list of its hierarchy is under way in it. Quit when
that has ended."

**M4 CURED.** `quit_xschem` (`src/xschem.tcl`) reads `xschem get walk_hold`
(`windows_in_walk()`: how many windows are inside a walk) before anything; when one is,
nothing is closed and the Quit line is said once. Probe (`after_quit_two_menu.log`): two
windows, a menu netlist's alert up, Quit: the line, both windows there, the netlist
written; Quit again after the alert: the process ends. A forced quit is not asked.

**M6 CURED.** In the `exit` arm `force` passes the refusal on the road that ends the
process (the main window, nothing to swap in, `closewindow`). Inside a walk with the alert
up: one window, `xschem exit closewindow force`: the process ENDS, exit 0, no abort
(`after_force_exit_one.log`); two windows, `quit_xschem force`: ends, exit 0
(`after_force_quit_two.log`); two windows, `xschem exit closewindow force` of the walking
window: refused with the line, alive, netlist written (`after_force_exit_two.log`): that
call would close the window and leave the process running.

**Rows** (new suite). S13, both arms: a TAB inside a walk; its own destroy
(`destroy_tab()`'s refusal, which no row reached), `xschem exit closewindow` and Quit, asked
from inside the walk with no dialog up, close nothing and say the words for a wait; the mark
is 1 inside and 0 after; the same destroy then closes the tab. W23/T23: Quit during the
alert says its line (W24/T24 had no teeth: now the row before them holds the line, red on
both older builds). W30/W31 and T30/T31: a forced close with another window open. W32/T32:
the count up and no walk: under a foreground wait, under `ase::wait`, with the count raised
as a dialog raises it, the close button closes the window and so does a forced close, and
nothing is said. WP1/TP1 read that the window IS unpainted once the cover is gone (and a
`note:` says so if a server keeps the content, where WP2/TP2 would hold nothing).
NOT rows, the process ends there: Quit and the main window's close button under a
foreground wait, a file dialog and the text dialog (states 1 to 4 on the main window), a
forced exit inside a walk, Quit after the alert: their logs are named above. A file dialog
and the text dialog are not staged in the suite (they need each dialog's own way out); the
row with the count raised by hand stands for them, with `after_open_wm2.log`.
Mutant H (`window_close_refused()` asks the count again; `src/xinit.c` put back and checked
with `cmp`, rebuilt): the suite on that build did not END: `run_suites.sh` stopped
it at 600 s (`TIMEOUT`, `suites/test_netlist_holds_window_1924.gui.mutH.log`) and prints no
row of a run it stops, so the mutant shows a stall and not which row; I did not look for
the place (no time in the box). What shows row 32 red on a count-keyed build is therefore
the verifier's own logs of the close-pass build (`Nv/logs/n_c2_ew_wm2.log`,
`n_c2_open_wm2.log`: the same close refused), not a mutant row.

**Suites of the repair** (all ALL PASS; h = `--nogui`, d = private Xvfb; logs
`/home/analog/gbs15/N/suites/*.Z.log`): `test_netlist_holds_window_1924` h 17 checks
(10 skips), d 133 checks three runs of three; as the regression driver starts it
(`e_t1_Zh.txt`, `e_t1_Zd.txt`): h `T1-PASS` 17, d `T1-PASS` 133.
`test_netlist_keeps_selection_1923` h 146, d 159. `test_walks_leave_window_1916` h 151,
d 212. `test_placement_preview_doors` h 210, d 212. `test_raw_read_dispatch` h 139, d 139.
`test_ase_window` h 72, d 392. `test_issue_stamp` h 102, d 102. Every registered suite that
names a close door or `quit_xschem` (`close_suites.txt`, as in the close pass), on the arms
it is registered on: 31 runs on a display and 19 without, beside the ones named above,
none red, none timed out. On the reference build without a display
(`red_gopa_suite_nogui_repair.log`): S1, S4, S5, S10, S11 and S12 FAIL and the run ends at
S13 with no verdict line.
`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)` (issue 1924 stays `open=5`).
`git status --short`: no `~` file. `wc -m CLAUDE.md`: 39991. Serial `make -C src` after the
header change (`make5.log`): no warning beyond the tree's `discards 'const'` ones; rebuilt
after the getter moved (`make6.log`) and after the mutant (`make7.log`).

Files of the repair: `src/xschem.h` (`walk_hold` in the context, three prototypes),
`src/xinit.c` (`window_walk_begin()`, `window_walk_end()`, `windows_in_walk()`,
`window_close_refused()`, the zero where a context is made), `src/scheduler.c`
(`window_hold()`, `window_release()`, the `exit` arm, `xschem get walk_hold`),
`src/callback.c` (two lines in the Shift-N arm), `src/xschem.tcl` (`quit_xschem`), the new
suite, issue 1924, `doc/claude/TEST_LESSONS.md`, this receipt.

Not done: the place where mutant H stalls; a mutant for `destroy_tab()`'s line alone (S13
reaches it by behaviour: without it the tab would be closed inside the walk); the 25
unregistered suites of the close-door list; `xschem exit force` WITHOUT `closewindow` on
the last window inside a walk (it would blank the sheet under the walk: refused, read not
probed); no tip-of-the-day question for the refusal lines.


