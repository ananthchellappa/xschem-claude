# 2412 — a second netlist with an instance name the parser cannot read ended the program: the parser's box ran the event loop inside the netlister

**STAMP:** `v1 claim=fixed tree=e46ec3a25 stamped=2026-12-29 fix=taken open=2`

## What a designer saw

A resistor on a sheet, `q`, the name `RA[3..` (or `RA[3..0..0]`), Return: the box `Syntax
error in identifier expansion`, OK. The button Netlist: the box, OK. Netlist again: the box,
OK, and the program was gone (`FATAL: signal 11`, an emergency save folder under `/tmp`).
It was so before issue 2404 too. A sheet where the name the parser cannot read is a net
label, or a pin of a symbol, did not end the program.

## The cause

`expandlabel()` (`src/parselabel.l`) raised its box itself, with `tk_messageBox`, from
wherever the name was met. A box runs the event loop until it is answered, and the name of
an instance is met in the middle of `prepare_netlist_structs()` (`src/netlist.c`):

1. the first netlist leaves its marks on the sheet (`xctx->hilight_nets` is set);
2. at the second netlist `prepare_netlist_structs()` allocates the node names of every
   instance, then `name_attached_inst()` hands the instance name to the parser, which
   raises the box;
3. the box covers the window, so the window's `<Visibility>` binding (`xschem.tcl`) runs
   `net_hilight_anim_update`, which asks `xschem get net_hilight_animated`;
4. `net_hilight_has_animation()` (`src/hilight.c`) calls `scan_animating_hilights()`, which
   calls `prepare_netlist_structs()` a second time; the sheet is not prepared yet, so
   `delete_netlist_structs()` and `delete_inst_node()` free the node names of step 2;
5. the box is answered, the first call goes on in `name_attached_inst()` with the freed
   names: `set_inst_node()` and `instcheck()` read them.

Seen with gdb and with valgrind, each in a bounded child on a private display, the real box
answered by its own button:

```
gdb:      SIGSEGV in instcheck() <- name_attached_inst() <- prepare_netlist_structs()
          <- spice_netlist() <- global_spice_netlist() <- xschem netlist
valgrind: Invalid read of size 1 at my_strdup <- set_inst_node <- name_attached_inst
          <- prepare_netlist_structs <- spice_netlist <- global_spice_netlist
          Address is 0 bytes inside a block free'd at my_free <- delete_inst_node
          <- delete_netlist_structs <- prepare_netlist_structs <- scan_animating_hilights
          <- net_hilight_has_animation <- xschem get net_hilight_animated
          <- Tk_BindEvent <- Tk_HandleEvent <- Tcl_DoOneEvent   (the box's event loop)
          Block was alloc'd at my_strdup <- prepare_netlist_structs <- spice_netlist
```

It took a second netlist because the animation asks nothing while the sheet has no mark,
and an instance name because a net label and a pin name are handed to the parser before
the node names of the instances are allocated.

## The cure

The parser does not raise a box any more. `expandlabel()` says its line on the terminal as
before and hands the text of the box to Tcl (`expandlabel_box()` calls
`expandlabel_box_post`, `src/xschem.tcl`), which raises the box once the program is idle,
over the window that was the top one when the name was met. No event loop runs inside
the parser, on any road: an instance name, a net label, a pin name; a netlist, a check,
File > Check and Save, a redraw, a highlight.

What moves for a designer: the box comes when the command that met the name has ended
(the netlist is written, the sheet is drawn), not in the middle of it. Its text, its
button and how often it comes are the same. Two names refused in a row are two boxes one
after the other. The text goes to Tcl as a word of its own, so a brace in a name cannot
cut it. A name longer than `PARSER_BOX_NAME` characters is cut in the box, not on the
terminal.

## The keyboard after the box

The box gives the keyboard back to the widget that had it when the box came up. Raised
when the program is idle, it comes up after the command has shown what it shows: a netlist
with an ERC error shows the Info window, the window manager gives that window the
keyboard, and the box put it back THERE. On a sheet whose pin name cannot be read (its
netlist has an `undriven node`) the first press of the Netlist key left the keyboard in
the Info window, and every later press wrote no netlist and brought no box.
`expandlabel_box_post` now notes the widget that has the keyboard when the name is met,
and `expandlabel_box_show` gives the keyboard to that widget, if it is still there, when
the box has gone. Row `L2404-Y1` presses the key twice in the drawing window and reads the
keyboard's place and the netlist file's time after each press.

## The guard

`prepare_netlist_structs()` marks the sheet (`netlist_prep_running` in its context) for
the time it works. A second call while the mark stands returns at once, before it touches
anything, and `scan_animating_hilights()` (the road of `xschem get net_hilight_animated`)
answers `nothing animates` while it stands. The program as it is has no event loop inside
`prepare_netlist_structs()`, so nothing in it reaches the guard; it is there for whatever
puts one there later.

## The rows

`tests/headless/test_label_parser_ends_2404.tcl`, rows `L2404-B1` to `L2404-B7` (display
arm): the REAL box comes up, runs its own event loop and is answered by its own button, in
a child under a memory ceiling and a timeout (`label_parser_ends_child.tcl`, mode `road`).

| row | road | the program before this issue |
|---|---|---|
| B1 | instance name `RA[3..`, three netlists | ended at the second netlist |
| B2 | instance name `RA[3..0..0]`, two netlists | ended at the second netlist |
| B3 | the name changed between the netlists | ended at the second netlist |
| B4 | checks, a netlist, Check and Save, redraws, a highlight, netlists | ended at the second netlist |
| B5 | a net label, the same kinds of step | went on |
| B6 | a pin of a symbol, the same kinds of step | went on |
| B7 | a second window open, netlists in both | ended at the second netlist |

Row `L2404-D3` (`a second netlist once more`) was green on the program that ended: its
child puts a proc that returns at once in the box's place, so the box's event loop never
ran. The row stays for what it reads (the text of the box); the B rows hold the road.

## Limits

1. The guard has NO ROW: no road of the program as it is runs the event loop inside
   `prepare_netlist_structs()`. It is held by a recorded run of a changed program, in which
   `expandlabel_box_post` raises the box at once (from inside the parser again), on the
   road of row B1: without the guard `FATAL: signal 11` at the second netlist, with the
   guard ten netlists in a row, ten boxes, the program goes on. The changed program and
   both records, and the closing read's repeat of both runs on the committed program:
   `doc/claude/left_1915_batch/receipts/B11b-guard.md`.
2. While the mark stands a second caller gets the structures as far as the first call has
   made them. `scan_animating_hilights()` does not read them then; every other caller that
   could come from a binding or a timer inside a preparation would. None is known.
3. The keyboard goes back to the widget that had it when the name was met. Where the
   program did not have the keyboard then, the box does as any box does.
4. The mark is per sheet; the function's own state (`for_netlist`, the table of unnamed
   nodes, the pass-through table) is one for the whole program. A second call for ANOTHER
   window's sheet is not kept out. Read, not shown by a run (the closing read's one try
   gave the same netlists with and without the ask).
5. The mark is cleared through the current context at the function's end. Were the
   current window changed inside the function, the other sheet's mark would be cleared and
   this sheet's would stand: every later netlist of that window would do nothing. No road
   of the program as it is gets there. Read only.

## Still open

1. Other boxes are raised from C: `alert_` from `has_included_subcircuit()`
   (`src/token.c`), from `src/save.c` and from `src/actions.c`. Whether one of them can
   come up in the middle of work that is not to be entered twice was not looked into here;
   none was seen to end the program.
2. A box raised when the program is idle comes up inside a later `update` of the same
   command, where one is run. SEEN: a netlist and `xschem new_schematic create_window` in
   one command: the box came up and was answered inside `new_schematic()`, whose window
   sizing runs `update`; nothing ended, the program went on. A key typed ahead while a
   long netlist runs gets there. No `update` was found in the files of the five
   netlisters.
