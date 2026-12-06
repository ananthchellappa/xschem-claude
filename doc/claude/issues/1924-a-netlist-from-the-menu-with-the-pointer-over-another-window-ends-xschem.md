# 1924 — A netlist from the menu, the pointer over another window while its alert is up, ends xschem

**STAMP:** `v1 claim=fixed tree=6db32a636 stamped=2026-12-06 fix=taken open=5`

Item N of the second round of the batch `doc/claude/left_1915_batch/`. It cures Open 1 of
issue 1919 on the road a hand reaches, and settles its Open 7. The investigation it starts
from is `/home/analog/gbs15/driver/M1_abort_reach.md` (probes in `/home/analog/gbs15/M1/`);
the receipt is `doc/claude/left_1915_batch/receipts/N-fix.md`.

## What a user did and saw

Two xschem windows are open (tabbed interface off, or on with one tab detached). In one of
them the sheet holds a symbol whose schematic is missing. The user clicks **Netlist** on the
menu bar. The alert "Unable to open file: ..." comes up. The pointer passes into the canvas
of the other xschem window, or clicks there. The user presses OK. Every xschem window is
gone; the terminal says `free(): invalid pointer` and `Aborted` (exit 134).

With `mouse_follows_focus` off the keyboard focus going to the other window does the same.
The netlist started with the `n` key was always harmless. The build before the batch does
the same as the landed one.

The same gesture during `xschem list_hierarchy` or `xschem hier_psprint` (their alert is the
one of a schematic that is there and cannot be read) did not abort at once: the walk came
back in the OTHER window with that window's level at -1 and no sheet name, and xschem ended
at the next read (signal 11).

## The cause

The netlisters, the hierarchical print, the hierarchy list and `hier_instances()` raise
`xctx->currsch`, load the sheets below and come back, and they trust `xctx` all the way.
`load_schematic()` (`src/save.c`) runs an event loop for its alert. In that loop an Enter of
another window's canvas (a FocusIn with `mouse_follows_focus` off) reaches
`handle_window_switching()` (`src/callback.c`), which makes that window current when
`xctx->semaphore` is 0. A verb started from a Tcl command (the menu bar, a toolbar button, a
script) did not raise the semaphore, so the walk returned into the other window, whose
`currsch` is 0: `global_spice_netlist()` (`src/spice_netlist.c`) frees
`hier_attr[currsch - 1]`, which is no block. A key runs inside `callback()`, which holds the
semaphore of its window for as long as the key's work lasts; that is why the `n` key was safe.

## The guard

`window_hold()` and `window_release()` (`src/scheduler.c`) do for a verb of the dispatcher
what `callback()` does for a key. `window_hold()` raises the semaphore of the window the verb
starts in and answers that context. `window_release()` lowers it on that same context (never
on whatever `xctx` is by then), and makes that context current again if another one is and
it still exists (`window_ctx_exists()`); a context closed meanwhile is not touched. A call
made with the count already up (a verb asked from inside a key's work) leaves the count as
it found it.

The `netlist` arm of the dispatcher holds from its first line after the "no window" answer
to the line before the user's `netlist_postprocess` hook: the options, the netlist
directory and its alert, every format's driver, the selection put back, the colours of the
Netlist button. It is straight-line code, so every road of the arm passes both ends (all
formats, `-nohier`, `-keep_symbols`, `-noalert`, `-internal`, `-messages`, `-erc`, a file
name, a netlist directory that cannot be made). The `netlist_postprocess` hook runs after the
release, with the window free, as it always did.

## The siblings

- `xschem hier_psprint` and `xschem list_hierarchy` (both are `hier_psprint()`): held the same
  way around the walk.
- `xschem hier_instances`: held the same way. Its refusal of a busy window moved from
  `hier_instances()` (`src/spice_netlist.c`) into the arm, which is its only caller, so that
  the walk can run with the count raised by one; the sentence and the answer are the same.
  This walk loads its sheets without an alert and skips a schematic that is not there, so no
  dialog of its own was found on its road; the hold is for a hook or a download on the way.
- `xschem print` does not walk the hierarchy in this tree (`ps_draw()`, `print_image()`,
  `svg_draw()` of the sheet shown): left alone.
- The Shift-N key (the current-level netlist, `src/callback.c`) and the `n` key run inside
  `callback()`, which holds the semaphore: left alone.
- The netlist of the command line (`-n`, `src/xinit.c`) runs before any script and with one
  window: left alone.
- `xschem descend`, `xschem descend_symbol` and `xschem go_back` are single steps, not walks
  that come back; they refuse a busy window and were not changed. Whether an alert of theirs
  with the pointer over another window ends well was read, not probed.

## A window inside a walk is not closed (the close pass, and its repair)

A second way a hand ended xschem, older than the guard and the same from the menu and from
the `n` key: Netlist, the alert is up, the close button of that same window, OK:
`free(): invalid pointer`. A raised count never stopped a close; the window went from under
the command and the command came back into another one.

**What the close pass got wrong.** It refused a close whenever the window's count
(`xctx->semaphore`) was up. The count is up under every dialog and every foreground wait:
a simulation started in the foreground, the external editor of an attribute, the conversion
to pdf (`execute_wait`), an ASE-L run that is waited for (`ase::wait`), a file dialog, the
text dialog. In all of these the user could quit or close a window before, could not any
more, and was told of a dialog that was not there. A refused Quit also left half of the
windows closed (`quit_xschem` closed the others before it met the refusal), and a script's
`xschem exit closewindow force` with the count up no longer ended the process.

**The repair.** The refusal asks a mark that only a walk of the hierarchy raises:
`xctx->walk_hold` (`src/xschem.h`), raised by `window_walk_begin()` and lowered by
`window_walk_end()` (`src/xinit.c`) on the context it was raised on. Both roads of a walk
raise it: `window_hold()` / `window_release()` for the dispatcher's arms (netlist,
`hier_psprint`, `list_hierarchy`, `hier_instances`; the `n` key goes through the first), and
two calls around the drivers in the Shift-N arm of `callback()`, where it already brackets
them with `netlist_sel_keep()` / `netlist_sel_back()`. `window_close_refused()` asks that
mark alone, at the very top of `destroy_window()` and `destroy_tab()` and in the `exit` arm
of the dispatcher before it swaps or closes anything. There is no single door: the `exit`
arm moves the main window's sheet into another window before it reaches `destroy_window()`,
and ends the process without reaching it at all.

The line in the session window, when a dialog of the walk is up (its alert, a box that
holds the grab):

    Close: this window is busy, a dialog of the command under way in it is waiting for its answer. Answer the dialog first, then close the window.

and when the walk is waiting with no dialog (the conversion of a hierarchical print to pdf,
a replacement of the proc `netlist` that waits):

    Close: this window is busy, a netlist, a print or a list of its hierarchy is under way in it. Close the window when that has ended.

**Quit asks first.** `quit_xschem` (`src/xschem.tcl`) reads `xschem get walk_hold` (how many
windows are inside a walk) before it closes anything; when one is, nothing is closed and it
says, with the same two endings:

    Quit: a window is busy, a dialog of the command under way in it is waiting for its answer. Answer the dialog first, then quit.
    Quit: a window is busy, a netlist, a print or a list of its hierarchy is under way in it. Quit when that has ended.

After the alert is answered Quit works. A forced quit (`quit_xschem force`) is not asked.

**A forced exit.** `xschem exit closewindow force` passes the refusal on the one road that
ENDS THE PROCESS (the main window, no other window to swap in): a script that asks for the
end gets it. Probed inside a walk, with the alert up: the process ends, exit code 0, no
abort; `quit_xschem force` with two windows the same. With another window open, a forced
`xschem exit closewindow` of the walking window is still refused (it would close that
window and leave the process running, and the walk would come back into nothing).

With the count up and no walk under way (the verifier's five states) a close and Quit do
what the build before the close pass did. Ctrl-W and Ctrl-Q typed while a window is busy
were dropped by `callback()` already. `destroy_all_windows()` and `destroy_all_tabs()` were
not changed; Quit no longer reaches them while a window is inside a walk.

## What holding the window changes

Measured with the probes of the receipt, each before and after:

- While the alert of a netlist started from the menu is up, no other window becomes current,
  whatever the pointer or the focus does. The alert is answered and the netlist is written.
- The count is 0 in both windows afterwards.
- The selection and the view of the first window are those of before (`netlist_sel_keep()`
  and `netlist_sel_back()`, issue 1923, are inside the hold).
- A verb that refuses a busy window (`xschem hier_instances`, `xschem descend`, `xschem
  go_back`, ASE-L's Netlist and Run key) is refused while the alert of a menu-started netlist
  is up, as it always was while the alert of a key-started one is up. None of them is called
  from inside the netlister; the `netlist_postprocess` hook runs after the release.
- A Tcl proc put in the place of `netlist` (the proc the driver hands its file to before it
  returns; `src/xschem.tcl`) runs inside the hold. The shipped proc asks no verb that
  refuses a busy window. A replacement that asks one (`xschem descend`, a switch to another
  window) is refused now, where it used to make the netlister come back on another sheet or
  in another window. Two stand-ins of `test_netlist_keeps_selection_1923` (bands H and W)
  did exactly that, to hold the guards of `netlist_sel_back()`; they were red with the
  hold and now let the window go for their own step. Row W of that suite also holds that
  the window the netlist was asked in is the current one again afterwards. Inside such a
  replacement `xschem descend` answers 0 and `xschem get descend_error` says `busy` (issue
  0251's way to tell "I was ignored"; row S12); `xschem hier_instances` raises its busy
  sentence. `xschem descend` was not made to raise it too: its answer is documented as 1
  or 0.
- An Expose of ANOTHER window that arrives while the alert is up is not served (see Open 2).

## Rows

`tests/headless/test_netlist_holds_window_1924.tcl`, registered in `hcases` and `dcases`.
Band S (both arms): the count inside and after, for every format and option, nested, on the
error return, for the list, the print and `hier_instances`, and inside those three walks
(row S10, read by `is_xschem_file`). Bands W (tabs off) and T (tabs
on, a detached tab), display arm: the menu bar's Netlist with the pointer entering the other
window, with a click, from `xschem netlist`, with the focus and `mouse_follows_focus` off,
with a resize, and the list and the print with their own alert; after each, the first window
is current with its selection and view, the count is 0 in both windows, the user's next
Delete acts in the first window, and the other window takes the pointer. Since the close
pass: every visit is read back (where the pointer, the focus or the size is) before its
row claims it; S11 (a window opened from inside the walk: the count is lowered on the held
window, which is current again) and S12; WP1/WP2 and TP1/TP2 (the other window's picture
after a netlist during which it was covered and uncovered); rows 19 to 29 of both bands
(the close button of the netlisting window from the menu and from the `n` key, the first
window and a window of its own, Quit, and the same button with no command under way).
Since the repair of the close pass: S13 (a TAB inside a walk: its own destroy, which is
`destroy_tab()`, `xschem exit closewindow` and Quit, asked from inside the walk with no
dialog up, close nothing and say the words for a wait; `xschem get walk_hold`); rows 23
(Quit during the alert says its line and closes nothing), 30 and 31 (a forced close with
another window open), 32 (the count up and no walk: under a foreground wait, under ASE-L's
wait, with the count raised as a dialog raises it, the close button closes the window and
so does a forced close); WP1 and TP1 read that the window IS unpainted once the cover is
gone. Not rows, because the process ends there: Quit and the main window's close under a
foreground wait, a file dialog or the text dialog, a forced exit inside a walk; their probe
logs are named in the receipt. On the tree before
the guard the suite prints the FAIL of row W1 and dies at row W2.

## Open

1. **NOT cured: the other road of the investigation (its steps 1 and 2).** Tabbed interface
   on. Main window with its first sheet and three more tabs. Right-click the third tab >
   Detach to window; right-click the fourth tab > Detach to window. Move the pointer into
   the first detached window and press Ctrl-W. The current context is now the second tab,
   which the main window does not show: a current context with no drawing area. The cause is
   read in `destroy_window()` (`src/xinit.c`), which goes back to the tab `tab_queue GET`
   names and does not keep the record of the tab in front, and in the way back from a
   redraw-only visit in `callback()`. Reproduction: `/home/analog/gbs15/M1/p1.tcl` (its
   header names the settings). With this guard the Netlist entry of the menu bar no longer
   aborts from that state (it did, when the remaining detached window was resized while the
   alert was up: measured, receipt), but the state itself forms as before, the menu bar's
   Netlist then netlists the hidden tab, and anything else that trusts `xctx` across an event
   loop in that state is unprotected. Neither `destroy_window()`, `new_schematic()` nor
   `handle_window_switching()` was touched. A decision for the user.
2. **While a window is held, another window is not repainted until the hold ends.**
   `switch_window()` (`src/xinit.c`) refuses a redraw-only visit when the current window's
   count is up, so a part of another xschem window that is uncovered while the alert of a
   netlist is up stays unpainted while the alert is up. Since the close pass the refusal is
   noted and made good: when `window_release()` has lowered the count, each window that
   asked gets one Expose of its whole canvas through `callback()`, the engine's own
   redraw-only visit (`windows_redraw_owed()`, `src/xinit.c`); rows WP2 and TP2 hold the
   picture. Two things are left. The window is still not repainted WHILE the alert is up
   (the reference build repainted at once on the menu road). And a netlist started with
   the `n` key leaves it unpainted afterwards too, as it always did: that walk ends inside
   `callback()`, whose own count is still up, so nothing is paid then; one call of
   `windows_redraw_owed()` at the end of `callback()`, where its count comes down, would
   serve that road with the same code. Not made: `callback()` and
   `handle_window_switching()` were not this item's to change. A decision for the user.
3. **The engine does not learn a new size of a window that is not the current one.** After a
   resize of the other window while the alert is up, the canvas is 620 wide and the engine's
   width of that window still reads 500 when the pointer enters it, on the build before the
   guard and after it alike. Not of this guard; seen while measuring item 2.
4. `test_raw_read_dispatch` on a display now ends ALL PASS (three runs of three; it died
   there before, which is how issue 1919 found the abort). It is still registered in `hcases`
   alone: Open 8 of issue 1919 (one row for the list of calls that met a dialog) stands
   before it goes into `dcases`, and that registration is the driver's to make.
5. **A window opened from inside the walk costs the selection** (the verifier's L2, both
   builds). With x1 selected and a replacement of the proc `netlist` that opens a window,
   nothing is selected in the first window afterwards: `netlist_sel_back()` runs before
   `window_release()`, sees another window current and frees what it had parked; the colour
   of the Netlist button is set through `xctx` at that moment too, on the opened window.
   The shipped proc opens no window. The cure would be to go back to the held window before
   the selection is put back. Not made in the close pass.
