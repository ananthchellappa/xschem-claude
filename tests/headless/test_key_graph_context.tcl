# Phase 3c (c4/c5): proves the 'f' key's graph-vs-canvas routing is now DATA
# (a DEV_KEY dispatch at the top of handle_key_press consults the binding table:
# canvas row -> view.zoom_full, over_graph row -> graph.forward) instead of the
# inline waves_selected guard that used to sit in the switch's case 'f'.
#
# Fires KeyPress events for 'f' (keysym 102) whose pointer lands (a) over a
# waveform graph -> routed to the graph, canvas zoom unchanged; (b) on bare
# canvas -> full zoom (canvas zoom changes).
# Run under X with --pipe:
#   ./src/xschem --pipe --script tests/headless/test_key_graph_context.tcl
# ISSUE 1919: without Tk the suite died on `focus` and printed no verdict; it
# now says that it did not run, in the words the drivers read as a skip.
if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X; real key events on a canvas)"; flush stdout; exit 0 }
update idletasks
focus -force .drw

set fail 0
set npass 0
proc check {name ok detail} {
  global fail npass
  if {$ok} { puts "ok:   $name $detail"; incr npass } else { puts "FAIL: $name $detail"; incr fail }
}

# Some canvas actions exercised below (e.g. Shift+A -> view.toggle_show_netlist)
# pop a modal alert whose stock proc ends in `tkwait window` — with no user to
# dismiss it the script hangs forever, and under WSLg the dialog's auto-raise is
# focus-nondeterministic (issue 0001). The assertions only inspect the side
# effect (a toggled Tcl var), not the dialog, so neutralize the modal — the same
# way this test stubs every other side-effectful proc it triggers.
proc alert_ {args} { return 1 }

# no-modifier key consults the graph only when graph_use_ctrl_key is off
set graph_use_ctrl_key 0

# load a schematic with a graph rect at schematic coords 540,-740 .. 1200,-340
set repo [file normalize [file join [file dirname [info script]] .. ..]]
# ISSUE 1919: THE KEYS ARE PRESSED ON A COPY OF THE EXAMPLE, IN SCRATCH. Several
# of the keys below edit the sheet (the autosave it left is larger than the
# example); the product writes an autosave beside a sheet with unsaved edits
# (set_modify() -> write_backup(), as for a user who edits and has not saved),
# and the suite exits with the edits unsaved. Run on the example itself it left
# `tb_test_evaluated_param~.sch` in the examples folder of the tree, every
# time. The copy has the same graph at the same place; the two rows at the foot
# say where the autosave went. scratch.tcl also gives the suite its stall bound.
source [file join [file dirname [info script]] scratch.tcl]
set kg_dir  [test_scratch key_graph_context]
set kg_tree [file join $repo xschem_library examples tb_test_evaluated_param.sch]
set kg_bak  [file join $repo xschem_library examples tb_test_evaluated_param~.sch]
set kg_bak_before [file exists $kg_bak]
set kg_sch  [file join $kg_dir tb_test_evaluated_param.sch]
file copy -force $kg_tree $kg_sch
# ...and the one symbol the example finds beside itself, so every instance of
# the copy has its symbol (row FX0).
file copy -force [file join $repo xschem_library examples test_evaluated_param.sym] \
                 [file join $kg_dir test_evaluated_param.sym]
# the example itself is only LOADED and measured (nothing is edited, so no
# autosave), then the copy takes its place for everything below. The
# full-view zoom of the copy is NOT the example's, and is not compared: the
# title block of the sheet prints the sheet's own path, the copy's path is
# longer, and the extent grows with it (measured with the copy in two folders
# of different name lengths). The rows below compute every position from the
# live zoom and origin, so they do not depend on it.
proc kg_sheet {} {
  set o [list [xschem get instances] [xschem get wires]]
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    lappend o "[xschem getprop instance $i cell::name]:[xschem getprop instance $i cell::type]"
  }
  return $o
}
xschem load $kg_tree
set kg_ref [kg_sheet]
xschem load $kg_sch
check "FX0 the scratch copy is the example: same instances and wires, every symbol found with its type" \
  [expr {[kg_sheet] eq $kg_ref && [lindex $kg_ref 0] > 0}] "([lrange $kg_ref 0 1])"
xschem zoom_full
update idletasks

# schematic -> screen pixel, recomputed live each call because zooming/panning
# shifts xorigin/yorigin/zoom and so moves the graph's screen position:
#   X_TO_XSCHEM(s) = s*zoom - origin  =>  s = (sch+origin)/zoom
proc screen {sx sy} {
  set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
  list [expr {int(($sx+$xo)/$zm)}] [expr {int(($sy+$yo)/$zm)}]
}
proc keyat  {x y ks} { xschem callback .drw 2 $x $y $ks 0 0 0; update idletasks }
proc wheelat {x y}   { xschem callback .drw 4 $x $y 0 4 0 0; update idletasks }
set F 102   ;# keysym for 'f'

# --- the data: 'f' rows exist (canvas->zoom_full, over_graph->forward). Ctrl-f gained
#     an over_graph routing row in Phase 3d.1b (property-search canvas behavior stays in
#     C), so Ctrl-f still has NO canvas row. Alt-f DOES have one now: the in-place
#     horizontal flip was migrated out of the switch so the chord is remappable
#     (edit.flip_in_place, plus a Super twin — see act_flip_in_place). ---
set dump [xschem bindings dump]
check "canvas f -> view.zoom_full row present" \
  [expr {[lsearch -exact $dump {key 102 0 canvas view.zoom_full}] >= 0}] {}
check "over_graph f -> graph.forward row present" \
  [expr {[lsearch -exact $dump {key 102 0 graph graph.forward}] >= 0}] {}
check "no Ctrl-f CANVAS row (property search stays in C)" \
  [expr {[lsearch -glob $dump {key 102 ctrl canvas *}] < 0}] {}
check "Alt-f / Super-f CANVAS rows -> edit.flip_in_place" \
  [expr {[lsearch -exact $dump {key 102 alt canvas edit.flip_in_place}]   >= 0 &&
         [lsearch -exact $dump {key 102 super canvas edit.flip_in_place}] >= 0}] {}
check "no Alt-f OVER_GRAPH row (flip never routes to a graph)" \
  [expr {[lsearch -glob $dump {key 102 alt graph *}] < 0}] {}

# perturb the canvas zoom away from "full" so a subsequent zoom_full is observable
lassign [screen 870 100] cx cy   ;# below the graph: bare canvas
wheelat $cx $cy                  ;# canvas wheel-up: zoom in
set zp [xschem get zoom]

# (a) 'f' over the graph forwards to the graph -> the *canvas* zoom does NOT change
lassign [screen 870 -540] gx gy  ;# center of the graph rect (live coords)
keyat $gx $gy $F
check "over-graph f leaves canvas zoom" [expr {[xschem get zoom] == $zp}] \
  "(z=$zp @ $gx,$gy)"

# (b) 'f' over bare canvas does a full zoom -> canvas zoom changes back from $zp
lassign [screen 870 100] cx cy   ;# live coords after step (a)
keyat $cx $cy $F
check "over-canvas f zooms full" [expr {[xschem get zoom] != $zp}] \
  "(zp=$zp z1=[xschem get zoom] @ $cx,$cy)"

# ---- arrow keys (Phase 3c c4/c5 batch 2): no-modifier scroll is data-driven ----
set Up 65362; set Down 65364; set Left 65361; set Right 65363
proc origin {} { list [xschem get zoom] [xschem get xorigin] [xschem get yorigin] }

# the data: all 4 arrows have canvas-scroll + over_graph-forward rows, and NO
# modified-arrow rows (Ctrl+Left/Right tab-switch etc. stay in the C switch)
check "arrow scroll rows present" [expr {
  [lsearch -exact $dump {key 65362 0 canvas view.scroll_up}]    >= 0 &&
  [lsearch -exact $dump {key 65363 0 canvas view.scroll_right}] >= 0 &&
  [lsearch -exact $dump {key 65362 0 graph graph.forward}]      >= 0 }] {}
check "no modified-arrow CANVAS rows (pan/tab-switch stays in C)" [expr {
  [lsearch -glob $dump {key 65361 ctrl canvas *}] < 0 &&
  [lsearch -glob $dump {key 65363 ctrl canvas *}] < 0 }] {}

# (c) Up arrow on bare canvas -> vertical scroll (yorigin moves; zoom & xorigin not)
lassign [screen 870 100] cx cy
lassign [origin] z0 x0 y0
keyat $cx $cy $Up
lassign [origin] z1 x1 y1
check "over-canvas Up = vertical scroll" [expr {$z1==$z0 && $x1==$x0 && $y1!=$y0}] \
  "(z:$z0->$z1 x:$x0->$x1 y:$y0->$y1)"

# (d) Right arrow on bare canvas -> horizontal scroll (xorigin moves; zoom & yorigin not)
lassign [screen 870 100] cx cy
lassign [origin] z0 x0 y0
keyat $cx $cy $Right
lassign [origin] z1 x1 y1
check "over-canvas Right = horizontal scroll" [expr {$z1==$z0 && $y1==$y0 && $x1!=$x0}] \
  "(z:$z0->$z1 x:$x0->$x1 y:$y0->$y1)"

# (e) Up arrow over the graph forwards to the graph -> the canvas origin does NOT move
lassign [screen 870 -540] gx gy
lassign [origin] z0 x0 y0
keyat $gx $gy $Up
lassign [origin] z1 x1 y1
check "over-graph Up leaves canvas origin" [expr {$z1==$z0 && $x1==$x0 && $y1==$y0}] \
  "(z:$z0->$z1 x:$x0->$x1 y:$y0->$y1 @ $gx,$gy)"

# ---- Group B routing-only (Phase 3c): canvas behavior stays in C, only the
#      graph-vs-canvas routing is data. Verified with Ctrl+b -> sym_txt.
#      NOTE: 'A' (Shift+a) used to be Group-B routing-only but was fully migrated in
#      Phase 3d.2 batch 3 (now has a canvas row -> view.toggle_show_netlist); its
#      behavioral round-trip below still holds and now exercises the canvas row.
#
# ⚠⚠ TWO-PANE item 16 (R9) DELETED Ctrl+b's over_graph ROW. The Signal Browser's
# chord moved Ctrl-L -> Ctrl-B, and 98 is a `graphkeys` member whose membership
# is unconditional on modifiers, so the waveform viewer's own key_filter now
# REFUSES to forward Ctrl-b (a modifier carve-out beside Ctrl-d's) and the C
# table's `key 98 ctrl graph graph.forward` row was removed with it — see
# src/callback.c and doc/claude/specs/waveform_signal_browser_two_pane.md §8.1.
# Ctrl+b is therefore no longer routed anywhere: the CANVAS arm owns it
# everywhere, over a graph included. The two claims below RECORD that deletion
# (an explicit absence, and the inverted behavioural leg) instead of losing it.
# Nothing was deleted from this file. ----
proc keyats {x y ks st} { xschem callback .drw 2 $x $y $ks 0 0 $st; update idletasks }
set Akey 65; set bkey 98
set Shift 1; set Ctrl 4

# the data: over_graph rows for the migrated chords, and NO canvas rows for the keys
# whose canvas behavior still falls through to the C switch (a/Ctrl, b/Ctrl). 'A' is
# excluded — it now owns a canvas row (asserted in the batch-3 section below).
check "Group B over_graph rows present" [expr {
  [lsearch -exact $dump {key 97 ctrl graph graph.forward}] >= 0 &&
  [lsearch -exact $dump {key 65 0 graph graph.forward}]    >= 0 &&
  [lsearch -exact $dump {key 66 0 graph graph.forward}]    >= 0 }] {}
# TWO-PANE item 16: the 98/ctrl term dropped out of the conjunction above and
# becomes an explicit ABSENCE here, so the deletion is a recorded claim rather
# than a term that quietly went missing. Its POSITIVE CONTROL is the bare-b
# idle row, which is NOT deleted (asserted again in the 3d.1b section below).
check "over_graph Ctrl+b row is GONE (two-pane item 16 / R9), bare-b row stays" [expr {
  [lsearch -exact $dump {key 98 ctrl graph graph.forward}]      <  0 &&
  [lsearch -exact $dump {key 98 0 graph graph.forward idle}]    >= 0 }] {}
check "Group B has no canvas rows (behavior stays in C)" [expr {
  [lsearch -glob $dump {key 97 ctrl canvas *}] < 0 &&
  [lsearch -glob $dump {key 98 ctrl canvas *}] < 0 }] {}

# 'A' (Shift+a) toggles netlist_show on the canvas (now via its canvas row); over a
# graph it forwards (no toggle, because A keeps its over_graph row)
lassign [screen 870 100] cx cy
set b0 $netlist_show
keyats $cx $cy $Akey $Shift
check "canvas A toggles netlist_show" [expr {$netlist_show != $b0}] "($b0 -> $netlist_show)"
lassign [screen 870 -540] gx gy
set b1 $netlist_show
keyats $gx $gy $Akey $Shift
check "over-graph A leaves netlist_show" [expr {$netlist_show == $b1}] "($b1 == $netlist_show)"

# Ctrl+b toggles sym_txt on the canvas — the surviving POSITIVE CONTROL, and the
# reason the inverted leg below is a routing statement rather than a "Ctrl+b is
# broken" statement. MEASURED both sides of the deletion: canvas 1, canvas 1.
lassign [screen 870 100] cx cy
set b0 $sym_txt
keyats $cx $cy $bkey $Ctrl
check "canvas Ctrl+b toggles sym_txt" [expr {$sym_txt != $b0}] "($b0 -> $sym_txt)"
# ⚠ INVERTED BY TWO-PANE item 16 (R9), and MEASURED rather than reasoned: with
# the over_graph row present this read 0 (no toggle over a graph); with the row
# deleted it reads 1. That is a real, declared behaviour change for a graph
# EMBEDDED IN A SCHEMATIC — spec §10 declared limit 9 — not an accident, and
# this leg is what stops the next reader filing it as a bug.
lassign [screen 870 -540] gx gy
set b1 $sym_txt
keyats $gx $gy $bkey $Ctrl
check "over-graph Ctrl+b now TOGGLES sym_txt too (two-pane item 16 deleted the graph routing row, so the canvas arm owns the chord everywhere)" \
  [expr {$sym_txt != $b1}] "($b1 -> $sym_txt)"

# ---- Ctrl+Left/Right tab-switch: routing is data, tab-switch stays in C ----
# Ctrl+arrow must NOT scroll (that distinguishes it from the no-mod arrow, which
# does); on the canvas it switches tabs (origin unchanged), over a graph it forwards
# (origin unchanged). The strong signal is "origin does not move like a scroll".
check "Ctrl+arrow over_graph rows present" [expr {
  [lsearch -exact $dump {key 65361 ctrl graph graph.forward}] >= 0 &&
  [lsearch -exact $dump {key 65363 ctrl graph graph.forward}] >= 0 }] {}
check "Ctrl+arrow has no canvas rows (tab-switch stays in C)" [expr {
  [lsearch -glob $dump {key 65361 ctrl canvas *}] < 0 &&
  [lsearch -glob $dump {key 65363 ctrl canvas *}] < 0 }] {}

lassign [screen 870 100] cx cy
lassign [origin] z0 x0 y0
keyats $cx $cy $Right $Ctrl
lassign [origin] z1 x1 y1
check "canvas Ctrl+Right does not scroll (tab switch)" [expr {$z1==$z0 && $x1==$x0 && $y1==$y0}] \
  "(z:$z0->$z1 x:$x0->$x1 y:$y0->$y1)"

lassign [screen 870 -540] gx gy
lassign [origin] z0 x0 y0
keyats $gx $gy $Right $Ctrl
lassign [origin] z1 x1 y1
check "over-graph Ctrl+Right leaves canvas origin (forwarded)" [expr {$z1==$z0 && $x1==$x0 && $y1==$y0}] \
  "(z:$z0->$z1 x:$x0->$x1 y:$y0->$y1 @ $gx,$gy)"

# ---- 't' routing (Phase 3c): plain t (place text, EXACT) and Ctrl+t (new schematic,
#      FAMILY rstate&Ctrl). Only the over-graph FORWARD path is exercised here: the
#      canvas behaviors are deliberately not triggered (place_text starts a modal
#      placement; Ctrl+t creates a new schematic/tab — both would mutate the fixture).
set tkey 116
check "'t' over_graph rows present" [expr {
  [lsearch -exact $dump {key 116 0 graph graph.forward}]    >= 0 &&
  [lsearch -exact $dump {key 116 ctrl graph graph.forward}] >= 0 }] {}
check "'t' has no canvas rows (place_text/new_schematic stay in C)" [expr {
  [lsearch -glob $dump {key 116 0 canvas *}]    < 0 &&
  [lsearch -glob $dump {key 116 ctrl canvas *}] < 0 }] {}

# plain 't' over a graph forwards -> place_text must NOT run (PLACE_TEXT=1024 stays clear)
lassign [screen 870 -540] gx gy
set u0 [xschem get ui_state]
keyat $gx $gy $tkey
check "over-graph t forwards (no place_text)" \
  [expr {[xschem get ui_state] == $u0 && !([xschem get ui_state] & 1024)}] \
  "(ui_state $u0 -> [xschem get ui_state])"

# ---- Phase 3d.1: Tcl-command-backed action ('B' = edit header). The whole case 'B'
#      is gone from the switch; canvas -> prop.edit_header_license_text (tcleval; id
#      renamed at d4a to the pre-existing actions.csv id), graph -> forward.
#      Stub the real proc so the effect is observable without opening the dialog. ----
set ::hdr_calls 0
proc update_schematic_header {} { incr ::hdr_calls }
check "B canvas row -> prop.edit_header_license_text" \
  [expr {[lsearch -exact $dump {key 66 0 canvas prop.edit_header_license_text}] >= 0}] {}
check "bind accepts a Tcl-backed id" \
  [expr {![catch {xschem bind key 66 0 canvas prop.edit_header_license_text}]}] {}
check "bind still rejects an unknown id" [catch {xschem bind key 66 0 canvas no.such.action}] {}

# canvas 'B' runs the Tcl command; over a graph it forwards (command NOT run)
lassign [screen 870 100] cx cy
set n $::hdr_calls
keyat $cx $cy 66
check "canvas B runs update_schematic_header" [expr {$::hdr_calls == $n + 1}] "(calls=$::hdr_calls)"
lassign [screen 870 -540] gx gy
set n $::hdr_calls
keyat $gx $gy 66
check "over-graph B forwards (command not run)" [expr {$::hdr_calls == $n}] "(calls=$::hdr_calls)"

# ---- Phase 3d.2: canvas-only command keys (H = C-backed, Alt-h = Tcl-backed).
#      The point of the dispatch refinement: a canvas-only key must still work when
#      the pointer is over a graph (it never forwarded). Proven with Alt-h/schpins. ----
set ::schpins_calls 0
proc schpins_to_sympins {} { incr ::schpins_calls }
set Alt 8   ;# Mod1Mask
check "H / Alt-h rows present" [expr {
  [lsearch -exact $dump {key 72 0 canvas sym.attach_net_labels_to_component_instance}] >= 0 &&
  [lsearch -exact $dump {key 72 ctrl canvas sym.make_schematic_and_symbol_from_selected_components}] >= 0 &&
  [lsearch -exact $dump {key 104 alt canvas sym.create_symbol_pins_from_selected_schematic_pins}] >= 0 }] {}
check "H / Alt-h are canvas-only (no over_graph rows)" [expr {
  [lsearch -glob $dump {key 72 * graph *}]   < 0 &&
  [lsearch -glob $dump {key 104 alt graph *}] < 0 }] {}
# Alt-h on canvas runs the Tcl command
lassign [screen 870 100] cx cy
set n $::schpins_calls
keyats $cx $cy 104 $Alt
check "canvas Alt-h runs schpins_to_sympins" [expr {$::schpins_calls == $n + 1}] "(calls=$::schpins_calls)"
# Alt-h OVER A GRAPH still runs it (canvas-only key; refinement keeps it working)
lassign [screen 870 -540] gx gy
set n $::schpins_calls
keyats $gx $gy 104 $Alt
check "over-graph Alt-h still runs schpins (canvas-only)" [expr {$::schpins_calls == $n + 1}] "(calls=$::schpins_calls)"

# ---- Phase 3d.2 batch 2: clean canvas-only command keys (y, T, O). The g/G snap
#      defaults were REMOVED -- snap/grid/highlight ops now ship UNBOUND and are
#      user-bound (doc/claude/specs/keybind_snap_grid_actions.md). They remain registered
#      actions, tested by binding them explicitly in the round-trip below. ----
check "batch-2 canvas rows present" [expr {
  [lsearch -exact $dump {key 121 0 canvas edit.toggle_stretch}] >= 0 &&
  [lsearch -exact $dump {key 84 0 canvas prop.toggle_ignore_attribute_on_selected_instances}] >= 0 &&
  [lsearch -exact $dump {key 79 0 canvas view.toggle_colorscheme}] >= 0 }] {}
check "snap actions ship UNBOUND (no default g/G rows)" [expr {
  [lsearch -exact $dump {key 103 0 canvas view.snap_half}] < 0 &&
  [lsearch -exact $dump {key 71 0 canvas view.snap_double}] < 0 }] {}
check "batch-2 keys are canvas-only (no graph rows)" [expr {
  [lsearch -glob $dump {key 121 * graph *}] < 0 && [lsearch -glob $dump {key 71 * graph *}] < 0 &&
  [lsearch -glob $dump {key 103 * graph *}] < 0 && [lsearch -glob $dump {key 84 * graph *}] < 0 &&
  [lsearch -glob $dump {key 79 * graph *}] < 0 }] {}

lassign [screen 870 100] cx cy
set b $enable_stretch; keyat $cx $cy 121
check "y toggles enable_stretch" [expr {$enable_stretch != $b}] "($b -> $enable_stretch)"
set b $dark_colorscheme; keyat $cx $cy 79
check "O toggles dark_colorscheme" [expr {$dark_colorscheme != $b}] "($b -> $dark_colorscheme)"
# snap_half/snap_double now ship UNBOUND: bind g/G explicitly, then verify the actions
# still scale cadsnap (functionality preserved; only the default chord was removed).
xschem bind key 71 0 canvas view.snap_double
xschem bind key 103 0 canvas view.snap_half
set b $cadsnap; keyat $cx $cy 71; set d $cadsnap; keyat $cx $cy 103
check "G doubles then g halves cadsnap (round-trip, after binding)" [expr {$d == $b*2 && $cadsnap == $b}] \
  "($b -> $d -> $cadsnap)"
xschem unbind key 71 0 canvas; xschem unbind key 103 0 canvas
# T (toggle_ignore) has no clean observable: assert it dispatches without error
check "T (toggle_ignore) dispatches without error" [expr {![catch {keyat $cx $cy 84}]}] {}

# ---- Phase 3d.2 batch 3: clean canvas-only command keys (A, L, =, $).
#      A (Shift+a) was Group-B graph-routed, so it gets a canvas row AND keeps its
#      over_graph row (behavioral round-trip asserted above). L/=/$ are canvas-only
#      (no over_graph row). A/L/$ are C-backed; '=' reuses the csv id
#      tools.execute_tcl_command (Tcl-backed -> tclcmd). ----
check "A has both canvas and over_graph rows" [expr {
  [lsearch -exact $dump {key 65 0 canvas view.toggle_show_netlist}] >= 0 &&
  [lsearch -exact $dump {key 65 0 graph graph.forward}]            >= 0 }] {}
check "batch-3 canvas-only rows present" [expr {
  [lsearch -exact $dump {key 76 0 canvas tools.insert_line}]             >= 0 &&
  [lsearch -exact $dump {key 61 0 canvas tools.execute_tcl_command}]     >= 0 &&
  [lsearch -exact $dump {key 36 0 canvas view.toggle_draw_pixmap}]       >= 0 }] {}
check "L/=/\$ are canvas-only (no graph rows)" [expr {
  [lsearch -glob $dump {key 76 * graph *}] < 0 &&
  [lsearch -glob $dump {key 61 * graph *}] < 0 &&
  [lsearch -glob $dump {key 36 * graph *}] < 0 }] {}

lassign [screen 870 100] cx cy
# key 76 (Shift+L) now starts a graphic line (tools.insert_line, asserted in the batch-3 rows
# above); edit.toggle_orthogonal_wiring ships UNBOUND (add_wire_label.md). Verify the toggle
# action itself still round-trips via a temp bind on the spare keysym 96 (mirror of the g/G
# snap pattern above); we do NOT fire key 76 here since insert_line would enter a line-draw mode.
xschem bind key 96 0 canvas edit.toggle_orthogonal_wiring
set b $orthogonal_wiring; keyat $cx $cy 96; set d $orthogonal_wiring; keyat $cx $cy 96
check "orthogonal_wiring toggles then back (round-trip, temp bind)" [expr {$d != $b && $orthogonal_wiring == $b}] \
  "($b -> $d -> $orthogonal_wiring)"
xschem unbind key 96 0 canvas
# '=' runs the Tcl-backed console command: stub the proc as a counter
set ::tclcmd_calls 0
proc tclcmd {} { incr ::tclcmd_calls }
set n $::tclcmd_calls; keyat $cx $cy 61
check "= runs tools.execute_tcl_command (tclcmd)" [expr {$::tclcmd_calls == $n + 1}] "(calls=$::tclcmd_calls)"
# '$' toggles a C-only flag (draw_pixmap, no tcl var): assert it dispatches without error
check "\$ (toggle_draw_pixmap) dispatches without error" [expr {![catch {keyat $cx $cy 36}]}] {}

# ---- Phase 3d.1b: semaphore idle_only flag. The 4 deferred sem-first chords (plain a,
#      plain b, Ctrl+f, Ctrl+s) get an idle_only over_graph -> graph.forward row; the
#      dispatch skips an idle_only chord while the editor is busy (semaphore>=2), BEFORE
#      the side-effectful current_input_ctx/waves_selected runs. Their destructive canvas
#      ops stay in C, so the GATE is proven with a non-destructive probe binding.
#      The Ctrl+s row is followed in a Waveform Viewer's window only: on a sheet the chord
#      saves over a graph too (issue 2421, test_ctrl_s_over_a_graph_saves_2421). ----
set d1b [xschem bindings dump]
check "4 sem-first chords have idle_only over_graph rows" [expr {
  [lsearch -exact $d1b {key 97 0 graph graph.forward idle}]    >= 0 &&
  [lsearch -exact $d1b {key 98 0 graph graph.forward idle}]    >= 0 &&
  [lsearch -exact $d1b {key 102 ctrl graph graph.forward idle}] >= 0 &&
  [lsearch -exact $d1b {key 115 ctrl graph graph.forward idle}] >= 0 }] {}
# a non-idle migrated chord (plain f over_graph) carries NO idle marker
check "non-idle row has no idle marker" [expr {
  [lsearch -exact $d1b {key 102 0 graph graph.forward}]      >= 0 &&
  [lsearch -exact $d1b {key 102 0 graph graph.forward idle}] <  0 }] {}

# The idle gate, proven on a safe probe: bind an UNUSED key (96 = grave) idle_only on
# canvas to the Tcl-backed counter; it must fire when idle and be skipped when busy.
check "bind accepts the optional 'idle' token" \
  [expr {![catch {xschem bind key 96 0 canvas tools.execute_tcl_command idle}]}] {}
check "the probe binding dumps with idle marker" \
  [expr {[lsearch -exact [xschem bindings dump] {key 96 0 canvas tools.execute_tcl_command idle}] >= 0}] {}
lassign [screen 870 100] cx cy
xschem set semaphore 0
set n $::tclcmd_calls; keyat $cx $cy 96
check "idle chord FIRES when editor is idle (sem=0)" [expr {$::tclcmd_calls == $n + 1}] "(calls=$::tclcmd_calls)"
xschem set semaphore 2
set n $::tclcmd_calls; keyat $cx $cy 96
check "idle chord is SKIPPED when editor is busy (sem=2)" [expr {$::tclcmd_calls == $n}] "(calls=$::tclcmd_calls)"
xschem set semaphore 0
# regression: a NON-idle migrated chord still fires while busy (gate must not over-reach).
# Bind key 96 again WITHOUT idle, raise the semaphore, and confirm it still dispatches.
xschem bind key 96 0 canvas tools.execute_tcl_command
xschem set semaphore 2
set n $::tclcmd_calls; keyat $cx $cy 96
check "non-idle chord still fires when busy (sem=2)" [expr {$::tclcmd_calls == $n + 1}] "(calls=$::tclcmd_calls)"
xschem set semaphore 0
xschem unbind key 96 0 canvas

# ---- Phase 3d.2 sem-gated batch 1: the first FULLY-migrated sem-gated command keys via
#      idle_only. n (netlist + clear, case deleted whole), U (redo, deleted whole),
#      u (undo, branch — case kept for Alt/Ctrl). All Tcl-backed reusing verified-identical
#      actions.csv ids; all idle_only canvas rows (canvas-only, no graph routing). ----
set sg [xschem bindings dump]
check "sem-gated batch-1 idle_only canvas rows present" [expr {
  [lsearch -exact $sg {key 110 0 canvas toolbar.netlist idle}]         >= 0 &&
  [lsearch -exact $sg {key 110 ctrl canvas file.clear_schematic idle}] >= 0 &&
  [lsearch -exact $sg {key 85 0 canvas edit.redo idle}]                >= 0 &&
  [lsearch -exact $sg {key 117 0 canvas edit.undo idle}]               >= 0 }] {}
check "sem-gated batch-1 keys are canvas-only (no graph rows)" [expr {
  [lsearch -glob $sg {key 110 * graph *}] < 0 &&
  [lsearch -glob $sg {key 85 * graph *}]  < 0 &&
  [lsearch -glob $sg {key 117 * graph *}] < 0 }] {}

# The idle gate on REAL migrated keys (undo/redo, reversible & observable). Do a delete
# that pushes undo, then drive u/U with the semaphore busy vs idle. (Keep this LAST — it
# mutates the fixture; restored at the end.)
lassign [screen 870 100] cx cy
set i0 [xschem get instances]
xschem select_all; xschem delete
set i1 [xschem get instances]
check "setup: select_all+delete dropped instances" [expr {$i1 == 0 && $i0 > 0}] "($i0 -> $i1)"
xschem set semaphore 2
keyat $cx $cy 117
check "u (undo) is SKIPPED when busy (sem=2)" [expr {[xschem get instances] == $i1}] "(inst=[xschem get instances])"
xschem set semaphore 0
keyat $cx $cy 117
check "u (undo) FIRES when idle (sem=0)" [expr {[xschem get instances] == $i0}] "(inst=[xschem get instances])"
keyat $cx $cy 85
check "U (redo) re-applies the delete (idle)" [expr {[xschem get instances] == $i1}] "(inst=[xschem get instances])"
keyat $cx $cy 117   ;# restore the fixture
xschem set semaphore 0
# clear-schematic (Ctrl+n) and netlist (n) are not key-pressed here: clear pops a confirm
# dialog and netlist -erc writes files — their data rows above are the assertion.

# ---- Phase 3d.2 sem-gated batch 2: hilight cluster k, K (both cases deleted whole).
#      All Tcl-backed reusing verified-identical csv ids. k/K plain+Ctrl are sem-gated
#      -> idle_only; k Alt (select_hilight_net) has no sem guard -> non-idle. ----
set hl [xschem bindings dump]
check "batch-2 hilight idle_only rows present" [expr {
  [lsearch -exact $hl {key 107 0 canvas hilight.highlight_selected_net_pins idle}]       >= 0 &&
  [lsearch -exact $hl {key 107 ctrl canvas hilight.un_highlight_selected_net_pins idle}] >= 0 &&
  [lsearch -exact $hl {key 75 0 canvas hilight.un_highlight_all_net_pins idle}]          >= 0 &&
  [lsearch -exact $hl {key 75 ctrl canvas hilight.propagate_highlight_selected_net_pins idle}] >= 0 }] {}
# Alt-k (select_hilight_net) is NON-idle (no " idle" marker). NOTE: the Mod4/Super row
# dumps with mods "0" (mods_name doesn't render Mod4 yet — cosmetic, like Alt-h), so we
# assert the Mod1/alt row only.
check "batch-2 Alt-k row present and NON-idle" [expr {
  [lsearch -exact $hl {key 107 alt canvas hilight.select_hilight_nets_pins}]      >= 0 &&
  [lsearch -glob  $hl {key 107 alt canvas hilight.select_hilight_nets_pins idle}] <  0 }] {}
check "batch-2 k/K canvas-only (no graph rows)" [expr {
  [lsearch -glob $hl {key 107 * graph *}] < 0 &&
  [lsearch -glob $hl {key 75 * graph *}]  < 0 }] {}

# Idle gate on real hilight keys via bbox_hilighted ("-100 -100 100 100" = nothing hilighted).
lassign [screen 870 100] cx cy
set none {-100 -100 100 100}
xschem unhilight_all
xschem select instance 0
xschem set semaphore 2
keyat $cx $cy 107
check "k (hilight) is SKIPPED when busy (sem=2)" [expr {[xschem get bbox_hilighted] eq $none}] "(bbox=[xschem get bbox_hilighted])"
xschem set semaphore 0
keyat $cx $cy 107
check "k (hilight) FIRES when idle (sem=0)" [expr {[xschem get bbox_hilighted] ne $none}] "(bbox=[xschem get bbox_hilighted])"
keyat $cx $cy 75
check "K (clear hilights, idle) clears" [expr {[xschem get bbox_hilighted] eq $none}] "(bbox=[xschem get bbox_hilighted])"
xschem unhilight_all
xschem set semaphore 0

# ---- Phase 3d.2 sem-gated batch 3: j hilight-list (BRANCH migration). The 3 exact-chord
#      sem-gated branches (plain/Ctrl/Alt -> print_hilight_net 1/0/4) become idle_only
#      canvas rows (Tcl `xschem print_hilight_net N`, identical). case 'j' keeps its 4th
#      branch (SET_MODMASK && Ctrl -> show 3, a non-sem family). ----
set jl [xschem bindings dump]
check "batch-3 j idle_only rows present" [expr {
  [lsearch -exact $jl {key 106 0 canvas sym.list.print_list_of_highlight_nets idle}]     >= 0 &&
  [lsearch -exact $jl {key 106 ctrl canvas sym.list.create_pins_from_highlight_nets idle}] >= 0 &&
  [lsearch -exact $jl {key 106 alt canvas sym.list.create_labels_from_highlight_nets idle}] >= 0 }] {}
check "batch-3 j canvas-only (no graph rows)" [expr {[lsearch -glob $jl {key 106 * graph *}] < 0}] {}
# print_hilight_net isn't cleanly observable (show 1/3 open a viewdata window; 0/4 run
# tmpfile procs that are no-ops here). Assert j Ctrl (create pins) dispatches without
# error; do NOT press j plain (opens a window). The idle gate is proven elsewhere.
lassign [screen 870 100] cx cy
xschem set semaphore 0
check "j Ctrl (create pins) dispatches without error" [expr {![catch {keyats $cx $cy 106 4}]}] {}

# ---- Phase 3d.3a: bindings dump renders Mod4 as "super" (was "0"); xschem bind/parse
#      accept "super"/"mod4". The EQUAL_MODMASK siblings (Alt-h/Alt-k) seed a Mod4 row. ----
set d3a [xschem bindings dump]
check "Mod4/Super EQUAL_MODMASK siblings render as super" [expr {
  [lsearch -exact $d3a {key 104 super canvas sym.create_symbol_pins_from_selected_schematic_pins}] >= 0 &&
  [lsearch -exact $d3a {key 107 super canvas hilight.select_hilight_nets_pins}] >= 0 }] {}
check "xschem bind super ... round-trips" [expr {
  ![catch {xschem bind key 122 super canvas view.zoom_full}] &&
  [lsearch -exact [xschem bindings dump] {key 122 super canvas view.zoom_full}] >= 0 &&
  [xschem unbind key 122 super canvas] == 1 }] {}

# ISSUE 1919, what the suite leaves behind. HY2 is the control of HY1: the keys
# did edit the copy and the product did write its autosave, beside the copy, so
# "none in the tree" is not the answer of a run that wrote none. An autosave
# that stood in the tree before this run is named in a note and not counted.
if {$kg_bak_before} { puts "note: $kg_bak stood there before this run (an earlier run's, or a probe's)" }
check "HY1 no autosave was left beside the example in the tree" \
  [expr {$kg_bak_before || ![file exists $kg_bak]}] {}
check "HY2 ...the autosave of this run is beside the copy, in scratch" \
  [file exists [file join $kg_dir tb_test_evaluated_param~.sch]] {}

## `OVERALL: ok` is the whole-line banner the regression driver reads
## (tests/banner_rule.tcl); `RESULT:` stays last.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
