# RED-first regression for the Cadence-style "Add Wire Label" form
# (doc/claude/specs/add_wire_label.md). Pressing `l` in a schematic opens a modeless form;
# typed names (queue) place `lab_pin.sym` net-label INSTANCES, expanding buses when
# "Split bus" is on, and a label may only be DROPPED where its pin lands on copper
# (a wire or an instance pin) -- no stray net-labels.
#
# Every assertion FAILS before the implementation (the commands, the action ids and the
# addlabel:: helpers do not exist yet) -> RED, and passes after.
#
# Pure headless. Run from the repo ROOT:
#   ./src/xschem --nogui --pipe -q --nolog --script tests/headless/test_add_wire_label.tcl
# Prints "OVERALL: ok" on success (run_regression sentinel).

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc placing {} { return [expr {([xschem get ui_state] & 16384) ? 1 : 0}] }
proc inst_lab {i}  { return [xschem getprop instance $i lab] }
proc inst_sym {i}  { return [xschem getprop instance $i cell::name] }

# ---------------------------------------------------------------------------
# A. Pure Tcl name parsing / bus expansion (headless-safe: no Tk widgets).
#    expand_names {names split_bus}
# ---------------------------------------------------------------------------
# (expecteds with bus brackets are built via [list ...] so their canonical string rep -- Tcl
#  braces elements containing [] -- matches the returned list's rep; the values are identical.)
check "scalars, split off"         [addlabel::expand_names "A B C" 0] {A B C}
check "scalars, split on"          [addlabel::expand_names "A B C" 1] {A B C}
check "mixed separators"           [addlabel::expand_names "A,B  C , D" 1] {A B C D}
check "empty"                      [addlabel::expand_names "   " 1] {}
# bus expansion only when Split bus is ON
check "range split ON"             [addlabel::expand_names "A, B\[2:0\]" 1] [list A B\[2\] B\[1\] B\[0\]]
check "range split OFF -> vector"  [addlabel::expand_names "A, B\[2:0\]" 0] [list A B\[2:0\]]
# angle brackets normalise to square, always
check "angle split ON"             [addlabel::expand_names "B<2:0>" 1] [list B\[2\] B\[1\] B\[0\]]
check "angle split OFF -> vector"  [addlabel::expand_names "B<2:0>" 0] [list B\[2:0\]]
check "single angle bit"           [addlabel::expand_names "B<3>" 1] [list B\[3\]]
# range direction follows the written order
check "ascending range"            [addlabel::expand_names "B\[0:2\]" 1] [list B\[0\] B\[1\] B\[2\]]
check "wide range"                 [addlabel::expand_names "D\[3:0\]" 1] [list D\[3\] D\[2\] D\[1\] D\[0\]]
# a single bit is not a range
check "single bit passthrough"     [addlabel::expand_names "A\[2\]" 1] [list A\[2\]]
# leading-zero indices must parse as DECIMAL, not Tcl octal (review #1: 08/09 threw, 010 corrupted)
check "octal-guard 08:0 -> 9 bits"  [llength [addlabel::expand_names "A\[08:0\]" 1]] 9
check "octal-guard 08 first bit"    [lindex  [addlabel::expand_names "A\[08:0\]" 1] 0] {A[8]}
check "octal-guard 010:0 -> 11"     [addlabel::expand_names "A\[010:0\]" 1] \
      [list A\[10\] A\[9\] A\[8\] A\[7\] A\[6\] A\[5\] A\[4\] A\[3\] A\[2\] A\[1\] A\[0\]]
check "octal-guard DATA 08:00"      [addlabel::expand_names "DATA\[08:00\]" 1] \
      [list DATA\[8\] DATA\[7\] DATA\[6\] DATA\[5\] DATA\[4\] DATA\[3\] DATA\[2\] DATA\[1\] DATA\[0\]]
# pathological width is NOT expanded (review #7: no multi-million-element freeze per keystroke)
check "wide range capped -> vector" [addlabel::expand_names "A\[20000000:0\]" 1] [list A\[20000000:0\]]
check "just-over-cap -> vector"     [addlabel::expand_names "A\[5000:0\]" 1] [list A\[5000:0\]]
check "under-cap expands (4096)"    [llength [addlabel::expand_names "A\[4095:0\]" 1]] 4096

# "Split bus" checkbox defaults OFF (unchecked) -- user request 2026-07-12. The form-layer name
# consumption ("A B[2:0]" -> "B[2:0]" after dropping A) and canvas-Esc-dismisses-in-any-state
# tweaks need Tk (winfo/entry) so they are covered by scratchpad/verify_label_tweaks.tcl, not here.
check "split_bus default OFF"       $addlabel::split_bus 0

# Placement-time name validity (entry stays permissive; enforced when a name is armed to place).
check "name_ok plain"               [addlabel::name_ok A]            1
check "name_ok hier-ish base"       [addlabel::name_ok a/b.c]        1
check "name_ok vector \[\]"         [addlabel::name_ok "B\[2:0\]"]   1
check "name_ok vector <>"           [addlabel::name_ok "B<2:0>"]     1
check "name_ok single bit"          [addlabel::name_ok "B\[3\]"]     1
check "name_bad curly brace"        [addlabel::name_ok "B{2:0\]"]    0
check "name_bad semicolon"          [addlabel::name_ok "C\[2;0\]"]   0
check "name_bad unclosed"           [addlabel::name_ok "B\[2:0"]     0
check "name_bad stray close"        [addlabel::name_ok "B\]"]        0
check "name_bad nameless range"     [addlabel::name_ok "\[2:0\]"]    0
check "name_bad empty"              [addlabel::name_ok ""]           0

# ---------------------------------------------------------------------------
# B. Placement predicate: point_on_wire_or_pin -> `xschem net_at x y`.
#    A wire 0,0-100,0 and a lab_pin instance-pin at 200,0.
# ---------------------------------------------------------------------------
xschem clear force
xschem wire 0 0 100 0
xschem instance [find_file_first lab_pin.sym] 200 0 0 0 {name=l1 lab=Z}
xschem unselect_all
check "net_at on wire"             [xschem net_at 50 0]   1
check "net_at wire endpoint"       [xschem net_at 100 0]  1
check "net_at on instance pin"     [xschem net_at 200 0]  1
check "net_at off copper"          [xschem net_at 50 50]  0

# the SELECTED preview must not satisfy the constraint against itself
xschem clear force
set ::label_new_name P
xschem add_wire_label -place
xschem move_objects step 300 300
check "preview armed"              [placing] 1
check "net_at skips selected preview" [xschem net_at 300 300] 0
xschem abort_operation
check "abort clears preview"       [placing] 0

# ---------------------------------------------------------------------------
# C. Constrained drop: commit ON copper, refuse OFF copper.
# ---------------------------------------------------------------------------
xschem clear force
xschem wire 0 0 100 0
xschem unselect_all
set ::label_new_name FOO
xschem add_wire_label -place
check "arm places one preview inst" [xschem get instances] 1
set r [xschem add_wire_label -drop 50 0]
check "drop on wire -> committed (ret 1)" $r 1
check "drop on wire -> not placing"       [placing] 0
check "committed label is lab_pin"        [string match {*lab_pin.sym} [inst_sym 0]] 1
check "committed label lab=FOO"           [inst_lab 0] FOO
check "one instance after commit"         [xschem get instances] 1

set ::label_new_name BAR
xschem add_wire_label -place
check "second preview armed"        [placing] 1
set r [xschem add_wire_label -drop 40 40]
check "drop off copper -> refused (ret 0)" $r 0
check "refused drop stays armed"          [placing] 1
check "refused drop commits nothing"      [xschem get instances] 2 ;# FOO + live preview
xschem abort_operation
check "abort drops the preview"           [xschem get instances] 1

# ---------------------------------------------------------------------------
# D. Bindings: edit.add_wire_label real+default-bound to 'l';
#    tools.insert_line default-bound to Shift+L (key 'L').
# ---------------------------------------------------------------------------
set dump [xschem bindings dump]
check "add_wire_label default-bound" \
  [expr {[lsearch -exact $dump {key 108 0 canvas edit.add_wire_label idle}] >= 0}] 1
check "bind edit.add_wire_label ok"  [catch {xschem bind key 108 0 canvas edit.add_wire_label}] 0
check "insert_line on Shift+L" \
  [expr {[lsearch -glob $dump {key 76 0 canvas tools.insert_line*}] >= 0}] 1

# ---------------------------------------------------------------------------
# E. wirelabel_preview invariant (review #5): arming a PIN preview over a live LABEL preview must
#    NOT leak the drop-on-copper gate onto the pin. Observe via -drop: if the flag were leaked,
#    add_wire_label -drop ON copper would COMMIT the pin through the label path (ret 1, placing 0);
#    with the flag correctly cleared by add_sch_pin -place, the gate declines (ret 0, still placing).
# ---------------------------------------------------------------------------
xschem clear force
xschem wire 0 0 100 0
xschem unselect_all
set ::label_new_name LBL
xschem add_wire_label -place            ;# label preview armed (wirelabel_preview=1)
set ::pin_new_name PP; set ::pin_new_dir in
xschem add_sch_pin -place               ;# re-arm as a PIN -> must clear wirelabel_preview
set r [xschem add_wire_label -drop 50 0]
check "pin arm clears label gate (ret 0)"  $r 0
check "pin preview still armed"            [placing] 1
xschem abort_operation

# clear_drawing() also clears the flag (review #4): a torn-down label preview must not hijack
# the next document. Arm a label, tear the document down, rebuild, arm a pin, drop on copper.
xschem clear force
set ::label_new_name GONE
xschem add_wire_label -place            ;# armed, wirelabel_preview=1
xschem clear force                      ;# clear_drawing() must zero wirelabel_preview
xschem wire 0 0 100 0
xschem unselect_all
set ::pin_new_name QQ; set ::pin_new_dir in
xschem add_sch_pin -place
set r [xschem add_wire_label -drop 50 0]
check "clear_drawing clears label gate"    $r 0
xschem abort_operation

# ---------------------------------------------------------------------------
# G. Issue 0240: `l` pressed while a WIRE DRAW is still live (two modal gestures armed at once).
#    Two independent fixes, two disjoint red sets:
#      G1/G3 -- arming the label ABORTS the live wire/line draw (scheduler add_wire_label gate);
#      G2    -- abort_operation() tears down a co-armed placement preview instead of returning
#               early with `ui_state = 0` (which orphaned sympin_preview/wirelabel_preview and
#               left the preview instance committed -> the unrecoverable state of the report).
#    `getq` tolerates a missing getter so a pre-fix binary reports FAIL, not a script abort.
# ---------------------------------------------------------------------------
proc getq {k} { if {[catch {xschem get $k} r]} { return ? } ; return $r }
proc startwire {} { return [expr {([xschem get ui_state] & 1) ? 1 : 0}] }
set saved_infix $::infix_interface
set ::infix_interface 1   ;# `xschem wire gui` then arms a real STARTWIRE draw, headless

# G1 -- arming a net label while a wire draw is live: the wire gesture is abandoned (nothing
#       committed), the label preview arms cleanly, and it can still be dropped on copper.
xschem clear force
xschem wire 0 0 100 0
xschem unselect_all
xschem wire gui
check "0240 wire draw armed"               [startwire] 1
check "0240 wire draw owns last_command"   [getq last_command] 1
set ::label_new_name FOO
xschem add_wire_label -place
check "0240 arm label clears STARTWIRE"    [startwire] 0
check "0240 arm label clears last_command" [getq last_command] 0
check "0240 label preview armed"           [placing] 1
check "0240 aborted wire committed none"   [xschem get wires] 1
check "0240 drop on copper after clash"    [xschem add_wire_label -drop 50 0] 1
check "0240 drop clears placing"           [placing] 0
check "0240 drop leaves preview clean"     [getq sympin_preview] 0
check "0240 one label committed"           [xschem get instances] 1

# G2 -- ESC with BOTH armed. abort_operation() must tear the placement down instead of returning
#       early with `ui_state = 0`. Pre-fix: ui_state=0 with sympin_preview=1 and the lab_pin left
#       in the drawing forever.
#       CONSTRUCTOR NOTE (issue 0243): this used to be built with `add_wire_label -place` then
#       `xschem wire gui`. Both halves of that are now gated -- F1 makes the label arm abandon the
#       wire, F2 makes the wire arm abandon the label -- so the co-armed state is no longer
#       reachable from either verb, which is the whole point of 0243. It IS still reachable
#       through the forward doors 0243 F1 left ungated (issue 0247), of which `net_label 0`
#       (Alt+Shift+L, place a lab_wire label) is one: it arms a cursor placement
#       (START_SYMPIN|STARTMOVE) with a real preview INSTANCE on top of a live wire draw, without
#       leaving wire mode. Rebuilt on that, so this section keeps testing abort_operation()'s
#       co-armed teardown -- its only coverage -- for as long as any such door exists. Do not use
#       `add_graph` here: its preview is a rect, not an instance, which would make the
#       "deletes preview instance" check below vacuous (0==0 before and after).
#       `net_label` sets no sympin_preview, so that flag's teardown is asserted where it is real:
#       section E of tests/headless/test_placement_wire_gate.tcl, on the F2 path.
#       CONSTRUCTOR NOTE #2 (phases 1-2 of plan_modal_gesture_exclusion.md, 2026-08-08): `net_label`
#       was the LAST open forward door and it is now gated too, so no verb builds the co-armed
#       state any more. Rather than rebuild this constructor a fourth time on a door that will also
#       close, it now uses the test-only seam `xschem test_gate_bypass` (scheduler.c) -- bracketed
#       tightly around the ARM only, so the ESC under test still runs with every gate live. The
#       seam itself is pinned by section H of test_placement_wire_gate.tcl (default off, and
#       flipping it really does disable a gate).
xschem clear force
xschem wire 0 0 100 0
xschem unselect_all
xschem wire gui
xschem test_gate_bypass 1 ; xschem net_label 0 ; xschem test_gate_bypass 0
check "0240 both gestures armed"           [expr {[startwire] && [placing]}] 1
check "0240 preview instance is live"      [xschem get instances] 1
xschem abort_operation
check "0240 ESC clears START_SYMPIN"       [placing] 0
check "0240 ESC deletes preview instance"  [xschem get instances] 0
check "0240 ESC clears STARTWIRE"          [startwire] 0
check "0240 ESC leaves nothing selected"   [xschem get lastsel] 0
check "0240 ESC keeps wire command mode"   [getq last_command] 1
xschem abort_operation
check "0240 second ESC leaves wire mode"   [getq last_command] 0

# G3 -- the plain wire draw is untouched: two-stage ESC (commit a797bc59) still ends the
#       segment first and the wire COMMAND mode only on the second press.
xschem clear force
xschem wire gui
check "0240 plain wire armed"              [startwire] 1
xschem abort_operation
check "0240 plain wire: ESC ends segment"  [startwire] 0
check "0240 plain wire: mode survives"     [getq last_command] 1
xschem abort_operation
check "0240 plain wire: 2nd ESC exits"     [getq last_command] 0
check "0240 plain wire: nothing committed" [xschem get wires] 0

# G4 -- the RESTING wire command mode: the segment is finished (`ui_state` has no STARTWIRE) but
#       `last_command` still owns the next click. This is what a user sees after ending a segment
#       with a double-click -- the diamond snap cursor is still up. With `persistent_command 1`
#       (cadence_style_rc:60) callback.c:7828 seizes the next press and calls start_wire() BEFORE
#       any placement can be offered the click, so a label armed in this state can never be
#       dropped: the click starts a new wire and the preview keeps riding the cursor.
#       Reached here by the two-stage ESC, which is exactly the same resting state (G3 pins it).
xschem clear force
xschem wire 0 0 100 0
xschem unselect_all
xschem wire gui
xschem abort_operation                     ;# segment over, wire COMMAND mode still armed
check "0240 resting: no STARTWIRE"          [startwire] 0
check "0240 resting: wire mode still armed" [getq last_command] 1
set ::label_new_name RST
xschem add_wire_label -place
check "0240 resting: arm label leaves mode" [getq last_command] 0
check "0240 resting: preview armed"         [placing] 1
check "0240 resting: drop commits"          [xschem add_wire_label -drop 50 0] 1
check "0240 resting: no wire committed"     [xschem get wires] 1

set ::infix_interface $saved_infix

# ---------------------------------------------------------------------------
# H. Issue 0241 -- a cancelled placement deletes THE PREVIEW, not "whatever is selected".
#
#    abort_placement_preview() (callback.c) removes the preview with delete(), which is
#    SELECTION-scoped. The "selection == preview" invariant holds only at the ARM; anything that
#    grows the selection afterwards -- Ctrl+A, select_dangling_nets, Edit>Select all -- turns the
#    cancel into a whole-document delete, and set_modify(save) then reports the empty schematic
#    UNMODIFIED, so it closes without a prompt. Measured before the fix: 1 wire + 1 instance ->
#    wires=0 inst=0 modified=0.
#
#    THREE cancel doors are covered, not one:
#      H1/H2  ESC / form-close       -> abort_placement_preview()
#      H3     the modeless form's own KEYSTROKE (a re-arm drops the previous preview with
#             delete(0) at scheduler.c) -- this door needs no ESC at all and was not in the
#             issue's original repro
#      H4     a wire/line verb on a live preview -> leave_placement_for(), whose 0241 decline
#             guard this fix removes (its replacement is section E7 of
#             tests/headless/test_placement_wire_gate.tcl)
#
#    NOT HOLLOW (WIRING.md §10): the fixture deliberately holds one object of EVERY type the
#    previews use -- 2 wires, 1 instance, 1 text, 1 line -- so "instances == 1" after cancelling
#    an INSTANCE preview, and "texts == 1" after cancelling the rect+text Add-Pin preview, can
#    only pass if the survivors really survived. rects/lines/polygons/arcs have no `xschem get`
#    counter, so survival of the line is proved by counting saved record lines (TRAP 3).
# ---------------------------------------------------------------------------
source [file join [file dirname [info script]] scratch.tcl]
set d0241 [test_scratch i0241]
set f0241 [file join $d0241 doc.sch]

# every object type a placement preview can be made of, plus survivors of the same type
proc doc0241 {} {
  xschem clear force
  xschem wire 0 0 100 0
  xschem wire 200 0 300 0
  xschem instance devices/lab_pin.sym 300 0 0 0 {name=p1 lab=AAA}
  xschem text 400 400 0 0 {SURVIVOR} {} 0.4 0
  xschem line 0 200 100 200
  xschem unselect_all
  xschem saveas $::f0241
  xschem load $::f0241          ;# modified == 0, like a freshly opened drawing
}
# object-record lines of the CURRENT drawing (N wire, C instance, T text, L line, B rect,
# P poly, A arc) -- the only way to prove rect/line/poly/arc survival headlessly. Destructive to
# `modified` (it saves), so always call it AFTER reading the modify flag.
proc rec0241 {} {
  set f [file join $::d0241 snap.sch]
  xschem saveas $f
  set fh [open $f r]; set data [read $fh]; close $fh
  set n 0
  foreach ln [split $data \n] { if {[regexp {^[NCTLBPA] } $ln]} { incr n } }
  return $n
}
proc labcount0241 {lab} {
  set n 0
  for {set i 0} {$i < [xschem get instances]} {incr i} {
    if {[inst_lab $i] eq $lab} { incr n }
  }
  return $n
}
proc placing_any0241 {} { return [expr {([xschem get ui_state] & 25600) ? 1 : 0}] }

doc0241
set REC0241 [rec0241]                       ;# 2 wires + 1 inst + 1 text + 1 line = 5 records
xschem load $f0241
check "0241 fixture: 2 wires"            [xschem get wires] 2
check "0241 fixture: 1 instance"         [xschem get instances] 1
check "0241 fixture: 1 text"             [xschem get texts] 1
check "0241 fixture: 5 object records"   $REC0241 5

# H1 -- every placement arm, cancelled by ESC after Ctrl+A, leaves the drawing untouched.
#       `armv` is the verb, `pv` the extra objects its preview adds (instances/texts) so the
#       "preview really was live" pre-check cannot be satisfied by an arm that did nothing.
set ::label_new_name L0241
set ::pin_new_name   P0241
set ::pin_new_dir    inout
foreach {tag armv} {
  wirelabel {xschem add_wire_label -place}
  schpin    {xschem add_sch_pin -place}
  sympin    {xschem add_symbol_pin -place}
  placesym  {xschem place_symbol devices/lab_pin.sym}
  netlabel  {xschem net_label 0}
} {
  doc0241
  set m0 [xschem get modified]
  eval $armv
  check "0241 H1 $tag: preview armed"        [placing_any0241] 1
  xschem select_all
  check "0241 H1 $tag: selection grown"      [expr {[xschem get lastsel] > 1}] 1
  xschem abort_operation
  check "0241 H1 $tag: wires survive"        [xschem get wires] 2
  check "0241 H1 $tag: instance survives"    [xschem get instances] 1
  check "0241 H1 $tag: text survives"        [xschem get texts] 1
  check "0241 H1 $tag: preview gone"         [labcount0241 L0241] 0
  check "0241 H1 $tag: not placing"          [placing_any0241] 0
  check "0241 H1 $tag: sympin_preview clear" [xschem get sympin_preview] 0
  # DELIBERATE, not a side effect of the narrowing: the cancel DESELECTS the user's other
  # objects but does not delete them. Narrowing made "ESC keeps my selection" newly possible;
  # it was NOT taken, because section G2 (`0240 ESC leaves nothing selected`) already ratified
  # lastsel 0 on this path and changing it is a separate, user-facing decision. See issue 0241.
  check "0241 H1 $tag: nothing left selected" [xschem get lastsel] 0
  check "0241 H1 $tag: modify flag kept"     [xschem get modified] $m0
  check "0241 H1 $tag: all records survive"  [rec0241] $REC0241
}

# H2 -- the grower is not Ctrl+A: select_dangling_nets reproduces it identically (the issue is
#       "the selection grew", not "select_all ran"), so the fix must not be a select_all veto.
doc0241
set m0 [xschem get modified]
xschem add_wire_label -place
xschem select_dangling_nets
check "0241 H2 dangling: selection grown"  [expr {[xschem get lastsel] > 1}] 1
xschem abort_operation
check "0241 H2 dangling: wires survive"    [xschem get wires] 2
check "0241 H2 dangling: instance survives" [xschem get instances] 1
check "0241 H2 dangling: text survives"    [xschem get texts] 1
check "0241 H2 dangling: preview gone"     [labcount0241 L0241] 0
check "0241 H2 dangling: modify flag kept" [xschem get modified] $m0
check "0241 H2 dangling: records survive"  [rec0241] $REC0241

# H3 -- the door with NO cancel key in it. The Add-Label / Add-Pin forms are modeless and re-issue
#       `-place` on every keystroke; the re-arm drops the previous preview with delete(0)
#       (scheduler.c). Pre-fix that delete took the grown selection too, so merely TYPING in the
#       form after a Ctrl+A wiped the drawing -- measured wires=0 inst=1 (only the new preview).
doc0241
set m0 [xschem get modified]
xschem add_wire_label -place
xschem select_all
set ::label_new_name L0241B
xschem add_wire_label -place                ;# the next keystroke
check "0241 H3 rearm: wires survive"       [xschem get wires] 2
check "0241 H3 rearm: fixture inst kept"   [expr {[labcount0241 AAA] == 1}] 1
check "0241 H3 rearm: text survives"       [xschem get texts] 1
check "0241 H3 rearm: old preview gone"    [labcount0241 L0241] 0
check "0241 H3 rearm: new preview live"    [labcount0241 L0241B] 1
check "0241 H3 rearm: still placing"       [placing_any0241] 1
xschem abort_operation
check "0241 H3 rearm: ESC clears it"       [labcount0241 L0241B] 0
check "0241 H3 rearm: modify flag kept"    [xschem get modified] $m0
check "0241 H3 rearm: records survive"     [rec0241] $REC0241
set ::label_new_name L0241

# H4 -- the wire verb on a live preview + a multiple selection. Before the fix
#       leave_placement_for() DECLINED here (it refused to hand delete() to `w`); with the delete
#       narrowed it must proceed: preview torn down, draw armed, and the other selected objects
#       still there. Full coverage of the three wire/line arms is E7 of test_placement_wire_gate.
set saved_infix $::infix_interface
set ::infix_interface 1
doc0241
xschem add_wire_label -place
xschem select_all
xschem wire gui
check "0241 H4 wire verb: proceeded"       [placing_any0241] 0
check "0241 H4 wire verb: draw armed"      [expr {([xschem get ui_state] & 1) ? 1 : 0}] 1
check "0241 H4 wire verb: wires survive"   [xschem get wires] 2
check "0241 H4 wire verb: instance kept"   [expr {[labcount0241 AAA] == 1}] 1
check "0241 H4 wire verb: text survives"   [xschem get texts] 1
check "0241 H4 wire verb: preview gone"    [labcount0241 L0241] 0
xschem abort_operation ; xschem abort_operation
set ::infix_interface $saved_infix

# H5 CONTROL -- with NOTHING but the preview selected the cancel behaves exactly as it always did.
#       This is the check that would go red if the narrowing over-corrected into a no-op delete.
doc0241
xschem add_wire_label -place
check "0241 H5 control: one selected"      [xschem get lastsel] 1
xschem abort_operation
check "0241 H5 control: preview removed"   [labcount0241 L0241] 0
check "0241 H5 control: nothing else lost" [expr {[xschem get wires]==2 && [xschem get instances]==1 && [xschem get texts]==1}] 1

# H6 CONTROL -- a plain move (STARTMOVE with no placement bit) has no teardown at all: ESC after a
#       Ctrl+A must not delete anything. Bounds the scope of the narrowing.
doc0241
xschem select_all
xschem move_objects
xschem select_all
xschem abort_operation
check "0241 H6 control: plain move intact" [expr {[xschem get wires]==2 && [xschem get instances]==1 && [xschem get texts]==1}] 1

# H7 -- PARTIAL selections must survive, because delete() would never have taken them.
#       rebuild_selected_array() admits any non-zero `sel`, but delete() removes only
#       `sel == SELECTED` exactly; a stretch box-select marks a wire SELECTED1/SELECTED2 (one
#       ENDPOINT grabbed) and delete() is a provable no-op on it. select_placement_preview()
#       re-selects with SELECTED, so an unfiltered stamp would PROMOTE those wires and make the
#       "narrowing" delete objects the UNNARROWED code left standing -- silently, since
#       set_modify(save) restores the clean flag. Measured before the filter: 3 stretch-selected
#       wires + `net_label 0` + `w` -> 0 wires. Found by the adversarial review of the 0241 fix.
#       The arm these rows were written on was `net_label 0` with lab_wire.sym made
#       unresolvable: place_symbol() then bailed BEFORE its own unselect_all() while
#       place_net_label() armed anyway -- the same "arm keeps the user's pre-existing selection"
#       state the `t` / context-menu-6 / screen-grab arms are in by design and that no headless
#       path can reach.
#       ISSUE 2384 TOOK THAT ARM AWAY, AND IT WAS A FAULT: a label whose symbol is found
#       nowhere now does nothing and says why (place_net_label(), src/actions.c), where it used
#       to take whatever was selected into the hand, so that Escape deleted a selected block.
#       The rows below hold what the same road gives now: nothing is armed, the partial
#       selection is as it was, and the three wires stand through `w` and through Escape. The
#       filter of select_placement_preview() itself is no longer driven by a row here: no
#       command a script can give keeps a pre-existing selection under a placement any more.
rename find_file_first find_file_first_orig0241
proc find_file_first {f {paths {}} {maxdepth -1}} { return "" }
set saved_stretch [xschem get enable_stretch]
xschem set enable_stretch 1
xschem clear force
xschem wire 0 0 100 0 ; xschem wire 0 100 100 100 ; xschem wire 0 200 100 200
xschem unselect_all
xschem select_inside -10 -10 10 210          ;# grabs ONE endpoint of each -> 3 PARTIAL wires
check "0241 H7 partial: three grabbed"     [xschem get lastsel] 3
# CONTROL, and the whole premise of this section: an ordinary delete() on this selection is a
# NO-OP, because delete() tests `sel == SELECTED` and these are SELECTED1/SELECTED2. If this ever
# goes red the section is testing nothing -- the wires would be deletable and their survival
# after the cancel would prove no scoping at all.
xschem delete
check "0241 H7 control: plain delete no-op" [xschem get wires] 3
xschem unselect_all
xschem select_inside -10 -10 10 210
xschem net_label 0                           ;# issue 2384: the label's symbol is found nowhere
check "0241 H7 partial: nothing is armed (issue 2384)" [placing_any0241] 0
check "0241 H7 partial: the three are still grabbed (issue 2384)" [xschem get lastsel] 3
xschem wire gui
check "0241 H7 partial: wires survive"     [xschem get wires] 3
xschem abort_operation ; xschem abort_operation
# and on the ESC door too
xschem clear force
xschem wire 0 0 100 0 ; xschem wire 0 100 100 100 ; xschem wire 0 200 100 200
xschem unselect_all
xschem select_inside -10 -10 10 210
xschem net_label 0
xschem abort_operation
check "0241 H7 partial: ESC keeps them"    [xschem get wires] 3
rename find_file_first {}
rename find_file_first_orig0241 find_file_first
xschem set enable_stretch $saved_stretch

xschem clear force
catch {file delete -force $f0241}

# ---------------------------------------------------------------------------
# F. Symbol-view guard (review #6): in a .sym view add_wire_label -place is a no-op -- it must NOT
#    push an undo baseline or wipe the selection (place_symbol refuses instances there anyway).
# ---------------------------------------------------------------------------
source [file join [file dirname [info script]] scratch.tcl]
set symf [file join [test_scratch awl_sym] awl.sym]
set fh [open $symf w]
puts $fh "v {xschem version=3.4.8RC file_version=1.3}"
puts $fh "G {}"; puts $fh "K {type=subcircuit}"; puts $fh "V {}"; puts $fh "S {}"; puts $fh "E {}"
puts $fh "L 4 -10 -10 10 -10 {}"
close $fh
xschem load $symf
check "loaded a symbol view" [string match {*.sym} [xschem get current_name]] 1
xschem select_all
set nsel [xschem get lastsel]
check "symbol view: something selected" [expr {$nsel > 0}] 1
xschem add_wire_label -place
check "symbol view: add_wire_label no-op (selection kept)" [xschem get lastsel] $nsel
check "symbol view: not placing"                          [placing] 0
catch {file delete -force $symf}

# ---------------------------------------------------------------------------
# L. Issue 0245 -- canvas Escape must reach the C Escape terminal even while this form owns
#    the `.drw <Key-Escape>` slot. addlabel::grab_esc points that slot at addlabel::escape,
#    which is `set armed 0; abort_if_placing; destroy` -- and abort_if_placing only fires
#    when START_SYMPIN is set. With the form IDLE the whole Escape is a `destroy` plus a
#    variable write, so the sixteen lines of callback.c's `case XK_Escape:` never run.
#    Measured under xvfb: `xschem wire` (ui=65536 ui2=1), canvas Escape with an idle
#    .addlabel open -> ui/ui2/last_command BYTE-IDENTICAL and the form gone; the NEXT canvas
#    click took ui to 65537 and last_command to 1 -- an unrequested wire draw begun by the
#    click the user made to dismiss a dialog. Only a SECOND Escape aborted it.
#    The fix routes the CANVAS Escape (and only the canvas one) through a new
#    addlabel::canvas_escape that ends at `xschem escape`, the named C terminal.
#    Headless-safe: with no Tk the inner `catch {destroy .addlabel}` is a no-op, so these
#    rows test the FORWARD, not the widget.
# ---------------------------------------------------------------------------
xschem clear force ; xschem abort_operation ; xschem abort_operation
xschem wire
check "L0 precondition: menu wire armed"   [xschem get ui_state] 65536
catch {addlabel::canvas_escape}
check "L1 canvas Escape aborts the arm"    [xschem get ui_state] 0
check "L2 canvas Escape clears ui_state2"  [xschem get ui_state2] 0
xschem abort_operation

# L3 CONTRAST -- the Close BUTTON (-command addlabel::escape) is a mouse click, not the
#    Escape key, and must gain nothing here: clicking Close must not stop a running
#    simulation or abort an unrelated armed gesture. GREEN before the fix and after.
#    NOTE the form-focused <Key-Escape> is NOT in this contrast any more -- it fires
#    addlabel::canvas_escape and DOES reach the terminal. It had to: Tk routes keys to
#    `[focus]`, open() focuses the form, so that binding is the one a user's Escape hits
#    until they click the canvas. See test_create_instance.tcl CI15a.
xschem clear force ; xschem abort_operation ; xschem abort_operation
xschem wire
catch {addlabel::escape}
check "L3 contrast: Close button leaves the arm" [xschem get ui_state] 65536
xschem abort_operation ; xschem abort_operation

# ---------------------------------------------------------------------------
# W. Issue 0246 -- the drop witness must be split PER OWNER, and `::sympin_place` must go.
#
#    `::sympin_place` is a bare Tcl global with two writers (addpin::arm, addlabel::arm), two
#    readers (both after_drop) and ZERO clear sites. Both writes are unconditional and sit AFTER
#    the `-place`, so an arm that armed NOTHING (in a .sym view scheduler.c short-circuits
#    add_wire_label) still claims ownership; nothing ever clears it, so it outlives the form that
#    wrote it -- and both READS sit ABOVE the 0122-E1 witness compare, so a stale latch SUPPRESSES
#    the "placement paused" recovery E1 exists to deliver.
#
#    Measured, INJECTION-FREE (there is no `set ::sympin_place` anywhere below): the label form
#    arms -> the pin form arms on top (the C tears the label preview down) -> the label form's
#    redundant-rearm shortcut returns BEFORE the latch write, because addlabel::placing is
#    owner-blind and the PIN's preview satisfies it (issue 0401) -> the pin form closes without
#    clearing the latch -> one stray canvas left-release leaves the label form armed=1, queue
#    {A B} and a SILENT status line: a zombie. With the latch merely unset the same release
#    disarms and posts the E1 pause line.
#
#    THE FIX: delete the latch outright and split the existing `sympin_drops` witness by owner in
#    C (`sympin_drops_pin` / `sympin_drops_label`, discriminated by wirelabel_preview at the one
#    commit funnel), so each form compares a counter only its OWN commits can move. The total and
#    its getter are untouched, and total == pin + label. The pin-COMMIT direction has no headless
#    seam (`move_objects end` never reaches end_move_copy_logged), so it is covered adversarially
#    by the sabotage variants and by section Q of test_sch_add_pin.tcl, not by a row here.
#
#    KNOWN GAP, honestly (issue 0246 closure, "still open" #1): because no pin commit is possible
#    headlessly, sympin_drops is identically equal to sympin_drops_label in this suite -- so a
#    regression that hands the LABEL form the shared total again (`proc addlabel::drops {} {xschem
#    get sympin_drops}`) leaves W3-W6 GREEN, while under a real display a pin drop then drains the
#    label queue. The label half of the split rests on the sabotage protocol until someone adds an
#    X-driven row (dummy .addpin/.addlabel toplevels + real `xschem callback .drw 4/5` events).
#
#    Headless harness: with no Tk `info commands winfo` is empty, so a stub lets arm()/after_drop()
#    run (they only ever ask `winfo exists`), and the status procs are captured by rename. Both are
#    undone at the end of the section. Under a real Tk the stub would be a lie (the real .addlabel
#    does not exist), so the section self-skips there.
# ---------------------------------------------------------------------------
proc gi {k} { set v {} ; catch {xschem get $k} v ; if {[string is integer -strict $v]} { return $v } ; return -1 }

# W1/W2 -- the per-owner witnesses are exposed at all. Today `xschem get sympin_drops_pin` is an
# unknown key that fails SOFT (rc 0, empty result -- issue 0392), so gi reports -1.
check "0246 W1 pin drop witness is an integer"   [string is integer -strict [getq sympin_drops_pin]] 1
check "0246 W2 label drop witness is an integer" [string is integer -strict [getq sympin_drops_label]] 1

if {[info commands winfo] ne {}} {
  puts "SKIP: 0246 W3-W11 need a headless run (no Tk) -- form stubs would be wrong here"
} else {
  proc winfo {op args} { return 1 }
  rename addlabel::status       addlabel::status_real0246
  rename addlabel::status_error addlabel::status_error_real0246
  rename addpin::status         addpin::status_real0246
  proc addlabel::status       {msg} { set ::st0246 $msg }
  proc addlabel::status_error {msg} { set ::st0246 "ERR $msg" }
  proc addpin::status         {msg} { set ::pst0246 $msg }
  set ::st0246 {} ; set ::pst0246 {}

  # W3 -- the label form must baseline ITS OWN witness at the arm, not the shared total.
  xschem clear force
  xschem wire 0 0 200 0
  xschem unselect_all
  addlabel::on_destroy ; addpin::on_destroy      ;# both forms in their freshly-opened state
  set addlabel::name A
  addlabel::start_pass
  check "0246 W3 label arm baselines the LABEL witness" $addlabel::drop_snap [gi sympin_drops_label]

  # W4/W5/W6 -- a committed LABEL drop moves the label part, only the label part, and the parts
  # still add up to the total the 0122 harness reads.
  set l0 [gi sympin_drops_label] ; set p0 [gi sympin_drops_pin] ; set t0 [gi sympin_drops]
  check "0246 W4 precondition: drop on copper commits" [xschem add_wire_label -drop 40 0] 1
  set l1 [gi sympin_drops_label] ; set p1 [gi sympin_drops_pin] ; set t1 [gi sympin_drops]
  check "0246 W4 label drop bumps the label witness" $l1 [expr {$l0 + 1}]
  check "0246 W5 label drop bumps ONLY the label side" [list $p1 $l1] [list $p0 [expr {$l0 + 1}]]
  check "0246 W6 the parts add up to the whole" \
        [list [expr {$t1 - $t0}] [expr {($p1 - $p0) + ($l1 - $l0)}]] {1 1}

  # W7 GUARD (green before and after) -- a REFUSED drop is not a commit: the bump stays inside the
  # 0122-F1 gate and inside the single commit funnel, so neither part moves.
  set p2 [gi sympin_drops_pin] ; set l2 [gi sympin_drops_label]
  set addlabel::name OFFCOPPER
  addlabel::start_pass
  check "0246 W7 GUARD off-copper drop refused, neither witness moves" \
        [list [xschem add_wire_label -drop 40 500] [gi sympin_drops_pin] [gi sympin_drops_label]] \
        [list 0 $p2 $l2]
  xschem abort_operation

  # W8 -- the write-only owner latch is gone. Unset FIRST so this can only pass by the arms
  # declining to write it (not by it happening to be absent).
  xschem clear force
  xschem wire 0 0 200 0
  xschem unselect_all
  unset -nocomplain ::sympin_place
  addlabel::on_destroy ; addpin::on_destroy
  set addpin::name IN ; set addpin::dir inout
  addpin::start_pass
  set addlabel::name "Z1 Z2"
  addlabel::start_pass
  check "0246 W8 precondition: both forms armed" [list $addpin::armed $addlabel::armed] {1 1}
  check "0246 W8 owner latch no longer exists"   [info exists ::sympin_place] 0

  # W9/W10/W11 -- the stale-owner zombie, built with no state injection at all (see the note
  # above). The stray release must disarm the form and SAY SO; it must not consume a queued name.
  xschem clear force
  xschem wire 0 0 200 0
  xschem unselect_all
  unset -nocomplain ::sympin_place
  addlabel::on_destroy ; addpin::on_destroy
  set addlabel::name "A B"
  addlabel::start_pass                     ;# label preview armed
  set addpin::name IN ; set addpin::dir inout
  addpin::start_pass                       ;# pin arms ON TOP -- the C tears the label preview down
  addlabel::start_pass                     ;# redundant-rearm shortcut: owner-blind, returns early
  addpin::escape                           ;# the pin form closes, taking the preview with it
  check "0246 W9 precondition: label form still thinks it is placing" $addlabel::armed 1
  set ::st0246 {}
  addlabel::after_drop 1                   ;# a stray canvas left-release
  check "0246 W9 non-owner form disarms on a foreign release" $addlabel::armed 0
  check "0246 W10 the 0122-E1 pause line is reachable again" $::st0246 \
        [expr {[info exists ::tk_version] ? {placement paused -- press l or edit the name to go on} : {placement paused -- use Symbol > Add Wire Label to go on}}]
  check "0246 W11 GUARD a paused form keeps its queue" $addlabel::name "A B"

  set addlabel::armed 0 ; set addpin::armed 0
  xschem abort_operation
  rename addlabel::status       {} ; rename addlabel::status_real0246       addlabel::status
  rename addlabel::status_error {} ; rename addlabel::status_error_real0246 addlabel::status_error
  rename addpin::status         {} ; rename addpin::status_real0246         addpin::status
  rename winfo {}
}

# ---------------------------------------------------------------------------
# V. Issue 1623 -- "Vertically justified": a comma-separated wire label RENDERS as one
#    token per line while its stored lab= stays the canonical comma list.
#
#    The user labels a bus by typing a comma-separated token list (their example,
#    `bg_trim<3:0>,en_fast,iref_trim<2:0>`). The checkbox controls that list's LAYOUT:
#    off -> one line; on -> one token per line, single-spaced, NO blank line between them.
#    A SINGLE token renders identically either way -- the user's own diagnostic, and the
#    fastest check that a design is right (row V13).
#
#    ⚠⚠ WHY THIS IS A DISPLAY TRANSFORM AND NOT A STORED-STRING ONE. Measured at 1f42914d:
#    a newline where the commas were makes `expandlabel` (the bison grammar every netlister
#    and the bus-highlight machinery goes through) eat it as whitespace and CONCATENATE the
#    tokens into four plausible-looking, wholly wrong bit names where the comma form gives
#    the right eight -- with no error, no dialog and no yyerror. Row V21 pins both halves of
#    that measurement; rows V22/V23 assert the SPICE deck does not move at all when the flag
#    is set. An UNQUOTED newline is worse still: SPACE(c) in src/token.c counts '\n', so
#    get_tok_value TRUNCATES lab= at it and the remaining tokens vanish.
#
#    The geometry rows below assert RELATIONS between boxes measured in the same fixture,
#    never absolute coordinates: text_bbox()'s box carries a zoom-dependent margin, so the
#    same label measured 308 units wide in a standalone probe and 302 here, in this suite,
#    at the same commit.
# ---------------------------------------------------------------------------
# a row must FAIL, not THROW: on the unfixed tree the helper below does not exist
proc v_try {script} { if {[catch {uplevel #0 $script} r]} { return "threw ($r)" } ; return $r }

set V_TYPED  {bg_trim<3:0>,en_fast,iref_trim<2:0>}
set V_STORED {bg_trim[3:0],en_fast,iref_trim[2:0]}

# --- V.1 the display tokeniser (pure Tcl, no Tk) ---------------------------------------
# A SIBLING of expand_names, not a change to it: expand_names' contract is "one placement
# NAME per token (a QUEUE)" and the 14 rows in section A pin it; this one's contract is "one
# DISPLAY LINE per token of ONE label". Same separators today, deliberately separate.
check "V1 split_display_tokens gives one token per typed name and normalises angle brackets to square (the netlist-correct spelling)" \
  [v_try {addlabel::split_display_tokens $V_TYPED}] [list bg_trim\[3:0\] en_fast iref_trim\[2:0\]]
check "V2 a doubled or trailing separator yields NO empty token -- an empty token would draw a BLANK line, which the feature forbids" \
  [v_try {addlabel::split_display_tokens {a,,b,}}] {a b}
check "V3 whitespace separates like a comma -- an unquoted space reaching lab= is a token terminator for get_tok_value and would truncate the value" \
  [v_try {addlabel::split_display_tokens {a b , c}}] {a b c}
check "V4 a single typed name is a single token, so it has nothing to stack -- the user's own diagnostic" \
  [v_try {addlabel::split_display_tokens {busname<3:0>}}] [list busname\[3:0\]]
check "V5 an entry of separators only yields no tokens at all" \
  [v_try {addlabel::split_display_tokens { , , }}] {}

# --- V.2 name_ok must accept the comma list, or addlabel::arm never arms ----------------
check "V6 name_ok accepts a comma list of individually valid names (before this it rejected it, so the vjust entry could never arm a preview)" \
  [addlabel::name_ok $V_STORED] 1
check "V7 name_ok accepts the typed angle-bracket comma list too" [addlabel::name_ok $V_TYPED] 1
check "V8 name_ok still rejects a comma list holding one invalid token" [addlabel::name_ok {a,[2:0],b}] 0
check "V9 name_ok still rejects a comma list holding a # engine auto-name token" [addlabel::name_ok {a,#n1}] 0
check "V10 name_ok rejects an entry that is separators only" [addlabel::name_ok {,,}] 0

# --- V.3 the RENDERER: per-instance flag, measured on the drawn/measured geometry -------
# Placed directly (not through the form) so these rows fence the C side alone. ⚠ Every label
# here is a LEGAL net name: `xschem select_at` (V15) resolves nets, and an illegal one makes
# expandlabel() yyerror -- which under a real $DISPLAY is a MODAL tk_messageBox and hangs the
# whole suite with no upper bound (measured: the display arm timed out at 200s). The
# collapse-a-doubled-separator row therefore lives in its own fixture at V12b, below.
xschem clear force
set V_SYM [find_file_first lab_pin.sym]
xschem wire 0 0 1200 0
xschem instance $V_SYM  100 0 0 0 "name=l1 lab=$V_STORED"
xschem instance $V_SYM  400 0 0 0 "name=l2 lab=$V_STORED vjust=1"
xschem instance $V_SYM  700 0 0 0 {name=l3 lab=busname[3:0]}
xschem instance $V_SYM 1000 0 0 0 {name=l4 lab=busname[3:0] vjust=1}
xschem instance $V_SYM  100 300 0 0 {name=l5 lab=aa,bb vjust=1}
xschem unselect_all
check "V11 precondition: five label instances placed" [xschem get instances] 5
# symbol_bbox() folds each text's box into inst[i].x1..y2, so this measures what is DRAWN,
# and findnet.c's find_closest_element() uses POINTINSIDE against exactly this box (V15).
proc v_box {i} {
  set l [lindex [split [xschem instance_bbox $i] "\n"] 0]
  lassign [lrange [split $l] 1 4] x1 y1 x2 y2
  return [list [expr {round($x2-$x1)}] [expr {round($y2-$y1)}]]
}
proc v_w {i} { return [lindex [v_box $i] 0] }
proc v_h {i} { return [lindex [v_box $i] 1] }
set V_H1 [v_h 0]
check "V12 the flag makes a 3-token label exactly THREE lines tall and a 2-token one exactly TWO -- box heights in arithmetic progression off the one-line height, so no line is consumed twice and none is skipped" \
  [list [expr {[v_h 4] > $V_H1}] \
        [expr {[v_h 1] == $V_H1 + 2*([v_h 4] - $V_H1)}] \
        [expr {[v_h 2] == $V_H1}]] {1 1 1}
check "V13 GUARD a SINGLE-token label is IDENTICAL in box with the flag on and off -- one token has nothing to stack (the user's own diagnostic)" \
  [list [expr {[v_box 2] eq [v_box 3]}] [expr {[v_h 3] == $V_H1}] [expr {[v_w 3] < [v_w 0]}]] {1 1 1}
check "V14 the flag makes the 3-token label NARROWER than its one-line form, because its longest drawn line is one token and not the whole comma list" \
  [list [expr {[v_w 1] < [v_w 0]}] [expr {[v_w 1] > 0}]] {1 1}
# HIT-TEST: two lines below the anchor is inside the stacked label and outside the one-line one.
check "V15 a point two lines below the anchor CLICKS the stacked label and MISSES the unstacked one -- the click target follows the drawn stack" \
  [list [lrange [xschem select_at 95 35] 0 1] [lrange [xschem select_at 395 35] 0 1]] {{} {instance 1}}
xschem unselect_all

# ⚠ THE MECHANISM BOUNDARY, asserted directly. translate() (src/token.c) must answer the
# CANONICAL comma list for a flagged instance: the stacking is applied to translate()'s RESULT at
# the six render/measure sites, never inside it, because its callers include netlist.c,
# spice_netlist.c, spectre_netlist.c, verilog_netlist.c and save.c. Without this row the only
# netlist fence is V22, and V22 cannot see the mistake: a plain lab_pin top emits no line that
# routes @lab through translate() at all (measured -- putting the transform inside translate()
# left the deck byte-identical, so V22 stayed green while the door was wide open).
check "V15b translate() itself does NOT stack -- @lab on a FLAGGED instance still resolves to the canonical comma list with zero newlines" \
  [list [xschem translate 1 {@lab}] [regexp -all "\n" [xschem translate 1 {@lab}]]] [list $V_STORED 0]
check "V15c GUARD and the same holds for the unflagged instance" \
  [xschem translate 0 {@lab}] $V_STORED
# NO `xschem saveas` row here on purpose: save_inst() writes inst.prop_ptr VERBATIM (it does not
# route @lab through translate()), so V20's getprop already pins the stored spelling, and a stray
# saveas in a registered suite is how a shipped library schematic got gutted once already.

# --- V.4 the EXPORTED drawing: one <text> element per token, evenly pitched -------------
source [file join [file dirname [info script]] scratch.tcl]
set V_SC [test_scratch vjust1623]
xschem zoom_full     ;# mandatory: an object outside the view contributes no <text> at all
xschem print svg [file join $V_SC v.svg]
set V_FH [open [file join $V_SC v.svg] r]; set V_SVG [read $V_FH]; close $V_FH
set V_TXT {}; set V_TY {}
foreach {m vx vy vt} [regexp -all -inline \
    {<text[^>]*translate\(([-0-9.eE+]+), *([-0-9.eE+]+)\)[^>]*>([^<]*)</text>} $V_SVG] {
  lappend V_TXT $vt
  if {[lsearch -exact {bg_trim[3:0] en_fast iref_trim[2:0]} $vt] >= 0} { lappend V_TY $vy }
}
check "V16 the exported drawing carries one <text> element per token for each flagged label and one whole comma line for the same label without the flag" \
  [lsort $V_TXT] [lsort [list $V_STORED {bg_trim[3:0]} en_fast {iref_trim[2:0]} \
                              {busname[3:0]} {busname[3:0]} aa bb]]
# a row must FAIL, not THROW: on the unfixed tree V_TY is empty and the subtraction would raise
if {[llength $V_TY] != 3} {
  set V_PITCH [list [llength $V_TY] no-stack no-stack]
} else {
  set V_TY [lsort -real $V_TY]
  set V_D1 [expr {[lindex $V_TY 1] - [lindex $V_TY 0]}]
  set V_D2 [expr {[lindex $V_TY 2] - [lindex $V_TY 1]}]
  set V_PITCH [list 3 [expr {$V_D1 > 0}] [expr {abs($V_D1-$V_D2) < 0.01}]]
}
check "V17 the stacked lines are SINGLE-spaced: three of them, growing downward, with equal consecutive y deltas -- a blank line would double one delta" \
  $V_PITCH {3 1 1}

# V12b -- the collapse rule, at the C level, in a fixture of its own. `aa,,bb,` is NOT a legal
# net name (expandlabel yyerrors on the empty element, and under a real $DISPLAY that error is a
# modal dialog), so this block places it and measures the box only: no select_at, no netlist, no
# export. A hand-edited prop, or any future writer that forgets to collapse, can hold this value.
xschem clear force
xschem instance $V_SYM 100   0 0 0 {name=l1 lab=aa,bb vjust=1}
xschem instance $V_SYM 100 300 0 0 {name=l2 lab=aa,,bb, vjust=1}
xschem unselect_all
check "V12b a doubled AND a trailing separator in a hand-edited lab= draw EXACTLY what the single-separator form draws -- an empty token would consume a line and appear as the BLANK line the feature forbids" \
  [list [xschem get instances] [expr {[v_box 0] eq [v_box 1]}] [expr {[v_h 0] > 0}]] {2 1 1}

# --- V.5 the STORED value and the form plumbing -----------------------------------------
# ⚠ GUARDED exactly as section W above is, and for the same reason: the form procs need a `winfo`
# stub, and under a real $DISPLAY `proc winfo` REPLACES Tk's builtin while `rename winfo {}`
# DESTROYS it -- after which every later Tk-dependent path fails. Measured: without this guard the
# display arm broke `xschem netlist` (rows V22/V23 read an empty netlist dir) with 25 pages of
# `invalid command name "winfo"`. Uppercase SKIP:, like section W's, so it is not counted into T1's
# `skips=` -- this suite is registered in `hcases` alone and its rows all run there.
if {[info commands winfo] ne {}} {
  puts "SKIP: V18-V20c need a headless run (no Tk) -- the form stub would destroy Tk's own winfo"
} else {
xschem clear force
xschem wire 0 0 400 0
xschem unselect_all
proc winfo {op args} { return 1 }
set addlabel::name $V_TYPED
set addlabel::split_bus 0
addlabel::start_pass
# ⚠ RESTATED at issue 1625 (rows V18-V20c). The user ruled: "When commas are used in the create
# form, that's multiple labels, not a bus. So the user can only specify bits of a bus using the
# property edit form." So tokenisation here is UNCONDITIONAL -- these rows used to read "with the
# flag OFF" / "with the flag ON" and pinned the branch that is now gone. Nothing was deleted: each
# row still measures the same plumbing, and now asserts the ruling instead of the branch.
check "V18 a comma in the create form ALWAYS separates labels: the typed entry is a QUEUE of three, and no flag can make it one (the user's ruling)" \
  [list [llength $addlabel::pending] [inst_lab 0]] [list 3 bg_trim\[3:0\]]
check "V20 the armed preview stores the HEAD token verbatim with ZERO newlines and carries NO vjust token -- the create form never writes one" \
  [list [inst_lab 0] [regexp -all "\n" [inst_lab 0]] [xschem getprop instance 0 vjust]] \
  [list bg_trim\[3:0\] 0 {}]
# addlabel::arm re-issues `-place` on every keystroke, and place_wire_label rebuilds the prop
# from scratch each time -- so the name cannot be lost the way a preview's hand-set ORIENTATION is.
set addlabel::last {}
addlabel::arm
check "V20b the name survives a re-arm and the instance still carries no vjust token" \
  [list [xschem getprop instance 0 vjust] [inst_lab 0]] [list {} bg_trim\[3:0\]]
# THE STALE-GLOBAL FENCE. place_wire_label() still reads ::label_new_vjust (scheduler.c), so with
# the checkbox gone the arm must publish 0 on EVERY re-arm. Otherwise one stray 1 -- left by an
# old script, a replayed action log or a previous pass -- would silently stack every label the
# form places from then on, with no control anywhere to clear it.
set ::label_new_vjust 1
set addlabel::last {}
addlabel::arm
check "V20c a stale ::label_new_vjust=1 cannot put a vjust token on a form-placed label -- every arm republishes 0" \
  [list [xschem getprop instance 0 vjust] $::label_new_vjust] [list {} 0]
# LAST in this block on purpose: it plants a stray variable in the form's namespace, and on a tree
# where start_pass still declares `variable vjust` that stray is READ -- so any row after it would
# be measuring the stray and not the product. v_try keeps a throw legible instead of aborting.
set V_HAD_VJ [info exists ::addlabel::vjust]
set ::addlabel::vjust 1
set V_STRAY [v_try {addlabel::start_pass; llength $addlabel::pending}]
check "V19 the create form owns NO vjust variable, and a stray one planted in its namespace cannot collapse the comma list into one label -- tokenisation branches on nothing" \
  [list $V_HAD_VJ $V_STRAY [v_try {lindex $addlabel::pending 0}]] [list 0 3 bg_trim\[3:0\]]
catch {unset ::addlabel::vjust}
xschem abort_operation
set addlabel::armed 0; set addlabel::name {}; set addlabel::last {}
rename winfo {}
}

# --- V.6 THE BINDING CONSTRAINT: no line break reaches any netlist or expansion path ----
check "V21 the canonical comma spelling expands to the label's eight bus bits in order, and the NEWLINE spelling concatenates them into four wrong names -- the measurement that makes this display-only" \
  [list [xschem expandlabel $V_STORED] [xschem expandlabel "bg_trim\[3:0\]\nen_fast"]] \
  [list {bg_trim[3],bg_trim[2],bg_trim[1],bg_trim[0],en_fast,iref_trim[2],iref_trim[1],iref_trim[0] 8} \
        {bg_trim[3]en_fast,bg_trim[2]en_fast,bg_trim[1]en_fast,bg_trim[0]en_fast 4}]

proc v_deck {dir vj} {
  file mkdir $dir
  set ::netlist_dir $dir
  xschem clear force
  xschem wire 0 -30 200 -30
  xschem wire 0  30 200  30
  xschem instance [find_file_first res.sym] 100 0 0 0 {name=R1 value=1k}
  xschem instance [find_file_first lab_pin.sym] 50 -30 0 0 \
     "name=l1 lab=$::V_STORED[expr {$vj ? { vjust=1} : {}}]"
  xschem instance [find_file_first lab_pin.sym] 50  30 0 0 {name=l2 lab=GND}
  xschem unselect_all
  if {[catch {xschem netlist} e]} { return "NETLIST ERROR: $e" }
  set f [file join $dir untitled.spice]
  if {![file exists $f]} { return NODECK }
  set fh [open $f r]; set d [read $fh]; close $fh
  return $d
}
set V_OFF [v_deck [file join $V_SC ndoff] 0]
set V_ON  [v_deck [file join $V_SC ndon]  1]
check "V22 the SPICE deck is byte-identical with the flag on and off -- the flag is a display transform and reaches NO netlist path" \
  [list [string equal $V_OFF $V_ON] [string match {*R1 bg_trim\[3\] GND 1k*} $V_ON]] {1 1}
# every PHYSICAL line of the deck is a whole card: a newline in a net name splits one in two.
set V_CARDS {}
foreach V_L [split [string trimright $V_ON "\n"] "\n"] {
  set V_L [string trim $V_L]
  if {$V_L ne {} && [string index $V_L 0] ne "*"} { lappend V_CARDS $V_L }
}
set V_BITS [split [lindex [xschem expandlabel $V_STORED] 0] ,]
check "V23 every non-comment line of the deck is a COMPLETE card: two of them, the device card holding its four fields on ONE physical line, and its node is a real bus bit of the label" \
  [list [llength $V_CARDS] [llength [lindex $V_CARDS 0]] \
        [expr {[lsearch -exact $V_BITS [lindex [lindex $V_CARDS 0] 1]] >= 0}]] {2 4 1}
xschem clear force

# ---------------------------------------------------------------------------
# V.7 Issue 1625 -- the flag's CONTROL moves to the PROPERTY EDIT form.
#
#     THE RULING (user, 2026-09-30, verbatim): "When commas are used in the create form,
#     that's multiple labels, not a bus. So the user can only specify bits of a bus using the
#     property edit form."
#
#     What follows is mechanical, not a matter of taste. If a comma in the create form ALWAYS
#     splits (rows V18/V19), then every label that form produces is a SINGLE token -- and a
#     single token has nothing to stack (rows V4/V13, the user's own diagnostic). So a
#     vertical-justification control on the create form has nothing to act on. It belongs where
#     a multi-token bus label can exist, which is the Edit Properties form
#     (src/property_form.tcl, slickprop::edit_form).
#
#     The control is a BOOL row of the same descriptor shape the text panel already uses for
#     `vcenter` / "Center V" (slickprop::text_schema), read and written back by the same
#     bool_checked / bool_value pair. It is offered ONLY for a `type=label` symbol, because
#     `vjust` is a per-instance DISPLAY flag that no symbol template declares -- so it can never
#     arrive as a template-derived field, only as an undeclared "Extra". That collision is what
#     row V28 fences.
#
#     ⚠ The RENDERER is untouched by 1625: sym_text_vstack() and its six call sites are general
#     -- any instance carrying a truthy `vjust` with a comma-containing `lab=` stacks, however
#     that label was made. Rows V11-V17 and V21-V23 above still hold it shut.
# ---------------------------------------------------------------------------
set V_LABSYM [find_file_first lab_pin.sym]
set V_RESSYM [find_file_first res.sym]
# a fixture holding BOTH masters: `getprop symbol <ref>` resolves only a symbol loaded in this
# context, so the instances must exist before the schema is queried.
xschem clear force
xschem wire 0 0 600 0
xschem instance $V_LABSYM 100 0 0 0 "name=l1 lab=$V_STORED"
xschem instance $V_RESSYM 400 0 0 0 {name=R1 value=1k}
xschem unselect_all
check "V24 the create-form control is GONE FROM THE SOURCE, not merely inert: addlabel::open builds no vjust checkbutton, on_vjust_change no longer exists, and start_pass holds no branch on any flag -- an inert widget would still invite the user to tick it" \
  [list [regexp {vjust} [v_try {info body addlabel::open}]] \
        [expr {[info commands addlabel::on_vjust_change] ne {}}] \
        [regexp {vjust} [v_try {info body addlabel::start_pass}]]] {0 0 0}
# Issue 2389 added a second bool row to the same type: `overbar`, the display flag of the
# overbar rule (overbar_split(), src/draw.c). The vjust row stays FIRST (V26 reads row 0).
check "V25 slickprop::inst_schema offers exactly TWO bool rows for a type=label symbol, in this order: the vjust token, whose on-value is the same 1 place_wire_label() writes, and the overbar token of issue 2389, whose on-value is the `true` the create form writes" \
  [v_try {set r [slickprop::inst_schema $::V_LABSYM]
          set o [list [llength $r]]
          foreach row $r { lappend o [dict get $row tok] [dict get $row widget] [dict get $row on] }
          set o}] {2 vjust bool 1 overbar bool true}
check "V26 the row carries the visible checkbox wording, so the control is a TICK BOX beside Center V and not a free-text token entry the user has to spell" \
  [v_try {dict get [lindex [slickprop::inst_schema $::V_LABSYM] 0] label}] {Stack V}
check "V27 GUARD a non-label symbol is offered NOTHING -- vjust is a net-label display flag, not a generic instance attribute, and a resistor form must not grow a checkbox for it" \
  [v_try {llength [slickprop::inst_schema $::V_RESSYM]}] 0
check "V28 the form OWNS its tokens: inst_owned names vjust and (issue 2389) overbar, and to_fields ALSO lists vjust (as an undeclared Extra) for a prop that holds it -- so without the owned list ONE token would get TWO widgets and collect_changes would see it twice" \
  [v_try {set p "name=l1 lab=$::V_STORED vjust=1"
          set toks {}
          foreach f [slickprop::to_fields $p [slickprop::template_of $::V_LABSYM]] {
            lappend toks [dict get $f name]
          }
          list [slickprop::inst_owned $::V_LABSYM] \
               [expr {[lsearch -exact $toks vjust] >= 0}] \
               [expr {[lsearch -exact $toks lab] >= 0}]}] {{vjust overbar} 1 1}
check "V29 GUARD the tick state is read off the token value: absent and vjust=0 open UNTICKED, vjust=1 TICKED -- matching strboolcmp() in sym_text_vstack(), which treats 0 as off" \
  [v_try {list [slickprop::bool_checked vjust {}] [slickprop::bool_checked vjust 0] \
               [slickprop::bool_checked vjust 1]}] {0 0 1}
check "V30 write-back BOTH ways: ticking an unflagged label writes vjust=1, unticking a flagged one REMOVES the token (empty value -> subst_tok <NULL>), and an UNTOUCHED box returns its loaded value VERBATIM -- so collect_changes omits it and an unusual hand-written spelling survives" \
  [v_try {set off "name=l1 lab=$::V_STORED"
          set on  "name=l1 lab=$::V_STORED vjust=1"
          set a [slickprop::apply $off \
                   [list vjust [slickprop::inst_bool_value $::V_LABSYM vjust {} 0 1]]]
          set b [slickprop::apply $on \
                   [list vjust [slickprop::inst_bool_value $::V_LABSYM vjust 1 1 0]]]
          list [xschem get_tok $a vjust 2] [xschem get_tok $b vjust 2] \
               [slickprop::inst_bool_value $::V_LABSYM vjust 1 1 1] \
               [slickprop::inst_bool_value $::V_LABSYM vjust true 1 1]}] {1 {} 1 true}
# END TO END on the real binary: the prop string the form writes must MOVE THE DRAWING. Installed
# with `xschem setprop instance <n> allprops`, which is what the form's Apply ultimately performs
# on the instance; the Tk widget plumbing that gets there is fenced structurally at V32 (a
# checkbox cannot be built under --nogui, where Tk does not exist).
xschem clear force
xschem wire 0 0 800 0
xschem instance $V_LABSYM 100 0 0 0 "name=l1 lab=$V_STORED"
xschem instance $V_LABSYM 500 0 0 0 {name=l2 lab=aa,bb}
xschem unselect_all
# a row must FAIL, not THROW: inst_bool_value does not exist on the unfixed tree.
proc v_tick {i on} {
  if {[catch {
    set p [xschem getprop instance $i]
    set v [slickprop::inst_bool_value $::V_LABSYM vjust \
             [xschem get_tok $p vjust 2] [expr {!$on}] $on]
    xschem setprop instance $i allprops [slickprop::apply $p [list vjust $v]]
  } e]} { return "threw ($e)" }
  return ok
}
# ⚠ UNROUNDED heights here, unlike v_h above, and that is not fussiness: text_bbox()'s box carries
# a zoom-dependent fractional margin (the standing warning at the head of section V), so one line
# measures 20.27 in this fixture. ROUNDED, the progression is 20 / 41 / 61 and `E1 + 2*(E2-E1)`
# doubles the rounding error to 62 -- the row failed on arithmetic, not on the product. Measured
# here at HEAD+1625, which is why the relation is asserted on the raw doubles with a tolerance.
proc v_hf {i} {
  set l [lindex [split [xschem instance_bbox $i] "\n"] 0]
  lassign [lrange [split $l] 1 4] x1 y1 x2 y2
  return [expr {double($y2) - double($y1)}]
}
set V_E1 [v_hf 0]; set V_E1b [v_hf 1]        ;# both one line: a 1-line box height is content-free
set V_TK1 [v_tick 0 1]; set V_TK2 [v_tick 1 1]
set V_E3 [v_hf 0]; set V_E2 [v_hf 1]         ;# 3 tokens, 2 tokens
set V_UN1 [v_tick 0 0]; set V_UN2 [v_tick 1 0]
set V_B1 [v_hf 0]; set V_B2 [v_hf 1]
check "V31 END TO END on the real drawing: the ticked prop makes the 3-token label exactly THREE lines tall and the 2-token one exactly TWO (heights in arithmetic progression off the shared one-line height), and unticking collapses both back to the height they opened with" \
  [list $V_TK1 $V_TK2 $V_UN1 $V_UN2 \
        [expr {abs($V_E1 - $V_E1b) < 0.01}] [expr {$V_E2 > $V_E1 + 1.0}] \
        [expr {abs(($V_E3 - $V_E1) - 2*($V_E2 - $V_E1)) < 0.01}] \
        [expr {abs($V_B1 - $V_E1) < 0.01}] [expr {abs($V_B2 - $V_E1) < 0.01}]] \
  {ok ok ok ok 1 1 1 1 1}
check "V32 the core is WIRED INTO the form and not sitting unused: build_fields consults inst_owned (to skip the duplicate Extra) and renders inst_schema, and field_value reads a bool field back through bool_value -- every row above would pass with no checkbox on screen at all" \
  [list [regexp {inst_owned}  [v_try {info body slickprop::build_fields}]] \
        [regexp {inst_schema} [v_try {info body slickprop::build_fields}]] \
        [regexp {cur\(bool,}  [v_try {info body slickprop::field_value}]] \
        [regexp {bool_value}  [v_try {info body slickprop::field_value}]]] {1 1 1 1}

# THE USER'S WHOLE JOURNEY on the new path, in one row. After 1625 the create form can only make
# SINGLE-token labels, so the only route to a stacked bus label is: place a label, then on the Edit
# Properties form widen `lab` to the comma-separated token list AND tick the box -- one edit, two
# fields, one Apply. This is also the answer to the Split-bus question on the user's queue: "Split
# bus" is a create-form control consulted only by expand_names inside start_pass, and the box now
# lives on a different form acting on one already-placed instance, so the two can no longer be set
# on the same operation at all.
xschem clear force
xschem wire 0 0 800 0
xschem instance $V_LABSYM 100 0 0 0 {name=l1 lab=bg_trim[3:0]}
xschem instance $V_LABSYM 500 0 0 0 {name=l2 lab=aa}
xschem unselect_all
set V_J1 [v_hf 0]; set V_J1b [v_hf 1]          ;# what the create form leaves: one token, one line
# ONE edit, TWO fields (lab widened AND the box ticked), exactly as one Apply would carry them.
proc v_journey {i newlab} {
  if {[catch {
    set p [xschem getprop instance $i]
    xschem setprop instance $i allprops [slickprop::apply $p \
      [list lab $newlab vjust [slickprop::inst_bool_value $::V_LABSYM vjust {} 0 1]]]
  } e]} { return "threw ($e)" }
  return ok
}
set V_JR1 [v_journey 0 $V_STORED]      ;# 3 tokens
set V_JR2 [v_journey 1 {aa,bb}]        ;# 2 tokens, for the pitch
set V_J3 [v_hf 0]; set V_J2 [v_hf 1]
check "V39 THE USER'S PATH: a create-form label is one token on one line; widening lab= to the comma list and ticking the box in ONE property edit draws it as exactly THREE lines (progression off the two-token sibling), with the STORED value still the canonical comma list holding ZERO newlines, and translate() still answering it unstacked" \
  [list $V_JR1 $V_JR2 [expr {abs($V_J1 - $V_J1b) < 0.01}] \
        [expr {$V_J2 > $V_J1 + 1.0}] \
        [expr {abs(($V_J3 - $V_J1) - 2*($V_J2 - $V_J1)) < 0.01}] \
        [inst_lab 0] [regexp -all "\n" [inst_lab 0]] [v_try {xschem translate 0 {@lab}}]] \
  [list ok ok 1 1 1 $V_STORED 0 $V_STORED]
xschem clear force

# --- V.8 the CHECKBOX itself, on a real Tk arm ------------------------------------------
# The MIRROR IMAGE of the V.5 guard, and for the opposite reason: these rows need Tk to
# EXIST, because build_fields makes widgets. So they run on the display arm
# (`tests/headless/run_suites.sh test_add_wire_label`) and print an uppercase SKIP: on the
# headless one -- uppercase so summarize_all does not count it into T1's `skips=`, this suite
# being registered in `hcases` alone. V25-V32 above cover the pure core on both arms; what only
# these can see is that ONE token gets ONE widget, that it is a tick box and not a text entry,
# and that an untouched box still leaves the property string byte-identical.
# Built in a WITHDRAWN toplevel (the recipe tests/property_form/body.tcl uses) so nothing pops
# up on the display, and `.pf` is destroyed at the end. Every lab= here is a legal net name: an
# illegal one makes expandlabel() yyerror, which under a real $DISPLAY is a MODAL dialog that
# hangs the whole suite to a 200s TIMEOUT (measured -- see the V.3 note).
if {[info commands winfo] eq {}} {
  puts "SKIP: V33-V38 need a Tk arm (no widgets under --nogui) -- run tests/headless/run_suites.sh test_add_wire_label"
} else {
set V_LABSYM [find_file_first lab_pin.sym]
set V_RESSYM [find_file_first res.sym]
xschem clear force
xschem wire 0 0 600 0
xschem instance $V_LABSYM 100 0 0 0 {name=l1 lab=a,b,c}
xschem instance $V_RESSYM 400 0 0 0 {name=R1 value=1k}
xschem unselect_all
set V_TKOK [v_try {toplevel .pf; wm withdraw .pf; frame .pf.f; pack .pf.f; list ok}]
set V_LTMPL [slickprop::template_of $V_LABSYM]
set ::symbol $V_LABSYM
set V_P1 {name=l1 lab=a,b,c}
# ⚠ THE COLLISION FIXTURE, and it must hold the token: `vjust` is undeclared in every label
# template, so a prop that CARRIES it is also listed by to_fields as an "Extra" -- and only then
# can the generic loop build a SECOND widget for it. Written first with an absent-token prop, this
# row passed with the skip deleted (measured), because with no token in the prop there is no Extra
# to collide with. That is the sabotage that named the fixture.
set V_TOKS [v_try {slickprop::build_fields .pf.f {name=l1 lab=a,b,c vjust=1} $::V_LTMPL}]
check "V33 ONE token gets ONE widget even when the prop already CARRIES it: vjust is in cur(tokens) exactly once, the whole token list holds no duplicate at all, the widget is a Checkbutton and no 'Extra (undeclared)' divider was drawn" \
  [list $V_TKOK [v_try {llength [lsearch -all -exact $::V_TOKS vjust]}] \
        [v_try {expr {[llength $::V_TOKS] == [llength [lsort -unique $::V_TOKS]]}}] \
        [v_try {winfo class $slickprop::cur(entry,vjust)}] [winfo exists .pf.f.xsep]] \
  {ok 1 1 Checkbutton 0}
v_try {slickprop::build_fields .pf.f $::V_P1 $::V_LTMPL}
check "V34 an ABSENT token opens UNTICKED, and an untouched box yields an EMPTY change set and a byte-identical property string -- the form's cardinal invariant, which a bool row must not break" \
  [list [v_try {set slickprop::chk(vjust)}] [v_try {slickprop::collect_changes}] \
        [v_try {slickprop::result}]] [list 0 {} $V_P1]
set slickprop::chk(vjust) 1
check "V35 TICKING writes the on-value into the result and touches nothing else: vjust=1 appears and lab= is byte-identical" \
  [list [v_try {slickprop::field_value vjust}] \
        [v_try {xschem get_tok [slickprop::result] vjust 2}] \
        [v_try {xschem get_tok [slickprop::result] lab 2}]] {1 1 a,b,c}
set V_P2 {name=l1 lab=a,b,c vjust=1}
v_try {slickprop::build_fields .pf.f $::V_P2 $::V_LTMPL}
check "V36 a PRESENT token opens TICKED, is still byte-identical when untouched, and UNTICKING removes it while lab= survives" \
  [list [v_try {set slickprop::chk(vjust)}] [v_try {slickprop::result}] \
        [v_try {set slickprop::chk(vjust) 0; slickprop::field_value vjust}] \
        [v_try {xschem get_tok [slickprop::result] vjust 2}] \
        [v_try {xschem get_tok [slickprop::result] lab 2}]] [list 1 $V_P2 {} {} a,b,c]
set V_P3 {name=l1 lab=a,b,c vjust=true}
v_try {slickprop::build_fields .pf.f $::V_P3 $::V_LTMPL}
set V_T12 [list [v_try {set slickprop::chk(vjust)}] [v_try {slickprop::result}]]
v_try {slickprop::build_fields .pf.f {name=l1 lab=a,b,c vjust=0} $::V_LTMPL}
check "V37 a hand-written vjust=true opens TICKED and an untouched box preserves that spelling VERBATIM, while vjust=0 opens UNTICKED -- matching strboolcmp() in sym_text_vstack(), which treats 0 as off" \
  [concat $V_T12 [list [v_try {set slickprop::chk(vjust)}]]] [list 1 $V_P3 0]
set ::symbol $V_RESSYM
set V_RT [v_try {slickprop::template_of $::V_RESSYM}]
set V_RTOKS [v_try {slickprop::build_fields .pf.f {name=R1 value=1k} $::V_RT}]
set V_R1 [list [v_try {lsearch -exact $::V_RTOKS vjust}] [info exists slickprop::cur(bool,vjust)]]
v_try {slickprop::build_fields .pf.f {name=R1 value=1k vjust=1} $::V_RT}
check "V38 GUARD a resistor form grows no vjust row at all, and a STRAY vjust on a non-label instance is still shown as a plain Extra text entry under its divider -- the owned list must not swallow a token the form does not own" \
  [concat $V_R1 [list [v_try {winfo class $slickprop::cur(entry,vjust)}] \
                       [winfo exists .pf.f.xsep]]] {-1 0 Entry 1}
catch {destroy .pf}
set ::symbol {}
xschem clear force
}

if {$fail == 0} { puts "RESULT: ALL PASS ($npass checks)"; puts "OVERALL: ok"; exit 0 } \
else { puts "RESULT: $fail FAILED ($npass passed)"; puts "OVERALL: notok"; exit 1 }
