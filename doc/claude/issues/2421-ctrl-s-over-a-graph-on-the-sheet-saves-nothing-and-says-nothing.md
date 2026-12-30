# 2421: with the pointer over a graph on the sheet, Ctrl-S saved nothing and said nothing

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=0`

Measured on 30 December 2026, and cured the same day by the ruling of that day: `Ctrl-S` saves
whatever the cursors show, `Ctrl-R` runs the simulation. The next three sections are the measurement
before the cure.

## What a user did and saw

A sheet with a graph on it, an unsaved edit, the pointer over the graph, `Ctrl-S`. The sheet
stays unsaved (the `*` stays) and nothing is said. With the pointer beside the graph, and by File >
`Save`, it is saved.

## What the graph did with the key

The binding table has the row `key 115 ctrl graph graph.forward` (`init_input_bindings()`,
`src/callback.c`), so the engine hands the chord to `waves_callback()`. Its arm for `s` does not look
at Control: **with both vertical cursors shown (`a` and `b`) `Ctrl-S` swaps them**, as a plain `s` does.
With one cursor or none it does nothing, and says nothing. Measured, the cursors read before and
after, the sheet unsaved throughout:

| | stock keys | Cadence keys |
|---|---|---|
| plain `s` over a graph, both cursors shown | swaps them | begins a wire: the plain key is the sheet's |
| `Ctrl-S` over a graph, both cursors shown | swaps them, saves nothing | swaps them, saves nothing |
| `Ctrl-S` over a graph, not both shown | nothing | nothing |

So with the Cadence keys `Ctrl-S` is the only key that swaps the cursors of a graph on the sheet. The
manual (`doc/xschem_man/graphs.html`) does not list the swap. With `graph_use_ctrl_key` set the manual
says that every graph key takes Control, and there `Ctrl-S` is the graph's by that rule. The
Waveform Viewer relies on the same row: it sends its plain `s` on as `Ctrl-S` with the Cadence keys
(`wviewer::key_chord`, `src/wave_viewer.tcl`).

## The other keys of the sheet, over a graph, before the cure

| chord | on the sheet | over a graph |
|---|---|---|
| `Ctrl-R`, Cadence keys | runs the simulation | **nothing: the graph has no arm for `r`** |
| `Ctrl-S` | save | swaps the cursors when both are shown, else nothing |
| `Ctrl-F` | find | full zoom of the graph, as plain `f` |
| `Ctrl-M` | move with the wires | a marker, as plain `m` |
| `Ctrl-T` | new tab | the choice of one data set, as plain `t` |
| `Ctrl-A`, `Ctrl-Left`, `Ctrl-Right` | select all, the tabs | all traces, the window along X |

`Ctrl-B`, the keys with Alt and Ctrl-Z reach the sheet over a graph as beside it.

## What it does now

With the pointer over a graph on a sheet:

- **`Ctrl-S` saves the sheet**, with the stock keys and with the Cadence keys, with no cursor, one or
  both shown; the cursors stay where they are. A read-only sheet with unsaved edits is refused with
  the sentence of the status line that comes beside the graph, and an untitled sheet asks for its name.
- **`Ctrl-R` with the Cadence keys runs the simulation** (it asks first, as beside the graph).
- With `graph_use_ctrl_key` set both are what they were: that setting gives the graph every key typed
  with Control.
- In a Waveform Viewer's window the swap stays, on plain `s` with either key set and on `Ctrl-S`.
- Every other key of the table above is what it was.

The rule is `chord_is_the_sheets()` in `src/callback.c`. The row `key 115 ctrl graph graph.forward`
stays in the binding table, because the viewer's key filter reads it. A row of the user's that gives
`Ctrl-S` another action over a graph (`xschem bind`) is carried out as before.
A row of the user's for `Ctrl-S` on the sheet runs over a graph too, and where it is the run of ASE-L a
busy window says so over the graph as beside it.

## Other ways to swap the two cursors of a graph on a sheet

- the stock keys: plain `s` over the graph;
- either key set: the typed command `xschem swap_cursors`, then `xschem redraw`: the command changes
  the two places and does not draw;
- `graph_use_ctrl_key` set: `Ctrl-S` over the graph.

## Limits

- **While the mouse drags in a graph (a cursor, an axis, the window along X) both chords do what they
  did before**: the save would have ended the drag half way where objects are selected. `Ctrl-S` saves
  nothing there and says nothing; press it again after the release.
- **With the Cadence keys no key swaps the cursors of a graph on a sheet** (plain `s` is the wire
  there), and no menu entry does it. Each cursor can still be dragged.
- `Ctrl-F`, `Ctrl-M`, `Ctrl-T`, `Ctrl-A` and Ctrl with the arrows stay the graph's over a graph.
- `xschem bindings dump` still shows the graph's row for `Ctrl-S`; on a sheet it is not followed.

## Checks

`tests/headless/test_ctrl_s_over_a_graph_saves_2421.tcl`: KeyPress events through the binding of the
drawing area, each row with the stock keys and again with the Cadence keys.
