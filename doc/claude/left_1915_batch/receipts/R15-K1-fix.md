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
