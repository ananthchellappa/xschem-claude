# Tenth round, item R: issues 2068, 2069, 2070 (receipt)

9 December 2026. Copy `/home/analog/g10r` (a linked worktree, detached at `70c93099c`); nothing
committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R10/R/` (`logs/`, `reh/`). The
unrepaired Tcl, kept before the first change: `/home/analog/gbs15/R10/R/pre_src` (a copy of
`src/`; the binary of that moment is `p1/xschem`; no C was changed).

**The last state is the last pass** (section `## Last pass` below: papers and cards only, and
one sentence of the quiz bank), on top of the repair pass (section `## Repair pass` below: the second reader's
report `/home/analog/gbs15/driver/verify10_R.md`, the rulings `/home/analog/gbs15/R10/rulings10_R.md`,
points RP1 to RP7). Where an older section and that one differ, that one holds. The first
cut's Tcl is kept as `/home/analog/gbs15/R10/R/p1_src` (usable with `XSCHEM_SHAREDIR`, as
`pre_src` is for the code before the item).

**Procs changed** (full names):
`ase::run_refuse` (src/ase.tcl); `ase::saved_save_body`, `ase::saved_default_name` (src/ase.tcl);
`ase::ui::refusal_ciw_front`, `ase::ui::run_for_window`, `ase::ui::do_netlist_recreate`,
`ase::ui::camp_run`, `ase::ui::campres_rerun`, `ase::ui::confirm` (one more argument, `over`,
default `{}`; in the repair pass: a `<Return>` binding on its `Cancel` button, and it notes the
dialog that asked in `ase::ui::confirmfor`), `ase::ui::rdel_delete`, `ase::ui::rdel_go`,
`ase::ui::rdel_fill`, `ase::ui::rsel_fill`, `ase::ui::rsel_saved_rows`, `ase::ui::rsave_dialog`,
`ase::ui::rsave_ok` (in the repair pass: two more arguments, `asked` and `askdir`, default `{}`)
(src/ase_window.tcl). **Changed in the repair pass only**: `ase::ui::confirm_drop` (drops only
the box its dialog asked for), `ase::ui::confirm_owned_by` (one line: it notes the owner, so
that the box of Save State is still dropped with its form).
**Procs added**: `ase::ui::ciw_front` (in the repair pass it also puts a session's own box,
`<session window>.confirm`, back above the Command window), `ase::ui::confirm_over` (in the
repair pass: `wm transient`), `ase::ui::saved_unreadable_say`,
`ase::ui::lbl_saved_unreadable`, `ase::ui::lbl_rsave_unreadable` (src/ase_window.tcl);
`ase::saved_unreadable` (src/ase.tcl). **Array entries added**: `ase::ui::dlg(<key>,unread,rsel)`,
`ase::ui::dlg(<key>,unread,rdel)` (the sentence a dialog's line holds; per session window and
per dialog); `ase::ui::confirmfor(<box>)` (the dialog a box was asked by, `{}` for none). **Bindings added at run time**: `<Map>` on `<dialog>.status` (set and taken off by
`ase::ui::saved_unreadable_say`), one more `<Destroy>` script on the dialog that asked (added by
`ase::ui::confirm_over`). **Not changed**: `ase::run_ciw_raise` (its body is the second showing of the new
way, and row RG6 of `test_ase_core` reads it), `ase::ui::ciw_raise_plain`, `ase::ui::kbd_back`,
`ase::saved_list`, `ase::saved_delete`, `ase::ui::door_refused`. No C function. No number is
left unused: 2068, 2069 and 2070 each have their file.
**Quiz**: four questions added (topics `Run key on the sheet`: now 3; `ASE-L saved results`: now
6, the cap); the proof of `run-key-refused-minimized-ciw` follows the procs (its three clauses
about the raise now read `ase::ui::ciw_front`).

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_R2.md`: the repair pass holds; no
HIGH, no MEDIUM, 2 LOW made by the pass, both papers) and the rulings
`/home/analog/gbs15/R10/rulings10_R2.md` (points L1 to L5), 9 December, 10:57 to about 11:08.
PAPERS AND CARDS ONLY. The one product file touched is the quiz bank (one sentence of one
explanation); no proc, no suite and no proof changed, so the family was not run again;
`test_startup_quiz` ran on both arms after the change. Nothing committed; `snap.sh R 3` taken.

- **L1 (C1)**: the explanation of the quiz question `results-delete-box-over-dialog` ended "its
  OK writes over the result it named, whatever name the dialog shows by then", which is not what
  the product does. It now ends: `With another name typed in the dialog, its OK writes over
  nothing: it asks about that name if it exists, and saves if it is new.` (419 of the 420
  characters the bank allows for an explanation; the proof is as it was.)
  `test_startup_quiz`: `ALL PASS (505 checks)` without a display, `ALL PASS (590 checks)` on the
  display arm (`logs/lp.txt`).
- **L2 (C2)**: issue 2069, Limits, one line: the box `<name> exists. Overwrite?` names the name,
  never the Directory; after the Directory is changed under the box to one that holds a result
  of that name too, `OK` writes nothing and the box comes back with the same words, now about
  the folder in the dialog.
- **L3 (C3, this receipt's F5; older, NOT built)**: the new card **Open R6** (recommendation
  first: the box starts with the keyboard on `Cancel`, as the overwrite box of Session > `Save
  State` does; second question: the Delete box by the same rule, recommended the same; other
  option: leave). No code. Run AS TYPED at 1366x768 in a throwaway HOME
  (`reh/sc/f5.tcl`, `reh/logs/typed4_f5.txt`): Return in `Save As` with `r10a` typed: the box
  `r10a exists. Overwrite?` on the middle of the Save dialog, the keyboard on its `OK`, the
  result's own file still there; Return once more: the box gone, the Save dialog closed, the
  file gone (`ls`: `No such file or directory`): written over. Then Results > `Delete…`, the
  row, `Delete`, Return: `Deleted 1 saved result.`, the list empty. Left by File > `Quit
  Xschem`, `Save State?` `No`; nothing new in the tree.
- **L4**: the card **Open R5** has the closing reader's state as its step 7 and in its words:
  with the box up, Results > `Delete…` chosen again leaves the dialog with no row selected, the
  box in view above it, and the box's `OK` still deletes the row it was asked for. Its later
  steps were renumbered (the replaced result is now `r10c` made from `r10d`). Run AS TYPED
  again (`reh/sc/f4.tcl`, `reh/logs/typed4_f4.txt`): step 6 `r10a` deleted with `r10b` shown
  selected; step 7 the dialog shows no row selected, the box on the dialog's middle and above
  it, `OK`: `Deleted 1 saved result.`, the list empty; steps 9 and 10 the replacement deleted,
  `ls` shows `r10d` alone.
- **L5**: this section; `## Cards` opens with the list of the cards as they now stand (twelve:
  Look R1 to R4, Confirm R1 to R3, Open R5, Open R6, Defect O1 to O3). The looks that need the
  user's own X server are Look R1 and Look R3, whose step 6 is RP1's. Confirm R3 and Defect O2
  are not named in the last rulings' list of cards: they stand as written, for the driver to
  keep or drop.
- **Checks**: `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10r`: `terminators: 2
  (want 2)`, `hcases: 342 … dups=0`, `dcases: 284 … dups=0`, both ending with
  `test_no_untitled_litter`, `quiz: complete=1 questions=308 dups=`; `tclsh
  tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **Load**: the machine stood above 14 when this pass was ready to start; the launchers waited
  five times 60 seconds in all (`logs/waited3.txt`, `logs/waits3.txt`: four before
  `test_startup_quiz`, one before the first card), then every start was made below 14. One
  process tree at a time, all at `nice -n 15 ionice -c 3`.

## Repair pass

After the second reader's report (`/home/analog/gbs15/driver/verify10_R.md`: 2 HIGH older, 2
MEDIUM, 6 LOW) and the rulings (`/home/analog/gbs15/R10/rulings10_R.md`, points RP1 to RP7), 9
December, from 10:08. Tcl only; nothing committed; `snap.sh R 2` taken. Every new row was seen
red by running this copy's suite with the kept source folders: the FIRST CUT
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R10/R/p1_src`, made before any change of this pass and
byte for byte `snap_R1`) and BEFORE the item (`…/R/pre_src`); logs
`logs/rp2-test_ase_results_box_over_dialog_2069-{p1,old,disp}.log`,
`logs/rp-test_ase_run_key_refused_keyboard_2068-{p1,disp,wmnone}.log`,
`logs/rp-test_ase_results_box_over_dialog_2069-wmnone.log`.

| point | what was built | row | red on the first cut | red before the item |
|---|---|---|---|---|
| RP1 (F3) | `wm transient $w $over` in `ase::ui::confirm_over`, set before the box is shown: the window manager keeps the box above the window it stands on (the dialog; the session window when the dialog is not on the screen) | 2069 **W8**: the box up, Results > `Delete…` chosen again and the dialog raised; a move asked after the raise shows that the window manager has carried the raise out; then `wm stackorder <box> isabove <dialog>` | yes, `{1 1 1 0}` | yes, `{1 1 1 0}` (under it too, but beside it) |
| RP2 (F5) | `ase::ui::ciw_front` raises every session window's `.confirm` box again after the Command window, as it does the two boxes of a close | 2068 **R6**: a box of the session where the Command window is, a run under way, the run key: the Command window above the sheet, the box above the Command window, the keyboard on the sheet | yes, `{1 1 1 1 0 1}` | the suite's older rows are red there |
| RP3 (F6) | each box notes the dialog it was asked by (`ase::ui::confirmfor`, set in `ase::ui::confirm` and `ase::ui::confirm_owned_by`); `ase::ui::confirm_drop` drops only that one | 2069 **W9**: the Delete dialog has asked once; a box asked with no dialog (as Session > `Load State` asks) is up; the Delete dialog closed: the box stays and its `OK` does its own command | yes, `{0 0 0}` | no (green: before the item nothing dropped a box) |
| RP4 (F2) | `bind $w.btns.cancel <Return> "destroy $w ; break"` in `ase::ui::confirm`: Return with the keyboard on `Cancel` cancels. Nothing else: Return on `OK` proceeds, the keyboard starts on `OK`, Space, Escape, the corner as they were; `ase::ui::confirm_safe_default` untouched | 2069 **W10** (Delete: the result's folder is on the disk and on the list, the dialog says nothing), **W11** (`exists. Overwrite?`: the result's own file is still on the disk, the Save dialog stays), **W13** (Session > `Load State`, the real door: the unsaved edit is still in the session; and Return with the keyboard on `OK` loads) | yes: W10 `{1 1 1 0 0 {Deleted 1 saved result.}}`, W11 `{… {0 1} 0}`, W13 `{… 0 0 {0 0 0}}` | yes, the same three values |
| RP5 (F1) | the box's command is `ase::ui::rsave_ok $key 1 $name $dir`; `ase::ui::rsave_ok` confirmed with another name or Directory in the dialog falls back to the unconfirmed road | 2069 **W12**: `keep` asked, `other` typed under the box, `OK`: both results' own files on the disk, a box `other exists. Overwrite?` up; a NEW name typed under the box, `OK`: saved under it, nothing written over; the name left as asked, `OK`: `keep` written over, `other` not | yes, `{… {0 0} {no box} 0 …}` (`other` written over) | yes, the same |
| RP6 (F10) | the 2069 suite's header names W2 as the guard it is; W2, W3, W8 (2069) and R2, B1m, B3 (2068) print `skip:` with the reason when no window manager is live (2069 asks it by minimizing a scratch window; 2068 by its own minimize) | `AUDIT_WM=none`: 2069 `ALL PASS (10 checks)` with `skip:` W2 W6 W8 W3; 2068 `ALL PASS (10 checks)` with `skip:` R2 B1m B3 | | |
| RP7 | papers: see below | | | |

**The sibling of RP5, measured first** (`/home/analog/gbs15/R10/R/p2/p_sibling.tcl`,
`logs/rp-sibling.log`, 1366x768 under openbox): two more states of the bench, `st_a` and `st_b`.
Session > `Save State`, View `st_a`, `OK`: the box `Overwrite State` asks `State glib/bench/st_a
exists. Overwrite?` (the keyboard on its `Cancel`). `st_b` typed in View under the box (the box
still names `st_a`), `OK` in the box: `st_a WRITTEN, st_b untouched`. **Not a sibling**: that
box's command carries the library, cell and view it asked about (`ase::ui::save_state_ok`: `set
go [list ase::ui::do_save_state_as $key $l $c $v]`); it does not read its form again. No code,
no card. (Where that box comes up is Defect O2.)

**RP7, papers.** Issue 2070's Limits have the reader's three lines (F7: the folder not
searchable; one result's own folder unreadable; a dangling link or a file in the folder's
place). Issue 2068, the comment over `ase::ui::ciw_front` and this receipt say "the menu entry
Tools > `Netlist and Run (ASE-L)`" where they said "the run key under a campaign" (F8); issue
2068's Limits and the Defect O1 card say the key says nothing in three states. Issue 2069 says
the last state (the box stays above; Return on `Cancel`; the name the box asked; the sibling's
measurement; Open 3 and 4 for F4). The Defect O3 card says what a replay does (F9) and waits
for `Status: Ready`. The quiz question `results-delete-box-over-dialog` follows RP1, RP4 and RP5
(its explanation and four more clauses of its proof). Look R3 has one more step (RP1). F4 is
NOT built: Open card R5 below.

**What this pass ran** (the last state; `run_suites.sh [--nogui]`, `env -u DISPLAY
AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, one at a time, the load read before each
start: it stood between 5 and 10, no wait; verdict lines `logs/rpfam.txt`). No file of `src/`,
`tests/` or `doc/claude/issues/` changed after this batch's own rows had begun (the three issue
files were edited before `test_issue_stamp`, the last suite of the batch, started).

| suite | without a display | display arm (1920x1080, openbox) |
|---|---|---|
| `test_ase_run_key_refused_keyboard_2068` | PASS (2) | PASS (13) |
| `test_ase_results_box_over_dialog_2069` | PASS (1) | PASS (14) |
| `test_ase_saved_folder_unreadable_2070` | PASS (5) | PASS (9) |
| `test_ase_run_key_minimized_ciw_2013` | PASS (2) | PASS (13) |
| `test_ase_run_key_1764` | PASS (4) | PASS (18) |
| `test_ase_delete_gone_result_2015` | PASS (11) | PASS (14) |
| `test_ase_saved_results_1705` | PASS (79) | PASS (92) |
| `test_ase_save_browse_1763` | PASS (2) | PASS (12) |
| `test_ase_run_says_no_netlist_1984` | PASS (2) | PASS (18) |
| `test_altf5_ciw` | NORESULT ((exit 0 — binary never reported)) | PASS |
| `test_results_dialog` | PASS (31) | PASS (57) |
| `test_ase_campaign_while_running_1939` | PASS (13) | PASS (22) |
| `test_ase_core` | PASS (696) | PASS (696) |
| `test_home_isolation` | PASS (123) | PASS (123) |
| `test_startup_quiz` | PASS (505) | PASS (590) |
| `test_registered_banner_1626` | PASS (10) | PASS (10) |
| `test_ase_simchoice_1395` | PASS (31) | PASS (31) |
| `test_no_untitled_litter` | PASS (21) | PASS (21) |
| `test_issue_stamp` | PASS (102) | PASS (102) |

- At 1366x768 (`AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`, `logs/rpf-*-1366.log`): 2068 `ALL PASS
  (13 checks)`, 2069 `ALL PASS (14 checks)`, 2070 `ALL PASS (9 checks)`.
- With the action log on (`run_suites.sh --logdir`): 2068 13, 2069 14, 2070 9, all PASS.
- With no window manager (`AUDIT_WM=none`): 2068 `ALL PASS (10 checks)`, three `skip:`; 2069 `ALL
  PASS (10 checks)`, four `skip:`.
- `test_altf5_ciw` without a display: `NORESULT`, as on the code before (older, unregistered).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10r` and `tclsh
  tests/headless/issue_stamp.tcl`: as in the first pass (`dups=0`, both lists end with
  `test_no_untitled_litter`; `ISSUE-STAMP: ok (0 problems)`).
- Cards AS TYPED at 1366x768 in a throwaway HOME, one start each (`reh/logs/typed3_r3.txt`,
  `typed3_o3.txt`, `typed3_f4.txt`): Look R3 with its new step 6 (the box up, Results > `Delete…`
  chosen again: the box above its dialog, its middle on the dialog's, the keyboard on `OK`);
  Defect O3 with the wait for `Status: Ready` (the run ended 5.5 s after the presses; then
  File > `Quit Xschem`, `Save State?` `No`: no box about a run came); Open R5, every step (step
  6: `r10a` deleted with `r10b` selected in the dialog; steps 8 and 9, the two terminal lines
  typed with the box up: the replacement deleted, `ls` shows `r10b` alone). After each: nothing
  new or changed in the tree, no `~/.xschem/simulations`, no recent list.

**One more older thing met in this pass, not built (F5 of this receipt's findings).** Return in
the `Save As` field of Results > `Save…` raises the box, and Return once more answers it: the
keyboard starts on `OK`. `Save State` has the cure for exactly this
(`ase::ui::confirm_safe_default`: the keyboard starts on `Cancel`). The ruling for RP4 says
"nothing else changes", so it is left and put to the driver.

## What is built

### "Today", measured first on the unrepaired code

Each of my suites was run with `XSCHEM_SHAREDIR=/home/analog/gbs15/R10/R/pre_src` (the source
folder as it was before my first change; the same binary), on the display arm under openbox at
1920x1080 and without a display (`logs/t1-2068-old-disp.log`, `logs/t1-2069-old-disp.log`,
`logs/t1-2070-old-disp.log`, `logs/b1-*-oldnogui.log`). What the cards say of today holds, with
these additions:

- **The run key during a run** (card `run-key-refused-during-a-run-…`): ten presses with nothing
  clicked between: `answered 1 of 10, the keyboard on the sheet after 0 of 10, the Command
  window in front after 1 of 10` (another run: `2`, `1`, `2`: the race is sometimes won once).
  A press gave the keyboard to the Command window and those that followed went nowhere.
- **`the editor is busy`** (card `editor-is-busy-sentence-…`): said once, the Command window
  stayed under the sheet, with the session window in view and minimized. The card's "You press
  the run key" is the menu entry in practice: see F1.
- **The box** (card `question-box-of-results-delete-…`): on the suite's bench at 1920x1080 the
  dialog stood at `+1+766` and the box came up at `+109+608`. Also today: `Close` in the Delete
  dialog left the box up, and its `OK` then deleted (row W5).
- **The folder** (card `results-delete-and-save-on-a-folder-…`): Results > `Delete…` and `Save…`
  raise out of the menu entry (`couldn't read directory "…/saved/glib/bench/": permission
  denied`), with the Delete dialog up behind (0 rows, an empty line) and the Save dialog built
  in part. **What `Select…` lists on such a folder** (the card: "was not read"): the dialog
  opens with NO row in its Saved list, not even `Last run`, and an empty line; the listing's
  raise is swallowed there. `OK` of a Save dialog already open: `Save failed: couldn't read
  directory "…": permission denied`, nothing written.

### 2068 — the run key's two other refusals

One proc for the new way, `ase::ui::ciw_front`: the body that issue 2013 built inside
`ase::ui::refusal_ciw_front` (nothing while a box holds the pointer and the keys; the plain
raise with its bounded wait, `ase::ui::ciw_raise_plain`; where that does not show, the second
showing `ase::run_ciw_raise` and the keyboard given back, `ase::ui::kbd_back`; the two boxes of
a close put back above; nothing without a display or without a Command window).
`ase::ui::refusal_ciw_front` keeps its own conditions (the run key, the session window
minimized) and ends in it. The doors:

- `ase::run_refuse` (the run key during a run, through `ase::ui::do_run`; the session's entries
  during a run, through `ase::ui::busy_said`; a script's `ase::run`): asks `ase::ui::ciw_front`
  where that proc exists, else the older raise.
- `ase::ui::run_for_window`: the `editor is busy` sentence (the menu entry Tools > `Netlist and
  Run (ASE-L)`: the key itself is skipped while the editor is busy) now brings the Command
  window forward (it did not at all), and its campaign arm (the same menu entry under a
  campaign) takes the new way.
- `ase::ui::do_netlist_recreate`, `ase::ui::camp_run`, `ase::ui::campres_rerun`: one line each,
  `ase::run_ciw_raise` replaced by `ase::ui::ciw_front`.

Where the sentence is read: in the Command window, which is in front of the sheet after the
key; in the user's key set that window also comes forward with Alt+F5.

### 2069 — the box over its dialog

`ase::ui::confirm` takes the dialog that asked as a fifth argument; `ase::ui::confirm_over`
places the box before it is first shown (withdrawn, measured, `wm geometry`, shown): centred on
the dialog, moved inside the screen with the frame the window manager put around the dialog
(read as the difference between `wm geometry` and `winfo rootx`/`rooty` of the dialog), and ties
the box to the dialog (`ase::ui::confirm_drop`, the helper the box of Save State has). The two
callers that pass their dialog: `ase::ui::rdel_delete` (`Delete 1 saved result?`) and
`ase::ui::rsave_ok` (`<name> exists. Overwrite?`). "The other small boxes of the Results dialogs
that have the same cause": that one. The two other callers of `ase::ui::confirm` (Session >
`Load State`, the overwrite question of Save State) pass no dialog and are as before: Defect O2.

### 2070 — the folder that cannot be read

`ase::saved_unreadable` names the folder when it is there and cannot be read. Asked by:
`ase::ui::rsel_saved_rows` (no listing: `Last run` alone for Select, nothing for Delete),
`ase::ui::saved_unreadable_say` at the end of `ase::ui::rdel_fill` and `ase::ui::rsel_fill` (the
sentence on the dialog's line; lifted at the next fill that can read the folder, where it still
stands; before the dialog is first shown the sentence waits for the line's `<Map>`, so that the
Select and the Delete dialog open at the size they always have and the sentence wraps inside:
a first cut put it up before the showing, and the Delete dialog opened 80 pixels taller at the
user's start line and the Select dialog 68 pixels taller on the suite's bench; at the user's
start line the Select dialog is 743 pixels high with or without the sentence, its lower edge
5 pixels above the edge of a 1366x768 screen, as before), `ase::ui::rdel_delete` (nothing selected on such a folder: the fill again, so the
sentence stays instead of `Nothing selected.`), `ase::ui::rdel_go` (no fill while the folder
cannot be read: issue 2015's answer keeps its rows selected), `ase::ui::rsave_dialog` (the
sentence at the open), `ase::saved_default_name` (no listing), `ase::saved_save_body` (refused
with the sentence before the listing; nothing written).

The sentences, as the product prints them (the suite's bench):

> The folder of the saved results, …/grun/saved/glib/bench, cannot be read, so its saved results
> are not listed: make that folder readable, then choose Results > Delete… again.

(`… Results > Select… again.` in the Select dialog) and

> The folder of the saved results, …/grun/saved/glib/bench, cannot be read, so nothing can be
> saved there: make that folder readable, or name another Directory, then press OK.

Each cure was followed right after its failure, in the state the failure leaves (rows W1, W1b,
W2, W3): the folder made readable and the entry chosen again: the list is back and the sentence
gone; the folder made readable and `OK` pressed again in the Save dialog that stayed: saved, the
dialog closes.

## The rows, and how each was seen red

Every red was taken by running the suite of this copy with the source folder of before my first
change (`XSCHEM_SHAREDIR=/home/analog/gbs15/R10/R/pre_src`), on the display arm and without a
display; no C was changed, so the binary is the same.

(The repair pass added row R6 to the 2068 suite and rows W8 to W13 to the 2069 suite: see
`## Repair pass` for them and their reds. Now: 2068 has 13 rows, 2069 has 14.)

**`test_ase_run_key_refused_keyboard_2068`** (12 rows in the first pass; 2 without a display). Red before: G1 (no
such proc), D1 (the doors named the older raise: `ase::run_refuse`, `ase::ui::camp_run`,
`ase::ui::campres_rerun`, `ase::ui::do_netlist_recreate`, `ase::ui::refusal_ciw_front`,
`ase::ui::run_for_window`), R1 (ten presses during a run: `{1 0 1 1}`, another run `{2 1 2 1}`,
for answered, keyboard, in front, still running), R2 (session window minimized, the key
twice), R3 (a Command window the user closed), R4 (the plain raise stood in for as ignored:
the keyboard was left on the Command window), R5 (`Netlist and Run` and Netlist > `Recreate`
asked in the session window and `Run Campaign` in the Campaign form during the run, the
keyboard in that window before: `{1 1 0 1} {1 1 1 1} {1 1 0 1}` for had it, said, still has it,
Command window above the sheet: at two of the three it went to the Command window), B1 and
B1m (the editor busy: the Command window stayed under the sheet), B3 (the box of a close: the
Command window did not come forward). Green before and after, guards: B1c (the cure as the
sentence names it: the key again starts the run), B2 (a box that holds the pointer and the
keys is not covered). A real run is under way for R1 to R5: a stand-in simulator holds while
a file is there. The key is typed on the sheet as row RK9 of `test_ase_run_key_1764` types it;
the keyboard is read after the product's own watch has ended (bounded), no fixed sleep is a
proof. Window manager: openbox (`AUDIT_WM` unset is the launcher's default; the suite prints it).
G1 was red in this pass's first run with the action log on (`run_suites.sh --logdir`: a Command
window exists from the start there, so the new way had a window to bring forward and answered
1): the row now expects 1 exactly where there is a Command window.

**`test_ase_results_box_over_dialog_2069`** (8 rows in the first pass; 1 without a display). Red before: G1, W1 (the
box not on the dialog), W3 (Save's box), W5 (the box stayed after `Close` and its `OK` deleted:
`{0 0}`), W6 (session and schematic windows minimized), W7 (the suite raised: five arguments).
Green before and after, guards: W2 (inside the screen with the dialog dragged off it: the window
manager kept its own placing inside too), W4 (`Cancel`, Escape, the box closed: nothing deleted;
`OK`: deleted).

**`test_ase_saved_folder_unreadable_2070`** (9 rows; 5 without a display). Red before: C1 (no such
proc), C2 (the offered name raised), C3 (`Save failed: couldn't read directory …`), C4 (the rows
raised), W1 and W1b (the Delete entry raised), W2 (Select: 0 rows, an empty line), W3 (the Save
entry raised). Guard: C5 (a readable folder lists and saves). The folder is made unreadable
inside the suite's own scratch (mode 000, not as root: a user who reads it gets one `skip:`),
and put back (also at the suite's end, whatever happened).

## What was run

(The first pass. The last state's table is in `## Repair pass`.)

Everything through `tests/headless/run_suites.sh [--nogui] <suite>` with `env -u DISPLAY
AUDIT_DISPLAY=private` at `nice -n 15 ionice -c 3`, one suite at a time, the load read before
each start (`/home/analog/gbs15/R10/R/fam.sh`; verdict lines in `logs/final1.txt`, and
`logs/final3.txt` for what was run again after the last edit). The display arm is a private
Xvfb at 1920x1080 under openbox. No whole regression. The table is the last whole pass
(`logs/final1.txt`); the 2068 suite got its row R5 after it and was run again on both arms with
the fences (`logs/final3.txt`), which is the count shown for it.

| suite | without a display | display arm (1920x1080, openbox) |
|---|---|---|
| `test_ase_run_key_refused_keyboard_2068` | PASS (2) | PASS (12) |
| `test_ase_results_box_over_dialog_2069` | PASS (1) | PASS (8) |
| `test_ase_saved_folder_unreadable_2070` | PASS (5) | PASS (9) |
| `test_ase_run_key_minimized_ciw_2013` | PASS (2) | PASS (13) |
| `test_ase_run_key_1764` | PASS (4) | PASS (18) |
| `test_ase_delete_gone_result_2015` | PASS (11) | PASS (14) |
| `test_ase_saved_results_1705` | PASS (79) | PASS (92) |
| `test_ase_save_browse_1763` | PASS (2) | PASS (12) |
| `test_ase_run_says_no_netlist_1984` | PASS (2) | PASS (18) |
| `test_altf5_ciw` | NORESULT ((exit 0 — binary never reported)) | PASS |
| `test_results_dialog` | PASS (31) | PASS (57) |
| `test_ase_campaign_while_running_1939` | PASS (13) | PASS (22) |
| `test_ase_core` | PASS (696) | PASS (696) |
| `test_issue_stamp` | PASS (102) | PASS (102) |
| `test_home_isolation` | PASS (123) | PASS (123) |
| `test_startup_quiz` | PASS (505) | PASS (590) |
| `test_registered_banner_1626` | PASS (10) | PASS (10) |
| `test_ase_simchoice_1395` | PASS (31) | PASS (31) |
| `test_no_untitled_litter` | PASS (21) | PASS (21) |

- The same three suites of mine at 1366x768 (`AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`, through
  `tests/headless/gated_xschem.sh` so that the whole output is kept: `logs/f1-*-1366.log`,
  `logs/f2-*-1366.log`): 2068 `ALL PASS (12 checks)`, 2069 `ALL PASS (8 checks)`, 2070 `ALL PASS (9
  checks)`.
- With the action log on (`run_suites.sh --logdir`, as the whole regression's display lane
  runs): my three suites pass (`logs/final3.txt`); the first such run had row G1 red (see the
  rows) and one had the new row R5 red on its fixture (the Campaign form was not open), both
  repaired and run again.
- `test_altf5_ciw` without a display gives no result, on the code before too (F4).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10r`: `terminators: 2 (want 2)`,
  `hcases: 342 entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 284 entries,
  last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=308 dups=`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The simulator: no suite of mine starts one (each registers a stand-in shell script and calls
  `test_sim_registry_isolate`). The cards as typed ran the copy
  `/home/analog/gbs15/R9/simbin/ngspice` (first in `PATH`, `set num_threads=2` in the throwaway
  HOME's `.spiceinit`), one run at a time.

## Files changed (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2068-ase-l-the-run-keys-two-other-refusals-bring-the-command-window-forward-and-leave-the-keyboard-on-the-sheet.md
?? doc/claude/issues/2069-ase-l-the-box-of-results-delete-comes-up-over-its-dialog.md
?? doc/claude/issues/2070-ase-l-a-folder-of-saved-results-that-cannot-be-read-gets-a-sentence-in-the-three-results-dialogs.md
?? doc/claude/left_1915_batch/receipts/R10-R-fix.md
?? tests/headless/test_ase_results_box_over_dialog_2069.tcl
?? tests/headless/test_ase_run_key_refused_keyboard_2068.tcl
?? tests/headless/test_ase_saved_folder_unreadable_2070.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy when it was handed over.)
Nothing committed. Nothing was written into the user's tree, `~/.xschem`, `~/.xschem/simulations`
or any other tree; the scratch workareas of the cards lived in throwaway HOMEs under
`/home/analog/gbs15/R10/R/reh/` and were removed after each run.

## Join with U, J, B and the others

Read: `git -C /home/analog/g10u show f2928cd00`, `git -C /home/analog/g10j show ba449ebe4`,
`git -C /home/analog/g10b show af019b234`, `git -C /home/analog/g10x show e4fd49a37` and item Y's
commit `0c6df3400` in `/home/analog/g10y`, each for `src/ase_window.tcl` and `src/ase.tcl`, by
proc. **No proc of mine is changed by any of them**; the hunks do not meet. Per file:

**src/ase.tcl**
- `ase::run_refuse` (changed): after the sentence it asks `::ase::ui::ciw_front` where that proc
  exists, else `ase::run_ciw_raise`. Keep: the sentence first, the message returned.
- `ase::saved_unreadable` (added, after `ase::saved_root`).
- `ase::saved_save_body` (changed: six lines before `set live`): keep the refusal BEFORE
  `ase::saved_find` (the listing raises on such a folder).
- `ase::saved_default_name` (changed: its listing guarded).
- Y changed `ase::output_card_sources` here: elsewhere in the file.

**src/ase_window.tcl**
- `ase::ui::ciw_front` (added, after `ase::ui::refusal_ciw_front`); `ase::ui::refusal_ciw_front`
  (its tail is now the call). Keep in `ase::ui::ciw_front`: the grab asked first; the plain raise
  before the second showing; `ase::ui::kbd_back` only after the second showing; the two boxes
  (`ase::ui::campquit_win`, `ase::ui::runquit_win`) raised last. J changed
  `ase::ui::runquit_answer`, `ase::ui::runquit_close_when_ended`, `ase::ui::lbl_runquit_text`,
  `ase::ui::close_ask_each`, `ase::ui::close_ask_pending`, `ase::ui::askclose_words`: the box
  `A simulation is running` is still `ase::ui::runquit_win`, which is all `ase::ui::ciw_front`
  asks of it (row B3 of the 2068 suite; rows W4b of the 2013 suite).
- `ase::ui::run_for_window` (the busy arm: two lines), `ase::ui::do_netlist_recreate` (one
  line), `ase::ui::camp_run` (one line), `ase::ui::campres_rerun` (one line): each
  `catch {ase::run_ciw_raise}` became `catch {ase::ui::ciw_front}`. The two lines in
  `ase::ui::camp_run` and `ase::ui::campres_rerun` STAY in R (the driver's ruling: measured good
  by the second reader with a real campaign and a real Re-run Point; K did not touch
  `src/ase_window.tcl`, W's builder is told of both lines): keep `ase::ui::ciw_front` on them. Row D1 of the 2068 suite goes red on any proc of
  `ase::` or `ase::ui::` that names the older raise by itself.
- `ase::ui::confirm` (a fifth argument `over`, default `{}`; one line before its `return`),
  `ase::ui::confirm_over` (added after it). Callers that pass a dialog: `ase::ui::rdel_delete`,
  `ase::ui::rsave_ok`. B's change is `alert_` in `src/xschem.tcl`; this box is not an `alert_`
  and not a Tk message box: nothing meets.
  **Since the repair pass `ase::ui::confirm` has a binding of its own on its `Cancel` button**
  (`bind $w.btns.cancel <Return> "destroy $w ; break"`: Return with the keyboard on `Cancel`
  cancels) and sets `ase::ui::confirmfor($w)`; `ase::ui::confirm_over` sets `wm transient`.
  For B's join: B's rule (the corner and Escape answer the safe answer) is `alert_`'s; this
  form's corner and Escape already destroy the box, and Return on `Cancel` is now safe too;
  the two do not share a line. For U's join: the binding and the transient touch no window
  the editor draws in and no step of a run's end; `ase::ui::ciw_front` now also raises
  `<session window>.confirm` after the Command window (a raise of a box, never of a sheet or
  a Waveforms window). `ase::ui::rsave_ok` has two more arguments with defaults; the callers in
  the tree are its own dialog's (`ase::ui::rsave_dialog`: the `OK` button and two `<Return>`
  bindings, unchanged) and the box's command. `ase::ui::confirm_drop` and
  `ase::ui::confirm_owned_by` (the box of `Save State`) are changed by a few lines: keep
  `set confirmfor($w) $owner` in `ase::ui::confirm_owned_by`, or that box is no longer dropped
  with its form. No suite stands in for `ase::ui::confirm` or renames
  it (`/usr/bin/grep -rn 'ase::ui::confirm\b' tests/headless/*.tcl` for `proc` and `rename`:
  nothing).
- `ase::ui::rdel_delete`, `ase::ui::rdel_go`, `ase::ui::rdel_fill`, `ase::ui::rsel_fill`,
  `ase::ui::rsel_saved_rows`, `ase::ui::rsave_dialog`, `ase::ui::rsave_ok`,
  `ase::ui::saved_unreadable_say` (added after `ase::ui::saved_relist`),
  `ase::ui::lbl_saved_unreadable`, `ase::ui::lbl_rsave_unreadable` (added before
  `ase::ui::lbl_rdel_unreadable`). Keep in `ase::ui::rdel_go`: no fill while the folder cannot be
  read (row W3 of `test_ase_delete_gone_result_2015`: the row stays selected and `press Delete
  again` works).
- U changed `ase::ui::annot_refresh_after_run` and `ase::ui::run_finished` and added
  `ase::ui::annot_front_back` and `ase::ui::back_to_pointer_win`; Y changed
  `ase::ui::do_run_existing`, `ase::ui::log_notice`, `ase::ui::netlist_lacks_why`,
  `ase::ui::run_finished`: none of them mine.

**How my raise and U's way back meet at the end of a refused Run key.** They do not run in the
same moment. (U's receipt asks of this item: nothing after its line in `ase::ui::run_finished`.
I add no step to `ase::ui::run_finished` or to the end of a run at all, so U's line stays the
last idle step there; and I did not touch `test_netlist_lacks_said_at_run_end_2011`.) U's `ase::ui::back_to_pointer_win` is scheduled by `ase::ui::run_finished`, after
the plot of a run that ENDED; a refused key starts no run, so nothing of U's runs for it.
`ase::ui::ciw_front` changes the stacking order only (and, after a second showing, gives the
keyboard back to the widget that had it); it never changes which window the editor is on
(`xschem new_schematic switch`, `xschem callback_key_window`). What can follow: the run that
was under way ends after a refused key, with the Command window now in front of the sheet.
U's proc then asks which window the pointer is in: over the Command window (it covers that
part of the sheet) it does nothing, as for any window that is not a sheet; over a part of the
sheet that is in view it makes that sheet the editor's. Neither moves the Command window or the
keyboard. (The door named here "the run key under a campaign" in the first pass is the menu
entry Tools > `Netlist and Run (ASE-L)`: the key itself is skipped under a campaign.) Rows that would catch a wrong join: R1 of the 2068 suite (ten presses during a run:
the keyboard on the sheet, the run goes on), U's `test_run_end_back_to_pointer_window_2081`, and
one merged check that neither copy can run alone: a run under way, the key refused, the run
ends with the pointer resting in the sheet: the keyboard on the sheet, the editor on the sheet,
the Command window where the refusal left it.

**tests/run_regression.tcl**: three lines in each list, before `test_no_untitled_litter`
(`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10r`: `hcases: 342 … dups=0`,
`dcases: 284 … dups=0`, both last entries `test_no_untitled_litter`).
**src/startup_quiz_bank.tcl**: one block of four questions under `# Issues 2068, 2069, 2070.`,
before `# Issue 1964.`; and three clauses of the proof of `run-key-refused-minimized-ciw`.
Topic `ASE-L saved results` is at its cap of six after this: another item that adds a question
there passes the cap (row A of `test_startup_quiz`).

## The states beside the item, and what each did

2068 (rows of the suite unless said):
- The session window in view (R1) and minimized (R2, B1m): the Command window in front of the
  sheet, the keyboard on the sheet; the session window stays as it was.
- A Command window the user closed (R3): on the screen again, in front; the keyboard back on
  the sheet; the key again is answered.
- A display that ignores a plain raise (R4, stood in for): the second showing, the keyboard
  given back; both presses answered.
- A box that holds the pointer and the keys (B2): the sentence is said, nothing is brought
  forward. The box of a close that holds nothing (B3): it stays above the Command window.
- The session window's own entries during a run (R5; as typed: Confirm R1): the session window
  stays in front with the sentence over its status bar and keeps the keyboard; the Command
  window lies above the sheet under it. (As typed the keyboard stayed where it was at each
  press: on the Simulation Log window, which had just taken it at the run's start, at the
  first; in the session window at the second.)
- No display (G1; the whole family on `--nogui`): nothing is asked of Tk.
- The action log on (`--logdir`): all rows; the log gets nothing new (F2).
- The Tip of the day: closed before the steps of every card (it came up 3.3 s after each
  start); not driven over a refused key in this round (issue 2013's limit stands: the Command
  window comes above it).
- A SECOND SESSION WINDOW ON THE BENCH (as typed at 1366x768, `reh/logs/typed2_r6.txt`; Tools >
  `Launch ASE-L` a second time only brings the one window forward, so the second was opened by
  `ase::open_state sky130_tests_ase tb_bandgap ngspice_state1` typed in the Command window): a
  run under way in the first, the key twice on the sheet: `ase: 2 ASE-L sessions are open on
  sky130_tests_ase/tb_bandgap; Netlist and Run goes to the one used last, …` and the refusal,
  each time; the Command window in front, the keyboard on the sheet. The OTHER session window
  shows `Status: Ready` and no line over its bar (the key's refusal is said in the Command
  window alone, as before).

2069:
- The dialog where the window manager put it, dragged most of the way off the screen (bottom
  right, top left), with the session window and the schematic window minimized, not on the
  screen at all (a script's call), with the Tip of the day up: the box is on its dialog (or
  inside the screen beside it), above it and above the Tip, the keyboard on `OK`.
- `Cancel`, Escape, the box's close button: nothing deleted, nothing said. `OK`: deleted.
- `Close` in the dialog under the box: both gone, nothing deleted.
- The Save dialog's `<name> exists. Overwrite?`: on the Save dialog; gone with it.
- A second session window on the bench (`typed2_r6.txt`): `Delete` pressed in both windows'
  Delete dialogs on the same result: two boxes, each on its own dialog's middle. `OK` in the
  second: `Deleted 1 saved result.` there. `OK` in the first, which was still up: `r10c is
  already gone: it was removed somewhere else after this list was filled, and nothing was
  deleted now.` (issue 2015's sentence); nothing else was removed.

2070:
- The folder unreadable when a dialog opens (W1, W2, W3); made unreadable under a Delete dialog
  that lists it and the entry chosen again (W1b; as typed: Confirm R3); `Delete` with nothing
  selected; `Delete`, `OK` on a selected row with the folder unreadable (row W3 of
  `test_ase_delete_gone_result_2015`: issue 2015's sentence, the row still selected, `press
  Delete again` works after the cure); `OK` in the Save dialog, then the cure, then `OK`.
- A user who reads a folder of mode 000 (root): one `skip:` line for the suite.
- Not a folder of the results but one above it that cannot be entered: reads as no saved
  results, as before (read in the code, `ase::saved_list`, not driven; issue 2070, Limits).
- A second session window on the bench (`typed2_r6.txt`): with the folder unreadable both
  windows' Delete dialogs say the sentence over an empty list; readable again and the entry
  chosen in the second window alone: its list is back and its line empty, while the first
  still shows the sentence over an empty list until its own entry is chosen again (the
  sentence is said at a fill, not when the folder changes: issue 2070, Limits).

## What changed that nobody asked for (measured against the Tcl of before, `pre_src`)

1. The doors of the session window that are refused during a run (`Netlist and Run`, `Run`,
   `Export for Optimizer…`, Netlist > `Recreate`, `Run Campaign`, `Re-run Point`) and the menu
   entry Tools > `Netlist and Run (ASE-L)` under a campaign: the keyboard now stays in the window that was pressed in (under openbox it
   went to the Command window before). The chosen option names "the doors that use the older
   raise"; Confirm R1.
2. At all those doors and at the run key: while a box holds the pointer and the keys nothing is
   brought forward (before: the Command window was raised all the same), and the two boxes of
   a close stay above the Command window (before: only at issue 2013's door). Not reachable by
   hand at a door of the session window (a box that holds the pointer takes the press).
3. A box of a Results dialog goes away with its dialog (before: it stayed, with a live `OK`).
   Confirm R2.
4. On a folder that cannot be read: Select lists `Last run` (before: nothing); a dialog asked
   again is emptied; `Delete` with nothing selected keeps the sentence (before: `Nothing
   selected.`); `OK` of Save says the new sentence (before: `Save failed: couldn't read
   directory …`); the name Save offers is the plain one (before: the dialog was not built).
   Confirm R3.
5. For scripts: `ase::ui::rsel_saved_rows` and `ase::saved_default_name` no longer raise on such a
   folder; `ase::saved_save` answers the new sentence; `ase::ui::confirm` takes one more
   optional argument.
6. After the cure in the Select dialog the line says what the dialog says of its armed result
   (`Using tb_bandgap_ase.raw.`, or `Pick a result, or type the path of one.` when none is
   armed), where a dialog opened on a readable folder with no armed result has an empty line.

7. (The repair pass, each ruled by the driver.) Return with the keyboard on `Cancel` cancels in
   the three boxes of `ase::ui::confirm` (before: it did what `OK` does). `OK` in `<name> exists.
   Overwrite?` with another name or Directory typed under the box asks about that name or
   saves it as new (before: it wrote over the other result unasked). The box belongs to the
   window it stands on for the window manager (`wm transient`): it stays above it (what else
   a window manager does with such a window, minimizing it with its dialog for one, was not
   measured).

## Decisions that are the user's

- The other doors take the new way too (Confirm R1). The alternative: the run key alone.
- A box goes with its dialog (Confirm R2). The alternative: it stays until answered.
- What the three dialogs show on such a folder (Confirm R3).
- The run key itself says nothing while the editor is busy (Defect O1, older, not built).
- The two other boxes of the same kind are still placed by the window manager (Defect O2,
  older, not built).
- Every press of the run key, refused or not, is a live line of the session log (Defect O3,
  older, not built).

## Gaps I know of

- The user's own X server: nothing was measured there (nothing may be started there). Look R1
  is the look it needs; issue 2068, Open 1.
- `Run Campaign` during a run is read by row R5 of the 2068 suite (the keyboard stays in the
  Campaign form); it was not driven as typed. `Re-run Point` during a run and the menu entry
  Tools > `Netlist and Run (ASE-L)` under a campaign (the other arm of `ase::ui::run_for_window`):
  their one changed line each is fenced by row D1, and `test_ase_campaign_while_running_1939` is
  green on both arms; no row of mine reads the keyboard after them (the second reader measured
  both with a real campaign and a real Re-run Point: the keyboard stays where it was pressed).
- The merged check with item U (a run under way, the key refused, the run ends with the
  pointer resting in the sheet) cannot be run in this copy: it is named in the join section.
- A replay of a session log that holds refused presses of the run key was not driven (Defect
  O3 is read from the log).
- Not driven: the key from inside a block; a run directory that cannot be written while a run
  is under way; a sheet of a read-only library; a campaign under way.
- `Export for Optimizer…` and `Run` (existing netlist) during a run go through the same proc
  as `Netlist and Run` (`ase::ui::busy_said`); only `Netlist and Run` and `Recreate` were pressed.

## Findings

### F1 (LOW, older, not built): the run KEY says nothing while the editor is busy
The card's "Today" reads "You press the run key … The key answers `ase: the editor is busy …`".
Measured as typed (`reh/logs/typed_r2.txt`, step 5; `typed_o1.txt`): with the editor busy the
key is skipped by the key table (the action is marked to be skipped while the editor is busy)
before `ase::ui::run_for_window` is reached: no sentence, nothing forward. The sentence comes
from Tools > `Netlist and Run (ASE-L)`, and from a key whose editor became busy between the
press and its handling. Built: the sentence's raise (what the chosen option says). Not built:
a word for the skipped key. Defect O1; issue 2068, Limits and Open 2.

### F2 (LOW, older, not built): every press of the run key is a live line of the session log
With the action log on (the user's start has it: the Command window is titled `xschem CIW -
/tmp/Xschem.log.<n>`), each press writes the live line `ase::ui::run_for_current`, followed, for
a refused press, by the sentence as a comment (`#= ase: a simulation is already running …`;
`/home/analog/gbs15/R10/R/alog2068/Xschem.log`). A replay runs such a line where the session
refused it. My change writes nothing to the log: the raise is not logged, a declined Delete
(`Cancel`, Escape, the box closed) writes nothing, a Delete that was done writes the comment
`#= ase: Deleted 1 saved result.` (`alog2069/Xschem.log`). The session window's entries are
logged the same way: after Netlist > `Recreate` refused during a run the Command window's last
line is `ase::ui::do_netlist_recreate sky130_tests_ase/tb_bandgap/(unsaved)` (as typed,
`reh/logs/typed_r1.txt`, step 6). The replay itself was not driven. Defect O3.

### F3 (LOW, older, not built): two more boxes of the same kind are placed by the window manager
`ase::ui::confirm` is also the box of Session > `Load State` on a session with unsaved changes
and of the overwrite question of `Save State`. They pass no dialog and come up where the
window manager puts them. Defect O2.

### F5 (LOW to MEDIUM, older, not built; met in the repair pass): Return in `Save As` raises the overwrite box, and Return once more answers it
Results > `Save…`, an existing name typed, Return in the field (the form's own way to submit):
the box `r10b exists. Overwrite?` comes up with the keyboard on its `OK` (as typed at 1366x768,
`reh/logs/typed3_f4.txt`, step 10), and Return with the keyboard on `OK` proceeds (the second
reader's row O4; the guard of row W13). So Return, Return writes over the result, with the
question on the screen for one keystroke. `Save State`'s box has the cure for exactly this
(`ase::ui::confirm_safe_default`: the keyboard starts on `Cancel`, Return cancels). Not built:
the ruling for RP4 says the keyboard starts on `OK` and nothing else changes. Since the last
pass it is the card Open R6 (measured whole on the disk by the closing reader, the same before
the round, on the first cut and after the repair pass; run as typed there).

### F4 (LOW, older, a suite): `test_altf5_ciw` gives no result without a display
`tests/headless/run_suites.sh --nogui test_altf5_ciw`: `NORESULT … (exit 0 — binary never
reported)`, the same with the source folder of before (`logs/fen1.txt`); on the display arm it
passes. It is not registered, so it gates nothing.

## What the driver must decide

(After the repair pass.) New: **F5** above (Return in `Save As`, then Return: a card or one
line). **Open R5** (F4, not built) is written as the rulings say. The sibling of RP5 (`Save
State`'s box) is measured and is no defect. The list below is the first pass's; its points 2
to 5 and the first half of 6 are ruled (`/home/analog/gbs15/R10/rulings10_R.md`).

1. **Look R1** is the look the user's own X server needs (issue 2068, Open 1): to be filed as a
   `look` by the driver (a builder does not write the ledger).
2. **Confirm R1**: every door that brought the Command window forward the older way takes the
   new way (the chosen option's words), not the run key alone.
3. **Confirm R2**: a box of a Results dialog goes away with its dialog (built: the box left
   behind had a live `OK` that deleted).
4. **Confirm R3**: what the three dialogs show on a folder that cannot be read (`Last run`
   alone in Select, an emptied list, the sentence kept at `Delete`, the cures' words, the
   dialogs' size).
5. **Defects O1, O2, O3** (older, not built): the run key says nothing while the editor is busy;
   two more boxes of the same kind placed by the window manager; every press of the run key is
   a live line of the session log.
6. **The join**: `ase::ui::camp_run` and `ase::ui::campres_rerun` carry one changed line each
   (K, W); `ASE-L saved results` is at the quiz's cap of six; the merged check with U named in
   the join section.
7. Not driven by me: `Re-run Point` during a run and Tools > `Netlist and Run (ASE-L)` under a
   campaign (their lines are fenced by row D1; `Run Campaign` is row R5; the second reader drove
   both); the user's own X server.

## Time and load

Started at 08:36 by `date` (9 December), handed back at about 09:36: an hour of the 130 minutes.
One process tree at a time, everything at `nice -n 15 ionice -c 3`, serial; the load was read
before every start (it stood between 6.5 and 13.8); one start waited: 60 seconds in all
(`logs/waited.txt`). No build (no C was changed); no whole regression; no simulation but the
bench's own run in the cards (the copy `/home/analog/gbs15/R9/simbin/ngspice`, 2 threads, one at
a time, about 8 to 13 seconds each). `snap.sh R 1` taken.

The last pass: 10:57 to about 11:08 by `date` (of 25 minutes), 300 seconds of it waiting on
load. `snap.sh R 3` taken.

The repair pass: 10:08 to about 10:32 by `date` (of 70 minutes). No wait on load (it stood
between 5 and 10 before every start); one process tree at a time, all niced; no build; three
starts of the bench with one run each for the cards as typed, and one probe for the sibling.
`snap.sh R 2` taken.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several items meet in that file)

- A row that says "nothing without a Command window" must hold with the action log on: under
  `--logdir` a Command window exists from the start of a session with a display. Row G1 of the
  2068 suite was red only in the `--logdir` run (the full regression's display lane runs so).
- Under openbox `winfo x` and `winfo y` of a toplevel equal `winfo rootx` and `rooty`; the frame's
  corner is what `wm geometry` gives. A box placed with the first came out a title bar too low.
- A sentence put on a dialog's line before the dialog is first shown sizes the dialog (as wide
  as the sentence, or taller by its wrapped lines). Put it up when the line is on the screen
  (its `<Map>`), and let a row wait for it with a bound.
- A stand-in simulator that holds while a file is there gives a row a real run under way; the
  hold needs room for every press of the row on a loaded machine (two minutes here), and the
  suite removes the file at its end whatever happened.

## Cards

THE CARDS AS THEY NOW STAND (after the last pass), each with its own start lines and its step
to leave:

| card | about | steps last changed | its run as typed, 1366x768 |
|---|---|---|---|
| Look R1 | 2068: the run key during a run leaves the keyboard on the sheet (your own X server) | first pass | `reh/logs/typed_r1.txt` |
| Look R2 | 2068: `the editor is busy` brings the Command window forward | first pass | `typed_r2.txt` |
| Look R3 | 2069: the box over its dialog, and above it when the dialog is brought forward (step 6 is RP1's; your own X server) | repair pass | `typed3_r3.txt` |
| Look R4 | 2070: the folder that cannot be read, the three dialogs | first pass | `typed2_r4.txt` |
| Confirm R1 | 2068: the other entries refused during a run take the same way | first pass | `typed2_c1.txt` |
| Confirm R2 | 2069: a box goes away with its dialog | first pass | `typed_c2.txt` |
| Confirm R3 | 2070: what the three dialogs show on such a folder | first pass | `typed_c3.txt` |
| Open R5 | 2069, older, not built: the Delete box names no result; a result replaced under the box | last pass (step 7, the reader's state) | `typed4_f4.txt` |
| Open R6 | older, not built: Return in `Save As`, Return, writes over; the Delete box by the same rule | new in the last pass | `typed4_f5.txt` |
| Defect O1 | older, not built: the run KEY says nothing in three states | words in the repair pass, steps first pass | `typed_o1.txt` |
| Defect O2 | older, not built: the box of Session > `Load State` placed by the window manager | first pass | `typed_r5.txt` |
| Defect O3 | older, not built: a replay starts a run the session had refused | repair pass | `typed3_o3.txt` |

The looks that need the user's own X server are Look R1 (where the keyboard is after the
refused key) and Look R3 (its step 6: the box stays above its dialog when the dialog is
brought forward, which is the window manager's doing); both say that only that screen can
tell. The `look` is the driver's to file. Confirm R3 and Defect O2 are not named in the last
rulings' list of cards; they stand as written for the driver to keep or drop.

EVERY CARD WAS RUN AS TYPED, off screen at 1366x768 under the window manager openbox: the
card's terminal lines, verbatim, by a shell in a throwaway HOME (a copy of the user's settings:
their key set, the Tip of the day on, `set num_threads=2`), xschem through the tree's
`tests/headless/gated_xschem.sh` on a private display (`/home/analog/gbs15/R10/R/reh/typed.sh`;
the lines in `reh/typed/lines_wa.txt`; the steps pressed by the scripts in `reh/sc/`; one start
per card: Look R1 `reh/logs/typed_r1.txt` (`r1.tcl`), Look R2 `typed_r2.txt`, Look R3
`typed3_r3.txt` (run again in the repair pass with its new step 6), Look R4 `typed2_r4.txt`,
Confirm R1 `typed2_c1.txt`, Confirm R2 `typed_c2.txt`, Confirm R3 `typed_c3.txt`, Defect O1
`typed_o1.txt`, Defect O2 `typed_r5.txt`, Defect O3 `typed3_o3.txt` (its own start in the
repair pass, with the wait for `Status: Ready`), Open R5 `typed4_f4.txt` (new in the repair
pass, `typed3_f4.txt`; run again in the last pass with its step 7), Open R6 `typed4_f5.txt`
(new in the last pass)). The cards whose steps did not change after their run were not run
again (Look R1, R2, R4, Confirm R1 to R3, Defect O1 whose words alone changed, Defect O2). Looks R1, R3 and
R4 were run a second time at 1920x1080 in the first pass
(`typed1920_r1.txt`, `typed1920_r3.txt`, `typed1920_r4.txt`), and the states with a second
session window in one more start (`typed2_r6.txt`). Menus by
their labels, keys and clicks as generated events with the pointer in the sheet. The run key is
Ctrl+Alt+Shift+R in the user's key set (pressed there: taken and refused as the cards say).
After each run the launcher wrote what was left: nothing new or changed in the tree, no
`~/.xschem/simulations`, no recent list; in the settings the window's place alone
(`~/.xschem/geometry`, as after any start). The simulator was the copy
`/home/analog/gbs15/R9/simbin/ngspice`, first in `PATH`; one run of the bench takes about 8 to
12 seconds there. Every card makes its scratch workarea anew (`~/r10try_wa`, 18 MB; the bench,
its netlists, its results and its saved results all land there) and ends with its step to
leave. The ledger entry for the look (Look R1) is the driver's to file.

### Look R1 (issue 2068): the run key pressed during a run leaves the keyboard on the sheet (a look only your own X server can give)

What it does now: the refusal is said in the Command window, which comes in front of the
sheet, and the keyboard stays on the sheet. Before: the Command window took the keyboard, and
the next key meant for the sheet landed there. Off screen under openbox every press was
answered (three of three as typed; ten of ten in the suite, at both screen sizes). Your own X
server was not measured: if it ignores a plain raise, the Command window is shown anew at each
such press (the editor stands for a quarter of a second at most) and the keyboard is given
back to the sheet a moment later. Only your screen can say whether the second press is
answered.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. In the session window: Simulation > `Netlist and Run`. `Status: Running` shows for about 8
   seconds; the next two steps are done in that time (if the run ended first, do this step
   again).
4. Click an empty place of the schematic and press Ctrl+Alt+Shift+R: the Command window comes in
   front of the sheet and its last line reads
   `ase: a simulation is already running for tb_bandgap_ase.raw; stop it first (Simulation > Stop)`.
5. Click nothing. Press Ctrl+Alt+Shift+R again, and once more: each press adds the sentence once
   (three now; count the sentences: a line `ase::ui::run_for_current` stands before each). If a
   press adds none, the keyboard is not on the sheet: say which window has it, if you can tell,
   and whether the editor stood still for a moment before the window came.
6. The run goes to its end: `Status: Ready` on green.
7. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Look R2 (issue 2068): `the editor is busy` brings the Command window in front of the sheet

What it does now: the sentence is said in the Command window and that window comes in front of
the sheet; the keyboard stays on the sheet. Before: the sentence was in the Command window
alone, under the sheet. The editor is made busy by hand here, the way this was found.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Click into the line at the bottom of the Command window (the window comes forward with
   Alt+F5), type `xschem set semaphore 1` and press Return.
4. In the schematic window: Tools > `Netlist and Run (ASE-L)`. The Command window comes in front
   of the sheet and its last line reads
   `ase: the editor is busy; Netlist and Run was not started. Press the key again.`
   No run starts: the session window still reads `Status: Ready`.
5. In the Command window's line type `xschem set semaphore 0` and press Return.
6. Click an empty place of the schematic and press Ctrl+Alt+Shift+R: the run starts (`Status:
   Running`, then `Ready` on green after about 8 seconds).
7. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Look R3 (issue 2069): the box of Results > `Delete…` comes up over its dialog and stays above it

What it does now: `Delete 1 saved result?` comes up centred on the Delete Results dialog,
above it, inside the screen, the keyboard on its `OK`, and it stays above the dialog when the
dialog is brought forward. Before: where the window manager put it (at 1366x768 the top left
corner of the screen). As typed at 1366x768: the dialog at `+692+20` (673 by 348), the box at
`+920+150` (217 by 88): its middle on the dialog's middle. At 1920x1080: the dialog at
`+1246+20`, the box at `+1474+150`. The same run also pressed `Delete` with the session window
and the schematic window minimized and with the Tip of the day up: the box on the dialog's
middle each time, above the Tip. Your own X server was not measured: that the box stays above
its dialog is the window manager's doing (measured under openbox), so only your screen can say
it for yours.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready` on green (about 12 seconds).
4. Results > `Save…`: type `r10a` in `Save As`, `OK`. The Command window says `ase: Saved r10a.`
5. Results > `Delete…`: the dialog `Delete Results` lists `r10a`. Click that row and press
   `Delete`: the box `Delete 1 saved result?` comes up in the middle of the dialog, above it.
6. With the box up, choose Results > `Delete…` in the session window once more (the dialog is
   brought forward): the box is still in view, on the dialog and above it. Press `Cancel` in
   the box: the box goes, the row stays.
7. Drag the dialog to the right until half of it lies beyond the edge of the screen, click the
   row, `Delete`: the box is whole inside the screen (`OK` and `Cancel` in view), above the
   dialog. `Cancel`. Drag the dialog back.
8. Click the row, `Delete`, `OK`: the dialog says `Deleted 1 saved result.` and the list is empty.
   `Close`.
9. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Look R4 (issue 2070): a folder of saved results that cannot be read gets a sentence in the three Results dialogs

What it does now: each dialog opens whole and says one sentence that names the folder and the
cure; no error box of the toolkit comes. Before: `Delete…` and `Save…` showed the box
`Application Error` (`couldn't read directory …`) over a dialog built in part, and `Select…`
opened with an empty Saved list and no word.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready` on green (about 12 seconds).
4. Results > `Save…`: type `r10b` in `Save As`, `OK`. The Command window says `ase: Saved r10b.`
5. In another terminal: `chmod a-r ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap`
6. Results > `Delete…`: the dialog opens with an empty list and its line reads
   `The folder of the saved results, /home/<you>/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap, cannot be read, so its saved results are not listed: make that folder readable, then choose Results > Delete… again.`
   (wrapped, over the buttons `Delete` and `Close`). Press `Delete`: no box, the sentence stays.
7. Results > `Select…`: the Saved list shows `Last run` alone and the line reads the same
   sentence, ending `then choose Results > Select… again.`
8. Results > `Save…`: the dialog is whole and its line reads
   `The folder of the saved results, /home/<you>/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap, cannot be read, so nothing can be saved there: make that folder readable, or name another Directory, then press OK.`
   Press `OK`: the same sentence, the dialog stays.
9. In the other terminal: `chmod u+r ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap`. In the Save dialog press `OK` again: the dialog
   closes and the Command window says `ase: Saved tb_bandgap_<date>_<time>.`
10. Results > `Delete…` again: both results are listed and the line is empty. Results > `Select…`
   again: `Last run` and both results, and the line reads `Using tb_bandgap_ase.raw.` `Close`
   in both dialogs.
11. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Confirm R1 (issue 2068): the other entries refused during a run bring the Command window forward the same way

The choice: the card names the run key; the option you chose says "at the doors that use the
older raise". So every door that brought the Command window forward the older way takes the
new one: `Netlist and Run`, `Run`, `Export for Optimizer…` and Netlist > `Recreate` asked in
the session window while a run is under way, `Run Campaign` and `Re-run Point` pressed during a
run, and Tools > `Netlist and Run (ASE-L)` of the schematic window under a campaign. At each
the keyboard now stays in the window you
pressed in (before, under openbox, it went to the Command window in most presses: row R5 of
the suite). The other way: only the run key, and those entries as they were. Driven as typed:
`Netlist and Run` and Netlist > `Recreate` (below); `Run Campaign` is row R5 of the suite; `Re-run
Point` during a run has the same one line and was not driven.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. In the session window: Simulation > `Netlist and Run`, and while `Status: Running` shows
   (about 8 seconds), Simulation > `Netlist and Run` again: the line over the status bar reads
   `ase: a simulation is already running for tb_bandgap_ase.raw; stop it first (Simulation > Stop)`,
   the session window stays in front, and the Command window, with the same sentence, lies
   above the schematic window. The keyboard is where it was before the press: in the session
   window you clicked in (right after a run starts the Simulation Log window takes the
   keyboard, as before this round; as typed off screen the first press came that early and
   the keyboard stayed on the Simulation Log).
4. Still during the run (start it again if it ended): Simulation > Netlist > `Recreate`: the line
   over the status bar reads `ase: a simulation is running for tb_bandgap_ase.raw, so no netlist can be written now: wait for it to end, or stop it (Simulation > Stop), then ask for the netlist again`;
   the keyboard is still in the session window (as typed: on the session window before and
   after).
5. The run goes to its end: `Status: Ready` on green, the line is gone.
6. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Confirm R2 (issue 2069): a box goes away with its dialog

The choice: `Close` (or Escape, or the close button) in the Delete Results dialog while its
box `Delete 1 saved result?` is still up now takes the box away, and nothing is deleted. Before:
the box stayed on the screen and its `OK` deleted the result named in a dialog that was gone.
The same for the box `<name> exists. Overwrite?` and the Save Results dialog. The other way:
the box stays until it is answered.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready` on green (about 12 seconds).
4. Results > `Save…`: type `r10a` in `Save As`, `OK`.
5. Results > `Delete…`, click the row `r10a`, `Delete`: the box comes up. Now press `Close` in the
   dialog behind it (drag the box aside if it covers the button): the dialog and the box are
   both gone.
6. Results > `Delete…` again: `r10a` is still listed. `Close`.
7. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Confirm R3 (issue 2070): what the three dialogs show on such a folder

The choices the card did not make: (1) Select lists `Last run` alone (it does not live in that
folder; before it listed nothing at all); (2) a dialog that already lists the folder and is
asked again while the folder cannot be read is emptied (the rows could be out of date) and says
the sentence; (3) `Delete` with nothing to select keeps the sentence on such a folder instead
of `Nothing selected.`; (4) the cure of Select and Delete is to choose the menu entry again,
that of Save is `OK` again or another Directory; (5) the dialogs open at the size they always
have and the sentence wraps inside, so the lists give the room. The other ways: the rows as
they were last read; `Nothing selected.`; a `Refresh` button.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready` on green (about 12 seconds).
4. Results > `Save…`: type `r10b` in `Save As`, `OK`.
5. Results > `Delete…`: `r10b` is listed. Leave the dialog open. In another terminal:
   `chmod a-r ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap`
6. Results > `Delete…` again (the menu entry): the list is empty and the line reads the sentence
   of Look R4. Press `Delete`: no box, the sentence stays.
7. Results > `Select…`: `Last run` alone in the Saved list, the sentence on the line.
8. In the other terminal: `chmod u+r ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap`. Results > `Delete…` again and Results > `Select…`
   again: the lists are back, the sentences gone. `Close` in both.
9. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Defect O1 (older, NOT built): the run KEY is not answered at all while the editor is busy, under a campaign or under Re-run Point

The sentence `the editor is busy … Press the key again.` comes from the menu entry Tools >
`Netlist and Run (ASE-L)`. The key itself (Ctrl+Alt+Shift+R), pressed while the editor is busy,
is skipped by the key table before any sentence: nothing is said and nothing comes forward. A
campaign under way and a point being run again keep the editor busy too, so the key says
nothing in three states: the editor busy, a campaign, Re-run Point. Measured the same before
and after this round: as typed with the editor made busy by hand (below), and by the second
reader with a real campaign of two points and a real Re-run Point (the key adds no line and
brings nothing forward; the menu entry says the campaign's sentence with the Command window in
front and the keyboard on the sheet). The card you answered was about the sentence. To decide:
whether the key should say the sentence of the state it is pressed in.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Click into the line at the bottom of the Command window, type `xschem set semaphore 1` and
   press Return.
4. Click an empty place of the schematic and press Ctrl+Alt+Shift+R: nothing is said, no window
   comes forward, no run starts.
5. In the Command window's line type `xschem set semaphore 0` and press Return.
6. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Defect O2 (older, NOT built): the box of Session > `Load State` is still placed by the window manager

The box `Load State` (`Discard unsaved edits of this session and load …?`) and the overwrite
question of `Save State` are made by the same code as the box of Results > `Delete…`, and are
given no place: the window manager puts them where it likes. As typed at 1366x768: the session
window at `+318+55` (1047 by 546), the box (505 by 108) at `+860+626`, in the lower right corner
of the screen, 271 pixels right of and 352 below the session window's middle; whole inside the
screen, above the session window, the keyboard on its `OK`. The card you answered names the
Results dialogs; these two were left. To decide: whether they come up over the session window
(or their dialog) too. The overwrite question of `Save State` was not driven.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Session > `Load State` again, click `ngspice_state1`, `OK`: the box `Load State` asks `Discard
   unsaved edits of this session and load sky130_tests_ase/tb_bandgap/ngspice_state1?`. Look
   where it stands against the session window. Press `Cancel`.
4. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Defect O3 (older, NOT built): a replay of the session log starts a run the session had refused

Each press of Ctrl+Alt+Shift+R on the sheet, taken or refused, writes the line
`ase::ui::run_for_current` into the session log (the Command window shows it before each
sentence), and the refusal's sentence after it as a comment (`#= ase: a simulation is already
running …`). Tools > `Replay action log...` runs such a line again. Measured by the second
reader on a small bench (`/home/analog/gbs15/R10/Rv/p_log.tcl`, `Rv/logs/log-A.log`, the same
before this round): a session with one run held, the key refused once, one Delete declined and
one taken; the replay of that part started ONE run where the session had refused the key,
opened the Delete dialog and deleted NOTHING (a Delete that was done is a comment in the log;
a declined one writes nothing). Nothing of this round writes to the log. Not replayed on your
bench. To decide: (a) the key's action logs nothing by itself, and the live line is written
only when the press starts the session's run, a comment when it is refused (the reader's
cure); (b) leave it.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. In the session window: Simulation > `Netlist and Run`; while `Status: Running` shows (about 8
   seconds), click an empty place of the schematic and press Ctrl+Alt+Shift+R twice.
4. Read the Command window: before each sentence `ase: a simulation is already running for
   tb_bandgap_ase.raw; stop it first (Simulation > Stop)` stands a line
   `ase::ui::run_for_current`. That line is what the session log holds for the press.
5. Wait for `Status: Ready` on green (the run of step 3 has ended).
6. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Open R5 (issue 2069, Open 3 and 4; older, NOT built): the Delete box names no result

The box of Results > `Delete…` reads `Delete 1 saved result?`: it does not say which. Its `OK`
deletes the rows that were selected when `Delete` was pressed; the dialog under it stays live,
and another row clicked there is not what is deleted (step 6). One more state of the same
kind, measured by the closing reader and as typed here (step 7): with the box up, Results >
`Delete…` chosen again leaves the dialog with NO row selected, the box in view above it, and
the box's `OK` still deletes the row it was asked for. The same before this round (before the
repair pass that box lay hidden under the dialog).
**First question, recommended: the box names what it deletes** (`Delete r10a?`; for several the
count and the first names). The other option: leave `Delete 1 saved result?`.
**Second question:** a result that is REMOVED while the box is up is said as already gone
(issue 2015); one that is REPLACED meanwhile by another result of the same name is deleted by
that name (steps 8 to 10). Recommended: leave it (a use nobody makes), with the line issue
2069's Limits now have. The other option: the saved time is looked at again before the
removal, and a result that is not the one asked is refused with a sentence.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready` on green (about 12 seconds).
4. Results > `Save…`: type `r10a` in `Save As`, `OK`. Results > `Save…` again: `r10b`, `OK`.
5. Results > `Delete…`: click the row `r10a`, `Delete`: the box asks `Delete 1 saved result?`.
6. In the dialog under the box click the row `r10b` (drag the box aside if it covers the
   row): the dialog now shows `r10b` selected. Press `OK` in the box: the dialog says `Deleted 1
   saved result.` and lists `r10b` alone: `r10a` was deleted.
7. Click the row `r10b`, `Delete`: the box. With the box up, choose Results > `Delete…` in the
   session window once more: the dialog now shows no row selected, and the box is still in
   view above it. Press `OK` in the box: `Deleted 1 saved result.`, the list is empty: `r10b`
   was deleted with no row selected.
8. Results > `Save…`: `r10c`, `OK`; Results > `Save…` again: `r10d`, `OK`. Results > `Delete…`,
   click the row `r10c`, `Delete`: the box is up.
9. With the box up, in another terminal:
   `cd ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap`
   `rm -r r10c && cp -r r10d r10c && sed -i 's/r10d/r10c/g' r10c/result.meta && touch r10c/OTHER`
   (the result `r10c` is now another one: a copy of `r10d` under that name, with a file
   `OTHER` of its own).
10. Press `OK` in the box: `Deleted 1 saved result.`; in the terminal `ls` shows `r10d` alone:
   the replacement was deleted. `Close` in the dialog.
11. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.

### Open R6 (older, NOT built; finding F5 of this receipt): Return in `Save As`, then Return, writes over a saved result

Results > `Save…`, a name that exists typed in `Save As`, Return (the form's own way to
submit), Return once more: the saved result is written over. The second Return answers a
question that came up under the finger: the box `<name> exists. Overwrite?` comes with the
keyboard on its `OK`. The same before this round, on its first cut and after its repair pass
(the closing reader, read on the disk: rows F5a and F5b of `/home/analog/gbs15/R10/Rv/p_rp.tcl`;
as typed below). For comparison, measured by the reader in the same run: the overwrite box of
Session > `Save State` starts with the keyboard on `Cancel`, and Return there writes nothing.
**First question, recommended: the box starts with the keyboard on `Cancel`**, as the overwrite
box of Session > `Save State` does: Return then cancels, and `OK` is one click or one Tab
away. The other option: leave it (Return answers `OK`).
**Second question: the Delete box by the same rule.** `Delete 1 saved result?` comes up with
the keyboard on `OK` too, and Return right after `Delete` deletes (step 8). Recommended: the
same, the keyboard starts on `Cancel`. The other option: leave.
Steps:
1.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa/sim && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, click
   `ngspice_state1`, `OK`.
3. Simulation > `Netlist and Run`; wait for `Status: Ready` on green (about 12 seconds).
4. Results > `Save…`: type `r10a` in `Save As`, `OK`. The Command window says `ase: Saved r10a.`
5. In another terminal: `touch ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap/r10a/MINE`
   (a file of the result's own: it is gone when the result is written over).
6. Results > `Save…` again: type `r10a` over the name in `Save As` and press Return: the box
   `r10a exists. Overwrite?` comes up on the dialog, the keyboard on its `OK`.
7. Press Return once more: the box goes and the Save dialog closes. In the terminal:
   `ls ~/r10try_wa/sim/saved/sky130_tests_ase/tb_bandgap/r10a/MINE`
   answers `No such file or directory`: the result was written over.
8. Results > `Delete…`: click the row `r10a`, press `Delete` (the box `Delete 1 saved result?`
   comes with the keyboard on its `OK`) and press Return: the dialog says `Deleted 1 saved
   result.` and the list is empty. `Close`.
9. To leave: File > `Quit Xschem` in the schematic window; in the box `Save State?` press `No`;
   in the second terminal `rm -r ~/r10try_wa`.
