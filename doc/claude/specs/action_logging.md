# Spec — Action Logging & CIW

**Feature:** a replayable session log of user actions, plus a live log/command
window (the **CIW**, Command Interpreter Window, after Virtuoso's).
**Branch:** `feature/action-logging`. **Owner of intent:** user (ananth.ch).
**Companion plan (analysis + phasing detail):** `doc/claude/suggestions/plan_action_logging.md`.

This document is the spec — *what* the feature is and the decisions that bind it.
The plan doc holds the codebase analysis and implementation phasing.

---

## 1. The log file

- xschem writes a log to **`Xschem.log` in the current working directory** it was
  launched from.
- If that name is taken, use the first free name in the increment sequence:
  `Xschem.log.1`, `Xschem.log.2`, … (same idiom as the `untitled.sch` /
  `untitled-1.sch` namer).
- **`--logdir <dir>`** overrides the directory. The directory is created if
  absent; if it cannot be created (or exists but is not a directory), xschem
  **exits with an error message** (exit 1). File-open failure inside a good
  directory is non-fatal — logging is simply disabled.
- The log is opened only for an **interactive session (`has_x`) OR when
  `--logdir` is given explicitly** — headless script/netlist/test runs don't
  litter the cwd, while automation can opt in.
- **`--nolog`** disables the feature entirely: no log file AND no CIW auto-open
  (§3). For test/automation runs, where short-lived windows also leak WSLg
  ghost frames (issue 0002). Combining it with `--logdir` is contradictory →
  xschem **exits with an error** (exit 1). Manual `ciw_create` still works
  under `--nolog` as a plain command console (commands run and echo pane-side,
  nothing is recorded).
- The log has its **own `FILE*`** (`actionlog_fp`), strictly separate from the
  `--log`/`errfp` debug stream: replayable commands must never be mixed with
  debug output.
- The header line is a Tcl comment (`# xschem action log …`) so the file is
  source-able from line 1.
- **The head** (written by `init_action_log()`, every line a Tcl comment, in this order):
  `# xschem action log`; `# launch: <the command as it was typed>`; `# cwd: <the folder it
  was started in>`; `# executable: <the real file the program runs from>`; `# version:
  <version> commit <word>`. The executable line is the kernel's answer on Linux (through a
  symbolic link, a bare name found on PATH, a relative path); everything after `# executable: `
  up to the line's end is the path. The folder's line and the two after it are written by
  `head_comment()`: a line end in the text is written as `\n` or `\r`, the byte 0x1a (where
  Tcl's `source` ends a file) as `\x1a`, and a space follows a last backslash, so each stays
  ONE comment and the session's lines after the head are read at a replay; the launch line
  writes the three the same way. The version option (`--version`, `-v`) alone is no session:
  with `--logdir` beside it no log is opened; with a script, a command or a sheet's name to
  run after it the log is written as for any session. The word after `commit` is the one recorded when
  `make` last found a C file or a run-time file of the install list changed: the abbreviated
  commit of the checkout, a `+` after it where tracked files under `src/` differed from it, a
  text given at the build in `XSCHEM_COMMIT`, or `unknown`. The same word is printed by
  `xschem --version`, shown by Help > `About XSCHEM` and read by `xschem get build_commit`
  (issue 2391, `doc/claude/issues/2391-*.md`).

## 2. What gets logged — replayable actions

- **Every user action** is logged.
- Each logged line MUST be a command executable in Tcl — a real `xschem …`
  command — so the log is **replayable**, not a prose audit.
- **Granularity = the action's *effect***, when that effect is achievable
  through Tcl. A multi-event gesture collapses to its single resulting command:
  - RMB click+release without moving → context-menu pick → the chosen action's
    command.
  - RMB press+drag+release → one zoom-rectangle action →
    `xschem zoom_box x1 y1 x2 y2`.
- Actions with **no Tcl form** get a non-replayable `#`-comment marker, e.g.
  `# <action not reproducible through TCL>`. For click-select specifically, the
  marker records what and where (`# selected instance at <x> <y>`), upgradeable
  once a Tcl referent exists (see §6).
- Commands typed into the CIW (§3) are **also written to the file** — they are
  already replayable Tcl, so the file stays a faithful, sourceable session
  record. Their results/errors are NOT written to the file (pane-only), keeping
  the file sourceable. A typed command that **errored** is written as a
  `# failed: <cmd>` comment instead of raw (replaying it would abort the
  `source`); recording therefore happens after evaluation.
- A pick of a **ticked or radio entry under a window's menu bar** writes the
  setting's value, `set ::<the entry's variable> <its value after the pick>`,
  beside the entry's own line (issue 2327; `menu_invoke_logged`,
  `src/action_registry.tcl`).
- A **key that changes such a setting** writes the same lines as a pick of the
  setting's entry: the setting's line with the value the key left, then the
  entry's command where it has one (issue 2327; `setting_by_hand_logged` in
  `src/callback.c` and `src/action_registry.tcl`). The entry is found in the
  menu of the window in front: the bar it carries, or its menu widget by name
  where it carries none (the drawing area alone on the screen; `menu_bars_now`).
- The **command palette** looks, at its own door, at each setting of the menu
  bar that its entry's command CHANGED (`settings_by_hand_begin`,
  `settings_by_hand_end`, called by `palette_run`), and writes a line of the
  bar's entry only where the session ran it: the setting's line alone where the
  bar's entry has no command; what a pick writes where the palette's command is
  the bar entry's command, the same text; nothing in every other case (the
  palette's command writes what it writes, and a setting left with no line is
  not carried: issue 2327, Limits). The engine's commands write what they wrote.

### Action sources (the three layers)

| Layer | Where | Notes |
|---|---|---|
| A. Bound keys/buttons/wheel | `dispatch_input_action()` (`callback.c`) | Tcl-backed actions log their `d->tcl` verbatim; C-backed actions need the canonical command surfaced to C from the single source (`actions.csv` col 6 / `ActionDef`) — never hand-written per call site. |
| B. Right-click context menu | `context_menu_action()` (`callback.c`) | Today an int→direct-C-call switch; must emit (cleanest: *invoke*) the equivalent `xschem …` command. |
| C. Multi-phase drag gestures | `zoom_rectangle()`, move/copy/wire/line/rect/poly END states | Log at the gesture's END, where final params are known. |

Known coverage gaps to be closed by minting subcommands (thin wrappers over
existing C): `pan`, `scroll`, `snap` halve/double, middle-button pan.

### 2b. The selection primitives, and where a self-log may live (issue 1620)

`select_all` and `unselect_all` were the last **wholly unlogged** selection
primitives, and selection is the commonest macro PREFIX — "select everything,
then act" — so a recorded log could not express it. Both now record themselves,
**in two different places, and the asymmetry is the whole point.**

| primitive | log site | why there |
|---|---|---|
| `select_all` | **the core**, `select_all()` in `select.c` | exactly two callers — the Ctrl-A arm of the legacy `switch (key)` and the `xschem select_all` scheduler branch (which is what **Edit ▸ Select all** invokes) — and BOTH are a user asking. One site covers key, menu and script. Same arrangement as `select_grow_connected_step()`. |
| `unselect_all` | **the scheduler branch** | `unselect_all()` is shared machinery with ~87 C call sites — `save_schematic()`, the netlister, paste, the font change, both undo backends, `abort_operation()`. |

**The 87 call sites are not a theoretical objection.** A core self-log was built
and measured (sabotage S3 of issue 1620): a child that drew two wires and
deselected once produced **94 phantom `xschem unselect_all` lines**. So the rule
this section states is *where* a self-log may live, not merely *that* one should:

> **A core may self-log only if every one of its callers is a user asking for that
> action.** Otherwise the log belongs at the verb boundary, and the core stays
> silent. `select_all` passes that test; `unselect_all` fails it.

Two further properties, both fenced:

* **No phantom line for a no-op.** `select_all` on an empty drawing and
  `unselect_all` with nothing selected record nothing — the rule
  `select_grow_connected_step`'s empty-click return and `select_same_net`'s
  `nnames == 0` arm already state. `unselect_all`'s predicate is the core's own
  work gate (`(ui_state & SELECTION) || lastsel`), plus `pin_sel_active` for a
  transient pin-only selection the core clears outside that gate.
* **The `dr` argument survives in canonical form**: `xschem unselect_all 0` logs
  `xschem unselect_all 0`, bare logs bare, so a replay is byte-identical instead
  of converging after one round. Same normalisation as the `xschem undo` arm.

⚠ **Ctrl-A is an overloaded chord.** Over a waveform graph it selects all TRACES
(issue 1617, `waves_callback()` + `graph_sel_waves_all()`); only over the
schematic canvas does it reach `select_all()`. The core self-log means the legacy
arm needs no log line of its own, so issue 1620 changed no dispatch and the CA*
band of `tests/headless/test_wave_viewer.tcl` is byte-identical across it.

Fence: `tests/headless/test_select_log_1620.tcl` (bands `G*` where the sites are
and are not, `W*` the scripted path with its effect, `Z*` the suppress seam, `R*`
the record→replay round trip, `K*` the real Ctrl-A through `xschem callback`), plus
the `src/select.c` and `src/scheduler.c` manifest rows and the S2/S3 entries of
`tests/headless/test_selflog_grep_guard.tcl`.

## 3. The CIW — live log window

A standalone Tk toplevel, similar in spirit to Virtuoso's Command Interpreter
Window. Not full-featured for v1.

- **Two areas**, separated by a **user-adjustable split** (a vertical
  `panedwindow` with a draggable sash — natively supported by Tk):
  - **Upper pane — log display.** Read-only text widget. Every line written to
    the action log is mirrored here in real time (fed from the single
    `log_action()` sink — one extra call at one place, via a guarded Tcl proc).
  - **Lower pane — command entry.** Starts at one line in height (slightly
    taller/padded for aesthetics). The user enters commands that are fed to the
    xschem Tcl interpreter. Dragging the sash resizes the two panes (e.g. to
    grow the entry area or give the log more room). UX refinements (2026-06-11,
    user feedback): the sash is a **wide raised bar** (the Tk default hairline
    was undiscoverable and a poor drag target); the entry is a **text widget
    whose height follows the sash** (an `entry` cannot grow — dragging just
    left dead space), so long commands wrap into view in a taller entry area;
    **Return executes** (never inserts a newline); neither pane can be
    collapsed below a minimum. Shell-style line editing (2026-06-11, pulled
    forward from §6): **Ctrl-Backspace** deletes the previous word
    (whitespace-skipping); **Up/Down** walk the command history
    (history-always semantics; the first Up stashes the half-typed draft,
    Down past the newest entry restores it; consecutive duplicates collapse;
    failed commands are recalled too).
- **Echo (Virtuoso style):** a typed command appears in the log pane, followed
  by its return value or error message, visually distinct from action-log lines.
- **File logging of typed commands:** yes (see §2) — commands go to
  `Xschem.log`; results/errors stay pane-only.
- **Opening: auto-open at startup** for interactive sessions (`has_x`) — the
  same condition under which the action log opens. Closing the CIW does not
  exit xschem; lines keep flowing to the file regardless of whether the CIW is
  open. (If auto-open proves intrusive, an rc toggle may be added later — not
  v1.)

## 3b. Playing a log back — the replay door (issue 1619)

Recording is only half of the stated goal ("*enable macros and script creation
from log files*", `doc/claude/specs/wish_list.txt` old-list item 3). The engine
for the other half has been in the tree since the suppress counter landed —
`replay_action_log` (`src/xschem.tcl`) brackets a `source` of the log in
`xschem log_action -suppress push/pop`, so the lines re-**execute** without
re-**logging**, and a log replayed in a fresh process gives a byte-identical log
back. Until issue 1619 nothing reached it but typing the proc name into the CIW.

- **The door** is **Tools → `Replay action log…`**, `actions.csv` row
  `tools.replay_action_log` (so it is in the command palette too), →
  `replay_action_log_dialog` (the `tk_getOpenFile` chooser, with a sticky
  `INITIALLOGDIR` seeded from the session's own open log) →
  `replay_action_log_run` (everything testable) → the seam above.
- **No keybinding.** A real chord needs a C input-binding entry; the row's
  `accel` column is display-only and is left empty rather than advertising one.
- **`nolog=1` on the row.** The command opens a modal chooser, and a replayed
  log must never stop dead waiting for a human — the same reason `file.open`,
  `place_symbol` and `place_text` are nolog.
- **It replays into the CURRENT session**, which is what the seam does. Whether a
  user would rather replay into a fresh one is a separate product question.
- **A tool that only waits for a click is given up first** (issue 2303). Before
  the log's first line the door gives up a wire or a line that waits for its next
  click (`persistent_command` leaves the wire tool armed after every wire) and
  every command that only waits for its first click (a wire, a line, a move, a
  copy, a shape, a zoom box, a wire cut, an area of deselecting, a rotate, a flip
  or a descend that waits for the object) and a click mode (net highlight, net
  unhighlight, deselect one at a time), as the Escape key gives it up there
  (with a click mode beside another of them one press of Escape ends the mode
  alone: the door gives up until none of them waits),
  and keeps the selection (`xschem escape_armed_tool`). A put-down's line read
  while a tool is armed selects nothing, so without this such a replay ended with
  another selection than the session. Done where a person gives the log (the
  menu's entry, the door typed in the CIW) and where the door's own line is read
  inside a replay and its file runs; not at a script's call of the runner, not
  by the older command `replay_action_log <file>`, not by `source`: there
  nothing is given up and nothing says so.
- **With a thing on the pointer or a shape begun a person's door does not
  start** (issue 2303). A move or a copy under way, a paste, a symbol, a text or
  a pin in hand, a rectangle, a polygon or an arc begun, a selection rectangle,
  a zoom box, a pan (`xschem in_hand_or_begun` answers 1): the log
  is not given, nothing is touched, the question over unsaved work is not asked,
  and the CIW is told `# replay: {<file>} was not replayed: ...` with the cure
  (put it down or press Escape, then replay again); the CIW then comes in front
  of the schematic window as at a replay's stop (`replay_stop_front`), with the
  keyboard left where it is and the thing still in hand. These are refused, not given
  up: the Escape key would store a polygon begun, and a click's line of the log
  read while something is selected takes every bit of the window down
  (`unselect_all()`): measured before this, a move was frozen where it hung with
  no undo step, a copy was lost, a paste stayed on its source, a symbol or a
  text was left where it hung. That still happens where the log is given by a
  script's call of the runner, by the older command, by `source`, or as a door's
  line inside a replay (the issue's Limits).
- **Outcome goes to the CIW** (`ciw_echo` — [[ciw-feedback-channels]]), never to
  a `tk_messageBox`: a modal box here would make the door's own failure paths
  undrivable on every arm that has a display. A caller gets 1/0 as the return
  value. Known limit: with the CIW pane closed `ciw_echo` no-ops.

Three properties of a replay that the door reports rather than fixes, all fenced
by `tests/headless/test_replay_door_1619.tcl`:

1. **A replay is N undo units, not one.** Every logged verb pushes its own undo
   slot, so undoing a 50-line macro takes 50 undos. There is no Tcl-level
   grouping primitive (`xschem push_undo` adds a slot, it does not merge the
   ones the verbs push), so an atomic replay needs a C-side undo barrier. Row R2.
2. **A malformed log leaves a half-changed schematic.** A log file is executable
   Tcl and `source` evaluates commands one at a time, so the lines above the
   failure have already applied and the ones below never run. There is no
   rollback; the CIW message says so in as many words. Rows R5a/R5b, R6a/R6b.
3. **A log recorded against a different schematic aborts at the first line whose
   referent is absent** (e.g. `xschem setprop instance 3 …` → "instance not
   found"), with the same partial-state consequence. A log recorded through the
   file dialog usually opens with `xschem load {…}` and so re-establishes its own
   schematic; this bites a log recorded mid-session. Rows R7a/R7b.

## 4. Decisions (locked)

1. **Log-line format** = whatever is a valid `xschem …` Tcl command (the
   `verb(point1, point2)` notation in the original ask was conceptual).
2. **Default location** = the launch cwd; only `--logdir` overrides.
3. **Granularity** = log the effect; gestures collapse to one command.
4. **Object-reference gap accepted for v1**: click-select cannot be faithfully
   replayed (no Tcl entry point for `find_closest_obj()`; pins/text have no
   stable Tcl referent) → `#`-marker with what/where.
5. **Minimal scope first** — land the smallest useful slice, defer breadth.
6. **CIW echo** = command + result/error in the pane.
7. **CIW typed commands** are written to the log file; results are not. Failed
   commands are recorded as `# failed: <cmd>` comments so the file stays
   source-able.
8. **CIW auto-opens** at startup of interactive sessions, **unless `--nolog`**
   was given; test/automation runs pass `--nolog`.
9. **CIW pane split is user-adjustable** (draggable `panedwindow` sash); the
   entry pane merely *starts* at one line.
10. **`--nolog` + `--logdir` is fatal** (exit 1) — explicitly asking for a log
    location while disabling logging is a confusion worth surfacing.

## 5. Status / phasing

- **Phase 0 — DONE** (commit `4334b00f`): log file + rotation + `--logdir` +
  `log_action()` sink (`util.c`), wired in `main.c`; `xschem.help` documents the
  option; smoke `tests/headless/test_action_log.sh`.
- **CIW — DONE** (this spec §3; built before Phase 1 so the log is visible in
  real time as call sites land). `src/ciw.tcl` (`ciw_create`/`ciw_echo`/
  `ciw_exec`), sourced + auto-opened from `xschem.tcl`; `log_action()` mirrors
  each line to the pane (content passed through a Tcl variable, never
  substituted into the eval string); new subcommands `xschem log_action
  [-noecho] <text>` and `xschem get actionlog_filename`; smoke
  `tests/headless/test_ciw.tcl`.
- **Phase 1 Layer A slice 1 — DONE** (commit `ec8de190`): Tcl-backed actions
  logged at `dispatch_input_action` (verbatim on success, `# failed:` comment
  on error, recorded after evaluation); smoke
  `tests/headless/test_action_log_dispatch.tcl`. Layer B (context menu) open.
- **Phase 1 Layer B — DONE (replayable subset)** (commit pending; plan
  `doc/claude/suggestions/plan_layerB_context_menu_logging.md`): `context_menu_action`
  (`callback.c`) records each pick via a single classification table indexed by
  the menu's retval, logged after the action runs. Logged as commands:
  cut/copy/delete/paste/descend_symbol/go_back (selection/cursor-dependent —
  fidelity bounded by issue 0005) and load-recent (resolved filename). `#`
  markers: edit-attributes dialogs, and descend-to-schematic (the `xschem
  descend` subcommand hardcodes args that don't match the menu's
  `descend_schematic(0,1,1,1)` — audit-confirmed mismatch). DEFERRED to Layer C:
  the 10 gesture-start picks (place symbol/wire/line/rect/poly/text/arc/circle,
  move, duplicate) — their replayable form is the gesture END, shared with the
  key/toolbar twins. Smoke `tests/headless/test_context_menu_log.tcl`.
- **Phase 1 Layer A slice 2 — DONE** (plan
  `doc/claude/suggestions/plan_layerA_slice2_cbacked_logging.md`): C-backed actions log
  the canonical `actions.csv` command, pushed into the C registry at startup
  (`xschem set_action_log_cmd`; csv stays the single source). Equivalence
  audit passed 6 of 7 candidate ids; `attach_labels` excluded via the new csv
  `nolog` column (key = interactive dialog form, csv command = non-interactive
  — not equivalent). Empty-command ids (scroll/pan/gesture/routing) stay
  silent pending Phase 3 minting. Smoke includes the first record→replay
  assertion (replaying the log restores the zoom).
- **`--nolog` — DONE** (decisions 8/10 above; plan
  `doc/claude/suggestions/plan_nolog_option.md`): resolves issue 0002 by keeping test
  runs from auto-opening short-lived CIWs; adopted by `run.sh` and the GUI
  smoke invocation pattern; smokes `tests/headless/test_nolog.tcl` + extended
  `test_action_log.sh`.
- **Phase 2 Layer C — DONE (replayable subset)** (commit `73096349`; plan
  `doc/claude/suggestions/plan_layer_c_gesture_end.md`): gesture ENDs logged as the
  single command reproducing their effect. zoom-rect drag → `xschem zoom_box`
  (audit: factor-1 form effect-identical to `zoom_rectangle(END)`); move/copy
  drop → `xschem move_objects/copy_objects dx dy [kissing] [stretch]` (`stretch` on a move
  that took the wires on its pins; issue 2225) via
  `end_move_copy_logged()` wrapping BOTH callback completion paths (state
  captured before the END resets it; selection-dependent, issue 0005 bound);
  symbol-placement drop → `xschem instance {sym} x y rot flip {prop} selected` and text
  drop → `xschem text … selected` (placed object read back post-END — closes the
  Layer B place-symbol/text deferrals; since issue 2303 these lines and the symbol
  pin's `xschem add_symbol_pin x y name dir 0 1 selected` end with the word
  `selected`: given again the line lets the selection go and selects what it
  made, as the session's put-down does. A placement begun by its key lets the
  selection go with no line; where no put-down follows, the log's FILE gets one
  line `xschem unselect_all 1 start` for it, late: before the next line of the
  log (with tabs, before the line a change of tab writes) or when xschem ends.
  While a second separate schematic window is open (a detached tab, a window of
  the window interface; not a Waveforms window) it is not written at all: the
  pointer's crossing between two windows writes no line, so a replay could read
  it in the wrong window. It is not shown in the Command window); wire/line/rect placements logged at
  the `storeobject` sites in `new_wire/new_line/new_rect` (the one point all
  gesture paths funnel through; one line per manhattan segment; scheduler
  replay bypasses `new_*` so replays never double-log); arc → `xschem arc …
  layer`. `tcl_braceable()` refuses embedded `{}\` so the file always stays
  source-able. `#` markers (deferred): polygon close (no coordinate
  subcommand yet — Phase 3 mint), paste/merge drop, symbol-pin drop,
  rotate/flip-during-move, shape control-point drag (issue 0005). A limit
  that follows from the last one (issue 2237, Limits): the drag of a wire's
  end stores the wire anew at the end of the list in the session and is not
  replayed, so a line written AFTER such a drag that names a wire by its
  number (`xschem setprop wire <n> ...`, the property form's line) names
  another wire in the replay. Known
  accepted deltas: replay undo granularity differs (per-segment pushes),
  line/rect replay layer = rectcolor at replay time (layer switches are not
  yet logged). **Gesture-START commands (`xschem wire`, `xschem line gui`,
  `xschem rect`, no-arg `xschem move_objects`, …) are written by no door of a
  hand** (answered by issue 2045; before it this was "a Phase 3 reconciliation
  question"): the keys' rows are nolog'd (Slice D below), the context menu's
  table holds nothing for them, the toolbar has no logger, and the menubar's
  interceptor writes no line for a pick that only begins a gesture
  (`menu_pick_begins_gesture`, `src/action_registry.tcl`). The state such a
  line left in a replay was NOT benign: the command waited for ever (its clicks
  and its Escape are not in the log), and since issue 2045 the next
  `xschem undo` of the log only lets a waiting command go, so the replay kept
  an edit the session had taken back. A press of `u` that only gives a begun
  gesture up is written as a `#` comment for the same reason. A line TYPED in
  the Command window (`xschem line gui`) is still written as typed, and a
  replay of it is still one undo short. (The no-arg arm is still a legal, still
  unvalidated form — but as of issue **0266** a `move_objects` line whose
  FIRST TWO SLOTS are mis-cased or missing — `move_objects END`,
  `move_objects 40` — is a `TCL_ERROR` on replay instead of a silent
  `ui_state |= MENUSTART` mutation: it stops the replay with a message naming
  the bad token instead of diverging with no diagnostic. **That is the leading
  delta pair only.** The emitted form is
  `move_objects <dx> <dy> <rot> <flip> [-anchor <ax> <ay>] [kissing] [stretch]`, and a
  line truncated in the TAIL still replays silently as a different transform —
  measured, `… 0 0 1 0 -anchor 50` drops the anchor and rotates about the wrong
  pivot with rc 0 — issue **0406**; the sub-verb coordinates are unvalidated
  too, issue **0405**; and `copy_objects` has no validation at all, issue
  **0404**.) Smoke
  `tests/headless/test_gesture_end_log.tcl`; acceptance smoke extended with
  wire/rect/instance gestures + a byte-identical saved-schematic diff.
- **Phase 3 — DONE** (commits `bc4e2fc9` A, `3e911386` B, `a9111307` C,
  `c4dba7bb` D; plan `doc/claude/suggestions/plan_phase3_mints.md`, decisions locked
  2026-06-11). Slice A: `xschem scroll <dir>` / `xschem pan <dir>|<dx dy>` /
  `xschem snap half|double` / `xschem toggle_{stretch,orthogonal_wiring,
  draw_pixmap,show_netlist}` — each runs the SAME C body the bound chord runs
  (acts delegate to exported functions; equivalence by construction), csv
  command column filled → the 14 silent Layer A ids now log (only
  view.zoom_rect stays empty by design). Slice B: `xschem polygon x1 y1 …
  [prop]` coordinate form + `xschem get polygons <layer>`; the Layer C
  polygon `#` marker upgraded to the real command. Slice C: middle-button
  drag-pan logged as `xschem pan dx dy` (origin snapshotted at the two
  pan(START) sites, delta logged at the two un-pan sites). Slice D:
  ActionDef `nolog` flag + `xschem set_action_nolog`, honored by the
  Tcl-backed dispatch branch; the 14 gesture-START csv rows are nolog'd
  (effect logs at the gesture END; an aborted gesture leaves no trace —
  matches granularity decision 3). Audit note: those ids are not yet in the
  C registry (their keys are un-migrated switch cases, unbindable today);
  the flag arms automatically when a future migration registers them.

- **File-menu effects — DONE** (commit `105718e1`; plan
  `doc/claude/suggestions/plan_file_menu_logging.md`; user request 2026-06-11): every
  File-menu effect recorded as its resolved command. Opens →
  `xschem load {/abs/path}` at the two resolution points (`ask_new_file`
  dialog arm; scheduler load `-gui` interactive arm — supersedes Layer B's
  case-9 custom logging); new-window opens → `xschem load_new_window {f}`;
  save-as → `xschem saveas {f} schematic|symbol` (`saveas()` dialog arm);
  plain picks (Save, Clear, …) verbatim via the `menu_action_logged` wrapper
  in `build_menu_from_table` (csv-nolog gated; 19 File rows flagged);
  confirmed reload inside `action_reload`; quit → `xschem exit closewindow
  force` at the scheduler exit chokepoint just before process death (catches
  menu Close/Quit, the WM close button and typed exits exactly once — by
  necessity logged just-BEFORE evaluation, the only spot that still exists).
  Accepted caveats: a cancelled clear-confirm still logs the pick (the
  wrapper cannot see inside; record-the-pick semantics as Layer B); a
  sourced full-session log terminates the replayer at its final exit line
  (faithful); `xschem load -gui f` typed into the CIW would double-log
  (interactive marker, not a replay form). Smoke
  `tests/headless/test_file_menu_log.sh` (two processes; the quit line must
  be the log's LAST line).

**The feature is functionally complete.** Remaining gaps, all
deferred-by-design: click-select marker/replay (row 17, issue 0005),
stdin-REPL + TCP logging (issue 0003), non-File menus and un-migrated
C-switch keys (log only where a Layer B/C/file-menu effect hook covers
them),
rotate/flip-during-move single-command replay (needs an anchor-preserving
subcommand). `xschem set` coverage was resolved (issue 0066): content
mutations (change-layer, header_text) and edit-geometry (cadsnap/cadgrid,
resolved value) self-log at their cores; pure session-config/display sets stay
unlogged by design (no full-session config replay in v1, §6).
- **Acceptance test (the real one) — DONE** (`tests/headless/test_action_replay.sh`):
  record → replay → diff across two processes. Process A loads a fixture, is
  driven through bound actions via `xschem callback …`, snapshots state; process
  B loads the same fixture fresh, `source`s A's `Xschem.log`, snapshots; the
  snapshots must match. Diffs the geometry-INDEPENDENT state the log reproduces
  — the relative zoom transform (final/baseline), the colorscheme flag, object
  counts — not the absolute view (origin/absolute zoom depend on the mouse and
  the drawing-area size, which the log does not capture; see issue 0005). Guards
  against a vacuous pass (asserts the transform is non-trivial) and checks the
  log holds the expected replayable commands.

## 6. Future (explicitly not v1)

- `xschem select_at x y` exposing `find_closest_obj()` → click-select becomes
  replayable; stable Tcl referents for pins and text.
- Faithful full-session replay (causal chain: selections, descend/go_back,
  load) — v1 is a per-action, replay-where-possible log.
- CIW niceties: multi-line entry (composing across lines; the entry already
  *displays* wrapped lines), search/filter in the pane, rc toggle for
  auto-open, history persistence across sessions. (Command history itself
  landed 2026-06-11 — see §3.)
