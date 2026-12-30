# issue 2409: a width mismatch is an error, and a no-connect waives by width
# (erc_width_mismatch(), erc_noconn() and noconn_waives_nothing() in src/netlist.c;
# tap_pins_count() in src/node_hash.c; chksave::run and chksave::connectivity_findings in
# src/xschem.tcl).
#
# Right are only a net as wide as the pin takes and, on a vector instance, a net as wide as
# the pin itself. Everything else is an `Error:` line of the netlister and an ERROR row of
# File > Check and Save. A no-connect waives the nets it sits on only when it is as wide as
# they are; one of another width waives nothing and is said. The rule's sentences on vector
# instances and bus pins, word for word and in the other formats, are in
# test_width_mismatch_2401.tcl.
#   E2409-R*  a pin of five bits on a rail: said, with the cure `5*LO`; written `5*LO`: silent
#   E2409-U*  a pin that is wider than the unnamed net it is on
#   E2409-K*  the no-connect: of the net's width, of another width on a named net and on an
#             unnamed one, in the tEDAx netlist, of a width that is not known
#   E2409-G*  Check and Save and the netlist run name the same nets as left alone
#   E2409-X*  the `Error:` line is not counted among the netlister's errors: `xschem netlist`
#             answers what it answered
#   E2409-M*  the messages of a netlist run are, line for line, those of the code before the
#             three issues where no width is wrong (fixtures/bus_bits_2407/gold)
#   E2409-N*  every netlist of the sheets of this suite, in five formats, is byte for byte the
#             one the code before the three issues wrote (fixtures/bus_bits_2407/gold)
#   E2409-C*  a click on a width row selects its instance
#   E2409-D*  the report, the Netlist button and the ERC window (display arm only)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_width_is_an_error_2409
#
# The golden netlists and messages were written by the code before the three issues from the
# sheets of fixtures/bus_bits_2407: E2409_GOLD_OUT=<folder> makes this suite write those of
# the build under test there and compare nothing.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch width2409]
set F [file normalize [file join [file dirname [info script]] fixtures bus_bits_2407]]
set GOLD [file join $F gold]
# the fixtures' own symbols are looked up beside them (the plain name: a script's own global)
set XSCHEM_LIBRARY_PATH "$F:$XSCHEM_LIBRARY_PATH"
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]
set FORMATS {spice verilog vhdl spectre tedax}
set SHEETS {label rail rail_ok noconn noconn_scalar detached nc_named nc_unnamed}
# the sheets where no width is wrong: a netlist run says what it said
set QUIET {label rail_ok noconn}

# a script's answer, or `ERR: <message>` where it raised
proc safe {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR: $r" }
  return $r
}
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
proc each {prefix names} { return [lmap n $names {string cat $prefix $n}] }
# the rows of Check and Save for the sheet in memory, `SEVERITY: text`, in its order
proc rows {} {
  set fs [safe {chksave::run}]
  if {[string match {ERR: *} $fs]} { return $fs }
  return [lmap d $fs {string cat [string toupper [dict get $d sev]] {: } [dict get $d text]}]
}
proc found {sheet} {
  global F
  xschem load $F/$sheet.sch
  return [rows]
}
# The netlist of the sheet in memory in format $type and the messages of that run, the
# fixtures' folder written <F> in both.
proc netlist_now {name type} {
  global D F
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_type $type
  xschem set netlist_name ${name}_$type.net
  set msg [xschem netlist -messages]
  xschem set netlist_type spice
  set t [get $D/sim/${name}_$type.net]
  return [list [string map [list $F <F>] $t] [string map [list $F <F>] $msg]]
}
proc netlist_of {sheet type} {
  global F
  xschem load $F/$sheet.sch
  return [netlist_now $sheet $type]
}
# the lines a netlist run in format $type says of the top sheet itself, in its order
proc said_now {sheet {type spice}} {
  set on 0 ; set r {}
  foreach l [split [lindex [netlist_now $sheet $type] 1] \n] {
    if {[string match {-----------*} $l]} { set on [string match "*/$sheet.sch" $l] ; continue }
    if {$on && $l ne {}} { lappend r $l }
  }
  return $r
}
proc said {sheet {type spice}} {
  global F
  xschem load $F/$sheet.sch
  return [said_now $sheet $type]
}
# the named nets those lines call open or undriven
proc said_bits {sheet} {
  set r {}
  foreach l [said $sheet] {
    if {[regexp {^(?:Warning: open net|Error: undriven node): ([^#].*)$} $l -> n]} { lappend r $n }
  }
  return [lsort $r]
}
# the nets the rows of Check and Save name as left alone, bit for bit
proc alone_bits {sheet} {
  global F
  xschem load $F/$sheet.sch
  set r {}
  foreach d [safe {chksave::run}] {
    if {[catch {dict get $d net} n] || [string first {shorted: } [dict get $d text]] >= 0} continue
    lappend r {*}[split [lindex [split [xschem expandlabel $n]] 0] ,]
  }
  return [lsort $r]
}
proc width_lines {text} { return [lsearch -all -inline -glob [split $text \n] {*: width mismatch: *}] }
# the answer of `xschem netlist` (0, or 1 for an error of the netlister) for a fixture sheet
proc answer {sheet} {
  global D F
  xschem load $F/$sheet.sch
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_name ${sheet}_answer.net
  return [safe {xschem netlist}]
}

# ---- the golden files: written, not compared, when E2409_GOLD_OUT names a folder
if {[info exists ::env(E2409_GOLD_OUT)]} {
  file mkdir $::env(E2409_GOLD_OUT)
  foreach s $SHEETS {
    foreach t $FORMATS { put [file join $::env(E2409_GOLD_OUT) ${s}_$t.net] [lindex [netlist_of $s $t] 0] }
  }
  foreach s $QUIET {
    set m {}
    foreach t $FORMATS { append m "## $t\n[lindex [netlist_of $s $t] 1]\n" }
    put [file join $::env(E2409_GOLD_OUT) $s.msg] $m
  }
  puts "E2409_GOLD_OUT: the netlists of [llength $SHEETS] sheets in [llength $FORMATS] formats and the messages of [llength $QUIET] written to $::env(E2409_GOLD_OUT)"
  exit 0
}

# ---- R: a rail on a pin of five bits
set RAIL {instance: xload: width mismatch: pin T[4:0] takes 5 nets (1 element of 5 bits) and its net LO has 1; the netlist connects all of them to LO. Make the net 5 wide: give this pin a label of its own, 5*LO}
check {E2409-R1 a pin of five bits on the net LO: ONE row in Check and Save, an ERROR, that says the two widths, what the netlist does, and the cure, a label `5*LO` of the pin's own} \
  [found rail] [list "ERROR: $RAIL"]
check {E2409-R2 a netlist run says that sentence as an `Error:` line, and nothing else of the sheet} \
  [said rail] [list "Error: $RAIL"]
check {E2409-R3 that cure followed (the source on a wire labelled LO, the pin on one labelled 5*LO): no row and no line} \
  [list [found rail_ok] [said rail_ok]] {{} {}}
check {E2409-R4 what the sentence says of the netlist: the load's line is the same on both sheets, five times LO} \
  [list [regexp -inline -line {^xload .*$} [lindex [netlist_of rail spice] 0]] \
        [regexp -inline -line {^xload .*$} [lindex [netlist_of rail_ok spice] 0]]] \
  {{{xload LO LO LO LO LO bb_load5}} {{xload LO LO LO LO LO bb_load5}}}
xschem load $F/rail.sch
xschem setprop instance l2 lab {5*LO}
set renamed [list [width_lines [safe {xschem check_schematic}]] [rows]]
set SRC {instance: VLO: width mismatch: pin p takes 1 net (1 element of 1 bit) and its net 5*LO has 5; the netlist connects it to LO. Make the net 1 wide: give this pin a label of its own, LO}
check {E2409-R5 why the cure is a label of the pin's own: the ONE label of the wire renamed 5*LO (in memory) fits the pin of five bits and no longer the source's pin of one, which is then the line} \
  $renamed [list [list "Error: $SRC"] [list "ERROR: $SRC"]]
xschem load $F/tap_res.sch
check {E2409-R6 two resistors RT[1:0] whose second pins are on the one net 0: the elements of a vector share a net as wide as the pin, and nothing is said of widths} \
  [width_lines [safe {xschem check_schematic}]] {}

# ---- U: a pin wider than the unnamed net it is on
set UNN {instance: xload: width mismatch: pin T[4:0] takes 5 nets (1 element of 5 bits) and the unnamed net on it is as wide as the narrowest pin on it, 1; the netlist connects all of them to net1. Make the pins on this net the same width}
check {E2409-U1 the load's five inputs wired to the bus end of a tap, on a net with no name: the pin is an ERROR row (the net is one wide), beside the rows of issues 2407 and 2408} \
  [found detached] [list "ERROR: $UNN" \
    {ERROR: Input T[4:0] of xload is not driven} \
    {WARNING: Output D[7:0] of xadc drives nothing (net T[7:0])} \
    {WARNING: Bus tap ltap: its tapped end connects to nothing} \
    {WARNING: Bus tap ltap: its bus end is on an unnamed net}]
check {E2409-U2 a netlist run of that sheet says the same sentence as an `Error:` line} \
  [width_lines [join [said detached] \n]] [list "Error: $UNN"]

# ---- K: the no-connect
set OUT3 {WARNING: Output D[7:5] of xadc drives nothing (net T[7:5])}
set NCS {instance: lnc: width mismatch: the no-connect is 1 wide and its net T[7:5] has 3; it waives nothing. Make the no-connect 3 wide: name it lnc[2:0]}
check {E2409-K1 the three unused bits tapped to a no-connect of three, lnc[2:0]: it waives them, and nothing is said by Check and Save and by a netlist run} \
  [list [found noconn] [said noconn]] {{} {}}
check {E2409-K2 the same bits on ONE plain no-connect: it waives nothing. Check and Save: the no-connect is an ERROR row with its cure, and the three output bits drive nothing} \
  [found noconn_scalar] [list "ERROR: $NCS" $OUT3]
check {E2409-K3 a netlist run of that sheet: the sentence as an `Error:` line, and T[5], T[6] and T[7] are open nets (they were waived, all three, by the one no-connect)} \
  [said noconn_scalar] [concat [list "Error: $NCS"] [each {Warning: open net: } {T[5] T[6] T[7]}]]
xschem load $F/noconn_scalar.sch
xschem setprop instance lnc name {lnc[2:0]}
set cured [list [rows] [said_now noconn_scalar]]
check {E2409-K4 the cure of that sentence, followed on the sheet in memory (lnc named lnc[2:0]): no row and no line} \
  $cured {{} {}}
set NCN {instance: lnc[2:0]: width mismatch: the no-connect is 3 wide and its net LO has 1; it waives nothing. Make the no-connect 1 wide}
check {E2409-K5 a no-connect of three on a net of one: said, and the net's one pin is then alone, in Check and Save and at a netlist run} \
  [list [found nc_named] [said nc_named]] \
  [list [list "ERROR: $NCN" {WARNING: Net LO has one connection (VLO p)}] [list "Error: $NCN" {Warning: open net: LO}]]
set NU1 {instance: xadc: width mismatch: pin D[7:0] takes 8 nets (1 element of 8 bits) and the unnamed net on it is as wide as the narrowest pin on it, 1; the netlist connects all of them to net1. Make the pins on this net the same width: the no-connect lnc1 on it is named lnc1[7:0]}
set NU3 {instance: lnc3[7:0]: width mismatch: the no-connect is 8 wide and the unnamed net on it is as wide as the narrowest pin on it, 5; it waives nothing. Make the no-connect 5 wide}
check {E2409-K6 no-connects put on a pin with no named net between. A plain one on eight outputs: the PIN is the row (the net is one wide), and its cure names the no-connect. One of eight on eight outputs: nothing. One of eight on five inputs: the no-connect is the row, and the inputs are not driven} \
  [found nc_unnamed] [list "ERROR: $NU1" "ERROR: $NU3" {ERROR: Input T[4:0] of xload is not driven}]
check {E2409-K7 a netlist run of that sheet: the two sentences, and the net of the five inputs is undriven} \
  [said nc_unnamed] [list "Error: $NU1" "Error: $NU3" {Error: undriven node: #net3}]
check {E2409-K8 the tEDAx netlist, which expands no instance name: the no-connect's line and the three open nets are said there too; the rail on a pin of five bits is not} \
  [list [said noconn_scalar tedax] [said rail tedax]] \
  [list [concat [list "Error: $NCS"] [each {Warning: open net: } {T[5] T[6] T[7]}]] {}]
xschem load $F/noconn_scalar.sch
xschem setprop instance lnc name {lnc[N:0]}
set unknown [list [rows] [said_now noconn_scalar]]
check {E2409-K9 a no-connect whose width is not known (lnc[N:0], a range with a parameter) waives as it always did: no row and no line} \
  $unknown {{} {}}

# ---- G: Check and Save and the netlist run name the same nets
set g {}
foreach s {label noconn noconn_scalar nc_named rail rail_ok} { lappend g [expr {[alone_bits $s] eq [said_bits $s]}] [llength [said_bits $s]] }
check {E2409-G1 the nets Check and Save names as left alone are the nets a netlist run calls open, on six sheets (each: the same, and how many)} \
  $g {1 3 1 0 1 3 1 1 1 0 1 0}

# ---- X: not counted among the netlister's errors
check {E2409-X1 `xschem netlist` answers 0 on the sheet with the rail, on the one with the plain no-connect and on the one with the no-connect of three on LO, as it did; 1 on a sheet whose bus no pin drives (`undriven node`, an error it always counted)} \
  [list [answer rail] [answer noconn_scalar] [answer nc_named] [answer rail_ok] [answer tap_in]] {0 0 0 0 1}

# ---- M: the messages where no width is wrong
foreach s $QUIET {
  set want {}
  catch {set want [get [file join $GOLD $s.msg]]}
  set got {}
  foreach t $FORMATS { append got "## $t\n[lindex [netlist_of $s $t] 1]\n" }
  check "E2409-M1 sheet $s: the messages of a netlist run in five formats are, line for line, those of the code before the three issues ([llength [split $want \n]] lines)" \
    [list [expr {[string length $want] > 20}] [expr {$got eq $want}]] {1 1}
}

# ---- N: every byte of every netlist
foreach s $SHEETS {
  set bad {} ; set n 0
  foreach t $FORMATS {
    set want {}
    catch {set want [get [file join $GOLD ${s}_$t.net]]}
    if {[string length $want] > 20} { incr n }
    if {[lindex [netlist_of $s $t] 0] ne $want} { lappend bad $t }
  }
  check "E2409-N1 sheet $s: the netlist in five formats is, byte for byte, the one written before the three issues" [list $n $bad] {5 {}}
}

# ---- C: a click on a width row
set sel {}
foreach {sheet want} [list rail $RAIL noconn_scalar $NCS nc_unnamed $NU3] {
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
check {E2409-C1 the width rows are errors, and a click selects the instance: the load on the rail, the plain no-connect, the no-connect of eight (its name holds a bracket and a colon)} \
  $sel {{error xload} {error lnc} {error {{lnc3[7:0]}}}}

# ---- D: on a display
if {$display} {
  wm geometry . {}
  file copy -force $F/rail.sch $D/rail.sch
  xschem load $D/rail.sch
  focus -force .drw ; update
  xschem instance {devices/res.sym} 1200 0 0 0 {name=R79 value=1k}
  set st [catch {check_and_save} fs] ; update
  if {$st} { set fs {} }
  set txt {}
  catch {set txt [.chksave.t get 1.0 end]}
  check {E2409-D1 File > Check and Save on a display: the report holds the rail's line as an ERROR line, and the sheet is saved} \
    [list $st [winfo exists .chksave] [expr {[string first "ERROR: $RAIL\n" $txt] >= 0}] \
          [xschem get modified] [regexp {name=R79 } [get $D/rail.sch]]] {0 1 1 0 1}
  set k 0 ; set tag {}
  foreach d $fs {
    if {[dict get $d text] eq $RAIL} { set tag f$k }
    incr k
  }
  xschem unselect_all
  catch {eval [.chksave.t tag bind $tag <Button-1>]}
  check {E2409-D2 a click on that line in the report selects the load} [list {*}[xschem selected_set]] xload
  xschem unselect_all
  catch {destroy .chksave} ; update
  # What IS, not what is ruled: the width error is an `Error:` line that the netlister does
  # not count. The Netlist button stays green and the ERC window stays down for it alone.
  catch {infowindow_closed_by_hand .infotext} ; update
  set door {}
  foreach s {rail tap_in} {
    xschem load $F/$s.sch
    file mkdir $D/sim
    set ::netlist_dir $D/sim
    xschem set netlist_name ${s}_door.net
    catch {wm withdraw .infotext} ; update
    safe {xschem netlist -erc} ; update
    lappend door [safe {set tctx::[xschem get current_win_path]_netlist}] \
                 [expr {[winfo exists .infotext] && [winfo ismapped .infotext]}]
  }
  catch {infowindow_closed_by_hand .infotext} ; catch {wm withdraw .infotext} ; update
  check {E2409-D3 the Netlist button (`xschem netlist -erc`) on the sheet with the rail: the button is green and the ERC window does not come up, as before; on a sheet with an `undriven node` the button is red and the window comes up} \
    $door {Green 0 red 1}
} else {
  puts "skip: E2409-D1, E2409-D2, E2409-D3 -- 3 rows need a display (the report of Check and Save, the Netlist button, the ERC window); the armed spelling is: tests/headless/run_suites.sh test_width_is_an_error_2409"
}

set floor [expr {$display ? 34 : 31}]
if {$npass + $fail < $floor} {
  puts "FAIL: E2409-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
