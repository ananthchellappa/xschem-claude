# 2420 - Clicks at one place go through the objects there

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=1`

## What a designer saw

With the Cadence-style settings and the snap cursor on the + terminal of a voltage source, every
click selected the terminal. The source and the wire that meet there could not be reached from
that place.

## What it does now

The first click takes the terminal, the next one the source, the next one the piece of wire (that
one piece, not the net), then whatever else lies there, then the terminal again. It works on a
read-only sheet. A drag, a double click, Shift, Ctrl and Alt clicks are what they were. After a
click elsewhere, a zoom, an edit or another selection the next click is a first one.

Options > `Clicks at one place go through the objects there` switches it (`click_cycles_objects`).
The Cadence-style settings have it on; without them it is off.

The full rules: `doc/claude/specs/click_cycles_objects.md`.

## Cause

A click asked for the one closest object, and the pin goes before everything where pin selection
is on. Nothing remembered that the click before had been at the same place.

## Cure

`click_cycle_press()`, `click_cycle_release()` and `click_cycle_double()` in `src/callback.c`
around the handlers of the press, the release and the double click, and `find_click_ring()` in
`src/findnet.c`, which lists what a click at a place can select.

Suite: `tests/headless/test_clicks_go_through_the_objects_2420.tcl` (both arms, group L with the
session log).

## Limits

- On a sheet that can be edited, a click on a wire's end where no pin is offered begins a wire, as
  before (issue 2330): no round there.
- A frame symbol whose box covers the whole sheet is one of the objects at every place.
- Seen from the button going down until it comes up, the sheet shows what the press takes (what a
  drag would act on); the next object is taken when the button comes up.

## Open

1. Without the Cadence-style settings the switch is off. The other choice is on everywhere.
