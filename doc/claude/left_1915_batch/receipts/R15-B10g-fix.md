# R15-B10g: in a busy window the tab menu's `Close tab` on a tab that is not in front closes nothing and says why (issue 2381)

Built on 26 December 2026 on `5c4b0a0c4`. Issue file:
`doc/claude/issues/2381-in-a-busy-window-the-tab-menus-close-tab-on-a-tab-that-is-not-in-front-closes-nothing.md`.
Suite: `tests/headless/test_tab_menu_close_in_a_busy_window_2381.tcl` (registered in both lists).

Procs changed: `tab_ctx_cmd` (its `close` arm and its `netlist` arm, one line each).
Procs added: `tab_busy_say`. No C function was changed.

## What a designer saw before

Two tabs, `tb.sch` in front and `t2.sch` beside it, each with an unsaved wire; the property
form of the wire of the tab in front open (`Edit Wire properties`); a right click on the tab
of `t2.sch`, `Close tab`. Measured first on the code before, on a private display, the right
click and the click by the X server's own pointer (`tests/headless/real_keys.py`):

| the box's answer | what the box named | what closed | on disk | the form |
|---|---|---|---|---|
| `OK` | `tb.sch: UNSAVED data: want to exit?` (the sheet IN FRONT) | the tab of `tb.sch`, its unsaved wire with it | nothing written | still up, over `t2.sch` |
| `Cancel` | the same | nothing | nothing written | still up |

The log of the `OK` case got `xschem new_schematic switch .drw tb.sch` and `xschem exit
force`. The same was measured with the form brought up by a real click on the wire and the
real key `q` (the keyboard was in the drawing area): the same close of the tab in front.

The cause, by proc name: `tab_ctx_cmd` asks for a look at the tab of its menu (`xschem
new_schematic switch <tab> {} 0`). A window with a command under way does not change its tab
(`switch_tab()`, its first test). The `close` arm went on to `xschem exit`, which acts on
the tab in front. The `netlist` arm went on the same way and showed the netlist of the tab
in front.

## What changed

- `tab_ctx_cmd`, `close` arm: after the look, where the asked tab is not the current one,
  `tab_busy_say close <file>` and return: nothing asked, nothing closed, no line logged.
- `tab_ctx_cmd`, `netlist` arm: the same test, `tab_busy_say netlist <file>` and return.
- `tab_busy_say {what f}`: the two sentences, each whole in the Command window and short in
  the status line, in the form of `tab_save_busy_say` (issue 2344).
- A tip-of-the-day question `tab-menu-close-in-a-busy-window` under the topic `A tab's menu`
  (the topic held one question).
- Issue 2344's file: three notes "(Since issue 2381 ...)" at its limit, at the limit about
  `Edit netlist` and at entry 3 of its open list. Its stamp is as it was.

The sentences as the product prints them are in the issue file, copied from a run.

## Every entry of the tab's menu in a busy window

Measured on the code before by script (the window marked busy as a point of a campaign marks
it), on a tab that is not in front. The table is in the issue file. Two entries acted on the
tab in front in the place of the tab asked: `Close tab` and `Edit netlist`; both are cured
the same way. Two things are listed and not changed: `Open symbol` / `Open schematic` where
the view is in a tab already brings nothing in front and says nothing; the menu of a
symbol's tab offers the entries of the kind of the tab in front.

## Rows and sentences that held the opposite

Searched `tests/` and `doc/claude/issues/` for `tab_ctx_cmd`, `Close tab` beside a busy mark
(`wait_mark`, `semaphore`), "closes the tab in front", "Close tab in a busy". No row holds
the opposite. Two papers did: issue 2344's limit and its open entry 3 (noted there now).
Issues 2265 and 2341 keep `Close tab` on the tab IN FRONT under a form as it was (it asks
its box over the form): not touched, and row `S2` holds it for a busy window.

## Rows

`tests/headless/test_tab_menu_close_in_a_busy_window_2381.tcl`: 15 checks on the display arm
and on the arm with the session log; without a display three `skip:` lines and no check.
Every second xschem has a home of its own in its folder, and the suite puts the X pointer
back where it found it (its rows of the hand's road move the real one): row `Y`.

| row | what | on the code before |
|---|---|---|
| `H1` | the hand's road, the form up, real right click, real `Close tab`: both tabs stand, nothing asked, no file, the sentence in both places, no line | RED (the tab in front closed; the box named `tb.sch`) |
| `H1b` | then the form closed, the same pick, `OK`: the asked tab closes with the lines of its close | RED (no second tab was left) |
| `H2` | as `H1`, the box would be answered `Cancel` | RED (the box asked about `tb.sch`; no sentence) |
| `H2b` | then the form closed, the same pick, `Cancel`: both stay | green (a guard) |
| `S1` | by script in a window marked busy, then free | RED |
| `R1` | that session's log given again on a second copy: ends with the bench's tab left, writes no file | RED (the other tab was left) |
| `S2` | a guard: `Close tab` on the tab in front of a busy window asks its box | green |
| `S3` | a session with no Command window: the status line alone | RED |
| `N1` | `Edit netlist` in a busy window; the menu's `Save` there; free | RED (`myeditor tb.spice` was started) |
| `C1` to `C4` | guards, a free window: the tab not in front and the tab in front, edited (`Cancel`, `OK`) and not | green |
| `Y` | the test home and the X pointer are left as they were found | green |
| `Z` | nothing of the second xschems is left | green |

How each red was seen: the suite's file of this tree run through the launcher of the built
tree of `5c4b0a0c4` (`run_suites.sh --logdir <path of the suite>`): `7 FAILED (8 passed)`.

## Faults put in, each seen red

| the fault | rows red |
|---|---|
| the test of the look dropped at `Close tab` | `H1` `H1b` `H2` `S1` `R1` `S3` |
| the sentence dropped (`tab_busy_say` returns at once) | `H1` `H2` `S1` `S3` `N1` |
| the test of the look dropped at `Edit netlist` | `N1` |
| the refusal widened to every busy window, the tab in front too | `S2` |
| the refusal writes a live line (`xschem exit`) into the session log | `H1` `H2` `S1` `R1` |
| the short form in the status line dropped | `H1` `H2` `S1` `S3` `N1` |
| (in a copy of the suite) the second xschems share the suite's home | `Y` (`.xschem/geometry` was made there) |
| (in a copy of the suite) the pointer is not put back | `Y` |

## States beside the item that were tried

- The form brought up by a real click on the wire and the real key `q`: the same refusal;
  then the form closed and the same pick closed the asked tab.
- A wire in hand, and a move in hand, in the tab in front (no form): the look is made and
  the box asks about the asked tab's sheet, before and after the change the same.
- A session with no Command window: row `S3`.
- 1920x1080 and 1366x768 under openbox: the status line's label is in view, not under the
  form and not under the Command window; it holds the short form but for its last 2 pixels
  in a main window 1110 pixels wide.
- The cure as it is written (close the dialog, pick again): rows `H1b`, `H2b`.
- The tabbed interface turned off by a script while tabs are open (the look cannot be made,
  the window is not busy): before, `Close tab` on the other tab asked about the tab in
  front; now nothing is asked or closed, and the sentence gives a busy window as its reason,
  which is not the true one there (a limit of the issue; the menu's `Save` does the same).

Not driven: a real point of a campaign; the layout of a workarea's own start line; a
Waveforms window's place or a separate schematic window in front while the main window is
busy; a block one level down.

## The suites near the change, on three arms

Each alone, one start at a time, on the arm with no display, the display arm and the arm
with the session log. The 28 registered suites that name `tab_ctx_cmd` or stand beside the
rule (the close of a tab, a form that is up, the switch that is refused): 84 starts, 82 PASS
and 2 that skip themselves with no display (`test_close_other_window_1720`,
`test_multi_window`); no FAIL, no TIMEOUT. This suite behind `test_tab_menu_save_names_its_tab_2344`
in one start (one shared home, one display), twice over, on the display arm and with the
session log: all PASS. The fences (`test_startup_quiz`, `test_selflog_grep_guard`,
`test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`,
`test_no_untitled_litter`, `test_ase_saved_results_1705`) on the three arms: 21 starts,
all PASS.

## Quiz

One question, `tab-menu-close-in-a-busy-window`, topic `A tab's menu` (two questions now).
Its proof reads `tab_busy_say` and the call in `tab_ctx_cmd`.

## Decisions that are the user's

1. `Edit netlist` in a busy window refuses too (not named when `Close tab` was asked for).
   The other option: leave it showing the netlist of the tab in front.
2. The words of the two sentences.
3. `Open symbol` / `Open schematic` where the view is in a tab already says nothing in a
   busy window (not changed).
4. The menu of a symbol's tab in a busy window offers the entries of the kind of the tab in
   front (not changed).
5. A tip-of-the-day question was added.

## What is left

Nothing of the item. The two listed entries of the menu (3 and 4 above) wait for an answer.
