# 1963 — After a sheet is opened in another tab while a campaign runs, the first tab is no longer stuck

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=3`

One card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user on
the evening of 2026-12-07 (`stuck-tab-after-work-in-another-tab-during-a-campaign`, option
`repair`: "The mark is put on and taken off the same window, whatever is current. With a test
that does the tab work during a campaign.") and built in its seventh round (a first cut, and a
second pass after the second reader, `/home/analog/gbs15/driver/verify7_C.md`). Receipt:
`doc/claude/left_1915_batch/receipts/R7-C-fix.md`. Suite:
`tests/headless/test_wait_marks_same_window_1963.tcl` (registered, both arms).

## What a designer did and saw

The bench with its state loaded, the design window inside a block (click `x1`, Ctrl-x).
Simulation > `Campaign…`, an axis of three points, `Run Campaign`. While it ran: File > `Create
new window/tab`, then File > `Open` of any sheet in the new tab. After the campaign had ended the
first tab was stuck: Ctrl-e did nothing and said nothing, File > `Quit Xschem` asked nothing and
closed nothing, a click on the other tab did not bring it to the front. No box was up and nothing
on the screen said that the window was busy. The only way out was to type `xschem set semaphore 0`
in the Command window, or to end xschem from outside. Measured in the rehearsal of the sixth
round's look steps (`/home/analog/gbs15/R6/reh/b/rehearsal.md`, "Finding 4 examined"): 5 of 5
runs with the File > `Open` step, 0 of 3 without it; the same on the code before that round.

## Why

A window has a count of the commands under way in it; while it is above zero the window takes no
key, no way up or down, no close through Quit and no switch of tabs. A proc that waits with the
event loop open (so the windows stay alive during a long simulation) raises that count for the
time of the wait. `ase::campaign_wait` raised it on the window that was current when a point
started and lowered it on the window that was current when the point ended. Work in another tab in
between made these two different windows: the first tab was left at 1 for good and the other tab
at -1. The same pair stood in `ase::wait` (a run that a script waits for), in `execute_wait`, in
the foreground branches of `simulate` and `waves` of the editor, and in four forms of the editor
that hold no grab: the file dialog of File > `Open` (`load_file_dialog`), Tools > `Search`
(`property_search`), Simulation > `Configure simulators and tools` (`simconf`, `simconf_close`)
and View > `Dim colors` (`color_dim`). With any of these up, File > `Create new window/tab` and
then the form's own button left the first tab stuck in the same way, with no campaign at all
(the last three were found by the second reader, by hand in the user's form).

A plain `Netlist and Run` of the session window did not do it because it does not wait at all:
the run's end arrives as a callback and no window is marked. It cannot.

## What it does now

The mark comes off the window it was put on, whatever window is current when the wait ends:

- the engine keeps, for every mark, which window it was put on (`window_wait_mark()`,
  `window_wait_unmark()` in `src/xinit.c`; from Tcl `xschem wait_mark`, which answers a token,
  and `xschem wait_unmark <token>`);
- a window whose tab was closed during the wait is not written into, and neither is the window
  that is current by then: the engine forgets the marks of a window when it frees it;
- the window that is current when the wait ends stays current: a designer who went to another tab
  stays there.

After a campaign with the tab work above, the first tab goes up with Ctrl-e and the tabs switch;
the second tab's count is 0, not -1. All the places named above use the new pair.

## Rows

`tests/headless/test_wait_marks_same_window_1963.tcl`. M1 to M3 (both arms): the mark and its
token. T1 to T5 (a display): a campaign of three points from inside a block with a sheet opened in
a new tab during the second point, then the user's next actions in the first tab (a click on its
tab, Ctrl-e, a click on the other tab); the tab the campaign waits in closed during a point; the
same tab work during `ase::wait` and during `execute_wait`; a campaign with no tab work; the
file dialog up, a new tab made, the dialog cancelled (T6); the same under Tools > `Search`,
Simulation > `Configure simulators and tools` and View > `Dim colors` (T7 to T9). Seen red on
the code before the change: M1, M2, M3, T1b, T1c, T2, T3, T4, T6; T7 to T9 on the first cut
(the receipt says how).

## Limits

- The rows open the sheet in the new tab with `xschem load_new_window` and keep that tab in front
  until the point has ended, as the dialog of File > `Open` does. The card's own steps (the
  menu entries, the file dialog, the real simulator) were driven on the first cut in the user's
  form, once by the builder at 1920x1080 and by the second reader at 1366x768 and 1920x1080 in
  four orders of ending: both windows free afterwards, Ctrl-e went up, the tabs switched, File >
  `Quit Xschem` asked `Save State?`. The three forms of the second pass were driven by hand by
  the reader on the first cut (stuck) and are held by rows T7 to T9 since; they were not driven
  again in the user's form.
- A window marked busy still says nothing on screen while its wait lasts (as before).

## Open (the user's to decide)

1. The editor's other forms raise and lower the same count around their wait in the old way.
   Nobody reached a stuck tab through them by hand: `inutile`, the attribute editors that start
   an editor outside (`edit_vi_prop`, `edit_vi_netlist_prop`), `reset_colors`, the text editor
   window (`editdata`), and the ones that wait under a grab (`ask_save`, `input_line`,
   `attach_labels_to_inst`, `edit_prop_legacy`, the colour box of View > `Change current layer
   color`). None was changed. The alternative: move them to the new pair as well.
2. When the wait ends in another tab than it began in, that other tab stays in front. The
   alternative: bring the tab of the campaign back to the front when its point ends (it would
   take the designer out of the sheet they went to).
3. Met by the second reader beside this issue, older: the keys that make and close a tab
   (Ctrl-t, Ctrl-w) carry the count of one window into the window that is current afterwards,
   so a tab closed with Ctrl-w during a point leaves the first tab unmarked for the rest of that
   point (keys and menus are then live in it while its point is simulated). Not repaired here.
