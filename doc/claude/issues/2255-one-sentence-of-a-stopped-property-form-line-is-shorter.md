# 2255 — Session log: the long sentence of a stopped property-form line is shorter

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=1`

Item C of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
thing (1) of the card `four-side-findings-for-the-third-batch` (decision 57 of the live
page, `shorten`; the driver's decision under the user's words of 2026-12-11, which the user
can still overrule). Words only. First written down in the receipt of issue 2228 (its card
O5). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md`.

## What a user did and saw

A line `xschem apply_properties ...` of a session log that says neither `-of` nor `-at` (a
log written before issue 2228, a line written by hand) stops a replay in three cases, each
with its own sentence (issue 2168). The third, for a device under the line's number whose
name is neither the line's old name nor its new one while no device of the old name is on
the sheet, was the long one:

    # replay STOPPED in {<the log>}: xschem apply_properties: the instance of this line (R7, number 5): the device this sheet has under that number is named R1, and the replay cannot tell whether it is the same device; the line changed nothing and the replay stopped here. The numbers are those of the session that wrote the log: replay it in an xschem started the same way

## What it does now

The third sentence says the same four things in fewer words: the number, the name the
device has here, the name the line has, and that the replay cannot tell; then that the
line changed nothing and the replay stopped, and the way out, as before:

    # replay STOPPED in {<the log>}: xschem apply_properties: instance 5 is named R1 here and R7 in this line, and the replay cannot tell if it is the same device; the line changed nothing and the replay stopped here. The numbers are those of the session that wrote the log: replay it in an xschem started the same way

Where the device under the number has no name: `... instance 5 has no name here and is
named R7 in this line, and ...`. With names of eight letters on both sides it has at most
300 characters without the door's own beginning (row `S2255-2`). The first and the second
sentence are as they were, word for word (row `S2255-4`). What stops, and when, did not
change (the `apply_properties` branch of the dispatcher, `src/scheduler.c`).

## Limits

- The names are not cut: a longer name makes a longer sentence, here and in the second
  sentence, which names two numbers and a name and is as it was.
- The sentence no longer begins `the instance of this line (...)` as the other two do.

## Open (the user's to decide)

1. (confirm) The new wording, above. The other reading: keep the beginning of the other
   two sentences and take the words `and the replay stopped here` out instead.

## Tests

`tests/headless/test_stopped_form_line_sentence_2255.tcl`, registered in both lists; every
row on every arm (the door is called by the script and its lines are read through a
stand-in for the Command window's writer). Turned with their reason, the two rows that
quote the sentence: `I7b` and `I8b` of `tests/headless/test_replayed_form_line_keeps_cell_2168.tcl`.
