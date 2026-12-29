# issue 2402: a name used twice once the vector names are expanded is said
# (erc_duplicate_names() in src/netlist.c, netlist_line_of_instance() in src/token.c,
# chksave::name_findings, chksave::erc_instances and chksave::run in src/xschem.tcl).
#
# The netlist writes one device for every element of a vector name, so `RB[3..0]` beside `RB2`
# puts two devices named RB2 into it, as two instances written `R1` do. The netlister said
# nothing and Check and Save counted written names only.
#   N2402-A*  the family, word for word: the same written name, a scalar and an element, an
#             element and an element, a vector after the scalar, a vector name written twice,
#             names that differ only in case (SPICE and VHDL; not Verilog, not Spectre)
#   N2402-B*  no false alarm: names that reach no netlist line (labels, noconn, a title, a
#             code block, an ignored instance), names the netlist tells apart by what it
#             writes in front of them (c2 and XC2)
#   N2402-C*  where it is said; the netlister's answer and the netlist are what they were
#   N2402-S*  Check and Save: ONE error row for a pair, its click selects both instances;
#             the row for a written name that reaches no netlist stays as it was
#   N2402-K*  the cure the sentence names, followed
#   N2402-D*  the report window (display arm only)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_name_used_twice_2402
#
# The golden netlists were written by the code before this issue from the sheet below:
# N2402_GOLD_OUT=<folder> makes this suite write the netlists of the build under test there
# and compare nothing.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch names2402]
set GOLD [file join [file dirname [info script]] fixtures name_twice_2402]
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]

proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
set HEAD "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\n"

# `$rows` is a list of {symbol name attributes} for two-pin devices, 200 apart, pin P on the
# net A and pin M on VSS; a row {- text} is a line of the sheet as it stands.
proc dev_sheet {f rows} {
  set t $::HEAD ; set x 0 ; set k 100
  foreach r $rows {
    if {[lindex $r 0] eq {-}} { append t [lindex $r 1] \n ; continue }
    lassign $r sym name attrs
    append t "C {$sym} $x 0 0 0 {name=$name $attrs}\n"
    append t "C {devices/lab_pin.sym} $x -30 0 0 {name=p[incr k] sig_type=std_logic lab=A}\n"
    append t "C {devices/lab_pin.sym} $x 30 0 0 {name=p[incr k] sig_type=std_logic lab=VSS}\n"
    incr x 200
  }
  put $f $t
}
proc twice_lines {text} { return [lsearch -all -inline -glob [split $text \n] {*: name used twice: *}] }
proc checked {{type spice}} {
  xschem set netlist_type $type
  set r [twice_lines [xschem check_schematic]]
  xschem set netlist_type spice
  return $r
}
proc netlist_of {name type} {
  global D
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_type $type
  xschem set netlist_name ${name}_$type.net
  set msg [xschem netlist -messages]
  set ans [xschem netlist]
  xschem set netlist_type spice
  set t [get $D/sim/${name}_$type.net]
  return [list [regsub {^[^\n]*sch_path:[^\n]*\n} $t {}] $msg $ans]
}

set R devices/res.sym
dev_sheet $D/d.sch [list \
  [list $R R1 {value=1k m=1}] [list $R R1 {value=2k m=1}] \
  [list $R {RB[3..0]} {value=1k m=1}] [list $R RB2 {value=1k m=1}] \
  [list $R {RC[3..0]} {value=1k m=1}] [list $R {RC[1..0]} {value=1k m=1}] \
  [list $R rd1 {value=1k m=1}] [list $R RD1 {value=1k m=1}] \
  [list $R RE2 {value=1k m=1}] [list $R {RE[3..0]} {value=1k m=1}] \
  [list $R {RF[1..0]} {value=1k m=1}] [list $R {RF[1..0]} {value=2k m=1}] \
  [list $R RG {value=1k m=1}]]

if {[info exists ::env(N2402_GOLD_OUT)]} {
  file mkdir $::env(N2402_GOLD_OUT)
  xschem load $D/d.sch
  foreach t {spice verilog vhdl spectre tedax} {
    put [file join $::env(N2402_GOLD_OUT) d_$t.net] [lindex [netlist_of d $t] 0]
  }
  puts "N2402_GOLD_OUT: five netlists written to $::env(N2402_GOLD_OUT)"
  exit 0
}

# ---- A: the family
xschem load $D/d.sch
set L [checked]
set A1 {Error: instance: R1: name used twice: the netlist holds two devices named R1: this instance and another instance of the same name. Rename one of the two instances}
set A2 {Error: instance: RB2: name used twice: the netlist holds two devices named RB2: this instance and element RB2 of instance RB[3..0]. Rename one of the two instances}
set A3 {Error: instance: RC[1..0]: name used twice: the netlist holds two devices named RC1: element RC1 of this instance and element RC1 of instance RC[3..0]. Rename one of the two instances}
set A4 {Error: instance: RD1: name used twice: the netlist holds RD1 and rd1, which SPICE takes for one name: this instance and instance rd1. Rename one of the two instances}
set A5 {Error: instance: RE[3..0]: name used twice: the netlist holds two devices named RE2: element RE2 of this instance and instance RE2. Rename one of the two instances}
set A6 {Error: instance: RF[1..0]: name used twice: the netlist holds two devices named RF1: element RF1 of this instance and another instance of the same name. Rename one of the two instances}
check {N2402-A1 two instances written R1} [expr {[lsearch -exact $L $A1] >= 0}] 1
check {N2402-A2 a scalar that is an element of a vector: RB2 beside RB[3..0]} [expr {[lsearch -exact $L $A2] >= 0}] 1
check {N2402-A3 two vectors that share elements, RC[3..0] and RC[1..0]: ONE sentence, at the first element they share} \
  [list [expr {[lsearch -exact $L $A3] >= 0}] [llength [lsearch -all -glob $L {*instance: RC*}]]] {1 1}
check {N2402-A4 rd1 and RD1 differ only in case: SPICE takes them for one name} [expr {[lsearch -exact $L $A4] >= 0}] 1
check {N2402-A5 the vector comes after the scalar: RE[3..0] behind RE2} [expr {[lsearch -exact $L $A5] >= 0}] 1
check {N2402-A6 a vector name written twice} [expr {[lsearch -exact $L $A6] >= 0}] 1
check {N2402-A7 six sentences, one for each pair, and none for RG} [list [llength $L] [lsearch -glob $L {*instance: RG*}]] {6 -1}
set LV [checked vhdl]
check {N2402-A8 VHDL takes rd1 and RD1 for one name too, and the sentence says VHDL} \
  [list [llength $LV] [expr {[lsearch -exact $LV [string map {SPICE VHDL} $A4]] >= 0}]] {6 1}
check {N2402-A9 Verilog and Spectre tell rd1 from RD1: the five other sentences, nothing for that pair} \
  [list [llength [checked verilog]] [lsearch -glob [checked verilog] {*instance: RD1*}] \
        [llength [checked spectre]] [lsearch -glob [checked spectre] {*instance: RD1*}]] {5 -1 5 -1}
check {N2402-A10 the tEDAx netlist writes a vector name as it stands: nothing is said there} [checked tedax] {}

# ---- C: where it is said, and what did not change
lassign [netlist_of d spice] ND MD AD
set lines [split $ND \n]
check {N2402-C1 `xschem netlist -messages`, `xschem check_schematic` and the ERC window's text hold the six sentences} \
  [list [expr {[twice_lines $MD] eq [list $A1 $A2 $A3 $A4 $A5 $A6]}] \
        [expr {[twice_lines [xschem check_schematic]] eq [list $A1 $A2 $A3 $A4 $A5 $A6]}] \
        [expr {[twice_lines [xschem get infowindow_text]] eq [list $A1 $A2 $A3 $A4 $A5 $A6]}]] {1 1 1}
check {N2402-C2 the netlist holds what the sentences say: R1 twice, RB2 twice, RC1 twice, rd1 and RD1, RE2 twice, RF1 twice} \
  [list [llength [lsearch -all -regexp $lines {^R1 }]] [llength [lsearch -all -regexp $lines {^RB2 }]] \
        [llength [lsearch -all -regexp $lines {^RC1 }]] [llength [lsearch -all -regexp $lines {^(rd1|RD1) }]] \
        [llength [lsearch -all -regexp $lines {^RE2 }]] [llength [lsearch -all -regexp $lines {^RF1 }]]] {2 2 2 2 2 2}
check {N2402-C3 the netlister answers what it answered before (0): the sheet netlists as it did} $AD 0
foreach t {spice verilog vhdl spectre tedax} {
  set want {}
  catch {set want [get [file join $GOLD d_$t.net]]}
  set got [lindex [netlist_of d $t] 0]
  check "N2402-C4 the $t netlist is, byte for byte, the one written before the sentence was there ([string length $want] bytes)" \
    [list [expr {[string length $want] > 100}] [expr {$got eq $want}]] {1 1}
}
xschem unhilight_all
xschem unselect_all
xschem check_schematic
xschem select_hilight_net
set sel [lsort [xschem selected_set]]
check {N2402-C5 after `xschem check_schematic` both instances of a pair are marked for the highlight, and RG is not (what is marked is selected and read)} \
  [list [expr {[lsearch -exact $sel RB2] >= 0}] [expr {[lsearch -exact $sel {RB[3..0]}] >= 0}] \
        [expr {[lsearch -exact $sel rd1] >= 0}] [lsearch -exact $sel RG]] {1 1 1 -1}
xschem unselect_all
xschem unhilight_all
# What IS, not what is wanted: the mark does not outlive a netlist run.
xschem netlist
xschem select_hilight_net
set mn [list {*}[xschem selected_set]]
xschem unselect_all
xschem unhilight_all
catch {chksave::run}
xschem select_hilight_net
set mc [list {*}[xschem selected_set]]
xschem unselect_all
xschem unhilight_all
check {N2402-C6 a netlist run leaves neither instance of a pair marked; the run of Check and Save leaves both marked} \
  [list [lmap n {RB2 {RB[3..0]} rd1} {expr {$n in $mn}}] [lmap n {RB2 {RB[3..0]} rd1} {expr {$n in $mc}}]] {{0 0 0} {1 1 1}}

# ---- B: no false alarm
put $D/pfx.sym "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {type=primitive\nformat=\"@spiceprefix@name @pinlist @symname\"\ntemplate=\"name=M1 spiceprefix=X\"}\nV {}\nS {}\nE {}\nL 4 0 -30 0 30 {}\nB 5 -2.5 -32.5 2.5 -27.5 {name=P dir=inout}\nB 5 -2.5 27.5 2.5 32.5 {name=M dir=inout}\n"
dev_sheet $D/n.sch [list \
  [list $R R1 {value=1k m=1}] \
  [list $R R1 {value=1k m=1 spice_ignore=true}] \
  [list devices/capa.sym c2 {value=5p m=1}] \
  [list $D/pfx.sym C2 {spiceprefix=X}] \
  [list - "C {devices/lab_pin.sym} 2000 0 0 0 {name=l1 lab=B}"] \
  [list - "C {devices/lab_pin.sym} 2100 0 0 0 {name=l1 lab=B}"] \
  [list - "C {devices/noconn.sym} 2200 0 0 0 {name=l1}"] \
  [list - "C {devices/noconn.sym} 2300 0 0 0 {name=l1}"] \
  [list - "C {devices/title.sym} 0 400 0 0 {name=l1 author=\"x\"}"] \
  [list - "C {devices/code_shown.sym} 600 400 0 0 {name=R1 only_toplevel=false value=\"* a line\"}"]]
xschem load $D/n.sch
lassign [netlist_of n spice] NN MN AN
check {N2402-B1 names that reach no netlist line are not said: a second R1 that SPICE ignores, a code block named R1, labels, noconn and a title all named l1} \
  [list [checked] [llength [lsearch -all -regexp [split $NN \n] {^R1 }]]] {{} 1}
check {N2402-B2 c2 (a capacitor) and C2 (a device whose line is @spiceprefix@name with spiceprefix=X) are c2 and XC2 in the netlist: two names, nothing said} \
  [list [lsearch -glob [checked] {*C2*}] [regexp {\nc2 A VSS 5p} $NN] [regexp {\nXC2 A VSS pfx} $NN]] {-1 1 1}
dev_sheet $D/x.sch [list [list $D/pfx.sym M1 {spiceprefix=X}] [list $D/pfx.sym m1 {spiceprefix=X}] \
  [list $D/pfx.sym M2 {spiceprefix=X}] [list $R XM2 {value=1k m=1}]]
xschem load $D/x.sch
lassign [netlist_of x spice] NX MX AX
check {N2402-B3 two devices of that kind named M1 and m1 are XM1 and Xm1 in the netlist, and M2 of that kind is XM2, the name of a resistor: both pairs are said with the names the netlist holds} \
  [list [checked] [regexp {\nXM1 A VSS pfx\nXm1 A VSS pfx\nXM2 A VSS pfx\nXM2 A VSS 1k} $NX]] \
  [list [list {Error: instance: m1: name used twice: the netlist holds Xm1 and XM1, which SPICE takes for one name: this instance and instance M1. Rename one of the two instances} \
              {Error: instance: XM2: name used twice: the netlist holds two devices named XM2: this instance and instance M2. Rename one of the two instances}] 1]

# ---- S: Check and Save
xschem load $D/d.sch
set fs [chksave::run]
set rows {}
foreach d $fs {
  set t [dict get $d text]
  if {[string match {*name used twice*} $t] || [string match {Instance name*} $t]} {
    lappend rows [list [dict get $d sev] [string range $t 0 [expr {[string first {: name used twice} $t] - 1}]] [dict get $d inst] [chksave::numbers $d]]
  }
}
check {N2402-S1 Check and Save shows ONE error row for each pair, about both instances (their numbers on the sheet), and no `Instance name ... is used` row beside it} \
  $rows [list {error {instance: R1} R1 {0 3}} {error {instance: RB2} {RB2 {RB[3..0]}} {6 9}} \
              {error {instance: RC[1..0]} {{RC[1..0]} {RC[3..0]}} {12 15}} {error {instance: RD1} {RD1 rd1} {18 21}} \
              {error {instance: RE[3..0]} {{RE[3..0]} RE2} {24 27}} {error {instance: RF[1..0]} {{RF[1..0]}} {30 33}}]
foreach d $fs { if {[string match {instance: RB2: name used twice*} [dict get $d text]]} { chksave::show $d } }
check {N2402-S2 a click on the row of RB2 selects RB2 and RB[3..0]} [lsort [xschem selected_set]] {RB2 {RB[3..0]}}
xschem unselect_all
xschem load $D/n.sch
set rows {}
foreach d [chksave::run] {
  set t [dict get $d text]
  if {[string match {*name used twice*} $t] || [string match {Instance name*} $t]} { lappend rows [list [dict get $d sev] $t] }
}
check {N2402-S3 a written name that several instances carry and that reaches no netlist keeps the row it had: l1 five times, R1 three times (a resistor, an ignored one, a code block)} \
  [lsort $rows] {{error {Instance name R1 is used 3 times}} {error {Instance name l1 is used 5 times}}}
xschem load $D/d.sch
xschem set netlist_type tedax
set rows {}
foreach d [chksave::run] {
  set t [dict get $d text]
  if {[string match {*name used twice*} $t] || [string match {Instance name*} $t]} { lappend rows $t }
}
xschem set netlist_type spice
check {N2402-S4 with the tEDAx netlist the netlister says nothing, and Check and Save counts the written names as it did} \
  [lsort $rows] {{Instance name R1 is used 2 times} {Instance name RF[1..0] is used 2 times}}

# ---- K: the cure
xschem load $D/d.sch
xschem setprop instance 9 name RB9
set L [checked]
check {N2402-K1 `Rename one of the two instances`: RB2 renamed RB9, its sentence is gone and the five others stand} \
  [list [lsearch -glob $L {*instance: RB*}] [llength $L]] {-1 5}

# ---- E: ONE instance whose name holds an element twice
dev_sheet $D/e.sch [list [list $R RA,RA {value=1k m=1}] [list $R RB,rb {value=1k m=1}] \
  [list $R {RC[1..0],RC1} {value=1k m=1}] [list $R RG,RH {value=1k m=1}]]
xschem load $D/e.sch
set E1 {Error: instance: RA,RA: name used twice: the netlist holds two devices named RA: both are elements of this instance. Rename one of the two elements}
set E2 {Error: instance: RB,rb: name used twice: the netlist holds RB and rb, which SPICE takes for one name: both are elements of this instance. Rename one of the two elements}
set E3 {Error: instance: RC[1..0],RC1: name used twice: the netlist holds two devices named RC1: both are elements of this instance. Rename one of the two elements}
check {N2402-E1 RA,RA as one instance, RB,rb in SPICE, RC[1..0],RC1: one sentence each, of the same shape, and none for RG,RH} [checked] [list $E1 $E2 $E3]
check {N2402-E2 Verilog tells RB from rb: the two other sentences} [checked verilog] [list $E1 $E3]
check {N2402-E3 the netlist holds what they say: RA twice, RC1 twice} \
  [list [llength [lsearch -all -regexp [split [lindex [netlist_of e spice] 0] \n] {^RA }]] \
        [llength [lsearch -all -regexp [split [lindex [netlist_of e spice] 0] \n] {^RC1 }]]] {2 2}
set rows {}
foreach d [chksave::run] {
  set t [dict get $d text]
  if {[string match {*name used twice*} $t] || [string match {Instance name*} $t]} {
    xschem unselect_all ; chksave::show $d
    lappend rows [list [dict get $d sev] [string range $t 0 [expr {[string first {: name used twice} $t] - 1}]] [list {*}[xschem selected_set]]]
  }
}
xschem unselect_all
check {N2402-E4 Check and Save shows an error row for each, and its click selects that instance} \
  $rows {{error {instance: RA,RA} RA,RA} {error {instance: RB,rb} RB,rb} {error {instance: RC[1..0],RC1} {{RC[1..0],RC1}}}}

# ---- T: only_toplevel below the top
put $D/osub.sym "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=A dir=in}\n"
dev_sheet $D/osub.sch [list [list - "C {devices/ipin.sym} -300 0 0 0 {name=pa lab=A}"] \
  [list $R {RP[3..0]} {value=1k m=1}] [list $R RP1 {value=1k m=1 only_toplevel=true}] \
  [list $R RQ1 {value=1k m=1}] [list $R RQ1 {value=2k m=1}]]
put $D/otop.sch "${HEAD}C {$D/osub.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=in}\n"
xschem load $D/otop.sch
lassign [netlist_of otop spice] NT MT AT
check {N2402-T1 one level down the SPICE netlist holds RP1 once (the device with only_toplevel=true is on no line there) and RQ1 twice: the block's messages say RQ1 and not RP1} \
  [list [llength [lsearch -all -regexp [split $NT \n] {^RP1 }]] [llength [lsearch -all -regexp [split $NT \n] {^RQ1 }]] \
        [lmap l [twice_lines $MT] {regexp -inline {instance: [^:]*} $l}]] {1 2 {{{instance: RQ1}}}}
xschem load $D/osub.sch
check {N2402-T2 the same sheet as the top: RP1 is on a line beside element RP1 of RP[3..0], and both pairs are said} \
  [lmap l [checked] {regexp -inline {instance: [^:]*} $l}] {{{instance: RP1}} {{instance: RQ1}}}
xschem load $D/otop.sch
lassign [netlist_of otop spectre] NS MS AS
check {N2402-T3 Spectre, one level down: RP1 once, RQ1 twice, and the block's messages say RQ1 and not RP1} \
  [list [llength [lsearch -all -regexp [split $NS \n] {^RP1 }]] [llength [lsearch -all -regexp [split $NS \n] {^RQ1 }]] \
        [lmap l [twice_lines $MS] {regexp -inline {instance: [^:]*} $l}]] {1 2 {{{instance: RQ1}}}}

# ---- S, more: a name of digits is a name
dev_sheet $D/g.sch [list [list $R 7 {value=1k m=1}] [list $R 7 {value=2k m=1}] [list $R R3 {value=1k m=1}]]
xschem load $D/g.sch
set got {}
foreach d [chksave::run] {
  if {[string match {instance: 7: name used twice*} [dict get $d text]]} { lappend got [chksave::numbers $d] }
}
check {N2402-S5 two resistors named 7: the row is about those two (numbers 0 and 3 on the sheet), not about the instance whose number is 7} \
  [list $got [xschem getprop instance 7 name]] {{{0 3}} p105}
dev_sheet $D/h.sch [list [list $R {"A: width mismatch: B"} {value=1k m=1}] [list $R {"A: width mismatch: B"} {value=2k m=1}] [list $R A {value=1k m=1}]]
xschem load $D/h.sch
set got {} ; set old 0
foreach d [chksave::run] {
  if {[string match {instance: A: width mismatch: B: name used twice: *} [dict get $d text]]} { lappend got [chksave::numbers $d] }
  if {[string match {Instance name * is used *} [dict get $d text]]} { incr old }
}
check {N2402-S6 two resistors whose name holds the words `: width mismatch: `, beside one named with the text before them: ONE row, about those two (numbers 0 and 3 on the sheet), and no `Instance name ... is used` row beside it} \
  [list $got $old] {{{0 3}} 0}

# ---- D: on a display
if {$display} {
  wm geometry . {}
  xschem load $D/d.sch
  focus -force .drw ; update
  check_and_save ; update
  set txt [.chksave.t get 1.0 end]
  check {N2402-D1 File > Check and Save: the report lists the six pairs as ERROR lines and its summary counts six errors} \
    [list [winfo ismapped .chksave] [regexp -all {ERROR: instance: [^\n]*: name used twice: } $txt] \
          [string match {Check and Save: 6 errors, *} [.chksave.sum cget -text]]] {1 6 1}
  set k 0 ; set tag {}
  foreach d [chksave::run] {
    if {[string match {instance: RD1: name used twice*} [dict get $d text]]} { set tag f$k }
    incr k
  }
  xschem unselect_all
  eval [.chksave.t tag bind $tag <Button-1>]
  check {N2402-D2 a click on the line of RD1 in the report selects RD1 and rd1} [lsort [xschem selected_set]] {RD1 rd1}
  destroy .chksave ; update
  xschem unselect_all
} else {
  puts "skip: N2402-D1, N2402-D2 -- 2 rows need a display (the report of Check and Save); the armed spelling is: tests/headless/run_suites.sh test_name_used_twice_2402"
}

set floor [expr {$display ? 39 : 37}]
if {$npass + $fail < $floor} {
  puts "FAIL: N2402-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
