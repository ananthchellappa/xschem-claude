# Add Wire Label (Cadence-style net-label form)

Status: implemented (fluid-editing), adversarial-review-hardened. Author: session 2026-07-12.

Review pass (workflow, 4 dimensions × adversarial verify): 10 confirmed / 2 refuted, all 8 distinct
fixed — leading-zero octal bus parse (`scan %d`), `wirelabel_preview` invariant leaks
(clear_drawing + add_sch_pin/add_symbol_pin arm both now zero it), `editing_symbol_view()` guard on
`add_wire_label`, bus-range width cap (4096), cross-form drop cross-talk (#8; the original
`::sympin_place` owner latch was **replaced** in issue 0246 by a per-owner drop witness — see
below), two stale binding-assertion tests (test_key_graph_context / test_phase3_mints), menu
accelerator. Refuted: exact-double pin compare (pins are on-grid), `place_wire_label` name lifetime.
Related: [schematic_add_pin.md](schematic_add_pin.md) (the sibling Add-Pin form this mirrors),
`cadence_pin_name_text.md`, `wire_stub_netlabel.md`.

## Goal

A Cadence-style **Add Wire Label** modeless form, very close to the Add-Pin form, that places
**net labels** (`lab_pin.sym` instances carrying `lab=<name>`) whose names the user types up
front — instead of the old "drop an `XXX` label, then edit it" flow (Symbol ▸ Place net pin
label / Alt+L, `xschem net_label 1`). That old place-anywhere flow is **removed** (its key/menu
are repointed to this form).

Two behaviours ship now; one checkbox is reserved (inert) for later work.

### The form

```
Add Wire Label
  Label Name: [ A B C[2:0]        ]
  [ ] Split bus                         (unchecked by default)
  [ ] Place multiple labels at once     (inert — deferred)
  ------------------------------------------------
  <status line>                         [ Close ]
```

- **Label Name** — one or more names. They form a placement **queue**, exactly like Add-Pin: a
  cursor preview of the current name follows the mouse; a left-click drops it (if legal, see
  *Placement constraint*) and the next queued name auto-arms. Each placed name is **consumed from
  the Name field** as it commits, so the field always shows what is still queued (`A B[2:0]` →
  `B[2:0]` after dropping `A`, → empty once all are placed). When the queue drains, placement
  stops but the form stays open (type more, or Esc/Close). Modeless. **Esc** dismisses the form
  from either the form or the canvas (focus lands on the canvas after a drop) — in any state, not
  only while a preview is attached.
- **Split bus** (functional now, **unchecked by default**) — see *Name parsing* below.
- **Place multiple labels at once** — reserved, disabled. (Semantics TBD by the user.)
- **No vertical-justification box here** — it lived on this form between issues 1623 and 1625 and
  was moved to the Edit Properties form; see *Vertical justification* below for why.

### Vertical justification (`sym_text_vstack`, `slickprop::inst_schema`) — issues 1623, 1625

The user labels a bus by typing a comma-separated token list; their own example, an 8-bit bus, is
`bg_trim<3:0>,en_fast,iref_trim<2:0>`. A per-instance `vjust` flag controls that list's **layout**:

* **off** — one line (`bg_trim[3:0],en_fast,iref_trim[2:0]`), i.e. today's behaviour.
* **on** — stacked, **one token per line, single-spaced, with NO blank line between them**.

`busname<3:0>` alone renders identically either way — a single token has nothing to stack. That is
the user's own diagnostic and the fastest check that an implementation is right. It is **opt-in**,
which is why a checkbox is the correct control.

**⚠ THE CONTROL IS ON THE EDIT PROPERTIES FORM, NOT ON THIS ONE (issue 1625).** Issue 1623 first put
a "Vertically justified" checkbox on the create form, and made it change **tokenisation**: with the
box ticked the whole typed entry became ONE label whose `lab=` was the comma list. The user
overruled that on 2026-09-30, in their own words:

> "When commas are used in the create form, that's multiple labels, not a bus. So the user can only
> specify bits of a bus using the property edit form."

The consequence is mechanical and not a matter of taste. If a comma in this form **always**
separates labels, then every label this form produces is a **single token** — and by the
diagnostic above a single token cannot stack. So a vertical-justification control here has nothing
to act on. `addlabel::start_pass` is now unconditional (`expand_names $name $split_bus`, no flag,
no branch), `addlabel::arm` publishes `::label_new_vjust 0` on **every** re-arm so no stale 1 can
leak into `place_wire_label()`, and the create form carries no such box.

**Where it lives instead.** `slickprop::inst_schema` (`src/property_form.tcl`) contributes one
bool row — token `vjust`, label **`Stack V`**, on-value `1` — to the Edit Properties form for any
symbol whose **`type`** is `label` (keyed on the type, not the file name, so a user's own label
cell gets it too). It is the same descriptor shape and the same `bool_checked` / `bool_value` pair
the slick text panel uses for `vcenter` / "Center V": a present-and-truthy token opens ticked, an
untouched box returns its loaded value verbatim (so a hand-written `vjust=true` survives), a
freshly unticked box removes the token. `slickprop::inst_owned` is the list `build_fields` skips in
its generic field loop — `vjust` is declared in no template, so a prop that carries it is *also*
listed by `to_fields` as an undeclared "Extra", and without the skip one token would get two
widgets.

**So the user's route to a stacked bus label is:** place a label, then in Edit Properties widen
`lab` to the comma-separated token list and tick `Stack V` — one edit, two fields, one Apply.
Row **V39** drives exactly that.

**This dissolves the Split-bus question** (`owed.sh` rule debt 1623: *"Split bus is silently ignored
when Vertically justified is ticked"*). "Split bus" is a create-form control read only by
`expand_names` inside `start_pass`, which now honours it on every pass; the stacking box is on a
different form and acts on one already-placed instance. The two can no longer be set on the same
operation, so neither can silently ignore the other.

**What did NOT change.** `addlabel::split_display_tokens` (commas **and** whitespace separate; `<>`
→ `[]` per token; runs of separators collapse and empty tokens are dropped) stays, and is still
reached — it is the per-token validator behind `addlabel::name_ok`'s comma-list arm, which is what
lets a comma-containing `lab=` (the property-form route) pass name validation at all. It is also
the Tcl-side statement of the display-line contract `sym_text_vstack()` implements in C, pinned by
rows V1–V5. `addlabel::expand_names` is untouched: its queue contract is pinned by 14 rows.

**⚠⚠ The stacking is a DISPLAY transform, and no line break may reach any netlist, save or
expansion path.** Measured at `1f42914d`: with a newline where the commas were, `expandlabel()`
(the bison grammar in `src/expandlabel.y` that every netlister and the bus-highlight machinery goes
through) eats it as whitespace and **concatenates** the tokens into
`bg_trim[3]en_fast,bg_trim[2]en_fast,…` — four plausible-looking, wholly wrong bit names where the
comma spelling gives the right eight, with no error and no dialog. An **unquoted** newline is worse
still: `SPACE(c)` in `src/token.c` counts `'\n'`, so `get_tok_value` truncates `lab=` at it. So the
newline exists only between `translate()` and the draw/measure call, built by `sym_text_vstack()`
(`src/draw.c`) at the **six** sites that render or measure a symbol text — `draw_symbol()`,
`draw_temp_symbol()`, `inst_text_bbox()` (draw.c), `svg_draw_symbol()` (svgdraw.c),
`ps_draw_symbol()` (psprint.c) and `symbol_bbox()` (select.c) — and **never inside `translate()`**,
whose callers include the netlisters and `save.c`.

The gate is a per-instance `vjust` token, because `draw_symbol()` copies out of the **shared**
`symptr->text[j]` — the same reason `text_size_<n>=`, `text_layer_<n>=` and `text_hidden_inst()`
are per-instance. Any truthy value stacks and `0`/`false`/`no`/absent does not (`strboolcmp`), which
is what the form's checkbox mirrors.

⚠ `place_wire_label()` (`src/actions.c`) still *can* write it, from `::label_new_vjust`, and that
plumbing is deliberately left in place — but since issue 1625 nothing ticks it: `addlabel::arm`
publishes **0** on every re-arm. That active clear is load-bearing, not tidiness: with no control on
the form, one stray `::label_new_vjust 1` left by an old script, a replayed action log or a
pre-1625 session would otherwise stack every label the form placed from then on, with nothing
anywhere to turn it off. Row **V20c** fences it.

**Brackets.** The stored and drawn spelling is `[hi:lo]`, and the drawn text is identical to the
netlisted net name. Showing the `<…>` the user typed is deliberately **out of scope**: `<` and `>`
are ordinary identifier characters to `parselabel.l`, so a label stored that way netlists silently
wrong (issue **1624**), and the supported route to angle brackets in output is the
`bus_replacement_char` preference.

Fence: section **V** of `tests/headless/test_add_wire_label.tcl` (registered in `hcases`; 234
checks headless, 223 on a Tk arm). V22 asserts the SPICE deck is **byte-identical** with the flag on
and off; V23 asserts every non-comment line of the deck is a whole card; V12/V15/V16/V17 assert the
box, the click target and the exported SVG all agree on the stacked line count and its even pitch.
Issue 1625 adds **V.7** (headless: the create-form control is gone from the source, the schema is
offered for `type=label` and nothing else, the write-back both ways, the drawing end to end, and
V39's whole user journey) and **V.8** (a Tk arm only, since `build_fields` makes widgets: one token
gets one widget, it is a `Checkbutton`, and an untouched box leaves the property string
byte-identical). V.8 prints an uppercase `SKIP:` under `--nogui`, so it is not counted into T1's
`skips=`; the armed spelling that runs it is `tests/headless/run_suites.sh test_add_wire_label`.

### Name parsing (`addlabel::expand_names names split_bus`)

Pure Tcl, headless-testable (mirrors `addpin::names_from`). Steps:

1. Split the entry on any run of **whitespace and/or commas** (`[,\s]+`), trimming ends.
   So `"A B C"`, `"A,B,C"`, and `"A, B  C"` all yield three tokens.
2. **Normalise** each token's bus brackets: `<` → `[`, `>` → `]`. So `B<2:0>` → `B[2:0]`,
   `B<3>` → `B[3]`. (Always — even with Split bus OFF; user intent for angle brackets is
   unambiguous.)
3. If **Split bus is ON** and a token matches `^(.+)\[\s*(\d+)\s*:\s*(\d+)\s*\]$` (a bit RANGE),
   expand it to one name per bit, walking hi→lo (or lo→hi when the range ascends):
   `B[2:0]` → `B[2] B[1] B[0]`; `B[0:2]` → `B[0] B[1] B[2]`.
   Non-range tokens (`A`, `A[3]`) and the OFF case pass through **verbatim** (normalised):
   Split bus OFF + `B[2:0]` → a single vector label named `B[2:0]`.

Editing the Name field OR toggling Split bus rebuilds the queue.

### Name validity — enforced at placement, not at entry (`addlabel::name_ok name`)

The entry field stays **permissive** — any text may be typed or **pasted** (from a netlist, a
spreadsheet, etc.) without being fought character-by-character. A name is validated only when it is
about to be placed (as it is *armed* to the cursor). A name is **valid** iff, after `<>`→`[]`
normalisation, it is a non-empty base of non-bracket characters optionally followed by ONE bus
suffix `[i]` or `[hi:lo]` (digits, single colon):

- valid: `A`, `a/b.c`, `B[2:0]`, `B<2:0>`, `B[3]`
- invalid: `B{2:0]` (curly), `C[2;0]` (`;` for `:`), `B[2:0` (unclosed), `B]`, bare `[2:0]`

When the head of the queue is invalid, **no preview is armed** (nothing can be dropped) and the form
status line turns **red** (`AddLabelErr.TLabel`): *"'…' has a syntax error — fix it to place"*. The
user corrects that name in the field; editing re-runs the queue and the corrected name arms
normally, clearing the red. Because names are consumed as they place, in `A B C[2;0]` the first two
drop fine and the form only flags `C[2;0]` when its turn comes.

### Placement constraint — "no stray net-labels"

Unlike the old `net_label` (drop anywhere), a label may only be **committed** where its pin
(the `lab_pin` `B` box at the instance origin) actually connects:

- **ON a wire** — the snap point lies on any wire segment (`touch()`), OR
- **exactly ON an instance pin** — the snap point coincides with a non-selected instance's
  PINLAYER pin (`touches_inst_pin()`).

The label preview itself is SELECTED during placement, so selected wires/instances are skipped
in the test (a label never satisfies the rule against itself). A click on empty canvas is
**refused**: the preview stays attached to the cursor (nothing committed, queue not advanced),
and the status line explains why. Predicate: `point_on_wire_or_pin(x, y)` (check.c).

## Invocation / key bindings (user-ratified)

- Default **`l`** opens the form (`edit.add_wire_label` → `xschem add_wire_label`), a rebindable
  registry action (idle-gated, canvas). This **shadows** the old plain-`l` graphic-line default.
- Graphic-line moves to default **Shift+L** (`tools.insert_line` → `xschem line gui`), also a
  new rebindable registry action.
- The former Shift+L action **`edit.toggle_orthogonal_wiring` ships UNBOUND** (rebind via
  `keybindings.csv` / `xschem bind`), same pattern as `view.center_at_cursor`/`view.pan`.
- The old **Alt+L** menu item (Place net pin label) and its C key branch are **repointed** to
  open this form. `xschem net_label 1` still exists as a command but is no longer bound.
- `net_label 0/2/3` (lab_wire / ipin / opin, Alt+Shift+L / Ctrl+P / Ctrl+Shift+P) are untouched.

All defaults are reconfigurable from a user's loadable rc/script via `bind`/`keybindings.csv`.

### Entering the form CANCELS an in-progress wire/line draw (issue 0240, user-ratified 2026-08-06)

`l` pressed **without** first leaving wire-draw mode used to arm two modal gestures at once, and
that is not a usable state at any flag setting: `end_place_move_copy_zoom()` tests `STARTWIRE`
(`callback.c:2872`) **before** the placement arm (`:2927`), so every click fed the wire and the
label could never reach its drop gate. Add-Wire-Label therefore **abandons the in-progress
wire/line first** — `abort_wire_line_command()` (`callback.c:494`), called from the scheduler
branch (`scheduler.c:1846`) so the key, the menu accelerator, the form's per-keystroke `-place`
re-arm and a scripted `xschem add_wire_label` all pass through it. Nothing is committed
(`new_wire()` stores and pushes undo only at `PLACE`, so an abandoned draw leaves no copper and no
stranded baseline), a menu-armed-but-unclicked wire/line is dropped too, `last_command` is cleared
so no press restarts a wire under the fresh preview, and the statusbar says what happened.

**"Wire-draw mode" is three states, not one**, and the gate must catch all three: a LIVE draw
(`ui_state & STARTWIRE`, rubber band up); a MENU-armed draw whose first click has not landed
(`MENUSTART` + `MENUSTARTWIRE`); and the **RESTING** command mode after a double-click ends a
segment — `ui_state` has no `STARTWIRE` at all, only `last_command`, and the diamond snap cursor
is the only tell. The resting state is the dangerous one: under `persistent_command`
(`cadence_style_rc:60`) `callback.c:7843` tests `last_command` alone and calls `start_wire()`
*before* any placement is offered the click, so a label armed there can never be dropped. Gating
on `ui_state` alone shipped that bug (issue 0240 follow-up, 2026-08-06).

It is **not** `abort_operation()`: on a `-place` re-arm a preview is already live, and tearing that
down would clear `sympin_preview` and make the next `-place` push a **second** undo baseline for
one gesture (see #8 and the one-baseline rule below). `-drop` is not gated — by then the wire is
long gone.

### The reverse door: a wire/line verb during a live label preview (issue 0243 F2, ratified 2026-08-07)

The exclusion holds in **both** directions. Pressing `w` (or Shift+L, `W`/`s` snap wire, the
context-menu inserts, the Wire/Line menu or toolbar entries, or a scripted `xschem wire|line gui` /
`xschem snap_wire`) while a label preview rides the cursor **abandons the preview** and starts
drawing — `leave_placement_for()` (`callback.c`), the mirror of `leave_wire_draw_for()`, wrapping
the shared `abort_placement_preview()`. Same ratified rule as `l`: whatever you just pressed is what
you meant. The preview is torn down undo-free. Until issue 1977 the sentence here went on "so the
gesture still owns exactly one baseline": the baseline of the first arm stayed in the undo list
after a preview that was given up, and the first `u` after it showed nothing. **Since issue 1977
(second pass, 2026-12-08) a preview that is given up, by Escape, by `u`, by `U` or by another
gesture's arm, leaves no undo step:** the teardown takes the first arm's baseline back
(`undo_gesture_note()` at the arm, `undo_gesture_drop()` in `abort_placement_preview()`), and what
could be redone before the form still can. A label that is put down keeps the baseline as its one
step. Row E6 of `tests/headless/test_placement_wire_gate.tcl` and rows `G-label-*` of
`tests/headless/test_given_up_leaves_no_step_1977.tcl`.

One carve-out: while a **multiple selection** is live (e.g. `Ctrl+A` under the preview — the forms
are modeless) the gate DECLINES instead, says so in the statusbar, and the draw does not arm. The
teardown is a `delete()`, which removes the selection rather than the preview (issue **0241**,
open), so abandoning there would wipe the drawing. That carve-out goes away when 0241 lands.

The gate sits at each **verb**, not inside `start_wire()`/`start_line()` (which the sketch in 0243
originally proposed): those primitives are also the per-*click* continuation of a running draw —
under `persistent_command` every press calls `start_wire()` before `end_place_move_copy_zoom()` sees
the click — so a teardown there would drop a pending placement on an ordinary click. The scripted
coordinate forms (`xschem wire x1 y1 x2 y2`) are excluded, same rule as `-drop`.

Note `p` (Add Pin) and the symbol-placement dialogs were gated by issue **0243** F1 on 2026-08-07;
`add_graph`, `add_image`, `net_label 0/2/3`, `Ctrl+V` merge, `r`/`P`/`t` and the context-menu text
insert still permit the double-arm and are tracked by issue **0247** (ESC does clean up after them
since 0243 F3 — what remains is the jam while both are armed).
Beware when testing this class: `xschem add_wire_label -drop` calls `wire_label_try_commit()`
directly and bypasses `end_place_move_copy_zoom()`, so headlessly a label DOES drop while
`STARTWIRE` is live, where the GUI click cannot. Assert on the flags, not on `-drop`'s return.

### The read verbs: `netlist` also abandons the preview (issue 0263, 2026-08-09)

`xschem netlist` (and Shift-N, the toolbar button, and the `-keep_symbols` cellview/reroute calls
in `xschem.tcl`) **abandons a live label preview** and says so —
`Netlist: pending placement abandoned`, held for 5 s so the netlister's own status lines cannot
bury it. Same `leave_placement_for()` teardown, same ratified rule, at the netlist verb.

This is not a courtesy: an undropped preview is a fully-formed `lab_pin` in `xctx->inst[]`, so
`name_nodes_of_pins_labels_and_propagate()` took its `lab=` as a node name and `name_attached_nets()`
stamped it on the whole net — a cell that netlists as `R1 net1 GND 1k` came out `R1 FOO GND 1k`, in
every backend, with no error. Worse, the hierarchical driver's
`push_undo` → `unselect_all(1)` → `pop_undo` round trip then **committed** the preview as an
ordinary instance, so ESC could not take it back and `modified` still read 0. Filtering the
traversal instead was rejected: `preview_sel`, the stamp such a filter would key off, is cleared by
the driver's own `clear_drawing()` before the pass that needs it.

The user-visible consequence for this feature: **a netlist taken while you are still typing a label
throws the label away.** That is the open question the fix records (issue 0263 decision D2) — the
alternative, preserving the gesture across the driver's document round trip, is a much larger
change in five backend drivers. `-drop` is unaffected, and so is a netlist taken with nothing armed
(the gate is a total no-op then — asserted, because it is what keeps the committed goldens
byte-identical).

### #8 Cross-form drop cross-talk — who owns the drop that just committed (issue 0246, 2026-08-11)

Both modeless forms are singletons and both append `after_drop` to the **same** `.drw
<ButtonRelease>`, so on every canvas release *both* run. Each must answer one question: "was that
**my** drop?" — because the wrong answer drains a queued name the form never placed, consumes it
from the entry field, and re-arms the *other* form's preview on the user's cursor.

The first answer was `::sympin_place`, a bare Tcl global each `arm()` set to `pin`/`label`. It was
**write-only**: written unconditionally *after* a `-place` that can arm nothing (in a `.sym` view
`add_wire_label` short-circuits and returns OK), never cleared by any escape/destroy path, and —
worst — read **above** the issue-0122-E1 witness compare in both `after_drop`s, so a stale value
made the non-owner return silently with `armed=1` and *suppressed* the "placement paused" recovery
E1 exists to deliver. Measured zombie (no state injection): label arms → pin arms on top (the C
tears the label preview down) → the label form's redundant-rearm shortcut returns before the latch
write (`placing()` is owner-blind, issue **0401**) → the pin form closes without clearing the latch
→ one stray release leaves the label form armed, queued and silent.

It is now **the C that answers**, at the one place the fact is still live. `end_move_copy_logged()`
is the single commit funnel; inside its existing `(ui & START_SYMPIN) && sympin_preview` gate it
bumps `sympin_drops` (the total, unchanged for existing callers) and **also** exactly one of
`sympin_drops_pin` / `sympin_drops_label`, chosen by `wirelabel_preview` — 1 for a net-label
commit, 0 for a pin commit, because both pin arms force it to 0, the label arm sets it, and
`wire_label_try_commit()` clears it only *after* calling the funnel. Invariant:
`sympin_drops == sympin_drops_pin + sympin_drops_label`.

Each form snapshots and compares **only its own part** (`addpin::drops` / `addlabel::drops` over
`xschem get sympin_drops_pin|_label`), so a sibling's commit leaves it equal to `drop_snap` and the
form takes the ordinary E1 path: disarm, keep the queue, and post *"placement paused -- press l or
edit the name to go on"* (the words since issue 2430; the key as it is bound). That last line is the one behaviour
change: where the non-owner used to bail silently while still claiming `armed=1`, it now says so.
Its `armed=1` was already false at that moment — the sibling's `-place` had torn its preview down
— and an aborted gesture must not lie about its state (0244/0267/0270).

**Since issue 2430** the other form says so at the ARMING, not at the next click
(`tell_place_forms()`, `formplace::taken`), and the pair with Create Instance is held too: the
`-place` arms give up a symbol, a text, a graph or a plain net label in hand
(`leave_placement_for()`) where they left it on the sheet. A form opened with no name in it, or
closed, gives up its OWN thing alone (`formplace::own`). A thing held in another tab of the main
window is given up too (`formplace::alone`).

Residues filed, not fixed here: `placing()` is still owner-blind (**0401**) and an arm that armed
nothing still sets `armed=1` and posts "placing …" in a symbol view (**0402**). 0246 removes the
*harm* of the latter — a symbol-view label form can never move `sympin_drops_label`, so it can
never drain — not the claim.

## Implementation map

C:
- `point_on_wire_or_pin(x,y)` — **check.c** (public; reuses static `touches_inst_pin`). Skips
  SELECTED wires/instances. Declared in xschem.h.
- `place_wire_label(name)` — **actions.c** (twin of `place_sch_pin`): `find_file_first
  lab_pin.sym`, prop `name=l1 lab=<name>`, `place_symbol(...,4/*select*/,1,0/*undo owned by
  driver*/)`.
- `xctx->wirelabel_preview` — **xschem.h** flag: the current START_SYMPIN preview is a
  constrained wire-label (triggers the drop gate). Set with `sympin_preview` at arm; cleared
  wherever `sympin_preview` is (abort at callback.c ~242, commit at ~1731, and the gate).
- `xschem add_wire_label` — **scheduler.c** ('a' letter-dispatch, beside `add_sch_pin`): bare →
  `addlabel::open`; `-place` → reuse the sympin undo-clean re-arm dance, set both preview flags,
  `place_wire_label(::label_new_name)`; `-drop [x y]` → reposition preview then
  `wire_label_try_commit()` (headless seam + shared gate). On `place_wire_label` failure clear
  both preview flags (mirrors the add_sch_pin guard).
- `wire_label_try_commit()` — **callback.c** (public): the shared drop gate. Commits (move END +
  clear flags) iff `point_on_wire_or_pin(snap)`, else refuses (keeps preview). Used by BOTH the
  GUI button path (`end_place_move_copy_zoom` STARTMOVE branch: commit→return 1, refuse→**swallow**
  the click, return 1) and `add_wire_label -drop`.
- `xctx->sympin_drops{,_pin,_label}` — **xschem.h**: the committed-drop witness and its per-owner
  split (#8). Bumped together in `end_move_copy_logged` (**callback.c**, helpers
  `sympin_owner_is_label` / `sympin_count_owner`); read back via `xschem get sympin_drops`,
  `… sympin_drops_pin`, `… sympin_drops_label` (**scheduler.c**, beside the existing getter).
- Registry + default binds — **callback.c**: add `edit.add_wire_label`, `tools.insert_line`;
  `set_input_binding_idle('l', …add_wire_label)`, `('L', …insert_line)`; drop the `'L'`
  toggle_orthogonal default. Repoint Alt+L branch (~4846) to `addlabel::open`.

Tcl:
- `addlabel::` namespace — **xschem.tcl** (modeled on `addpin::`): `expand_names`,
  `open`/`start_pass`/`arm`/`after_drop`/`escape`/`on_destroy`, status. Arms via `xschem
  add_wire_label -place` (`::label_new_name`). `on_reject` updates the status on a refused drop.
  `addlabel::drops` (and its `addpin::` twin) is the form's own drop witness — the #8 owner split;
  `arm` snapshots it into `drop_snap`, `after_drop` requires it to have risen.
- Menu — **xschem.tcl**: repoint the Place-net-pin-label item to `addlabel::open`, relabel
  "Add Wire Label", accelerator `l`.

Data files:
- **actions.csv** — add `edit.add_wire_label` row; `tools.insert_line` row already exists.
- **keybindings.csv** — regenerated from the live table (`save_input_bindings_file … {key}`) so
  the drift guard (test_bindings_file) stays green by construction.

## Tests

`tests/headless/test_add_wire_label.tcl` (RED-first, run_regression hcases):
- **Parsing**: every `expand_names` case above (both Split-bus states, `<>`/`[]`, ascending
  ranges, mixed separators, single-bit, empty).
- **Predicate**: fixture wire + instance-pin → `point_on_wire_or_pin`/`xschem net_at` true on
  the wire and on the pin, false off-copper, false on the selected preview.
- **Constrained drop**: `add_wire_label -place` then `-drop` ON copper commits a `lab_pin`
  instance with `lab=<name>` (placing→0); `-drop` OFF copper refuses (placing→1, not committed).
- **Binding**: `edit.add_wire_label` is a real bindable id, default-bound to `l`;
  `tools.insert_line` bound to Shift+L.
- Add `add_wire_label` to `test_readonly_guard.tcl`.

Sabotage checks (green-but-hollow guard): breaking the range-expansion regex fails the bus
cases; making the gate always-true fails the OFF-copper refuse case.
