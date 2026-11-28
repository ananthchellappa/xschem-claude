# Backlog batch 2026-11-28 — PLAN

Base: `21480dcfc` (fluid-editing).

## Why

On 2026-11-28 the user asked what backlog the public tree has, and then wrote: "use lite batch
mode (3 sub-agents max per crew) to fix 1719, 1720 and 1725. You handoff and collect receipts".
The three are open defects, each a crash or a silent loss of work. None needs a ruling: each fix
restores what the code already promises. Issue 1706 is the same crash as 1725 seen from the side
of the directory names, so crew C takes it in the same pass (the driver's addition, told to the
user before the launch).

## Shape

One crew per issue, each in its own clone, three agents at most: **fix**, then **verify**, then
**close** (the close agent runs only when the verifier leaves a blocker or a should). No second
verify: the driver re-runs the verifier's probes on the closed tree. The driver hands off,
collects the receipts, merges the three clones into one, gates once with the full regression and
commits.

| crew | issue | clone | code it is expected to touch |
|---|---|---|---|
| A | 1719 | `/home/analog/bk19` | `src/scheduler.c`, `src/store.c` |
| B | 1720 | `/home/analog/bk20` | `src/xinit.c` |
| C | 1725 and 1706 | `/home/analog/bk25` | `src/save.c` (and what 1706 names in `src/xinit.c`, `src/main.c`) |

`/home/analog/bkb` is the base build at `21480dcfc`. Nobody edits it; it is there to show a row
red on the base. Scratch for probes: `/home/analog/bks/<crew>/`.

Crews B and C may both need `src/xinit.c`. Stay inside the functions your issue names, so the
driver can merge the two diffs.

## Stage A — issue 1719: a position nothing bounds

Read `doc/claude/issues/1719-*.md` first; its table is the acceptance.

Wanted:

1. `xschem rect`, `xschem line` and `xschem wire` refuse a position that is not `-1` and not in
   `0..count` with a Tcl error that says what to give instead. Nothing is stored and the sheet is
   not marked modified by a refused call.
2. `storeobject()` and `wire_store()` do not write outside the array whatever a caller passes
   (refuse and say so through `dbg`, or clamp; say which you chose and why).
3. **The family, in the same pass.** Sweep `src/scheduler.c` for every other verb that hands a
   number from the command line to a store function as an insert position (arc, polygon, text,
   instance placement and whatever else you find) and bound it the same way. For verbs that take
   an object INDEX from the command line (reading or changing object n), measure a negative and a
   too-large index on each; fix those that write or read outside an array when the cure is the
   same bound check, and list the rest in the receipt with a reproduction.
4. A suite `test_obj_pos_bounds_1719`, registered, with one row per row of the issue's table
   (the refusal, the file holding what was really drawn, the process alive), rows for every
   sibling you bounded, and rows that a valid position still inserts where it says. If the usage
   text of a verb changes, update the place the command list is generated from.

Valgrind is installed. A crash on the base kills the process, so show the base's behaviour with
one process per call.

## Stage B — issue 1720: closing a window that is not the current one

Read `doc/claude/issues/1720-*.md` first; its table is the acceptance. It needs a display.

Wanted:

1. `destroy_window()` asks about the window it is closing: the modified check, the name in the
   prompt and the parent of the prompt are that window's. The context that was current before
   the close is current again afterwards (or, when it was the one closed, whatever the code does
   today).
2. A drag still held in the window being closed is ended first, as `end_live_fluid_drag()` does
   today for the current window (issue 1716 G1), so the prompt sees it.
3. **The family, in the same pass.** The same question for `destroy_tab()`,
   `destroy_all_windows()` and `destroy_all_tabs()`, and for quitting xschem with several windows
   or tabs open: does each ask about the window or tab it is about to drop? Measure every one
   with the tabbed interface off and on; fix what has the same cause; write down what has
   another cause with a reproduction (issue 1726 is a known neighbour and is not part of this
   stage).
4. A suite `test_close_other_window_1720` for the display arm, registered, with the three rows
   of the issue's table, each for OK and for Cancel, tabbed off and on, and the cell file and the
   `~` backup read after each close. The close is made the way the title bar makes it (the
   window's `WM_DELETE_WINDOW` command) while another window is current. The answer to the
   prompt must be scripted; `test_drag_abort_backup_1716` shows one way a suite answers
   `tk_messageBox`.

## Stage C — issues 1725 and 1706: a failed undo directory, and names that collide

Read `doc/claude/issues/1725-*.md` and all of `doc/claude/issues/1706-*.md` first (its sections
"Three more NULL doors", "Upstream" and "Fix direction, refined by this sighting" are part of
this stage).

Wanted:

1. A context whose undo directory could not be created does not crash: not at close, not at
   exit, not at undo, redo or the next edit. Undo stays disabled for that context and the user
   is told once.
2. Every door issue 1706 lists that reaches the same NULL is closed, each with a row.
3. The names: `random_string()` uses the whole alphabet and processes started in the same second
   do not walk the same list (the process id in the seed, or `mkdtemp`; say which and why). Look
   at every caller of `create_tmpdir()` and `open_tmpfile()`, not only the undo directory.
4. A suite `test_undo_dir_fail_1725`, registered, with the bad-directory probe of issue 1725 on
   both arms (`create` and `create_window`), a row for each door of 1706, a row that two names
   drawn in one process use letters beyond the first few, and a row that several processes
   started together all get a directory. Both issue files are updated.

## Stage D — driver

Merge the three clones in `/home/analog/bkg`, run each new suite and the suites that name a
changed function on both arms, re-run the verifiers' probes, one full regression, commit, bring
it to the main tree and rebuild there. File what the receipts hand over: new defects, decisions
that are the user's, looks.
