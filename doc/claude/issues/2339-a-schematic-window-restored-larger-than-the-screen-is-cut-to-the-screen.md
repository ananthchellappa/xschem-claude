# 2339 — A schematic window restored larger than the screen is cut to the screen

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=3`

Item U of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`, the first of four
small older things. The choice ("a window restored larger than the screen is cut to the screen at
the start") is the driver's, taken on the live decisions page under the user's standing words of 11
December 2026 ("keep following your recommendation on any decision point"); the user can overrule
it. It settles Open 4 of issue 1955 and Open 1 of issue 2321. Receipt:
`doc/claude/left_1915_batch/receipts/R15-U-fix.md`; probes, logs and pictures:
`/home/analog/gbs15/R15/U/reh/`. Suite: `tests/headless/test_restored_window_cut_to_screen_2339.tcl`
(registered, both lists).

## What a user did and saw

The file of window places (`~/.xschem/geometry`) holds the schematic window of the bench at
`1307x1040+620+240`, saved on a screen of 1440 lines. XSCHEM started with the same start line
(`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`, the
Cadence key set, tabs on) on a smaller screen gave the window back at that size. Measured on the
code before, under openbox and with no window manager:

| screen | the schematic window | its status line |
|---|---|---|
| 1366x768, openbox | `1307x1040+51+0` | rows 1069 to 1090 of 768: past the lower edge |
| 1920x1080, openbox | `1307x1040+620+0` | rows 1069 to 1090 of 1080: cut by the lower edge |
| 2560x1440, openbox | `1307x1040+620+240` | rows 1309 to 1330 of 1440: whole |
| 1366x768, no window manager | `1307x1040+51+30` | rows 1079 to 1100 of 768: past the lower edge |

Issue 1955 brings a window's PLACE inside the screen and never changes its size
(`geom_inside_screen`); a window larger than the screen kept its size and its top left corner. So
the foot of the window, the status line and every sentence said there (issues 1970, 1988, 2174,
2276, 2321), was out of view until the window was resized by hand.

## What it does now

`set_geom` asks a new rule, `geom_cut_to_screen`, for the main window before it asks
`geom_inside_screen` for the place:

- **A main window that this screen cannot hold is cut to the screen when it is restored.** Each
  axis for itself: where the window with its border, its title bar and its menu bar is longer than
  the screen, it is made as long as what the screen leaves after them and after a task bar's
  height at the lower edge (48 pixels, the figure issue 1955 keeps below a window it moves; a title
  bar's height is kept above where the frame reads as nothing). The width is cut the same way
  where the window is wider than the screen.
- **Whatever place was saved.** A window that, as this display draws it (its own size, its
  title bar, its menu bar, its border), is longer than the screen is cut and put at the top (a
  window too wide: at the left): 1307x1040 saved at the top of a screen of 1080 lines passed
  the lower edge by less than issue 1955's 16 pixels and used to be left there. A cut window's
  foot is clear of the band kept for a task bar, wherever it was saved.
- **On a screen that holds the saved size nothing changes**: a window that fits and is where its
  user left it (inside, or past an edge by no more than issue 1955's 16 pixels, as a maximised
  window is saved) is not touched.
- **The saved line of the file is not rewritten by the cut.** The note issue 1955 keeps of a window
  it brought inside (`::geom_brought_inside`) holds the saved size too: Quit on the small screen
  writes the saved line back, and the large screen gets the large window again.
- **A cut window that is only MOVED saves the size it was restored from, at its new place**
  (`store_geom`); one that the user resized saves the size they made.

Measured after the change, the same start line, the same copy of the settings:

| screen | the schematic window | its status line |
|---|---|---|
| 1366x768, openbox | `1307x660+51+0` | rows 689 to 710 of 768: whole |
| 1920x1080, openbox | `1307x972+620+0` | rows 1001 to 1022 of 1080: whole |
| 2560x1440, openbox, right after the run at 768 lines in the same HOME | `1307x1040+620+240` | rows 1309 to 1330 of 1440: whole |
| 1366x768, no window manager | `1307x652+51+30` | rows 691 to 712 of 768: whole |
| 1920x1080, no window manager | `1307x964+620+30` | rows 1003 to 1024 of 1080: whole |

After each of these runs the bench's line in the file read `1307x1040+620+240`, as before it.

Measured again on 17 December 2026, after the two repairs named above (openbox; `reh/logs/rp_*.txt`):

| the saved line, the screen, what was done | the schematic window | its status line; the file after File > `Quit Xschem` |
|---|---|---|
| `1307x1040+300+0`, 1920x1080 | `1307x972+300+0` | rows 1001 to 1022 of 1080: whole; the line as it was |
| `1307x1040+300+5`, 1920x1080 | `1307x972+300+0` | the same; the line as it was |
| a sheet with no line of its own (the line of `untitled.sch`, `1010x792+271+305`), 1366x768 | `1010x626+271+30` | rows 685 to 706 of 768: whole, clear of the band of 48 below |
| `1307x1040+620+240`, 1366x768, the cut window dragged by its title bar with a real pointer | `1307x660+120+40` | the file's line: `1307x1040+120+40` |
| that HOME next at 2560x1440 | `1307x1040+120+40` | rows 1109 to 1130 of 1440: whole |

The other windows of that start on 1366x768 were read against the screen in the same run (the
Command window, the Library Manager, the ASE-L session window after Tools > `Launch ASE-L`): each
whole on the screen; nothing was built for them.

## Limits

- **Only the main window, at the places `set_geom` is asked for it**: XSCHEM's start, and the
  sheet the start line of a workarea opens (`cadence::open_launch_sheet`). A second schematic
  window (tabs off, or a tab taken out with `Detach to window`) keeps its own older rule,
  `size_new_window`, which gives a window that takes more than nine tenths of the screen half
  the screen's width; the Waveforms window, which is restored through `set_geom` under its own key, is not cut
  (row D6 of the suite holds that for a window that is not the main one).
- **A geometry the user gave** (the variable `initial_geometry`; there is no option
  `-geometry`) is theirs and is not cut, as issue 1955 leaves its place alone.
- **A screen that holds the window as it is drawn but not a task bar as well** is not cut where
  the window is inside at its saved place: where a task bar lies over the lower edge the status
  line is under it (rows P8 and P9 of the suite hold the two sides of that line for a window
  that has to move).
- **Where the frame reads as nothing** (no window manager; a display that reports the window's
  own area) the saved place stays the test, as before the repair: a window maximised on such a
  display is saved past the edges by its border, and "longer than the screen" cannot be told
  from that. A window 1040 lines high saved at the top of 1080 lines is not cut there (row P15).
- **At the first restore of a start nothing is on the screen to read the frame from**: a title
  bar's height is then kept inside the span as well as above the place, so the window is a title
  bar shorter than it could be where none is drawn inside (row D9). The sheet the start line
  names is restored a second time once the window is up, with the frame read.
- **The task bar is a usual size, not a reading**: Tk reports the whole screen, also where a panel
  of the window manager takes a strip of it. With no panel (openbox, no window manager) 48 pixels
  stay free below the cut window. No panel program is installed here: a screen with one was not
  measured.
- **At 1920x1080 the window's right border is 9 pixels past the right edge**, as before the
  change (the saved column 620 and the width 1307; inside issue 1955's 16 pixels, so the column
  is kept): the last 4 pixels of the status line's label are past the edge, its words are not.
- **A cut that would leave less than 100 pixels on an axis is not made** (a screen that small is
  not a screen to draw on; the saved size is then given back as before).
- The user's own Windows X server was not measured (a look is owed there, as for issue 1955).

## Open

1. **What the window is cut to**: the screen less a task bar's height below (and a title bar's
   above where the frame reads as nothing), the margins issue 1955 keeps round a window it moves.
   The other option: the bare edge of the screen, which puts the status line under a task bar
   where there is one. To change: the `$bottom` term in `geom_cut_to_screen`.
2. **Only the main window is cut.** The other option: every schematic window `set_geom` restores
   (a second window with tabs off, a detached tab), which would change what `size_new_window`
   does to them today. To change: the test `$win eq {.}` in `set_geom`.
3. **A window that the screen holds as drawn, but not with a task bar below it, is left as it
   is where it is inside at its saved place** (the third limit). The other option: cut it by the
   task bar's height too.
