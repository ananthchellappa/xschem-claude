# 2292 — Session log: the tab bar's `+` and the tab menu's `Close tab` write their lines

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=1`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: things (2) and (3) of the card `session-log-door-lines-that-still-do-not-replay-as-the-session-went` (open card 20, `build`: the card's own recommendation, taken under the user's words of 2026-12-10) and the decision `tab-bars-plus-writes-no-line` of the live page (the driver's, under the user's words of 2026-12-11, which the user can still overrule). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_tab_bar_doors_write_their_lines_2292`, display
arm, red before the change).

- The `+` of the tab bar made a tab and wrote no line. The session then clicked a tab; the
  log held that click (`xschem new_schematic switch ...`) for a tab that no line had made,
  and the log given again stopped at it.
- `Close tab` in a tab's menu, on a tab that is NOT in front, wrote the close's line alone:
  given again, the line closed nothing of that tab (the tab in front was another one).
- `Close tab` on the one tab, answered `OK`, wrote no line at all: given again, the sheet
  stood with its edit. Answered `Cancel` it wrote nothing either (harmless).

## What it does now

- The `+` runs `tab_add_by_hand`: the windows are noted (`tab_door_state`), the tab is made,
  and `tab_door_log` writes `xschem new_schematic create` where a tab came and the comment
  `# declined: xschem new_schematic create` where none did (every place taken).
- THE TAB'S OWN LINE STANDS BEFORE THE CLOSE'S LINE, WHICHEVER DOOR CLOSES. The close's line
  names no tab (`xschem exit`) or closes its tab only where that tab is in front (`xschem
  new_schematic destroy <tab>`), and a tab comes in front by roads that write no line (the
  product's own switch, a script's). Measured on 2026-12-14 on the part as it first stood (rows
  taken red on it before the cure): with a second tab open and the bench's
  tab brought in front by such a road, File > `Close schematic` and the tab menu's `Close
  tab` wrote `xschem exit` alone; the log given again closed the OTHER tab, drew the
  session's wire on the bench and its `xschem save` wrote `tb.sch` (140 bytes for 119); the
  mirror case left two tabs for the session's one. Now the close itself writes the line of
  the tab that is closed, with its sheet (`tab_line_log`), before its own line: in
  `destroy_tab()` (`src/xinit.c`), the one place every close of a tab but the main
  window's passes, and in the tabbed arm of the `exit` branch of `xschem_cmds_e()`
  (`src/scheduler.c`) that closes the main window's own sheet. `tab_ctx_cmd`, arm `close`,
  no longer writes that line itself; it still names the tab that is in front again after
  the close. A `Close tab` of another tab that was given up at its box leaves that one
  line of the bench's tab.
- AT A CLOSE THAT WRITES A WAY UP, THE TAB'S LINE STANDS BEFORE THE LINES OF THE WAY UP. A tab
  that is closed below its top level writes its way up into the log (`xschem backup
  carried_release above`, each `xschem go_back 0`): the close that asks walks the tab
  (`hierarchy_close`), the close without a word writes the lines only
  (`carried_levels_release()`, `carried_levels_release_wide()`, `src/save.c`). Those lines
  name no tab, and the tab's line stood after them, right before the close's. Measured on
  2026-12-14: two tabs, each one level down in a block, the first brought in front by a
  road that writes no line and closed by Ctrl-w. Given again, `xschem go_back 0` was
  carried out in the tab in front, the tab's line then found another sheet in its tab and
  stopped the replay: three tabs for the session's two, a wire the session had drawn in
  the other tab's block dropped by that way up, the wire after the close not drawn; no
  file was written. Now each of the three places writes the tab's line first, the place
  alone (`tab_line_way_up`), and the close's own writer writes no second one for that tab
  (`tab_line_log`, where the engine calls it with no proc around it). With tabs only.
  Rows `W1`, `W2`; suite 2232 rows `C1`, `C2` (turned: the order of the tab's line and the
  way up is their claim).
- ... AND BEFORE THE SAVE OF THE CLOSE'S OWN QUESTION. A close that asks saves the sheet on
  screen right at its `Yes` (`hierarchy_ask`), before the walk: the save's line stood
  before the tab's. Measured on 2026-12-14: a tab one level down in a block with an edit,
  another tab with an unsaved wire in front, the block's tab brought in front by a road
  that writes no line, Ctrl-w answered `Yes`. Given again, `xschem save` was carried out in
  the tab in front: the replay wrote the OTHER tab's sheet with its unsaved wire (140 bytes
  for 119), and the way up then dropped the block's edit, which the session had saved (158
  bytes for 179). Now `hierarchy_ask` writes the tab's line before that save
  (`tab_line_way_up save`: the place alone below the top level, with its sheet at the top
  level), as `quit_save_window` does for a Quit, and `hierarchy_close` writes no second one
  before the walk (`tab_line_way_up keep`). A close that is answered `Cancel` at a later
  question, after that save, leaves the tab's line and the save's in the log: given again
  they bring that tab in front, where the session had it, and save what the session saved.
  With tabs only. Rows `Y1` to `Y4`; on the one tab `K8`, `K9`.
- WHAT `tab_line_way_up` NOTES OF A CLOSE IS LET GO ON EVERY WAY OUT OF `hierarchy_close` BUT
  THE ONE THAT CLOSES THE TAB: a question cancelled, a walk that stopped, an error out of
  `hierarchy_ask` or `hierarchy_carry` (the error is passed on after). An error out of the
  walk left the note standing, and the next close of that tab by another door then wrote no
  tab's line: the log given again stopped at that close's line. Rows `E1`, `E2`.
- CTRL-W ON THE ONE TAB WRITES THE LINE OF THE CLEAR. With one tab the close clears the
  sheet, and the engine writes no line of that: the key left nothing in the log, at the
  top level and one level down (there the tab's line and the way up, and nothing after),
  and the log given again went on in the sheet the session had dropped. Now the key
  writes there the line File > `Close schematic` writes (`close_one_tab`, called first
  thing by `close_schematic_window` after its early answers; the line is `tab_close_line`'s
  for the state right before the clear): `xschem exit` where nothing was left unsaved,
  `xschem exit force` where the sheet at the top level held unsaved work the close's
  question was answered `No` to. A close answered `Cancel` writes no line of the key.
  Given again, such a log ends on the cleared sheet as the session did, and a save after
  it writes no file the session did not write. Rows `K1` to `K9`.
- A WAVEFORM VIEWER'S WINDOW BESIDE IT DOES NOT MAKE THE ONE TAB TWO. The engine keeps a place
  for a viewer's window, which holds no schematic, and counts it (`xschem get ntabs`); the
  key and the tab menu's `Close tab` told the one tab by that count. Measured on
  2026-12-14: the bench in the one tab, a Waveform Viewer's window open (an ASE-L session
  brings one), Ctrl-w, a wire: the sheet was cleared, the viewer's window stayed, and the
  log held the wire alone; given again, the wire was drawn on the bench the session had
  dropped. `Close tab` did the same; File > `Close schematic` wrote `xschem exit` there.
  Now both ask `one_tab_stands`: the main window's sheet is in front, the engine has no
  other schematic to bring into it (`xschem get close_ends`, the test of the `exit`
  branch's own arms), and every other place it keeps is a viewer's window
  (`window_is_viewer`). The close itself is as it was, and so is the viewer's window after
  it; only the line is new. With a viewer's window and a second tab nothing differs.
  Rows `V1` to `V10`. Row `WA2194-R4` of `test_ase_run_entries_write_run_line_2194` was
  turned by it: the part of a session's log after the box's `Stop it and close` ends with
  the key's `xschem exit` now, and given again it ends on the cleared sheet, as the session
  did (it ended on the bench the session had dropped).
- `xschem new_schematic destroy <tab>` THAT CLOSES NOTHING, AS A LINE OF A LOG GIVEN AGAIN,
  STOPS THE REPLAY (`replay_close_stop()`, the dispatcher's `new_schematic` branch): one
  sentence in the Command window says which line, that it closed no tab or window, and why
  (no tab or window of that name is open; the tab of that name is not in front; the close
  was not carried out), and that no later line was carried out. It said its reason on
  stderr alone and the replay went on with one tab more than the session had (row `A7`).
- On the one tab `tab_close_line` gives the line: `xschem exit`; `xschem exit force` where
  the sheet held unsaved work that the box's `OK` let go; the comment `# declined: xschem
  exit` where the box was answered `Cancel`.
- A log of such a session, given again in a fresh xschem, ends as the session ended.

## Limits

- Left by the card's own recommendation, a box being the safe side: a second tab closed
  with `OK` asks again at a replay; `xschem exit force` given again leaves the autosave file
  of the edits the session dropped; one level down the `OK` of File > `Close schematic`
  writes the bare `xschem exit`; a typed `xschem exit` stays a live line.
- A replayed `xschem exit force` over work that was unsaved before the replay began is
  refused, as before (`replay_quit_line_force`).
- Where another door wrote the tab's line right before the close (a click on the tab, then
  its close), the line stands twice in a row: the close's writer cannot know the last line
  the log holds (the engine keeps none). Harmless at a replay.
- (CURED BY ISSUE 2313 on 2026-12-17: with separate windows too the window's line stands
  before the way up of a close and before the save of the close's own question, where the
  log has another window in front. The text below is what was measured before.) With separate windows the way up of a close is
  written as before, with no line of the window before it, and so is the save of the
  close's own question: given again, the way
  up itself is carried out in the window the replay has in front, which can be another
  window than the session's (measured on 2026-12-14, two windows, each one level down, the
  first closed with Ctrl-w, then a wire and a save: `xschem go_back 0` went up in the
  OTHER window, and the save wrote that window's bench, 179 bytes for 158, where the
  session wrote the main window's sheet). Issue 2232, Limits.
- Ctrl-w on the one tab over a sheet that is empty and unnamed already writes no line
  (nothing is cleared that a replay would have to clear); File > `Close schematic` writes
  `xschem exit` there.

## Open (the user's to decide)

1. CONFIRM. The one tab closed with `OK` over unsaved work is written `xschem exit force`,
   so that the log given again lets the same edits go without the box. Options: as built;
   `plain` (write `xschem exit`, which asks again at a replay).

## Tests

`tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl` (display arm only): rows
`R2292-P1` to `P4` (the `+`), `C1` to `C9` (`Close tab`), `A1` to `A7` (the tab's line before
the close's by three doors; the stop of a `destroy` that closes nothing), `W1`, `W2` (a tab
one level down closed by Ctrl-w: its line before the way up), `Y1` to `Y4` (a close that
saves at its question: the tab's line before the save's; the files a replay writes against
the session's, byte for byte; `Yes` then `Cancel`), `E1`, `E2` (a close whose walk raises an
error holds nothing back), `K1` to `K9` (Ctrl-w on the one tab: the line of the clear at the
top level, one level down, answered `No`, `Cancel`, `Yes`; given again, with a save after
it), `V1` to `V10` (a Waveform Viewer's window beside the one tab: Ctrl-w with nothing
unsaved, answered `No`, `Cancel`, one level down; given again; a guard with a second tab;
the tab menu's `Close tab`), `G1`, `Z`. Rows
`C5` and `G1` read the lines word for word and were turned: the tab's line is the
close's to write. The rows that save put the fixture's files back as they were after each
second xschem. Tip `ctrl-w-on-the-one-tab-is-a-log-line`.
