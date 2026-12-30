# B11b: the guard of issue 2412 has no row; this is its record

`prepare_netlist_structs()` is not entered a second time for the sheet it is at work on (the mark
`netlist_prep_running`; issue 2412, its `Limits`). No road of the program as it is runs the event loop inside
that function, so no suite row can hold the guard. It is held by a CHANGED program, run by hand on
2026-12-29, twice by the builder and twice more by the closing reader on the committed program.

## The changed program

`expandlabel_box_post` raises the parser's box at once, from inside the parser again, as it did before
issue 2412's cure:

```tcl
proc expandlabel_box_post {win msg} {
  catch {tk_messageBox -icon error -type ok -parent $win -message $msg}
}
```

The road is the one of row `L2404-B1` of `tests/headless/test_label_parser_ends_2404.tcl`: a sheet with an
instance named `RA[3..`, a netlist, the real box answered by its own button, the next netlist.

## The builder's two runs

The lines of the two records, shortened (the parser's own `syntax error` lines left out).

Without the guard (the cure of the length test only, the guard's lines not yet there):

```
LPE loaded instances=3
LPE road 1 netlist status=0 boxes=1
FATAL: signal 11
```

With the guard (the pass's work before its commit):

```
LPE loaded instances=3
LPE road 1 netlist status=0 boxes=1
LPE road 2 netlist status=0 boxes=2
  ... (roads 3 to 9 the same, the count of boxes one more each)
LPE road 10 netlist status=0 boxes=10
LPE second-window 0
LPE END
```

## The closing read's repeat, on the committed program

The changed program on the commit that holds the guard: ten netlists, the program ends by itself, normally.
The same with the guard's two tests taken out (the `return` at the head of `prepare_netlist_structs()` and
the one in `scan_animating_hilights()`): a segmentation fault at the second netlist.

## What this record does not show

Another caller than `scan_animating_hilights()` that would read the structures while the mark stands, a
second window's sheet prepared under the first, and a change of the current window inside the function
(issue 2412, `Limits` 2, 4 and 5).
