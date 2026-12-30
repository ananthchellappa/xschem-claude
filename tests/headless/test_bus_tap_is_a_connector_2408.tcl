# issue 2408: a bus tap is a connector, not a connection (chksave::connectivity_findings in
# src/xschem.tcl; traverse_node_hash() and tap_pins_count() in src/node_hash.c).
#
# Neither end of a tap counts as a pin of the nets it stands on, in File > Check and Save and
# in the `open net` and `undriven node` lines of a netlist run, so that the two say one thing
# of a sheet. A tap that taps nothing has two lines of its own.
#   T2408-A*  the shapes the wish came from: a bus of eight tapped for five, the same with the
#             bus stopping short of the tap, the unused bits tapped to a no-connect
#   T2408-B*  further shapes: a tap whose tapped end leads nowhere, a tap to a vector of
#             resistors, a bus that only inputs are on, a bus that only a tap is on
#   T2408-G*  Check and Save and the netlist run name the same bits
#   T2408-M*  the messages of a netlist run are, line for line, those of the code before this
#             issue where no pin stands alone beside a tap (fixtures/bus_bits_2407/gold)
#   T2408-N*  every netlist of every sheet that holds a tap, in five formats, is byte for byte
#             the one the code before this issue wrote (fixtures/bus_bits_2407/gold)
#   T2408-C*  a click on a tap's line selects the tap
#   T2408-D*  the report (display arm only)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_bus_tap_is_a_connector_2408
#
# The golden netlists and messages were written by the code before this issue from the sheets
# of fixtures/bus_bits_2407: T2408_GOLD_OUT=<folder> makes this suite write those of the build
# under test there and compare nothing.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch bustap2408]
set F [file normalize [file join [file dirname [info script]] fixtures bus_bits_2407]]
set GOLD [file join $F gold]
# the fixtures' own symbols are looked up beside them (the plain name: a script's own global)
set XSCHEM_LIBRARY_PATH "$F:$XSCHEM_LIBRARY_PATH"
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]
set FORMATS {spice verilog vhdl spectre tedax}
set SHAPES {tap label detached noconn noconn_scalar rail rail_ok tap_open tap_res tap_in tap_two_in tap_only}
# the sheets where no pin stands alone beside a tap: a netlist run says what it said
set QUIET {label noconn tap_only}

# a script's answer, or `ERR: <message>` where it raised
proc safe {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR: $r" }
  return $r
}
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
# the findings of Check and Save on fixture sheet $sheet as the report writes them, without
# the lines about widths (issue 2409 has its own suite)
proc found {sheet} {
  global F
  xschem load $F/$sheet.sch
  set fs [safe {chksave::run}]
  if {[string match {ERR: *} $fs]} { return $fs }
  set r {}
  foreach d $fs {
    if {[string first {: width mismatch: } [dict get $d text]] >= 0} continue
    lappend r "[string toupper [dict get $d sev]]: [dict get $d text]"
  }
  return $r
}
# The netlist of fixture sheet $sheet in format $type and the messages of that run, the
# fixtures' folder written <F> in both.
proc netlist_of {sheet type} {
  global D F
  xschem load $F/$sheet.sch
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_type $type
  xschem set netlist_name ${sheet}_$type.net
  set msg [xschem netlist -messages]
  xschem set netlist_type spice
  set t [get $D/sim/${sheet}_$type.net]
  return [list [string map [list $F <F>] $t] [string map [list $F <F>] $msg]]
}
# the lines a SPICE netlist run says of the top sheet $sheet itself, sorted, without the
# lines about widths
proc said {sheet} {
  set on 0 ; set r {}
  foreach l [split [lindex [netlist_of $sheet spice] 1] \n] {
    if {[string match {-----------*} $l]} { set on [string match "*/$sheet.sch" $l] ; continue }
    if {$on && $l ne {} && [string first {: width mismatch: } $l] < 0} { lappend r $l }
  }
  return [lsort $r]
}
# the nets those lines call open or undriven, without the unnamed ones
proc said_bits {sheet} {
  set r {}
  foreach l [said $sheet] {
    if {[regexp {^(?:Warning: open net|Error: undriven node): ([^#].*)$} $l -> n]} { lappend r $n }
  }
  return [lsort $r]
}
# the nets the lines of Check and Save name as left alone, bit for bit
proc alone_bits {sheet} {
  global F
  xschem load $F/$sheet.sch
  set r {}
  foreach d [safe {chksave::connectivity_findings}] {
    if {[catch {dict get $d net} n]} continue
    lappend r {*}[split [lindex [split [xschem expandlabel $n]] 0] ,]
  }
  return [lsort $r]
}
proc each {prefix names} { return [lmap n $names {string cat $prefix $n}] }

# ---- the golden files: written, not compared, when T2408_GOLD_OUT names a folder
if {[info exists ::env(T2408_GOLD_OUT)]} {
  file mkdir $::env(T2408_GOLD_OUT)
  foreach s $SHAPES {
    foreach t $FORMATS { put [file join $::env(T2408_GOLD_OUT) ${s}_$t.net] [lindex [netlist_of $s $t] 0] }
  }
  foreach s $QUIET {
    set m {}
    foreach t $FORMATS { append m "## $t\n[lindex [netlist_of $s $t] 1]\n" }
    put [file join $::env(T2408_GOLD_OUT) $s.msg] $m
  }
  puts "T2408_GOLD_OUT: the netlists of [llength $SHAPES] sheets in [llength $FORMATS] formats and the messages of [llength $QUIET] written to $::env(T2408_GOLD_OUT)"
  exit 0
}

# ---- A: the shapes the wish came from
set OUT3 {WARNING: Output D[7:5] of xadc drives nothing (net T[7:5])}
check {T2408-A1 a bus of eight, a tap that takes five to a load: ONE warning, for the three output bits that drive nothing, as on the same sheet wired by name} \
  [list [found tap] [found label]] [list [list $OUT3] [list $OUT3]]
check {T2408-A2 a netlist run of that sheet calls T[5], T[6] and T[7] open, as on the sheet wired by name (it said nothing)} \
  [list [said tap] [said label]] [list [each {Warning: open net: } {T[5] T[6] T[7]}] [each {Warning: open net: } {T[5] T[6] T[7]}]]
check {T2408-A3 the bus stops short of the tap and the load is wired to the tap's bus end: the load's five inputs are not driven on this sheet, all eight outputs drive nothing, and the tap has its two warnings: its tapped end connects to nothing, its bus end is on an unnamed net (ruling R508: the tap keeps that warning beside the width row of the load's pin, which issue 2409 says)} \
  [found detached] [list \
    {WARNING: Output D[7:0] of xadc drives nothing (net T[7:0])} \
    {WARNING: Input T[4:0] of xload is not driven on this sheet} \
    {WARNING: Bus tap ltap: its tapped end connects to nothing} \
    {WARNING: Bus tap ltap: its bus end is on an unnamed net}]
check {T2408-A5 a tap on a net with no name between two pins of one bit: the tap's warning of its bus end, and no other row} \
  [found tap_unnamed_one] [list {WARNING: Bus tap ltap: its bus end is on an unnamed net}]
check {T2408-A4 a netlist run of that sheet: the unnamed net of the load's inputs is undriven (it was not said), the eight outputs and the tapped end of the tap are open as they were} \
  [said detached] [lsort [concat [list {Error: undriven node: #net1} {Warning: open net: #net1[4:0]}] \
    [each {Warning: open net: } {T[0] T[1] T[2] T[3] T[4] T[5] T[6] T[7]}]]]
check {T2408-A5 the three unused bits tapped to a no-connect of three: nothing is said, by Check and Save and by a netlist run} \
  [list [found noconn] [said noconn]] {{} {}}

# ---- B: further shapes
check {T2408-B1 a tap on a named bus whose tapped end leads nowhere: the tap has its line, and the eight outputs drive nothing; a netlist run calls all eight open} \
  [list [found tap_open] [said tap_open]] [list \
    [list {WARNING: Output D[7:0] of xadc drives nothing (net T[7:0])} {WARNING: Bus tap ltap: its tapped end connects to nothing}] \
    [each {Warning: open net: } {T[0] T[1] T[2] T[3] T[4] T[5] T[6] T[7]}]]
check {T2408-B2 a tap that takes T[7:6] to a vector of two resistors: the six other outputs drive nothing; a netlist run calls those six open} \
  [list [found tap_res] [said tap_res]] [list \
    [list {WARNING: Output D[5:0] of xadc drives nothing (net T[5:0])}] \
    [each {Warning: open net: } {T[0] T[1] T[2] T[3] T[4] T[5]}]]
check {T2408-B3 a bus that no pin drives, tapped to a load: the load's inputs are not driven on this sheet (a warning); a netlist run calls the five bits undriven (it said nothing)} \
  [list [found tap_in] [said tap_in]] [list \
    [list {WARNING: Input T[4:0] of xload is not driven on this sheet (net U[4:0])}] \
    [each {Error: undriven node: } {U[0] U[1] U[2] U[3] U[4]}]]
check {T2408-B4 the same bus tapped to two loads: every bit has two connections and Check and Save says nothing; a netlist run calls the five bits undriven, as it does without taps} \
  [list [found tap_two_in] [said tap_two_in]] [list {} [each {Error: undriven node: } {U[0] U[1] U[2] U[3] U[4]}]]
check {T2408-B5 a bus that only a tap is on: the tap's line, and no line about a pin} \
  [found tap_only] [list {WARNING: Bus tap ltap: its tapped end connects to nothing}]

# ---- G: one verdict
set g {}
foreach s {tap label tap_open tap_res tap_in} { lappend g [expr {[alone_bits $s] eq [said_bits $s] && [llength [said_bits $s]] > 0}] }
check {T2408-G1 on five sheets the bits Check and Save names as left alone are the nets a netlist run calls open or undriven, bit for bit, and there is at least one} \
  $g {1 1 1 1 1}

# ---- M: the messages of a netlist run where no pin stands alone beside a tap
foreach s $QUIET {
  set want {}
  catch {set want [get [file join $GOLD $s.msg]]}
  set got {}
  foreach t $FORMATS { append got "## $t\n[lindex [netlist_of $s $t] 1]\n" }
  check "T2408-M1 sheet $s: the messages of a netlist run in five formats are, line for line, those of the code before this issue ([llength [split $want \n]] lines)" \
    [list [expr {[llength [split $want \n]] > 10}] [expr {$got eq $want}]] {1 1}
}

# ---- N: every byte of every netlist of the sheets that hold a tap
foreach s {tap detached noconn noconn_scalar tap_open tap_res tap_in tap_two_in tap_only} {
  set bad {} ; set n 0
  foreach t $FORMATS {
    set want {}
    catch {set want [get [file join $GOLD ${s}_$t.net]]}
    if {[string length $want] > 50} { incr n }
    if {[lindex [netlist_of $s $t] 0] ne $want} { lappend bad $t }
  }
  check "T2408-N1 sheet $s: the netlist in five formats is, byte for byte, the one written before this issue" [list $n $bad] {5 {}}
}

# ---- C: a click on a tap's line
set sel {}
foreach {sheet want} {detached {Bus tap ltap: its tapped end connects to nothing} tap_unnamed_one {Bus tap ltap: its bus end is on an unnamed net}} {
  xschem load $F/$sheet.sch
  set got NOROW
  foreach d [safe {chksave::run}] {
    if {![catch {dict get $d text} t] && $t eq $want} {
      xschem unselect_all ; safe {chksave::show $d} ; set got [list [dict get $d sev] [list {*}[xschem selected_set]]]
    }
  }
  lappend sel $got
}
xschem unselect_all
check {T2408-C1 the tap's two lines are warnings, and a click on either selects the tap} $sel {{warning ltap} {warning ltap}}

# ---- D: on a display
if {$display} {
  wm geometry . {}
  file copy -force $F/detached.sch $D/detached.sch
  xschem load $D/detached.sch
  focus -force .drw ; update
  xschem instance {devices/res.sym} 1200 0 0 0 {name=R79 value=1k}
  set st [catch {check_and_save} fs] ; update
  if {$st} { set fs {} }
  set txt {}
  catch {set txt [.chksave.t get 1.0 end]}
  check {T2408-D1 File > Check and Save on a display: the report holds the tap's two lines and the load's line as WARNING lines, and the sheet is saved} \
    [list $st [winfo exists .chksave] \
          [regexp -all -line {^WARNING: Bus tap ltap: its (tapped end connects to nothing|bus end is on an unnamed net)$} $txt] \
          [regexp -all -line {^WARNING: Input T\[4:0\] of xload is not driven on this sheet$} $txt] \
          [xschem get modified] [regexp {name=R79 } [get $D/detached.sch]]] {0 1 2 1 0 1}
  set k 0 ; set tag {}
  foreach d $fs {
    if {[dict get $d text] eq {Bus tap ltap: its tapped end connects to nothing}} { set tag f$k }
    incr k
  }
  xschem unselect_all
  catch {eval [.chksave.t tag bind $tag <Button-1>]}
  check {T2408-D2 a click on the tap's line in the report selects the tap} [list {*}[xschem selected_set]] ltap
  xschem unselect_all
  catch {destroy .chksave} ; update
} else {
  puts "skip: T2408-D1, T2408-D2 -- 2 rows need a display (the report of Check and Save); the armed spelling is: tests/headless/run_suites.sh test_bus_tap_is_a_connector_2408"
}

set floor [expr {$display ? 27 : 25}]
if {$npass + $fail < $floor} {
  puts "FAIL: T2408-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
