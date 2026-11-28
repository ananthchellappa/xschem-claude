# 1725 — a window whose undo directory could not be created crashes xschem when it is closed

**STAMP:** `v1 claim=fixed tree=21480dcfc stamped=2026-11-28 fix=taken open=1 by=backlog1128-C`

Found on 2026-11-19 by the second review of issue 1724, while it stress-ran the new
`test_pin_marker_1724` suite. It is not caused by issue 1724: a binary built from this
commit's `src/` crashes the same way. Filed on that day, fixed on 2026-11-28: see "What
was built" at the end. Everything between here and there is the record as filed.

## What happens

1. A second window or tab is opened and something is edited in it, so that context asks
   for its undo directory (`init_undo()` in `src/save.c`, reached from the first
   `push_undo`).
2. `create_tmpdir()` fails five times. `init_undo()` then prints
   `init_undo(): problems creating tmp undo dir, Undo will be disabled`, sets `no_undo`,
   and still marks the context as initialised, with `undo_dirname` left NULL.
3. When that window is closed, `delete_undo()` builds a path from the NULL directory name
   and `my_snprintf()` calls `strlen(NULL)`: `FATAL: signal 11`.

Backtrace taken with gdb on the working-tree binary: `strlen` <- `my_snprintf` <-
`delete_undo` <- `delete_schematic_data` <- `new_schematic`.

## How a directory comes to fail

Two ways were measured.

- **The temporary directory cannot take it.** With the Tcl variable `XSCHEM_TMP_DIR`
  pointing at a directory that does not exist during the second context's
  `xschem push_undo`, then `xschem new_schematic destroy <second> {}`: the process dies.
  With `create_window` instead of `create` the destroy answers and the process dies at
  exit. The same probe without the bad directory passes.
- **Several xschem processes start in the same second.** `random_string()` in
  `src/save.c` seeds once with `srand((unsigned short) time(NULL))`, and it draws each
  character with `rand() % (sizeof(charset) - 1)` where `charset` is a pointer, so the
  names use only the first few letters of the alphabet. Every process started in one
  second therefore walks the same list of names. Two or three processes get through on
  the five retries; eight started together lost four, each printing
  `create_tmpdir(): failed to create /tmp/xschem_undo_<letters>, aborting` before the
  crash. In the review's stress run, 5 of 32 parallel display-arm runs of
  `test_pin_marker_1724` ended this way (that suite opens and closes the waveform
  viewer's context, which pushes undo).

One full regression run is serial, so the gate is not exposed. A parallel audit, or
several sessions starting suites together, is. For a user: a window opened while the
temporary directory is full or unwritable crashes xschem when that window is closed.

## Open items

1. **The crash.** `init_undo()` should mark the context initialised only when
   `create_tmpdir()` succeeded, so `delete_undo()` takes its not-initialised arm (or
   `delete_undo()` returns early on a NULL directory name). Tried by the review in a
   scratch build only: the bad-directory probe then answers and passes, and undo stays
   disabled for that context. Not tried in this tree. It needs a suite of its own that
   points `XSCHEM_TMP_DIR` at a missing directory, creates a second context, pushes undo
   there, restores the variable, destroys the context and asserts the process is alive.
2. **The names.** `random_string()` should index with the length of the string, not the
   size of a pointer, and mix the process id into the seed (or `create_tmpdir()` should
   use `mkdtemp`). A row: two names drawn in one process use letters beyond the first
   few.

The review's probes are not in the tree. Their shapes are described above closely enough
to rewrite: the bad-directory probe is nine lines of Tcl.

Related: issue 1706 is the same crash, filed on 2026-11-15 from the name-collision side
(the seed, the alphabet, the three other doors that reach the same NULL, and what
upstream has). Its section of 2026-11-19 has a full regression run that lost one case
this way while other sessions were starting xschem on the same machine.


## What was built (2026-11-28, backlog batch, crew C)

Built on `21480dcfc` together with issue 1706, as uncommitted changes of the crew's clone;
the receipt is `doc/claude/backlog_1128_batch/receipts/C-fix.md`.

### The crash (open item 1)

- `init_undo()` in `src/save.c` marks a context initialised only when `create_tmpdir()`
  gave it a directory, and answers whether the context has one.
- When the directory cannot be made, `undo_dir_failed()` (new, `src/save.c`) moves that
  context to memory undo, the way `xschem undo_type memory` sets it, and `push_undo()`
  hands the push that met the failure to `mem_push_undo()`, so the edit that met the bad
  directory can itself be undone. **This is not what open item 1 proposed** (undo left
  disabled). The reason is in issue 1706, "Fix direction, refined by this sighting": with
  undo disabled the hierarchy walks lose their own save and restore, and a window with
  no undo at all is worse for the user than one whose undo is in memory. What memory undo
  lacks is the same in both cases: nothing to recover after a crash.
- The user is told once per failure, on stderr (two lines: what happened, and what brings
  undo on disk back) and in the status bar (`statusmsg_hold()`). With a display the Tcl
  variable `undo_type` of that window becomes `memory`, so the box "Undo buffer on Disk"
  of the Options menu is unticked there and ticking it is the retry. Without a display
  the variable is one global for every context and is left alone.
- `delete_undo()` and `pop_undo()` return when the context has no directory, whatever set
  the flag. `pop_undo()` needs it for a door found while building this: `move_objects()`
  and `copy_objects()` in `src/move.c` call the disk `pop_undo()` by name when a move that
  connected two pins by touching is aborted, so a window on memory undo (the user's own
  choice in the Options menu is enough) crashed there on the base.

### The names (open item 2)

`random_string()` declares its alphabet as an array, so the whole of it is drawn from, and
seeds with `tmpname_seed()`: the second and the process id, each multiplied by an odd
constant. Two processes alive in the same second cannot share a seed. The process id and
not `mkdtemp()`, because the one generator serves `create_tmpdir()` and `open_tmpfile()`
(whose names carry a suffix) on Unix and on Windows.

### The suite

`tests/headless/test_undo_dir_fail_1725.tcl`, registered in `tests/run_regression.tcl`
in both lists, with its helper `tests/headless/undo_dir_fail_child.tcl`. Every door runs
in a process of its own with a temporary directory inside the suite's scratch. Every row
was seen red on the base build `21480dcfc`, on both arms.

- `C1`/`C2` with `create` and with `create_window`: the probe described above; the window
  closes, xschem leaves with status 0, the user was told once with the cure.
- `E0` to `E7`: the edit that met the bad directory, undo, redo and the next edits in
  that window; the status bar; the main window still on disk; the Options box (display
  arm only, a `skip:` line without one); a clean exit.
- `D1` to `D6`: the doors of issue 1706 (see there).
- `N1` to `N3`: the names (see issue 1706).
- `W1` and `F1`, `F2`: added by the closing pass, below.

### The closing pass (same day, after the verifier; receipt `C2-fix.md` beside the first)

- **A window opened from the failed one.** With a display the Tcl variable `undo_type` is
  the window's own, and a context made while that window is the current one starts from it
  (`alloc_xschem_data()` in `src/xinit.c`). So a window or tab opened from the failed one is
  on memory undo as well, as after the user's own choice in the Options menu; without a
  display it is on disk. Nothing told the user. `undo_dir_failed()` now says, with a
  display, `this window, and every window or tab opened from it, keeps its undo in memory`
  on stderr and the same in the status bar, and that the box is ticked `in each such
  window`. Row `W1` states both arms.
- **What the fall-back is for, measured.** With undo merely disabled, a netlist whose own
  push meets the bad directory is written without the sub-sheet and without a word: the
  walk cannot save the top sheet and does not descend. Rows `D2a`, `D2b` and the new `D2c`
  (a SPICE netlist) now give the top sheet an unsaved edit and read the netlist for a
  device of the sub-sheet; `D2b` and `D2c` are red in a build where `undo_dir_failed()`
  sets `no_undo` instead. The same rows hold that an edit made with undo switched off
  makes no undo directory (`init_undo()`).
- **The layered tests of the directory name.** Row `D6` drives the failed window back to
  the disk engine with nothing pushed, then undo, redo and `xschem undo_type memory`. The
  suite's header says which pairs of layers each row holds.
- **A print whose temporary file cannot be made** is issue 1706's part; rows `F1`, `F2`.

## The user's rulings of 2026-11-28, and the look

Entered on the rulings page (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd):

1. **Memory undo stays** for a window whose undo directory could not be made (the crew's
   choice over "undo disabled, told once", now the user's).
2. **A window or tab opened from such a window starts on memory undo too**, and the message
   says so: as built.
3. **The words of the message** are fine as built.
4. `sig_handler()` making no emergency directory for a window that pushed nothing: as built
   (the door of issue 1706).

**The look did not find the message.** The user set `XSCHEM_TMP_DIR` to a directory that is
not there, drew a wire in wire command mode and saw only `DRAW WIRE!` in the status bar.
Measured afterwards on a hidden display with the same steps through the engine's event entry
(probe kept outside the tree): the sentence does reach the status bar at the click that
completes the first wire, in the stock setup and in the Cadence-style one. A held status
line lasts until the next click (`statusmsg_hold()`), and in chained wire drawing the next
click follows at once, so the line was on screen for under a second. Why the user saw
nothing at all was not established beyond that.

Built for it in the second pass of 2026-11-28: `undo_dir_failed()` sends the same sentence to
the CIW as well, which keeps what it is told. Row `E8` of
`tests/headless/test_undo_dir_fail_1725.tcl` (display arm) holds that the CIW is told once.

## What is left (`open=1`)

1. **The look is still owed**: the sentence in the CIW, on the user's own screen. Start
   xschem, type `set XSCHEM_TMP_DIR /no/such/dir` in the CIW before any edit, draw a wire,
   and read the CIW.

Not an item of this issue, filed as item 4 of issue 1785: the two calls in `src/move.c`
that name the disk `pop_undo()`. They no longer crash; under memory undo the aborted move is
still not popped from the undo stack. The driver tried the cure the crew proposed (the call
through `xctx->pop_undo`) and took it out again: it crashes without a display.
