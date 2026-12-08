# 1988 — More sentences said in the Command window alone get a short form in the schematic window's status line

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=5`

Item N of the eighth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the night of 2026-12-07
(`other-sentences-said-in-the-command-window-alone`, option `schematic`; issue 1970, Open 1),
built, read by a second reader (`/home/analog/gbs15/driver/verify8_N.md`) and repaired in a
second pass the same night. The receipt is `doc/claude/left_1915_batch/receipts/R8-N-fix.md`;
the probes and logs are in `/home/analog/gbs15/R8/N/`.

## What a user did and saw

In the user's layout the Command window lies under the schematic window. Issue 1970 gave
twelve doors of the schematic window a short form in that window's own status line. These
were left, and were measured on the code before this issue:

- **The property form.** Click a device of a library, `q`, empty the `Cell` row (or type a
  cell that is not there, or a view that is no symbol), `Apply`. The master stays as it was,
  and the only word of it is in the Command window: `Library/Cell/View must all be set —
  master unchanged`, or `no 'symbol' symbol view for sky130_tests_ase/no_such_cell — master
  unchanged`. The status line of the schematic window said nothing.
- **The way down into a new tab when every place is taken.** The editor has a fixed number
  of places for windows and tabs. With all of them taken: key `e` on a block, the Descend
  form, `New tab`, `OK`. Nothing was said anywhere, and the tab made last was taken over: it
  showed another sheet and afterwards showed the block, one level down under the bench. An
  edit in that tab that was not saved was gone from the window with no question, and the
  bench's autosave file was written again. The sentence the card names, `hi_descend: could
  not open a new window/tab`, was never said on this road: the editor's command answered
  that it had opened a place when it had not, and `hi_descend_newwin` went on with the name
  of the place made before.

Three more things the card names were measured and are NOT changed (see Limits):
`Create device OP .save file` (a box says it already), `hi_descend: no views found for ...`
and `hi_descend: no view "..." for ...` (no key or menu entry reaches them).
`hi_descend: cannot descend into ...` is issue 1982's (item W of the same round).

## What it does now

Each line below is said through issue 1970's `xschem::field_say`, the way out first; the
Command window keeps the whole sentence, once, as before.

| door | Command window | status line |
|---|---|---|
| property form, a row of Library / Cell / View empty, `Apply` or `OK` | `Library/Cell/View must all be set — master unchanged` | `Fill Library, Cell and View, all three: master unchanged (Edit properties)` |
| property form, nothing is found under the three names | `no 'symbol' symbol view for sky130_tests_ase/no_such_cell — master unchanged` | `Name a cell and a view that exist: no 'symbol' view for sky130_tests_ase/no_such_cell (master unchanged)` |
| property form, the View row names a view the cell has, which is no symbol | `no 'schematic' symbol view for sky130_tests_ase/bandgap — master unchanged` | `Name a symbol view in the View row: 'schematic' of sky130_tests_ase/bandgap is not one (master unchanged)` |
| the Descend form, `New tab` or `New window`, every place taken | `hi_descend: could not open a new window/tab` | `Close a window or tab, or choose Current window: no new one could be opened` |

**The property form's line goes when it has stopped being true.** An `Apply` or `OK` that the
form takes (the rows as they were, or a master that changes) takes the form's own line down
when the status line still reads it (`slickprop::lcv_field_down`); a line that came after it
is left alone. Otherwise the editor's own rule takes it down (issue 1970: the next click,
the next thing the editor says, or a few seconds and a move of the pointer).

**The full house.** `hi_descend_newwin` now counts the places first (`hi_descend_house_full`),
before it asks, writes, unselects or opens anything. With every place taken it refuses
(`hi_descend_no_place`): the sentence in the Command window, the short form in the status
line when the way down was pressed, and nothing else happens: no question is asked, the
editor stays on its sheet and level with the block still selected, no tab is taken over, a
tab with an unsaved edit keeps the edit, its mark and its title, and no autosave file is
written or written again. After the opening it also asks that a place was really made
(`newwin_open_ok`, the check `open_sub_schematic` already had), so that the name of an older
place is never used. A way down that is typed or said by a script (`hi_descend inst=x1
target=new_tab`) is refused the same way and answered in the Command window alone.

The cures, followed in the user's start right after the refusal: key `e` again (the block is
still selected), `Current window`, `OK`: the window goes down into the block. One tab
closed, then key `e`, `New tab`, `OK`: the new tab opens on the block (the question of issue
1961 comes first, as before).

## What did not change

- The Command window's sentences, word for word, and their count.
- `xschem::field_say` and the rule that takes a held line down (issue 1970; the user's answer
  `leave` on how long a short form stands).
- The way down with a place free: into the current window, a new tab or a new window.
- No C: `xschem schematic_in_new_window` answers as it did.

## Limits

- **`Create device OP .save file` gets no line in the status line.** The card's "Today" was
  wrong for this door: its refusal is said in a box in front of the schematic window, with
  the reason and the way out (for example `Save the sheet first (File > Save), then run it
  again`), and the Command window keeps the same words. A first cut added a line; the second
  pass took it out again.
- **`no views found` and `no view "..."` get no short form.** No press reaches them: a wire or
  a text alone selected counts as nothing selected (the way down then asks for a click, which
  it says in both places already), every device that is selected has at least its symbol
  view to offer, and the Descend form offers only the views there are. A typed `hi_descend
  view=...` is answered in the Command window, where it was typed.
- **The status line is in view only when the schematic window fits the screen.** In the
  user's start the window opens at its saved 1307x1040 on a screen of 1366x768 and of
  1920x1080 alike, and the status bar's lower edge is then at y=1120, below the screen
  (older than this issue; it becomes a question of its own). With the window made to fit,
  the status line is a label of 873 pixels at 1366x768 and of 1427 pixels at 1920x1080; the
  four lines need 506, 752, 781 and 562 pixels there (the second and third on the names
  above; they grow with the names of the library and the cell). A narrower window cuts a
  line at its end; the way out is first in each.
- The number of places is the editor's own limit, which Tcl cannot ask for: it is written
  once in `hi_descend_house_full`, and the suite fills the house with the editor's own
  command and asks that the count is the editor's (refused when the editor takes no more,
  opened with one place free).
- The full house was filled with tabs (the user's setting), not with windows.
- Other doors that open a new window or tab were measured in a full house and are not
  changed (the receipt's list): `open_sub_schematic` on a block refuses in both places and
  takes over nothing, but writes the bench's autosave file first and drops the selection;
  with nothing selected it says nothing and opens nothing.
- A Waveform Viewer window takes one of the places; an ASE-L window takes none. With a
  viewer open the house is full one tab earlier, and `Close a window or tab` stays a true
  way out (measured by the closing read of the second pass).
- A property-form line longer than the editor's own record of the status line
  (`statusmsg_text` in `src/xschem.h`) would not be taken down by a later Apply or OK:
  `slickprop::lcv_field_down` compares its line with that record. Read, not driven; no
  library here has names of that length.

## Rows

`tests/headless/test_more_sentences_in_status_line_1988.tcl`, registered in both lists of
`tests/run_regression.tcl`. The house is filled for real, with no stand-in.

- P1, N1 (a redraw says nothing again), P2, PV (the View row `schematic` on a cell that has
  that view): the property form's lines. Red on the code before this issue.
- PF1, PF2: the cure followed takes the line down. Red on the first cut.
- D4 (a script), D5, D5b (pressed): the full house. Red on the code before this issue and on
  the first cut.
- Guards: D3 (a typed way down: the Command window alone), D6 (one place free: the new tab
  opens), D7 (the way down goes down), D8 (places free: a scripted way into a new place
  opens it, with a display and without), N2, N3 (a later line stands and is left alone),
  P3, H9, H10.

## Open

1. A typed `hi_descend ...` gets no line in the status line (nothing a script says goes
   there). The other way: say it whenever a display is there.
2. The click on empty space that ends the way down's pick says `hi_descend: descend cancelled`
   in the Command window alone (so does ESC, by the same proc). Not built.
3. The property form's corrections of a device limit (`warning: ...`, one per correction) are
   in the Command window alone. Not built: the card names the sentences about the master.
4. The other doors of a full house (Limits, last point): whether `open_sub_schematic` and a
   typed `xschem new_schematic create` count the places first and say so.
5. The schematic window opens at its saved size on a smaller screen, with the status bar
   below the screen's edge (Limits, third point).
