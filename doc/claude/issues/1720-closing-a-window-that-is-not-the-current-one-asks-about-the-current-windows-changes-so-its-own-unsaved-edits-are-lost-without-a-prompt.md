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

## What is left

1. **The main window's close button with the tabbed interface on** still runs `xschem exit
   closewindow`, so with a separate window current it asks about, and closes, that separate
   window instead of the main window's tab. It asks about what it drops, so nothing is lost
   silently, but it drops the wrong one. Measured, not repaired: which sheet the main window's
   button should close there (the tab in front on the main canvas) needs that tab from the C
   side, and the choice is written down in the receipt for the driver to file.
2. **The main window's own menus while a separate window is current** act on that separate
   window: the mirror of band `M`. Measured for `File > Close schematic` posted in the main
   window's menu, tabbed interface off and on: it asks about and closes the other window. Not
   repaired: with the tabbed interface on it is the choice of item 1.
3. **A key typed while the keyboard is in a window the pointer has not entered** (Ctrl-W in the
   verifier's probe) acts on the window the pointer last entered. Whether a key follows the
   keyboard or the pointer is the user's decision, for the whole editor.
4. **The menu switch was exercised with the menu's `post`, not with a pointer click on the menu
   bar**: no tool in the batch presses a mouse button. A look for the user.
5. **Whether the refusal of a path that names no window should be a Tcl error** is the user's
   decision; a caller that destroys blindly would see it.
6. **While a window's prompt is up, Quit's own prompt for that window** was not measured. The
   driver added what the crew had left open here: `destroy_window()` looks at the window's place
   again when its prompt comes back, and stops if another door closed the window meanwhile (row
   `N3`: `xschem new_schematic destroy_all force` run from inside the prompt; red before the
   guard for the answer OK, where the waiting close went looking for the window again; the
   Cancel leg holds the behaviour only, the write into the freed context it used to make does
   not show in a normal build). The main window's close button pressed during the prompt goes
   through `xschem exit closewindow` into the guard of band `N` (read, not run). What is left is
   `destroy_all_windows()` asking a second prompt for the same window; no pointer or key reaches
   Quit through the dialog's grab, so only a script gets there.
7. **A waveform viewer made by `wviewer::open` was not measured**, only a window branded as one.
   Its close button is the same script; its menu bar is its own and is not touched here.
8. **The suite has not run on `:0`** (Xwayland): the crew may not use that display.

Neighbours with another cause, found by the same crew, are issue 1783 (Quit asking twice, a
tab that is not current refused without the cure, a toplevel destroyed from Tcl, the prompt of
a window one level down).

## Decisions that are the user's

On the rulings page of 2026-11-28 (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd):

1. What the main window's close button and menus act on while a separate window is current
   (items 1 and 2 of "What is left").
2. Whether a key acts on the window it is typed in or on the one the pointer was last in
   (item 3).
3. Whether OK at `UNSAVED data: want to exit?` removes the `~` backup, as No at Quit's `Save
   changes before quitting?` does (`hierarchy_close`, `src/xschem.tcl`). Today it stays; rows
   `T2` and `T6` assert it as it is.
4. Whether a separate window's menus make it current when they are posted (built, band `M`).
5. Whether the refusal of a path that names no window is a Tcl error (item 5).

Two looks are on the same page: the close button pressed from the main window on the user's
own screen, and a pointer click on a second window's menu bar (item 4).
