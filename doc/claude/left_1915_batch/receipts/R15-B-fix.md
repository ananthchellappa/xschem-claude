# R15-B-fix — item B of the fourth batch of the twelfth round, part 1: a drag that ends where it began gives the wire ends back (issue 2304)

Builder's receipt, part 1. The copy: `/home/analog/g15b` (a linked worktree at `ee873322f`).
Probes, logs and the red runs: `/home/analog/gbs15/R15/B/`. Nothing is committed. Clock
times are from `date`: start 07:47:05, this receipt closed at 08:28, of 120 minutes. The
guard (`ok_to_run.sh`) never waited (no wait line at any start). Part 2 (issue 2326: the
pass that removes wires after a move, and its sentence) is not built and not touched.

## The C functions and Tcl entries changed or added (full names)

| file | function | what |
|---|---|---|
| `src/move.c` | `move_objects()` | the ONLY code change: in the END's return for a drag released with no distance ("button released after clicking elements, without moving"), right after `xctx->ui_state &= ~STARTMOVE;`: one statement, `if(stretch_wait_given_up(0)) { xctx->movelastsel = xctx->lastsel; end_was_dirty = 1; }`, and its comment |
| `src/select.c` | (the comment above `stretch_wait_given_up()`) | three comment lines that name the new caller. The function's body is NOT changed |
| `src/startup_quiz_bank.tcl` | `drag-out-and-back-gives-wire-ends-back` | one new question, topic `Wires on a dragged device` (a new topic, one entry; `Selection` is at its cap, `Wires` has one place left, which is left for part 2) |
| `tests/run_regression.tcl` | | the new suite in both lists, each time right before `test_no_untitled_litter` |
| `tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl` | | NEW suite |
| `doc/claude/issues/2304-a-drag-that-ends-where-it-began-gives-the-wire-ends-back.md` | | NEW, stamp `tree=ee873322f` (`merge-base --is-ancestor ee873322f fluid-editing` in the user's tree: rc 0; `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`) |
| `doc/claude/WIRING.md` | | landmine 12 (the new paragraph, and a note that its older clause on the kissing cleanup is cured since issue 1976), landmine 8 (the frees below the call), section 2.1 (the start that comes to nothing), risk 11.8 (what of it is cured) |

Not touched: `stretch_wait_given_up()`'s body, `select_attached_nets()`,
`remove_move_orphan_wires()` and its sentence, `fluid_reroute_restore()`,
`kiss_take_back()`, `copy_objects()`, the ABORT of `move_objects()`, the END's tail,
`end_move_copy_logged()`, `handle_button_press()`, `handle_button_release()`,
`abort_operation()`, `NUMBERING.md`, `CLAUDE.md`. No sentence of the product was
respelled, no line of the session log added.

`git diff --stat` names five files: `doc/claude/WIRING.md`, `src/move.c`, `src/select.c`,
`src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`; three more are new (below).

`git status --short` at the end:

```
 M doc/claude/WIRING.md
 M src/move.c
 M src/select.c
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2304-a-drag-that-ends-where-it-began-gives-the-wire-ends-back.md
?? doc/claude/left_1915_batch/receipts/R15-B-fix.md
?? tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl
```

## What is built

The card `look-a-drag-out-and-back-leaves-the-two-wires-selected` (D428), which the user
answered OK on the decisions page on 14 December 2026: a drag that ends where it began
gives the wire ends back.

**"Today", measured first** on the unrepaired code (`logs/p1_today.nogui.out`,
`logs/p2_today.{nogui,gui}.out`; the suite's bench, V1 with a wire on each pin):

- the user's settings (the Cadence keys, fluid editing on): V1 dragged out and back: three
  things selected (V1 and the two wire ends), where a click leaves one; the same with fluid
  editing off, at the other keys' stretch drag (`enable_stretch` on), and for a pointer
  that never left the press's grid point with the button held;
- the settings the binary starts with, Ctrl, Shift, a device whose pins stand on pins
  (RD), a click with no motion: the device alone; a drag that moved: nothing selected;
- one key further on: `m` and a click, or a second drag: the two wires left selected
  WHOLE, and the Delete key took them; `u` after an edit and the gesture: V1 and two wires
  whole; a wire the user held by ONE end beside R1: left whole, and the Delete key right
  after the release took it; the same one level down and with the undo in memory.

**The cure**: the statement in the table above. `stretch_wait_given_up()` (issue 2285)
gives every wire the press's grab changed the state it had before the press, by the record
`select_attached_nets()` keeps. It answers 0 while `STARTMOVE` is up, so the call stands
after the bit goes down; the live fluid steps are rolled back above it. When a wire's
state changed, the moving set's count follows the list made anew and the window is drawn
again.

**Every choice built that the card does not spell out** (COMMON.md, point 115):

1. *Which state a wire gets.* Asked: "gives the wire ends back, as every other drag's end
   does". Chosen: the state BEFORE THE PRESS, by the record (a wire the user held by one
   end is held by that end again; a wire selected whole stays whole). Other options: the
   END tail's rule (the user's wires are made whole) or the fluid ABORT's (the user's wires
   keep what the grab left; with fluid editing only). They differ only for a wire the user
   held by one end. Confirm card C1 below.
2. *Not behind `fluid_editing`.* The fault was measured with fluid editing off too
   (row D1-nofluid red before), so the cure applies at both. Other option: the fluid drag
   only.
3. *Both doors.* The Cadence drag and the other keys' drag with `enable_stretch`
   (row D1-other red before): one return serves both. Other option: the Cadence drag only.
4. *The redraw is kept because it is needed*: a build without `end_was_dirty = 1` was
   red in rows P2 and P3 (`logs/var_nodraw.gui.out`: the wire ends stay DRAWN selected
   where no live step was made and no stub taken back); the source was put back, touched
   and rebuilt.
5. *`xctx->movelastsel = xctx->lastsel`* is the document's rule for a selection list made
   anew during a move (WIRING.md, landmine 4). NO row shows it needed: said plainly.
6. *The quiz topic* is a new one (above).
7. *The comment above `stretch_wait_given_up()`* names the new caller (its text says
   which callers there are).

**Rows seen red first** (COMMON.md, point 122: the suite run on the copy's binary BEFORE
`make`; logs `logs/red1.{nogui,gui,logdir}.out`, and `logs/red2.gui.out` for the P rows,
on the base build `/home/analog/g15base/src/xschem`):

- red on all three arms: D1-user, D1-other, D1-nofluid, D2, E1, K2, K3, K4, K5, K6, K7, U1,
  U3, U4, U5, X1, X2;
- red where they run: K8 (display, `--logdir`), L1 and L2 (`--logdir`), P1, P2, P3
  (display; P1 `{0 510 1}`, P2 `{0 640 1}`, P3 `{0 510 1}`: a fresh redraw equals the
  window, and 510 or 640 pixels differ from V1 selected by a click);
- green before and after, the controls: D3-ctrl, D3-shift, D3-stock, D4, D5, E2, K1, U2,
  L3, the fixture's two closing rows, and M1-user, M1-nofluid, M1-stock (a drag that MOVED:
  the saved sheet line for line; their literals were taken from the old binary's run: my
  first guess at them was wrong and showed as three reds beside the 17 on `--nogui`).

**What ran, after the last `make`** (08:08:02; then only papers changed), one suite at a
time through `tests/headless/run_suites.sh`, each behind the guard
(`/home/analog/gbs15/R15/B/runlist.sh`; the launcher's output per suite in
`/home/analog/gbs15/R15/B/logs/gate/after.<arm>.<suite>.out`). Every line PASS, rc 0, no
FAIL line:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_drag_out_and_back_gives_wire_ends_back_2304` | 30 | 34 | 37 |
| `test_stretch_wait_given_up_2285` | 157 | 157 | 162 |
| `test_wire_end_click_selects_its_wire_2237` | 94 | 100 | 115 |
| `test_draw_key_gives_up_a_move_2259` | 124 | 124 | 129 |
| `test_paste_gives_up_a_move_2286` | 24 | 24 | 27 |
| `test_fluid_capture_1817` | PASS | PASS | |
| `test_fluid_editing` | SKIP (no X) | 28 | |
| `test_cadence_drag` (display list only) | | 19 | |
| `test_click_leaves_nothing_1976` | 63 | 63 | 63 |
| `test_rectangle_line_2251` | 9 | 9 | 49 |
| `test_ctrl_press_line_2249` | 5 | 5 | 28 |
| `test_log_pickup_and_clicks_2225` | 5 | 5 | 48 |
| `test_drag_abort_backup_1716` | 75 | 113 | |
| `test_text_after_stretch_key_twice_2262` | 17 | 17 | 20 |
| `test_move_given_up_at_quit_and_way_up_2113` | 203 | 231 | 238 |
| `test_wire_drag_junction_1740` | 50 | 59 | 59 |
| `test_action_pos_2162` | 86 | 97 | 99 |
| fences: `test_issue_stamp` | 102 | | |
| `test_home_isolation` | 123 | | |
| `test_startup_quiz` | 794 | 879 | |
| `test_ase_saved_results_1705` | 85 | 98 | |
| `test_registered_banner_1626` | 10 | | |
| `test_ase_simchoice_1395` | 31 | | |
| `test_no_untitled_litter` | 30 | 31 | |

The gate "before", on the base build: `test_fluid_capture_1817` PASS on both arms,
`test_fluid_editing` SKIP (no X) and 28, `test_stretch_wait_given_up_2285` 157, 157 and
162 on `--logdir` (`logs/gate/before.*`). The same figures after.

My suite's `skip:` lines: `--nogui`: K8 (the key `q` asks no form with no display), P1 to
P3 (pixels), L1 to L3 (the log is off); display: L1 to L3; `--logdir`: none.

**Also measured, by probe, on the base build and on mine** (private display; logs in
`/home/analog/gbs15/R15/B/logs/`):

- `p5b.*`: the gesture through the window's OWN BINDINGS (Tk events on the drawing area,
  not `xschem callback` typed by a script). Base: three selected; `m` and a click after
  it leaves V1 and two wires whole, and the Delete key takes the two wires. Mine: V1
  alone; the move ends as the same move after a plain click; the Delete key takes V1.
- `p6b.*`: **the user's form, as near as the allowed launcher lets**: the workarea's rc
  (`sky130A/cadence_style_rc`, the file `sky130A/run.sh` gives to `--script`) sourced with
  the launcher's two variables set, on a scratch COPY of one of the workarea's benches
  (`cmos_ac_sweep`, 34 devices, 40 wires; the copy is
  `/home/analog/gbs15/R15/B/bench/`), every device in turn pressed at the middle of its
  box through the bindings, dragged out and back. Base: 9 of the 34 end with one or two
  wire ends selected beside the device; `m` after the gesture on V3 leaves two wires
  whole and the Delete key takes them. Mine: 34 of 34 end with the device alone; the move
  after the gesture ends as the move after a click, after the Delete key too; the wires
  are as loaded after all 34 gestures.
- `p3.*`: a move by its KEY put down in place (the Limit): alike on both builds.
- `p4b.*`: a turn or a flip in the middle of the drag (the Limit and F1): alike on both
  builds but for the wire ends.

## Join

For part 2's builder (issue 2326), who builds on top of this in the same copy:

- **The one function I changed is `move_objects()`** (`src/move.c`), and in it only the
  block `if(xctx->drag_elements && xctx->deltax==0 && xctx->deltay == 0) { ... return; }`
  of the END: one statement and its comment, right after `xctx->ui_state &= ~STARTMOVE;`.
  That block stands ABOVE the END's call of `remove_move_orphan_wires()` and returns
  before it. Nothing at the START, in the RUBBER steps, in the END's tail or in the ABORT
  is changed.
- **In `src/select.c` only the comment above `stretch_wait_given_up()` changed** (three
  lines before `dr != 0:`). `select_attached_nets()` is as it was: a note taken there, or
  where the grabbed endpoints are noted, meets nothing of mine. The record my call reads
  is `xctx->stretch_wait_id/_was/_now` (issue 2285): do not free or renumber it between
  the press and the END's early return.
- **Rows of mine that count wires after a drag out and back**: E1 and E2 (a wire drawn
  from V1's upper pin to a free end, `0,-30,60,-30`, a second wire at that pin: the four
  wires are as before the drag, and after the Delete key). They hold today because the
  END's roll-back brings the removed tail back; after part 2 the pass removes no such
  wire and they stay as they are. Every D, K, U and X row also compares the wire list
  after a drag out and back with the list before it (the three wires of the bench).
  K2 to K5 count the wires after a drag that MOVED (five), against the same move after a
  plain click, not against a literal. M1-user, M1-nofluid and M1-stock pin the saved text
  of a drag that moved V1 by 40 20, line for line: if part 2 changes what a move leaves on
  that bench (it should not: no free end there), those literals show it.
- **No row of mine reads the sentence** `auto-removed N redundant wire(s) after move`,
  and none reads the Command window.
- The quiz topic `Wires` has one place left; mine is in a topic of its own.
- `doc/claude/WIRING.md`, landmine 12, says in its last lines that the pass and its
  sentence are not changed by issue 2304: part 2 turns that sentence.

## Gaps I know of

What was not driven in the user's form, door by door (COMMON.md, point 121):

- **The user's start line itself** (`./sky130A/run.sh <bench>`) was not typed: the allowed
  launcher starts xschem with a probe as its `--script`, so the probe sourced the
  workarea's rc with `::cli_opt_script` and `XSCHEM_WORKAREA_SHEET` set as that line sets
  them (`p6`). The user's own `~/.xschem/xschemrc` was not read (the launcher's HOME is a
  throwaway; that file sets none of the settings in question: read, not run).
- **No real pointer**: the suite drives `xschem callback` events; `p5` and `p6` drive Tk
  events through the bindings. No X pointer was moved, and nothing ran on the user's
  screen or on Xwayland.
- **One bench of the user's** (`cmos_ac_sweep`, a copy), not `tb_bandgap` or a larger one.
- **The other keys' drag with `enable_stretch`**, fluid editing off, one level down, the
  undo in memory: by the suite's rows only, not through the bindings.
- **The key `q` after the gesture**: which form opens was read (the device's own, one),
  with the forms stood in for and left unchanged; a form answered OK with a change was
  not driven.
- **Keys in the middle of the drag**: Alt-r, Shift-R, Alt-f, Shift-F and `r` by probe
  (`p4`), once each; no row. Escape, `u` and a drawing key in mid-drag are other items'
  doors and were not driven here.
- **A copy by Shift and a drag out and back**: row D3-shift (the device alone, as before);
  `copy_objects()` was not read further.
- **The session log given again**: L1 to L3, with `--logdir` only; the suite as the full
  regression's display lane starts it was run through `run_suites.sh --logdir`, not
  through `run_regression.tcl` (never run by a builder).
- The full regression was not run. `tests/headless/wireedit/test_wireedit_09_orphan_stub.tcl`
  (in no list; part 2's) was not run.
- `xctx->movelastsel` (choice 5): no row shows the line needed.
- A move by its KEY put down where it was taken marks the sheet changed and makes its
  step (older, issue 2237's Limits; measured again in `p3`): not this card's, not changed.

About my own runs: every start of xschem was through `gated_xschem.sh` or
`run_suites.sh`, on a private display or with none, behind the guard, with
`TMPDIR=/home/analog/t15/b` (empty at the end). No `kill`. No run
timed out. Autosave files in the copy outside the harness's scratch: 0 at the start, 0 at
the end. Newest `/tmp/Xschem.log*`: `/tmp/Xschem.log.5` of 14 December 15:29:00 at the
start and at the end (none written by me). `/tmp/xschem_emergencysave_*`: ten folders
dated 07:48:49 to 07:48:58 of today are not mine (my first xschem start was at 07:50:11,
by this session's own record). One newer folder, `/tmp/xschem_emergencysave_bench_9PvQs4m2pi`
(made 08:21:37, its one step file of 150 bytes written 08:22:28), is a signal's save of a
sheet called `bench`: no run of mine has a sheet of that name (mine: `tb`, `blk`,
`cmos_ac_sweep`) and none of mine was ended by a signal, so I take it for another
session's; it overlaps my probe `p6` in time, which is why it is named here. I removed
nothing in `/tmp`. The probe `p6` left three files of its own
session beside the scratch bench in MY folder
(`/home/analog/gbs15/R15/B/bench/cmos_ac_sweep/schematic/`: one `~.sch`, two
`_unsaved_*.sch`): that is why it ran on a copy.

## Findings

### F1 (low, older, not built): a turn or a flip made in the middle of a drag is dropped when the drag ends where it began

The user's settings; V1 pressed, dragged out two grid steps, Alt-r (or Shift-R, Alt-f,
Shift-F) with the button held: V1 is turned under the pointer (`instance_coord`: at 40 20,
turned). Back to the start and released: V1 is as it was before the press, not turned, no
undo step, the sheet not marked changed. The same on the base build and on mine
(`logs/p4b.{base,new}.gui.out`; with a readout in the middle of the drag,
`logs/p4.*.gui.out`: the same). Cause: the return this issue changed tests the distance
only (`xctx->deltax==0 && xctx->deltay == 0`), WIRING.md's landmine 12 and risk 11.8,
written down before this round. Since this issue the wire ends are given back there too.
Whether the turn should be kept is a choice of behaviour: not built, the issue file's
Open 1, card O1 below.

### F2 (low, the papers): two older sentences of WIRING.md beside my paragraph were out of date

Landmine 12 said the return "skips kissing cleanup" and risk 11.8 that a return to the
origin "leaks kiss stubs + consumed undo slot": both are cured since issue 1976
(`kiss_take_back()`, called by that return). I added one note to each and left the older
words. The line numbers those paragraphs quote (`move.c:6187`) are older than the file is
now; not touched.

## Decisions that are the user's

- **C1 (confirm; built).** After a drag that ends where it began, every wire is selected
  as it was BEFORE THE PRESS: a wire you held by one end (a rectangle around the end with
  `enable_stretch` on) is held by that end again. The other reading of "as every other
  drag's end does": that wire is left selected whole, as the end of a drag that moved
  leaves a wire you had selected. They differ for that one case only; before this issue
  the wire was left whole and the Delete key right after took it (rows U3, U4).
- **O1 (open; not built).** A turn or a flip made in the middle of a drag, when the
  device is then let go where it was pressed: dropped (today, and before), or kept as a
  turn in place with its undo step? Finding F1.

## What the driver must decide

1. C1: confirm the rule built for a wire held by one end, or name the other.
2. F1/O1: whether the dropped turn becomes a card of the page (older; nothing built).
3. Nothing else: the item's part 1 is whole. Part 2 starts from the `## Join` above.
