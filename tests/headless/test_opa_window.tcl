## test_opa_window.tcl -- the OP Analyzer's window (src/opa_window.tcl) on a real
## display, driven with real events: opened from the schematic, the wheel, typing,
## the VGS/ID selector, the rows of the right column.
## Spec: doc/claude/specs/op_analyzer.md.
##
##   tests/headless/run_suites.sh test_opa_window
##
## It needs a display, and from row L1 on a real ngspice with `stdbuf`, `mkfifo`
## and the sky130 models of this tree; where one of those is missing each of the
## rows prints a `skip:` line that names it.

if {[catch {winfo exists .}]} { puts "RESULT: SKIP (needs Tk/X: a window and real events)"; flush stdout; exit 0 }

set fail 0; set npass 0; set ran {}
proc check {name got exp} {
  global fail npass ran
  lappend ran [lindex $name 0]
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc skip {name why} { puts "skip: $name -- $why" }

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch opa_window]
set ::netlist_dir $scratch
source [file join $repo sky130A cadence_style_rc]
update
## The decks ngspice saves of the fixtures stay in this suite's own folder.
set ::opa::cache_root [file join $scratch saved_decks]

set W .opa
proc ent {name} { return $::opaw::W(.opa,entry,$name) }
proc txt {name} { return [[ent $name] get] }
proc settle {} { update; opa::wait [opaw::id]; update }
proc click_into {name} { focus -force [ent $name]; update }
## Type a text into a field with real key events (it replaces what is there).
proc type_only {name text} {
  set e [ent $name]
  focus -force $e; update
  $e selection range 0 end
  foreach ch [split $text {}] {
    set ks $ch
    if {$ch eq {.}} { set ks period }
    if {$ch eq {-}} { set ks minus }
    event generate $e <Key> -keysym $ks
    update
  }
}
## ... and press Return.
proc type_in {name text} {
  type_only $name $text
  event generate [ent $name] <Key-Return>
  update
}

## ----------------------------------------- a write to a program that has ended
## The pipe way of src/opserver.tcl writes its requests to ngspice. When ngspice
## has ended, that write has to fail; it must not end xschem. Tcl sees to that
## from its start (it ignores SIGPIPE), and drawing a picture through a filter
## (filter_data in src/save.c) has to leave it so.
proc pipe_signal_ignored {} {
  set f [open /proc/[pid]/status r]; set t [read $f]; close $f
  if {![regexp {SigIgn:\s+([0-9a-fA-F]+)} $t -> mask]} { return unknown }
  scan $mask %llx m
  return [expr {($m >> 12) & 1}]
}
if {![file readable /proc/[pid]/status]} {
  skip F1 "needs /proc/<pid>/status to read which signals are ignored"
} else {
  ## A picture read from a file through a filter: every such picture goes through
  ## filter_data. (One kept inside the schematic does only when it is an SVG.)
  ## The filter leaves a copy of what it was given, to show that it ran.
  set pic [file join $scratch picture.sch]
  set mark [file join $scratch filter_ran.png]
  file delete -force $mark
  set f [open $pic w]
  puts $f "v {xschem version=3.4.6 file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}"
  puts $f "B 2 0 0 200 150 {flags=image\nimage=[file join $repo doc xschem_man auto_wiring1.png]\nfilter=\"tee $mark\"}"
  close $f
  set before [pipe_signal_ignored]
  xschem load $pic
  xschem zoom_full
  update
  if {[regexp {\s} $mark] || ![file exists $mark] || [file size $mark] == 0} {
    skip F1 "the picture's filter did not run here (no cairo, or a scratch path with a blank): $mark"
  } else {
    check {F1 after a picture was drawn through a filter, a write to a program that has ended still fails instead of ending xschem} \
      [list $before [pipe_signal_ignored]] {1 1}
  }
}

## The bench's models: a library that reads only what its nfet_01v8_lvt needs,
## in place of the whole sky130 library the workarea names.
set C [file join $repo sky130A models libs.tech combined]
set tiny [file join $scratch nfet_lvt.lib.spice]
set f [open $tiny w]
puts $f ".lib tt"
foreach p {MC_MM_SWITCH=0 MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1} { puts $f ".param $p" }
foreach inc {continuous/parameters_fet_tt.spice continuous/parameters_res_nom.spice continuous/parameters_cap_nom.spice
             continuous/models_global.spice continuous/models_fet/sky130_fd_pr__nfet_01v8_lvt.spice corners/tt.spice} {
  puts $f ".include [file join $C $inc]"
}
puts $f ".endl"
close $f
set ::ASE_DEFAULT_MODELS [list [list file $tiny section tt]]

## The summary list of this session, set here: a tree can carry a settings file of
## its own (<tree>/.xschem/op_param_lists.conf), and the rows below are about the
## window following the list, whatever it is. `vdss` is another PDK's name for
## vdsat; the window has to find this device's own.
op_param_lists::reset
set pinned [catch {op_param_lists::set_list class mos summary \
                     {{id id 0} {gm gm 1} {vth vth 2} {gds gds 1} {vds vds 2} {vdss vdss 1}}} pinerr]

xschem load [file join $repo sky130A xschem_libs sky130_tests_ase tb_ft_test schematic tb_ft_test.sch]
update

## ----------------------------------------------- the menu, the key, refusals
set labels {}
set m .menubar.tools
catch {
  for {set i 0} {$i <= [$m index end]} {incr i} { catch {lappend labels [$m entrycget $i -label]} }
}
check {M1 the Tools menu has the entry, straight after the Results Display Window} \
  [lindex $labels [expr {[lsearch -exact $labels {Results Display Window}] + 1}]] {OP Analyzer}
check {M2 key 7 on the schematic is bound to it, with the modifier guard} \
  [regexp {& 0x4c.*opaw::key} [bind .drw <Key-7>]] 1

set ::heard {}
rename xschem::notify xschem::notify_real
proc xschem::notify {msg args} { lappend ::heard $msg }
xschem unselect_all
check {K1 with nothing selected the key says what to do and opens nothing} \
  [list [opaw::key] [winfo exists $W] [lindex $::heard end]] \
  {{} 0 {OP Analyzer: select one transistor on the schematic first, then press 7 (or Tools > OP Analyzer).}}
set ::heard {}
check {K2 a device that is no transistor is refused in plain words and opens nothing} \
  [list [opaw::open_on Idref] [winfo exists $W] [regexp {^OP Analyzer: Idref is not a MOS transistor} [lindex $::heard end]]] \
  {{} 0 1}

set exe {}
catch { set s [ase::sim_status ngspice]; if {[dict get $s ok]} { set exe [dict get $s exe] } }
set have [expr {$exe ne {} && [auto_execok stdbuf] ne {} && [auto_execok mkfifo] ne {}
                && [file exists [file join $C continuous models_fet sky130_fd_pr__nfet_01v8_lvt.spice]]}]
set L_ROWS {L1 L2 L3 L4 L5 L6 L6b L7 L8 L9 L10 L11 L11b L11c L11d L12 L13 L14 L14b L15 L15b L15c L16 L17 L18 L18b L20 L19}
set l_from [llength $ran]
if {!$have} {
  foreach r [linsert $L_ROWS 0 L0] { skip $r "needs ngspice, stdbuf, mkfifo and the sky130 models" }
} else {
  ## ---------------------------------------------------- open on a transistor
  xschem select instance M_DUT
  set id [opaw::key]
  settle
  check {L1 key 7 on a selected transistor opens the window on it} \
    [list [expr {$id ne {}}] [winfo exists $W] [wm title $W] [opa::state $id]] \
    {1 1 {OP Analyzer - M_DUT  nfet_01v8_lvt} ready}
  check {L2 the device's properties and the bias are in their fields} \
    [list [txt W] [txt L] [txt nf] [txt mult] [txt vgs] [txt vds] [txt vbs] [txt temp]] \
    {10 0.15 1 1 0.900 0.900 0.000 27}
  check {L3 the current is the found quantity: its field cannot be typed into} \
    [list [[ent vgs] cget -state] [[ent id] cget -state] [expr {[txt id] ne {}}]] {normal readonly 1}
  set tv $::opaw::W(.opa,tv)
  check {L4 the top rows are the summary list in its order, a name of another PDK as this device's own, then the computed rows} \
    [list $pinned [lrange [$tv children {}] 0 8]] {0 {id gm vth gds vds vdsat headcalc vgst vdsm}}
  check {L5 every top row has a value, and the reference equals it at the start} \
    [lmap r {id gm gds vth} {expr {[lindex [$tv item $r -values] 0] ne {} && [lindex [$tv item $r -values] 0] eq [lindex [$tv item $r -values] 1]}}] \
    {1 1 1 1}
  check {L6 the status line says the window did not start from a simulation} \
    [regexp {^no operating point is loaded for M_DUT: started at VGS = VDS = 0\.9} $::opaw::W(.opa,status)] 1
  check {L6b the figures under the properties} \
    [list [.opa.body.dev.dvwl cget -text] [.opa.body.dev.dvwf cget -text] [.opa.body.dev.dvwt cget -text]] {66.7 10 10}

  ## ------------------------------------------------------------ the wheel
  focus -force .opa.tb.aa; update
  event generate [ent L] <Button-4>; settle
  check {L7 the wheel over a field that was not clicked does nothing} [txt L] 0.15
  click_into L
  event generate [ent L] <Button-4>; settle
  set a [txt L]
  event generate [ent L] <Shift-Button-4>; settle
  set b [txt L]
  event generate [ent L] <Control-Button-5>; settle
  check {L8 after a click: a notch is 5 %, with Shift it doubles, with Ctrl it is one grid step} \
    [list $a $b [txt L]] {0.16 0.32 0.315}
  check {L9 the change column shows what the longer channel did to the current} \
    [regexp {^-[0-9.]+%$} [lindex [$tv item id -values] 2]] 1
  click_into id
  set before [txt id]
  set n0 $::opserver::S($::opa::A($id,srv),n)
  event generate [ent id] <Button-4>; settle
  check {L10 the wheel on a found quantity does nothing: no new value and no solve} \
    [list [txt id] [expr {$::opserver::S($::opa::A($id,srv),n) - $n0}]] [list $before 0]

  ## -------------------------------------------------------------- typing
  type_in vgs 0.85
  settle
  check {L11 a typed value is taken on Return} [list [txt vgs] [format %.3f [dict get [opa::inputs $id] vgs]]] {0.850 0.850}
  type_only vgs 0.95
  focus -force [ent L]; settle
  check {L11b a typed value is also taken when the focus leaves the field} \
    [list [txt vgs] [format %.3f [dict get [opa::inputs $id] vgs]]] {0.950 0.950}
  type_only vgs 1.2
  event generate [ent vgs] <Key-Escape>; settle
  check {L11c Escape drops what was typed} [list [txt vgs] [format %.3f [dict get [opa::inputs $id] vgs]]] {0.950 0.950}
  set e [ent vgs]
  focus -force $e; update
  $e delete 0 end; $e insert 0 0.8
  focus -force [ent L]; settle
  check {L11d text put into a field without a key press is taken as well} \
    [list [txt vgs] [format %.3f [dict get [opa::inputs $id] vgs]]] {0.800 0.800}
  type_in vgs 0.85; settle
  type_in vds abc
  check {L12 text that is no number is refused under the field's name on the window, and the field goes back} \
    [list [txt vds] $::opaw::W(.opa,status)] {0.900 {VDS: 'abc' is not a number}}

  ## -------------------------------------------- what is given, what is found
  .opa.env.ri invoke; settle
  set vg [txt vgs]
  check {L13 choosing ID makes the current the field to type into and VGS the found one, at the same point} \
    [list [[ent vgs] cget -state] [[ent id] cget -state] $vg] {readonly normal 0.850}
  .opa.env.dio invoke; settle
  check {L14 gate tied to drain: VDS follows VGS and cannot be typed into} \
    [list [[ent vds] cget -state] [expr {[txt vds] eq [txt vgs]}]] {readonly 1}
  set v1 [txt vgs]
  click_into id
  event generate [ent id] <Shift-Button-4>; settle
  check {L14b with the gate tied, more current moves the two voltages together} \
    [list [expr {[txt vgs] > $v1}] [expr {[txt vds] eq [txt vgs]}]] {1 1}
  .opa.env.dio invoke; settle
  .opa.env.rv invoke; settle

  ## --------------------------------------------------------------- the rows
  $tv selection set gm_id
  .opa.tb.add invoke; .opa.tb.up invoke; update
  check {L15 Add brings a computed row to the top rows and Up moves it one place} \
    [lrange [$tv children {}] 4 7] {vds gm_id vdsat headcalc}
  .opa.tb.del invoke; update
  check {L15b Delete sends it back under the computed rows} [lrange [$tv children {}] 5 7] {vdsat headcalc vgst}
  $tv selection set headcalc
  .opa.tb.up invoke
  check {L15c a heading is not a row to move} $::opaw::W(.opa,status) {select a row of the operating point first}

  set s0 [font configure OpaFont -size]
  .opa.tb.aa invoke
  check {L16 aA makes the text one size larger} [expr {abs([font configure OpaFont -size]) - abs($s0)}] 1

  .opa.tb.mark invoke; update
  check {L17 Mark makes the live values the reference: no change is left} [lindex [$tv item id -values] 2] {}
  .opa.tb.reset invoke; settle
  check {L18 Reset to sim puts the opening values back} [list [txt L] [txt vgs]] {0.15 0.900}
  type_only vgs 0.5
  .opa.tb.reset invoke; settle
  focus -force [ent L]; settle
  check {L18b Reset also drops a value that was typed and not yet taken} \
    [list [txt vgs] [format %.3f [dict get [opa::inputs $id] vgs]]] {0.900 0.900}

  ## ------------------------------------------- the window moves to another device
  set srv $::opa::A($id,srv)
  set guard $::opserver::S($srv,pid)
  xschem unselect_all
  xschem select instance M_BIAS
  set id2 [opaw::key]
  settle
  set gone 0
  for {set i 0} {$i < 60 && !$gone} {incr i} {
    set st {}
    catch { set f [open /proc/$guard/stat r]; set st [read $f]; close $f }
    if {![file exists /proc/$guard] || [regexp {\) Z } $st]} { set gone 1 } else { after 100 }
  }
  check {L20 opening on another transistor moves the window there and ends the analyzer before it} \
    [list [wm title $W] [opa::exists $id] $gone [opa::state $id2] $::opaw::W(.opa,diode) [[ent vds] cget -state]] \
    {{OP Analyzer - M_BIAS  nfet_01v8_lvt} 0 1 ready 1 readonly}
  set id $id2

  ## ---------------------------------------------------------------- closing
  set srv $::opa::A($id,srv)
  set guard $::opserver::S($srv,pid)
  destroy $W
  update
  set gone 0
  for {set i 0} {$i < 60 && !$gone} {incr i} {
    set st {}
    catch { set f [open /proc/$guard/stat r]; set st [read $f]; close $f }
    if {![file exists /proc/$guard] || [regexp {\) Z } $st]} { set gone 1 } else { after 100 }
  }
  check {L19 closing the window ends its analyzer and its ngspice} \
    [list [opa::exists $id] $gone [opaw::id]] {0 1 {}}
  check {L0 the rows this band skips by name are the rows it runs} [lrange $ran $l_from end-0] $L_ROWS
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
