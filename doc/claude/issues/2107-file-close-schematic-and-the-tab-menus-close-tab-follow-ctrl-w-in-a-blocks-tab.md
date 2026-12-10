# 2107 — In a block's tab, File > `Close schematic` and the tab menu's `Close tab` follow Ctrl-w's rule

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=1`

Item C of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`file-close-schematic-and-the-tab-menus-close-ask-differently-from-ctrl-w-in-a-blocks-tab`
of the batch's decision page, answered by the user on 2026-12-09 with `same` ("The two
entries follow the key's rule in these two states too."). First written down as open card 6
of `doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R11-C-fix.md`.

## What a user did and saw

A bench edited in the first tab; one of its blocks opened in a second tab (File > `Open
selected schematic in new window`). The second tab holds the bench above its block, but the
edit is the first tab's. Ctrl-w and the window's close button know that (issue 2077): they
do not ask about a sheet above that the tab only carries while another tab still holds it
with its edits. File > `Close schematic` and the tab menu's `Close tab` followed that rule in
one state only (the tab never left its block and edited nothing: no box, since the tenth
round). In two states they still named the bench:

- the block's tab went up to the bench and came down again, nothing edited: the two entries
  asked `tb.sch: UNSAVED data: want to exit?`, where Ctrl-w is silent;
- the block edited in its tab: `blk.sch, tb.sch: UNSAVED data: want to exit?`, where Ctrl-w
  asks about the block alone.

Nothing of the bench was lost on either answer; two doors of one tab asked differently, and
the box named a sheet that was not at stake.

Why: the two entries run the engine's `xschem exit`, whose box named every level of the tab
that holds edits. Only issue 2077's first mark (a level a door gave the tab) was asked there;
the rule Ctrl-w's questions apply level by level (`carried_level()`) was not.

## What it does now

The two entries apply Ctrl-w's rule in those two states too. Their box is still the
engine's, with `OK` and `Cancel` (which box they ask with is issue 2050's Open 1 and stays
the user's).

- Up and down, nothing edited: no box; the tab closes. The first tab keeps the bench, its
  `*`, its edit and its autosave file (bytes and time); it is asked about the bench at its
  own close.
- The block edited: `blk.sch: UNSAVED data: want to exit?`. `Cancel` leaves the tab, its
  edit and everything else. `OK` closes the tab and drops the block's edit, as this box
  always did; the bench's file, the first tab's `*`, its edit and its autosave file are as
  they were. To keep the block's edit: File > `Save` in that tab first; the entry then
  closes the tab with no box.
- Both at once (up and down, then the block edited): the box names the block alone.

What the doors onto the close of a block's tab ask now, state by state (the bench edited in
the first tab, which still shows it):

| state of the block's tab | Ctrl-w, and the window's close button | File > `Close schematic`, the tab menu's `Close tab` |
|---|---|---|
| opened by the door, nothing edited | no question (issue 2077) | no box (tenth round) |
| went up to the bench and down, nothing edited | no question (tenth round) | no box (now; it named the bench) |
| the block edited | `Ask Save` about the block alone (`Yes`, `Cancel`, `No`) | the box about the block alone (`OK`, `Cancel`) (now; it named the bench too) |
| the tab edited the bench itself | `Ask Save` about the bench | the box names the bench, as before |
| the first tab is gone | `Ask Save` about the bench | the box names the bench, as before |

The session log after the silent close holds one `xschem go_back 0` for each level the tab
was down, before the line of the tab's close, as issue 2077's silent close writes them: a
replay ends on the bench, where the session ended.

Functions: `carried_levels_release_wide()`, `close_names_own_sheets()` (new, `src/save.c`),
`ask_drop_unsaved()` (one line), the `exit` arm of the dispatcher (`src/scheduler.c`). Suite:
`tests/headless/test_close_entries_follow_ctrl_w_2107.tcl` (the display arm; row L1 with the
action log on).

## Limits

- The box of the two entries cannot save, and its `OK` drops the block's edit (issue 2050,
  Open 1; issue 1997, Open 2; issue 1978, Open 7). Ctrl-w's `Yes` saves it.
- After `OK` at the box the session log holds the tab's close and no way up, as before this
  change: only the silent close writes the way up.
- The same bench under two spellings of its path: the entries name the bench (the safe
  side), as Ctrl-w asks about it there (issue 2077).
- While a netlist, a print or a list of the hierarchy is under way in a window the entries
  do what they did (issue 1924).
- Without a display `xschem exit` asks nothing and closes, as before.
- `xschem exit` typed in the Command window or run by a script on a display takes the same
  lines of the engine, as it took issue 2077's: it follows the rule too.
- A window of its own that a door opened on a block (the tabbed interface off) goes through
  the same lines of the engine; it was read, not driven.

## Open (the user's to decide)

1. With the block edited the two entries now name the block alone, in a box whose `OK` drops
   that edit, where Ctrl-w's box can save it. Which box the two entries ask with is issue
   2050's Open 1 (and issue 1997's Open 2): `Ask Save` there too, or as it is.
