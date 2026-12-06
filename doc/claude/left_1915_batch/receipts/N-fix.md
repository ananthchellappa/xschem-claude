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
