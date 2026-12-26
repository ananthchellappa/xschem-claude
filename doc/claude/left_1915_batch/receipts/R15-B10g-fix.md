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

### The second commit: another window busy, the two `Open` entries, the menu's kind

A second reading of the first commit found the fault below; it and its family are cured in a
second commit on the first.

- **Another window is the busy place.** With a tab detached into a window of its own, or a
  second schematic window, its property form up, and the main window FREE: the look at a tab
  of the main window is not made either (the other window stays the current place). On the
  code before, `Close tab` there asked about THE OTHER WINDOW's sheet (`t3.sch: UNSAVED data:
  want to exit?`). On the first commit nothing was closed, but the short form went into the
  other window's status line and said `this window is busy` of a window that was free; the
  main window's status line kept its readout. Now `tab_other_window_say` hands the entry and
  its tab to `bar_press_refused_say` (issue 2375): whole in the Command window, short in the
  status line of the main window, the other window named by its sheet; it comes down once no
  window is busy. `tab_busy_say` (Close tab, Edit netlist, the `Open` entries) and
  `tab_save_busy_say` (the menu's Save, issue 2344) ask it first. In one window every word is
  as it was.
- **`Close tab` on the main window's tab IN FRONT while another window is busy** is refused
  the same way (it asked about the other window's sheet before): the comment in `tab_ctx_cmd`
  and the issue file's "What is as it was" say so.
- **`Open symbol` / `Open schematic`** on a tab that could not be looked at, where the view
  is in a tab already and that tab could not be brought in front: the sentence
  (`tab_busy_say`, `what` a list of `open`, the label and the view's file). Nothing else of
  the entry changed.
- **The menu's kind**: `tab_context_menu`, where the look was not made, reads symbol or
  schematic from the asked tab's own file name. Entries that hang on more than the kind are
  as they were (a limit of the issue).
- The suite pins the tab's name in each sentence of the Command window and counts it.
- The issue file: the second window, the forms that do not mark their window busy (Create
  Instance, Add Wire Label, the options form that F3 brings: under one of them the look is
  made and `Close tab` closes the asked tab as in a free window; taken from the records of
  the second reading, not measured again here), the kind's limit; issue 2344's file: a note
  at its entry 4.

### The third commit: what was refused stands first in the short form; two stronger rows

A closing read of the second commit found it sound and left two small things.

- **The short form of a refused press names what was refused first** (`bar_press_refused_say`,
  its three wordings): `Not done (<what>): let the command under way in <the other window>
  end, then press again`. With the way out first (issue 2375's line) the main window's
  status line, 677 pixels of a window 1110 pixels wide, showed the same words for every
  entry of the tab's menu and neither the entry nor its tab. Measured after the change at
  1366x768 with a cell's real names (`bandgap_core.sch`, `tb_bandgap.sch`): 92 to 95 of 119
  to 133 characters are shown, each line with its entry and its tab, up to the head of the
  other window's sheet name; `end, then press again` is cut, the Command window has the
  whole sentence, which is not changed. The rows of issue 2375's suite that pin the short
  form (`R1`, `R4`, `R5`, `R8`, its helper `notdone`) and the two issue files' sentences
  moved with it.
- **Row `W3`**: the two-window state with ANOTHER tab in front of the main window: the short
  form stands in the status line the main window shows. Rows `W1` and `W2` hold the first
  tab in front and could not tell "the tab in front" from "the first tab".
- **Row `K2`**: a guard in a free window: a symbol kept under a name that does not end in
  `.sym` is offered a symbol's entries; row `K1` could not tell the kind read by the look
  from the kind read from the file's name there.

| the fault | suite | rows red |
|---|---|---|
| the short form goes to the first tab of the main window, in front or not | 2381 | `W3` |
| the kind read from the file's name in a free window too | 2381 | `K2` |
| both (green on the rows of the second commit) | 2381 | `W3` `K2` |
| the way out first again in the short form of a command under way | 2381 | `W1` `W2` `W3` |
| the same | 2375 | `R1` `R4` `R5` `R8` |

## Every entry of the tab's menu in a busy window

Measured on the code before by script (the window marked busy as a point of a campaign marks
it), on a tab that is not in front. The table is in the issue file. Two entries acted on the
tab in front in the place of the tab asked: `Close tab` and `Edit netlist`; both are cured
the same way. Two things were listed and not changed by the first commit: `Open symbol` /
`Open schematic` where the view is in a tab already brought nothing in front and said
nothing; the menu of a symbol's tab offered the entries of the kind of the tab in front.
The second commit cures both (above).

## Rows and sentences that held the opposite

Searched `tests/` and `doc/claude/issues/` for `tab_ctx_cmd`, `Close tab` beside a busy mark
(`wait_mark`, `semaphore`), "closes the tab in front", "Close tab in a busy". No row holds
the opposite. Two papers did: issue 2344's limit and its open entry 3 (noted there now).
Issues 2265 and 2341 keep `Close tab` on the tab IN FRONT under a form as it was (it asks
its box over the form): not touched, and row `S2` holds it for a busy window.

## Rows

`tests/headless/test_tab_menu_close_in_a_busy_window_2381.tcl`: 21 checks on the display arm
and on the arm with the session log (15 at the first commit); without a display `skip:`
lines and no check.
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
| `W1` | a tab DETACHED into a window of its own, its form up, the picks in the free main window (`Close tab`, `Edit netlist`, `Save`, `Open symbol` on the tab not in front; `Close tab` on the tab in front): nothing asked, started or written, four places stay, the sentence once in the Command window, the short form in the MAIN window's status line, the other window's status line untouched, no line | RED (the box asked about `t3.sch`; the editor's box came up; the Save's sentence stood in the other window); RED on the first commit too (the short form in the other window, `this window`) |
| `W1b` | then that form closed: every sheet keeps its wire and its mark, the short form is down, the same `Close tab` asks about its own sheet | green (a guard) |
| `W2`, `W2b` | the same with a second schematic window | as `W1`, `W1b` |
| `O1` | `Open symbol` on a schematic's tab in a busy window, the symbol in a tab already: the sentence, nothing in front; free: the symbol's tab comes in front with its line | RED (nothing said); RED on the first commit |
| `K1` | the menus of the schematic's tab and of the symbol's tab, free and busy, offer the same entries; `Open schematic` picked on the symbol's tab in the busy window says its sentence | RED (the symbol's tab offered `Open symbol` and `Edit netlist`); RED on the first commit |
| `Y` | the test home and the X pointer are left as they were found | green |
| `Z` | nothing of the second xschems is left | green |

How each red was seen: the suite's file of this tree run through the launcher of the built
tree of `5c4b0a0c4` (`run_suites.sh --logdir <path of the suite>`): `7 FAILED (8 passed)`
at the first commit; with the rows of the second commit `11 FAILED (10 passed)`, red `H1 H1b
H2 S1 R1 S3 N1 W1 W2 O1 K1`. The same file on the first commit: red `W1 W2 O1 K1`.

## Faults put in, each seen red

Run again at the second commit, each alone on the arm with the session log:

| the fault | rows red |
|---|---|
| the test of the look dropped at `Close tab` | `H1` `H1b` `H2` `S1` `R1` `S3` `W1` `W2` |
| the sentence dropped (`tab_busy_say` returns at once) | `H1` `H2` `S1` `S3` `N1` `W1` `W2` `O1` `K1` |
| the test of the look dropped at `Edit netlist` | `N1` `W1` `W2` |
| the refusal widened to every busy window, the tab in front too | `S2` (and `W2b` once, by the one early look for the menu that the suite no longer makes) |
| the refusal writes a live line (`xschem exit`) into the session log | `H1` `H2` `S1` `R1` |
| the short form in the status line dropped | `H1` `H2` `S1` `S3` `N1` `O1` `K1` |
| the other window's branch dropped in `tab_busy_say` | `W1` `W2` |
| the other window's branch dropped at the menu's `Save` | `W1` `W2` |
| the sentence of the `Open` entries dropped | `W1` `W2` `O1` `K1` |
| the menu's kind read from the sheet that stayed current again | `K1` |
| the other window's short form put into the status line of the current window | `W1` `W2` |
| the `Open` sentence names the view's file in the place of its tab's | `W1` `W2` `O1` `K1` |
| the sentence of `Close tab` names the sheet in front in the place of its tab | `H1` `H2` `S1` |
| each sentence said twice in the Command window | `H1` `H2` `S1` `N1` `O1` `K1` |
| both of the last two at once (green on the rows of the first commit, which looked for the sentence from its middle) | `H1` `H2` `S1` `N1` `O1` `K1` |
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
Waveforms window as the place that is busy (`bar_press_refused_say` has its words for it;
rows `W1` and `W2` hold a detached tab and a second schematic window); the main window busy
while the view asked by an `Open` entry is in a window of its own; a block one level down.
In rows `W1`, `W2`, `O1` and `K1` the menu is put up by its own proc and its entry pressed by
its button, not by a real pointer (rows `H1` and `H2` use the real one).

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

At the second commit, the same way: the 30 registered suites that name `tab_ctx_cmd`,
`tab_context_menu`, `tab_busy_say` or `tab_save_busy_say`, or stand beside the rule (the 28
above, `test_toolbar_own_window_2375` for the sentence that is borrowed and
`test_client_switch_that_does_not_arrive_2376`): 90 starts, 88 PASS and the same 2 that
skip themselves with no display; no FAIL, no TIMEOUT. This suite and
`test_tab_menu_save_names_its_tab_2344` are among them, green on the three arms. The fences
`test_startup_quiz`, `test_selflog_grep_guard`, `test_home_isolation`, `test_issue_stamp`
on the three arms: 12 starts, all PASS.

## Quiz

One question, `tab-menu-close-in-a-busy-window`, topic `A tab's menu` (two questions now).
Its proof reads `tab_busy_say`, the call in `tab_ctx_cmd` and, since the second commit, that
`tab_other_window_say` is there. What it states holds in both states.

## Decisions that are the user's

1. `Edit netlist` in a busy window refuses too (not named when `Close tab` was asked for).
   The other option: leave it showing the netlist of the tab in front.
2. The words of the two sentences.
3. `Open symbol` / `Open schematic` where the view is in a tab already says its sentence in
   a busy window (built by the second commit; the words).
4. The menu of a tab that could not be looked at offers the entries of its own kind, read
   from its file's name (built by the second commit).
5. A tip-of-the-day question was added.
6. Where another window is the busy place, the tab menu's entries, the `Save` of issue 2344
   among them, say the words of a press on a window's bars (issue 2375) in the main window's
   status line.

## What is left

Nothing of the item. Limits that stand are in the issue file: the tabbed interface turned
off by a script, the forms that do not mark their window busy, the entries of the menu that
hang on more than the kind.
