# Receipt B-verify — issue 1720, closing a window that is not the current one

Crew B, verify agent, 2026-11-28. Clone `/home/analog/bk20` on `21480dcfc` (nothing changed there but
this file). Base build `/home/analog/bkb`, run and never edited. Throwaway copy `/home/analog/bk20v`,
left in place with the clone's four source files (`cmp` equal) and a normal build; the unbroken copy
passes the suite there. My probes, logs and three tried cures are in `/home/analog/bks/B/v/`.

Every xschem here was started with `env -u DISPLAY AUDIT_DISPLAY=private` through
`tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh`: a private Xvfb from `:200` with
openbox, or no display. No full regression, no commit, no issue number, no ledger or NUMBERING.md
edit. A small X client of mine (`v/xsend.c`) sends a window manager's delete request and jumps the
pointer; it refuses any display below `:100` and is started only from inside a probe on the private
Xvfb.

## Verdict

The repair does what the issue asks: the three rows of the issue's table are gone, with the tabbed
interface off and on, with the real dialog and a real delete request as well as with the suite's
stand-in. One finding is a blocker: the two `semaphore` lines the repair adds touch a freed context
when the close button is pressed a second time while the prompt is up. Three more are shoulds.

## The issue's table, base then clone

Base, the crew's suite run with the base binary (`cd /home/analog/bkb && env -u DISPLAY
AUDIT_DISPLAY=private timeout 400 tests/headless/gated_xschem.sh --pipe -q --nolog --script
/home/analog/bk20/tests/headless/test_close_other_window_1720.tcl`, log `v/suite.base.d.log`):
`RESULT: 21 FAILED (13 passed)`, the same 21 rows the fix receipt names. What the base did, read from
the rows' `got`: `T1.off` no prompt, the window gone, the edit only in the `~`; `T3.off` one prompt
naming `tb_bandgap.sch` on `.`, Cancel keeps the clean window; `T5.off` no prompt, the window gone,
no `~`. Those are the issue's three rows.

Real input, probe `v/p_real.tcl` (`REALANS=<ok|cancel> SECOND=<0|1>`, run from a clone's root with
the command in its header). The pointer is jumped from the other window's canvas to the main canvas
(the main window becomes current by its real Enter), over the root to the other window's title bar
(`winfo containing` answers nothing there, so it is the window manager's decoration), and the delete
request is the client message a window manager sends. Base (`v/p_real.bkb.cancel.0.log`): no dialog,
`.x1` gone, the main window current, the edit only in `bandgap~.sch`. Clone
(`v/p_real.bk20.cancel.0.log`, `.ok.0.log`): the product's real dialog `.x1.__tk__messagebox` says
`bandgap.sch: UNSAVED data: want to exit?`, holds the grab, the context is `.x1.drw` while it is up;
Cancel keeps the window, OK closes it, the main window is current afterwards.

## The suite, both arms

`cd /home/analog/bk20 && env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
test_close_other_window_1720`: `PASS ... RESULT: ALL PASS (34 checks)` (`v/suite.d.log`). With
`--nogui`: `SKIP ... (self-skipped: no X — nothing ran)` with its one `skip:` line (`v/suite.n.log`).
With the in-memory undo engine in every window (`v/p_undo_mem.tcl`, which sets `undo_type` to memory
and sources the suite; `xschem globals` reads `undo_type=1` before and at exit): `RESULT: ALL PASS
(34 checks)`. Registration: `info complete` of `tests/run_regression.tcl` is 1, the suite is in
`dcases` once and not in `hcases`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`.

## Breaks made on purpose

Tool `v/vbreaks.sh` (the fix agent's `breaks.py` for the `b` names, my `v/vbreaks.py` for the `v`
names), each applied in `/home/analog/bk20v`, rebuilt with no warning, then the suite and
`test_drag_abort_backup_1716` on the display arm; verdicts in `v/breaks/summary.txt`.

The fix agent's eleven breaks turn the rows it named red, all confirmed: `b1` U1 U1c; `b2` U1c; `b3`
T5 and T6 off and on; `b4` X2; `b5` T5.off T5.on U2.off U2.on; `b5b` U2.off U2.on; `b6` X1; `b7`
T0.on to T6.on; `b8` T1 to T6 off and on, U1c, X2; `b9` U3.off; `b10` U3.on.

Mine:

- `v9`, the drag ended only when the closed window was not current: nothing red in the new suite,
  `K15` and `K15b` of `test_drag_abort_backup_1716` red. Held, by the neighbour.
- `v10`, the drag ended only when the closed window was current: T5 and T6, off and on, red.
- `v7`, `closectx->semaphore--` taken out, so the window that stays after Cancel keeps a raised
  semaphore: **no row red** in either suite.
- `v1`, `housekeeping_ctx` alone taken out of the switch to the closed window: **no row red**.
- `v2`, the middle `return` put back as it was (`if(!other) return; close = 0;` removed): **no row
  red**. The fix receipt calls the state unreachable; a close made from inside the prompt reaches it
  (finding 1).
- `v11`, the `save_xctx[i] &&` test taken out of the lookup loop: no row red, and no difference
  either: an empty slot's context is NULL and is refused by the next test.

## Other suites, on the clone

Display arm, `run_suites.sh`, logs in `v/neigh/`: `test_close_window_restores_prev_tab` 4,
`test_multi_window` 15, `test_close_window_force` pass, `test_window_switch_bogus_enter` 2,
`test_window_numbering` 8, `test_untitled_reuse` 6, `test_pristine_untitled_viewer_0172` 41,
`test_descend_newwin_return` pass, `test_load_window_routing` 14, `test_clone_canvas_bindings` 3,
`test_wave_viewer_geometry` pass, `test_drag_abort_backup_1716` 111, `test_cmdmode_descend_0201`
130, `test_wave_subwindows` 609. Without a display: `test_drag_abort_backup_1716` 73,
`test_selflog_grep_guard` 391, `test_issue_stamp` 102, `test_scripted_shape_undo` pass.
`test_cadence_descend_newwin_ro` answers `NORESULT` under `run_suites.sh` because its banner is
`all checks passed`; run raw on base and clone it prints that banner and exits 0 on both.
`test_cadence_window_hop_log` skips for want of a log on both. `test_multi_window --nogui` is
`NORESULT` (the fix receipt measured the same on the base).

## Attack: what holds

Probe `v/p_attack.tcl`, base and clone (`v/p_attack.bkb.log`, `v/p_attack.bk20.log`).

- Tabbed interface on, a TAB current, a separate modified window closed by its button (C): base
  closes the tab instead and keeps the window; clone asks `bandgap.sch` on `.x2`, Cancel keeps, OK
  closes, the tab is current afterwards with its per-window setting.
- Three windows, the second current, the third modified and closed (D): base closes it silently;
  clone asks about it on its own window and leaves the second window current with its setting.
- The main window holds a live `m` move and a clean other window is closed (E): the drag is still
  live, unmodified and unmoved afterwards, base and clone alike.
- The other window is one level down and its parent holds the edit (H): base closes silently; clone
  asks. The prompt names the level on screen (`bandgap_opamp.sch`), not the cell that is unsaved;
  that wording is the old one (note 6).
- Cancel leaves both windows with `semaphore` 0 (G).
- Without a display (`v/p_nogui.tcl`): the switch's `save_ctx`, `restore_ctx` and
  `housekeeping_ctx` raise no error; `destroy` of another window closes nothing there, on the base
  too.
- A window branded as a waveform viewer (`xschem set wave_viewer 1`; `v/p_viewer.tcl`), tabbed
  interface on, the main window current: on the base its close button runs `xschem exit closewindow`
  and xschem calls `exit` (with no prompt when the main window is clean); on the clone the viewer
  window closes, nothing is asked, the main window is untouched. This is a branded window, not a
  viewer made by `wviewer::open`.

## Findings

**1. Blocker. The close button pressed again while its prompt is up makes `destroy_window()` read
and write a freed context.** A window manager's delete request is not held back by the dialog's
grab: `v/p_real.tcl` with `SECOND=1` sends the request a second time while the real dialog is up and
the trace counts two `xschem new_schematic destroy` calls (`v/p_real.bk20.ok.1.log`). The second
call closes the window and frees its context; Tk's two dialogs share one answer, so the first call
then continues with OK and runs `closectx->semaphore--` on the freed context. With `xinit.c` built
with the address sanitizer in the throwaway copy: `heap-use-after-free ... in destroy_window`, at
that line, freed by the nested `destroy_window`, for the real sequence (`v/p_real.asan.ok.1.log`)
and for the stand-in sequence with the window current and not current
(`v/p_nested.asan.own.ok.log`, `.other.ok.log`; probe `v/p_nested.tcl`, `NEST=<own|other>
OUTER=<ok|cancel>`). The base's `xinit.c` built the same way and run through the same sequence with
the window current is clean (`v/p_nested.asanBASE.own.ok.log`): the base has no line after the
prompt that touches the context. On the normal build nothing visible happens (exit 0); it is a
silent four-byte write into freed heap. Cure tried, `v/cure_guard.patch`: a close asked for a window
whose prompt is already up returns at once (a static pointer to the context being asked about, saved
and restored around the `tk_messageBox` call). With it: one prompt instead of two, no sanitizer
report in the four stand-in variants and in the real one, suite 34 checks. That gives a row that is
red today: the close script evaluated from inside the prompt (the suite's `MBHOOK`) asks nothing
more, prompt count 1 (today 2). A second cure, `v/cure_nested.patch` (look the context up again after
the prompt), also clears the sanitizer but leaves two prompts and no visible row.

**2. Should. The same close made from the other window's own File menu, or with Ctrl-W while the
keyboard is in it, still closes the current context.** `File > Close schematic` is `xschem exit`
(`src/actions.csv`), and nothing makes a separate window current when one of its menus is used. With
the main window current and clean and the other window modified (`v/p_menu.tcl`, the menu posted and
the entry invoked; `A1` and `A2` of `v/p_attack.tcl`): base and clone alike, tabbed interface off and
on, nothing is asked, the main window's sheet is dropped, the other window's modified sheet is moved
into the main window and its window is destroyed. That is the symptom the fix receipt repaired for
the title-bar button under the tabbed interface, by the same cause (a script that names no window).
Cure tried, `v/cure_menu.patch`: in `build_widgets`, every menu of a separate window gets a
`-postcommand` that runs `xschem new_schematic switch <window>.drw`. With it `File > Close schematic`
asks `bandgap.sch` on `.x1`, Cancel keeps it, OK closes that window and the main window keeps its
sheet (`v/p_menu.bk20v.log`). Tried with `$menu post`, not with a pointer click on the menu bar. The
Ctrl-W half is not cured by it and is a decision (below).

**3. Should. Three lines of the repair are held by no row.** `closectx->semaphore--` (break `v7`): a
window left with a raised semaphore after Cancel passes every row; a leg that reads `xschem get
semaphore` as 0 in the window that stayed (after T1's or X2's Cancel) holds it. `housekeeping_ctx` in
the switch to the closed window (`v1`). The changed middle `return` (`v2`): with the guard of
finding 1 it is unreachable again and can go back to the plain `return`; with the look-up cure it is
reached and the row of finding 1 would hold it.

**4. Should. The refusal the repair adds does not name the cure.** `xschem new_schematic destroy
.x9.drw {}` answers the window count with no Tcl error and prints `new_schematic("destroy"...): no
window to destroy found: .x9.drw` on stderr; `destroy .drw {}` prints the same about the main window,
which exists (`F` of `v/p_attack.tcl`). The text is the old one, moved to a new place; row `X1`
asserts the answer as it is. Smallest cure: the message says what to type (`xschem windows` lists the
open ones; the main window is closed with `xschem exit closewindow`). Whether it should also be a Tcl
error is a decision.

**5. Note.** With the stand-in only, a close made from inside the prompt and answered OK, then the
outer prompt answered Cancel, crashes with the window current (exit 139) on base and clone alike
(`v/p_nested.bkb.own.cancel.log`, `v/p_nested.bk20.own.cancel.log`). The real dialog cannot give two
different answers, so I found no real path to it; the guard of finding 1 removes it as well.

**6. Note.** The prompt of a window that is one level down names the cell on screen, not the parent
that holds the unsaved edit (`H` of `v/p_attack.tcl`). Old wording, the same call as before.

**7. Note.** Without a display `xschem new_schematic destroy <another window>` closes nothing and
answers the unchanged count, base and clone alike (`v/p_nogui.tcl`).

## Decisions that are the user's

- Ctrl-W (and every other key) typed while the keyboard is in a window the pointer has not entered
  acts on the window the pointer last entered. Whether a key follows the keyboard or the pointer is
  a rule of the whole editor, not of this stage.
- Whether the refusal of finding 4 becomes a Tcl error.
- The two decisions of the fix receipt stand as written (the main window's button under the tabbed
  interface; whether OK removes the `~`).

## Not checked

- `:0`, the dev display, and a click on the real X button (no tool here presses it; the request the
  window manager sends was sent instead).
- A waveform viewer made by `wviewer::open`; only a window branded as one.
- Other entries of a non-current window's menus (Save, Save as): read as the same door, not measured.
- A close of a window whose own context is busy (a modal dialog of its own up).
- The fix receipt's defects 2 and 4 (Quit asking twice; `destroy_all` ending another window's drag
  with the wrong Tcl side) were not re-measured.
- `test_wave_viewer`, `test_viewjob_silence` and `test_startup_quiz` were not re-run by me.
- The full regression.

Seen, not touched: `/home/analog/bkb/untitled~.sch` and `untitled-1~.sch` carry a modification time
of 01:22:40 today, when my only running process was the break loop in `/home/analog/bk20v`; they are
another crew's.

Time: about 25 minutes.
