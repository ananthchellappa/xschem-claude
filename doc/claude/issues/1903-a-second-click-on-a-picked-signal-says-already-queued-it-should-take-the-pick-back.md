# 1903 — A second click on a picked signal says "already queued"; it should take the pick back

**STAMP:** `v1 claim=fixed tree=141a01003 stamped=2026-12-03 fix=taken open=0`
Ruled by the user on 2026-12-03, when the rectangle of issue 1902 was specified. Asked
whether the mode should get a way to take a pick back, now that a rectangle can take a
net that was not wanted: "Yes, click again drops it - that's how Cadence works. That's
how Cadence works for plotting too.."

## What is built

In Direct Plot and in both Outputs flavours of Select On Design, a click on something
that is picked already takes it back: a net (through its wire or its label), the body of
a source, a device pin. For a bus the click is the bits chosen in its dialog: when all of
them are picked they are taken back, otherwise the missing ones are added.

- **Direct Plot.** The trace leaves the queue with its colour, and the colour leaves the
  schematic. What stays keeps its colour: nothing on the sheet changes colour because
  something else was dropped. The colour that came free is the next one given, so no two
  queued traces share one.
- **Select On Design.** The row goes back to what it was before the mode picked it: a row
  the mode added is removed; a row it only added a flag to is as it was; a row that was
  saved or plotted before the mode loses the flavour's flags, is removed when neither is
  left, and comes back whole, its name with it and in its place, at the next click. A
  pin's ellipse goes with its rows, unless the session still asks for another current of
  that pin. What the mode remembers of a row holds only while the row is as the mode left
  it: a row changed or deleted in the Outputs pane in between is the user's, and the next
  click treats it as it stands.
- **A rectangle never takes back.** It only adds (issue 1902).
- **A double click is one click.** Counted twice it would pick and take back in one
  gesture.
- **A pick that no longer looks picked is not taken back.** The key that clears the
  highlights takes the colours and the pin markers away while the mode stays up. A click
  on a queued net, source or pin that shows no colour says `already queued` and puts the
  colour back, as it did before; the next click takes it back.

One sentence in the CIW says what was taken back and how to undo it. The mode's last
sentence counts what the table gained and lost, not the clicks: a pick taken back again is
no output queued, and only a row that was picked before the mode and is not any more is
"taken back".

## How it is built

- Engine: `xschem unhilight_netname [-fast] [-path p] net` and `xschem unhilight_instname
  [-fast] inst`, the reverses of the two `hilight_*name` commands, and the read-only
  questions `xschem netname_hilighted [-path p] net` and `xschem instname_hilighted inst`.
- Direct Plot keeps, for each queued trace, the object it coloured (`qcues`, parallel to
  the queue): `ase::ui::dp_queue` colours an object once however many traces it gives,
  `ase::ui::dp_unqueue` takes a trace out and the colour off with the last trace that
  carries it, `ase::ui::dp_next_color` gives the freed colour.
- Select On Design keeps, for each row it touched, the row as it stood before, as the last
  pick left it and as the last take-back left it (`sod(<key>,rows)`):
  `ase::ui::sod_unqueue` puts a row back, `ase::ui::sod_queue` restores a row the mode had
  dropped.
- The decision is one test in each click path (`ase::ui::sod_all_picked`, and
  `ase::ui::sod_cue_lost` for a pick whose mark is gone).

## Limits

- **A net taken back two or more sheets away from where it was picked keeps its colour on
  the sheets in between.** `xschem unhilight_netname` takes one sheet's entry, as the
  editor's own unhighlight does; the take-back takes it off the sheet shown and off the
  sheet it was picked on. The key that clears all highlights clears the rest.
- **To Be Saved's take-back of a row that is also plotted clears Save and leaves Plot**
  (the flavour's flag only). The run still saves such a signal, because it is plotted.

## What changed for what was there

- A second click on a picked signal used to say `already queued` and change nothing. It
  takes the pick back now. `already queued` is still said for a pick whose mark was
  cleared, and for the bits of a bus that are queued when others are added.
- A double click used to run the pick twice (the second found it queued). It is one click.
- `xschem hilight_instname` on an instance whose symbol is not loaded took the editor down
  (it read the missing symbol's type). It says so now; the two new instance commands
  answer 0 there. Found by the review of this change.

## Review

Two independent reviews of the change (the engine; the mode) before the gate, 2026-12-03:
nineteen findings, none on the plain click path. Fixed with a row each: the crash above;
a row remembered by the mode put over edits made in the Outputs pane, and put back at the
end of the table; a rectangle left up when another click mode took the canvas in the
middle of a drag, when the window changed under a drag, or when the editor ended it; the
last sentence counting clicks; a queue set up without colours; dead scripts of the mode
kept beside a press that is not the mode's. Recorded as limits above: the net across
several sheets, and Save without Plot.

## Tests

`tests/headless/test_sod_take_back_1903.tcl` (registered, display arm). Rows of
`test_pin_marker_1724`, `test_ase_interact`, `test_ase_terminal_pick_1724` and
`test_sod_pick_no_select_0204` that pinned the old second click were rewritten.

## Open

Nothing.

**Ruled by the user on 2026-12-04.** The question was whether Select On Design should
colour the nets and sources a session saves while the mode is up, as the pins are marked
(until then whether a click on a net adds its row or takes it back could be read only in
the Outputs pane and the CIW). The user: "when we select signals to save, we draw
ellipses for terminals but we are not coloring the nets (which is what Cadence does). So,
can you add the coloring of nets when user is selecting nets for saving?" Built as issue
1906. The debt `rule` 1903 is cleared.

**Looked at by the user on 2026-12-04**: "both of these are good", of the look step "a
second click on a picked wire removes its colour, and the CIW says took back trace". The
look debt `direct_plot_take_back_1903` is cleared.
