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
## A solve may take seconds on a machine that is busy with other work: the
## analyzers of this suite wait long for one (see test_opa_engine.tcl).
set ::opa::solve_timeout_ms 60000

set W .opa
proc ent {name} { return $::opaw::W(.opa,entry,$name) }
proc txt {name} { return [[ent $name] get] }
## Wait until the analyzer is ready and idle; answers what opa::wait said
## (`ready`, or `failed`, `timeout`, `gone`), for a row to state.
proc settle {} { update; set r [opa::wait [opaw::id]]; update; return $r }
## Give a field the keyboard focus and wait until it has it. The focus is the
## window manager's to give, and on a busy machine it does not arrive within one
## `update`; the wheel and the typed keys act only in the field that has it. The
## wait ends as soon as the field has the focus (at once on a quiet machine),
## and lasts 5 s at most (issue 1919).
proc focus_on {e} {
  focus -force $e
  for {set i 0} {$i < 250 && [focus] ne $e} {incr i} { update; after 20 }
  update
}
proc click_into {name} { focus_on [ent $name] }
## Type a text into a field with real key events (it replaces what is there).
proc type_only {name text} {
  set e [ent $name]
  focus_on $e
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
foreach sec {tt ss} {
  puts $f ".lib $sec"
  foreach p {MC_MM_SWITCH=0 MC_PR_SWITCH=0 corner_factor=1 process_mc_factor=1 mismatch_factor=1} { puts $f ".param $p" }
  foreach inc [list continuous/parameters_fet_$sec.spice continuous/parameters_res_nom.spice continuous/parameters_cap_nom.spice \
                    continuous/models_global.spice continuous/models_fet/sky130_fd_pr__nfet_01v8_lvt.spice corners/$sec.spice] {
    puts $f ".include [file join $C $inc]"
  }
  puts $f ".endl"
}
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
set L_ROWS {L1 L2 L3 L4 L5 L6 L6b L7 L8 L9 L10 L11 L11b L11c L11d L12 L13p L13q L13a L13 L14 L14c L14b L15 L15b L15c L16 L17 L18 L18b Z1 Z2 Z3 Z3b Z4 Z4b Z5 Z6 Z7 Z7b Z8 Z9 Z10 Z11 Z12 Z12b Z12c Z13 Z14 ZS1 ZS2 ZS2b ZS3 ZS3b ZS3c ZS4 ZS4b ZS6 ZS6b ZS6c ZS7 ZS8 ZS5 C1 C1b A1 A2 A3 A3b A4 A5 A5b A6 A6b A7 A7c A8 A8c A8b A8d A9 A9b A10 A10b A11 A11c A11b A12 A13 A14 A14b A14c A14d A15 A15b A16 T1 T2 T2b T2f T2c T2d T2e T3 T3b T4 T5 CM1 CM2 CM3 CM4 CM5 CM6 CM7 CM8 T6 T6b A7b L20 T4b L19 T7}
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
    [list $pinned [lrange [$tv children {}] 0 8]] {0 {id gm vth gds vds vdsat headcalc dvgs_sigma vgst}}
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
  ## WHAT L13 AND L14b WAIT FOR (issue 1919). Both went red together in a run on
  ## a loaded machine, green alone, and neither said why: they read the window
  ## after `settle` and nothing of what the analyzer had answered. Choosing ID
  ## holds only when (a) the selector can be pressed, which is while the analyzer
  ## is ready, and (b) the solve it starts is answered. One that is not (no
  ## answer within the limit, or an ngspice that ended) makes opa::_solved put
  ## the inputs back to the last that solved, with VGS given, and start ngspice
  ## again: the window then reads as it did before the choice, which is what L13
  ## and L14b read that day. L13a states (a) and (b) by what answered: the same
  ## ngspice as before, with one more solve to its name. A red L13 or L14b now
  ## has its reason in the row above it.
  ##
  ## WHAT THE USER READS WHEN THE CHOICE IS NOT ANSWERED (item K2 of the second
  ## round of the 1915 batch; issue 1919, Open 2). The request is made too slow
  ## for its limit, the way row E12 of test_opa_engine does it. The window is
  ## back at VGS given, and its status line says so until the user's next
  ## change: the load and the solve that follow do not write over it (L13p). On
  ## the tree before, the line read "solved in ..." by the time the window was
  ## usable again.
  set srv12 $::opa::A($id,srv)
  set ::opa::A($id,pre_solve) {{shell sleep 2}}
  set ::opa::A($id,solve_timeout) 300
  .opa.env.ri invoke
  set ::opa::A($id,pre_solve) {}
  set ::opa::A($id,solve_timeout) $::opa::solve_timeout_ms
  set w12 [settle]
  check {L13p a choice of ID that ngspice does not answer: the window is back at VGS given at the point before, solved and live, and its status line still says that the inputs were put back} \
    [list $w12 [expr {$::opa::A($id,srv) ne $srv12}] $::opaw::W(.opa,drive) [[ent vgs] cget -state] [[ent id] cget -state] [txt vgs] \
          [expr {[lindex [$tv item id -values] 0] ne {}}] $::opaw::W(.opa,status)] \
    [list ready 1 v normal readonly 0.850 1 {that point could not be solved (no answer within 300 ms): inputs put back to the last point that solved}]
  type_in vgs 0.86; settle
  check {L13q the next value the user types takes that sentence off: the line is the new solve's own} \
    [list [txt vgs] [regexp {^solved in [0-9.]+ ms$} $::opaw::W(.opa,status)]] {0.860 1}
  type_in vgs 0.85; settle
  set pre13 [list [opa::state $id] [.opa.env.ri cget -state]]
  set srv13 $::opa::A($id,srv)
  set n13 $::opserver::S($srv13,n)
  .opa.env.ri invoke
  set w13 [settle]
  set vg [txt vgs]
  set ans13 [list [expr {$::opa::A($id,srv) eq $srv13}] \
                  [expr {[info exists ::opserver::S($srv13,n)] && $::opserver::S($srv13,n) > $n13}]]
  check {L13a ID could be chosen (the analyzer ready, its button live) and the solve that followed was answered by the ngspice that was running: nothing was put back} \
    [list $pre13 $w13 $ans13] {{ready normal} ready {1 1}}
  if {$ans13 ne {1 1}} { puts "note: L13a: the status line says: $::opaw::W(.opa,status)" }
  check {L13 choosing ID makes the current the field to type into and VGS the found one, at the same point} \
    [list [[ent vgs] cget -state] [[ent id] cget -state] $vg] {readonly normal 0.850}
  .opa.env.dio invoke; settle
  check {L14 gate tied to drain: VDS follows VGS and cannot be typed into} \
    [list [[ent vds] cget -state] [expr {[txt vds] eq [txt vgs]}]] {readonly 1}
  set v1 [txt vgs]
  click_into id
  ## (the wheel acts only in the field that has the focus, and only on a
  ## quantity the user sets: the two things L14b needs before the wheel turns)
  check {L14c before the wheel turns the ID field has the keyboard focus and ID is the given quantity} \
    [list [expr {[focus] eq [ent id]}] [dict get [opa::inputs $id] drive]] {1 i}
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
  check {L15b Delete sends it back under the computed rows} [lrange [$tv children {}] 5 8] {vdsat headcalc dvgs_sigma vgst}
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

  ## ------------------------------------------------------- the Design row
  ## A target (a row of the operating point and the value wanted there) and a
  ## knob (the input the tool changes to get it).
  proc dz {k} { return [dict get [opa::design [opaw::id]] $k] }
  check {Z1 the Design row is there and off: it names a target and a knob, and shows what the target's row holds} \
    [list $::opaw::W(.opa,dzon) [.opa.dz.target get] [.opa.dz.knob get] [[ent @target] cget -state] \
          [expr {[txt @target] ne {} && abs([txt @target] - [lindex [$tv item vdsat -values] 0]) < 1e-3}]] {0 vdsat W disabled 1}
  set w0 [txt W]
  .opa.dz.on invoke; settle
  check {Z2 ticking the box switches design mode on where the device stands: the knob's field is a found one, nothing moved} \
    [list [dz on] [dz target] [dz knob] [[ent W] cget -state] [expr {[txt W] eq $w0}] [[ent @target] cget -state] \
          [.opa.dz.res cget -text] [$tv item vdsat -tags]] {1 vdsat W readonly 1 normal met target}
  type_in @target 0.2; settle
  check {Z3 a typed target is taken on Return, and the knob is found: the row holds the target} \
    [list [txt @target] [expr {[txt W] ne $w0}] [lindex [$tv item vdsat -values] 0] [.opa.dz.res cget -text] \
          [regexp {^W = [0-9.]+ gives vdsat 0\.2  \([0-9]+ solves?, [0-9]+ ms\)$} $::opaw::W(.opa,status)]] {0.2 1 0.200 met 1}
  set w1 [txt W]
  type_in @target abc
  check {Z3b text that is no number is refused under the name `target`, and the field goes back} \
    [list [txt @target] $::opaw::W(.opa,status)] {0.2 {target: 'abc' is not a number}}
  click_into @target
  event generate [ent @target] <Button-4>; settle
  check {Z4 the wheel on the target's value moves it 10 mV, and the knob follows} \
    [list [txt @target] [expr {[txt W] ne $w1}] [lindex [$tv item vdsat -values] 0]] {0.21 1 0.210}
  event generate [ent @target] <Shift-Button-4>; settle
  set a [txt @target]
  event generate [ent @target] <Control-Button-5>; settle
  set b [txt @target]
  event generate [ent @target] <Shift-Button-5>; settle
  event generate [ent @target] <Control-Button-4>; settle
  check {Z4b with Shift a notch on the target is 100 mV, with Ctrl 1 mV} [list $a $b [txt @target]] {0.31 0.309 0.21}
  set w1 [txt W]
  click_into W
  set n0 $::opserver::S($::opa::A($id,srv),n)
  event generate [ent W] <Button-4>; settle
  check {Z5 the wheel on the knob's own field does nothing: the tool sets it} \
    [list [txt W] [expr {$::opserver::S($::opa::A($id,srv),n) - $n0}]] [list $w1 0]
  type_in @target 0.01; settle
  check {Z6 a target out of reach: the Design row and the target's row say so in the warning colour, with the nearest value} \
    [list [regexp {^not met: the nearest is 0\.[0-9]+$} [.opa.dz.res cget -text]] \
          [expr {[.opa.dz.res cget -foreground] eq [opaw::color accent]}] [$tv item vdsat -tags] \
          [regexp {^vdsat = 0\.01 is not reached with W between } $::opaw::W(.opa,status)]] {1 1 {target miss} 1}
  type_in @target 0.2; settle
  set wfound [txt W]
  ## right-click: a field as the knob, a row as the target
  check {Z7 right-click on a field offers it as the knob, and on a row offers it as the target} \
    [list [regexp {opaw::field_menu .opa L } [bind [ent L] <Button-3>]] [regexp {opaw::row_menu .opa } [bind $tv <Button-3>]] \
          [[opaw::field_menu_make .opa L] entrycget 0 -label] [[opaw::field_menu_make .opa id] entrycget 0 -state] \
          [[opaw::row_menu_make .opa gm_id] entrycget 0 -label]] \
    {1 1 {Use L as knob} disabled {Set gm/id as target}}
  [opaw::field_menu_make .opa L] invoke 0; settle
  check {Z7b a new knob: the one before keeps what was found for it and is the user's again; the target keeps its value} \
    [list [dz knob] [.opa.dz.knob get] [[ent L] cget -state] [[ent W] cget -state] [txt W] [txt @target] \
          [lindex [$tv item vdsat -values] 0]] [list L L readonly normal $wfound 0.2 0.200]
  opaw::use_as_knob .opa id
  check {Z8 an input the tool finds anyway is refused as the knob, in words} \
    [list [dz knob] [regexp {^ID cannot be the knob right now} $::opaw::W(.opa,status)]] {L 1}
  [opaw::row_menu_make .opa gm_id] invoke 0; settle
  check {Z9 a new target starts at the value its row holds, so nothing moves} \
    [list [dz target] [.opa.dz.target get] [expr {abs([txt @target] - [lindex [$tv item gm_id -values] 0]) < 0.02}] \
          [$tv item gm_id -tags] [$tv item vdsat -tags] [.opa.dz.res cget -text]] {gm_id gm/id 1 target {} met}
  ## the lists of the Design row
  .opa.dz.knob current [lsearch -exact [.opa.dz.knob cget -values] VGS]
  event generate .opa.dz.knob <<ComboboxSelected>>; settle
  ## (issue 2282: W*L, the width and the length together, stands after the sizes)
  check {Z10 the knob chosen from the list: VGS is offered while VGS is the one given, and its field becomes a found one} \
    [list [.opa.dz.knob cget -values] [dz knob] [[ent vgs] cget -state] [[ent L] cget -state]] \
    {{W L nf mult W*L VGS VDS} vgs readonly normal}
  .opa.env.ri invoke; settle
  check {Z11 while VGS is the knob, choosing ID as the given one is refused, and the selector goes back} \
    [list $::opaw::W(.opa,drive) [dict get [opa::inputs $id] drive] $::opaw::W(.opa,status)] \
    {v v {VGS is the knob of the Design row: choose another knob there first}}
  .opa.dz.target current [lsearch -exact [.opa.dz.target cget -values] gm]
  event generate .opa.dz.target <<ComboboxSelected>>; settle
  check {Z12 the target chosen from the list} [list [dz target] [$tv item gm -tags] [expr {[txt @target] ne {}}]] {gm target 1}
  ## Things done while a search is under way: what was asked for is what the
  ## Design row shows, also while it still waits for the search to end.
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  type_in @target [format %.6f [expr {2 * [dz value]}]]
  set ::opa::A($id,pre_solve) {}
  .opa.dz.target current [lsearch -exact [.opa.dz.target cget -values] gds]
  event generate .opa.dz.target <<ComboboxSelected>>; update
  set shown [list [.opa.dz.target get] [dz target] $::opaw::W(.opa,dzon) [[ent @target] cget -state] \
                  [[opaw::row_menu_make .opa id] entrycget 1 -label]]
  settle
  check {Z12b another target chosen during a search stays in the list while it waits, with its value field off, and is the target once the search has ended} \
    [list $shown [.opa.dz.target get] [dz target] [.opa.dz.res cget -text] [[ent @target] cget -state]] \
    {{gds gm 1 disabled {Design off}} gds gds met normal}
  ## a target of zero that is no voltage: the wheel says why it does nothing
  type_in @target 0; settle
  click_into @target
  event generate [ent @target] <Button-4>; settle
  check {Z12c the wheel on a target of zero that is no voltage says why it does nothing} \
    [list [txt @target] $::opaw::W(.opa,status)] {0 {target: a target of 0 has no step to take: type a value}}
  set vfound [txt vgs]
  .opa.dz.on invoke; settle
  check {Z13 unticking the box: the knob keeps its value and is the user's again; the target's field is off} \
    [list [dz on] [[ent vgs] cget -state] [txt vgs] [[ent @target] cget -state] [$tv item gm -tags] [.opa.dz.res cget -text]] \
    [list 0 normal $vfound disabled {} {}]
  ## Ticked and unticked again while a solve is under way: design mode stays off.
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  type_in vds 0.8
  set ::opa::A($id,pre_solve) {}
  .opa.dz.on invoke; update
  set mid [list $::opaw::W(.opa,dzon) [dz on] [opa::design_pending $id]]
  .opa.dz.on invoke; update
  set mid2 [list $::opaw::W(.opa,dzon) [opa::design_pending $id]]
  settle
  check {Z14 the box ticked during a solve stays ticked while the switch-on waits; unticked before the solve ends, design mode stays off} \
    [list $mid $mid2 $::opaw::W(.opa,dzon) [dz on] [[ent @target] cget -state]] {{1 0 {gds vgs}} {0 {}} 0 0 disabled}
  .opa.tb.reset invoke; settle

  ## ------------------------------------------- the Design row's Stop button
  ## Stop while a search is under way; Search after the user stopped one.
  ## (A product call that raises fails its row by name: zsafe.)
  proc zsafe {script} {
    if {[catch {uplevel 1 $script} r]} { return "RAISED: [lindex [split $r \n] 0]" }
    return $r
  }
  proc stopbtn {} { return [zsafe {list [.opa.dz.stop cget -text] [.opa.dz.stop cget -state]}] }
  proc stoptip {} { return [zsafe {opaw::tip_text .opa.dz.stop}] }
  set s_off [stopbtn]
  set t_off [stoptip]
  ## (another VDS: nothing a search before this one found is of use here)
  type_in vds 1.2; settle
  zsafe {opaw::use_as_knob .opa W}
  zsafe {opaw::set_as_target .opa vdsat}; settle
  check {ZS1 the Design row has a Stop button, between the knob and the verdict: it cannot be pressed while design mode is off, nor while the target is met} \
    [list $s_off [stopbtn] [dz how] [zsafe {expr {[dict get [grid info .opa.dz.stop] -column] == [dict get [grid info .opa.dz.knob] -column] + 1
                                                    && [dict get [grid info .opa.dz.res] -column] == [dict get [grid info .opa.dz.stop] -column] + 1}}]] \
    {{Stop disabled} {Stop disabled} met 1}
  ## A press of the button with the pointer.
  proc press_stop {} {
    zsafe {
      event generate .opa.dz.stop <Enter>
      event generate .opa.dz.stop <ButtonPress-1> -x 5 -y 5
      event generate .opa.dz.stop <ButtonRelease-1> -x 5 -y 5
    }
  }
  ## Wait until the moment after a stop in which Search cannot be pressed is over.
  proc past_guard {} {
    set ::zs_w 0
    after [expr {$::opaw::stop_guard_ms + 80}] {set ::zs_w 1}
    vwait ::zs_w
    update
  }
  set kv [opa::output_kind vdsat]
  ## A search whose first trial takes a second: the button can be pressed, and a
  ## press ends the search at once. Pressed twice, as a double click does.
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  set w_before [txt W]
  set v_before [dict get [opa::outputs $id] vdsat]
  type_in @target 0.12
  set ::opa::A($id,pre_solve) {}
  set mid [list [stopbtn] [dz how] [.opa.dz.res cget -text]]
  set t_run [stoptip]
  press_stop
  set one [list [stopbtn] [dz how]]
  press_stop
  set now [list [stopbtn] [dz how] [.opa.dz.res cget -text] \
             [expr {[.opa.dz.res cget -foreground] eq [opaw::color accent]}] [$tv item vdsat -tags] [opa::design_busy $id]]
  set t_halt [stoptip]
  settle
  check {ZS2 while a search is under way the button can be pressed, and a press ends the search at once: the Design row says stopped, in the colour of a target that is not met, and the button reads Search; the second press of a double click starts nothing} \
    [list $mid $one $now] \
    [list {{Stop normal} seeking {searching ...}} {{Search disabled} halt} \
          [list {Search disabled} halt "stopped: the nearest is [opa::target_text $kv $v_before]" 1 {target miss} 0]]
  past_guard
  check {ZS2b ... the knob stays where it stood (the one value known so far is the one it started from), it is still the tool's, the status line says what was asked for and what is there, and a moment later Search can be pressed} \
    [list [txt W] [[ent W] cget -state] [dz how] [stopbtn] $::opaw::W(.opa,status)] \
    [list $w_before readonly halt {Search normal} \
          "the search for vdsat = 0.12 was stopped before its first solve had answered: the nearest value known from before is [opa::target_text $kv $v_before], at W = 10"]
  ## Search, pressed with the pointer: the search runs to its end
  press_stop
  set mid [list [stopbtn] [dz how]]
  settle
  check {ZS3 Search, pressed with the pointer, looks for the target again: the button is Stop while that runs, and cannot be pressed once the search has ended by itself} \
    [list $mid [stopbtn] [expr {[dz how] in {met grid near}}] [regexp {^(not met: the nearest is|met|reached)} [.opa.dz.res cget -text]]] \
    {{{Stop normal} seeking} {Stop disabled} 1 1}
  ## Stopped before the first trial of a search has answered (another VDS, and
  ## that solve slow): the Design row has no value to name
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  set w_here [txt W]
  type_in vds 1.25
  set ::opa::A($id,pre_solve) {}
  press_stop
  set now [list [dz how] [.opa.dz.res cget -text] [expr {[.opa.dz.res cget -foreground] eq [opaw::color accent]}]]
  settle; past_guard
  check {ZS3b a search stopped before a solve of it has answered: the Design row says stopped, with no value, the knob stays, and the status line says why} \
    [list $now [txt W] [stopbtn] $::opaw::W(.opa,status)] \
    [list {halt stopped 1} $w_here {Search normal} \
          "the search for vdsat = 0.12 was stopped before its first solve had answered: W stays at $w_here"]
  ## A value typed as the target and not yet taken (no Return; a press of the
  ## button leaves the focus in the field) is what Search looks for
  type_only @target 0.2
  press_stop
  set mid [list [dz value] [dz how] [stopbtn]]
  settle
  check {ZS3c a target value that is typed and not yet taken is the one Search looks for} \
    [list $mid [expr {[dz how] in {met grid}}] [expr {abs([dz reached] - 0.2) < 0.005}] [txt @target] [expr {[txt W] ne $w_here}]] \
    {{0.2 seeking {Stop normal}} 1 1 0.2 1}
  ## A search stopped in the middle, by a press that comes from the event loop
  ## when its third trial has gone to ngspice (another VDS: a new search). By
  ## the time the press comes a later trial may be out: the rows read the count
  ## the press saw.
  zsafe {.opa.dz.on invoke}; settle
  type_in vds 1.0; settle
  set v0 [dict get [opa::outputs $id] id]
  set w_start [txt W]
  set ::zstop [dict create done 0]
  opa::listen $id [list apply {{id what} {
    if {$what ne {state} || [dict get $::zstop done] || $::opa::A($id,seek) eq {}} { return }
    if {[dict get $::opa::A($id,seek) n] >= 3} {
      dict set ::zstop done 1
      after 0 {
        dict set ::zstop pts [dict get $::opa::A([opaw::id],memo) pts]
        dict set ::zstop n [dict get $::opa::A([opaw::id],seek) n]
        dict set ::zstop btn [stopbtn]
        zsafe {.opa.dz.stop invoke}
      }
    }
  }}]
  zsafe {opa::design_on $id id W [expr {2 * $v0}]}
  settle
  set ::opa::A($id,listeners) [lrange $::opa::A($id,listeners) 0 0]
  ## the nearest of the points the search had at the press, worked out here
  set best {}
  if {[dict exists $::zstop pts]} {
    foreach p [dict get $::zstop pts] {
      lassign $p x y
      if {$y eq {}} { continue }
      if {$best eq {} || abs($y - 2 * $v0) < $bd} { set best $p; set bd [expr {abs($y - 2 * $v0)}] }
    }
  }
  set ki [opa::output_kind id]
  check {ZS4 a press in the middle of a search: the knob's field shows the nearest value found so far (not the one the search started from), the target's row the value there, and the Design row says which} \
    [zsafe {list [dict get $::zstop btn] [dz how] [expr {[dict get $::zstop n] >= 3 && [dz trials] == [dict get $::zstop n] - 1}] \
                 [expr {[llength $best] >= 2 && [lindex $best 0] != $w_start}] \
                 [expr {abs([txt W] - [lindex $best 0]) < 1e-9}] \
                 [expr {abs([dict get [opa::outputs $id] id] - [lindex $best 1]) < 1e-6 * [lindex $best 1]}] \
                 [expr {[lindex [$tv item id -values] 0] eq [opa::cell $id id now]}] [$tv item id -tags] \
                 [.opa.dz.res cget -text]}] \
    [list {Stop normal} halt 1 1 1 1 1 {target miss} "stopped: the nearest is [opa::target_text $ki [lindex $best 1]]"]
  check {ZS4b ... and the status line, with the value asked for, the number of solves, and the value and the width the stop left} \
    $::opaw::W(.opa,status) \
    [zsafe {format {the search for id = %s was stopped after %s solves: the nearest so far is %s, at W = %s} \
              [opa::target_text $ki [expr {2 * $v0}]] [expr {[dict get $::zstop n] - 1}] [opa::target_text $ki [lindex $best 1]] [txt W]}]
  ## A stop holds: an input changed afterwards is solved, and nothing is
  ## searched for until Search is pressed
  past_guard
  set w_halt [txt W]
  set n0 [dz trials]
  type_in vds 0.9; settle
  check {ZS6 after a stop a change of an input searches for nothing: the knob stays, the Design row says stopped with no value, the status line says that the search is stopped, and Search can be pressed} \
    [list [dz how] [opa::design_busy $id] [txt W] [dz trials] [.opa.dz.res cget -text] [stopbtn] $::opaw::W(.opa,status)] \
    [list halt 0 $w_halt $n0 stopped {Search normal} \
          "the search for id = [opa::target_text $ki [expr {2 * $v0}]] is stopped: W stays at $w_halt until Search is pressed or the target changes"]
  ## the knob that is the knob already, chosen again in its list (the list sends
  ## its event for that too): nothing is asked for
  .opa.dz.knob current [lsearch -exact [.opa.dz.knob cget -values] W]
  event generate .opa.dz.knob <<ComboboxSelected>>; settle
  check {ZS6b the knob that is the knob already, chosen again in its list after a stop, starts no search} \
    [list [dz how] [dz knob] [opa::design_busy $id] [txt W] [stopbtn]] [list halt W 0 $w_halt {Search normal}]
  ## the moment in which Search cannot be pressed does not outlast a clock that
  ## was set back, and the pointer coming onto the button draws it again
  set ::opaw::W(.opa,stop_ms) [expr {[clock milliseconds] + 3600000}]
  set b1 [zsafe {opaw::stop_button $id .opa}]
  .opa.dz.stop configure -state disabled
  event generate .opa.dz.stop <Enter>; update
  set b2 [stopbtn]
  event generate .opa.dz.stop <Leave>; update
  check {ZS6c a clock set back after a stop does not keep Search shut, and the button is drawn again when the pointer comes onto it (a button under the pointer reads active)} \
    [list $b1 $b2] {{Search normal} {Search active}}
  ## ... and while the models of another corner load, Search cannot be pressed
  $::opaw::W(.opa,corner) set ss
  event generate $::opaw::W(.opa,corner) <<ComboboxSelected>>; update
  set mid [list [opa::state $id] [stopbtn]]
  settle
  check {ZS7 while the models load after a stop the button cannot be pressed; when they have, the search is still stopped and Search can be pressed} \
    [list $mid [opa::state $id] [dz how] [txt W] [stopbtn]] [list {loading {Stop disabled}} ready halt $w_halt {Search normal}]
  ## Another target chosen while a search is under way (it waits for the solve),
  ## then the stop: the target that waits is switched on by itself, so the
  ## button does not offer a search for the old one
  ## (Search first, to its end: the stop below then has a value to name)
  press_stop; settle
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  zsafe {opa::set_target $id [expr {1.5 * [dz value]}]}
  set ::opa::A($id,pre_solve) {}
  set mid [list [stopbtn] [dz how]]
  .opa.dz.target current [lsearch -exact [.opa.dz.target cget -values] gm]
  event generate .opa.dz.target <<ComboboxSelected>>; update
  press_stop
  set now [list [opa::design_pending $id] [dz how] [expr {[dz reached] ne {}}] [.opa.dz.res cget -text] [stopbtn]]
  set w_halt [txt W]
  settle; past_guard
  check {ZS8 another target chosen in mid-search, then Stop: the Design row names no value of the old target although the stop left one, the button offers no search for it, and the new target is switched on where the knob stands} \
    [list $mid $now [dz target] [dz how] [txt W] [stopbtn]] \
    [list {{Stop normal} seeking} {{gm W} halt 1 stopped {Stop disabled}} gm met $w_halt {Stop disabled}]
  check {ZS5 the button's tip says what a press does in each of its three states} \
    [list $t_off $t_run $t_halt] \
    [list "Stop: ends a search for the knob while one is under way.\nNothing is being searched for right now." \
          "Stop the search that is under way.\nThe knob takes the nearest value found so far, and stays there until you press Search or change the target." \
          "Search again for the target, from where the knob stands now.\nUntil then nothing is searched for: the knob stays, whatever you change."]
  .opa.tb.reset invoke; settle

  ## ---------------------------------------------------------- the corner box
  set i0 [lindex [$tv item id -values] 0]
  $::opaw::W(.opa,corner) set ss
  event generate $::opaw::W(.opa,corner) <<ComboboxSelected>>; settle
  check {C1 choosing another corner in the corner box loads it: the slow corner carries less current, against the same reference} \
    [list [$::opaw::W(.opa,corner) cget -values] [dict get [opa::ctx $id] corner] [opa::state $id] \
          [regexp {^-[0-9.]+%$} [lindex [$tv item id -values] 2]] [expr {[lindex [$tv item id -values] 1] eq $i0}]] {{tt ss} ss ready 1 1}
  .opa.tb.reset invoke; settle
  check {C1b Reset to sim goes back to the opening corner} [list [dict get [opa::ctx $id] corner] [$::opaw::W(.opa,corner) get]] {tt tt}

  ## ------------------------------------------------------- Apply to sheet
  ## The bench's M_DUT is W=10 L=0.15 nf=1 mult=1 on the sheet. Nothing here is
  ## saved: the schematic is changed in memory and put back with its own undo,
  ## and xschem's autosave is parked so that no backup file is written beside
  ## the bench either.
  proc sheet {name} { return [string trim [opa::_tok [xschem getprop instance M_DUT] $name] "\"' "] }
  ## A product call for a row: its answer, or RAISED and the first line of the
  ## error, so that a product that raises fails the row it broke, by name.
  proc safe {script} {
    if {[catch {uplevel 1 $script} r]} { return "RAISED: [lindex [split $r \n] 0]" }
    return $r
  }
  proc wpause {ms} { set ::wpz 0; after $ms {set ::wpz 1}; vwait ::wpz }
  proc apply_now {} { safe {.opa.tb.apply invoke}; settle; return $::opaw::W(.opa,status) }
  ## Put the transistor back as the bench has it, however many steps of the
  ## schematic's undo that takes: a row that went wrong does not shift the rows
  ## after it. Returns the steps it took.
  proc sheet_back {} {
    set n 0
    while {$n < 8} {
      if {![catch {xschem getprop instance M_DUT} p] && $p eq $::props0} { break }
      xschem undo; update
      incr n
    }
    return $n
  }
  ## A row that cannot run here: said, and counted as one of the band's rows.
  proc skip_row {name why} { global ran; lappend ran $name; skip $name $why }
  set bench [file join $repo sky130A xschem_libs sky130_tests_ase tb_ft_test schematic tb_ft_test.sch]
  set bak [file join [file dirname $bench] tb_ft_test~.sch]
  set ab_had [info exists ::autosave_backup]
  if {$ab_had} { set ab0 $::autosave_backup }
  set ::autosave_backup 0
  set props0 [xschem getprop instance M_DUT]
  set ::heard {}
  check {A1 Apply to sheet with nothing changed writes nothing and says so} \
    [safe {list [apply_now] [sheet W] [sheet L] [xschem get modified]}] \
    [list {Apply to sheet: M_DUT already has these sizes.} 10 0.15 0]
  type_in W 4; settle
  type_in L 0.5; settle
  set mod0 [xschem get modified]
  set st [apply_now]
  check {A2 with W and L changed in the window, Apply to sheet writes both to the transistor on the schematic and leaves the counts alone; the schematic is now modified; the status line says what was written and what it was, and the CIW the same at more length} \
    [safe {list [sheet W] [sheet L] [sheet nf] [sheet mult] $mod0 [xschem get modified] $st [lindex $::heard end]}] \
    [list 4 0.5 1 1 0 1 {M_DUT on the sheet: W 10 -> 4, L 0.15 -> 0.5. One undo there (u) takes it back.} \
          {OP Analyzer: M_DUT on the sheet now has W = 4 (was 10), L = 0.5 (was 0.15). One undo there (u) takes it back; run the simulation again to see it there.}]
  check {A3 a second Apply finds the sheet already there} [apply_now] {Apply to sheet: M_DUT already has these sizes.}
  type_in vds 0.5; settle
  check {A3b the bias is no property of the transistor: with VDS changed in the window as well there is still nothing to write} \
    [apply_now] {Apply to sheet: M_DUT already has these sizes.}
  xschem undo; update
  check {A4 the two sizes were ONE step of the schematic's undo: one undo puts both back} \
    [safe {list [sheet W] [sheet L]}] {10 0.15}
  set st [apply_now]
  check {A5 ...and Apply compares with what the sheet holds NOW, not with what the window remembers: after that undo it writes the two sizes again (the sheet's 10 and 0.15 are values the window opened on)} \
    [safe {list [sheet W] [sheet L] $st}] {4 0.5 {M_DUT on the sheet: W 10 -> 4, L 0.15 -> 0.5. One undo there (u) takes it back.}}
  ## a value the window itself wrote is one it has seen: the next change goes over it
  type_in W 6; settle
  set st [apply_now]
  set got [sheet W]
  ## (and once more, over a value that only this window's own write put there)
  type_in W 7; settle
  set st7 [apply_now]
  set got7 [sheet W]
  xschem undo; update
  xschem undo; update
  xschem undo; update
  check {A5b Apply, another change, Apply again, and again: a size the window wrote before is written over without a question, and each Apply is one undo step of its own} \
    [safe {list $got $st $got7 $st7 [sheet W] [sheet L]}] \
    {6 {M_DUT on the sheet: W 4 -> 6. One undo there (u) takes it back.} 7 {M_DUT on the sheet: W 6 -> 7. One undo there (u) takes it back.} 10 0.15}
  sheet_back; .opa.tb.reset invoke; settle

  ## what is typed in a field and not yet taken is part of what the window shows
  type_only W 6
  set st [apply_now]
  check {A6 a size that is typed and not yet taken (no Return, the focus still in the field) is taken by Apply to sheet and written} \
    [safe {list [sheet W] [txt W] [dict get [opa::inputs $id] W] $st}] \
    {6 6 6 {M_DUT on the sheet: W 10 -> 6. One undo there (u) takes it back.}}
  xschem undo; update
  type_only L wide
  set st [apply_now]
  check {A6b ...and a typed text that is no number stops it: nothing is written, and the status line says which field and why} \
    [safe {list [sheet W] [sheet L] $st}] {10 0.15 {Apply to sheet: nothing was written. L: 'wide' is not a number}}
  sheet_back; .opa.tb.reset invoke; settle

  ## a solve under way: Apply waits for it, and a second press meanwhile is not a second write
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  type_in W 7
  after 150 {catch {.opa.tb.apply invoke}}
  set st [apply_now]
  set ::opa::A($id,pre_solve) {}
  set w7 [sheet W]
  xschem undo; update
  check {A7 pressed while the change is still being solved, Apply to sheet waits for the solve and then writes; pressed again during that wait it does nothing more: one write, one undo step} \
    [safe {list $w7 $st [sheet W]}] {7 {M_DUT on the sheet: W 10 -> 7. One undo there (u) takes it back.} 10}
  sheet_back; .opa.tb.reset invoke; settle
  ## ...but not for ever: a solve that outlasts the wait is said, nothing is
  ## written, and the next press, once it has ended, writes
  set wait0 $::opaw::apply_wait_ms
  set ::opaw::apply_wait_ms 1000
  set ::opa::A($id,pre_solve) {{shell sleep 3}}
  type_in W 7
  safe {.opa.tb.apply invoke}
  set st1 $::opaw::W(.opa,status)
  set w1 [sheet W]
  set ::opa::A($id,pre_solve) {}
  set ::opaw::apply_wait_ms $wait0
  settle
  set st2 [apply_now]
  set w2 [sheet W]
  check {A7c a solve that has not ended when the wait runs out: Apply to sheet says so and writes nothing; pressed again when the solve has ended, it writes} \
    [safe {list $st1 $w1 $st2 $w2}] \
    {{Apply to sheet: nothing was written. The solve has not ended after 1 s: press it again when it has.} 10 {M_DUT on the sheet: W 10 -> 7. One undo there (u) takes it back.} 7}
  sheet_back; .opa.tb.reset invoke; settle

  ## a knob that design mode found is a size like any other
  opaw::set_as_target .opa vdsat; settle
  opaw::use_as_knob .opa L; settle
  set e [ent @target]
  focus -force $e; update
  ## (at this bias vdsat grows with the channel's length: 0.25 needs a longer one)
  $e delete 0 end; $e insert 0 0.25
  event generate $e <Key-Return>; settle
  set foundL [txt L]
  set st [apply_now]
  check {A8 a size that design mode found is written like one that was typed: the knob L, on the grid; a target that is met is not mentioned} \
    [safe {list [expr {$foundL > 0.15}] [expr {abs($foundL / 0.005 - round($foundL / 0.005)) < 1e-6}] [sheet L] [sheet W] $st}] \
    [list 1 1 $foundL 10 "M_DUT on the sheet: L 0.15 -> $foundL. One undo there (u) takes it back."]
  xschem undo; update
  ## a typed target that is refused stops Apply as a typed size does
  type_only @target abc
  set st [apply_now]
  check {A8c a text typed into the target's field that is no number stops Apply to sheet too: nothing is written} \
    [safe {list $st [sheet L]}] {{Apply to sheet: nothing was written. target: 'abc' is not a number} 0.15}
  ## a target the knob cannot reach (vdsat grows with the length, and not to
  ## 5 V): the size written is the end of the knob's range
  $e delete 0 end; $e insert 0 5
  event generate $e <Key-Return>; settle
  set miss [lindex [opaw::design_verdict $id] 1]
  set st [apply_now]
  check {A8b with the Design target not met, Apply to sheet writes the knob where the search ended and says the target is not met: these sizes do not give the value asked for} \
    [safe {list $miss [expr {[sheet L] eq [txt L]}] [regexp {^M_DUT on the sheet: L 0\.15 -> [0-9.]+\. One undo there \(u\) takes it back\. Design: vdsat not met: the nearest is [0-9.]+\.$} $st]}] \
    {1 1 1}
  xschem undo; update
  .opa.dz.on invoke; settle
  sheet_back; .opa.tb.reset invoke; settle
  ## Stop pressed while Apply to sheet waits for the search: nothing is written
  ## (the size the stop leaves is one the user has not seen yet), and Apply
  ## pressed again writes what the window then shows
  type_in vds 1.3; settle
  safe {opaw::use_as_knob .opa W}
  safe {opaw::set_as_target .opa id}; settle
  set i1 [dict get [opa::outputs $id] id]
  set ::zstop [dict create done 0]
  opa::listen $id [list apply {{id what} {
    if {$what ne {state} || [dict get $::zstop done] || $::opa::A($id,seek) eq {}} { return }
    if {[dict get $::opa::A($id,seek) n] >= 3} {
      dict set ::zstop done 1
      after 0 { safe {.opa.dz.stop invoke} }
    }
  }}]
  safe {opa::set_target $id [expr {2 * $i1}]}
  set st [apply_now]
  set ::opa::A($id,listeners) [lrange $::opa::A($id,listeners) 0 0]
  set got [list [dict get $::zstop done] [dz how] [sheet W] [expr {[txt W] ne {10}}] $st]
  set st2 [apply_now]
  set got2 [list [expr {[sheet W] eq [txt W]}] \
              [regexp {^M_DUT on the sheet: W 10 -> [0-9.]+\. One undo there \(u\) takes it back\. Design: id stopped: the nearest is [0-9.]+[a-z]?\.$} $st2]]
  xschem undo; update
  check {A8d Stop pressed while Apply to sheet waits for the search calls the Apply off: nothing is written and the sentence says so; Apply pressed again writes the knob the stop left, and says that the search was stopped} \
    [safe {list $got $got2}] \
    {{1 halt 10 1 {Apply to sheet: nothing was written. The search was stopped while Apply waited for it: press Apply to sheet again to write what the window shows now.}} {1 1}}
  .opa.dz.on invoke; settle
  sheet_back; .opa.tb.reset invoke; settle

  ## refusals: another schematic on screen; the same file in another window
  type_in W 6; settle
  set other [file join $scratch other.sch]
  set f [open $other w]
  puts $f "v {xschem version=3.4.6 file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}"
  close $f
  set tabs0 [xschem get ntabs]
  xschem new_schematic create .opx2 {} $other
  update
  set refused [apply_now]
  ## ...and the bench itself loaded into that second window
  set rc2 [catch {xschem load $bench} e2]
  update
  set win2 [xschem get current_win_path]
  set same2 [expr {[file tail [xschem get schname]] eq {tb_ft_test.sch} && $win2 ne {.drw}}]
  set refused2 [apply_now]
  set w2 [safe {sheet W}]
  ## (the suite runs with tabs: the second schematic is a tab. It is closed
  ## unasked, from the first one: were Apply to write into it, it would hold a
  ## change, and closing it by itself would put a question on the screen)
  xschem new_schematic switch .drw
  update
  catch {xschem new_schematic destroy_all force}
  update
  check {A9 with another xschem window active (another sheet in a second tab, as a waveform viewer is) Apply to sheet writes nothing, and says which sheet is active, which sheet the device is on, and to click into that one} \
    [safe {list [regexp {^Apply to sheet: another xschem window is the active one right now \(([^;]+); a waveform viewer is one too\), not the schematic M_DUT was read from \(tb_ft_test\.sch\): click into that schematic, then Apply to sheet$} $refused -> onscreen] \
          [expr {[info exists onscreen] && $onscreen ne {tb_ft_test.sch}}] [sheet W] \
          [expr {[xschem get ntabs] == $tabs0}] [xschem get current_win_path]}] {1 1 10 1 .drw}
  if {!$same2} {
    skip_row A9b "the bench could not be loaded into a second schematic tab here (rc $rc2: $e2)"
  } else {
    check {A9b with the same file in front in ANOTHER schematic tab, Apply to sheet writes nothing there either and says so: the device was read from the first window} \
      [safe {list $refused2 $w2 [sheet W]}] \
      [list {Apply to sheet: the schematic window in front is not the one M_DUT was read from, though it shows the same file: go back to that window, then Apply to sheet} 10 10]
  }

  ## a size the sheet writes as a NAME: the plan, and the button on such a sheet
  set plan [safe {opa::sheet_plan $id {W wn L 0.15 nf 1 mult 1}}]
  check {A10 a size the sheet writes as a NAME is never replaced by a number: it is listed as kept, with the name, and nothing else is to be written} \
    $plan {changes {} was {} kept {W wn} foreign {} held {}}
  xschem setprop instance M_DUT W wn
  set st1 [apply_now]
  type_in L 0.5; settle
  set st2 [apply_now]
  set got [list [sheet W] [sheet L]]
  xschem undo; update
  xschem undo; update
  check {A10b ...by the button: with W a name on the sheet and another value in the window, nothing is written and the sentence says to change that name's value; with L changed as well, L is written and W is named as left} \
    [safe {list $st1 $st2 $got [sheet W] [sheet L]}] \
    [list {Apply to sheet: nothing was written. W is 'wn' on the sheet, a name, and was left: change that name's value instead.} \
          {M_DUT on the sheet: L 0.15 -> 0.5. One undo there (u) takes it back. W is 'wn' on the sheet, a name, and was left.} \
          {wn 0.5} 10 0.15]
  sheet_back; .opa.tb.reset invoke; settle

  ## the sheet edited after the window read it: Apply must not undo that edit
  ## without a word. The first press says what it would write over; a second
  ## press on the same edit writes (after opa::foreign_wait_ms, so that two
  ## presses in a row are one).
  set fw0 $::opa::foreign_wait_ms
  set ::opa::foreign_wait_ms 100000
  type_in L 0.5; settle
  xschem setprop instance M_DUT W 12
  set st [apply_now]
  set st1b [apply_now]
  set got [list [sheet W] [sheet L]]
  set ::opa::foreign_wait_ms 0
  set st2 [apply_now]
  set got2 [list [sheet W] [sheet L]]
  set ::opa::foreign_wait_ms $fw0
  set steps [sheet_back]
  check {A11 a size that was edited on the schematic after the window read it, and that the window would write over, stops Apply to sheet: nothing is written, the sentence names the size, both values and the way on; pressed again at once it says the same} \
    [safe {list $st $st1b $got}] \
    [list {Apply to sheet: the sheet was changed after this window read it (W is 12 on the sheet and 10 here): press Apply to sheet again to write over it} \
          {Apply to sheet: the sheet was changed after this window read it (W is 12 on the sheet and 10 here): press Apply to sheet again to write over it} {12 0.15}]
  check {A11c ...and a second press, later, writes over it and says what it wrote over: one more step of the undo, after the edit's own} \
    [safe {list $st2 $got2 $steps}] {{M_DUT on the sheet: W 12 -> 10, L 0.15 -> 0.5. One undo there (u) takes it back.} {10 0.5} 2}
  sheet_back; .opa.tb.reset invoke; settle
  ## ...and an edit that put there what the window holds is nothing to write
  ## over; the window has then seen that value, and its next change goes over it
  type_in L 0.5; settle
  type_in W 12; settle
  xschem setprop instance M_DUT W 12
  set st [apply_now]
  set got [list [sheet W] [sheet L]]
  type_in W 30; settle
  set st3 [apply_now]
  set got3 [sheet W]
  sheet_back
  check {A11b ...but a size the sheet already holds at the window's value is not written and stops nothing: the other size is written; and that value is then one the window has seen, so the next change of the size is written over it without a question} \
    [safe {list $st $got $st3 $got3 [sheet W] [sheet L]}] \
    {{M_DUT on the sheet: L 0.15 -> 0.5. One undo there (u) takes it back.} {12 0.5} {M_DUT on the sheet: W 12 -> 30. One undo there (u) takes it back.} 30 10 0.15}
  sheet_back; .opa.tb.reset invoke; settle

  ## the transistor gone; the schematic read only
  type_in W 6; settle
  xschem unselect_all
  xschem select instance M_DUT
  xschem delete
  update
  set st [apply_now]
  xschem undo; update
  xschem unselect_all
  check {A12 with the transistor deleted from the sheet Apply to sheet says that it is gone, in its own words} \
    [safe {list [regexp {^Apply to sheet: M_DUT is no longer the \S+ this window opened on$} $st] [sheet W]}] {1 10}
  xschem set readonly 1
  set st [apply_now]
  xschem set readonly 0
  check {A13 on a schematic that is read only the sheet is not changed and Apply to sheet says that the schematic did not take it} \
    [safe {list [regexp {^Apply to sheet: the schematic did not take the change: } $st] [sheet W]}] {1 10}
  sheet_back; .opa.tb.reset invoke; settle

  ## A size the schematic's own rules correct on the way in. The window's limit
  ## is the same one, so the engine is given the size directly here.
  dict set ::opa::A($id,in) W 0.2
  set ::heard {}
  set st [apply_now]
  set again [apply_now]
  set got [list [sheet W] [dict get [opa::inputs $id] W] [txt W]]
  xschem undo; update
  check {A14 a size the schematic's own limit corrects is reported as the sheet holds it, in the CIW and on the status line (where the sentence stays: the size is solved again before it is written there); the window takes that value, and a second Apply finds nothing more to write} \
    [safe {list $got $st [lindex $::heard 0] $again}] \
    [list {0.42 0.42 0.42} {M_DUT on the sheet: W 10 -> 0.42 (the schematic's limit). One undo there (u) takes it back.} {OP Analyzer: M_DUT on the sheet now has W = 0.42 (the schematic's limit) (was 10). One undo there (u) takes it back; run the simulation again to see it there.} \
          {Apply to sheet: M_DUT already has these sizes.}]
  sheet_back; .opa.tb.reset invoke; settle
  ## ...and a limit of the schematic that the window cannot take (it is off the
  ## window's grid): the size is written once, and not again on every Apply.
  ## The schematic's limit is narrowed here after the window read its own.
  rename devlim::spec devlim::spec_opa_suite
  proc devlim::spec {cell model} { return [dict create rules {{W 0.42 5.003 nf} {L 0.15 20.2 {}}}] }
  type_in W 8; settle
  set ::heard {}
  apply_now
  set s2 [apply_now]
  set s3 [apply_now]
  set got [list [sheet W] [txt W]]
  rename devlim::spec {}
  rename devlim::spec_opa_suite devlim::spec
  xschem undo; update
  check {A14b a size the schematic's limit keeps at a value the window cannot take is written once: the sentence says what the sheet holds and what the window holds, the next Apply writes nothing and says why, and one undo takes it all back} \
    [safe {list $got [lindex $::heard 0] $s2 $s3 [sheet W]}] \
    [list {5.003 5.005} {OP Analyzer: M_DUT on the sheet now has W = 5.003 (the schematic's limit; the window holds 5.005) (was 10). One undo there (u) takes it back; run the simulation again to see it there.} \
          {Apply to sheet: nothing was written. W stays 5.003 on the sheet, the schematic's limit for the 5.005 here.} \
          {Apply to sheet: nothing was written. W stays 5.003 on the sheet, the schematic's limit for the 5.005 here.} 10]
  sheet_back; .opa.tb.reset invoke; settle
  ## a typed size the models have no device for: the engine puts it back, and
  ## Apply, which took the text, says that it is not what was written. The PDK's limits
  ## keep a width inside the model bins since issue 1788 (the whole width, not one finger,
  ## is what the simulator picks the bin on), so W = 1500 no longer gets as far as a solve
  ## by itself: the window's own limit on W is opened for this row.
  set a14c_limits [dict get $::opa::A([opaw::id],ctx) limits]
  dict set ::opa::A([opaw::id],ctx) limits W {0.42 {} nf total}
  type_in nf 2; settle
  type_only W 1500
  set st [apply_now]
  set got [list [sheet W] [sheet nf] [txt W]]
  dict set ::opa::A([opaw::id],ctx) limits $a14c_limits
  xschem undo; update
  check {A14c a size that Apply took from its field and that could not be solved (the models have no device of that size) is put back, and the sentence says so beside what was written} \
    [safe {list $got $st}] \
    {{10 2 10} {M_DUT on the sheet: nf 1 -> 2. One undo there (u) takes it back. W = 1500 could not be solved and is 10 again.}}
  sheet_back; .opa.tb.reset invoke; settle
  ## the solve Apply waited for found no operating point
  type_in L 0.5; settle
  type_only temp -300
  ## (a solve that does not converge takes seconds, and many more on a machine
  ## that is busy: Apply waits here as long as this suite lets a solve take)
  set wait14 $::opaw::apply_wait_ms
  set ::opaw::apply_wait_ms $::opa::solve_timeout_ms
  set st [apply_now]
  set ::opaw::apply_wait_ms $wait14
  set got [sheet L]
  sheet_back
  check {A14d with no operating point at the inputs Apply to sheet took, the sizes are written and the sentence says that the window has no numbers for them, and why} \
    [safe {list $got [regexp {^M_DUT on the sheet: L 0\.15 -> 0\.5\. One undo there \(u\) takes it back\. No operating point with these inputs \(.+\)\.$} $st]}] {0.5 1}
  sheet_back; .opa.tb.reset invoke; settle
  type_in W 1005.005; settle
  set st [apply_now]
  set again [apply_now]
  set got [list [txt W] [sheet W]]
  xschem undo; update
  check {A15 a size of seven figures is shown, solved and written with all of them, so a second Apply has nothing to write} \
    [safe {list $got $st $again}] \
    {{1005.005 1005.005} {M_DUT on the sheet: W 10 -> 1005.005. One undo there (u) takes it back.} {Apply to sheet: M_DUT already has these sizes.}}
  sheet_back; .opa.tb.reset invoke; settle
  ## a size the instance does not write itself is the symbol's default
  xschem setprop instance M_DUT mult
  set left [sheet mult]
  type_in mult 2; settle
  set st [apply_now]
  set got [sheet mult]
  sheet_back
  check {A15b a size the instance leaves to its symbol counts at the symbol's default: with mult taken off the instance and 2 in the window, Apply to sheet writes it, as a change from 1} \
    [safe {list $left $st $got [sheet mult]}] {{} {M_DUT on the sheet: mult 1 -> 2. One undo there (u) takes it back.} 2 1}
  sheet_back; .opa.tb.reset invoke; settle
  ## The park, measured on one edit of this run's own: a width no other run
  ## writes must not turn up in the backup beside the bench. (Other suites load
  ## this bench too, so the file's time says nothing about this run.)
  xschem setprop instance M_DUT W 11.111
  set inbak 0
  if {[file exists $bak]} {
    set fh [open $bak r]
    set inbak [regexp {W=11\.111} [read $fh]]
    close $fh
  }
  xschem undo; update
  check {A16 after all of that the transistor on the sheet is as it was, and an edit made here does not reach the autosave backup beside the bench} \
    [safe {list [expr {[xschem getprop instance M_DUT] eq $props0}] $inbak}] {1 0}

  ## ------------------------------------------------------------------ tips
  ## The pointer rests on a control and its tip comes up beside it; it goes when
  ## the pointer leaves, on a click, a key and a turn of the wheel. The rows
  ## move the real pointer; the wait is shortened for them.
  set delay0 $::opaw::tip_delay
  set ::opaw::tip_delay 150
  proc descendants {w} {
    set r {}
    foreach c [winfo children $w] { lappend r $c; lappend r {*}[descendants $c] }
    return $r
  }
  ## {viewable clear-of-its-control side on-screen} of the tip that is up for
  ## this control, or none
  proc tip_state {wdg} {
    set b $::opaw::tip_win
    if {[opaw::tip_now] ne $wdg || ![winfo exists $b]} { return none }
    update idletasks
    set bx1 [winfo rootx $b]; set by1 [winfo rooty $b]
    set bx2 [expr {$bx1 + [winfo width $b]}]; set by2 [expr {$by1 + [winfo height $b]}]
    set wx1 [winfo rootx $wdg]; set wy1 [winfo rooty $wdg]
    set wx2 [expr {$wx1 + [winfo width $wdg]}]; set wy2 [expr {$wy1 + [winfo height $wdg]}]
    set clear [expr {$bx2 <= $wx1 || $bx1 >= $wx2 || $by2 <= $wy1 || $by1 >= $wy2}]
    set side [expr {$by1 >= $wy2 ? {below} : ($by2 <= $wy1 ? {above} : {beside})}]
    set on [expr {$bx1 >= 0 && $by1 >= 0 && $bx2 <= [winfo screenwidth .] && $by2 <= [winfo screenheight .]}]
    return [list [winfo viewable $b] $clear $side $on]
  }
  proc park {} { event generate .opa.info <Motion> -warp 1 -x 300 -y 4; update; wpause 60 }
  proc rest_on {wdg} { event generate $wdg <Motion> -warp 1 -x 4 -y 4; update }
  raise .opa; update
  set controls {}
  set missing {}
  foreach wdg [descendants .opa] {
    if {[winfo class $wdg] in {Button Entry Checkbutton Radiobutton TCombobox Treeview Canvas TButton TEntry TCheckbutton TRadiobutton Spinbox Listbox Scale Menubutton}} {
      lappend controls $wdg
      if {![opaw::has_tip $wdg] || [opaw::tip_text $wdg] eq {}} { lappend missing $wdg }
    }
  }
  check {T1 every control of the window that takes input has a tip (they are found by walking the window for the classes of such controls; a scrollbar has none): the buttons, the fields, the boxes, the lists, the operating point, the picture and the status line} \
    [safe {list $missing [expr {{.opa.tb.apply} in $controls && [ent W] in $controls && {.opa.body.op.tv} in $controls && {.opa.status} in $controls}]}] {{} 1}
  set bad {}
  foreach wdg $controls {
    park
    rest_on $wdg
    set early [tip_state $wdg]
    wpause 400
    set st [tip_state $wdg]
    park
    set after [tip_state $wdg]
    ## the operating point's tip is taller than the room above the Design row
    ## (opaw::tip_under names what stands there): it stands beside the window
    set sides {below above}
    if {[info exists ::opaw::W(tipunder,$wdg)]} { set sides {beside} }
    if {$early ne {none} || [lrange $st 0 1] ne {1 1} || [lindex $st 2] ni $sides || [lindex $st 3] != 1
        || $after ne {none} || [winfo exists $::opaw::tip_win]} {
      lappend bad "$wdg: at once {$early}, rested {$st}, after leaving {$after}"
    }
  }
  check {T2 by the pointer itself, on every one of them: nothing at once, the tip after the pointer has rested, on the screen, under or above its control (beside the window for the operating point, whose tip is taller than the room above the Design row) and wholly outside the control's own rectangle, and gone when the pointer leaves} \
    $bad {}
  set gone {}
  foreach {what script} {
    wheel { event generate $e <Button-4> }
    mwheel { event generate $e <MouseWheel> -delta 120 }
    key   { event generate $e <Key-Up> }
    typed { event generate $e <Key> -keysym 7 }
    click { event generate $e <ButtonPress-1> -x 4 -y 4; event generate $e <ButtonRelease-1> -x 4 -y 4 }
  } {
    set e [ent W]
    park
    focus -force $e; update
    set w0 [dict get [opa::inputs $id] W]
    rest_on $e
    wpause 400
    set up [expr {[opaw::tip_now] eq $e}]
    eval $script
    update
    lappend gone [list $what $up [opaw::tip_now] [expr {$what in {wheel mwheel key} ? [dict get [opa::inputs $id] W] > $w0 : {-}}]]
    event generate $e <Key-Escape>; update
    settle
  }
  park
  check {T2b the tip goes when the wheel turns (as a button of the pointer, and as a wheel event) or an arrow key steps the field (and the field is still stepped), on a typed digit and on a click: it does not lie over the numbers the user is watching} \
    $gone {{wheel 1 {} 1} {mwheel 1 {} 1} {key 1 {} 1} {typed 1 {} -} {click 1 {} -}}
  .opa.tb.reset invoke; settle
  ## a tip does not stay for as long as the pointer rests
  set linger0 $::opaw::tip_linger
  set ::opaw::tip_linger 1500
  park
  rest_on .opa.body.op.tv
  wpause 500
  set up1 [opaw::tip_now]
  wpause 1800
  set up2 [opaw::tip_now]
  park
  set ::opaw::tip_linger $linger0
  check {T2f a tip goes by itself after a while though the pointer still rests on its control: the tip of the operating point does not lie over the row under it while the numbers are read} \
    [list $up1 $up2] {.opa.body.op.tv {}}
  check {T2c where a tip goes: under its control; above it where the screen has no room below; moved left where it would run off the right edge; under it when neither side has room} \
    [safe {list [safe {opaw::tip_place 100 100 80 20 200 40 1920 1080}] [safe {opaw::tip_place 100 1050 80 20 200 40 1920 1080}] \
          [safe {opaw::tip_place 1850 100 60 20 200 40 1920 1080}] [safe {opaw::tip_place 10 10 80 20 200 40 300 60}]}] \
    {{100 123 below} {100 1007 above} {1720 123 below} {10 33 below}}
  ## ...on the screen: the window at the foot of the screen, the status line on its last pixels
  set geo0 [wm geometry .opa]
  wm geometry .opa +200+[expr {[winfo screenheight .] - [winfo height .opa] - 30}]
  update; wpause 300; update
  set low [expr {[winfo rooty .opa.status] + [winfo height .opa.status] + 30 > [winfo screenheight .]}]
  park
  rest_on .opa.status
  wpause 400
  set st [tip_state .opa.status]
  park
  regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} $geo0 -> gx gy
  wm geometry .opa +$gx+$gy
  update; wpause 300; update
  if {!$low} {
    skip_row T2d "the window manager did not put the window at the foot of the screen"
  } else {
    check {T2d with the window at the foot of the screen the status line's tip is above it, on the screen, and still outside it} $st {1 1 above 1}
  }
  ## the tip is in the window's own font
  proc tip_height {wdg} {
    park; rest_on $wdg; wpause 400
    set h [expr {[winfo exists $::opaw::tip_win] ? [winfo reqheight $::opaw::tip_win.l] : 0}]
    set f [expr {[winfo exists $::opaw::tip_win] ? [$::opaw::tip_win.l cget -font] : {}}]
    park
    return [list $h $f]
  }
  lassign [tip_height .opa.tb.mark] h1 f1
  for {set i 0} {$i < 6} {incr i} { opaw::font_step 1 }
  update
  lassign [tip_height .opa.tb.mark] h2 f2
  for {set i 0} {$i < 6} {incr i} { opaw::font_step -1 }
  update
  check {T2e the tips are in the window's font and grow with the aA button} [safe {list $f1 [expr {$h1 > 0 && $h2 > $h1 + 5}]}] {OpaFont 1}
  check {T3 what the tips say: Apply to sheet names the transistor it would write to; a field's says how to set it, and for a size that 4u is read as 4} \
    [safe {list [opaw::tip_text .opa.tb.apply] [opaw::tip_text [ent W]]}] \
    [list "Write the sizes shown here to M_DUT on the schematic.\nOne undo there (u) takes it back." \
          "W, in the sheet's unit (a size typed as 4u is read as 4).\nType a value and press Return, or click here and turn the wheel (Shift: fast, Ctrl: fine)."]
  set how "Type a value and press Return, or click here and turn the wheel (Shift: fast, Ctrl: fine)."
  set t_off [opaw::tip_text [ent @target]]
  .opa.dz.on invoke; settle
  set t_on [opaw::tip_text [ent @target]]
  .opa.dz.on invoke; settle
  check {T3b ...and the other fields in their own words: a count, a voltage, the temperature; the target's value while the Design row is off, and while it is on} \
    [safe {list [opaw::tip_text [ent nf]] [opaw::tip_text [ent vgs]] [opaw::tip_text [ent temp]] $t_off $t_on}] \
    [list "nf, a whole number.\n$how" "VGS, in volts.\n$how" "The temperature, in degrees Celsius.\n$how" \
          {The value the target row would start from. Tick Target to set it.} \
          "The value wanted for the target row.\nType it and press Return, or click here and turn the wheel (Shift: fast, Ctrl: fine)."]
  set t_id [opaw::tip_text [ent id]]
  set t_knob [expr {[catch {opaw::use_as_knob .opa W; .opa.dz.on invoke; settle}] ? {RAISED} : [opaw::tip_text [ent W]]}]
  ## VGS, the given one of the two, as the knob: ID cannot be made the given one then
  set t_other [expr {[catch {opaw::use_as_knob .opa vgs; settle}] ? {RAISED} : [opaw::tip_text [ent id]]}]
  check {T4 a field the tool finds says so instead: ID while VGS is given; a size that is the knob of the Design row; and ID while VGS is that knob, where the way out is another knob and not the selector} \
    [safe {list $t_id $t_knob $t_other}] \
    [list {ID is found from VGS. Select it on the left to set it.} \
          "W is the knob of the Design row: the tool finds it.\nUntick Target to set it yourself." \
          "ID is found from VGS, and VGS is the knob of the Design row.\nChoose another knob there to set ID yourself."]
  .opa.dz.on invoke; settle
  .opa.tb.reset invoke; settle
  ## the tip must not have taken the field's own bindings: typed text is still
  ## taken when the focus leaves, and the wheel still steps
  type_only vds 0.7
  focus -force [ent L]; settle
  set took [txt vds]
  click_into vds
  event generate [ent vds] <Button-4>; settle
  check {T5 the tip took nothing from the field: text typed into it is still taken when the focus leaves it, the wheel still steps it, and a size typed in metres is read as the sheet writes it, with a word in the status line} \
    [safe {list $took [expr {[txt vds] > 0.7}] \
          [expr {[catch {type_in W 4u; settle}] ? {RAISED} : [txt W]}] $::opaw::W(.opa,status)}] \
    [list 0.700 1 4 {W: 4u is read as 4, the sheet's sizes being in microns}]
  .opa.tb.reset invoke; settle
  set ::opaw::tip_delay $delay0

  ## ----------------------------------------------------------- the commands
  ## op_analyze and op_design ask the schematic for the device as the window
  ## does and run an analyzer of their own; the window's is not touched.
  proc win_state {} {
    set id [opaw::id]
    return [list [opa::inputs $id] [lmap n $::opaw::W(.opa,fields) {txt $n}] [dict get [opa::design $id] on] \
                 $::opaw::W(.opa,drive) $::opaw::W(.opa,diode) [dict get [opa::ctx $id] corner]]
  }
  set win0 [win_state]
  set top0 {}
  foreach r [opa::rows $id] { if {[lindex $r 1] eq {top}} { lappend top0 [lindex $r 0] } }
  set ::heard {}
  set r1 [safe {op_analyze M_DUT id=4u output=vgs,vdsat,gm}]
  set said1 $::heard
  set a [safe {op_analyze M_DUT id=4u output=vgs,vdsat,gm quiet=1}]
  check {CM1 op_analyze names the device, sets what is given and answers the rows asked for: it prints them in the CIW and returns nothing, so the CIW shows the lines and no dict under them; with quiet=1 it prints nothing and returns the dict. With ID given, VGS is the found one} \
    [safe {list $r1 [llength $said1] [llength $::heard] \
          [regexp {^op_analyze M_DUT: W=10 L=0.15 nf=1 mult=1 VGS=0\.[0-9]+ VDS=0\.900 VBS=0 ID=4\.00u T=27\.0$} [lindex $said1 0]] \
          [regexp {^  vgs = 0\.[0-9]+   vdsat = 0\.[0-9]+   gm = [0-9.]+u$} [lindex $said1 1]] \
          [safe {dict get $a inst}] [safe {dict keys [dict get $a outputs]}] [safe {format %.3g [dict get $a inputs id]}] [safe {dict get $a inputs drive}] \
          [safe {expr {[dict get $a outputs vgs] > 0.3 && [dict get $a outputs vgs] < 0.9}}]}] \
    [list {} 2 2 1 1 M_DUT {vgs vdsat gm} 4e-06 i 1]
  xschem unselect_all
  xschem select instance M_DUT
  set ::heard {}
  set b [safe {op_analyze W=4u output=gm quiet=1}]
  xschem unselect_all
  catch {op_analyze id=4u} none
  check {CM2 with no name the selected transistor is taken; a size typed in metres is read as the sheet writes it and the answer says so; with nothing selected the command says what to do, with the usage under it} \
    [safe {list [safe {dict get $b inst}] [safe {dict get $b inputs W}] [safe {dict get $b notes}] [safe {expr {[dict get $b outputs gm] > 0}}] [llength $::heard] \
          [lindex [split $none \n] 0] [expr {[lindex [split $none \n] 1] eq [opa::cmd_usage analyze]}]}] \
    [list M_DUT 4 {{W: 4u is read as 4, the sheet's sizes being in microns}} 1 0 \
          {name the transistor, or select one on the schematic first} 1]
  ## the open window's list changed: the command's rows are not the window's
  set lastrow [lindex $top0 end]
  opa::row_delete $id $lastrow
  set c [safe {op_analyze M_DUT quiet=1}]
  opa::row_add $id $lastrow
  set top1 {}
  foreach r [opa::rows $id] { if {[lindex $r 1] eq {top}} { lappend top1 [lindex $r 0] } }
  check {CM3 with no output= the rows are the summary list a window opens with, whatever an open window's list has become meanwhile} \
    [safe {list [safe {dict keys [dict get $c outputs]}] [expr {$top1 eq $top0}]}] [list $top0 1]
  set ::heard {}
  set r4 [safe {op_design M_DUT measure=vdsat target=250m knob=id}]
  set said4 $::heard
  set d [safe {op_design M_DUT measure=vdsat target=250m knob=id quiet=1}]
  check {CM4 op_design finds the knob: the current that gives a vdsat of 250 mV, with ID made the given one of VGS and ID for it; it prints the search's sentence under the device's line and returns nothing, or with quiet=1 the dict} \
    [safe {list $r4 [regexp {^op_design M_DUT: } [lindex $said4 0]] [regexp {^  ID = [0-9.]+[a-z]* gives vdsat 0\.25} [lindex $said4 1]] \
          [safe {dict get $d design target}] [safe {dict get $d design knob}] [safe {dict get $d design how}] [safe {format %.3f [dict get $d design reached]}] \
          [safe {dict get $d inputs drive}] [safe {expr {[dict get $d design value] == [dict get $d inputs id]}}]}] \
    {{} 1 1 vdsat id met 0.250 i 1}
  set errs {}
  foreach cmd {{op_analyze M_DUT vgs=0.7 id=4u} {op_analyze M_DUT foo=3} {op_analyze NOPE} {op_design M_DUT measure=vdsat knob=id}
               {op_analyze M_DUT output=nosuchrow} {op_design M_DUT measure=vdsat target=250m knob=id id=4u} {op_analyze M_DUT W=wide}} {
    catch $cmd e
    lappend errs [lindex [split $e \n] 0]
  }
  check {CM5 a request that cannot be met is refused in a sentence: both of VGS and ID given, a name that is no input, a name that is no instance, a design with no target, a row the device has not, a knob that is also given, a value that is no number} \
    $errs [list {vgs and id are both given: one of them is found from the other} \
                {foo is not an input of this device (its inputs: W, L, nf, mult, vgs, vds, vbs, id, temp, corner, diode)} \
                {there is no instance named NOPE} \
                {op_design needs measure=<row> target=<value> knob=<input>; target is missing} \
                {the operating point has no row named nosuchrow} \
                {ID is the knob: it is found, so it cannot be given as well} \
                {W: 'wide' is not a number}]
  ## the commands keep their analyzer for the next one on the same device
  set kid [lindex $::opa::cmd_kept 1]
  set kpid [safe {set ::opserver::S($::opa::A($kid,srv),pid)}]
  safe {op_analyze M_DUT vgs=0.8 quiet=1}
  set same [safe {expr {[lindex $::opa::cmd_kept 1] eq $kid && $::opserver::S($::opa::A($kid,srv),pid) == $kpid}}]
  xschem setprop instance M_DUT W 12
  safe {op_analyze M_DUT quiet=1}
  set kid2 [lindex $::opa::cmd_kept 1]
  set fresh [expr {$kid2 ne $kid && ![opa::exists $kid]}]
  set wnow [safe {dict get [op_analyze M_DUT quiet=1] inputs W}]
  xschem undo; update
  opa::cmd_forget
  check {CM6 the next command on the same device finds the analyzer of the one before, with its ngspice still running; a device that has changed on the sheet gets a new one, which reads the new size; and opa::cmd_forget ends it} \
    [safe {list $same $fresh $wnow [opa::exists $kid2] $::opa::cmd_kept [sheet W]}] {1 1 12 0 {} 10}
  ## a key pressed twice: the second command starts while the first waits
  set ::heard {}
  set ::second NOTRUN
  set ::third NOTRUN
  set ::fourth NOTRUN
  after 1 {set ::second [safe {op_analyze M_DUT vgs=0.7}]}
  after 2 {set ::third [safe {op_design M_DUT measure=vdsat target=250m knob=id}]}
  after 3 {set ::fourth [safe {op_analyze M_DUT vgs=0.7 quiet=1}]}
  set first [safe {op_analyze M_DUT vgs=0.8 output=id quiet=1}]
  wpause 50
  check {CM7 a command that starts while another one waits for its solve is not run: typed or on a key it says so in the CIW, once however often the key is pressed, and is no error; with quiet=1, the form a script uses, it is an error and not an empty answer; the first answers for its own inputs} \
    [safe {list $::second $::third $::fourth $::heard [safe {dict get $first inputs vgs}] $::opa::cmd_busy}] \
    [list {} {} {RAISED: the command before this one is still running: this one was not run} \
          {{op_analyze: the command before this one is still running: this one was not run}} 0.8 0]
  opa::cmd_forget
  check {CM8 none of these commands touched the open window: its inputs, its fields, the Design row and the environment are as they were} \
    [safe {expr {[win_state] eq $win0}}] 1

  ## ------------------------------------- the analyzer stopped, and loading
  ## The window's ngspice is ended and cannot be started again: the fields'
  ## tips and Apply to sheet say that, not that something is under way.
  type_in W 5; settle
  set exe0 [dict get [opa::ctx $id] exe]
  dict set ::opa::A($id,ctx) exe /nonexistent/ngspice
  catch {exec kill $::opserver::S($::opa::A($id,srv),pid)}
  wpause 500; update
  type_in L 0.4
  for {set i 0} {$i < 60 && [opa::state $id] ne {failed}} {incr i} { wpause 200; update }
  set st_failed [opa::state $id]
  set btnF [safe {list [.opa.dz.stop cget -text] [.opa.dz.stop cget -state]}]
  set tipW [opaw::tip_text [ent W]]
  set tipT [opaw::tip_text [ent @target]]
  set tipA [opaw::tip_text .opa.tb.apply]
  set stA [apply_now]
  dict set ::opa::A($id,ctx) exe $exe0
  safe {.opa.tb.reset invoke}
  set st_load [opa::state $id]
  set btnL [safe {list [.opa.dz.stop cget -text] [.opa.dz.stop cget -state]}]
  set tipWl [opaw::tip_text [ent W]]
  set tipAl [opaw::tip_text .opa.tb.apply]
  safe {.opa.tb.apply invoke}
  set stL $::opaw::W(.opa,status)
  settle
  check {T6 with the analyzer stopped, a field's tip and the Apply to sheet button say so and name the way out, and Apply to sheet writes nothing; while the models load the tips say that, and the button pressed then says it and writes nothing; Reset to sim starts the analyzer again} \
    [safe {list $st_failed $tipW $tipT $tipA [regexp {^Apply to sheet: the analyzer has stopped \(.+\): there is no solved device to write$} $stA] [sheet W] \
          $st_load $tipWl $tipAl $stL [opa::state $id]}] \
    [list failed "W: the analyzer has stopped (the status line says why).\nReset to sim starts it again." \
          "The target's value: the analyzer has stopped (the status line says why).\nReset to sim starts it again." \
          "Apply to sheet: the analyzer has stopped, so there is no solved device to write.\nReset to sim starts it again." 1 10 \
          loading {W: the models are loading.} {Apply to sheet: the models are loading. It writes when they have.} \
          {Apply to sheet: the models are loading: Apply to sheet when they have} ready]
  check {T6b with the analyzer stopped, and while the models load with no search to come, the Design row's button cannot be pressed} \
    [list $btnF $btnL] {{Stop disabled} {Stop disabled}}
  if {$ab_had} { set ::autosave_backup $ab0 } else { unset -nocomplain ::autosave_backup }

  ## ------------------------------------------- the window moves to another device
  ## ...while Apply to sheet waits for a solve of the device it is on: that
  ## Apply is over, and nothing of it reaches the sheet or the new device.
  set srv $::opa::A($id,srv)
  set guard $::opserver::S($srv,pid)
  set ::opa::A($id,pre_solve) {{shell sleep 1}}
  type_in W 7
  set ::id2 {}
  after 200 {xschem unselect_all; xschem select instance M_BIAS; set ::id2 [opaw::key]}
  safe {.opa.tb.apply invoke}
  set moved_status $::opaw::W(.opa,status)
  settle
  set id2 $::id2
  check {A7b the window moved to another transistor while Apply to sheet waited for a solve: nothing is written to the first one, and the new device's status line carries no word of that Apply} \
    [safe {list [sheet W] [regexp {Apply to sheet} $moved_status] [expr {$id2 ne {} && $id2 eq [opaw::id]}]}] {10 0 1}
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
  check {T4b on a transistor whose gate is tied to its drain the tip of VDS says that it follows VGS} \
    [safe {opaw::tip_text [ent vds]}] {VDS follows VGS: the gate is tied to the drain.}

  ## ---------------------------------------------------------------- closing
  ## (with a tip up: it must go with the window)
  set ::opaw::tip_delay 150
  park
  rest_on .opa.tb.mark
  wpause 400
  set tip_up [opaw::tip_now]
  set ::opaw::tip_delay $delay0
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
  check {T7 a tip that is up when the window is closed goes with it} \
    [safe {list $tip_up [winfo exists $::opaw::tip_win] [opaw::tip_now]}] {.opa.tb.mark 0 {}}
  check {L0 the rows this band skips by name are the rows it runs} [lrange $ran $l_from end-0] $L_ROWS
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"; exit 0
} else { puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
