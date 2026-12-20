# R15-K1-fix: a Waveforms window's re-fit that meets a busy schematic window is owed and paid by a hand (issue 2362)

One agent, copy `/home/analog/g15k1` (a linked worktree at `d5f04737f`). Two passes on
20 December 2026; nothing is committed. Records: `/home/analog/gbs15/R15/K1/p1/` (the
first cut) and `/home/analog/gbs15/R15/K1/p2/` (this one: `before/`, `runs/`, `probes/`,
`pass.diff`). Verdict: **built**. The first cut (a re-fit that waited on a timer) did not
hold at its second reading and is taken out.

## The fault

A Waveforms window re-fits by itself after a resize (`wviewer::on_configure`, one call of
`wviewer::configure_apply` at the next idle moment). When that call came while the
schematic window was busy with a question, the editor refused the window's context three
times and the third refusal went to Tk's `Application Error` box: `wviewer: cannot switch
to the viewer window (context busy)`. Measured in the suite's own fixture on the source
before the item: at the end of a replay (the quit's `Ask Save`), and by hand with the
question up and the window resized through the window manager or dragged by a real
pointer. The reader saw the box come again after each `OK`, four times for one drag.

## The first cut, and why it went out

The first cut let the refused call ask again every 100 ms until the editor was free.
The reader found what that does: the timer comes due at the event loop's next turn after
the answer, inside whatever the answer started, and a re-fit leaves the Waveforms window
the editor's current one. In a replay with a question in its middle the lines after the
question landed in another window than on the source before the item.
Measured again here on that cut, four starts of row `R1`'s log (`runs/mid6_timer.rep`,
`mid6_timer2.rep`, `mid6_timer3.rep`, and the suite's own in `runs/t2timer.say`): in two
the current window after a new window's line was the Waveforms window, the wire's line
was refused there, the replay stopped, the later windows and the save never came; in
the other two the timer came due earlier and every line landed right. In all four its
regeneration ran among the log's lines. So the landing is a race, and the regeneration
among the lines is not.

## What is built (`src/wave_viewer.tcl`)

- `wviewer::ctx_free` (kept): would the editor give the window its context now, read
  from the current window's path and its busy count, with no switch.
- `wviewer::configure_apply`: where `wviewer::ctx_free` says no, nothing is done to the
  window, nothing raised or said, `fillwh` kept, and the window noted as owing
  (`refit_owed`). No `after` of any kind. The note is dropped by the re-fit, by a size
  back at the one last filled, and by `wviewer::forget`.
- `wviewer::refit_pay` (new): appended to `<Enter>`, `<Motion>` and `<KeyPress>` of the
  plot's canvas, so it runs after the engine's own handling. It pays only when
  `xschem get current_win_path` is the window's own path, not while a button is held,
  and not when a newer `<Configure>` has its call pending. Otherwise the debt stands.
- The window's next `<Configure>` pays by the road every resize takes.

The re-fit is not given the context back, and a re-fit with nothing busy is as it was.

## At which events the Waveforms window is already the editor's current one

`probes/events.tcl` on the source before the item, a real pointer and real keys, a window
manager on the private display; a script appended to each binding of the plot's canvas
noted the current window after the engine's handling (`runs/ev_before.rep`):

| the hand | events that reached the canvas | the viewer current there |
|---|---|---|
| the pointer moves from the sheet onto the plot | `<Enter>`, `<FocusIn>`, `<Motion>` | yes, from the `<Enter>` on |
| a click there | `<Leave>`, `<Enter>` (no press reached the binding) | yes |
| a bare Control there | `<KeyPress>`, `<KeyRelease>` | yes |
| a script makes the sheet current, the pointer resting on the plot, then moves | `<Motion>` | no, and it stays so |
| then a bare Control | `<KeyPress>`, `<KeyRelease>` | no |
| then a click | `<Leave>`, `<Enter>` | yes |
| the sheet's window busy: the pointer comes, moves, clicks, a key | `<Enter>`, `<Motion>`, `<Leave>`, `<FocusIn>`, `<KeyPress>` | no, at none of them |
| the mark off, the pointer moves on inside the plot | `<Motion>` | no |

So the engine makes the window current at an `<Enter>` with nothing busy (its
`handle_window_switching()`), and the `<Motion>` and `<KeyPress>` after it find it
current. Those three are hooked; each asks again whether the window is current.

## Rows, red first

`tests/headless/test_wave_relayout_waits_2362.tcl`, display arm, by `runs/t2*.say`:

- On the first cut (the files as they stood at this pass's start): `R1`, `A1`, `A2`, `B1`,
  `N1`, `M1`, `M1a`, `D1` red; `F1`, `F2`, `C1`, `P1` green.
- On the source before the item: all red but `F2` and `C1`.
- On the repair's source: 12 green; with a session log 12; with no display 2 (`F1`, `F2`)
  and one `skip:` line for the rest. With the three rows of the last small pass: 15, 15
  and 2.

`R1` is the reader's shape: `xschem clear schematic` on a sheet with an unsaved change,
the Waveforms window resized under `Ask Save`, `No` by a real click
(`tests/headless/real_keys.py`, started detached from a timer inside the box's wait),
then six times a new window and a wire, then a save into the scratch folder. It reads the
current window after each line, each window's sheet and wires, and the file, and asks
that they equal the same log's with the window left at its size. On the source before
the item the two are equal line for line (and equal to this pass's). **What stands for
the reader's click**: the real click alone did not bring the wrong landing in this
fixture (one new window is made before the 100 ms come due); the real click with six
windows after it brought it in two starts of four on the first cut, and in every start
`R1` is red there on its count of regenerations among the log's lines.

`D1` was red once on this pass's own source: the note outlived the window because
`wviewer::forget` did not declare the array; cured, and the row holds it.

## The last small pass: three rows, no change of `src/`

Records `/home/analog/gbs15/R15/K1/p3/`. The closing read held the repair and named a
row that was missing: the suite stayed green on `wviewer::refit_pay` without its test of
the current window.

- `W1`: a debt (a resize refused under the sheet's busy mark), the mark off, the sheet's
  window current; a `<Motion>` given to the plot's canvas asks for the payment: nothing
  regenerated, still owing, the sheet's window still current. Then an `<Enter>` (the
  pointer's coming: the engine makes the Waveforms window current) pays once, and a
  motion more pays nothing.
- `K1`: the same debt; a key (`f`) given to the plot's canvas as the window's first
  event: the engine makes the window current at the key, the payment is made.
- `H1`: the same debt; an `<Enter>` whose state carries button 1: the window current,
  the payment asked for, nothing paid; a `<Motion>` with the button asks for nothing
  (it does not reach the plain `<Motion>` binding); the next `<Motion>` without it pays.

The events are given with `event generate` on the plot's canvas, so they go through the
engine's handling and the appended binding as the X server's do, each in the state its
row is about; the suite's other rows keep the real pointer.

**Red on what.** The second xschem reads a file named by `WRW2362_FIRST` before its
role. Three such files in `p3/probes/`, the tree's file never edited (compared with
`cmp` after the runs): `mut_nocur.tcl` and `mut_nobutton.tcl` are `wviewer::refit_pay`
cut from `src/wave_viewer.tcl` by a script with the three lines of the current-window
test, or the one line of the button test, taken out; `mut_nokey.tcl` takes the payment's
line out of the canvas's `<KeyPress>` binding by a trace on the leave of
`wviewer::open`. On the display arm
(`p3/runs/g3.say`, `n_nocur.say`, `n_nokey.say`, `n_nobutton.say`): the suite as it
stands 15 green; with the first file `W1` alone red (the motion with the sheet's window
current paid: one regeneration, the Waveforms window current); with the second `K1`
alone red (the engine made the window current at the key, nothing was paid); with the
third `H1` alone red (paid at the `<Enter>` that carried the button).

**What the closing read saw of the question's box** (its looks, not mine; the issue's
Limits now say it): when the box goes, the plot can get an `<Enter>`. By hand it paid
there, after the save and the close were done, the Waveforms window current as on the
source before the item. In a replay it was asked while the window was busy or inside
the line that opens a window, paid nothing, and the plot stayed at the old size to the
log's end; no line landed elsewhere than before the item.

## The two roads by real pointer and real keys, in the user's form

A copy of the look's own harness with its paths turned to this item's folder and tree
(`/home/analog/gbs15/R15/K1/p1/reh/`; the probes and logs of this pass are copied to
`p2/probes/k29.tcl`, `k30.tcl` and `p2/runs/k2a.txt`, `k2h.txt`). Start line
`./sky130A/run.sh …/test_nfet_TRAN.sch --norecent` at 1366x768, this pass's source, no
error handler of the probe (the product's own box would show), a watch with no handler
on `wviewer::switch_ctx`.

- **The replay's end** (`k2a.txt`, starts 1 and 2). The session: Tools > `Launch ASE-L`,
  Session > `Load State`, Simulation > `Netlist and Run`, a wire by `w`, File > `Quit
  Xschem`, `No`. In a fresh xschem Tools > `Replay action log...` with its log: no box
  of the product at the replay's end nor five seconds later, 0 refusals, the quit's
  `Ask Save` came, `Cancel` by a real click, the sheet's 17 wires those of the session.
  Then: the window owing, the plot filled for 683x605 in a canvas of 683x628, the
  sheet's window the editor's current one. The Waveforms window brought in front by
  Alt-Tab came up under the resting pointer: fitted (683x628), nothing owed, the
  Waveforms window current; the pointer moved onto the plot: the same.
- **The hands' road** (`k2h.txt`). The same start with the state loaded and a wire, File >
  `Quit Xschem`: `Ask Save` up; the lower right corner of the Waveforms window's frame
  dragged by the real pointer, 685x706 to 645x676: no box of the product, the window
  owing, the plot still filled for 683x628 in a canvas of 643x598, the sheet's window
  current. `Cancel` by a real click; three seconds later the same, nothing paid. The
  Waveforms window brought in front by a real click on its title bar: still owing. The
  pointer moved onto the plot: filled for 643x598, fitted, nothing owed, the Waveforms
  window current. Then File > `Quit Xschem`, `No`.

Nothing was saved in either; the tree's status after each is the one before it. (A first
try of the hands' road, start 3 of `k2a.txt`, missed the frame's grip and resized
nothing; it is not counted.)

## The other suites

All green, `run_suites.sh`, one at a time, on this pass's source (`p2/batch.txt`).
This suite: 2 with no display, 12 with a display, 12 with a display and a session log.

| suite | no display | display |
|---|---|---|
| `test_wave_close_tab_asks_2306` | 9 | 57 |
| `test_ase_campaign_says_why_1947` | 7 | 17 |
| `test_ase_replace_keeps_1765` | 78 | 274 |
| `test_tab_menu_save_names_its_tab_2344` | 0 | 34 |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | 2 | 77, and 77 with a session log |
| `test_key_mark_own_window_2078` | not registered | 36 |

Registered suites that name `configure_apply` or `on_configure`, display arm:
`test_wave_crossdb_trace` 130, `test_wave_grid` 782, `test_wave_hilight` 196,
`test_wave_sigbrowser_0312` 69, `test_wave_sigbrowser_0318` 17,
`test_wave_sigbrowser_i1315` 192, `test_wave_viewer` 538,
`test_wave_zoom_other_scale_2141` 72; `test_wave_sigbrowser` is registered with no
display only, 154 there. `test_startup_quiz` with no display: 841.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The lists
(`check_lists.tcl`): 0 stray entries.

After the last small pass (`p3/batch.txt`, the same way, all green): this suite 2, 15 and
15; `test_wave_viewer` 538; the six suites of the table with the same counts on the same
arms; `test_startup_quiz` 841 with no display and 926 with one; `test_issue_stamp` 102
(no display, its registered arm); the stamp tool and the lists as above.

## Choices of my own, each for a ruling

1. The hooks are `<Enter>`, `<Motion>` and `<KeyPress>` of the plot's canvas; no button
   event (none reached the canvas's binding in the probe) and no `<FocusIn>` (the engine
   does not make a window current by it in the default setting).
2. The payment is skipped while a button is held, so a drag is not regenerated under.
3. `R1` compares against the same log with nothing resized, in a second child, instead
   of names of windows written into the row.
4. `R1`'s log makes six windows where the reader's made one, to give the first cut's
   timer the time the user's form gave it.
5. The suite's second xschem reads a file named by `WRW2362_FIRST`, so that a row can be
   tried on a changed proc with the tree's file untouched.
6. `W1`, `K1` and `H1` give their events with `event generate`, not the real pointer.

## What a designer sees new

No error box. A plot that stays at its old size after a question was answered, until
the pointer comes onto the Waveforms window or the window is resized. No tip of the day.

## Not driven, and limits

- The replay's end and the hands' road in the user's form were each driven once, on
  `test_nfet_TRAN`, on this pass's source only; `tb_bandgap` was not driven.
- The reader's own probes (`K1v/steps/x8.tcl`, `x10.tcl`: tabs on, the door of the Tools
  menu, one new window) were not run against this source; row `R1` is their shape on the
  suite's fixture, with windows and not tabs.
- A key as the first event of the owing window and a button held on the plot are held
  by rows `K1` and `H1` with generated events; by a hand they are in the closing read's
  looks only.
- A Waveforms window with several tabs of its own, two Waveforms windows, a long wait (a
  run or a campaign's point), another window manager, the Windows X server.
- On the first cut the wrong landing came in two starts of four of the six-window log;
  no row is red on the landing alone in every start.
- The pointer resting on the Waveforms plot under the question's box: driven by the
  closing read (see the last small pass above), by no row of the suite.

## The screen: a repair found by the look of the landed tree (20 December, 06:17 to 07:42)

Brief: `/home/analog/gbs15/R15/prompts/K2.md`; the look's record:
`/home/analog/gbs15/R15/cards/try_cards29.CHECK.md` (its Card B), its pictures
`reh/k/shots/b29e_1366_pointer.png` and `b29e_1366_resized.png`. Built in
`/home/analog/g15k2` (a linked copy at `49b51accb`); the code before the issue read and
started in `/home/analog/g15k0` (`d5f04737f`), nothing changed there. Records:
`/home/analog/gbs15/R15/K1/p4/` (`before/`, `runs/`, the runners `role.sh`, `suite.sh`,
`cover.sh`, the probes `probe_cover2.tcl`, `sibling.tcl`, `b29k.tcl`, `pass.diff`). No
commit; no new issue number; the issue's stamp line as it was.

### What the look saw, and the cause

After the question was answered and the pointer came onto the plot, the debt was paid in
the plot's books (the size last filled is the window's, nothing owed) and the screen showed
the plot drawn only in the rectangle the window had before the drag.

A `<Configure>` of the plot's canvas runs two bindings. The engine's own
(`xschem callback`): `callback()` in `src/callback.c` calls `resetwin()` (the window's
size read from the X server; the drawing rectangle, the saved picture and the cairo
surfaces made for it) and `draw()`. Then the viewer's: `wviewer::on_configure` asks for
one call of `wviewer::configure_apply`, which re-fits the plot. The engine carries its
part out in the window that is CURRENT: `handle_window_switching()` visits another
window for an `<Expose>` (and for the size event of a full-screen step), not for a plain
size event. Under the question the sheet's window was the current one, so `resetwin()`
re-read the SHEET's size and the Waveforms window's own context kept its old rectangle
and its old saved picture. That step was not refused: it was made in the wrong window.
`wviewer::refit_pay` made up for the viewer's part alone: `wviewer::configure_apply`,
`wviewer::regenerate`, which lays the plot out for Tk's size of the canvas and draws
through the engine's rectangle of the old size.

Why rows `P1`, `W1` and `K1` passed: they read the size last filled (`fillwh`), the
debt's note, the count of regenerations, and `band`, which is worked out from the
model's box of the lowest strip and the view's origin and zoom. All are the plot's
books; none reads the engine's rectangle or the X server's picture.

### On the code before this issue (`/home/analog/g15k0`)

The same road, the suite's role `screen` given by hand (`role.sh`; the binary and the Tcl
of that tree, the suite's text of this one): the error box under the question (one
background error, three refusals), nothing fitted after `Cancel`, and after the pointer
came no regeneration; the engine drew the window for 700x399 in a canvas of 870x429 and
24702 places of the part the window had gained differed from the whole picture: the
same places as on the landed code. So the undrawn part is OLDER than this issue: before
it the plot was neither re-fitted nor drawn there, as landed it was re-fitted and not
drawn there. A plain resize with the sheet's window current and nothing busy left
34162 places undrawn on both.

| paid by (the canvas after) | `d5f04737f` | as landed | now |
|---|---|---|---|
| the pointer onto the plot (870x429) | no re-fit; engine 700x399; 24702 places | re-fit in the books; engine 700x399; 24702 | engine 870x429; 0 |
| a key in the plot, the pointer on no window (910x459) | no re-fit; engine 870x429; 24783 | re-fit in the books; engine 870x429; 24783 | engine 910x459; 0 |
| a further resize, the sheet's window current (962x491) | re-fit in the books; engine 910x459; 34162 | the same | engine 962x491; 0 |

(`runs/m10_before`, `m10_landed`, `m10_now`; "places": of the part gained, those that
differ on the X server's picture from the same window resized away and back with the
Waveforms window current and nothing busy.)

### The cure (`src/wave_viewer.tcl`, one line and its comment)

In `wviewer::configure_apply`, after `wviewer::ctx_free`'s question and the two calls
that keep the live state and the view, before `wviewer::regenerate`:
`if {[wviewer::switch_ctx $token]} { catch {xschem resetwin 1 1 0 {*}$cur} }` (`cur` is
Tk's size of the canvas, which the proc has read already). The Waveforms window is made
current there as `wviewer::regenerate` makes it a few lines on, and the engine does what
its own size handler does (`resetwin()`, no draw: the regeneration draws); with the size
it already holds it does nothing. Both payments and every plain resize go through this
one call (`wviewer::on_configure` and `wviewer::refit_pay` are its only callers). No
timer; not while the sheet's window is busy; no window made current that was not made
current before. `src/` otherwise untouched; no rebuild is needed (a Tcl file).

The first form of the line let the engine read the size from the X server
(`xschem resetwin 1 1 0 0 0`), and every figure of the tables above was first measured
with it. It was changed at 07:02 to give Tk's size: `_newwin_fit_fullzoom`
(`src/xschem.tcl`) notes that the X server can answer 1x1 for a window just mapped on
some displays, and the call is also reached by a Waveforms window's first `<Configure>`.
Everything was run again on the final line (below).

### Thing 2: a part that comes into view while the question stands

Not the same line, so not cured: a Limit of the issue file, by name, with this
measurement (`cover.sh`, the probe `probe_cover2.tcl`: the suite's text with one role
more, in my folder). The sheet's window is laid over the left of the plot, Ctrl-w by the
real key, and while `Ask Save` stands the sheet's window is taken off the plot again.
Read: 230 columns of the plot on the X server's picture against the plot before.

| | `d5f04737f` | now |
|---|---|---|
| while the question stands (1.5 s and 3 s after the uncovering) | 17114 places not as the plot was | 17114 |
| at `Cancel`, 1.5 s and 4.5 s after it | 17114 | 17114 |
| after the pointer came onto the plot and left | 17034 | 17034 |
| then the key `f` typed in the plot | not driven | 0 |
| then a resize away and back with the Waveforms window current | not driven | 0 |

So the part stays undrawn through the question, the answer and a visit of the pointer,
on both, and is drawn by what draws the plot again (the last two lines are the
comparison's control as well: the plot before is the plot after).

By reading: the `<Expose>` of the plot asks `handle_window_switching()` for a visit,
`switch_window()` (`src/xinit.c`) refuses it while the current window is busy and notes
it (`redraw_owed`, issue 1924); `windows_redraw_owed()` pays the notes when
`window_release()` lets a held window go and returns at once while the current window's
count is up. A question raised by a key is answered inside that key's `callback()`, so
the count is still up there, and the note stays.

### The same fault with no Waveforms window (a finding, not built)

`sibling.tcl`, one start: a second SCHEMATIC window resized (600x353 to 720x413) while
the first window is the current one and nothing is busy. The engine went on drawing it
for 600x353; 85499 of the 85560 places of the part it had gained differed from the same
window resized away and back while it was the current one. The cure of this pass is in
the Waveforms window's own re-fit and does not reach it.

### Rows, red first (`tests/headless/test_wave_relayout_waits_2362.tcl`)

A new role of the second xschem, `screen` (named `look` in this record's runs before
07:23): a real click on the sheet (its unsaved change is a wire laid by its typed
line), the real key Ctrl-w, the Waveforms window's lower right
corner dragged larger by the real pointer while `Ask Save` stands, `Cancel` by a real
click. The picture is the X server's own, read with ImageMagick's `import` from the
plot's window as `test_netlist_holds_window_1924.tcl` reads a window; the part the
window gained is compared place for place with the same window after the pointer came
and it was resized away and back with nothing busy. The pointer is taken off the window
before each picture (the hover outline round the strip is drawn in another colour while
the pointer rests there: 124, 45 and 52 places in the first try).

| row | what | RED on the landed code | now |
|---|---|---|---|
| `S1` | the pointer comes onto the plot | engine not the canvas's size, 30587 places | 0 |
| `S2` | a real key in the plot, the pointer on no window | 26407 places | 0 |
| `S3` | a further resize, the sheet's window current | 35460 places | 0 |
| `S4` | the replay's road (the log of `A1`), the whole canvas after the pointer paid | engine not the canvas's size, 21258 places | 0 |

Red twice: on the copy before the first edit of `src/` (`runs/red_disp.out`, `3 FAILED
(16 passed)`, the three rows there were then), and with the final text of the suite on
the landed text of the proc, read by each second xschem through the suite's own hook
`WRW2362_FIRST` (`runs/red5_disp.out`, `4 FAILED (16 passed)`; the same figures in
`red3_disp.out` and `red4_disp.out`). Green on the final line: no display 3, display 20,
session log 20 (they were 3, 16, 16); `E1` green on each.

Added after the second reading, test only: row `S5`, the road of `S1` with the window
made SMALLER under the question (every debt of `S1` to `S3` makes it larger, and there
the picture is right without the cure). Red with the cure's line taken out in a scratch
worktree at `5629b0924` (`/home/analog/gbs15/R15/K1/p5/runs/red_disp.out`, `5 FAILED (16
passed)`: `S1` to `S4` with their figures above, and `S5` with 0 places wrong and the
engine's size not the canvas's: the role by hand there, `runs/r_mut/out.txt`, the corner
dragged by the real pointer from 962x491 to 812x421, the engine still at 962x491; with
the line 812x421, `runs/r_now/out.txt`); green in the copy on the three arms, 3, 21 and
21 (`runs/verdict.txt` of that folder).

The rows run at the size of the suite's display, 1920x1080 in the harness. A second
size in the suite would need a second server: not built; 1366x768 is driven in the
user's form below.

### In the user's form

The look's own probe of card B (`/home/analog/gbs15/R15/reh/k/sc/b29.tcl`, read; my
copy `b29k.tcl` differs in one line, the library it reads: my copy of the harness) in
my harness of the first pass (`/home/analog/gbs15/R15/K1/p1/reh/run.sh`) on this copy:
the card's line `./sky130A/run.sh
sky130A/xschem_libs/sky130_tests/test_nfet_TRAN/schematic/test_nfet_TRAN.sch --norecent`
typed from the tree's root, the rehearsal home (tabs, the Cadence key file), a private
Xvfb with openbox, the card's steps as written. On the final line (`runs/k2c_1366.txt`,
`k2c_1920.txt`; pictures `K1/p1/reh/shots/k2c_*`; the same on the first form of the
line, `k2b_*`):

| step | 1366x768 | 1920x1080 |
|---|---|---|
| the corner dragged under `Ask Save` | 683x652 to 853x679; boxes of the product 0; the size last filled 683x628; owed 1 | 960x918 to 1130x962; 0; 960x894; owed 1 |
| `Cancel` | boxes 0; still owed; the sheet's window current | the same |
| the pointer onto the plot | filled for 853x655, owed no, the Waveforms window current; ON THE SCREEN the plot fills the window, `0`, `100n`, `200n` under the axis (`k2c_1366_pointer.png`, looked at) | filled for 1130x938; the plot fills the window with its numbers (`k2c_1920_pointer.png`, looked at) |
| the corner 12,2 back in | filled for 841x653 | filled for 1118x936 |

0 probe errors in each; nothing saved; the tree's status after each run is the one
before it. The look's count of 96 places of the band is in the logs; at 1920x1080 its
places are black before and after (they fall between the plot's lines there), so the
picture is what says it.

### The other suites

All on the final line of the source (one start of the suite runner each, a private
display; `runs/verdict.txt` has every start's line):

| what | no display | display | session log |
|---|---|---|---|
| `test_wave_relayout_waits_2362` | 3 | 20 | 20 |
| `test_startup_quiz` | 841 | 926 | 926 |
| `test_home_isolation` | 123 | | |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | 3 | 78 | |
| `test_wave_close_tab_asks_2306` | 9 | 57 | |
| `test_tab_menu_save_names_its_tab_2344` | 0 | 34 | |
| `test_key_mark_own_window_2078` | | 36 | |
| `test_ase_campaign_says_why_1947` | 7 | 17 | |
| `test_ase_replace_keeps_1765` | 78 | 274 | |
| `test_wave_viewer` | | 538 | |
| the others that name `wviewer::configure_apply`: `test_wave_grid`, `test_wave_hilight`, `test_wave_sigbrowser`, `test_wave_sigbrowser_0318`, `test_wave_sigbrowser_i1315`, `test_wave_zoom_other_scale_2141`, `test_wave_crossdb_trace` | 525, 139, 154, 5, 89, 10, (display only) | 782, 196, 373, 17, 192, 72, 130 | |

Every suite that names `wviewer::open` (`test_wave_markers` apart) with the four of the
list above that do not, on the display arm: 104 suites in four starts (`y_disp_00`,
`y_disp_01`, `l_disp_02`, `l_disp_03`), all PASS, none timed out. The same lists were
green on the first form of the line (`o_nogui`, `o_disp_00`, `l_disp_01`).

`tclsh tests/headless/issue_stamp.tcl`: ok (0 problems). `check_lists.tcl` on this copy:
no double entry, `test_no_untitled_litter` last in both lists, no stray entry. The guard
never held a start.

### Choices of my own, each for a ruling

1. The line is in `wviewer::configure_apply` and not in `wviewer::refit_pay`: the plain
   resize with another window current had the same undrawn part, and one line holds all
   three roads.
2. The window is made current by `wviewer::switch_ctx` before the engine is asked, a few
   lines before `wviewer::regenerate` would make it current; nothing goes back, as before.
3. The engine itself is not changed (a size event of a window that is not current still
   visits no window): the second-window finding above is left for a ruling.
4. The rows compare with the same window resized away and back, not with a kept picture.
5. `S1` to `S3` lay the sheet's wire by its typed line: the real key `w` with two clicks
   made no wire in the second xschem (three tries), and I did not look further.
6. The screen's helpers moved to the part every role shares, so that `S4` reads the
   replay's road with them.
7. Three lessons added to `doc/claude/TEST_LESSONS.md` under this issue's heading (the
   books are not the screen; how a row reads a window's picture; the engine carries out
   a size event in the current window): the brief did not ask for them.

### What a designer sees new

After a question was answered, the pointer onto the plot (or a key in it, or a resize)
shows the plot laid out for the window's size, whole. A Waveforms window resized while
the pointer is on the sheet is drawn whole too, which it was not before this issue
either. No tip of the day: nothing can be done that could not be done before.

## Cards

- Issue 2362: a Waveforms window resized under `Ask Save`; after `Cancel` the pointer
  onto the plot shows the whole plot for the new size, with the numbers under the axis
  (the look's card B, its step 9, now as the card says).

### Not driven, and limits

- In the user's form only the look's card B was driven, once at each size, on
  `test_nfet_TRAN`: the payment by a key, the further resize with the sheet's window
  current and the replay's road are held by the suite's rows on its fixture alone;
  `tb_bandgap` was not driven.
- A window made SMALLER under the question is read by no row on the screen (`B1` shrinks
  it and reads the books).
- Thing 2 (the part that comes into view under the question) and the second schematic
  window are measured and left as they are.
- A Waveforms window with several tabs of its own, two Waveforms windows, another window
  manager, the Windows X server, Xwayland: not driven. The reason for giving Tk's size is
  read from `_newwin_fit_fullzoom`'s note, not measured here (an Xvfb answers at once).
- `test_wave_markers` names the changed proc and is in no list of the regression; it was
  not run (it stands to its timeout under the runner, issue 1488). The whole regression
  was not run.
