# 1961 — A block opened beside its bench asks `Already open` first

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=5`

The card `descend-in-new-tab-two-views-no-question` of the decision page of the batch
`doc/claude/left_1915_batch/`, answered by the user on the evening of 2026-12-07 with `ask`,
built in the batch's seventh round (a first cut, and a second pass after the second reader,
`/home/analog/gbs15/driver/verify7_O.md`). It settles Open 5 of issue 1954. Receipt:
`doc/claude/left_1915_batch/receipts/R7-O-fix.md`. Suite:
`tests/headless/test_block_beside_bench_question_1961.tcl` (registered, both arms).

## What a user did and saw

On a test bench with an unsaved edit, the block selected, one of the doors that open the
block beside its bench: a new tab or window came up one level down, on the block, and nothing
was asked. That tab holds the bench above the block: its way back up lands on the bench with
the first tab's unsaved edit, and from then on the two take over each other's unsaved edits,
with nothing said. It is what the `Already open` box of issue 1954 warns of at the other doors.

## The doors, as the user's form has them

| door | in the user's form (Cadence-style keys) | with the stock keys |
|---|---|---|
| File > `Open selected schematic in new window` (and the palette's command) | the menu entry | the entry, and its key Alt-e |
| the Descend form, `New tab` or `New window`, with the block selected | the key `e` | the key `e` |
| the same by the pick: the key with nothing selected, then a click on the block | the key `e` | the key `e` |
| the block read-only in a new window | Ctrl-Shift-x | (no key) |

In the user's form Alt-e is another command (`Return to top`); it opens nothing and asks
nothing. Alt-E (a new xschem process) is not asked: the new process opens the block's own
file as its top sheet, holds no bench above it, and no process can see another one's tabs.

## Why

`open_sub_schematic` and `hi_descend_newwin` open the sheet the asking window shows in a new
tab or window (`xschem schematic_in_new_window force`, which asks nothing), copy the levels
above into it and descend. No road of issue 1954 was passed. In the first cut the question
was put there, but it is asked only of a request that carries the mark of a door a hand uses
(issue 1954's rule), and three doors carried none: the key of the Descend form is a Tk
binding that calls `hi_descend` itself, the pick ends in an idle turn, and Ctrl-Shift-x is a
binding of the Cadence-style keys.

## What it does now

At every door of the table the same box, with the same title, words and buttons, comes
before anything is opened (`already_open_beside_ask`). As the product prints it on the
bandgap bench:

  > tb_bandgap.sch is already open in this tab or window.
  >
  > Two tabs or windows on one sheet do not keep their unsaved edits apart: only one of them can keep the sheet. When one of them comes back up from a block while the autosave file holds edits the other one made meanwhile, the Command window says whose edits it shows.
  >
  > To be safe, edit this sheet in one of them only.
  >
  > OK opens it all the same. Cancel opens nothing.

(The box's second paragraph reads so since issue 2040, which made a tab that comes back up show its own sheet or say whose edits it shows. Before, its second sentence was: `When one of them goes down into a block and comes back up, it shows the edits the other one made last, and its own can be gone, with nothing said.`)

- **`OK`** (the default; Enter takes it) opens the tab or window on the block, as before.
- **`Cancel`** opens nothing: no tab, no window, and the sheet, the level, the selection, the
  unsaved edit, the title and the autosave file are as they were.
- **The sheet it names** is the one the asking tab shows: the bench at the top, the block when
  the request comes from one level down (the new tab then opens two levels down).
- **With windows instead of tabs** the same box comes; `Cancel` leaves no window behind.
- **Who is asked** is issue 1954's rule: a request through a door a hand uses. The key of the
  Descend form marks its request (`hi_descend_keybind_script`), the pick carries the mark of
  the click that ended it through its idle turn (`hi_descend_pick_done`), and the binding of
  Ctrl-Shift-x marks its own (`src/cadence_style_rc`). Script text that calls
  `open_sub_schematic`, `hi_descend` or `cadence::descend_into_inst_newwin_ro` itself is not
  asked and gets the tab it got. Without a display nothing can be asked.

Measured on the bandgap bench as the user starts it, off screen, on a 1366x768 screen under a
window manager, keys generated in the window that holds the keyboard (log `p8_1366.log` of
the receipt's folder): the key `e` with `x1` selected and `New tab`; the key `e` with nothing
selected, a click on `x1`, `New tab`; the key `e` and `New window`; Ctrl-Shift-x: at each the
box `Already open`, 366x402 at 489,214, `OK` at 568,580 and `Cancel` at 684,580, all inside
the screen; after `Cancel` one window and no new tab. `OK` at the key `e` with `New tab`: the
tab on `bandgap.sch`, read-only, one level down. The File menu's entry was measured in the
first cut at both screen sizes (the same box; at 1920x1080 at 569,319).

## Limits

- **The box comes every time** a hand opens a block beside its bench: the new tab always
  holds the sheet the asking tab shows. It warns and prevents nothing.
- **`OK` with a wire in hand** ends the wire in the first tab. That is older: on the code
  before this issue the same door, which asked nothing, ends it the same way (measured on
  both builds, `probe_wire_before.log`, `probe_wire_after.log`). `Cancel` keeps it in hand.
- With the autosave off the new tab's bench is the bench as on disk, not the first tab's
  edit (the second reader's measurement); the box's words speak of edits that cross.
- With nothing selected the File entry opens the sheet itself once more and asks the older
  question of issue 1954, after the autosave file was written (older; not changed here).

## Open

1. **The first sentence.** Built: issue 1954's words unchanged, naming the bench (`...
   is already open in this tab or window.`), though the user asked for the block. The
   alternative: a sentence of its own that names the block and says that the new tab holds
   the bench above it.
2. **Every time, or only with unsaved edits.** Built: every time, as the card says. The
   alternative: only when the bench (or a sheet above it) holds unsaved edits.
3. **A block opened read-only** (the browse setting, Ctrl-Shift-x) is asked too: the bench
   above it can still be edited after the way back up. The alternative: not asked there.
4. **The File menu shows `Alt+E` beside the entry in the user's form**, where Alt-e is
   `Return to top`. Older; not changed here. The cure would show the key the form really has,
   or none.
5. **Script text** is not asked (issue 1954's rule, Open 7 there holds here too).
