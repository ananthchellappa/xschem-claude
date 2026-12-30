# 2421: with the pointer over a graph on the sheet, Ctrl-S saves nothing and says nothing

**STAMP:** `v1 claim=open tree=06136bd80 stamped=2026-12-30 fix=none open=2`

Measured on 30 December 2026; **no cure is built**, because the graph has a use for the key and which
of the two goes is the user's to say.

## What a user does and sees

A sheet with a graph on it, an unsaved edit, the pointer over the graph, `Ctrl-S`. The sheet
stays unsaved (the `*` stays) and nothing is said. With the pointer beside the graph, and by File >
`Save`, it is saved.

## What the graph does with the key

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

## The other keys of the sheet, over a graph

| chord | on the sheet | over a graph |
|---|---|---|
| `Ctrl-R`, Cadence keys | runs the simulation | **nothing: the graph has no arm for `r`** |
| `Ctrl-S` | save | swaps the cursors when both are shown, else nothing |
| `Ctrl-F` | find | full zoom of the graph, as plain `f` |
| `Ctrl-M` | move with the wires | a marker, as plain `m` |
| `Ctrl-T` | new tab | the choice of one data set, as plain `t` |
| `Ctrl-A`, `Ctrl-Left`, `Ctrl-Right` | select all, the tabs | all traces, the window along X |

`Ctrl-B`, the keys with Alt and Ctrl-Z reach the sheet over a graph as beside it.

## Open

1. `Ctrl-S` over a graph on the sheet. Recommended: it always saves, whatever the cursors show, except
   where `graph_use_ctrl_key` is set; the Waveform Viewer keeps its plain `s`. With the Cadence keys the
   swap then has no key on a sheet's graph. The other way: it saves only while the graph has nothing
   to swap, which leaves one state in which a save silently does not happen.
2. `Ctrl-R` with the Cadence keys has no use in the graph and could go to the sheet in the same
   change. `Ctrl-F`, `Ctrl-M` and `Ctrl-T` do in the graph what the plain key does there.
