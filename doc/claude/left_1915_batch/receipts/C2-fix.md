# Receipt — crew C, close: issue 1918 (items 4 and 8 of issue 1915, Open 2 of issue 1914)

Close agent of crew C, 2026-12-05, in `/home/analog/gopw` on top of `1eb5bca32`, on the fix
agent's uncommitted change. Base build `/home/analog/gb15` (`63d9e547f`), run and never
edited. Probes and logs: `/home/analog/gbs15/C/`, every name of mine starting `c_`. Every
build, suite and probe ran through `nice -n 15 ionice -c 3`; xschem only through
`run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`; never on
`:0`, `:99` or the user's screen. Builds were serial `make -C src`. Before the throwaway
copy `free -g` read 16 GiB available and `df -h /mnt/c` 184G free; load average 9 to 10
throughout. No valgrind run: the new code allocates only through `Tcl_SplitList()`, each list freed in
the block that split it; not measured. No sub-agent, no full regression,
nothing committed. `src/save.c` and the ring logic of both undo engines are untouched;
`src/in_memory_undo.c` is as the fix agent left it.

One heavy process ran at a time. Once I started a list (the final suites on both arms, then
the verifier's probes, one after another: `c_b2.sh`) with the tool's background switch and
wrote the documents meanwhile; I started nothing beside it.

## A — the value of `xschem hilight_snapshot` reads in both directions (finding 1)

What the base build's reader does, read in `/home/analog/gb15/src/hilight.c` before the
form was chosen: `hilight_snapshot_parts()` walks the record key by key and skips a key
that is none of `file`, `path`, `color`, `drill`, `nets`, `markers`;
`hilight_snapshot_record_ok()` refuses a row of `nets` that has not exactly six words (and
`hilight_snapshot_apply()` there puts only six-word rows). So a word added to a row is
refused, and a key added to the record is skipped. The Tcl readers
(`ase::ui::sod_hi_held`, `ase::ui::sod_hi_steps`) take `nets` and `markers` by key and the
words of a row by index.

Built: the mark travels in a key of the window's record, `own {{<path> <token>} ...}`,
written last, after `markers`; the rows of `nets` have six words again. In `src/hilight.c`:
`hilight_snapshot_ctx()` writes it; `hilight_snapshot_parts()` hands `own` out (NULL when
the record has none); `hilight_snapshot_record_ok()` refuses a seven-word row again and
refuses a row of `own` that is not two words; `hilight_snapshot_apply()` has a parameter
`own` and marks the rows it names among those it has just put (a row it names that is not
there marks nothing); `hilight_restore_snapshot()` passes `own` at both calls, the window
with a record and the window without one. The comment of the dispatcher branch
`hilight_snapshot` in `src/scheduler.c` says the same.

Measured across builds, probe `c_snap.tcl` run by `c_b1.sh` (the verifier's `v_snap.tcl`
with a plain device highlighted too and the option as asked; the same fixture folder for
writer and reader). The clone writes
`nets {{. {  l3} -9 ..} {. { R1} -7 ..} {. { R2} -11 ..} {. NC -9 ..}} markers {} own {{. { R1}} {. { R2}}}`.

- The base build reads it: answer 1. With the option off: the net NC, its label, the plain
  device R2 and R1 are drawn and in the table, and still after a net is lit and cleared.
  With the option on: NC, its label and R2 are back; R1 (`highlight=true`) is dropped by
  that build's own pass, which is what it does with a value it wrote itself (defect 4 of
  the issue). Before this pass the base build answered `not a snapshot (a window's record
  does not read)` and put nothing back.
- The clone reads its own value: answer 1, R1 and R2 back with their marks (`own` in the
  value taken afterwards names both), and still after a net is lit and cleared.
- The clone reads the base build's value (no `own`): answer 1; its rows are nobody's own,
  so with the option on R1 follows its nets and is dropped, with the option off it stays.

The verifier's own `v_snap.tcl` again, clone to base and base to clone: see "The
verifier's probes" below.

Rows, in `tests/headless/test_own_hilight_stays_1918.tcl`, both engines:
- **P1** (as it was): the clone reads its own value with the own mark back.
- **P2** (rewritten): every row of `nets` has six words, and the key `own` names R1's row
  and no net's. This is the form the base build's reader takes; the base binary itself is
  not in the suite (it does not exist where the regression runs), it is in the probe.
- **P3** (rewritten): a value with no `own` is put back and its rows are nobody's own; a
  row of `nets` with a seventh word is refused; a row of `own` that is not a path and a
  token is refused; a row of `own` for a row the value does not hold marks nothing.
- **W3** (new, display arm): a tab the value has no record for is filled from the first
  record with the marks.

## B — "With the option off nothing changes" (finding 2)

The sentence is corrected in the issue file (Limits) and in the spec
(`doc/claude/specs/net_hilight_styles.md`, section 5.5): with the option off one thing
changes, and the option is off by default. The behaviour is decision 3 below and in the
issue file's new section "Decisions that are the user's". Row **K12** (new, both engines,
with `en_hilight_conn_inst` 0) holds it by name: label `l1` found by
`xschem search exact 0 name l1`, its net NA highlighted in another colour and
unhighlighted: the label is drawn in the search's colour while the net is lit (the rest of
the net in the net's colour) and afterwards, its row as the search left it, a highlight
present; `xschem unhilight_instname l1` takes it, nothing left.

## C — `if(set)` in the own arm of `propagate_hilights()` (finding 3)

Taken out. The arm now reads: an instance with a row of the user's own has that row's
colour, in every pass. The row's colour is the instance's by the field's own contract
(`Hilight_hashentry.own` in `src/xschem.h`), a pass that only clears has no reason to be
an exception, and the condition had no row and no visible effect. The suite is green
without it on both arms, as the verifier had measured (`v_x5.nogui.log`).

## D — the renamed device (finding 5): not started, kept in Limits

Measured by reading: an existing instance gets a new name through `new_prop_string()`
(`src/token.c`) from five places: `apply_symbol_prop()` (`src/editprop.c`, the attribute
dialog), the verbs `reset_inst_prop` and `replace_symbol` of `run_core()` and the
dispatcher branch `setprop` (`src/scheduler.c`), and `check_unique_names()`. The same
function names every new instance (`place_symbol()`, `copy_objects()`, `merge_inst()`,
`place_merged_pin_inst()`), where the slot already carries the source's name: inside it a
rename and a copy look alike, so the one common place cannot move the row (it would take
the original's row for its copy). And the undo of a rename puts the old name back by
reading the whole sheet (`pop_undo()` in `src/save.c`, which I must not change, and
`mem_pop_undo()`), where nothing but the name says which instance is which: a row moved at
the rename would not come back with the name without a hook there. Five places and a hook
in the undo read-back did not fit the box, so nothing of it is built. The issue file's
Limits say what the verifier's probe shows (lines E1 to E5, the same in my re-run), that
a deleted device keeps its row on purpose (F1 to F4: delete and undo bring the colour
back), and Open 3 with decision 4 put the rename to the user.

## What I changed

- `src/hilight.c`: `hilight_snapshot_ctx()`, `hilight_snapshot_parts()`,
  `hilight_snapshot_record_ok()`, `hilight_snapshot_apply()`, `hilight_restore_snapshot()`
  (A); `propagate_hilights()` (C); the comment above the value's form.
- `src/scheduler.c`: the comment of the branch `hilight_snapshot`.
- `tests/headless/test_own_hilight_stays_1918.tcl`: K12 new, P2 and P3 rewritten, W3 new,
  the header's band list.
- `doc/claude/issues/1918-*.md`: the form of the value, the own arm, the rows, Limits
  (the option off, the deleted device, the renamed device, `-fast`), "Decisions that are
  the user's" (four), Open (three), `open=3` in the stamp.
  `tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`.
- `doc/claude/specs/net_hilight_styles.md`, section 5.5: the key `own` and what a build
  without it does, the default-setting change, the colour after every pass, the row kept
  under the name.
- The quiz question `device-own-highlight-stays` is still right (its proof strings are in
  the code; `test_startup_quiz` passes on both arms).

The make log of the clone (`c_make.log`) holds no warning.

## Red first

- **The base build** (`c_s1.base.nogui.log`, the suite file run with `/home/analog/gb15`):
  48 failed, 24 passed. Of the rows of this pass: K12 on both engines (`{0 4}` while the
  net is lit, then nothing, `unhilight_instname` answers 0), P2 (`NO KEY own`), P3 (the
  bad `own` is let through: that build skips the key).
- **The build of the first form**, the fix agent's seventh word (the throwaway copy as
  copied, before any change of mine; `c_s1.fixagent.nogui.log`): 4 failed, 68 passed: P2
  (`7` words a row, `NO KEY own`) and P3 on both engines.
- **Guards taken out in the throwaway copy** (`c_mut.py`, rebuilt each time):
  - the marks not passed for a window that has no record (`hilight_restore_snapshot()`),
    the check of a row of `own` and a seven-word row let through
    (`hilight_snapshot_record_ok()`), one build, on a private display (`c_x1.gui.log`): W3
    red (`{0 0} 0`), P3 red on both engines in its second and third word, 72 passed;
  - the rows `own` names not marked (`hilight_snapshot_apply()`), without a display
    (`c_x2.nogui.log`): P1 red on both engines, 70 passed.
  - the key not written: that is the base build and the first form above (P2).
- C has no row: the condition is gone.

## Suites, final build

Without a display, all pass (`c_fin.nogui.log`): `test_own_hilight_stays_1918` 72 checks
and one `skip:` line (band W), `test_mem_undo_header_1914` 20,
`test_walks_leave_window_1916` 109, `test_sod_rect_toggle_1907` 23,
`test_ase_find_var_1909` 184, `test_undo_link_symbols`, `test_startup_quiz` 322,
`test_issue_stamp` 102, `test_hilight_case_senders` 21, `test_pin_marker_1724` 81.

On a private display, all pass (`c_fin.gui.log`): `test_own_hilight_stays_1918` 75
checks, `test_sod_colours_1906` 47, `test_sod_take_back_1903` 35,
`test_sod_rect_toggle_1907` 36, `test_sod_rect_1902` 52, `test_sod_pick_no_select_0204`
75, `test_mem_undo_header_1914` 20, `test_walks_leave_window_1916` 160,
`test_ase_find_var_1909` 296, `test_undo_link_symbols`, `test_startup_quiz` 407,
`test_issue_stamp` 102, `test_ase_sod_saved_marks_1901`, `test_ase_terminal_pick_1724`
272, `test_selection_dim_1769` 92.

After the last edits of the issue file and the spec, without a display again
(`c_fin2.nogui.log`): `test_issue_stamp` 102, `test_startup_quiz` 322. `make -C src`
answers `Nothing to be done` (the binary is the one the lists ran).

The suites that name a changed function (`hilight_snapshot`, `hilight_restore`,
`propagate_hilights`) are `test_ase_find_var_1909`, `test_sod_colours_1906`,
`test_sod_rect_toggle_1907`, `test_undo_link_symbols` and the new one: all in the lists.
No `TIMEOUT` (the lists ran with `SUITE_TIMEOUT=1200`).

## The verifier's probes my change touches, again

Run by `c_b2.sh` after the suites, verdicts in `c_b2.verdict` (every run ended, none
with `FATAL`). The verifier's probes print the seventh word of a row of `nets`, which is
gone, so that column reads `{}` now where it read `0` or `1`; the comparison below is
with that column taken out of both logs.

- `v_own.tcl`, the option off on the disk engine, the option on on the disk and on the
  memory engine (`c_vown.new_*.log` against `v_own.new_*.log`): 51 lines each, no line
  differs. So L2 and L3 with the option off are as the verifier found them (the label
  stays in the search's colour), E1 to E5 (the rename) and F1 to F4 (delete and undo) as
  well, and A7, A8 (`-fast` in a second colour) too.
- `v_win.tcl`, on a private display, as windows and as tabs (`c_vwin.new_t0.log`,
  `c_vwin.new_t1.log` against `v_win.new.log`): 10 lines each, no line differs; the
  restore answers 2 and both windows are as before, the second window gone up to the top
  sheet draws R1.
- `v_pick.tcl`, on a private display (`c_vpick.new.log` against `v_pick.new.log`): 11
  lines, no line differs.
- `v_snap.tcl`: the clone's value read by the base build answers 1 with NC and its label
  back (`c_vsnap.new_read_by_base.log`; the verifier had `not a snapshot` there); R1 is
  dropped by that build's own pass, the option being on. The third run of my list, the
  verifier's old file `v_snap.base.txt` read by the clone, answers 0 windows: a slip of
  mine, that value names the top sheet in the verifier's fixture folder, which is another
  path than the one my list uses, so no window matches. The base build's value read by
  the clone with one folder for both is in `c_snap.base_read_by_new_o1.log` and
  `_o0.log`: answer 1.

## Not run, not measured

- The wider lists of the fix agent and the verifier (the undo suites, `test_calc_pick`,
  `test_ase_hier_pick_0161`, `test_ase_locked_wire_pick_0160`,
  `test_select_label_text_1904`, `test_callback_argc`, `test_ase_plot`,
  `test_walk_keeps_file_time_1913`, `test_undo_dir_fail_1725` and the rest): none names a
  function I changed.
- `v_undo.tcl` (the two engines step by step), `v_time.tcl`, `v_hu.tcl`, `v_noname.tcl`,
  `p1.tcl` to `p5.tcl` and valgrind: the one line of mine in their path is the own arm
  without `if(set)`, which the suite covers on both engines.
- A value carried from this build into the user's other build by hand: the base build is
  the stand-in for "a build without the change".
- The Windows build.

## Decisions that are the user's

1. (fix agent's, unchanged) The user's own highlight of a device wins over the colour of a
   net it sits on while both are there. The other choice: the net's colour while the net
   is highlighted, the user's own back afterwards.
2. (fix agent's, unchanged) On the memory undo engine the highlights are no part of the
   undo history any more, as on the disk engine.
3. **New here (finding 2).** In the default setting (the option off): a net label or pin
   found by a search on its name. Was: it took its net's colour when the net was
   highlighted and was plain once the net was unhighlighted. Is: it keeps the search's
   colour through both, until the user takes it off. The other choice: what a search
   found follows its net as before and only a device keeps a highlight of its own
   (`search()` would enter a label's row without the mark).
4. Whether a renamed device should take its highlight along (D above): five places that
   rename and a hook where an undo reads the sheet back.

The verifier's second decision (whether the value has to read in a build without the
change) is answered by A: it does, in both directions.

## New defects, observations

- None of the product from this pass.
- Observation, band W of the suite (the fix agent's rows, not followed): when W3 takes its
  value, the value has records for `.drw`, `.x1.drw` and `.x2.drw`, so the tabs W1 and W2
  opened are still open after their `xschem new_schematic destroy $below {}`. The first
  form of W3 expected one record and failed on it; W3 now asks only that the new tab is
  not among the value's records and that every window with a record is put back. W1 and
  W2 pass either way. For the driver, with stage D's matter of what suites leave behind.
- Not mine and not touched: the undo history's abandoned branch (the verifier's finding 7,
  `v_ring.tcl`).

## Slips of mine

- Twice a command's output came back larger than it should have (a list of the callers of
  `pop_undo`, and the difference of two logs of the verifier).
- The first form of W3 (above) failed on the display arm in the clone; corrected and run
  again.
- The run of `v_snap.tcl` with the verifier's old value file (above) measured nothing.
- `test_undo_link_symbols` left `xschem_library/examples/nand2~.sch` in the clone on each
  arm (known, stage D's matter); removed.

`git status --short --ignored | /usr/bin/grep '~'` prints nothing at the end.
`/home/analog/gopwx` and `/home/analog/gbs15/C/c_fx` do not exist. No process of mine is
left. Nothing is committed.
