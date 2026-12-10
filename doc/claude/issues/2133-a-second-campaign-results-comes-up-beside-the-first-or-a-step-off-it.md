# 2133 — The Campaign Results of a second session window comes up beside the first, or a step off it

**STAMP:** `v1 claim=fixed tree=ead893747 stamped=2026-12-10 fix=taken open=4`

Item K of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`second-campaign-results-comes-up-exactly-where-the-first-one-lies` of the batch's decision
page, answered by the user on 2026-12-09 with `aside` ("The second one comes up beside the
first, or a step off it."). First written down in the Limits of issue 2088. Receipt:
`doc/claude/left_1915_batch/receipts/R11-K-fix.md`. Suite:
`tests/headless/test_ase_campres_second_beside_first_2133.tcl`.

## What a designer did and saw

Two ASE-L session windows on one bench, Campaign Results opened in each. On the card (the
user's form, off screen at 1366x768 under openbox) both came up at `663x690+679+0`: the window
is as tall as the screen has room for and is brought to the right edge of that room
(`ase::ui::campres_onscreen`, issue 1932), so the second covered the first whole, with the same
title and, since issue 2088, the same table, until one was dragged aside.

## What it does now

A Campaign Results that is made anew is looked at when it comes on the screen. It is brought
inside the room first, by the rule of issue 1932. If its corner is then less than a step (32
pixels across and down) from the corner of another session's Campaign Results, it is moved:

- **beside that window**, where the room has the width: left of it, else right of it;
- **else a step off**, by steps of 32 pixels, until its corner is a step clear of every other
  Campaign Results: both title bars show;
- always whole inside the room, with the frame the window manager draws.

By the figures of the card (the room 1350 by 720, the window with its frame 671 by 720 at
`+679+0`): the second goes to `+8+0`, beside the first; a third goes to `+647+0`, a step off
(row K2133-P1). In the user's form, off screen at 1366x768 under openbox (the user's start
line, a campaign of two points run, a second session window opened from the Command window):
the first Campaign Results at `663x690+679+0`, the second at `663x690+8+0`; on the code
before this issue, the same steps: both at `663x690+679+0`. Measured on the suite's bench under openbox, each new window given the first
one's place: at 1920x1080 the first at `+1267+319`, the second at `+630+319` (beside it, left),
a third at `+1235+319`; at 1366x768 the first at `+0+0`, the second at `+637+0` (beside it,
right), a third at `+32+7` (rows K2133-A2, K2133-A3). With the first at the room's right edge
and the second given a place past that edge, so that the room rule brings it back onto the
first, the second is put clear as well (row K2133-A6).

- **Nothing is raised and the keyboard is not asked for**: the window is moved, no more. The
  first window stays where it is.
- **A minimized Campaign Results counts**: the second is put clear of the place the first
  comes back to, and the first stays minimized (row K2133-A4).
- **After its first second and a half a place you give the window by hand stays.** Only a
  window made anew is looked at, and only in its first second and a half on the screen (the
  place a window manager gives a new window can arrive after the window is shown): a window
  dragged onto another after that stays there, also when it is painted anew where it stands
  (issue 2088) or raised after a point (issue 2087) (row K2133-A5). What a drag INSIDE that
  time costs is in the Limits and is the user's to weigh (Open 4).
- **At 1920x1080 under openbox the rule does not act**: the window manager's own placing
  already puts the second Campaign Results a step off the first (the first at
  `663x728+1233+0`, the second at `663x728+1233+274`: 274 pixels lower, lying over most of
  the first), on the code before this issue and after it. The card's case (both at one
  place) arises where the window is as tall as the room, as at 1366x768.
- A window that comes up clear of every other is left where the window manager put it (row
  K2133-A1: on the suite's bench openbox itself places the two apart, at both screen sizes).

**The join of the eleventh round** (row K2133-J1 of the suite; nothing changed). With the
count of points that read `-` standing behind the line above each table (issue 2135) and the
whole way-home sentence over the first session window's status bar (issue 2127), the second
window's Campaign Results is still put a step clear of the first; each line holds the count;
the way down by hand takes the sentence down and leaves both windows and both lines as they
were.

## The cause

The window had no rule of its own for a second window: the window manager places it, and the
room rule then brings a window as tall as the room to one place. `ase::ui::campaign_results`
now marks a toplevel it makes (`ase::ui::campres_aside_arm`); at the window's events on the
screen, for a second and a half from the first (`ase::ui::campres_aside_ms`),
`ase::ui::campres_aside` brings it inside the room and asks `ase::ui::campres_aside_place`
(figures alone: this window, the others, the room) for a place. The mark
(`dlg(<key>,campres,aside)`) is dropped when that time is over and when the window is
destroyed (`ase::ui::campres_aside_end`; row K2133-A7). In the first cut it was dropped only
at the window's next event after the time, and stayed when the window was closed (the second
reading of 10 December 2026, its finding F3).

## Limits

- **The window is seen at its first place for a moment** and then moves: where the window
  manager puts it cannot be known before it is on the screen.
- **In its first second and a half on the screen a new Campaign Results that is dragged is
  moved again** (Open 4). Measured by the second reader in the user's form at 1366x768: the
  second window dragged onto the first within that time is moved off again (to `+8+0`; at
  1920x1080 to `+562+0`, where the code before this issue kept it at `+1233+0`); dragged
  toward the screen's right edge (to `+1066+200`, about half a second after it showed) it is
  first brought back inside the room (to `+679+0`, the rule of issue 1932, as before this
  issue) and, since the first window lies there, 10 ms later put at `+8+0`: on the other
  side of the screen. After the time a place given by hand stays (`+100+100` held).
- The two bindings (`<Map>`, `<Configure>`) stay for the window's life and answer every
  child of the window; once the mark is gone each call returns at its first line. Counted by
  the second reader: 63 to 67 calls of `ase::ui::campres_aside_later` for one look at a new
  window, 90 at a repaint; 1 to 4 looks and 0 to 2 moves per new window; no cost seen (the
  window on the screen 142 to 161 ms after `Results…`, 143 to 155 ms before this issue).
  Since the repair one timer runs for the time of the look; it ends by itself, and a window
  that is closed before that takes it along, with a look that is still pending: no timer of
  the rule outlives its window (row K2133-A7; row HY2 of `test_ase_campaign_gui_1464`).
- Two Campaign Results that a script opens in one step, before either is on the screen, are
  each looked at when they come up, so one of the two is moved (read, not measured).
- Other sessions' Campaign Results of **this** xschem only; no other window (the Campaign
  form, the session windows, a Campaign Results of another xschem) is avoided.
- Beside the other window the new one may lie over a third Campaign Results in part; its
  corner is a step clear of every one.
- With twelve steps tried in four directions and no place free, the window is left where it
  came up.
- A Campaign Results that is opened again by its own session (the window made anew) comes up
  where the window manager puts it, as before: the place it was dragged to is not remembered.
  Measured by the second reader: dragged to `+100+100`, `Results…` pressed again in its own
  Campaign form: at `+8+0` (the rule acts on the window made anew; `+1233+274` at
  1920x1080); on the code before this issue back at `+679+0`. Older than this issue; a
  defect card of the round (K-D2), not repaired here.
- The frame of the window manager is taken as 8 pixels across and 30 down, as
  `ase::ui::campres_onscreen` takes it. The user's own X server was not measured.

## Open (the user's to decide)

1. What "on the first" means: built as less than a step (32 pixels) across AND down from
   another Campaign Results' corner; a window that comes up further off is left alone. The
   other reading: only a window exactly on another.
2. Which side: built left of the other window first, then right of it. The other: right first.
3. Whether a minimized Campaign Results should count (built: it does, so the two are apart
   when it comes back).
4. How long a new Campaign Results is looked at. Built: for a second and a half from its
   first look on the screen, at every event that gives it a place. Its cost, in full: in that
   time a window you drag is moved again (dragged onto another: moved off; dragged toward
   the screen's edge: brought back by the room's rule and then put clear of the window that
   lies there, which can be the other side of the screen). The other ways: ONE look, at the
   window's first showing (a drag is then never answered; on a slow machine, or with a
   window manager that gives the place late, the look can read the place of before and the
   card's case comes back), or no rule at all except where the window is as tall as the room
   (1366x768).
