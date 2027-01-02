# 2459 - A window resized while another is current takes its size

**STAMP:** `v1 claim=fixed tree=524e85703 stamped=2027-01-01 fix=taken open=0`

## What a designer saw

Two Xschem windows are open. One is resized by its border while the other is the current one. Zoom Full in
the resized window then fitted the sheet to the old size: part of the sheet lay outside a smaller window, or
a larger one was not filled.

## Why

A size event was carried out in the current window, whichever window it came from. That window measured
itself and found nothing new; the resized one kept its old drawing area. Issue 2351 had cured this for the
full-screen key alone.

## The rule now

`handle_window_switching()` (`src/callback.c`): a size event that brings a size its window has not noted is
served in that window. The current window is current again afterwards, with its view and any command that
waits in it. With tabs the main window's size goes to the tab in front; a tab behind takes the size when it
comes to the front, as before.

A window that is being opened does not hold the event back, as it does not hold back a repaint.

## How it was checked

`tests/headless/test_resize_other_window_2459.tcl`, rows RSZ-A to RSZ-E. On the program before, rows A1, A2,
B1, D1 and E2 fail.
