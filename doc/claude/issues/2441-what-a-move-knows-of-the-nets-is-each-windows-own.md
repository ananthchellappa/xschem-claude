# 2441 - What a move remembers of the nets for its labels is each window's own, and a near grid point goes before a far end

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=0`

## What a designer saw

Two rare things about net labels that a move carries, both met in the reading of issues 2434 and 2436.

1. **Two windows.** A drag was held in one window while a drag was made, given up or left waiting in a second
   one. The first drag then ended without the care of those two issues: its label could stand on the crossing
   with another net and join the two, or beside its slanted wire, off its net.
2. **A label far from where it was.** On a wire laid slanted, where the moved end was the nearest place to
   where the label was carried, the label went to an end of the wire, also when the wire passed a free
   grid point much nearer to the label's old place.

## Why

1. The list of the labels was each window's own, what was on which net at the start was one record for all.
2. An end as the nearest place threw the whole search away, and only the ends were asked then.

## What it does now

1. The record is the window's own and goes with the window.
2. The grid points inside the wire are asked again, by the distance to the label's old place, together with the
   two ends; the nearest free one is taken.

## Limits

Where the nearest place to the carried label is a grid point inside the wire, that one is taken as before, also
when the label stood nearer to the end that stays.

## Tests

`tests/headless/test_label_ride_two_windows_2441.tcl`, both arms (the rows with two windows need a display).
