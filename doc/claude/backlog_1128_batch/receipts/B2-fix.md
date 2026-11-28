# Receipt B2-fix — issue 1720, the verifier's findings cured

Crew B, close agent, 2026-11-28. Clone `/home/analog/bk20` on `21480dcfc`, work left uncommitted.
Base build `/home/analog/bkb`, never edited. My probes, tools and logs: `/home/analog/bks/B/c/`.
The throwaway copy `/home/analog/bk20v` is left in place with the clone's sources (`cmp` equal for
`src/xinit.c`, `src/xschem.tcl`, `src/callback.c`, `src/scheduler.c`) and a normal build.

Every xschem here was started with `env -u DISPLAY AUDIT_DISPLAY=private` through
`tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh`: a private Xvfb with openbox, or
no display. No full regression, no commit, stash, reset or checkout, no issue number, no edit of
`NUMBERING.md` or of the owed ledger. I started no hunt of my own; one measurement beyond the
findings (the mirror of V2, below) was taken to have a reproduction to hand over.

## The four findings

**V1, blocker, closed.** Reproduced first on the clone as it stood (`c/p_real.pre.ok.1.log`: two
`xschem new_schematic destroy` calls for one answer; `c/p_nested.pre.own.ok.log` and
`.other.ok.log`: `prompts=2`). Cure, the verifier's guard, keyed by the window instead of by one
static pointer: `destroy_window()` (`src/xinit.c`) keeps `static char asking[MAX_NEW_WINDOWS]`, one
flag per place in `save_xctx[]`, set around the `tk_messageBox` call; a close asked for a window
whose flag is up returns at once. One flag per window, because a single pointer saved and restored
loses the outer window when a second window's prompt nests inside the first. After the cure:
`prompts=1` in the four stand-in variants (`c/p_nested.post.*.log`), the variant the verifier's note
5 saw crash (the window current, nested OK then outer Cancel, exit 139 on base and clone) now exits
0 with one prompt; with real input and a second delete request the trace still counts two calls and
there is one dialog, OK closes and Cancel keeps (`c/p_real.post.*.log`).
With `xinit.c` built with `-fsanitize=address` in the throwaway copy (`-g -O1
-fno-omit-frame-pointer`, relinked with the same flag, `ASAN_OPTIONS=detect_leaks=0`): no report in
the four real-input runs, the four stand-in runs and the whole suite (`c/p_real.asan.*.log`,
`c/p_nested.asan.*.log`, `c/suite.asan.d.log`, 52 checks). Control, the same build with the guard
taken out: `heap-use-after-free ... in destroy_window`, both stand-in variants
(`c/p_nested.asanNOGUARD.own.ok.log`, `.other.ok.log`). Rows: band `N` (`N1.ok`, `N1.cancel`,
`N2.ok`, `N2.cancel`).

**V2, should, closed for the menus; the key half is the user's decision.** Reproduced
(`c/p_menu.pre.log`, rows `A1`/`A2` of `c/p_attack.pre.log`). Cure, the verifier's, in
`build_widgets` (`src/xschem.tcl`): every top menu of a window other than the main one runs `xschem
new_schematic switch <window>.drw` first in its `-postcommand`. One difference from the cure as
tried: a menu that already had a `-postcommand` (Edit, `edit_menu_post`) is not skipped; the switch
goes in front and its own command runs after, because that command reads the context too. After the
cure `File > Close schematic` posted in the other window's menu asks `bandgap.sch` on `.x1`, Cancel
keeps it, OK closes that window, the main window keeps `tb_bandgap.sch`, tabbed interface off and on
(`c/p_menu.post.log`). Rows: band `M` (`M1`, `M2`, `M3`, each `.off` and `.on`). This is the one
cure with reach beyond the close: every entry of a separate window's menus now acts on that window.
It is six lines and one band; if the user does not want it, both come out together. The waveform
viewer's menu bar is its own (`wvmenubar`, `wviewer::build_menubar`) and is not touched.
Not cured, as the finding says: Ctrl-W typed with the keyboard in the other window (`A2`).

**V3, should, closed: each of the three lines has a row.** `closectx->semaphore--`: row `X3`
(`.other`, `.own`) reads `xschem get semaphore` as 0 after Cancel in the window that stayed and in
the one that was current. `housekeeping_ctx` in the switch: kept, with row `X4`; the other window is
given a value of `intuitive_interface` on the Tcl side only, and while its prompt is up the C side
reads the same. The middle `return`: kept as the fix agent wrote it, not put back, because the
state is reachable without the nested close: a toplevel destroyed from Tcl (`destroy .x1`) leaves
its context, and `xschem new_schematic destroy .x1.drw {}` from the main window then finds the
context and no Tk window (`c/p_c1.bk20.log`). Row `X6` asserts the main window is still the current
context afterwards; with the plain `return` it is the dead window's context that stays current.

**V4, should, closed for the text; the Tcl error is the user's decision.** Reproduced (row `F` of
`c/p_attack.pre.log`). `destroy_window()` now prints, for a path nothing has:
`new_schematic("destroy", ".x9.drw"): no open window has this path; nothing was closed. To list the
open windows type:  xschem windows  (the path is the first word of each entry)`, and for the main
window's path: `... this is the main window, which this command does not close; nothing was closed.
To close the main window type:  xschem new_schematic switch .drw ; xschem exit closewindow`. Same
answer, still stderr, no Tcl error. Rows `X5a`, `X5b` read the text through `xschem log <file>`;
`X5a` also checks that `xschem windows` does list the open window by its first word.

## What changed

`src/xinit.c`, `destroy_window()` only: `slot`, `asking[]`, the guard, the two flag lines around the
prompt, the two refusal texts, one comment. `src/xschem.tcl`, `build_widgets`: the block after the
close-script chain. `tests/headless/test_close_other_window_1720.tcl`: header, the `skip:` line,
rows `X3` to `X6`, bands `N` and `M`. The issue file: what was built, the rows, what is left, `open=`
in the stamp. No change to `tests/run_regression.tcl`.

## Red first

The extended suite with the repair as it stood before this pass (the throwaway copy still held the
fix agent's sources and build; copies kept in `c/precure/`): `cd /home/analog/bk20v && env -u DISPLAY
AUDIT_DISPLAY=private ... gated_xschem.sh --pipe -q --nolog --script
/home/analog/bk20/tests/headless/test_close_other_window_1720.tcl`, log `c/suite.precure.d.log`:
`RESULT: 12 FAILED (40 passed)`. Red: `N1.ok`, `N1.cancel`, `N2.ok`, `N2.cancel`, `X5a`, `X5b`,
`M1.off`, `M2.off`, `M3.off`, `M1.on`, `M2.on`, `M3.on`. `X3`, `X4` and `X6` are green there, as they
must be: they hold lines the repair already had, and are shown red by the breaks.

## Breaks made on purpose

Tool `c/cbreaks.sh` (my `c/cbreaks.py` for the `c` names, the verifier's and the fix agent's tools
for theirs), each applied in `/home/analog/bk20v`, rebuilt with no warning, then the suite and
`test_drag_abort_backup_1716` on the display arm; verdicts in `c/breaks/summary.txt`. The unbroken
copy passes both (52 and 111 checks). The whole table was run again, not only the new breaks.

- `c1_no_guard`, the `if(asking[slot]) return;` line out: `N1.ok N1.cancel N2.ok N2.cancel`.
- `c1b_no_asking_set`, the flag never raised: the same four.
- `c1c_no_asking_clear`, the flag never lowered: nearly every row after the first prompt (a window
  in that place can never be closed again), and `K15b` of the neighbour.
- `c2_old_message`, the old text back: `X5a X5b`. `c2b_no_main_arm`: `X5b`.
- `c3_no_menu_switch`: `M1 M2 M3`, off and on. `c3b_menu_replace` (the menu's own command dropped)
  and `c3c_menu_only_empty` (the cure as first tried): `M3.off M3.on`.
- `c6_ask_before_refusal`, a path that names no window asked about the current window first, as
  the base did: `X1`. It stands in for the fix agent's `b6`, which no longer applies as text
  (`APPLY FAILED` in the summary) because the refusal's lines changed.
- `v7_semaphore_leak`: `X3.other X3.own` (and `M1.off M1.on`, which cannot switch away afterwards).
- `v1_no_housekeeping`: `X4`. `v2_mid_return`: `X6`.
- Unchanged from the earlier receipts: `v9` red only in the neighbour (`K15 K15b`), `v10` `T5 T6`
  off and on, `v11` nothing (and no difference), `b1` `U1 U1c`, `b2` `U1c` and now `X4`, `b3` `T5 T6`
  off and on, `b4` `X2`, `b5` `T5.off T5.on U2.off U2.on`, `b5b` `U2.off U2.on`, `b7` `T0.on` to
  `T6.on`, `b8` the `T` rows, `U1c`, `X2` and now `X3.other X4 N1.ok N1.cancel`, `b9` `U3.off`,
  `b10` `U3.on`.

## Suites

`test_close_other_window_1720` on the clone: display arm `RESULT: ALL PASS (52 checks)`
(`c/final.suite.d.log`); with `--nogui` `SKIP ... (self-skipped: no X — nothing ran)` with its one
`skip:` line (`c/final.suite.n.log`). Raw output of both arms scored with `banner_complete`,
`banner_died` and `regression_case_failed` from `tests/banner_rule.tcl`: 1, 0, 0 on each
(`c/final.raw.d.log`, `c/final.raw.n.log`). With the in-memory undo engine (`v/p_undo_mem.tcl`):
52 checks.

Neighbours on the clone, `run_suites.sh`, logs in `c/neigh/`, verdicts in `c/neigh/summary.txt`.
Display arm: `test_drag_abort_backup_1716` 111, `test_close_window_restores_prev_tab` 4,
`test_multi_window` 15, `test_close_window_force` pass, `test_window_switch_bogus_enter` 2,
`test_window_numbering` 8, `test_untitled_reuse` 6, `test_pristine_untitled_viewer_0172` 41,
`test_descend_newwin_return` pass, `test_load_window_routing` 14, `test_clone_canvas_bindings` 3,
`test_wave_viewer_geometry` pass, `test_cmdmode_descend_0201` 130, `test_viewjob_silence` 31,
`test_rdw_window_1245` 272, `test_startup_guard_0663` 23, and, for the menu change, the suites that
read a `-postcommand` or another window's menu: `test_annot_show_menu` 36, `test_results_freshness`
21, `test_startup_quiz` 389, `test_wave_casemode` 134, `test_wave_subwindows` 609,
`test_wave_viewer` 536, `test_op_annot` 493, `test_ase_window` 392, `test_wave_grid` 762.
`test_toggle_editmode_log` skips under `run_suites.sh` for want of an action log (`SKIP: no action
log open`), whatever the tree. Without a display: `test_drag_abort_backup_1716` 73,
`test_selflog_grep_guard` 391, `test_issue_stamp` 102 (run again after the issue file's last edit),
`test_scripted_shape_undo` pass, `test_startup_quiz` 304. No run needed a second try for the
`create_tmpdir` noise.

Build: `make -C src` in the clone recompiled `xinit.c` with no warning and now has nothing to do.
A full rebuild of the same sources in the throwaway copy (`c/make.full.bk20v.log`): six warnings,
all `discards 'const' qualifier` (one in `actions.c`, one in `save.c`, three in `token.c`, one in
`util.c`), the base's six. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`git status --short`: the seven files the fix agent's pass modified, the batch directory and the
suite; nothing stray.

## The verifier's probes, re-run on the cured clone (`c/probes.sh`, logs `c/*.post.*`)

- `p_real.tcl`, OK and Cancel, with and without the second delete request: one dialog on `.x1`
  naming `bandgap.sch`, OK closes, Cancel keeps, the main window current afterwards, exit 0.
- `p_nested.tcl`, `own`/`other` by `ok`/`cancel`: `prompts=1` in all four, exit 0 in all four.
- `p_menu.tcl`: cured, as above.
- `p_attack.tcl`: `A1` (the entry invoked with no post) and `A2` (Ctrl-W) print what they printed
  before. `A1` is not the user's path: `invoke` on a menu that was never posted runs no
  `-postcommand`, and `p_menu.tcl`, which posts first, is the probe of the click. `C`, `D`, `E`, `G`,
  `H` as the verifier recorded them. `F` prints the two new texts; answer 1 and no Tcl error, as
  before.
- `p_nogui.tcl`, `p_viewer.tcl`, `p_undo_mem.tcl`: as the verifier recorded them (the last with 52
  checks).

## Not measured, not done

- A pointer click on a separate window's menu bar. No tool in the batch presses a mouse button;
  the menu was posted with its `post`, as the verifier did. Tk runs a cascade's `-postcommand` on
  every post, and the Edit menu already depends on that, but the click itself is a look for the
  user: main window current, click `File` in a second window's menu bar, the menu must stay open
  and `Close schematic` must ask about that window.
- A close of the window by another door while its prompt is up (the main window's close button, or
  Quit's `destroy_all`, pressed during the dialog). The guard is in `destroy_window()` only. Read,
  not run: `destroy_all_windows()` asks its own prompt for that window (none when forced) and on OK
  closes it and frees its context under the call that is waiting.
- `:0`, the dev display, a waveform viewer made by `wviewer::open`.
- No tip-of-the-day question: repairs of a wrong target, no new feature.
- `doc/claude/TEST_LESSONS.md` was not edited (three crews, one file). For the driver to add: a
  scripted `$menu invoke` runs no `-postcommand`, so a row about what a menu entry does for the user
  posts the menu first; `xschem log <file>` then `xschem log` reads a `dbg` line in-process for a
  row about a message; a row that destroys a toplevel from Tcl leaves a context nothing can close
  and goes last in its suite.
- Time: well past the 30 minutes of the box, most of it the break table and the neighbours.

## Decisions that are the user's

- Whether a key follows the keyboard or the pointer (Ctrl-W in a window the pointer has not
  entered acts on the window the pointer last entered). The verifier's, unchanged.
- Whether the refusal of a path that names no window becomes a Tcl error.
- Whether a separate window's menus should make it current when posted, now that they do (band
  `M`). I built it because the finding asked for it and the other choice is a menu that acts on a
  window the user is not looking at; it is easy to take out.
- The two decisions of the fix receipt stand (the main window's close button under the tabbed
  interface; whether OK removes the `~`).

## New defects, each with a reproduction (none filed, no number minted)

1. **The main window's own menus act on a separate window that is current.** The mirror of V2.
   `cd /home/analog/bk20 && env -u DISPLAY AUDIT_DISPLAY=private
   XSCHEM_TEST_SCRATCH=/home/analog/bks/B/c/scratch timeout 200 tests/headless/gated_xschem.sh
   --pipe -q --nolog --script /home/analog/bks/B/c/p_c2.tcl`, log `c/p_c2.bk20.log`: a second
   window current and modified, the main window clean, `File > Close schematic` posted and picked
   in the MAIN window's menu: it asks `bandgap.sch` on `.x1` and OK closes that window, tabbed
   interface off and on. It asks about what it drops; it drops the wrong one. Not repaired: with
   the tabbed interface on the main window's menus must act on the tab in front on the main
   canvas, which is the choice the fix receipt's first defect already hands over; with it off the
   cure would be the same switch to `.drw`.
2. **A toplevel destroyed from Tcl leaves a context nothing can close.** `destroy .x1` after
   `xschem new_schematic create_window`: `xschem windows` still lists `.x1.drw`, `xschem
   new_schematic ntabs` still counts it, `switch` and `destroy` both refuse it (`Warning: .x1.drw
   has been destroyed`), base and clone alike. Part A of `c/p_c1.tcl`, log `c/p_c1.bk20.log`; row
   `X6` uses it as its fixture and asserts only that the current context is put back.
