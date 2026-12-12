# Issue 2213 (item WA of the twelfth round, second batch; the card `stay-doors`): Netlist >
# Recreate AND Export for Optimizer... LEAVE THE WINDOWS AS A RUN DOES.
#
# What a designer saw: Session > Load State brings the Waveforms window up, and that window
# is then the one the editor counts as its current one. A click on the ASE-L window and
# Simulation > Netlist > Recreate, or Tools > Export for Optimizer...: the schematic window
# came in front of the ASE-L window and the keyboard was on its frame, as at a run before
# issue 2122. Both doors take the step into the design for their netlist
# (ase::ui::route_design) and asked for it as `ifhidden`.
# Now both ask for it as `stay`, as the doors that start a run do: the design's window
# becomes the editor's current one (the netlist is made from it) and a window that is on
# the screen is neither raised nor given the keyboard.
# Netlist > Display takes no step into the design (it reads the netlist that is there) and
# never brought the schematic window forward: nothing is changed there, and a row says so.
#
#   WA2213-A1  both arms: the mode each door asks the step for (a stand-in notes it)
#   WA2213-S1  Netlist > Recreate in the session window's menu, the Waveforms window the
#              editor's current one: the ASE-L window is still above the schematic window,
#              the keyboard is still in it, the next key lands there, the netlist is written
#   WA2213-S2  Tools > Export for Optimizer... (the folder's chooser answered by a
#              stand-in): the same, and the export's files are written
#   WA2213-S3  Netlist > Display: the ASE-L window stays above the schematic window, and
#              the editor is left on the window it was on (no step into the design)
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ase_netlist_doors_keep_windows_2213
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH netdoors2213
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

## the window is given its size before the first sheet is put up in it
if {$HAVEX} { catch {wm geometry . 900x700} ; update ; t_windows }

## the folder chooser of Export for Optimizer..., answered by a stand-in ({}: given up)
set ::T_CD {}
set ::T_CDPARENT {}
if {[llength [info commands ::tk_chooseDirectory]]} { rename ::tk_chooseDirectory ::t_real_cd }
proc ::tk_chooseDirectory {args} {
  catch {set ::T_CDPARENT [dict get $args -parent]}
  return $::T_CD
}

## ── WA2213-A1: the mode of the step into the design, door by door (both arms) ─────────
## The editor stands on a sheet that is not the bench (so the step is taken); a stand-in
## notes the mode it is asked with and puts the bench back in the window.
set ::T_DW {}
rename ::ase::ui::design_window ::t_real_dw
proc ::ase::ui::design_window {key {raise_mode always}} { lappend ::T_DW $raise_mode ; xschem load $::SCH ; return 1 }
proc t_on_main {} { if {$::HAVEX} { catch {xschem new_schematic switch $::cv} ; update } }
set a1 {}
t_on_main ; xschem load $OTHER ; set ::T_DW {}
set r [t_ans ase::ui::do_netlist_recreate $gkey]
lappend a1 $::T_DW [string match RAISED:* $r] [file exists [file join $RUND bench.spice]]
t_on_main ; xschem load $OTHER ; set ::T_DW {}
set r [t_ans ase::ui::optexport $gkey]
lappend a1 $::T_DW [string match RAISED:* $r]
t_on_main ; xschem load $OTHER ; set ::T_DW {}
set r [t_ans ase::ui::netlist_display_text $gkey]
lappend a1 $::T_DW [string match RAISED:* $r] [expr {![string match RAISED:* $r] && [dict get $r deck] ne {}}]
t_on_main ; xschem load $OTHER ; set ::T_DW {}
set r [t_ans ase::ui::do_run $gkey]
t_until {expr {![t_running]}} 60000
t_settle 300
if {$HAVEX} { t_until {expr {!$::ase::ui::kbdback}} 8000 ; t_settle 300 }
lappend a1 $::T_DW [string match RAISED:* $r]
rename ::ase::ui::design_window {} ; rename ::t_real_dw ::ase::ui::design_window
t_on_main
catch {xschem load $SCH}
check "WA2213-A1 the step into the design for the netlist is asked as `stay` (the windows\
 are left as they are) by Netlist > Recreate and by Export for Optimizer, as by Netlist\
 and Run; what Netlist > Display shows takes no step into the design; no door raises (the\
 modes Recreate asked with; it raised; the netlist is written; the modes Export asked\
 with; it raised; the steps Display's text took; it raised; it holds a deck; the modes\
 Netlist and Run asked with; it raised)" $a1 {stay 0 1 stay 0 {} 0 1 stay 0}

if {!$HAVEX} {
  puts "skip: WA2213-S1 WA2213-S2 WA2213-S3 the windows and the keyboard after Recreate, Export for Optimizer and Display (no DISPLAY)"
} elseif {!$HAVEWM} {
  puts "skip: WA2213-S1 WA2213-S2 WA2213-S3 no window manager on this display (AUDIT_WM {$WMENV}): which window is in front and which has the keyboard is a window manager's doing"
} else {

## the Waveforms window, as a loaded state brings it up
catch {wviewer::open $gkey} ; update
t_until {expr {[t_viewer] ne {} && [winfo ismapped [t_viewer]]}} 15000
set vtop [t_viewer]
set vcv [t_viewer_cv]
if {$vtop eq {} || $vcv eq {}} { error "fixture: no Waveforms window ($vtop / $vcv)" }
## the designer's state before the press: the pointer and the keyboard in the ASE-L
## window, in front of the schematic window, the Waveforms window the one the editor
## counts as its current one. Answers {the editor is on the Waveforms window; the bench is
## not on that window's stack; the ASE-L window is above the schematic window; the
## keyboard is in the ASE-L window}
proc t_state_session {} {
  global gtop vcv main
  catch {destroy $::lw} ; update
  raise $gtop ; update
  catch {event generate $gtop <Motion> -warp 1 -x 40 -y 12} ; update
  catch {xschem new_schematic switch $vcv} ; update
  focus -force $gtop ; update
  t_until [list expr "\[t_kbd_top\] eq {$gtop}"] 8000
  return [list [expr {[xschem get current_win_path] eq $vcv}] [expr {[ase::stack_level [ase::ui::design_path $::gkey]] < 0}] \
               [t_above $gtop $main] [expr {[t_kbd_top] eq $gtop}]]
}
proc t_stamp {f} { if {![file exists $f]} { return {} } ; return [list [file mtime $f] [file size $f]] }

## ── WA2213-S1: Netlist > Recreate ─────────────────────────────────────────────────────
set NLF [file join $RUND bench.spice]
catch {file delete $NLF}
set pre [t_state_session]
set r [t_ans $gtop.mb.sim.netlist invoke [$gtop.mb.sim.netlist index [ase::ui::lbl_netlist_recreate]]]
update ; t_settle 500
set s1 [list $pre [string match RAISED:* $r] [file exists $NLF] [t_above $gtop $main] [expr {[t_kbd_top] eq $gtop}] \
             [expr {[t_lands $gtop] eq $gtop}] [expr {[xschem get current_win_path] eq $cv}] [llength $::BG]]
puts "say: WA2213-S1 after Recreate: ASE-L above the schematic window [lindex $s1 3]; keyboard in {[t_kbd_top]} (the ASE-L window is $gtop, the schematic window $main)"
check "WA2213-S1 Simulation > Netlist > Recreate picked in the ASE-L window while the\
 Waveforms window is the one the editor counts as its current one: the netlist is\
 written, the ASE-L window is still above the schematic window, the keyboard is still in\
 the ASE-L window, the next key lands there, and the schematic window is the editor's\
 current one (the netlist was made from it); no background error (the state before; the\
 pick raised; the netlist is there; ASE-L above the schematic window; the keyboard in the\
 ASE-L window; a key typed next lands there; the editor is on the sheet; background\
 errors)" $s1 {{1 1 1 1} 0 1 1 1 1 1 0}

## ── WA2213-S2: Tools > Export for Optimizer... ────────────────────────────────────────
set EXD [file join $scratch exported]
set ::T_CD $EXD ; set ::T_CDPARENT {}
set pre [t_state_session]
set r [t_ans ase::ui::optexport $gkey]
update ; t_settle 500
set s2 [list $pre [string match RAISED:* $r] [expr {[llength [glob -nocomplain [file join $EXD *]]] > 0}] $::T_CDPARENT \
             [t_above $gtop $main] [expr {[t_kbd_top] eq $gtop}] [expr {[t_lands $gtop] eq $gtop}] \
             [expr {[xschem get current_win_path] eq $cv}] [llength $::BG]]
puts "say: WA2213-S2 after Export for Optimizer: files [llength [glob -nocomplain [file join $EXD *]]]; ASE-L above the schematic window [lindex $s2 4]; keyboard in {[t_kbd_top]}"
check "WA2213-S2 Tools > Export for Optimizer... asked in the ASE-L window in the same\
 state, the folder's chooser answered with a folder: the export's files are written, the\
 chooser was the ASE-L window's, the ASE-L window is still above the schematic window,\
 the keyboard is still in it, the next key lands there and the schematic window is the\
 editor's current one; no background error (the state before; the door raised; files are\
 written; the chooser's parent; ASE-L above the schematic window; the keyboard in the\
 ASE-L window; a key typed next lands there; the editor is on the sheet; background\
 errors)" $s2 [list {1 1 1 1} 0 1 $gtop 1 1 1 1 0]

## ── WA2213-S3: Netlist > Display ──────────────────────────────────────────────────────
set pre [t_state_session]
set r [t_ans $gtop.mb.sim.netlist invoke [$gtop.mb.sim.netlist index Display]]
update ; t_settle 500
set vw {} ; catch {set vw $::viewdata_w}
set s3 [list $pre [string match RAISED:* $r] [expr {$vw ne {} && [winfo exists $vw]}] [t_above $gtop $main] \
             [expr {[xschem get current_win_path] eq $vcv}] [llength $::BG]]
catch {destroy $vw} ; update
check "WA2213-S3 Simulation > Netlist > Display picked in the same state: the netlist's\
 window comes up, the ASE-L window is still above the schematic window and the editor is\
 left on the window it was on (the entry takes no step into the design), as before this\
 issue; no background error (the state before; the pick raised; the netlist's window is\
 up; ASE-L above the schematic window; the editor is still on the Waveforms window;\
 background errors)" $s3 {{1 1 1 1} 0 1 1 1 0}
}

rename ::tk_chooseDirectory {}
if {[llength [info commands ::t_real_cd]]} { rename ::t_real_cd ::tk_chooseDirectory }
} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  catch {puts $::errorInfo}
  incr fail
}
catch {file delete $SLOWRUN}
if {[llength $::BG]} { puts "FAIL: background errors: $::BG : FAIL" ; incr fail }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
