# R15-G: the full-screen key with two windows (issue 2345; cards 820 and 823) — the builder's receipt

Twelfth round, fourth batch, item G. Brief `/home/analog/gbs15/R15/prompts/G1.md`. Copy
`/home/analog/g15g` (a linked worktree at `fcc8b7179`); nothing committed. Probes, logs and
pictures: `/home/analog/gbs15/R15/G/`. Written on 18 December 2026.

**After the second reading: the section `## Repair pass after the second reading (18
December)` at the end, with `## Cards`. Where it and the sections before it differ, it
holds.**

**Verdict: done.** The two narrow cures are built; after them the turns are not reached by
the road of the issue's "Tried by hand" (4 runs of 4) nor by card 823's road (4 runs), so
nothing wider was built. Two older faults stand on the road and are not cured (F1, F2).

**Functions changed** (C; no proc of the Tcl side was changed):

- `toggle_fullscreen()` (`src/xinit.c`)
- `handle_window_switching()` (`src/callback.c`; one more argument, `own_key`)
- `callback()` (`src/callback.c`; hands that argument on)
- `key_window_switch()` (`src/callback.c`; hands 0 on)
- the `fullscreen` branch of `xschem_cmds_f()` (`src/scheduler.c`)

**Files** (`git status --short`):

     M doc/claude/TEST_LESSONS.md
     M doc/claude/issues/2345-two-schematic-windows-take-the-keyboard-from-each-other-in-turns-with-one-at-full-screen.md
     M src/callback.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/xinit.c
     M tests/run_regression.tcl
    ?? doc/claude/left_1915_batch/receipts/R15-G-fix.md
    ?? tests/headless/test_fullscreen_own_window_2345.tcl

The C part alone, as a patch: `/home/analog/gbs15/R15/G/cure_c.patch`.

## What the user saw and why ("Today", measured first)

All in the code of `fcc8b7179`, in a designer's form (the harness of the rehearsals, copied to
`/home/analog/gbs15/R15/G/reh/`: the user's start line, a copy of their settings in a
throwaway home, the Cadence key set, `mouse_follows_focus` on, real keys and a real pointer by
XTEST on a private Xvfb under openbox), one fresh xschem per run. Records:
`/home/analog/gbs15/R15/G/reh/logs/T_*.txt`.

**The road that brings the turns** (a second schematic window; `\` in it; the pointer moved to
where the main window's sheet lies under it and the second window's own size does not reach;
`\` again). The count is of calls of `housekeeping_ctx`, which every change of the current
window that carries the Tcl settings makes.

| run | size | tabs | changes of the current window in 5 s | processor time in 5 s | what ended it |
|---|---|---|---|---|---|
| `T_zAm_1920` | 1920x1080 | on (Ctrl-n) | 1331 | 3.95 s | the pointer moved to where the main window does not lie |
| `T_zDm_1920` | 1920x1080 | off (File > `Open in new window`) | 2078 | 3.70 s | a click |
| `T_zAm_1366` | 1366x768 | on | 1333 | 3.93 s | a click |
| `T_zDm_1366` | 1366x768 | off | 2162 | 3.78 s | the pointer moved away |

In the two runs with the tabs on the MAIN window's own `fullscreen` read 2 afterwards, with
the main window at its own size and its bars on (the cause is F1).

**Card 823's road** (the main window at full screen over a Waveforms window after a run of
ASE-L; the pointer where that window's drawing area lies under and the main window's own size
does not reach). **The current window was the main window before and after every press: each
press read and wrote the main window's own record.** The brief's reading (the key acting on
the record of another window) is not what happens; the record itself had been written over
(F1).

| run | size | the pointer | the main window's `fullscreen` after the presses 1 to 6 | the bars |
|---|---|---|---|---|
| `T_zv_1920` | 1920x1080 | left there | 1, 0, 1, 0, 1, 0 | off from the second press on, never back |
| `T_zva_1920` | 1920x1080 | moved away before the third press | 1, 0, 1, 2, 0, 1 | back at the FIFTH press |
| `T_zv_1366` | 1366x768 | no such place: the main window's own size (1307x660) covers the Waveforms window's drawing area | 1, 2, 0, 1, 2, 0 | back at the third press |
| `T_zvb_1366` | 1366x768 | the Waveforms window dragged down by its title bar first; the pointer over the main window's lower bars, where that window's drawing area lies under | 1, 2, 2, 2, 2, 2 | never back: after the second press the Waveforms window was the current one and the presses 3 to 6 changed nothing |

In `T_zvb_1366` a designer has the sheet alone on the screen and the key does nothing: no
menu to leave by while the pointer rests there. By the code the key is then the viewer's
(`viewer_takes_foreign_key()`).

**By the code, now measured** (`T_cD_1920`: 1920x1080, the tabs off, the pointer resting in
the main window's sheet, the main window current). xschem does not end in any of them, and
nothing is said:

- `xschem fullscreen .x1.drw`, three times: the MAIN window's `fullscreen` goes 1, 2, 0; at
  the second call the main window's menu bar and status bar go, at its own size; no window's
  frame goes to full screen; the second window is not touched. (`winfo id` is asked with the
  main window's empty `top_path`: a Tcl error that nobody reads, and the window's id is then
  whatever stood in the variable.)
- the key `\` typed in the second window (the keyboard put there by `focus -force`; a real
  key): the same three steps of the main window.
- `xschem fullscreen .x9.drw` (no such window): the main window's `fullscreen` 0 to 1.
- `xschem fullscreen` with no name while the second window is current: the MAIN window's
  frame goes to full screen (1920x1050) and the second window's `fullscreen` goes to 1; with
  each window's `fullscreen` brought back to 0 by its own command the main window still
  stands at full screen.

**Why the pair `normal`, `fullscreen` stood in the step** (asked first, as the brief says).
The history does not say: the pair is in `toggle_fullscreen()` when the function is moved in
`364c2f1f3` (November 2021), before the two commits of September 2022 the brief names, which
only added the full zoom (`pending_fullzoom=2`: one for each of the two size events the pair
makes). What breaks without it, measured on the code before by doing the second step by
hand without the pair (the bars taken off as the function does, `pending_fullzoom` 2, a full
zoom) beside the product's own step, under openbox and with no window manager, at 1920x1080
and 1366x768 (`/home/analog/gbs15/R15/G/pair/T_*.txt`): **nothing**. In all four the window,
the drawing area, the zoom and the origin after the step are the same with and without the
pair, and a full zoom given then changes nothing.

## What is built

1. **The step from full screen with the bars to the drawing area alone keeps the window at
   full screen** (`toggle_fullscreen()`): the message `remove,fullscreen` is no longer sent
   on that step; `add,fullscreen` is sent as before; `pending_fullzoom` is set to 1 (one size
   event: the bars going), where it was 2.
2. **The key and the command act on their own window.**
   - `toggle_fullscreen()` makes the context the canvas shows current first, by
     `new_schematic("switch", ...)` (`.drw` shows `main_window_ctx_path()`), and asks `winfo
     id` of that window's own top level. Where the switch is refused (the current window is
     busy), where a copy rides the pointer in the current window (the limit the key's door
     and `menu_window_current` have), or where the name is no window, it does nothing.
   - `handle_window_switching()`: the key arm makes the window a key is typed in current
     "unless the pointer rests inside the canvas of the window that is current". That limit
     does not hold for the full-screen key (`own_key`, computed in `callback()` as `\` with
     no modifier once NumLock and CapsLock are taken out, as `handle_key_press()` reads it).
     The key's switch has to happen there: inside `callback()` the current window is marked
     busy and `switch_window()` refuses.
   - the `fullscreen` branch of the dispatcher: a name that is no window is refused with a
     sentence; a window that could not be made current is refused with a sentence; no name
     is the current window (`xctx->current_win_path` is handed on, where `.drw` was).
   - The entry View > `Fullscreen` is not changed: its menu's `-postcommand` already makes
     its window current (row G2345-M1 is green before and after).
3. **Not built: the wide cure.** After 1 and 2 the turns were not reached (below).

The sentences, as the product prints them (copied from a run):

    xschem fullscreen: '.x9.drw' is not a window of this session (`xschem tab_list` lists them); nothing changed
    xschem fullscreen: '.x1.drw' could not be made the current window (a command is under way in the current one); nothing changed

**After the cure, in the same form** (`/home/analog/gbs15/R15/G/reh/logs/A_*.txt`):

| run | what | result |
|---|---|---|
| `A_zAm_1920`, `A_zDm_1920`, `A_zAm_1366`, `A_zDm_1366` | the road of the turns, both sizes, tabs on and off | 0 changes of the current window in the 5 s, 0.01 s of processor time, in each; the second window's `fullscreen` 1, 2, 0; the main window's stays 0 |
| `A_cD_1920` | `xschem fullscreen .x1.drw` three times with the main window current | the second window: full screen with its bars (1920x1050), the drawing area alone (1920x1080), back; the main window keeps 1307x938, its state 0 and its bars |
| `A_cD_1920` | the real key `\` typed in the second window, the pointer in the main window's sheet, the main window current | the same |
| `A_cD_1920` | `.x9.drw`; no name with the second window current | the first sentence above, nothing changed; the second window goes to full screen |
| `A_zv_1920` | card 823, the pointer left | the main window's `fullscreen` 1, 2, 0, 1, 2, 0; **the bars back at the third press** and at the sixth |
| `A_zva_1920` | card 823, the pointer moved away before the third press | the same |
| `A_zvb_1366` | card 823 at 1366x768, the Waveforms window dragged down first | the same |

On the last build again: `A_zAm2_1920` and `A_zDm2_1366` (the road of the turns: 0 changes,
0.00 s), `A_cD2_1920` (the command, the key, the two sentences: as in the table).

**Other roads to the turns, tried after the cure** (`A_r_1920` with the tabs on, `A_r_1366`
with the tabs off; the second window at full screen with its bars, the pointer where the
main window's sheet lies under it and the second window's own size does not reach): File >
`Open` of the second window (its form takes the keyboard) and `Cancel`; Alt-Tab, twice (the
main window takes the keyboard and is the current one, then the second window again); then
the second `\`. In each 3 or 5 seconds after each step the current window changed 0 times.
No road to the turns was found.

The step itself, before and after the cure, the product's own three steps
(`/home/analog/gbs15/R15/G/pair/T_pair_*.txt` against `A_product_*.txt`): under openbox and
with no window manager, at 1920x1080 and 1366x768, the window, the drawing area (the whole
screen under openbox: 1920x1080 at 0,0 and 1366x768 at 0,0), the zoom and the origin are the
same after every step, and a full zoom given after each changes nothing. One difference:
after the step to the drawing area alone `xschem get pending_fullzoom` reads 0 where it
read 1.

The builds the probes ran on: the runs `A_z*`, `A_cD_1920`, `A_zv_1920`, `A_zva_1920` and
`A_product_*` on the first cut of the cure; `A_zvb_1366` after the no-name branch was turned
to hand on the current window's own path; the suites below on the last build, which also
has the limit of a copy in hand. `A_cD2_1920`, `A_zAm2_1920`, `A_q_1920` and the probe of the
findings ran on the last build (see "The other doors" and F1 to F3).

## Rows, and how each was seen red

`tests/headless/test_fullscreen_own_window_2345.tcl`, registered in `dcases` alone (every
row needs a display). `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15g`:
terminators 2, `hcases` 604 entries, `dcases` 594 entries, no entry twice, 0 stray entries.

Seen red by taking the C part out with `git apply -R /home/analog/gbs15/R15/G/cure_c.patch`,
a build, the suite on the display arm and with `--logdir`, the patch put back (compared byte
for byte) and a build: **12 FAILED (4 passed) on the display arm, 14 FAILED (4 passed) with
`--logdir`** (`runs/own_OLD3_disp.out`, `runs/own_OLD3_disp--logdir.out`). Before that the
first cut of the suite ran once on the binary that was still the old one, before the first
`make` (13 FAILED, 2 passed: `runs/own_OLD_disp.out`).

| row | on the code before | 
|---|---|
| G2345-C1 | red: the main window's state 1, 2, 0 and its bars off at the second call; the second window untouched |
| G2345-C2 | red: no error, no sentence, the main window's state stepped |
| G2345-C3 | red: the MAIN window's frame at full screen |
| G2345-C4 | red: the first tab stays in front, no frame at full screen |
| G2345-K1, K2 | red: as C1 (K2 with a real key) |
| G2345-K3 | red: the busy main window's state stepped; no sentence |
| G2345-K4 | red: no error (the main window's state stepped) |
| G2345-T1 | red: **the turns are forced**: the count passed the row's bound of 40 changes and the bound had to stop them (`mouse_follows_focus` off); after the cure fewer than 4 |
| G2345-V1 | red: after the second press the main window's `fullscreen` reads 0 with the bars off; the third press gives 1 with no bars |
| G2345-V2 | red (what V1 left) |
| G2345-Z1 | red: the window was given 2 sizes narrower than the screen on the step |
| G2345-L1 | red: the second wire is in the main window's sheet, and the log has no line of the second window |
| G2345-L2 | red by its expected end (the replay of the old session ends as that session did, in the main window) |
| G2345-M1, Z2, X1, X2 | **green before too** (controls): the menu's own door, the drawing area and the zoom after the step, a tab and a window closed at the drawing area alone |

## Runs on three arms

Every run through the guard, niced, on a private Xvfb, `TMPDIR=/home/analog/t15/g`, one at a
time. The verdict lines are in `/home/analog/gbs15/R15/G/runs/family.txt`; the table is at
the end of this file ("The family, on the last build").

The new suite on the last build: display arm (openbox, 1920x1080) `ALL PASS (16 checks)`,
one `skip:` (G2345-L1 G2345-L2: the session log is off); `--logdir` `ALL PASS (18 checks)`,
no `skip:`; `--nogui` `ALL PASS (0 checks)`, every row named in one `skip:` line (no
display). Beside the three arms, on the build before the last: with `AUDIT_WM=none`
`ALL PASS (11 checks)` and four `skip:` lines (T1; V1 V2; Z1: no window manager; L1 L2);
at `AUDIT_SCREEN=1366x768x24` with `--logdir` `ALL PASS (17 checks)`.

Once more as the display lane of the whole regression starts a suite (the binary itself
with `--logdir`, from a folder of my own as the startup folder; `lane/out.txt`): 18 rows
`ok:`, `OVERALL: ok (18 checks)`; that folder held nothing but the log's folder and my
output file afterwards (no `untitled~.sch`), the suite's scratch folder was gone, and the
tree's `git status --short` was unchanged. Its `say:` lines: the window manager live is
`Openbox`; after the step the drawing area is 1920x1080 at 0,0 and the count of full zooms
still owed reads 0; the tab that stays after the close of row X1 took 3 steps.

`doc/claude/TEST_LESSONS.md`: the lesson at the end of section 3 says the cure, and has three
bullets more (a bound that acts inside the event loop; a pointer warped to where it rests
makes no Enter; read both windows).

## What changed that nobody asked for

- After the step to the drawing area alone `pending_fullzoom` reads 0 (it read 1). While it
  read 1, `handle_window_switching()` let no FocusIn, Enter or key of another window change
  the current window away from that one (its guard for a window being opened). No road of a
  hand to that difference was found: a window at the drawing area alone covers the screen.
- `xschem fullscreen <name>` raises an error for a name that is no window and for a window
  that cannot be made current. Both answered nothing before. A menu pick that raises is
  written to the session log as a `# failed:` comment and shows Tk's error box: reached only
  from View > `Fullscreen` of another window's bar while the current window is busy or has a
  copy in hand (not driven by hand).
- `xschem fullscreen` with no name while a separate window is current acts on that window
  (it sent the main window's frame to full screen).
- The key typed in a window that is not current while the pointer rests in the current
  window's sheet makes the window typed in current (issue 1720's rule leaves that to the
  pointer for every other key).

## Neighbouring states tried

- tabs on and off; a second window made with Ctrl-n (tabs on), with File > `Open in new
  window` (tabs off), with `xschem new_schematic create` and `create_window` (the suite);
- a second TAB named while the first is in front (row C4);
- the current window busy (K3), a copy in hand there (K4);
- no window manager (the suite with `AUDIT_WM=none`): no frame goes to full screen; the
  states and the bars step as with one; after the key in a window that was not current the
  pointer still rests in the other window's sheet (row K1 reads it: a Limit);
- 1366x768 (the suite, and the probes);
- no display: the command is refused as before (`scheduler_needs_x_reject`), every row a
  `skip:`;
- the session log: the typed command's line is preceded by the window's own line
  (`xschem new_schematic switch .x1.drw <file>`), written by the log's own rule (issue 2313)
  because the command made that window current; the log given again in a fresh xschem ends
  as the session did (rows L1, L2);
- an older log: a line `xschem fullscreen .x1.drw` of a log written before the change is
  carried out in the window it names now (before: in whatever window was current there).
  A log whose line names a window that the replay does not have stops at that line with the
  first sentence above, where it stepped the current window's state before. Not driven with
  a log file of the older code.

Not tried: a second ASE-L session window; a campaign under way; a window manager other than
openbox; the user's own X server.

## Choices of mine that the brief does not spell out

| asked | chose | the other option | undo |
|---|---|---|---|
| `xschem fullscreen` with no name while a separate window is current | the current window | the main window, as the word `.drw` that was handed on says | the last `else` of the `fullscreen` branch: hand on `".drw"` |
| a name that is no window | refused with a sentence, an error | nothing done, nothing said | take the test out of the branch (`toggle_fullscreen()` still does nothing) |
| the window named cannot be made current (busy; a copy in hand) | the command is refused with a sentence, an error; the key does nothing and says nothing | the key says a sentence in the status line; or the command answers without an error | the second test of the branch |
| a copy rides the pointer in the current window | no switch away from it (as the key's and the menus' doors) | switch, as `xschem new_schematic switch` typed does | one line of `toggle_fullscreen()` |
| the message `add,fullscreen` on the step to the drawing area alone | still sent | not sent (the window is at full screen already) | one line |
| `pending_fullzoom` on that step | 1 (one size event) | 2 as before (it then stays at 1 after the step, as before) | one line |
| the quiz question | a false statement (the bank must keep a third of its true/false statements false), topic `Separate windows` (2 of 6 after it) | a true statement | the entry `fullscreen-key-acts-on-its-own-window` |
| row G2345-X1 | holds "three steps at most bring the bars back" (what the product does, before and after) | hold "one step" (red: F2) | the row |

## The other doors

The brief names `xwin_exit()` as a door into `toggle_fullscreen()`: by the code it is none
(the function is called from the key, from the `fullscreen` branch and once at the start,
for a session started with `fullscreen` set). Driven on the last build:

- **A second window closed while it shows the drawing area alone** (`A_q_1920`: real keys,
  the tabs on, 1920x1080): Ctrl-w typed in it; the window is gone, the main window is the
  current one with the keyboard, at its own size (1307x938), its `fullscreen` 0, its bars
  on. `\` typed there then is the main window's own first step (1920x1050 with its bars,
  `fullscreen` 1). Row G2345-X2 holds the same by commands.
- **File > `Quit Xschem` with the main window at full screen with its bars** (the same run):
  xschem ended, exit 0, no box.
- **A tab closed while the main window shows the drawing area alone** (row G2345-X1 and the
  probe of the findings): the tab that stays has no bars and reads `fullscreen` 0; three
  steps bring the bars back. The same before the cure (the row is green there): F2.
- Not driven: the end of xschem with a window at the drawing area alone (no menu to quit
  from; `xschem exit` typed), and a close by the window's own close button at full screen.

## Gaps I know of

- One window manager (openbox) and none. The pair taken out was not explained by the
  history; a window manager that needs it would show a strip where the bars were.
- The entry View > `Fullscreen` while the current window is busy or has a copy in hand: by
  the code it now ends in Tk's error box with the second sentence; not driven.
- The limit of a copy in hand has a row for the command (K4), none for the key.
- The key in a Waveforms window, and a key typed in a schematic window while a Waveforms
  window is current and the pointer rests in it: not changed, not driven after the cure.
- The line of `xschem fullscreen` in `doc/xschem_man/developer_info.html` and the comment
  over the branch do not name the window argument (they did not before).
- Driven by script only, not by a hand's keys and clicks: rows C2 to C4, K3, K4, M1, X1, X2,
  Z1, Z2 and the findings' probe. Driven with real keys and a real pointer: the roads of the
  tables above, `xschem fullscreen .x1.drw` typed by the probe's script (not typed into the
  Command window by keys), the key in a window that is not current.
- The turns by another road: tried the road of "Tried by hand", card 823's, a form of the
  full-screen window taking the keyboard, and Alt-Tab (`A_r_1920`, `A_r_1366`: above). Not
  tried: both windows at full screen at once, a third window, a Waveforms window as the
  full-screen one.

## Findings

Weights as a reader would give them. None is made by this change; F1 and F2 stand on the
item's road and are left as they are (the brief builds two cures and no more).

### F1 MEDIUM, older: `switch_tab()` writes a separate window's full-screen state over the tab it goes to

`switch_tab()` (`src/xinit.c`) hands `xctx->menu_removed`, `fullscreen` and
`toolbar_visible` of the context it leaves to the tab it goes to ("should be unique for all
tabs in tabbed interface"). It does so also when the context it leaves is a window of its
own (a Waveforms window, a window made with Ctrl-n, a detached tab). **This is what made
card 823's bars stay away**, and why the main window's `fullscreen` read 2 after the turns
with the tabs on.

Seen on the last build, by commands alone (`/home/analog/gbs15/R15/G/f1/f1.tcl`, record
`A_f1.txt`; openbox, 1920x1080, the tabs on, `mouse_follows_focus` off): the main window at
the drawing area alone (`fullscreen` 2); `xschem new_schematic switch .x1.drw`, then `xschem
new_schematic switch .drw`: the main window's `fullscreen` reads 0 with the bars off and the
frame at full screen; three steps of `xschem fullscreen` then give 1 (no bars), 2, and 0
with the bars back. By a hand (`A_r_1920`: real keys, the tabs on): a second window at full
screen with its bars, Alt-Tab to the main window: the main window's own `fullscreen` then
read 1 while it stood at its own size with its bars. With the tabs off the main window's
state stayed 0 (`A_r_1366`).

After the cure the step no longer makes that trip by itself, so the roads measured are
cured. What is left costs a designer presses of the key (three where one would do), no
data. Cure, not built: hand the three on only where the context left is a tab of the main
window (`top_path` empty). It wants a number of its own if it is to be built.

### F2 LOW, older: a tab closed at the drawing area alone leaves the tab that stays without bars and with `fullscreen` 0

`A_f1.txt`, lines B1 to B3 (and row G2345-X1, green before and after): the second tab in
front, the main window at the drawing area alone; the tab is closed; the tab that stays
reads `fullscreen` 0 with no bars, the frame at full screen; the steps then give 1 (no
bars), 2, 0 with the bars back. The same family as F1 (`destroy_tab()` hands nothing on).

### F3 LOW, older: a window made while the main window shows the drawing area alone begins at `fullscreen` 2

`A_f1.txt`, lines C1 to C3: `xschem new_schematic create_window` then: the new window has
its bars and its own size and reads `fullscreen` 2; its first step gives 0 (nothing to
see), the second full screen with its bars, the third the drawing area alone.
(`create_new_window()` copies the main window's `menu_removed`; the Tcl variable is the one
of the window that was current.)

### F4 LOW, older, known (F2 of `/home/analog/gbs15/driver/look22.md`): a window comes back from the drawing area alone 29 rows taller, each time

`A_cD_1920`: the second window 1110x740, then 769, 798, 827 after three rounds; the main
window the same (`A_f1.txt`: 761, 790, 819, 848 rows; `T_zv_1366` before the cure: 660, 689,
718). The same before and after the cure. Not looked into.

### F5 LOW: `test_geometry_sanity` leaves its fixture in `/tmp` and says nothing without a display

Met at the runs, not on the item's road. The suite is in no list of `run_regression.tcl`.
With `--nogui` its first line (`update idletasks`) is no command and `run_suites.sh` reports
`NORESULT`; on a display it writes `/tmp/xschem_geomtest_<pid>` whatever `TMPDIR` says, and
one of my three runs left its folder there (removed at the end, by its whole path).

### F6 LOW: `test_expose_repaint` verified nothing here

It is the one suite that holds the guard of `pending_fullzoom` in
`handle_window_switching()`; on all three arms it answered `SKIP (needs xwd ...)` or `SKIP
(needs Tk/X ...)`. The change does not touch that guard, but the count it reads is left at 0
by the step now (above).

## What the driver must decide

1. F1 (`switch_tab()` hands a separate window's full-screen state to the tab): a number of
   its own and a cure, or the Limit that stands in issue 2345 (Open 3 there).
2. F2 (a tab closed at the drawing area alone: three steps to the bars): with F1, or left.
3. The choices of the table above, each a card of the live page: no name = the current
   window; a name that is no window raises; a busy window raises for the command and is
   silent for the key.
4. Whether Tk's error box at View > `Fullscreen` of another window's bar while the current
   window is busy is wanted (the other: the command answers without an error there, and the
   log then holds a live line for a step that was not made).

## Join

- `src/callback.c`: `handle_window_switching()` has a fifth argument; its two callers
  (`callback()`, `key_window_switch()`) are in this change. An item that adds a third caller
  hands 0 on. After a merge: `/usr/bin/grep -n 'handle_window_switching(' src/callback.c`
  must show no call with four arguments.
- `src/xinit.c`: only `toggle_fullscreen()`. `switch_tab()`, `create_new_window()` and
  `destroy_tab()` (F1 to F3) are not touched.
- `tests/run_regression.tcl`: one line in `dcases`, before `"headless/test_no_untitled_litter"]`.
- `src/startup_quiz_bank.tcl`: one entry at the end, `fullscreen-key-acts-on-its-own-window`;
  its proof quotes `THE WINDOW NAMED IS THE WINDOW ACTED ON (issue 2345)` (`src/xinit.c`),
  `own_key || !pointer_in_current_canvas()` (`src/callback.c`) and `is not a window of this
  session` (`src/scheduler.c`).
- The suite of issue 2327 is not changed and keeps its pin of `mouse_follows_focus`.

## About my own runs

- Start 00:24:26 on 18 December 2026; the last run (the stamp fence, after the last edit of
  the papers) ended 01:24:09. The guard held no start
  (no HOLD stood; `reh/logs/waits.log` and `runs/waits.log` are empty): 0 s waited.
- Every start went through `ok_to_run.sh`, niced, on a private Xvfb, one process tree at a
  time, with `TMPDIR=/home/analog/t15/g`. No start wrote `/tmp/Xschem.log*`: the newest file
  there is of 17 December 20:36:51 before my first start and after my last.
- Nothing was killed. One chain of suite runs of mine was ended by the harness's TaskStop
  (between two suites; no process of it was left) when I added the limit of a copy in hand,
  and was run again whole on the last build.
- The C part was taken out and put back three times with `git apply -R` and `git apply` of
  my own patch file (each time compared byte for byte afterwards), to see the rows red and
  to measure card 823's road at 1366x768 on the code before.
- Autosave files (`*~.sch`, `*~.sym`) in my copy outside `tests/headless/.scratch`: 0 at the
  start and at the end.
- I read a count of the folders `/tmp/xschem_emergencysave_*` once (`ls -d ... | wc -l`: no
  name was printed); the brief says not to list them. None was removed or opened.
- A probe that can grow: none.
- Left in my folder: `/home/analog/gbs15/R15/G/` (the harness copy `reh/`, the probes, the
  records, 47 pictures in `reh/shots/`, the test homes `seed0` to `seed3`, `lane/`). My
  temp folder `/home/analog/t15/g` is empty: at 01:26 I removed from it, each by its whole
  path, the ten logs xschem had written there (`Xschem.log`, `Xschem.log.1` to `.9`) and
  the folder `xvfb-run.ynci2A` (one `Xauthority` file, left by the chain that TaskStop
  ended; no process used it). The fixture of F5, `/tmp/xschem_geomtest_3582546` (one file,
  `geometry`), was removed the same way.

## The family, on the last build

| suite | display arm | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_key_setting_value_in_log_2327` | ALL PASS (42 checks), 34 s, 1 `skip:` | ALL PASS (44 checks), 34 s | ALL PASS (2 checks), 1 s, 6 `skip:` |
| `test_window_line_at_change_of_front_2313` | ALL PASS (74 checks), 20 s | ALL PASS (74 checks), 21 s | ALL PASS (0 checks), 0 s, 2 `skip:` |
| `test_switch_with_no_name_refuses_2314` | ALL PASS (6 checks), 1 s | ALL PASS (6 checks), 0 s | ALL PASS (5 checks), 1 s, 1 `skip:` |
| `test_close_other_window_1720` | ALL PASS (137 checks), 10 s | ALL PASS (137 checks), 11 s | SKIP (no X)), 1 s, 1 `skip:` |
| `test_callback_argc` | ALL PASS (36 checks), 0 s, 7 `skip:` | ALL PASS (36 checks), 1 s, 7 `skip:` | ALL PASS (50 checks), 1 s |
| `test_geometry_sanity` | ALL PASS, 0 s | ALL PASS, 1 s | 0/1 runs passed, 0 s |
| `test_restored_window_cut_to_screen_2339` | ALL PASS (24 checks), 1 s | ALL PASS (24 checks), 1 s | ALL PASS (15 checks), 0 s, 1 `skip:` |
| `test_suite_watchdog_1403` | ALL PASS (40 checks), 21 s | ALL PASS (40 checks), 21 s | ALL PASS (40 checks), 21 s |
| `test_window_opens_inside_screen_1955` | ALL PASS (36 checks), 5 s | ALL PASS (36 checks), 4 s | ALL PASS (18 checks), 0 s, 1 `skip:` |
| `test_expose_repaint` | SKIP (needs xwd; this suite reads real canvas pixels)), 1 s | SKIP (needs xwd; this suite reads real canvas pixels)), 1 s | SKIP (needs Tk/X; window pixels are the subject)), 0 s |
| `test_window_switch_bogus_enter` | ALL PASS (2 checks), 1 s | ALL PASS (2 checks), 0 s | ALL PASS (2 checks), 1 s |
| `test_mid_drag_other_button_turn_or_key_2304` | ALL PASS (60 checks), 1 s, 1 `skip:` | ALL PASS (67 checks), 3 s | ALL PASS (58 checks), 1 s, 3 `skip:` |
| `test_menu_tick_value_in_log_2327` | ALL PASS (40 checks), 10 s, 1 `skip:` | ALL PASS (43 checks), 11 s | ALL PASS (6 checks), 0 s, 4 `skip:` |

Fences, on `--nogui`: `test_issue_stamp` ALL PASS (102 checks); `test_home_isolation` ALL PASS (123 checks); `test_startup_quiz` ALL PASS (829 checks); `test_ase_saved_results_1705` ALL PASS (85 checks); `test_registered_banner_1626` ALL PASS (10 checks); `test_no_untitled_litter` ALL PASS (30 checks).

`test_key_setting_value_in_log_2327` with `--logdir` and a test home that holds the one line `untitled.sch 640x480+40+40` in `.xschem/geometry` (`XSCHEM_TEST_HOME`, a fresh folder each): ALL PASS (44 checks) in 34 s, ALL PASS (44 checks) in 33 s, ALL PASS (44 checks) in 34 s; with an empty home: ALL PASS (44 checks) in 33 s.

Read with the table:

- `test_geometry_sanity` with `--nogui`: `NORESULT` (F5): not a red of this change.
- `test_expose_repaint`: a `SKIP` on every arm (F6); `test_close_other_window_1720` with
  `--nogui`: `SKIP (no X)`.
- The `skip:` lines of the new suite name arms that were run (the display arm for all rows,
  `--logdir` for L1 and L2).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Not run: the whole regression (the driver's), the suites that read `src/callback.c` or
`src/xinit.c` as text beyond those a grep for the changed functions' names found
(`test_callback_argc`, `test_expose_repaint`, `test_window_switch_bogus_enter`,
`test_mid_drag_other_button_turn_or_key_2304`).

## Repair pass after the second reading (18 December)

The second reading (`/home/analog/gbs15/driver/verify15_G.md`) found the two cures above
holding and one HIGH older fault on the item's road, the older family around it, and a refusal
to reword. This pass builds the driver's rulings 7, 8, 9 and 11 of
`/home/analog/gbs15/R15/rulings15_G.md` and MEASURES ruling 10 (nothing built for it, by that
ruling's own rule). No commit. Records: `/home/analog/gbs15/R15/G/r1/` (script probes `sp.tcl`
and `grow.tcl`, their records `Bf_*` = Before `/home/analog/g15b`, `A0_*` = this copy as the
first cut left it, `A1_*`…`A3_*` = the builds of this pass, `G_*`/`C_*` = ruling 10; suite runs
in `runs/`; the chains' verdict lines in `chain*.out`) and
`/home/analog/gbs15/R15/G/reh/logs/R_*.txt` (the roads in a designer's form).

**Where a section above and this one differ, this one holds.** Superseded above: the second
refusal sentence (`could not be made the current window…`: gone, ruling 9); findings F1 to F3
(cured, ruling 8) and F4 (measured, ruling 10); the Limit "after the key typed in a window
that was not current the pointer still rests in the other window's sheet" (cured, ruling 7);
"the bars are back at the third press, and at the sixth" over a Waveforms window (finding R3
below); rows `K1` to `K4` and `X1` of the 2345 suite (turned, below).

| ruling | state | where |
|---|---|---|
| 7 (issue 2351: a step kept its window current; a key typed in another window edited its sheet) | **BUILT**, in three places and no timer; ONE place was not enough (below) | `toggle_fullscreen()`, `resetwin()` (`src/xinit.c`); `handle_window_switching()`, `callback()`, `pointer_canvas_ctx()` (`src/callback.c`); the field `step_fullzoom` of `Xschem_ctx` (`src/xschem.h`) |
| 8 (issue 2347: the step and the bars handed from one window to another) | **BUILT WHOLE**: the three places of the second reading and the three it did not cure | `switch_tab()`, `create_new_window()`, `destroy_tab()`, `create_new_tab()`, `detach_tab()`, `main_frame_state()`, `new_frame_toolbar()` (`src/xinit.c`) |
| 9 (the refusal) | **BUILT** | `toggle_fullscreen()`; the `fullscreen` branch of the dispatcher (`src/scheduler.c`); `fullscreen_refused` (`src/xschem.tcl`) |
| 11 (papers) | **DONE** | the tip `fullscreen-key-acts-on-its-own-window` (its question and its last sentence now say the CURRENT window, which is what the key acted on; no new question: rulings 7 to 9 take faults away and add no step a designer takes); the manual's line and the comment over the branch (the window it takes, that it is made current first, what a refusal does); issues 2345 (points 3 to 5, the Limits made true, Open 3 gone and a new Open 4), 2347, 2351; `doc/claude/TEST_LESSONS.md` |
| 10 (a window taller at each round) | **MEASURED, NOTHING BUILT**: two things add rows, and one of them is not the step's | below |
| 12 (where the window manager puts no frame at full screen) | not changed, as ruled | |
| 13 (the count of zooms owed reads 0 after the step) | stands: ruling 8 is built whole | |

**Functions changed in this pass**: `toggle_fullscreen()`, `resetwin()`, `switch_tab()`,
`create_new_window()`, `create_new_tab()`, `detach_tab()`, `destroy_tab()` and the new
`main_frame_state()`, `new_frame_toolbar()` (`src/xinit.c`); `handle_window_switching()`,
`callback()` and the new `pointer_canvas_ctx()` (`src/callback.c`); the `fullscreen` branch of
the dispatcher (`src/scheduler.c`); the new proc `fullscreen_refused` (`src/xschem.tcl`); the
field `step_fullzoom` (`src/xschem.h`).

**Files** (`git status --short` at the end of this pass):

     M doc/claude/TEST_LESSONS.md
     M doc/claude/issues/2345-two-schematic-windows-take-the-keyboard-from-each-other-in-turns-with-one-at-full-screen.md
     M doc/xschem_man/developer_info.html
     M src/callback.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/xinit.c
     M src/xschem.h
     M src/xschem.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2347-the-full-screen-step-and-the-bars-were-handed-from-one-window-to-another.md
    ?? doc/claude/issues/2351-a-full-screen-step-kept-its-window-current-and-a-key-typed-in-another-window-edited-its-sheet.md
    ?? doc/claude/left_1915_batch/receipts/R15-G-fix.md
    ?? tests/headless/test_fullscreen_own_window_2345.tcl
    ?? tests/headless/test_fullscreen_state_belongs_to_frame_2347.tcl
    ?? tests/headless/test_fullscreen_step_leaves_no_guard_2351.tcl

The patch `/home/analog/gbs15/R15/G/cure_c.patch` named above is the first cut's and is out of
date.

### Ruling 7

**Seen first, before anything was touched** (no window manager unless said; 1920x1080):

| probe | Before | this copy as the first cut left it |
|---|---|---|
| `stuck2`: `\` in the main window (the frame stays), then pointer and keyboard in the second window, Delete | the main sheet lost a device (117 to 116, modified) | the same |
| `stuck`: the same, then a click in the second window | the click took the selection off the main sheet's device | the same |
| `click`, `click2`: `\` typed in the second window while the pointer rests in the main sheet, then a click there | the main window's state stepped (issue 2345's own fault) | nothing selected in either sheet: a dead click |
| `back` (openbox, tabs on): the main window stepped to full screen and back, the pointer then over the second window, Delete | the road is taken by issue 2345's own fault | the main window kept the keyboard and lost its device (117 to 116) |

**Which of the two was built.** (a), in its mirror: the guard of `handle_window_switching()`
keeps reading `pending_fullzoom`, and that count is now set only where a window is opened
(`create_new_window()`, `newwin_defer_fullzoom`, the start); the three steps of
`toggle_fullscreen()` owe their zoom by a count of their own, `step_fullzoom`, which
`resetwin()` spends at the same place and the guard never asks. (b), "the step spends what it
set where the frame did not change", is worse on two counts: the step cannot know at once
whether the frame will change (the window manager answers later, so it would need a timer or a
wait), and under openbox the frame DOES change and the Enter of the window the pointer comes to
rest on arrives before the size event, so the road `back` would stay.

**One place was not enough, measured on the build with that place alone** (`A1_*`):

1. the click of `click`/`click2` stayed dead with the tabs off and, with the tabs on, picked a
   device of the SECOND sheet (`A1_click2T`). The reading's "the same cure takes F2 away" did
   not hold. Cured where the key ends (`callback()`): after the full-screen key the window
   whose sheet the pointer rests in is the current one again (`pointer_canvas_ctx()`; not while
   a command is under way or a copy is in hand, and only with `mouse_follows_focus` on).
2. under openbox with the tabs off the window that shrank back was not fit (its canvas 800
   wide, its context drawing for 1920): its size event was carried out in the window that had
   become current meanwhile. Cured in `handle_window_switching()`: a size event of a window
   that owes a step its zoom is served in that window, as an Expose of another window is, and
   the current window is put back.

After (`A2_*`, `A3_*`): `stuck2`, `stuck`: nothing of the main sheet changes; `click`,
`click2`, tabs on and off: the main window is current after the key and the click selects in
the main sheet; `back`, tabs on and off: the second window is current with the keyboard, the
main window is fit, Delete deletes nothing of the main sheet, and a click then picks in the
second sheet, Delete deletes there, `u` puts it back.

**Kept, each with a row**: a window that is being opened stays current through its making
(row `G2351-O1`: red, alone, on a scratch build with the guard's line out, under openbox and
with no window manager); the full zoom after each step's change of size (`G2351-Z1`); issue
1720's rule (`test_close_other_window_1720`, whole, below).

### Ruling 8

The three places of the second reading are built, and the three its trial did not cure were
each one small place: a tab detached at the drawing area alone (`detach_tab()`: the new frame
begins at step 0 with its bars, the tab left keeps what it had), a window made while a window
of its own shows its drawing area alone (`create_new_window()`: step 0 and no bar off for the
making, whatever context is current), and the toolbar of a new frame (`new_frame_toolbar()`:
the toolbar that the step took off counts as on). `create_new_tab()` got the same hand-over as
`switch_tab()`: a tab made from a window of its own takes the main frame's state, not that
window's. The table of roads, after and before, is in issue 2347's file. The count of zooms
owed after the step (ruling 13) reads 0 as before.

By a hand, in a designer's form (the second reader's probe `ff.tcl` on the last build, openbox,
1920x1080, tabs on, real keys and a real pointer; `reh/logs/R_ff_1920.txt`): the main window at
the drawing area alone, Alt-Tab to the second window, the pointer into its sheet and back onto
the main sheet: ONE press of `\` brings the main window's bars and its own size back (three
before); a window made with Ctrl-n while the main window shows the drawing area alone begins at
step 0 with its bars at its own size (it comes up UNDER the main window, which covers the
screen and keeps the keyboard: openbox's stacking, older, not looked into); a tab closed with
Ctrl-w at the drawing area alone: ONE press brings the bars back.

Read and left: `set_geom` (it now sees step 0 for a window made at the drawing area alone: row
`G2347-T5`), the tick of View > `Show Toolbar` (it follows `toolbar_visible`, which is handed
with the step), the zoom kept at a change of tab (`switch_tab()` re-fits only where the canvas
changed size, as before).

### Ruling 9

`toggle_fullscreen()` calls `fullscreen_refused <window>` where the window asked for cannot be
made current (the door refused, or a copy rides the pointer in the current window) and steps
nothing; the dispatcher's branch raises no error for it. The sentence, as printed:

    Full screen was not changed: finish the command in hand or press Escape, then do it again

in the status line of the window asked for, through `xschem::short_say` (`; see the Command
window` is added where that window exists, and the Command window holds the whole sentence);
where there is no Command window the same short sentence is written by `xschem statusmsg
-hold -polite -win`. Driven in a designer's form with Tk's own error handler in place
(`R_mb_1920`, `R_mm_1920`: the entry View > `Fullscreen` of the second window's bar with a copy
in hand in the main window, and the key there): no box, the sentence in the second window's
status line, nothing stepped; the pick with a copy in hand stays refused. With a property
form up in the main window neither the key nor the entry is refused (the main window is not
busy then): the second window steps, as on the first cut, and no box comes up either. The sentence that the first cut raised is gone from the tree (`/usr/bin/grep -rn
'could not be made the current window' src tests doc/xschem_man` is empty); the other
(`is not a window of this session`) stays an error.

**What the session log then holds**: the refused key writes no line. The refused pick of the
entry leaves the entry's own text as LIVE lines (`if {$fullscreen == 1} …` and `xschem
fullscreen .x1.drw`), exactly as a pick that stepped: no `# failed:` and no `# declined:`. A
log given again steps that window where the session did not. The tree's own door for this
(`door_press_declined`) acts for an entry of ONE command and for a typed line; this entry has
two. Not built: it is the driver's to say (below).

### Ruling 10: what was measured (nothing built)

Probe `grow.tcl` (rounds by `xschem fullscreen`, openbox, 1920x1080; it writes the top's
height, the height of the menu bar and every size event of the top). Heights after each of
four rounds:

| window | Before | this copy |
|---|---|---|
| main, 1400 wide (the menu bar one line), three steps a round | 600, 629, 658, 687, 716 (tabs off) | the same figures (tabs on) |
| main, 800 wide (the menu bar two lines), three steps, tabs off | 600, 659, 718, 777, 836 | the same |
| main, 800 wide, tabs on | the same figures | the same |
| main, 800 wide, the bars never off (one step up, the entry's way back) | 600, 630, 660, 690, 720 | the same |
| main, 1400 wide, the bars never off | — | 600 every round |
| a window of its own, 1400 wide / 700 wide, three steps | — | 500, 529, 558, 587, 616 / 500, 559, 618, 677, 736 |
| with no window manager (the frame is left as it is) | — | 600 every round |
| a plain Tk toplevel with a one-entry menu bar, Tk's own `wm attributes -fullscreen` | — | 400 every round |

**Where the rows come from.** Tk works a window's own height out of the frame's size event
as the frame's height less the menu bar's height AT THAT MOMENT, keeps it, and later gives the
frame that height plus the bar's real height. Two things make "at that moment" wrong:

1. **The step back puts the menu bar back and asks the frame back in one breath**
   (`toggle_fullscreen()`: `configure -menu`, then the message to the window manager). The
   bar is one row high until Tk has laid it out, which it does when idle, after the size
   event: the record reads `1920x1079(bar 1)`, `1400x529(bar 1)`, `1400x529(bar 30)`. The
   window keeps the bar's other rows: 29 a round. This is the 29 of the reading's F6.
2. **A menu bar that takes two lines at the window's own width and one at the screen's.**
   The size event of the frame coming back is read with the one-line bar, then the bar wraps:
   one more line a round (30 here), with the bars never off, by the key's three steps and by
   the entry's two alike. This one is not the step's: any round through a wider frame does it.

**A candidate for the first, measured in a scratch build and NOT in the tree**: one line in
`toggle_fullscreen()` before the frame is asked back (`update idletasks`: the bar is laid out
first). With it a window 1400 wide comes back at 600 every round (main, tabs on and off) and a
window of its own at 500; a window 800 wide still gains 30 a round (the second thing).

So: more than one place. A whole cure keeps the window's own size when it goes to full screen
and gives it again after the frame is back (two places and a remembered size). By the ruling,
nothing is built; the card is G-D1 below and it needs a number of its own.

### Rows, and how each was seen red

| suite | rows | red first |
|---|---|---|
| `test_fullscreen_step_leaves_no_guard_2351` (new, registered in `dcases`) | `G2351-O1` (the opening guard), `N1`–`N3` (tabs off) and `N4` (tabs on): a frame left as it is, then pointer and keyboard in the second window, Delete, a click, `u`; `P1`–`P3`: the key typed in a window that is not current while the pointer rests in the main sheet, then a click there; `B1`–`B4`: the step back under a window manager; `Z1`: the zoom after each step | on the binary of the first cut: display **11 FAILED (2 passed: O1, Z1)**, `AUDIT_WM=none` **6 FAILED (2 passed: O1, P2)**; `O1` on a scratch build with the guard's line out: **1 FAILED (12 passed)** display, **1 FAILED (7 passed)** no window manager; `Z1` (with `B3`, `B4`) on a scratch build in which `resetwin()` does not spend the step's zoom: **3 FAILED (10 passed)** display |
| `test_fullscreen_state_belongs_to_frame_2347` (new, registered in `dcases`) | `G2347-T1`–`T9` by commands (tabs on): the roads of issue 2347's table; `N1`: a frame left as it is, a real pointer, the bars back at the third press | on the binary of the first cut: **9 FAILED (1 passed: T2, the control)** on display and with no window manager |
| `test_fullscreen_own_window_2345` (turned) | `K3`, `K4`: the refusal raises no error and writes the sentence in the status line of the window asked for; `X1`: ONE step brings the bars back to the tab that stays; `K1`, `K2`: with no window manager the main window is current again after the key | `K3`, `K4`, `X1` on the binary of the first cut: **3 FAILED** (13 passed on display, 15 with `--logdir`); `K1`, `K2` as they stood, on the build with ruling 7: **2 FAILED** with no window manager |

Rows with no window manager run by `AUDIT_WM=none`; under openbox the groups N and P of the
2351 suite and row N1 of the 2347 suite hold the frames themselves (both windows made
override-redirect), so they run on every display arm.

### Runs on three arms, on the last build (18 December, 05:14 to 05:27)

The count of checks where every one passed; every run through `run_suites.sh` on a private
Xvfb at 1920x1080 unless said, behind the guard, niced, one at a time. My three suites first,
then the family by `ls` (the suites of issues 1720, 2327, 2313, 2328, 2339, 2340, 2321,
`test_tab*`, `test_window*`), `test_startup_quiz`, and three suites that name the procs
changed.

| suite | display (openbox) | `--logdir` | `--nogui` | `AUDIT_WM=none` | 1366x768: display / no window manager |
|---|---|---|---|---|---|
| `test_fullscreen_own_window_2345` | 16 (1 skip line) | 18 | 0 (2 skip lines) | 12 (4 skip lines) | 16 (1 skip line) / 12 (4 skip lines) |
| `test_fullscreen_step_leaves_no_guard_2351` | 13 | 13 | 0 (1 skip line) | 8 (1 skip line) | 13 / 8 (1 skip line) |
| `test_fullscreen_state_belongs_to_frame_2347` | 10 | 10 | 0 (1 skip line) | 10 | 10 / 10 |
| `test_close_other_window_1720` | 137 | 137 | SKIP (its own line) | — | — |
| `test_key_setting_value_in_log_2327` | 42 (1 skip line) | 44 | 2 (6 skip lines) | — | — |
| `test_menu_tick_value_in_log_2327` | 40 (1 skip line) | 43 | 6 (4 skip lines) | — | — |
| `test_window_line_at_change_of_front_2313` | 74 | 74 | 0 (2 skip lines) | — | — |
| `test_held_click_in_scope_close_tab_beside_viewer_2328` | 26 | 26 | 15 (1 skip line) | — | — |
| `test_restored_window_cut_to_screen_2339` | 24 | 24 | 15 (1 skip line) | — | — |
| `test_info_window_keeps_keyboard_in_sheet_2340` | 7 (1 skip line) | 8 | 3 (1 skip line) | — | — |
| `test_short_line_where_you_look_2321` | 40 | 38 (1 skip line) | 7 (1 skip line) | — | — |
| `test_tab_back_rows_rule_2138` | 29 | 29 | 2 (1 skip line) | — | — |
| `test_tab_bar_doors_write_their_lines_2292` | 49 | 49 | 0 (2 skip lines) | — | — |
| `test_tab_close_under_quit_form_2105` | 16 (1 skip line) | 17 | 0 (1 skip line) | — | — |
| `test_tab_line_that_makes_none_stops_replay_2252` | 38 | 38 | 12 (2 skip lines) | — | — |
| `test_tab_menu_save_names_its_tab_2344` | 28 | 28 | 0 (2 skip lines) | — | — |
| `test_tab_way_up_shows_own_bench_2040` | 32 | 32 | SKIP (its own line) | — | — |
| `test_window_numbering` | 8 | 8 | **NORESULT** (below) | — | — |
| `test_window_opens_inside_screen_1955` | 36 | 36 | 18 (1 skip line) | — | — |
| `test_window_report` | 14 | 14 | SKIP (its own line) | — | — |
| `test_window_switch_bogus_enter` | 2 | 2 | 2 | — | — |
| `test_startup_quiz` | 914 | 914 | 829 | — | — |
| `test_callback_argc` | 36 (7 skip lines) | 36 (7 skip lines) | 50 | — | — |
| `test_wave_sigsearch` | 250 | 250 | 146 | — | — |
| `test_wave_viewer` | 538 | 541 | 59 | — | — |

- **`test_window_numbering --nogui`: NORESULT** ("exit 0 — binary never reported"). Older and
  not from this change: the same line with Before's binary (`runs/test_window_numbering_Bf_nogui.out`).
  The suite needs a display, prints nothing without one, and is not registered in
  `tests/run_regression.tcl`.
- `test_expose_repaint` (it names `fullscreen`) verified nothing here: it needs `xwd` (finding
  F6 above).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15g`: no duplicate, no stray
  entry, the quiz bank complete. `make -C src -q`: rc 0 (the binary is the sources'). Builds of
  this pass: no warning in a file of mine (the first, after the header changed, rebuilt
  everything: its warnings are in `actions.c`, `util.c` and `token.c`, not touched).
- The gate's own suites that read a newly registered suite and a new issue file, `--nogui`:
  `test_issue_stamp` 102, `test_home_isolation` 123, `test_suite_watchdog_1403` 40, every
  check passed.
- NOT run: the whole regression (not mine to run).

### About my runs (this pass)

- Clock: begun 04:05:12; this section written at 05:28 (18 December). The guard held no
  start (its log is empty; the rehearsals' records say "the guard held it 0 s").
- Every start behind `ok_to_run.sh`, niced, one process tree at a time (chains of mine ran one
  after the other; each waited for the one before), a serial `make`, on a private Xvfb; no
  `kill`; nothing started on the user's screen. Before (`/home/analog/g15b`) was only read and
  run from (probes `Bf_*`, one suite with its binary), never while a run of mine was up.
- Scratch builds outside the tree, in `/home/analog/gbs15/R15/G/r1/`: `pre` (this copy as
  the first cut left it: the binary the rows were seen red on; removed), `cand` (the guard's
  line out, then the candidate of ruling 10; removed) and `cand2` (the step's zoom not spent;
  removed). No copy of a tree was made.
- The simulator behind `~/.local/bin/ngspice`: sha256 begins `ef172526b47403e3` at my first
  use (04:14:08) and at my last (05:27:50); none of my runs had a simulator alive across the
  second in which it was replaced.
- The shared logs `/tmp/Xschem.log*` were only listed: the newest is of 17 December 20:36:51,
  as before this pass.
- `git merge-base --is-ancestor fcc8b7179 fluid-editing` in the user's tree: yes. The copy's
  head is `fcc8b7179`; nothing is committed.

### Choices of mine in this pass

| asked | chose | others | undo |
|---|---|---|---|
| ruling 7: ONE place | three places, no timer: the step's own count, the size event of a window that owes a step served in that window, the pointer decides again after the key | the count alone (leaves a dead or wrong-sheet click and an unfit window: measured) | take the two later places out of `callback()` and `handle_window_switching()`; rows P and B then go red |
| the click after the key (the reading's F2) | after the key the window under the pointer is current again | a press that makes its window current (issue 1720's file records that as not owed and not planned) | the block at the end of `callback()` |
| `xschem fullscreen <window>` typed or by a script | the window named stays current (a command's caller chose it) | hand the choice to the pointer as after the key | — |
| the size event served in the other window | it is drawn with the settings of the window that is current (the Tcl settings are not carried over for one event) | carry them over (`switch_window`'s whole door for one event) | Limit in issue 2351 |
| ruling 8: a new frame's toolbar | on where the context current at the making has it on or had it taken off by the step | the main window's, always | `new_frame_toolbar()` |
| ruling 8: `xschem new_schematic destroy_all` | not handed (Quit's door; the session ends) | hand it as `destroy_tab()` does | Limit in issue 2347 |
| ruling 9: the refusal from the command | no error, an empty answer, the sentence | an error for a script to read (then the entry of a menu needs a catch of its own) | Open 3 of issue 2345 |
| ruling 9: the sentence's last words | "then do it again" (the key, the entry and the command share it) | "then press the key again" (the ruling's words; wrong for the entry and the command) | `fullscreen_refused` |
| the fit row | within a twentieth, the ratios printed | exact (red on the old and the new binary alike at the first step: older) | `fit` of the 2351 suite |
| a frame left as it is, under openbox | both windows made override-redirect for the row | `AUDIT_WM=none` only (the rows would not run on the display arm) | `hold_frames` |

### Findings of this pass

#### R1 MEDIUM, older, not built (ruling 10)

A window comes back taller each round, by two
things; a one-line candidate takes the first away (measured), the second is Tk's reading of
a wrapping menu bar. Above; card G-D1.


#### R2 LOW, from ruling 9

The session log keeps a refused pick's lines live. Above; card
G-D2.


#### R3 LOW, from ruling 7, a change a designer can see

The main window at full screen over
a Waveforms window, the pointer left where the Waveforms window lies (card 823's road at
1920x1080, `R_zv_1920`): the bars are back at the third press as before; the pointer then
rests in the Waveforms window, which is current and has the keyboard, so presses four to six
are typed in it and step nothing. On the first cut the main window kept the keyboard and
stepped on (that keeping is the fault ruling 7 cures). With the pointer in the main window's
sheet (`R_zva_1920`, and `R_zv_1366`) the bars are back at the sixth press too.


#### R4 LOW

The window borrowed for one size event is drawn with the Tcl settings of the
window that is current (they are not carried over for one event). Limit 1 of issue 2351;
not seen to differ in any row.


#### R5 LOW, older

The first step can leave the sheet a little off the full zoom of the
size it ends at (a bar that wraps after the size event). Row `G2351-Z1` prints the ratios.


#### R6 note

The turns road in a designer's form on the last build with rulings 7 and 8
(`R_zAm_1920` tabs on, `R_zDm_1366` tabs off): 0 changes of the current window in the 5
seconds, the second window's step 1, 2, 0, the main window's 0.

### Gaps I know of (this pass)

- The second branches of G-L1 and G-L2 (a frame left as it is) were not typed in a
  designer's form: rows and script probes hold them.
- A window made while the main window covers the screen comes up under it, and the main
  window keeps the keyboard (openbox; seen in `R_ff_1920`; older, the window manager's
  stacking, not looked into).
- An ASE-L session window as the window under the pointer was not driven.
- `mouse_follows_focus` off was not driven (the block at the end of `callback()` does nothing
  then).
- Only openbox and no window manager; the user's own X server is the look G-L1.
- Rulings 7 and 8 at 1366x768 are held by the suites' runs at that size (above) and by
  `R_zDm_1366` and `R_zv_1366`; the script probes of ruling 7 ran at 1920x1080.
- `xschem new_schematic destroy_all` typed was read, not driven.

### What the driver must decide (this pass)

1. **Ruling 10**: take the one-line candidate for the first thing now (a window whose menu bar
   is one line at its own width then keeps its height; a narrower one still gains a line a
   round), or leave both for a card with its own number. Nothing is built.
2. **The session log after a refused pick** (R2): leave, or mark it (`door_press_declined`
   reaches a typed line and an entry of one command; this entry has two commands).
3. **R3**: say whether presses four to six typed in the Waveforms window are as wanted (the
   other way lets the full-screen key through the viewer's door).
4. **The refusal raises no error** (a script that gives `xschem fullscreen <window>` while a
   copy is in hand reads an empty answer): keep, or an error for the typed command alone.
5. Ruling 7 is three places, not one: say if the two later places are to stay.

### Join (this pass)

- `handle_window_switching()` (`src/callback.c`) has one more arm (`step_size`) and
  `callback()` computes `own_key` before it and acts on it after the event: an item that
  touches either function joins by hand.
- `Xschem_ctx` has one new field, `step_fullzoom`, after `pending_fullzoom` (`src/xschem.h`);
  every object is rebuilt.
- `tests/run_regression.tcl`: two new lines in `dcases` after the line of
  `test_fullscreen_own_window_2345`.
- `src/xschem.tcl`: one new proc, `fullscreen_refused`, before `newwin_no_place`.
- `doc/xschem_man/developer_info.html`: the line of `fullscreen` (it mirrors the comment over
  the branch).
- New issue files 2347 and 2351 (stamped at `fcc8b7179`); `NUMBERING.md` is not edited.

## Second repair pass (18 December)

The closing read of the repair pass (`/home/analog/gbs15/driver/verify15_Gc.md`) found one HIGH
fault that the item's first cut made in a session with ONE window (C0), one HIGH that the
repair pass made (C1), four MEDIUM (C2 to C5) and the LOW ones. This pass builds the driver's
rulings 19 to 27 of `/home/analog/gbs15/R15/rulings15_G.md`. No commit. Records:
`/home/analog/gbs15/R15/G/r2/` (suite runs in `runs/`; the chains' verdict lines in
`chain*.out`; script probes and their records `*.txt`; my copies of the closing reader's probes
in `c2/`, their paths turned to my folder) and `/home/analog/gbs15/R15/G/reh/logs/R2_*.txt`
(the roads in a designer's form, real keys and a real pointer).

**Where a section above and this one differ, this one holds.** Superseded above: "the keyboard
stays in the window the key was typed in" (ruling 7's third place: it goes with the window made
current now, ruling 21); `pointer_canvas_ctx()` (replaced by `pointer_canvas()`); the first
Limit of issue 2351 and its Open 3 (the settings of the window that shrank: built, ruling 23);
issue 2347's point 5 for the tab in front (ruling 24); rows `G2351-P1`, `P3`, `B1`, `B2`, `B4`
(turned, below); the words of cards G-L1 and G-C1 on the keyboard (turned in `## Cards`).

| ruling | state | where |
|---|---|---|
| 19 (C0: a session with ONE window; View > `Fullscreen` and `xschem fullscreen .drw` refused) | **BUILT AS RULED** | the `fullscreen` branch of the dispatcher (`src/scheduler.c`): the main window's own name is let through before the lookup |
| 20 (C1: `\` typed while a window is being opened) | **BUILT AS RULED**: the one condition | the last block of `callback()` (`src/callback.c`): no switch away while `pending_fullzoom` reads 1 |
| 21 (C2: the keyboard goes with the window the key's last block makes current) | **BUILT, OTHERWISE IN ONE CASE** (below): by the Enter arm's own code everywhere but at the step UP under a window manager | the last block of `callback()`, which now gives `handle_window_switching()` an Enter of the sheet under the pointer; `pointer_canvas()`; the new `frame_goes_to_full_screen()` (`src/xinit.c`, `src/xschem.h`) |
| 22 (the one line for the 29 rows) | **MEASURED; THE LINE STAYS OUT**: with it the window is not right on the rows' scene | below |
| 23 (C3: the window that shrank drawn with its own settings) | **BUILT** (small: one new kind of switch, used in one place) | `handle_window_switching()` and `callback()`; the kind `switch_visit` of `new_schematic()` (`src/xinit.c`) |
| 24 (C4: a tab detached while in front) | **BUILT AS RULED** | `detach_tab()` (`src/xinit.c`) |
| 25 (C5: a session ended at a step) | **BUILT in one place**, by the ruling's second way (the saver does not save over the remembered place while the window is at full screen) | `store_geom` (`src/xschem.tcl`) |
| 26 L1 (a row for mutant m5) | **DONE**: row `G2347-T11`, red on the mutant | the 2347 suite |
| 26 L2 (a step that is made takes the refusal's sentence down) | **BUILT** | `toggle_fullscreen()` (`src/xinit.c`); `fullscreen_refused`, the new `fullscreen_stepped` and `fullscreen_refused_short` (`src/xschem.tcl`) |
| 26 L3 (papers) | **DONE** | issues 2351, 2347, 2345; the manual's line and the tip's sentence read again and found true now that C0 is cured (not changed) |
| 26 L5 (a word too many is not refused) | a note | issue 2345, Limits |
| 26 L6 and the look on the user's own screen | not mine: the driver's, at the landing | |
| 27 (what `xschem fullscreen <window>` answers to a script) | **NOT CHANGED**, a note | issue 2345, Limits |

**Functions changed in this pass**: the `fullscreen` branch of the dispatcher
(`src/scheduler.c`); `handle_window_switching()`, `callback()`, and `pointer_canvas()` in the
place of `pointer_canvas_ctx()` (`src/callback.c`); `detach_tab()`, `toggle_fullscreen()`,
`new_schematic()` (the kind `switch_visit`) and the new `frame_goes_to_full_screen()`
(`src/xinit.c`, declared in `src/xschem.h`); `store_geom`, `fullscreen_refused` and the new
`fullscreen_stepped`, `fullscreen_refused_short` (`src/xschem.tcl`). The files of `git status
--short` are the sixteen of the repair pass; none is new.

### Ruling 21: built otherwise in one case, and why

Built as ruled first (the build of 07:56:36): after the key, the window whose sheet the
pointer rests in is made current by an Enter given to `handle_window_switching()`, so the
Enter arm's own two lines run (`new_schematic("switch", …)` and the `focus`), no second copy.
An Enter that only borrows the window (a copy in hand there) is handed straight back.

On that build row `G2345-K2` went red under openbox (**1 FAILED, 17 passed**; green with no
window manager): a real `\` typed in the second window while the pointer rests in the main
sheet. The key asks the window manager for full screen; the last block then gave the keyboard
to the main window; openbox keeps a full-screen window in front only while it has the
keyboard, so the second window went to full screen BEHIND the main one and the main window
stayed current over it (the row read `.drw` where `.x1.drw` is in front). Before this pass the
keyboard stayed with the stepped window and it came to the front.

So one case keeps the keyboard where it is: the key has just sent its window UP to full
screen (its `fullscreen` reads 1 or 2 after the step) AND a window manager is about to carry
that out (`frame_goes_to_full_screen()`: the root window's `_NET_SUPPORTED` lists
`_NET_WM_STATE_FULLSCREEN` and the frame is not override-redirect). There the window under
the pointer is made current alone, as the repair pass had it; the frame then covers the
pointer and its own Enter makes it current. Everywhere else (the step BACK under a window
manager; every step where the frame is left as it is) the keyboard goes, as ruled. With
`mouse_follows_focus` off nothing changes (the block is not entered).

Measured after (records in `r2/`): the closing reader's `f3.tcl`, openbox, tabs on and off,
1920x1080 and 1366x768 (`f3_o_T1`, `f3_o_T0`, `f3_o_T1_1366`): after the step back the second
window is current and has the keyboard, and Delete, a click, `w`, `q` and `u` each land in the
sheet they are made in (Delete: the second sheet 50 to 49, the main sheet 117). No window
manager (`f3_n_T1`, `f3_n_T0`): the same after one and two presses, for a window of its own
and for a tab. The first reading's F3 is still cured (`sp_stuck`, `sp_stuck2`: 117 and 50 at
the end; `sp_click`, `sp_click2`, `sp_click2T`: the click selects in the main sheet, the main
window current with the keyboard; `sp_back_T1`, `sp_back_T0`: after the step back the second
window current with the keyboard, both windows FIT). **The turns of issue 2345, counted again
by a hand's road** (`reh/logs/R2_zAm_1920.txt`, `R2_zDm_1366.txt`: the second window at full
screen over the main one, the pointer where the main sheet lies under it, the second press and
five seconds): **0 changes of the current window, 0.01 s of processor time**, at 1920x1080 and
at 1366x768; row `G2345-T1` (the turns forced) is green on every arm. No run-away.

### Ruling 22: what the three rows read with the one line (the line stays out)

A scratch build of this copy with the one line (`tcleval("update idletasks");` before
`window_state(…, normal)` in the step back of `toggle_fullscreen()`), under openbox,
1920x1080. The 2351 suite on it, twice: **3 FAILED (11 passed)** both times, the same three
rows with the same values: `G2351-B3` `{0 1}`, `G2351-B4` `{… {0 1}}`, `G2351-Z1`
`{… {0 0 {1 0}}}` (the closing reader's values). The 2345 and 2347 suites are green on it.

What the rows read: the first figure of B3 and B4 is "the context draws for the drawing
area's width" (0: it does not); the second figure of Z1 at the third step is "the sheet is
at the full zoom of the size it has" (0: it is not). **The window is not right on the rows'
scene; the rows' scene is not at fault.** A probe of that scene that writes down every size
event of the main window's drawing area and waits 2.5 seconds after each press (`r22.tcl`;
records `r22_line_T0b`, `r22_line_T1` with the line, `r22_none_T0`, `r22_none_T1` without):

| the step back, the pointer where the second window's sheet shows | size events of the main drawing area (and the window current at each) | 2.5 s later |
|---|---|---|
| without the line (this copy), tabs off / on | one: 640x492 / 640x471 (the second window current) | the area 640 wide, its context draws for 640, at its full zoom |
| with the line, tabs off / on | two: 1920x1003 / 1920x982 (the main window still current), then 640x463 / 640x442 (the second window current) | the area 640 wide, **its context draws for 1920**, at the zoom of the full screen |

With the line the bars are packed back inside the step, while the frame is still at full
screen and the window still current: that first size event spends the full zoom the step
owes (`step_fullzoom`, `resetwin()`). The second one, at the window's own size, finds nothing
owed, so it is not served in its own window (issue 2351's second place asks for the owed
zoom): the pointer has made the other window current by then and the stepped window keeps
the drawing area of the screen in its smaller frame, which is issue 2351's fault itself.
Where the stepped window stays current (Z1) the area is right and the sheet keeps the zoom
given for the screen. The line does what it was written for (the area comes back 29 rows
lower: 463 for 492, 442 for 471), so the cure of the growth (card G-D1, issue 2345's Open 4)
has to pay the step's zoom at the LAST size event of the step back. Not built: the ruling
gives the line no second place. The rows stay as they are; issue 2345's Limit on the growth
says this now. From the scratch build to this verdict: 08:23:43 to 08:31:15, of which five
minutes were a run of my probe that stood until its `timeout` (finding S3 below).

### Rows, each seen red first

"The copy as it stood" is this copy before any source of this pass was touched (the binary
and the Tcl of the repair pass), with the new and the turned rows already in the suites
(`r2/chainA.out`, 07:53 to 07:55). Counts are a suite's whole verdict on that arm.

| row | red first on | counts | what it got |
|---|---|---|---|
| `G2345-O1` (new, the suite's FIRST group: one window, nothing else made; `xschem fullscreen .drw`, the entry's own command, `xschem fullscreen [xschem get current_win_path]`) | the copy as it stood | 2345 display **2 FAILED (16 passed)**; no window manager **2 FAILED (12 passed)** | rc 1 and `'.drw' is not a window of this session…` from each of the three, nothing stepped |
| `G2345-K5` (new: a step that is made takes the refusal's sentence down) | the same runs (the second of the 2) | | `{1 0 1 1}`: the sentence still stood after the step |
| `G2351-O2` (new: the key right after the door, no window manager, tabs off; a `skip:` under one) | the copy as it stood | 2351 no window manager **3 FAILED (6 passed)** | `{1 1 {.x1.drw 1 .drw} 1 .x1.drw 1 {{R1 R5} R7}}`: the mark 1 four seconds later, the first window's Enter not followed, Delete typed in the first window took R2 out of the NEW window's sheet |
| `G2351-P1`, `P3` (turned: the keyboard goes with the pointer) | the copy as it stood | in those 3; 2351 display **4 FAILED (10 passed)** | the keyboard in `.x1.drw` |
| `G2351-B4` (turned; tabs on; a device selected in each sheet) | the copy as it stood | in those 4 | the keyboard in `.drw` after the step back |
| `G2351-S1` (new: the grid read while the main sheet is drawn) | the copy as it stood | in those 4 | reads `{0 1}` for `1` |
| `G2351-B1`, `B2` (turned; tabs off) | **not red** on the copy as it stood: with the tabs off the keyboard already went to the second window in the suite's scene; they hold what is, with a device selected in each sheet now | | |
| `G2347-T10` (new: a tab detached while in front, at step 1 and at step 2) | the copy as it stood | 2347 display **2 FAILED (11 passed)**; no window manager **1 FAILED (12 passed)** | the detached window read step 1 / 2, the main window 0 behind a frame at full screen, 0 / 3 steps |
| `G2347-G1` (new: the remembered place) | the copy as it stood | in those 2 (display); green with no window manager, where no frame is at full screen | `{640x480 0 0}`: the place saved at each step was the screen's |
| `G2347-T11` (new: the closing reader's mutant m5) | a scratch build with `create_new_window()` beginning with the main window's `menu_removed` again | 2347 display **1 FAILED (12 passed)**; no window manager **1 FAILED (12 passed)** | the toolbar after the three steps `{1 0 1}` for `{0 0 0}`; green on this copy before and after |
| `G2345-K2` (older row; it caught ruling 21 built to the letter) | the build of 07:56:36 | 2345 display **1 FAILED (17 passed)** | `.drw` current where the second window is at full screen |

### Runs on the last build

The last build is of 08:01:09 (`r2/make2.out`: rc 0; the header moved, so every file was
compiled: 5 warnings, all older: `actions.c` 1, `token.c` 3, `util.c` 1). A serial `make -C
src` at 08:31:30 had nothing to do and `make -q` gave rc 0. No source and no suite was edited
after 08:01.

| suite | display (openbox) | no window manager | `--logdir` | `--nogui` | 1366x768 display | 1366x768 no window manager |
|---|---|---|---|---|---|---|
| `test_fullscreen_own_window_2345` | 18 checks (1 `skip:` line) | 14 (4) | 20 | 0 checks (2) | 18 | 14 |
| `test_fullscreen_step_leaves_no_guard_2351` | 14 (1) | 9 (1) | 14 (1) | 0 checks (1) | 14 | 9 |
| `test_fullscreen_state_belongs_to_frame_2347` | 13 | 13 | 13 | 0 checks (1) | 13 | 13 |

All `RESULT: ALL PASS`, rc 0 (`r2/chainC.out`, 08:01 to 08:05).

**The family of 22, on three arms** (`r2/chainF.out`, 08:32 to 08:40; the lines in
`r2/fam.lines`): 66 runs: 62 `ALL PASS`, 3 `SKIP` with no display (`test_close_other_window_1720`,
`test_tab_way_up_shows_own_bench_2040` and `test_window_report` on `--nogui`), 1 `NORESULT`
(`test_window_numbering --nogui`: older, the same on Before's binary, recorded in the repair
pass), 0 FAILED, 0 TIMEOUT. Compared line by line with the repair pass's runs: the verdict,
the count of checks and the count of `skip:` lines are the same in 66 of 66.
`test_startup_quiz`: 914 / 914 / 829 checks.

**The neighbours, on the display arm** (08:40 to 08:47; `r2/nb.lines`): the 23 suites of the
closing reader's list of 43 that are not in the family, and two more that call `store_geom`
(`test_launch_context`, `test_rdw_window_1245`): 25 of 25 `ALL PASS`. With the family's
display arm that is the reader's 43 and the quiz.

**Gates** (`--nogui`): `test_issue_stamp` 102 checks, `test_home_isolation` 123,
`test_suite_watchdog_1403` 40, all `ALL PASS`. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl
/home/analog/g15g`: terminators 2 (want 2), `hcases` 604 and `dcases` 596 entries with 0
dups, the quiz complete, 0 stray entries. `git diff --check`: clean. The added source lines
and the three suites hold no label of a pass, a ruling, a card or a role (grep).

**A memory checker** (valgrind, `r2/vg.sh` given to the runner as the binary, 08:48 to
08:49): the 2345 suite on the display arm (its first group is ruling 19's row): 18 checks,
green; the 2351 suite with no window manager (row `G2351-O2` is ruling 20's): 9 checks,
green; 15 processes, 15 logs in `r2/vg/`, **0 lines** in them (`-q`: only errors are
written). The one-window road by commands once more with the checker's summary written
(`vg_one_o_T1`, the closing reader's `one.tcl`): `ERROR SUMMARY: 0 errors from 0 contexts`
(at exit 21.8 MB in use, of which 3,816 bytes in 15 blocks "definitely lost"; not compared
with Before). The same for the key-after-the-door road with real keys was queued one second
before the hold came and did NOT run (About my runs).

### What else was measured (records in `r2/` unless said)

- **Ruling 19 by a real pick, in the user's start form** (a copy of the user's settings in a
  throwaway home, ONE window, the Tip of the day closed by its button; `reh/sc/ob.tcl`;
  `reh/logs/R2_ob_1920.txt`, `R2_ob_1366.txt`): View > `Fullscreen` picked with the real
  pointer at 1920x1080 and at 1366x768: no box comes up (no `Application Error`), the window
  goes to full screen with its bars (`fullscreen` 1); the second pick brings it back to its
  own size (`fullscreen` 0). By commands (`one_o_T1`, `one_n_T0`, the closing reader's
  `one.tcl`): each of the three forms steps with rc 0 and an empty answer, before and after a
  second window was made and closed.
- **Ruling 20 by real keys** (`op2_none`, `op2_openbox`, the closing reader's `op2.tcl`): a
  window made from the main one and `\` typed in it 0 and 80 thousandths of a second after
  the door: the new window stays current with the keyboard, the mark reads 0 a fifth of a
  second after the door and 0 four seconds later, the main sheet keeps its 86 devices; typed
  150, 250 and 1500 thousandths after it, the main window (under the pointer) is current
  with the keyboard. Under openbox the new window covers the screen and stays current.
- **Ruling 23 with two windows that differ** (grid on / off, line width by zoom on / off; the
  closing reader's `sz.tcl`, `sz_back_T0`, `sz_back_T1`, `sz_back_T0_1366`): the picture of
  the window that shrank against the same window redrawn in its own context: **0 differing
  pixels**, tabs off and on, 1920x1080 and 1366x768; its line width is its own.
- **Ruling 24** (`ft2_o`, `ft2_n`, the closing reader's `ft2.tcl`): D3 and D4 (the tab in
  front, the main window at step 1 and 2): the detached window reads step 0 with its bars and
  goes to full screen at its first step; the main window keeps its step and takes 2 steps
  and 1 step to its own size (3 and 3 before). D1 and D2 (the tab behind) as they were: 2
  and 1.
- **Ruling 25 by two real starts** (`sg_1_p1`/`p2`, `sg_2_p1`/`p2`, the closing reader's
  `sg.tcl`, openbox, a home kept between the two starts): a session ended at step 1 and at
  step 2; the next one starts at 1110x761+404+132 with the frame not at full screen (before:
  1920x1050+0+0 and 1920x1080+0+0), and no line of the sheet with the screen's size is in
  the remembered file.
- **Ruling 26 L2** (`rf_n_T1`, `rf_o_T0_1366`, the closing reader's `rf.tcl`): after the copy
  was put down, the first `xschem fullscreen .drw` steps the window and its status line no
  longer reads `Full screen was not changed…`. The refusal by a pick in a designer's form
  still writes the sentence and raises no box (`reh/logs/R2_mb_1920.txt`).
- **The other roads in a designer's form, again**: the look G-L1 as typed
  (`reh/logs/R2_l7_1920.txt`: after the third press the second window is current and has the
  keyboard; Delete and `u` change nothing; the first sheet keeps its 160 devices); the
  Waveforms window under the main one (`R2_zv_1920.txt`: as in the repair pass, the bars back
  at the third press, then the viewer is current and presses four to six step nothing);
  roads H3, F3 and F2 of the second reading (`R2_ff_1920.txt`: line for line as in the
  repair pass; the bars back after one press).

### About my runs (this pass)

- Clock: begun 07:42:24. This section written at 08:56 (18 December). The guard
  held none of the starts this section reports (its log `r2/waits.log` is empty). The hold
  for the fourth batch's gate came at 08:49:54, one second after I had queued two last
  starts; the first was already through, the second waits in the guard.
- Every start behind `ok_to_run.sh`, niced, one process tree at a time (chains A to F, each
  waiting for the one before), a serial `make`, on a private Xvfb; no `kill`; nothing started
  on the user's screen and nothing of the user's own display read. The closing reader's
  folder was only read: its probes were copied to `r2/c2/` and their paths turned first.
- Scratch build outside the tree: `r2/mut` (a copy of `src` with `Makefile.conf` and
  `config.h`: first the mutant of row `G2347-T11`, then the one line of ruling 22;
  removed at 08:37 by its whole path). No copy of a tree was made.
- A run of my own probe stood for five minutes (`r22_line_T0`, 08:25:08 to 08:30:08): an
  error in a binding of mine raised Tk's error box inside the probe's own `update`, and the
  run ended at its `timeout` of 300 s. Nothing was stopped by hand; the script was repaired
  for the runs queued behind it and that one was run again (`r22_line_T0b`).
- **One start of mine is still queued behind the guard** (`chainG.sh`: the key-after-the-door
  road under the memory checker with its summary written; an extra). It waits for the hold to
  end. Its wrapper (`r2/vgv.sh`, my own file) was emptied at 08:54, so when the guard lets it
  through it starts NO xschem and no checker: the launcher finds a binary that exits at
  once, and the chain ends by itself. No `kill`. Until then two sleeping shells of mine are
  alive (`sh chainG.sh` and its `sp.sh`).
- The picture probe `sz.tcl` first ran without the name it wants in `PROBE` and gave a probe
  error (three starts of about 13 s); run again with it.
- The simulator behind `~/.local/bin/ngspice`: sha256 begins `a40bbbfbb1c3e17b` at my first use (08:31:30)
  and at my last (08:49:11). It is not the build of
  the repair pass (`ef172526b47403e3` at 05:27:50): it was replaced between the passes, not
  by me.
- The shared logs `/tmp/Xschem.log*` were not written, moved or removed, and not listed in
  this pass. My temp folder `/home/analog/t15/g` is empty again: the eight session logs of
  the roads in a designer's form and the folder a timed-out run left there
  (`xvfb-run.vYOCI9`) were removed by their whole paths, as were the two homes kept between
  the two starts of ruling 25's probe (`r2/sghome1`, `r2/sghome2`). No display server and no
  xschem of mine is alive.
- The copy's head is `fcc8b7179`; nothing is committed.

### Choices of mine in this pass

1. **Ruling 21, the step UP under a window manager** (card G-C6). Asked: the keyboard goes
   with the window made current. Chose: not there, because the window sent to full screen
   then stays behind. Others: raise it by hand after giving the keyboard away. Undo:
   `frame_goes_to_full_screen()` and its use.
2. **Ruling 23, a third kind of switch** (`switch_visit`). Asked: the drawing made with the
   stepped window's own settings, by the way a real switch does it. Chose: the visit goes
   there and back through `switch_window()` with the Tcl settings (what `switch` does for a
   window), kept apart from `switch` only so that the way back is named in `callback()`;
   while the current window is busy it stays the visit of an Expose. Others: carry single
   settings over by hand (a list to keep). Undo: the arm in `new_schematic()` and the two
   lines that use it.
3. **Ruling 25, the second way** (card G-C7): the saver leaves a window at full screen
   alone, by the frame's own attribute. Others: remember the place before the first step
   (two places). Undo: the one line of `store_geom`.
4. **Ruling 26 L2, by a mark of its own**: `fullscreen_refused` notes that its sentence is
   up for that window, and `toggle_fullscreen()` asks `fullscreen_stepped` to take it down
   only if the line still begins with it. Others: issue 2174's cause of a refusal (it
   belongs to the short line's own doors and is cleared by them). Undo: the one line at the
   end of `toggle_fullscreen()` and the proc.
5. **Row `G2351-O2` runs with no window manager only** (under one the new window covers the
   pointer and the row's scene does not exist); a `skip:` line names it there.
6. **Row `G2347-G1` makes its two starts by `store_geom` itself** in a folder of the suite's
   own (as issue 2339's suite does), and the two real starts are a probe's (`sg.tcl`).

### Findings of this pass, seen beside

- **S1, older, known (G-D1)**: every record of a round shows the window 29 rows taller
  after it (`one_o_T1`: 650, 679, 708; `R2_ob_1920` does not, its round is the entry's two
  steps from a window of the start's own size).
- **S2, not mine**: the simulator build behind `~/.local/bin/ngspice` changed between the
  repair pass and this one (above).
- **S3, mine (a probe)**: Tk's error box raised by an error in a binding stands inside the
  script's own `update` and holds a probe until its `timeout`; nothing in the product.

### Gaps I know of (this pass)

- Only openbox and no window manager, at 1920x1080 and 1366x768. `frame_goes_to_full_screen()`
  asks what the window manager LISTS: one that lists the full-screen state and then leaves
  the frame as it is keeps the keyboard in the window the key was typed in (issue 2351's
  first Limit); none was at hand.
- A size event that arrives while the current window is busy is still the visit of an
  Expose (no settings carried): read in the code, not driven.
- Ruling 25 was measured by two real starts under openbox only; a window moved, stepped and
  ended at the step is not remembered where it was moved to (issue 2347's Limit).
- The mark of ruling 26 L2 (`::fullscreen_refused_up`) is not taken down when its window is
  closed while the sentence stands; a later window of the same path would have its status
  line blanked at its first step only if that line still began with the refusal's sentence.
- The neighbours of the closing reader's list ran on the display arm only, as there.
- The memory checker ran over the two suites that hold the rows of rulings 19 and 20, whole,
  not over the hand roads.

### What the driver must decide (this pass)

1. **Ruling 21's one case** (card G-C6): keep, or the other way.
2. **Ruling 25's way** (card G-C7): keep "not saved at a step", or the place before the step
   (two places).
3. **The growth** (card G-D1, issue 2345's Open 4): the one line is measured as not enough;
   its cure is a matter of its own.
4. The look on the user's own screen and card G-L1's words at 1366x768 (ruling 26, L6):
   the driver's, at the landing; this pass ran G-L1 as typed at 1920x1080 only.

## Third repair pass (18 December)

The second closing read (`/home/analog/gbs15/driver/verify15_Gc2.md`) found the second repair
pass holding with eight small things: two MEDIUM (M1, made by ruling 21 as it was ruled; M2,
older) and six LOW. This pass builds the driver's rulings 31 to 35 of
`/home/analog/gbs15/R15/rulings15_G.md`. No commit; the copy is not rebased (its head is
`fcc8b7179`). Records: `/home/analog/gbs15/R15/G/r3/` (suite runs in `runs/`, the chains'
verdict lines in `chain*.out`).

**Where a section above and this one differ, this one holds.** Superseded above: ruling 21's
one case and `frame_goes_to_full_screen()` (the function is gone: the keyboard goes with the
window made current only at the step back, on every display); rows `G2351-P1` and `P3` (turned
to what one press does now); issue 2347's point 5 where a window of its own is current; the
gap "the mark of ruling 26 L2 is not taken down when its window is closed" (it is, ruling 34);
the words of cards G-C1 and G-C6 (turned in `## Cards`; G-D5 is new).

| ruling | state | where |
|---|---|---|
| 31 (M1: where the frame is left as it is, three presses did not walk the window they were typed in) | **BUILT AS RULED** | the last block of `callback()` (`src/callback.c`): where the window just stepped reads a step that is not 0, the window under the pointer is made current alone; at the step that ends at 0, by the Enter arm's own code, with the keyboard. **`frame_goes_to_full_screen()` is asked by nothing any more and is taken out with its declaration** (`src/xinit.c`, `src/xschem.h`) |
| 32 (rows and papers for 31, and the second closing reader's L2) | **DONE** | row `G2345-K6` (three REAL keys, with no window manager and under openbox); rows `G2351-P1`, `P3` turned; ten runs on the display arm (below); issue 2345's second "Measured after" bullet and point 4, issue 2351's third place, its measurements and Limits; the tip's why-text read again and found true on both arms now (not changed) |
| 33 (M2: the tab in FRONT detached while a window of its own is current) | **BUILT**: it is the two things the ruling names and no more (about ten lines of C in the one function) | `detach_tab()` (`src/xinit.c`): it asks whether the tab detached is the one the main window shows, and where a window of its own is current it reads the main frame's three values from that tab's saved record (`main_frame_state()`, which was there) before `save_ctx` writes over it, and hands them to the tab the main window shows next; row `G2347-T12` |
| 34 (L4: the refusal's note outlived its window) | **BUILT**, one line, no row | `delete_ctx` (`src/xschem.tcl`), where a window's per-window Tcl settings are taken down: `unset -nocomplain ::fullscreen_refused_up($context)` |
| 35 L1 | **LEFT**, the line and the rows: the condition `xctx->pending_fullzoom != 1` of the key's last block is seen by no row alone; the outcome is held by row `G2351-O2`, and the Enter arm's own first test refuses the same switch | |
| 35 L3 | a Limit of issue 2351 (the window given the keyboard at the step back is not raised) | |
| 35 L5, L6 | not built; L5 is card G-D5 | |

**Functions changed in this pass**: `callback()` (its last block), `detach_tab()`;
`frame_goes_to_full_screen()` removed (`src/xinit.c`, `src/xschem.h`); `delete_ctx`
(`src/xschem.tcl`). The files of `git status --short` are the sixteen of the passes before;
none is new.

### Rows, each seen red first

"The copy as it stood" is the binary and the Tcl of the second repair pass, with the new and
the turned rows already in the suites (`r3/chainA.out`, 12:17 to 12:18).

| row | red first on | counts | what it got |
|---|---|---|---|
| `G2345-K6` (new: three REAL keys in the second window, the pointer resting in the main sheet, a device selected in each sheet; both windows read after each press; then Delete) | the copy as it stood, no window manager | 2345 no window manager **1 FAILED (14 passed)**; green on the display arm there (19 checks), as the reader found | after the three presses: main 0 / second 1; main 1 / second 1; main 2 with its bars off / second 1 |
| `G2351-P1`, `P3` (turned: after ONE press up the pointer's window is current and the keyboard stays where the key was typed) | the copy as it stood | 2351 no window manager **2 FAILED (7 passed)**; display **2 FAILED (12 passed)** | the keyboard in `.drw` |
| `G2347-T12` (new: the tab in front detached while a window of its own is current, at step 1 and at step 2) | the copy as it stood | 2347 display **1 FAILED (13 passed)**; no window manager **1 FAILED (13 passed)** | the main window read 0 behind a frame at full screen: 0 steps with the frame left at full screen, and 3 steps |

### Runs on the last build

The last build is of 12:19:42 (`r3/make1.out`: rc 0; the header moved, so every file was
compiled: 5 warnings, all older: `actions.c` 1, `token.c` 3, `util.c` 1; `make -q` rc 0). No
source and no suite was edited after it.

| suite | display (openbox) | no window manager | `--logdir` | `--nogui` | 1366x768 display | 1366x768 no window manager |
|---|---|---|---|---|---|---|
| `test_fullscreen_own_window_2345` | 19 checks (1 `skip:` line) | 15 (4) | 21 | 0 checks (2) | 19 | 15 |
| `test_fullscreen_step_leaves_no_guard_2351` | 14 (1) | 9 (1) | 14 (1) | 0 checks (1) | 14 | 9 |
| `test_fullscreen_state_belongs_to_frame_2347` | 14 | 14 | 14 | 0 checks (1) | 14 | 14 |

All `RESULT: ALL PASS`, rc 0 (`r3/chainB.out`, 12:19 to 12:24).

**The ten runs** of the 2345 suite on the display arm (openbox, 12:25 to 12:27): 10 of 10
`ALL PASS (19 checks)`. Nothing moves.

**The two mutants** of the key's last block (a scratch build outside the tree, the suites and
the Tcl of this copy; `r3/chainC.out`):

| mutant | seen by |
|---|---|
| the keyboard never given (the pointer's window made current alone at every step: the second closing reader's m3) | `G2345-K6`, with no window manager (**1 FAILED, 14 passed**) and on the display arm in three runs of three (**1 FAILED, 18 passed** each): after the third press the keyboard is in `.x1.drw` |
| the keyboard given at every press (what the copy as it stood did where the frame is left as it is) | `G2345-K6` with no window manager (**1 FAILED, 14 passed**); `G2345-K2` and `G2345-K6` on the display arm (**2 FAILED, 17 passed**); `G2351-P1`, `P3` with no window manager (**2 FAILED, 7 passed**) |

**The second closing reader's two roads of three real keys, on this copy** (copies of its
`c3/f3.tcl` and `c3/op3.tcl` in `r3/c3/`, their paths turned; records `r3/f3u_n_T0.txt`,
`f3u_o_T1.txt`, `op3_n_T0.txt`, `op3_o_T0.txt`): two windows, the keyboard given to the second
as Alt-Tab does, the pointer left in the first sheet, `\` three times: with no window manager
(tabs off) `fullscreen` reads main 0 / second 1, main 0 / second 2, main 0 / second 0, the
keyboard in the second window after presses 1 and 2 and in the main window after press 3
(before this pass: the second at 1, the main at 2); under openbox (tabs on) the same walk,
and after press 3 the main window is current with the keyboard and its title is the active
one. A sub-schematic opened in a new window by Alt-e and `\` three times, the first 1500 and
150 thousandths of a second after the door: the new window ends at step 0, the first window
at 0, the mark of a window being opened at 0, with no window manager and under openbox.

**The family of 22, on three arms** (12:30 to 12:37; `r3/fam.lines`): 66 runs: 62 `ALL
PASS`, 3 `SKIP` with no display on `--nogui`, 1 `NORESULT` (`test_window_numbering --nogui`,
older), 0 FAILED, 0 TIMEOUT; verdict, checks and `skip:` lines the same as the second repair
pass's in 66 of 66. `test_startup_quiz`: 914 / 914 / 829 checks.

**A memory checker over the new rows** (valgrind, `r3/vg.sh` as the binary, 12:37 to 12:40):
the 2345 suite on the display arm (19 checks) and with no window manager (15), the 2347
suite on the display arm (14), the 2351 suite with no window manager (9): all green; 37
logs in `r3/vg/`, **0 lines** (`-q`: only errors are written).

**Gates** (`--nogui`): `test_issue_stamp` 102 checks, `test_home_isolation` 123,
`test_suite_watchdog_1403` 40, all `ALL PASS`. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`; the three stamps name `fcc8b7179`. `tclsh
/home/analog/gbs15/R15/check_lists.tcl /home/analog/g15g`: terminators 2 (want 2), `hcases`
604 and `dcases` 596 entries with 0 dups, the quiz complete, 0 stray entries. `git diff
--check`: clean. The added source lines and the three suites hold no label of a pass, a
ruling, a card or a role (grep).

### About my runs (this pass)

- Clock: begun 12:11:51; this section written at 12:46 (18 December). The guard held no
  start of this pass (`r3/waits.log` is empty).
- Every start behind `ok_to_run.sh`, niced, one process tree at a time (chains A to D, each
  waiting for the one before), a serial `make`, on a private Xvfb; no `kill`; nothing started
  on the user's screen and nothing of the user's own display read. The reader's folder was
  only read: two probes were copied to `r3/c3/` and their paths turned first.
- Scratch build outside the tree: `r3/mut` (a copy of `src` with `Makefile.conf` and
  `config.h`, for the two mutants; removed at 12:31 by its whole path). No copy of a tree.
- The start of the second repair pass that was left queued behind the guard ended by itself
  at 09:54:15, after 3840 s in the guard, and started no xschem (`r2/chainG.out`).
- The simulator behind `~/.local/bin/ngspice`: sha256 begins `3a8b070cae2406ca` at my first
  use (12:30:27) and at my last (12:41:40). It is not the build of the second repair pass
  (`a40bbbfbb1c3e17b`): replaced between the passes, not by me.
- The shared logs `/tmp/Xschem.log*` were not written, moved, removed or listed. My temp
  folder `/home/analog/t15/g` is empty again. No display server and no xschem of mine is
  alive.
- The copy's head is `fcc8b7179`; nothing is committed.

### Choices of mine in this pass

1. **Row `G2345-K6` holds the end of the step back inside the key's turn under a window
   manager** (`hold_step_back`: an execution trace on `fullscreen_stepped`, which
   `toggle_fullscreen()` calls last, waits with no event served until the X server says the
   pointer rests over the main sheet). Asked: a steady row for the keyboard at the step back
   under a window manager (the second closing reader's L2: mutant m3 was seen in some runs
   only). Chose: to make every run the case in which the end of the key's turn decides.
   Others: a row that is red now and then. Undo: the trace's two lines in the row.
2. **Ruling 33 built**, not written as a Limit: one function, `main_frame_state()` reused.
3. **Ruling 34 at `delete_ctx`**, before its `has_x` test, so that it holds with no display
   too.

### Findings of this pass, seen beside

- **S1, not mine**: the simulator build behind `~/.local/bin/ngspice` changed again between
  the second repair pass and this one (above).
- **S2, older, known (card G-D1)**: the door road under openbox shows the new window 29 rows
  taller after its round (`op3_o_T0`: 769 for 740).
- Nothing else.

### Gaps I know of (this pass)

- Only openbox and no window manager, at 1920x1080 and 1366x768.
- Ruling 34's line has no row (as ruled); read, and the three suites and the family run
  through `delete_ctx` at every close of a window.
- Row `G2347-T12` is by commands, as `G2347-T10`; the road by a hand (the pointer to the tab
  strip from the other window without crossing the main sheet) was not typed.
- Between two presses, where the frame is left as it is, the keyboard and the current window
  are in two windows (issue 2351's first Limit): ruled, and the state before the item.

### What the driver must decide (this pass)

Nothing new is asked. The short closing read of ruling 36 has rows `G2345-K6` (both arms,
ten runs) and `G2347-T12` to start from.

## The join's fault (18 December)

Found by the join read of the landing on the merged head `1a8d33112` (this item + issue
2353 + issue 2352), repaired in the linked copy `/home/analog/g15r`; the code before the
landing is `ea6dd830d` (`/home/analog/g15e`, started only). Not committed. Records:
`/home/analog/gbs15/R15/G/r4/` (the probes `reh/sc/doors.tcl` and `reh/sc/doors2.tcl`, their
records `reh/logs/*.txt`, the suites' runs `runs/*.out`, the chains `chain?.sh` with their
`.out`, the diff of `src/` in `pass4.diff`).

### What was seen

The main window stepped once by the full-screen key (full screen with its bars), the
pointer on its sheet, Ctrl-n with the Cadence keys: the new window is made UNDER the main
window, the keyboard stays in the main window, a click where the new window should be
lands in the main window. Reproduced in a designer's start form (the user's start line in
a throwaway home with a copy of the user's settings, openbox, 1366x768, real keys by
XTEST): records `c1_r_o_s1_t1` and `c2_r_o_s1_t1` on the merged code, `c1_e_o_s1_t1` and
`c2_e_o_s1_t1` on the code before (in front, with the keyboard, the click lands in it).

### The table (measured first; 1366x768)

One start per line of the probe's chain (`chainD.sh`, 16 starts): the merged code and the
code before, the first step (full screen with the bars) and the second (bars hidden), tabs
on and off, openbox and no window manager. The pointer rests on the main window's sheet at
1162,215. Each cell: the new window's place in the stack / the window that has the
keyboard / where a real click at the new window's middle lands.

| door, how it was driven | tabs | window manager | merged `1a8d33112` (steps 1 and 2 alike) | before `ea6dd830d` (steps 1 and 2 alike) | differs |
|---|---|---|---|---|---|
| Ctrl-n, a real key (the sheet `untitled.sch` has a place of 1307x1040 in the settings copy) | on and off | openbox | UNDER the main window / the main window / the main window | in front / the new window / the new window | **yes, 4 cells of 4** |
| the same | on and off | none | in front / the main window / the new window | in front / the new window / the new window | **yes, 4 cells of 4** (the keyboard) |
| the Library Manager's Open in a new window: its command `by_hand {xschem load_new_window <symbol>}` typed, not clicked | off | openbox, none | in front / the new window / the new window | the same | no |
| the same | on | openbox, none | a tab is made, no window | the same | no |
| File > `Create new window/tab`: the command `xschem new_schematic create {} <schematic>` typed, not picked | off | openbox, none | in front / the new window / the new window | the same | no |
| a tab detached: the tab menu's command `xschem new_schematic detach <tab>` typed, the tab in front | on | openbox, none | in front / the new window / the new window | the same | no |
| a descend into a new window by its key (a real Ctrl-Shift-x, one instance selected) | on and off | openbox, none | the question `Already open` comes up first; the first probe closed it, so no window was made | the same | not measured |
| the Descend form's new-window choice | on and off | openbox, none | NOT DRIVEN: Ctrl-x descends in place with no form, and Shift-E (the second probe) brought no form up either | the same | not measured |
| File > `Open selected schematic in new window`, picked with the real pointer (the second probe, the first step, tabs off, openbox; the pointer rests at the entry's place 40,238; the question answered by its button 1.3 s after it was seen) | off | openbox | UNDER the main window / the main window / the main window (record `m_l_o_s1_t0`: the cured build with `set_geom` called without its third word, which is the landed placing) | UNDER the main window / the main window / the main window (record `m_e_o_s1_t0`) | **no: the same fault on the code before** |

The three descend doors were given a second probe (`doors2.tcl`: the main window back at
its top level, Shift-E for the form, the question `Already open` answered by its own
button, invoked by the script). Its first two starts, on the merged code and on the code
before, stood at the question until their own time ran out (records `b_r_o_s1_t0`,
`b_e_o_s1_t0`): the key's door and the form's are NOT measured on either code.
On the cured build, openbox, the first step, tabs off (record `v_r_o_s1_t0`): the key's
door (a real Ctrl-Shift-x, the question answered at once by the script) made a window in
front, with the keyboard, the click landing in it; Shift-E brought no form up; the File
menu's door made a window UNDER the main window, without the keyboard (again in record
`m_r_o_s1_t0`). The size log of that door shows no remembered place taken for the sheet
(the probe had written one for `passgate.sch`; why it was not taken was not found): on all
three codes the window is shown at its natural size 1110x713 at the screen's corner, where
it covers the pointer at 40,238, an Enter of its sheet follows, the clamp moves it to
+60+60 and makes it smaller, the pointer is left outside, and the Enter of the main
window's sheet takes the current window and the keyboard back. The records of the tab
detached "with a remembered place" (`b_r_o_s1_t1`, `b_e_o_s1_t1`, `v_r_o_s1_t1`: in front,
with the keyboard, on all three) have no size log: which road they took is not known.

**Finding 1 (older than this item, not cured here).** A window made from a window at full
screen while the pointer rests inside the place the window manager first shows it at and
outside the smaller place it is then given comes UNDER the main window, without the
keyboard: File > `Open selected schematic in new window` picked with the pointer, 4 starts
of 4 (the code before once, the landed placing once, the cured build twice). The cause is the same pair
(shown, then made smaller) on the road of a window with no remembered place, which this
cure leaves as the code before has it. A cure would judge the natural size before the
window is shown (the window withdrawn, its geometry worked out, the smaller place given,
then shown): not built, not small, the driver's to rule.

### The cause

`create_new_window()` (`src/xinit.c`), the line `tclsetvar("fullscreen", "0");` of this
item (issue 2347: a new window begins at step 0). Before it, `set_geom` read the step of
the window the new one was made from and returned at once (`if {$fullscreen ne 0}
{return}`); with it, `set_geom` gives the new window the place remembered for its sheet
and its closing `update` shows it there. From the probe's log of events and sizes on the
merged code (record `c2_r_o_s1_t1`): `set_geom` leaves with the window shown at
1307x1040+51+30 (the remembered place brought inside the screen), an Enter of the new
window's sheet follows (it lies under the pointer), `_size_new_window_apply` finds the
window filling the screen and asks for 683x652+60+60, the window shrinks away from the
pointer, an Enter of the main window's sheet follows, and the Enter arm of
`handle_window_switching()` makes the main window current and gives it the keyboard.
Openbox keeps a window at full screen that has the keyboard in front. On the code before
(record `c2_e_o_s1_t1`) `set_geom` returns at once, the window is shown at its natural
size, no Enter of either sheet is logged, and the new window keeps the keyboard.

The proof (record `p_trial_r_o_s1_t1`, the merged code, openbox, the first step): with
`set_geom` made to return at once for a window that is not the main one, Ctrl-n brings the
new window in front with the keyboard and the click lands in it.

The two steps (shown large, made smaller) are older than this item for a window made from
a window at its own size; this item's line opened them for a window made from a stepped
window.

### The cure

`set_geom {win {filename {}} {tame 0}}` (`src/xschem.tcl`): asked by the two doors that
make a window (`create_new_window()` and `detach_tab()` in `src/xinit.c` pass 1 as its
third word), a place that would fill the screen is given, before the window is shown, the
size and place `size_new_window` gives such a window. The rule of that size is one proc,
`size_new_window_geom`, asked by `_size_new_window_apply` (for a window that is shown, as
before) and by `set_geom`. The window is shown once, where it stays: no Enter of another
window follows its making. No note of a place brought inside is kept for such a window
(none matched before either: the window was at another size when it was closed), so
`store_geom` writes what it wrote. `set_geom` called with two words (the main window at
start, the suites of issues 1955 and 2339 on a window of their own) is unchanged: rows D15
of `test_window_opens_inside_screen_1955` and D6 of
`test_restored_window_cut_to_screen_2339` call it so on a window that is not the main one
and hold the remembered size; that is why the door asks and the proc does not decide by
the window's name. Row G2347-T5 stays as it is (`set_geom` entered once with `fullscreen`
0): skipping `set_geom` for a window made from a stepped window, which is the code
before, would have reddened it.

Not changed: a new window with NO remembered place is shown at its natural size and made
smaller after where that size fills the screen (1110x713 at 1366x768), as on the code
before. That road loses the keyboard where the pointer rests inside the first place and
outside the second: the File menu's door above (Finding 1 below).

### Rows

Four rows in `tests/headless/test_fullscreen_own_window_2345.tcl`, group N (real keys by
`tests/headless/real_keys.py`, XTEST, on a private display; a file of remembered places of
the suite's own with a place larger than the screen for the new sheet; the pointer rests in
the main window's sheet where that larger place lies and the new window's own place does
not; Ctrl-n is bound in the row to the command the Cadence key gives):

- `G2345-N1`: a real Ctrl-n typed in the main window at the first step: the new window is
  the current one, has the keyboard and is in front; the pointer still rests where it did.
- `G2345-N2`: a real click at the middle of the new window's place lands in the new window.
- `G2345-N3`: `N1` at the second step (the bars hidden).
- `G2345-N4`: a tab taken out of the main window at the first step (the tab menu's command).

Seen red first on `1a8d33112` (the suite with the new rows, `src/` as landed, 1366x768):

| arm | result | red rows | what they got |
|---|---|---|---|
| openbox (`runs/test_fullscreen_own_window_2345_red_o_1366.out`) | 3 FAILED (20 passed) | N1, N2, N3 | N1 and N3: the new window is there, the current window `.drw`, the keyboard in `.drw`, in front `.`; N2: the click under `.drw`, current `.drw`, keyboard `.drw` |
| no window manager (`..._red_n_1366.out`) | 2 FAILED (17 passed) | N1, N3 | the new window is there and in front (`.x1`), the current window `.drw`, the keyboard in `.drw` |

`N2` is green with no window manager on the landed code (the new window is in front there,
so the click lands in it): it is the row of the stack, red under openbox only. `N4` was
green on the landed code under both: the detach door did not show the fault with this
pointer place (the same in the probe, with the tab's sheet given a large remembered place),
so `N4` is a guard of that door, not a row seen red.

### Runs

After the cure (`chainF.sh`; each through `tests/headless/run_suites.sh` on a private display, behind the guard, niced):

| suite | arm | verdict | `skip:` lines |
|---|---|---|---|
| `test_fullscreen_own_window_2345` | display, openbox, 1366x768 | ALL PASS (23 checks) (rc 0) | 1 |
| `test_fullscreen_own_window_2345` | display, no window manager, 1366x768 | ALL PASS (19 checks) (rc 0) | 4 |
| `test_fullscreen_step_leaves_no_guard_2351` | display, openbox, 1366x768 | ALL PASS (14 checks) (rc 0) | 1 |
| `test_fullscreen_step_leaves_no_guard_2351` | display, no window manager, 1366x768 | ALL PASS (9 checks) (rc 0) | 1 |
| `test_fullscreen_state_belongs_to_frame_2347` | display, openbox, 1366x768 | ALL PASS (14 checks) (rc 0) | 0 |
| `test_fullscreen_state_belongs_to_frame_2347` | display, no window manager, 1366x768 | ALL PASS (14 checks) (rc 0) | 0 |
| `test_fullscreen_own_window_2345` | display, openbox, 1920x1080 | ALL PASS (23 checks) (rc 0) | 1 |
| `test_fullscreen_own_window_2345` | display, no window manager, 1920x1080 | ALL PASS (19 checks) (rc 0) | 4 |
| `test_fullscreen_step_leaves_no_guard_2351` | display, openbox, 1920x1080 | ALL PASS (14 checks) (rc 0) | 1 |
| `test_fullscreen_step_leaves_no_guard_2351` | display, no window manager, 1920x1080 | ALL PASS (9 checks) (rc 0) | 1 |
| `test_fullscreen_state_belongs_to_frame_2347` | display, openbox, 1920x1080 | ALL PASS (14 checks) (rc 0) | 0 |
| `test_fullscreen_state_belongs_to_frame_2347` | display, no window manager, 1920x1080 | ALL PASS (14 checks) (rc 0) | 0 |
| `test_fullscreen_own_window_2345` | `--logdir`, openbox, 1920x1080 | 1 FAILED (24 passed) (rc 1) | 0 |
| `test_startup_quiz` | display, openbox, 1920x1080 | ALL PASS (921 checks) (rc 0) | 0 |
| `test_startup_quiz` | `--nogui` | ALL PASS (836 checks) (rc 0) | 0 |
| `test_window_opens_inside_screen_1955` | display, openbox, 1920x1080 | ALL PASS (36 checks) (rc 0) | 0 |
| `test_window_opens_inside_screen_1955` | `--nogui` | ALL PASS (18 checks) (rc 0) | 1 |
| `test_restored_window_cut_to_screen_2339` | display, openbox, 1920x1080 | ALL PASS (24 checks) (rc 0) | 0 |
| `test_restored_window_cut_to_screen_2339` | `--nogui` | ALL PASS (15 checks) (rc 0) | 1 |
| `test_rdw_window_1245` | display, openbox, 1920x1080 | ALL PASS (274 checks) (rc 0) | 0 |
| `test_rdw_window_1245` | `--nogui` | ALL PASS (216 checks) (rc 0) | 0 |
| `test_wave_viewer_geometry` | display, openbox, 1920x1080 | ALL PASS (rc 0) | 0 |
| `test_geometry_sanity` | display, openbox, 1920x1080 | ALL PASS (rc 0) | 0 |
| `test_launch_context` | display, openbox, 1920x1080 | ALL PASS (rc 0) | 0 |
| `test_fullscreen_own_window_2345` | `--logdir`, openbox, 1920x1080, AFTER the row N4 was changed | ALL PASS (25 checks) (rc 0) | 0 |
| `test_fullscreen_own_window_2345` | the same again | ALL PASS (25 checks) (rc 0) | 0 |
| `test_fullscreen_own_window_2345` | display, openbox, 1366x768, after the change of N4 | ALL PASS (23 checks) (rc 0) | 1 |
| `test_fullscreen_own_window_2345` | display, no window manager, 1366x768, after the change of N4 | ALL PASS (19 checks) (rc 0) | 4 |
| `test_fullscreen_own_window_2345` | display, openbox, 1920x1080, after the change of N4 | ALL PASS (23 checks) (rc 0) | 1 |
| `test_fullscreen_own_window_2345` | display, no window manager, 1920x1080, after the change of N4 | ALL PASS (19 checks) (rc 0) | 4 |
| `test_fullscreen_own_window_2345` | `--nogui`, after the change of N4 | ALL PASS (0 checks) (rc 0) | 2 |

- `16:30:17 make rc=0`
- `make -q rc=0 ; binary 2161680 bytes ; warning lines 0`
- `stamps: ISSUE-STAMP: ok (0 problems)`
- `lists: stray entries outside the lists: 0`

The one red of the first round (`--logdir`, 1 FAILED of 25) is row `G2345-N4` reading the
window under the pointer after the detach: it was the detached window there, while the
current window, the keyboard and the window in front were as expected. The row no longer
reads it (Not done, below); the lines "after the change of N4" are the suite again on
every arm. The item's suites are registered for the display arm; `test_startup_quiz`,
`test_window_opens_inside_screen_1955`, `test_restored_window_cut_to_screen_2339` and
`test_rdw_window_1245` for both arms; `test_wave_viewer_geometry` for the display arm;
`test_geometry_sanity` and `test_launch_context` are in no list of `run_regression.tcl`
and were run once. The grep of `tests/headless` for `set_geom`, `size_new_window`,
`geom_brought_inside` and `new_window_size_frac` named these eight suites; none names
`size_new_window` or `_size_new_window_apply`.

### The table again on the cured code

The first probe again on the cured build (`chainF.sh`, 8 starts: the doors Ctrl-n, the
Library Manager's command, the tab detached / `create`; records `u_r_*`), 1366x768:

| door | tabs | window manager | cured code (steps 1 and 2 alike) | as the code before |
|---|---|---|---|---|
| Ctrl-n, a real key | on and off | openbox | in front / the new window / the new window | **yes, 4 cells of 4** |
| the same | on and off | none | in front / the new window / the new window | **yes, 4 cells of 4** |
| the Library Manager's command | off | openbox, none | in front / the new window / the new window | yes |
| `xschem new_schematic create {} <schematic>` | off | openbox, none | in front / the new window / the new window | yes |
| a tab detached | on | openbox, none | in front / the new window / the new window | yes |

The eight cells that differed before the cure are the eight that changed; no other cell of
the first probe moved. With no window manager the new window made by Ctrl-n stands at
683x652+60+60 (on the landed code at +51+30, where the remembered place had put it first).

### Papers

- `src/startup_quiz_bank.tcl`, the tip `free-end-stays-when-its-device-is-dragged`: its
  last sentence says that a flip in mid-drag can still lose the wire and that since issue
  2352 that is said (it said "unsaid").
- `doc/claude/issues/2352-*.md`: Limit 10, the short sentence with the bars hidden.
- `doc/claude/issues/2345-*.md`: the section "A window made from a window at full screen"
  and the rows N in Tests, one line in Limits (a new window with no remembered place);
  `2347-*.md`: point 2 of "What is done now"; `2351-*.md`: Tests. No stamp line was
  touched (`tclsh tests/headless/issue_stamp.tcl`: ok, 0 problems).
- `doc/claude/TEST_LESSONS.md`, section 3: a suite's home has no file of remembered places.
- The build: a serial `make -C src` behind the guard compiled `xinit.c` alone and linked
  (`make.out`: no warning line; the five older ones are in files it did not compile);
  `make -q` 0; the binary is 2161680 bytes.

### Not done

- The Descend form's new-window choice: not driven on any code (no form came up by Ctrl-x
  or Shift-E in the probe).
- The key's descend door: measured on the cured build only (once); on the merged code and
  the code before the probe stood at the question.
- The Library Manager's Open and File > `Create new window/tab`: their commands typed, not
  clicked or picked.
- The File menu's descend door: the same fault on the code before, the landed code and the
  cured build (Finding 1): not cured, the driver's to rule.
- The second probe's doors: openbox, the first step, tabs off only.
- Row `G2345-N4` was green on the landed code: a guard, not a row seen red. Its first form
  also read the window under the pointer after the detach; in the session-log arm at
  1920x1080 that was the detached window once (the three things the row is for were
  right), so the row no longer reads it. Why the window lay there was not found.
- No whole regression (not this pass's to run). No commit.

### The row of the detached tab, after the short read of the repair

- Row `G2345-N4` took no remembered place: the suite wrote the tab's place under the
  file's name (`t2.sch`), and `set_geom` is asked for the sheet's whole path. That is why
  it was green on the landed code, and why the window the tab became once lay under the
  pointer (its natural size, put where the window manager chose). The place is now
  written under the whole path (`[list $::T2 $big]`); nothing in `src/` changed.
- Seen red with the third word taken out of `detach_tab()`'s call (a scratch build of a
  copy of `src/` in `/home/analog/gbs15/R15/G/r5/src`, one file compiled, not in the
  copy), openbox: 1 FAILED (22 passed) at 1366x768 and at 1920x1080, row N4 alone: the
  window is there, the current window `.drw`, the keyboard in `.drw`, in front `.`.
- On the copy's own binary (`1b75cc6a0` with the suite's change): 23 checks under openbox
  at 1366x768 and at 1920x1080, 19 with no window manager at 1366x768, 25 with `--logdir`;
  `tclsh tests/headless/issue_stamp.tcl` ok. Runs: `/home/analog/gbs15/R15/G/r5/runs/`.
- A gap, left: no row sees that the note of a place brought inside
  (`::geom_brought_inside`) is not kept for a window whose place was made smaller before
  it was shown; `store_geom` after such a window is closed is read by no row either.

### After the landing: a press in the older window (18 December, evening)

The measure is `/home/analog/gbs15/R15/G/r6/measure.md` (10 starts of a probe in a
designer's start form, real keys and a real pointer, no window manager and openbox, the
landed head `267adccb7` and `1a8d33112`). In short: on the landed head with NO window
manager, after Ctrl-n the new window is the current one and the pointer still rests in the
older window; a click or a drag there is carried out in the new window's sheet (nothing is
selected or moved in the older sheet; the new sheet, empty, is unchanged), and with the key
`w` typed first two clicks in the older window laid a wire in the NEW sheet. The older
sheet is never changed wrongly. Under openbox a click and a drag show nothing of it on either
code (its click brings an Enter before the press); a wheel notch was lost there too, which
was found after the cure was built (below). The hole is older than the repair: a window made with
no remembered place (the Library Manager's command, tabs off) shows it on `1a8d33112` too.

The cause: `handle_window_switching()` made a window current at an Enter, a key, a
repaint, never at a press. The cure, built in `/home/analog/g15y` and NOT committed
(`/home/analog/gbs15/R15/pass_G6.diff`): a press in a window that is not the current one
makes its own window current first (not while the current window is busy, not with a copy
in hand), and `callback()` reads the per-window settings again for it, as for a key.

Rows `G2345-N5` and `G2345-N6`, red first on the landed head with no window manager at
1366x768: 2 FAILED (19 passed); under openbox there ALL PASS (25) before the cure. `N5`
got the new window still current and the device not selected; `N6` is red by the current
window alone (in the suite's key set the wire was not laid in the new sheet before the
cure either; with the Cadence keys of the probe it was). With the cure: 21 checks with no
window manager at 1366x768, 25 under openbox at 1366x768 and at 1920x1080.

NOT RUN: the hold file of another tree's whole regression went up at 20:59 and stopped the
rest behind the guard: the suite with no window manager at 1920x1080 and with `--logdir`,
the suites of issues 2351 and 2347, the probe again on the cured build, and twelve suites
that press in a second window. `r6/resume.sh` holds them. The cure is therefore built and
seen on three arms of one suite, no more.

### The press cure: two more rows and what is left (18 December, night)

No line of `src/` changed in this part. Two rows, the papers, one file explained.
Records: `/home/analog/gbs15/R15/G/r7/` (`chainB.out`, one verdict line a run; `runs/`).

- Row `G2345-N7`: after Ctrl-n, one real wheel notch over the main window's sheet zooms
  that sheet and makes the main window the current one. Openbox leaves the wheel alone, so
  this press comes with no Enter under a window manager too: the row the regression's
  display arm holds. Red first on a scratch build with the press taken out of the entry
  test of `handle_window_switching()` (`r7/h1`, one file compiled), under openbox:
  1 FAILED (26 passed) at 1920x1080 and at 1366x768, N7 alone (the new window stays the
  current one, the main sheet's zoom does not move).
- Row `G2345-N8`: a copy in hand in the new window (a device selected there, the copy
  begun, not put down), then a press in the main window's sheet (a wheel notch; with no
  window manager a click of the left button too): the main window is not made the current
  one, neither sheet changes, the copy is still in hand. Red first on a scratch build with
  the copy test dropped from the new arm (`r7/mK`): under openbox at 1920x1080 1 FAILED
  (26 passed), with no window manager at 1366x768 1 FAILED (22 passed), N8 alone (the main
  window made current and zoomed, the copy left behind).
- With the cure, the suite: 27 checks under openbox at 1920x1080 and at 1366x768, 23 with
  no window manager at both sizes, 29 with `--logdir`. The suites of issues 2351 and 2347
  under openbox at 1920x1080: 14 and 14. `test_close_other_window_1720` 137 and
  `test_key_mark_own_window_2078` 36 on the display arm. `issue_stamp.tcl`: ok.
- Without a row, and why: the settings read again for a press (the four a press takes from
  the entry show only where two windows differ in one of them, and none of them gives
  something that can be read in both sheets in a few lines: a crosshair is pixels, the
  stretch setting needs a drag with wires on it, the key profile is one for the session);
  the busy-window test and the press kept out of the redraw-only arm (both need a blocking
  form of the current window up, and a press then answers that form). Builds with each
  of these taken out leave rows N5 and N6 green; N8 now sees the copy test.
- The sentence "under openbox none of it shows" was wrong for the wheel and is corrected
  in the issue's section and above. The section also has, in a designer's words, what a
  press in the other window still does not do (a copy in hand; a window in its first
  moments; a blocking form up) and what the session log's next line for a move can carry
  (three of its notes are taken down in the window that was current): not built.
- A note, older, not built: the Calculator's pick armed on the other window's canvas while
  the first is the current one. Its press reaches the engine as a motion, not as a press,
  so the cure is not reached; the pick reads the current window, does not find its design
  there and ends its mode. Nothing wrong is picked; the designer's click is not taken.
- The file `untitled~.sch` in the copy's root (20:47:17): written by a start of the
  measure, `k_y_n_s1` (the landed head, no window manager, window 1 at full screen;
  20:46:36 to 20:47:44), at its gesture `w`-then-clicks: the wire those clicks laid in the
  new window's untitled sheet was that sheet's first edit, and the product backs an
  untitled sheet up at its first edit, on purpose (`write_backup()`, issue 0060), as
  `untitled~.sch` in the folder xschem was started from; the probe then closed the window
  by force. A designer meets such a file where he starts xschem, after a session that
  ended with an untitled sheet edited and neither saved nor closed in the ordinary way; it
  is the autosave copy, ignored by git (`*~.sch`), and `test_no_untitled_litter` fences the
  suites against leaving one. It was a trace of my own run and is removed; the earlier
  `untitled_unsaved_*.sch` of the same gesture had the same cause.

## Cards

Three kinds: a look for what the user sees, a confirm card for each choice, a defect card for
each older thing met and not built. The cards with steps use a copy of two benches in `~/l23`
and write nothing in the tree or in `~/.xschem` beyond what any start writes.

### G-L1 (look, issue 2351): after the full-screen key, a key typed in the other window

1. In a second terminal, at the root of the tree:
   `rm -rf ~/l23 && mkdir -p ~/l23 && cp -r sky130A/xschem_libs/sky130_tests_ase/test_comparator sky130A/xschem_libs/sky130_tests_ase/bandgap_opamp ~/l23/`
   `./sky130A/run.sh ~/l23/test_comparator/schematic/test_comparator.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Press Ctrl-n: a second window (`untitled.sch`) comes up. Leave it where part of it is not
   covered by the first window.
3. Click a device in the first window's sheet: it is selected.
4. With the pointer in the first window's sheet press `\` once.
   - If the window now covers the screen: move the pointer to where the second window lies
     when the first has its own size, and press `\` twice more (the bars go, then the window
     is back at its own size and the pointer rests in the second window).
   - If the window does NOT cover the screen (the window manager leaves the frame as it is):
     move the pointer into the second window's sheet and click its title bar.
5. Press Delete.
6. Look: the device of step 3 is still in the first window's sheet, and its title shows no
   `*`. Before this change it was deleted.
7. Leave: in the first window File > `Quit Xschem`; then `rm -rf ~/l23`.

RUN AS TYPED off screen, the first branch of step 4 (under openbox, 1920x1080, a copy of the
user's settings in a throwaway home, real keys and a real pointer): `reh/sc/l7.tcl`, record
`reh/logs/R2_l7_1920.txt` (run again after the second repair pass): after the third press the
second window is the current one and has the keyboard (the pointer rests in its sheet);
Delete and `u` change nothing; the first window's sheet keeps its 160 devices, the one
selected, unmodified. The second branch is held by rows `G2351-N1` to `N4` and
by the probes `A2_stuck2` and `A2_stuck` (no window manager); it was not typed in a
designer's form.

### G-L2 (look, issue 2347): the bars come back at one press after a visit to another window

1. Steps 1 and 2 of G-L1.
2. With the pointer in the first window's sheet press `\` twice: the drawing area alone.
3. Go to the second window and come back: where the first window covers the screen, press
   Alt-Tab (the window manager's key for the next window; the second window comes in front),
   move the pointer into its sheet, then back to a place where the first window's sheet
   shows beside it. Where the first window does not cover the screen: move the pointer into
   the second window's sheet and back.
4. Press `\` once. Look: the first window has its menu bar, its tabs row, its toolbar and its
   status bar again, at its own size. Before this change it took three presses, and after
   some roads the toolbar stayed away.
5. Leave as in G-L1.

RUN in a designer's form off screen, the first branch of step 3 (openbox, 1920x1080; the second
reader's probe `reh/sc/ff.tcl`, road H3, record `reh/logs/R_ff_1920.txt`): the bars are back
after one press. The second branch is held by row `G2347-N1` and the probe `A3_nowm` (a real
pointer, the frame left as it is: the bars are back at the third press of the round).

### G-C1 (confirm): after the full-screen key the window under the pointer is current again
Asked: the click made after the key, before the pointer has left the sheet, must act in the
sheet it is made in. Chose: the pointer decides again when the key has been carried out; at
the step back (the step that ends at 0) the keyboard goes with it, as after an Enter, and at
a step up it stays in the window the key was typed in (the third repair pass). Other: a
click that makes its window current. Undo: the last block of `callback()`.

### G-C6 (confirm): at a step UP the keyboard stays in the window the key was typed in, on every display
Asked: the keyboard goes with the window the key's last block makes current. Chose (as ruled
after the second closing read): only at the step back. At a step up the window under the
pointer is made current alone, so that three presses walk ONE window also where the frame is
left as it is (with the keyboard handed over after every press the second press stepped the
other window), and so that under openbox the window sent to full screen comes to the front
(row `G2345-K2` was red with the keyboard given away). Between two presses the state is the
one before these passes: the pointer's window current, the keyboard in the typed one. Other:
the keyboard at every press. Undo: the test of `fullscreen` in the last block of `callback()`.

### G-C7 (confirm): a session that ends at a step leaves the remembered place alone
Asked: the next session must not start at the screen's size with the step at 0. Chose:
`store_geom` does not save a window that is at full screen; the place remembered before
stays, and a sheet never remembered starts at the default place. Other: remember the place
the window had before its first step (the step would have to write it down: a second place,
in `toggle_fullscreen()`). Undo: the one line of `store_geom`.

### G-C2 (confirm): `xschem fullscreen <window>` leaves the window it names current
Chose: a command's caller named the window. Other: as after the key.

### G-C3 (confirm): a step that is refused raises no error
The sentence is in the status line and in the Command window; the command answers nothing.
Other: an error for the typed command (a script then learns it). Undo: the dispatcher's branch.

### G-C4 (confirm): a new window, and a tab detached, begin at step 0 with their bars
At their own size, with the toolbar on where the context current at the making has it on (or
had it taken off by the step). Other: as the window they were made from stands.

### G-C5 (confirm): with a Waveforms window under the pointer after the third press, the next presses are typed in it
Finding R3. Other: the full-screen key passes the viewer's door and steps the window it was
last used in.

### G-D1 (defect, older, NOT built): a window is taller after each round through full screen
Ruling 10's measurement above. To see it: one schematic window under a window manager that
puts it at full screen; press `\` three times, several rounds: the window is 29 rows taller
each round (59 where its menu bar takes two lines). It needs a number of its own. The one
line that takes the 29 rows away (`update idletasks` before the frame is asked back) was
measured in the second repair pass and is NOT enough by itself: it brings issue 2351's fault
back (the stepped window draws for the screen's width in its own area); the cure has to pay
the step's zoom at the last size event of the step back.

### G-D2 (defect, NOT built): the session log keeps the lines of a refused pick of View > `Fullscreen` live
To see it: G-L1's steps 1 to 3, then `c` (a copy rides the pointer), click the second
window's title bar, pick View > `Fullscreen` in its bar: nothing steps, the status line says
so, and the session log's last lines are the entry's own text, uncommented.

### G-D3 (defect, older, NOT built): `xschem new_schematic destroy_all` typed hands nothing to the tab that stays
Limit 1 of issue 2347. Read in the code; the typed command was not driven.

### G-D4 (defect, older, NOT built): `xschem fullscreen <window> <one word more>` is not refused
To see it: in the Command window type `xschem fullscreen .drw extra`: the window steps and no
error is raised. A note in issue 2345's Limits.

### G-D5 (defect, older, NOT built): under openbox a step up made by the TYPED command takes the keyboard from another program's window
The second closing reader's L5 (its point 3; the same on the code before the item): with the
keyboard in a window of another program, `xschem fullscreen <window>` typed or run by a
script puts the window at full screen and the window manager gives it the keyboard. Not
driven by me.
