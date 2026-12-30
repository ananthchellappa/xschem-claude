# issue 2409: a width mismatch is an error, and a no-connect of the wrong width is said
# (erc_width_mismatch(), erc_noconn(), erc_plain_noconn_on() and erc_tap_on() in
# src/netlist.c; chksave::run in src/xschem.tcl).
#
# Right are only a net as wide as the pin takes and, on a vector instance, a net as wide as
# the pin itself. Everything else is an `Error:` line of the netlister and an ERROR row of
# File > Check and Save. A no-connect that is not as wide as the nets it sits on is said,
# in ONE line with its cure, and waives them all the same. The rule's sentences on vector
# instances and bus pins, word for word and in the other formats, are in
# test_width_mismatch_2401.tcl.
#   E2409-R*  a pin of five bits on a rail: said, with the cure `5*LO`; written `5*LO`: silent
#   E2409-U*  a pin that is wider than the unnamed net it is on: a bus tap on a bus with no
#             name (ONE line, the tap's, and its cure: the bus gets a label)
#   E2409-K*  the no-connect: of the net's width, of another width on a named net and on an
#             unnamed one, in the tEDAx netlist, of a width that is not known, alone on a
#             net, plain on a pin of a vector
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
set SHEETS {label rail rail_ok noconn noconn_scalar detached nc_named nc_unnamed
            tap_unnamed_bus tap_named_bus tap_unnamed_one vec_nc vec_nc_ok nc_alone}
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
set RAIL {instance: xload: width mismatch: pin T[4:0] takes 5 nets (1 element of 5 bits) and its net LO has 1; the netlist connects all of them to LO. Make the net 5 wide: put this pin on a net of its own, with the label 5*LO}
check {E2409-R1 a pin of five bits on the net LO: ONE row in Check and Save, an ERROR, that says the two widths, what the netlist does, and the cure: a net of the pin's own, with the label `5*LO`} \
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
set SRC {instance: VLO: width mismatch: pin p takes 1 net (1 element of 1 bit) and its net 5*LO has 5; the netlist connects it to LO. Make the net 1 wide: put this pin on a net of its own, with the label LO}
check {E2409-R5 why the cure is a label of the pin's own: the ONE label of the wire renamed 5*LO (in memory) fits the pin of five bits and no longer the source's pin of one, which is then the line} \
  $renamed [list [list "Error: $SRC"] [list "ERROR: $SRC"]]
xschem load $F/tap_res.sch
check {E2409-R6 two resistors RT[1:0] whose second pins are on the one net 0: the elements of a vector share a net as wide as the pin, and nothing is said of widths} \
  [width_lines [safe {xschem check_schematic}]] {}

# ---- U: a pin wider than the unnamed net it is on
set TAPU {instance: xload: width mismatch: pin T[4:0] takes 5 nets (1 element of 5 bits) and the bus on it has no name: with the bus tap ltap on it the netlist writes the bus as ONE net (net1) and connects all of them to it. Give the bus a label 5 wide}
check {E2409-U1 the load's five inputs wired to the bus end of a tap, on a net with no name: ONE ERROR row, the PIN's (ruling R508: the net is one wide and the netlist puts the five bits on it; the cure is a label for the bus), and four warnings: the rows of issues 2407 and 2408, the tap's warning of its bus end among them} \
  [found detached] [list "ERROR: $TAPU" \
    {WARNING: Output D[7:0] of xadc drives nothing (net T[7:0])} \
    {WARNING: Input T[4:0] of xload is not driven on this sheet} \
    {WARNING: Bus tap ltap: its tapped end connects to nothing} \
    {WARNING: Bus tap ltap: its bus end is on an unnamed net}]
check {E2409-U2 a netlist run of that sheet says the same sentence as an `Error:` line} \
  [width_lines [join [said detached] \n]] [list "Error: $TAPU"]
set TAPB {instance: xadc: width mismatch: pin D[7:0] takes 8 nets (1 element of 8 bits) and the bus on it has no name: with the bus tap ltap on it the netlist writes the bus as ONE net (net1) and connects all of them to it. Give the bus a label 8 wide}
set TAPC {instance: xload8: width mismatch: pin T[7:0] takes 8 nets (1 element of 8 bits) and the bus on it has no name: with the bus tap ltap on it the netlist writes the bus as ONE net (net1) and connects all of them to it. Give the bus a label 8 wide}
proc xlines {sheet} { return [regexp -all -inline -line {^x\S+ .*$} [lindex [netlist_of $sheet spice] 0]] }
check {E2409-U3 a bus with no name from eight outputs to eight inputs, and a tap on it: two pins, two ERROR rows (one per pin, as every width row), the cure of each a label for the bus; the tap keeps its warning; no line about pins of different widths; a netlist run says the two width lines} \
  [list [found tap_unnamed_bus] [width_lines [join [said tap_unnamed_bus] \n]]] \
  [list [list "ERROR: $TAPB" "ERROR: $TAPC" {WARNING: Bus tap ltap: its bus end is on an unnamed net}] [list "Error: $TAPB" "Error: $TAPC"]]
check {E2409-U4 what that sentence says of the netlist: the eight outputs and the eight inputs are all on net1, and the tapped load is on five nets of its own} \
  [xlines tap_unnamed_bus] [list {xadc CODE net1 net1 net1 net1 net1 net1 net1 net1 bb_adc8} \
    {xload8 net1 net1 net1 net1 net1 net1 net1 net1 bb_load8} {xload net1[4] net1[3] net1[2] net1[1] net1[0] bb_load5}]
check {E2409-U5 the cure followed (the same sheet, the bus labelled B[7:0]): no row, no line, and the netlist connects the pins bit for bit} \
  [list [found tap_named_bus] [said tap_named_bus] [xlines tap_named_bus]] \
  [list {} {} [list {xadc CODE B[7] B[6] B[5] B[4] B[3] B[2] B[1] B[0] bb_adc8} \
    {xload8 B[7] B[6] B[5] B[4] B[3] B[2] B[1] B[0] bb_load8} {xload B[4] B[3] B[2] B[1] B[0] bb_load5}]]
check {E2409-U6 a tap on a net with no name between pins of ONE bit: the netlist is right (both resistors on net1) and there is no error, only the tap's warning of issue 2408} \
  [list [found tap_unnamed_one] [width_lines [join [said tap_unnamed_one] \n]] \
        [regexp -all -inline -line {^R[12] .*$} [lindex [netlist_of tap_unnamed_one spice] 0]]] \
  [list {{WARNING: Bus tap ltap: its bus end is on an unnamed net}} {} {{R1 net1 0 1k} {R2 net1 0 1k}}]

# ---- S: the cure works where the wire is shared with another pin (ruling R505)
proc lines_of {sheet pat} { return [regexp -all -inline -line $pat [lindex [netlist_of $sheet spice] 0]] }
set SW {instance: RV[15:0]: width mismatch: pin P takes 16 nets (16 elements of 1 bit) and its net a[7:0] has 8; the nets repeat from the first, so RV[7] gets a[7]. Make the net 16 wide: put this pin on a net of its own, with the label 2*a[7:0]}
check {E2409-S1 sixteen resistors on the wire a[7:0] that the converter's eight outputs are on: the pin takes twice the nets of its net, and the cure is a net of the pin's own with the label 2*a[7:0] (a new width of the shared wire would only move the error to the converter)} \
  [list [found share_wire] [said share_wire]] [list [list "ERROR: $SW"] [list "Error: $SW"]]
check {E2409-S2 that cure followed to the letter (the converter on a[7:0], the resistors' pin on a label 2*a[7:0] of its own): no row, no line, and the netlist has the same seventeen lines} \
  [list [found share_wire_own] [said share_wire_own] [llength [lines_of share_wire {^(?:xadc|RV)\S* .*$}]] \
        [expr {[lines_of share_wire {^(?:xadc|RV)\S* .*$}] eq [lines_of share_wire_own {^(?:xadc|RV)\S* .*$}]}]] {{} {} 17 1}
xschem load $F/share_wire.sch
xschem setprop instance l5 lab {2*a[7:0]}
set moved [width_lines [safe {xschem check_schematic}]]
check {E2409-S3 why not a new width of the wire: the wire's one label made 2*a[7:0] (in memory) fits the resistors, and the converter's eight outputs are then the line} \
  $moved [list {Error: instance: xadc: width mismatch: pin D[7:0] takes 8 nets (1 element of 8 bits) and its net 2*a[7:0] has 16; the last 8 (a[7] to a[0]) are not connected to this pin. Make the net 8 wide: put this pin on a net of its own, with a label 8 wide}]
set SL5 {instance: xload: width mismatch: pin T[4:0] takes 5 nets (1 element of 5 bits) and its net a[7:0] has 8; the last 3 (a[2] to a[0]) are not connected to this pin. Make the net 5 wide: put this pin on a net of its own, with a label 5 wide}
set SL1 {instance: R1: width mismatch: pin P takes 1 net (1 element of 1 bit) and its net a[7:0] has 8; the last 7 (a[6] to a[0]) are not connected to this pin. Make the net 1 wide: put this pin on a net of its own, with the label a[7]}
check {E2409-S4 a pin of five bits and a pin of one on that wire of eight: neither takes a whole number of times its net and the net is on other pins, so each gets a net of its own: a label 5 wide, and for the pin of one the first net of the bundle, the one the netlist hands it} \
  [found share_left] [list "ERROR: $SL5" "ERROR: $SL1"]
check {E2409-S5 those cures followed to the letter (labels a[7:3] and a[7] on the pins): the two rows are gone, the netlist has the same three lines, and the three outputs that no pin took are now said (they were hidden under the bundle)} \
  [list [found share_left_own] [width_lines [join [said share_left_own] \n]] \
        [expr {[lines_of share_left {^(?:xadc|xload|R1) .*$}] eq [lines_of share_left_own {^(?:xadc|xload|R1) .*$}]}] \
        [lines_of share_left_own {^(?:xload|R1) .*$}]] \
  [list {{WARNING: Output D[2:0] of xadc drives nothing (net a[2:0])}} {} 1 {{xload a[7] a[6] a[5] a[4] a[3] bb_load5} {R1 a[7] 0 1k}}]
set OL {instance: xload: width mismatch: pin T[4:0] takes 5 nets (1 element of 5 bits) and its net c[2:0] has 3; the nets repeat from the first, so bit T[1] of xload gets c[2]. Make the net 5 wide}
check {E2409-S6 a net that is on no other pin: `Make the net 5 wide` stays, and followed (the label c[4:0]) the row is gone; the input that nothing drives is said on both sheets} \
  [list [found own_label] [found own_label_ok]] \
  [list [list "ERROR: $OL" {WARNING: Input T[4:0] of xload is not driven on this sheet (net c[2:0])}] \
        [list {WARNING: Input T[4:0] of xload is not driven on this sheet (net c[4:0])}]]
check {E2409-S7 (ruling R537) a pin of four bits on a list with a piece that holds a parameter, a,b[N:0],c,d and a[1:0],b[N:0]: the parser answers such a name with the count of the pieces it could read, which is no width: no width line, no width row, and the netlist writes the names as it did} \
  [list [width_lines [join [said param_list] \n]] [lsearch -all -inline -glob [found param_list] {*: width mismatch: *}] [lines_of param_list {^x[12] .*$}]] \
  [list {} {} [list {x1 a b[N:0] c d q1 e1 bb_io4} {x2 a[1] a[0] b[N:0] a[1] q2 e2 bb_io4}]]

# ---- K: the no-connect
set OUT3 {WARNING: Output D[7:5] of xadc drives nothing (net T[7:5])}
set NCS {instance: lnc: width mismatch: the no-connect is 1 wide and its net T[7:5] has 3. Make the no-connect 3 wide: name it lnc[2:0]}
check {E2409-K1 the three unused bits tapped to a no-connect of three, lnc[2:0]: it waives them, and nothing is said by Check and Save and by a netlist run} \
  [list [found noconn] [said noconn]] {{} {}}
check {E2409-K2 the same bits on ONE plain no-connect: in Check and Save it waives nothing (ruling R509). Check and Save: the no-connect is an ERROR row with its cure, and the three output bits drive nothing} \
  [found noconn_scalar] [list "ERROR: $NCS" $OUT3]
check {E2409-K3 a netlist run of that sheet: the sentence as an `Error:` line and nothing else: at the netlist run the three bits are waived as they were, and no bit is called open (ruling R526)} \
  [said noconn_scalar] [list "Error: $NCS"]
xschem load $F/noconn_scalar.sch
xschem setprop instance lnc name {lnc[2:0]}
set cured [list [rows] [said_now noconn_scalar]]
check {E2409-K4 the cure of that sentence, followed on the sheet in memory (lnc named lnc[2:0]): no row and no line} \
  $cured {{} {}}
set NCN {instance: lnc[2:0]: width mismatch: the no-connect is 3 wide and its net LO has 1. Make the no-connect 1 wide}
check {E2409-K5 a no-connect of three on a net of one: said; in Check and Save the net's one pin is then alone (R509), at a netlist run it is waived as it was and the line stands alone (R526)} \
  [list [found nc_named] [said nc_named]] \
  [list [list "ERROR: $NCN" {WARNING: Net LO has one connection (VLO p)}] [list "Error: $NCN"]]
set NU1 {instance: xadc: width mismatch: pin D[7:0] takes 8 nets (1 element of 8 bits) and the unnamed net on it is as wide as the narrowest pin on it, 1; the netlist connects all of them to net1. Make the pins on this net the same width: the no-connect lnc1 on it is named lnc1[7:0]}
set NU3 {instance: lnc3[7:0]: width mismatch: the no-connect is 8 wide and the unnamed net on it is as wide as the narrowest pin on it, 5. Make the no-connect 5 wide}
check {E2409-K6 no-connects put on a pin with no named net between. A plain one on eight outputs: the PIN is the row (the net is one wide), and its cure names the no-connect. One of eight on eight outputs: nothing. One of eight on five inputs: the no-connect is an ERROR row and waives nothing, so the five inputs are said as not driven} \
  [found nc_unnamed] [list "ERROR: $NU1" "ERROR: $NU3" {WARNING: Input T[4:0] of xload is not driven on this sheet}]
check {E2409-K7 a netlist run of that sheet: the two sentences and nothing else (no `undriven node` for the five inputs: R526)} \
  [said nc_unnamed] [list "Error: $NU1" "Error: $NU3"]
check {E2409-K8 the tEDAx netlist, which expands no instance name: the no-connect's line is said there too, alone; the rail on a pin of five bits is not} \
  [list [said noconn_scalar tedax] [said rail tedax]] [list [list "Error: $NCS"] {}]
xschem load $F/noconn_scalar.sch
xschem setprop instance lnc name {lnc[N:0]}
set unknown [list [rows] [said_now noconn_scalar]]
check {E2409-K9 a no-connect whose width is not known (lnc[N:0], a range with a parameter) waives as it always did: no row and no line} \
  $unknown {{} {}}

set NCA {instance: lnc[2:0]: width mismatch: the no-connect is 3 wide and its net sig has 1. Make the no-connect 1 wide}
check {E2409-K10 a no-connect of three alone on the net sig, where nothing floats under it: the row and the line the code before had for it (the no-connect is the net's one connection), and the width row; no third} \
  [list [found nc_alone] [said nc_alone]] \
  [list [list "ERROR: $NCA" {WARNING: Net sig has one connection (lnc[2:0] p)}] [list "Error: $NCA" {Warning: open net: sig}]]
set VNC {instance: x2[3:0]: width mismatch: pin Q takes 4 nets (4 elements of 1 bit) and the unnamed net on it is as wide as the narrowest pin on it, 1; the netlist connects all of them to net2. Make the pins on this net the same width: the no-connect lnq on it is named lnq[3:0]}
check {E2409-K11 a plain no-connect straight on the output of a vector of four: the PIN is an ERROR row, as on a bus pin, and its cure names the no-connect; the netlist has the four outputs on one net. A second vector whose outputs share a net with a resistor is not said} \
  [list [found vec_nc] [width_lines [join [said vec_nc] \n]] [regexp -all -inline { net2\S* } [lindex [netlist_of vec_nc spice] 0]]] \
  [list [list "ERROR: $VNC" {WARNING: Net en has one connection (x2[3:0] E)}] [list "Error: $VNC"] {{ net2 } { net2 } { net2 } { net2 }}]
check {E2409-K12 that cure followed (the no-connect named lnq[3:0]): no width row and no width line, and each output has a net of its own} \
  [list [found vec_nc_ok] [width_lines [join [said vec_nc_ok] \n]] [regexp -all -inline { net2\S* } [lindex [netlist_of vec_nc_ok spice] 0]]] \
  [list {{WARNING: Net en has one connection (x2[3:0] E)}} {} {{ net2_3 } { net2_2 } { net2_1 } { net2_0 }}]

# ---- G: Check and Save and the netlist run name the same nets
set g {}
foreach s {label noconn noconn_scalar nc_named rail rail_ok nc_alone} { lappend g [llength [alone_bits $s]] [llength [said_bits $s]] [expr {[alone_bits $s] eq [said_bits $s]}] }
check {E2409-G1 the nets Check and Save names as left alone and the nets a netlist run calls open, on seven sheets (each: how many of the one, of the other, and whether they are the same nets): the same on five; under a no-connect of the wrong width Check and Save names them (three under the plain one, the rail LO under the one of three: R509) and the netlist run waives them as it did (R526)} \
  $g {3 3 1 0 0 1 3 0 0 1 0 0 0 0 1 0 0 1 1 1 1}

# ---- X: not counted among the netlister's errors
check {E2409-X1 `xschem netlist` answers 0 on the sheet with the rail, on the one with the plain no-connect, on the one with the no-connect of three on LO and on the one with the no-connect of eight on five inputs, as it did (R526: a no-connect of the wrong width changes no answer); 1 on a sheet whose bus no pin drives (`undriven node`, an error it always counted)} \
  [list [answer rail] [answer noconn_scalar] [answer nc_named] [answer nc_unnamed] [answer nc_alone] [answer rail_ok] [answer tap_in]] {0 0 0 0 0 0 1}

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
foreach {sheet want} [list rail $RAIL noconn_scalar $NCS nc_unnamed $NU3 tap_unnamed_bus $TAPB vec_nc $VNC] {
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
check {E2409-C1 the width rows are errors, and a click selects the instance: the load on the rail, the plain no-connect, the no-connect of eight (its name holds a bracket and a colon), the converter on the bus with no name that a tap is on (the pin's instance, not the tap), the vector under the plain no-connect} \
  $sel {{error xload} {error lnc} {error {{lnc3[7:0]}}} {error xadc} {error {{x2[3:0]}}}}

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

set floor [expr {$display ? 54 : 51}]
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
