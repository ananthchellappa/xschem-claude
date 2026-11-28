# 1720 — closing a window that is not the current one asks about the current window's changes, so its own unsaved edits are lost without a prompt

**STAMP:** `v1 claim=fixed tree=21480dcfc stamped=2026-11-28 fix=taken open=8 by=backlog1128-B`

Found by the drag-performance batch's verifier (finding G1 of
`doc/claude/drag_perf_batch/receipts/D3-verify.md`); stage D3's crew had noticed it by reading
(`receipts/D3-fix.md`, limit 3). Present at the batch's base `e6b38ba83` and unchanged by stages D
and D3.

## What happens

Tabbed interface off, a second window open, the main window current. The second window's close
script (`xschem new_schematic destroy $topwin.drw {}`) runs `destroy_window()`, which decides
whether to ask by reading `hierarchy_modified()` of the **current** context, not of the window
being closed:

| case | result (base, D, D3 alike) |
|---|---|
| the second window has a completed, unsaved edit; main is clean | no prompt; the window closes and the edit is lost (only its `~` backup keeps it; the cell file is unchanged) |
| the second window is clean; main has unsaved changes | a prompt naming the **main** window's cell; Cancel keeps the clean window |
| the second window has a drag still held | closes silently |

## How a user reaches it

The current context follows the pointer onto a canvas (its EnterNotify). Moving the pointer from
the main window's canvas straight to the second window's title bar, without crossing the second
window's canvas, leaves the main window current, and the title-bar close button then takes the
path above. Real input, no script needed.

## What a fix needs

`destroy_window()` must ask about the window it is destroying: switch to (or read) that window's
own context for the modified check and the prompt's cell name, then restore. Measure it against
the three rows above on a display, with the tabbed interface both off and on.

## Repaired 2026-11-28 (backlog batch, crew B), on `21480dcfc`

Receipts: `doc/claude/backlog_1128_batch/receipts/B-fix.md` (the repair), `B-verify.md` (the
verifier's attack) and `B2-fix.md` (what the verifier found, cured). The work is uncommitted in
the crew's clone until the driver's gate.

### What was built

- **`destroy_window()` (`src/xinit.c`) asks about the window it is given.** It looks the window's
  context up first and, when that is not the current one, makes it current on both sides (the C
  context, and the per-window Tcl settings through `save_ctx` / `restore_ctx` / `housekeeping_ctx`,
  as `switch_window()` does). The modified check, the cell name in the prompt and the prompt's
  parent are then that window's. The tail of the function puts the context that was current back,
  as it did before.
- **A drag still live in that window is ended first** (`end_live_fluid_drag()`), whichever window
  was current when the button was pressed, so the prompt asks about it. Cancel leaves the window
  modified, the gesture over and its `~` holding what the screen shows, which is what a release
  leaves.
- **No context switch while the prompt is up**: the window's `semaphore` is held around the
  `tk_messageBox` call, as `destroy_all_windows()` does.
- **A context that stays keeps its Tcl side.** The current context's settings are saved before the
  switch, and a window that stays after Cancel saves its own. The tail's `restore_ctx` used to
  bring back what the context held when it was last LEFT, so a per-window setting changed since
  then was lost by any close, the window's own cancelled close included (measured on the base).
  `destroy_all_windows()` and `destroy_all_tabs()` had the same tail and lost the current window's
  settings on a Quit that was cancelled; both save the current context first now.
- **A path that names no window is refused before anything is asked.** The prompt used to be about
  the current window, for a close that then found nothing to close.
- **With the tabbed interface on, a separate window's close button names its window** (the close
  script `build_widgets` installs, `src/xschem.tcl`): `xschem new_schematic destroy <window>.drw {}`
  as it already was with the tabbed interface off. It used to be `xschem exit closewindow`, which
  closes the CURRENT context. Measured on the base with the main window current: the button
  dropped the main window's schematic instead (after a prompt naming the main window's cell when
  that one was modified, with none otherwise) and moved the other window's schematic into the main
  window.

- **A close asked again while that window's prompt is up asks nothing and closes nothing**
  (`destroy_window()`, its `asking[]` flags, one per place in `save_xctx[]`). A window manager's
  delete request is not held back by the dialog's grab, so a second press of the close button ran
  the same script from inside the prompt: it asked a second time, closed the window and freed its
  context, and the call that was waiting on the first dialog came back and wrote into the freed
  context (found by the verifier with the address sanitizer; new with the repair above, which
  added the lines after the prompt). The prompt that is up is the answer.
- **A menu of a separate window makes that window current when it is posted** (`build_widgets`:
  each top menu of a window other than the main one runs `xschem new_schematic switch
  <window>.drw` first in its `-postcommand`; a menu that had one, Edit, keeps it, run after).
  `File > Close schematic` is `xschem exit`, which closes the current context, and nothing made a
  separate window current when one of its menus was used: with the main window current it was
  the main window's sheet that was dropped, unasked, and the other window's that was moved into
  it. Every other entry of those menus acts on its own window by the same switch.
- **The refusal of a path that names no window says what to type** (`destroy_window()`): `xschem
  windows` for a path nothing has, `xschem new_schematic switch .drw ; xschem exit closewindow`
  for the main window's path. It is still a line on stderr and the same answer, not a Tcl error.

### The rows

`tests/headless/test_close_other_window_1720.tcl`, registered in `dcases` of
`tests/run_regression.tcl` (display arm only; under `--nogui` it prints one `skip:` line and no
check). The close is the script `wm protocol <toplevel> WM_DELETE_WINDOW` answers, evaluated while
the main window is the current context; the prompt is the product's own `tk_messageBox` call,
answered by a stand-in.

| rows | what they hold |
|---|---|
| `T1` `T2` (`.off`, `.on`) | row 1 of the table above, Cancel and OK: one prompt naming the other window's cell, on that window; the cell file untouched; the `~` holding the edit |
| `T3` `T4` | row 2, with Cancel and with OK scripted: nothing is asked, the clean window goes, the main window keeps its edit and its `~` |
| `T5` `T6` | row 3 (a keyboard `m` move left live), Cancel and OK: one prompt; Cancel keeps the window modified with the gesture over and the `~` equal to the screen |
| `T0` | the close script of a separate window names that window, tabbed interface off and on |
| `U1` `U1c` `U2` `U3` | a per-window Tcl setting survives: in the main window when another window is closed, in the other window after its prompt is cancelled, in a window whose own close is cancelled, and in the main window when Quit's closing of the other windows or tabs is cancelled |
| `X1` `X2` | a path naming no window asks nothing; an Enter on another canvas while the prompt is up does not take the context away |
| `N1` `N2` (`.ok`, `.cancel`) | the close script evaluated again from inside the prompt, for another window's close and for a window's own: one prompt, the second press answers at once, the window goes or stays by its answer |
| `M1` `M2` `M3` (`.off`, `.on`) | `File > Close schematic` picked in another window's own menu, posted first, while the main window is current, Cancel and OK: the window is current once its menu is posted, one prompt naming its cell on it, the main window keeps its sheet; the Edit menu, which had a `-postcommand`, switches too and keeps its own |
| `X3` (`.other`, `.own`) | after Cancel the window that stays, and the one that was current, read `xschem get semaphore` 0 |
| `X4` | while another window's prompt is up, a per-window setting that window holds on the Tcl side only (`intuitive_interface`) reads the same on the C side: the switch runs `housekeeping_ctx` |
| `X5a` `X5b` | the refusal names the path and says what to type, read through `xschem log <file>` |
| `X6` | a window whose toplevel was destroyed from Tcl, closed by path from the main window: the main window is still the current context |

Run with the base's binary every row of bands `T`, `U` and of `X1`, `X2` is red except `T0.off`
(that script was already the one asserted) and the fixture legs (names ending in `.f`). Bands `N`
and `M` and rows `X5a`, `X5b` are red on the repair as it stood before the verifier's findings
were cured; `X3`, `X4` and `X6` each hold one line of it and are red with that line taken out
(receipt `B2-fix.md`).

### The family, measured with the tabbed interface off and on

The crew's family probe is described in the receipt; in what these lines say, the base and the
repaired tree answer alike.

- `xschem new_schematic destroy_all` (what Quit runs for the other windows and tabs) asks about
  each one it is about to drop, with that one's cell and on that one's window. That question is
  unchanged; only the Tcl side of the context left current is kept now (row `U3`).
- Quit (`quit_xschem`) from a second window with three modified sheets asks about every one of
  them. Unchanged.
- A tab's Close in its context menu (`tab_ctx_cmd`) switches to the tab first and asks about it;
  `destroy_tab()` refuses a tab that is not the current one and asks nothing. Unchanged.
- The main window's close button with the tabbed interface off switches to the main window first
  (its own script) and asks about the main window. Unchanged.

## Second pass, 2026-11-28: the user's rulings, built

The user ruled on the rulings page (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd) the same day. What each ruling was and
what was built for it; the rows are bands of `tests/headless/test_close_other_window_1720.tcl`
unless said, and each band is red on the tree as the first pass left it (`a88a9405f`).

| ruling | built | rows |
|---|---|---|
| The main window acts on its own sheet (its close button and its menus, while a separate window is current) | `main_window_current` and `main_window_close` (`src/xschem.tcl`): the context the main window shows is made current first, which with tabs is the tab in front (`main_window_ctx_path()`, `src/xinit.c`, read through `xschem get drw_front_win`). The close button's script with the tabbed interface on is `main_window_close`; every top menu of the main window runs `main_window_current` when it is posted. After a close that was cancelled, or that closed a tab, the window that was current is current again. | `C`, `P` |
| A key acts on the window it is typed in | A key press that arrives through a canvas which does not show the current context makes that context current first, then runs there: `handle_window_switching()` (`src/callback.c`) for a key that reaches the engine, and a binding tag on every schematic canvas (`key_window_attach`, `src/xschem.tcl`, through `xschem callback_key_window`) for a key the canvas binds itself, which never reaches the engine (the Cadence-style profile binds many). Three limits: not while the pointer rests inside the current window's canvas (see below), idle only, and not away from a window with a copy up. `callback()` reads its per-window settings again after such a switch. | `Y` |
| OK at `UNSAVED data: want to exit?` removes the backup | Every close asks through `ask_drop_unsaved()` (`src/save.c`); on OK it removes the `~` files that hold the dropped edits. Three limits, each found by the review as a way OK removed work nobody agreed to drop: only the files of the cells the question named (`B7`), only files this session wrote (issue 1486; `B4`, `B6`), and not a file another open window or tab still relies on (`B5`: a sheet with unsaved edits whose instance was opened in a new tab lost its edit when that tab was closed). Rows `T2` and `T6` state the ruling for a separate window's close button. | `B`, `T2`, `T6`, `N4` |
| A separate window's menus make it current (built in the first pass) | confirmed as built | `M` |
| The refusal of a path that names no window is a message and no Tcl error | confirmed as built | `X5a`, `X5b` |
| Repair "Quit asks twice" and "the question names the wrong cell" (issue 1783, items 1 and 5) | see that issue | `Q`, `H` |

The two looks (the close button pressed from the main window, a pointer click on a second
window's menu bar) were made by the user on their own screen the same day: both as expected.

**Found while building, same cause, repaired with it: the main canvas shows the tab in
front.** Every event of the main window arrives with the path `.drw`, which is also the path
of its first tab. With tabs and a separate window open together, measured on `a88a9405f`:
the pointer coming back onto the main canvas from the separate window made the FIRST tab
current and turned the main window to it, whichever tab was in front; and an Expose of the
separate window while a tab that is not the first was current left the context on the
separate window (the way back to a tab was refused as "has been destroyed"). Now an event
through the main canvas means the tab in front, and the redraw-only switch reaches the tab
in front. Band `F`; row `F4` holds that a separate window which takes a closed tab's path is
not taken for the tab in front.

**The key rule has one limit the card did not show: the pointer still decides while it rests
inside the current window's canvas.** The card's case was a key typed in a window whose title
bar was clicked, the pointer on no canvas; that is what the rule now repairs. A first cut let
the keyboard win everywhere. The review measured what that does when the pointer rests inside
window A's canvas and the keyboard is in window B (after Alt-Tab without moving the pointer):
a bare Shift typed in B took the context away from A, no Enter followed because the pointer
had not moved, and the next click on A's canvas was dropped or acted on B's sheet. So in that
one case the pointer decides, as it did before and as it does for a waveform viewer
(`viewer_takes_foreign_key()`, `wviewer::key_door`): the key acts on A. Row `Y8`. Row `KM14`
("the pointer decides") of `tests/headless/test_wave_viewer.tcl` changed one expected value:
the main window, where the key was typed and the pointer is, is the current context
afterwards.

**The user ruled on this limit on 2026-11-28: keep it as built.** The case was put as two
windows, the keyboard in B after Alt-Tab, the pointer still resting inside A's drawing area,
Delete typed: the key acts on A, the window under the pointer. The other choice (the key
acts on B there too) was declined; it would need a click to switch windows as well, since
only the pointer moving onto a canvas does that today. It is not owed and not planned.

**What the review of the port to the private tree found here (2026-11-28, after the gate).**
The private tree had its own, older repair of the close button, and two readers went over the
merged result with probes. Three things were the public code's and are repaired here:

- **A crash.** Three windows: the second window's close button pressed while the THIRD is the
  current context, and with the question up the third window closed by its own button (a
  window manager's delete request passes the dialog's grab). `destroy_window()` then went
  back to the freed context on either answer and xschem died. It now looks the context up
  again after the question; when it is gone, the window the question was about takes its
  place: after Cancel it is the current context, after OK the close goes where a close of
  the current window goes (the tab last visited, else the main window). Rows `N6` (tabbed
  interface off, on, and on with a second tab in front; OK and Cancel). A first cut went
  back to the main window's first slot; the review of the repair showed that with a second
  tab in front the main window then turned to its first tab and a wire drawn there went
  into a sheet that was not shown. The two reviews here had not tried a third window; the
  private tree's older code had this check, which is how its reviewers saw it.
- **A copy stranded by a menu.** With a copy riding the pointer in one window, posting a menu
  of another window made that window current; the window with the copy takes the pointer
  back only as a redraw, so the copy could not be placed and the clicks meant for it acted
  on the other window's sheet. A posted menu no longer takes the context from a window with
  a copy up (`menu_window_current`, `src/xschem.tcl`), the limit the key rule already had.
  Rows `P5` and `M4`. The price, as before issue 1720: while a copy rides the pointer, a
  menu of another window acts on the window with the copy (`File > Close schematic` in the
  main window's menu then closes the separate window that holds the copy).
- **`xschem new_schematic destroy .drw` with tabs** asked, closed nothing, and OK had removed
  the `~`: issue 1783 item 12, row `X7`.

Six more were measured and left: issue 1783 items 13 to 18 (13 to 16 the same before and
after this work; 17 and 18 reachable by a script, or by a close button pressed while a
question of Quit is up).

**The suite leaves the saved-geometry file as it found it (row `Z1`, added 2026-11-28).** The
suite pins its main window at `+0+0`, xschem's exit stored that place in `~/.xschem/geometry`
of the test HOME, and suites run after it in one `run_suites.sh` list opened their windows
there; the IX-zoom rows of `test_wave_viewer` went red after this suite and
`test_undo_dir_fail_1725`. Found while the port to the private tree was cut; the product is
not involved. The lesson is in `doc/claude/TEST_LESSONS.md` (section 5).

**The record of the tab in front, and a tab the tab menu only looks at.** The repairs above
lean on `drw_front_win` (issue 0073), and the review found it moved by a switch that does not
draw: the tab menu's Save, Edit netlist and its own posting switch to a tab and back without
showing it. Started from a separate window, such a visit left the record on the visited tab,
and the main window's close button then closed a hidden tab unasked. The record as it stood
when the visit began is now put back when the context returns to the separate window
(`drw_front_before_visit`, `src/xinit.c`), whether or not that return draws (the menu's Close
answered Cancel comes back with a drawing switch); a tab that is really drawn on the canvas
meanwhile ends the visit (`note_tab_drawn()`, called by `draw()`). Rows `F5` to `F8`.

**Two more doors of the same loss, closed in the same pass.** Ctrl-W answered No in a tab
opened on an instance of an edited sheet removed that sheet's `~` (`hierarchy_close` ran
`xschem backup remove`, which removes the file whoever needs it; the tree before this work
did the same). It now runs `xschem backup drop`: the file goes only if this window wrote it
and no other open window or tab relies on it. Row `B8`. And a window's close button pressed
while a question of Quit's sweep was up closed that window under the sweep and xschem died
(older than this work too); such a press now closes nothing (`sweep_asking`, `src/xinit.c`).
Row `N5`.

## What is left

1. **A window's toolbar buttons and tab bar act on the current context.** Not measured and
   not repaired: the same cause as the menus, for a click on a toolbar button of a window
   the pointer reached without crossing its canvas.
2. **While a window's prompt is up, Quit's own prompt for that window** was not measured.
   `destroy_window()` looks at the window's place again when its prompt comes back and stops
   if another door closed the window meanwhile (rows `N3`, `N4`). The Cancel leg of `N3`
   holds the behaviour only.
3. **A waveform viewer made by `wviewer::open` was not measured**, only a window branded as
   one. Its close button is the same script; its menu bar and its keys are its own. A key the
   viewer's filter hands to the engine while another window is current now makes the viewer
   current (read, not probed).
4. **The suite has not run on `:0`** (Xwayland), and nothing of the second pass was run on
   the user's screen.
5. **After the tab menu's Save, or its Close answered Cancel, for a hidden tab from a separate
   window, the main window's TITLE names the hidden tab** until the next switch. The record
   and the canvas are right. Measured by the second review; not repaired.
6. **An error inside a tab-menu look at a hidden tab leaves that tab current** and the record
   on it, as before this work. Measured by the second review; not repaired.
7. **A claim that never ends keeps a `~`.** A window that reloaded its sheet goes on naming
   the `~` it wrote (`backup_owned`), so OK in another window on that cell leaves the file,
   and the next open of the cell offers it back. The safe side of the rule; not repaired.
8. **Closing a clean window opened on an instance of an edited sheet still asks**, naming the
   edited sheet above it, although that sheet stays open in the other window and OK drops
   nothing. Not repaired.

Neighbours with another cause are issue 1783: a tab that is not current refused without the
cure, a toplevel destroyed from Tcl, Quit ending a live drag with the wrong window's Tcl
settings, a close without a display. Its items 1 and 5 were repaired in the second pass.
