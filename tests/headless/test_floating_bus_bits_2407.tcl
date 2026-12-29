# issue 2407: File > Check and Save counts the connections of every bit, and says which bits
# of a bus are left alone (chksave::connectivity_findings, chksave::bits, chksave::ranges,
# chksave::lonely_finding in src/xschem.tcl; `xschem expandlabel -nobox` in src/scheduler.c).
#
# A pin is one connection on every net its net name stands for. A bit with one connection is
# a finding, one line for its pin, its bits written as ranges, worded by what the pin is.
#   F2407-A*  the shapes the wish came from: three output bits of a converter that drive
#             nothing (the load is connected by name), a rail written 5*LO, a net beside a
#             vector whose element is on it too
#   F2407-B*  the three wordings: an output of a bundle, an input of a bundle (an ERROR), every
#             other pin; pins on nothing; gaps, lists and repeats written as ranges
#   F2407-P*  the sheet's own pins, bit for bit
#   F2407-S*  one-bit nets, the sheet's own pins and global nets: the findings are, line for
#             line, what the code before this issue said (fixtures/bus_bits_2407/gold)
#   F2407-C*  a click on the line selects the instance and highlights the bits it names
#   F2407-R*  the range writer: what it writes expands to the names it was given
#   F2407-X*  names that do not parse or hold a parameter: the check answers, counts none
#   F2407-E*  check_and_save itself: the sheet is saved, with an ERROR row too
#   F2407-D*  the report, and the parser's box (display arm only)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_floating_bus_bits_2407
#
# The golden findings were written by the code before this issue from the sheet scalar.sch:
# F2407_GOLD_OUT=<folder> makes this suite write the findings of the build under test there
# and compare nothing.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch floatbits2407]
set F [file normalize [file join [file dirname [info script]] fixtures bus_bits_2407]]
set GOLD [file join $F gold]
# the fixtures' own symbols are looked up beside them (the plain name: a script's own global)
set XSCHEM_LIBRARY_PATH "$F:$XSCHEM_LIBRARY_PATH"
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]

# a script's answer, or `ERR: <message>` where it raised
proc safe {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR: $r" }
  return $r
}
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
# the findings as the report writes them, `ERROR: ...` and `WARNING: ...`
proc lines {fs} {
  if {[string match {ERR: *} $fs]} { return $fs }
  return [lmap d $fs {string cat [string toupper [dict get $d sev]] {: } [dict get $d text]}]
}
# every finding of Check and Save on fixture sheet $sheet
proc found {sheet} {
  global F
  xschem load $F/$sheet.sch
  return [lines [safe {chksave::run}]]
}
# the finding of the sheet in memory whose text is $text, {} if there is none
proc finding {text} {
  foreach d [safe {chksave::run}] {
    if {![catch {dict get $d text} t] && $t eq $text} { return $d }
  }
  return {}
}
# what a click on finding $d selects and highlights: {selected names} {highlighted nets}
proc clicked {d} {
  xschem unhilight_all
  xschem unselect_all
  if {$d eq {}} { return NOROW }
  set r [safe {chksave::show $d}]
  if {[string match {ERR: *} $r]} { return $r }
  set r [list [list {*}[xschem selected_set]] [lsort [list {*}[xschem list_hilights]]]]
  xschem unhilight_all
  xschem unselect_all
  return $r
}
# the nets of the `open net` lines a SPICE netlist run says for the sheet in memory
proc open_nets {name} {
  global D
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_type spice
  xschem set netlist_name $name.spice
  set r {}
  foreach l [split [xschem netlist -messages] \n] {
    if {[regexp {^Warning: open net: (.*)$} $l -> n]} { lappend r $n }
  }
  return [lsort $r]
}

# ---- the golden findings: written, not compared, when F2407_GOLD_OUT names a folder
if {[info exists ::env(F2407_GOLD_OUT)]} {
  file mkdir $::env(F2407_GOLD_OUT)
  put [file join $::env(F2407_GOLD_OUT) scalar.findings] "[join [found scalar] \n]\n"
  puts "F2407_GOLD_OUT: the findings of scalar.sch written to $::env(F2407_GOLD_OUT)"
  exit 0
}

# ---- A: the shapes the wish came from
set OUT3 {WARNING: Output D[7:5] of xadc drives nothing (net T[7:5])}
check {F2407-A1 a converter's eight output bits on T[7:0], a load of five connected by the name T[4:0]: ONE warning, for the three bits that drive nothing, and no other line} \
  [found label] [list $OUT3]
check {F2407-A2 the nets a netlist run of that sheet calls open are the bits the line names} \
  [list [open_nets label] [safe {lsort [list {*}[chksave::bits {T[7:5]}]]}]] [list {{T[5]} {T[6]} {T[7]}} {{T[5]} {T[6]} {T[7]}}]
check {F2407-A3 a five-bit pin on the bundle 5*LO beside a source on LO: nothing is said (LO was said to have one connection)} \
  [found rail_ok] {}
set e [found elem]
check {F2407-A4 a resistor on the net a2 beside a vector RA[3..0] on a[3..0], whose element RA2 is on a2 too: a2 is not said to have one connection; the three ends of the vector that are alone are one line} \
  [list [lsearch -glob $e {*Net a2 has one connection*}] $e] \
  [list -1 [list {WARNING: Net a3,a[1..0] has one connection (RA3,RA[1..0] P)}]]

# ---- B: the three wordings, pins on nothing, ranges
check {F2407-B1 an input of five bits that nothing drives, and three bits of another: two ERROR lines, each names the bits of its pin and of its net} \
  [found in_alone] [list {ERROR: Input T[4:0] of xload is not driven (net U[4:0])} {ERROR: Input T[4:2] of xload2 is not driven (net V[4:2])}]
check {F2407-B2 a bidirectional bus pin is said as a net with one connection, its bits as ranges; a vector of four blocks: its outputs by element (x2[3:2]), its inputs whole, its bus pin whole; a one-bit output and input on one-bit nets in the words they always had} \
  [found io] [list \
    {ERROR: Input E of x2[3:0] is not driven (net e2[3:0])} \
    {WARNING: Net N[3:2] has one connection (x1 A[3:2])} \
    {WARNING: Net q has one connection (x1 Q)} \
    {WARNING: Net e has one connection (x1 E)} \
    {WARNING: Net M[15:0] has one connection (x2[3:0] A[3:0])} \
    {WARNING: Output Q of x2[3:2] drives nothing (net q2[3:2])}]
check {F2407-B3 pins on nothing: an input bus is not driven (ERROR), an output bus drives nothing, a bidirectional bus and every pin of one bit are unconnected as before} \
  [found unnamed] [list \
    {ERROR: Input T[4:0] of xload is not driven} \
    {WARNING: Pin VIN of xadc is unconnected} \
    {WARNING: Output D[7:0] of xadc drives nothing} \
    {WARNING: Pin A[3:0] of x1 is unconnected} \
    {WARNING: Pin Q of x1 is unconnected} \
    {WARNING: Pin E of x1 is unconnected}]
check {F2407-B4 bits with gaps are written as ranges and single bits; a list of nets is written as it stands; five bits on the one net LO name the pin whole} \
  [found ranges] [list \
    {ERROR: Input T[4:0] of xload is not driven (net LO)} \
    {WARNING: Output D[7],D[5:4],D[1:0] of xadc drives nothing (net T[7],T[5:4],T[1:0])} \
    {WARNING: Output D[7:0] of xadc2 drives nothing (net A[3:0],B,C,E[1:0])}]

check {F2407-B5 a label with a bus-like name that touches nothing and whose bits no pin is on is said; one whose bits a pin is on (T[4:0] beside a pin on T[7:0]) is not; a vector of two resistors alone on the one-bit net VSS reads as it did} \
  [found buslabel] [list {WARNING: Output D[7:0] of xadc drives nothing (net T[7:0])} {WARNING: Net VSS has one connection (RC[1:0] M)} {WARNING: Label B[3:0] connects to nothing}]
check {F2407-B6 one bit of a bus written as a net name (S[5], S[4]) under an output and an input of one bit: one net, said in the words such a net always had (it was not counted at all)} \
  [found onebit] [list {WARNING: Net S[5] has one connection (x1 Q)} {WARNING: Net S[4] has one connection (x1 E)}]

# ---- P: the sheet's own pins
check {F2407-P1 an output pin of the sheet on O[7:4] of a bus O[7:0]: those four bits leave the sheet, the other four drive nothing; an input pin of the sheet alone on P[3:0] is not said} \
  [found ports] [list {WARNING: Output D[3:0] of xadc drives nothing (net O[3:0])}]

# ---- S: one-bit nets, the sheet's own pins, global nets: as the code before said them
set want {}
catch {set want [split [string trimright [get [file join $GOLD scalar.findings]] \n] \n]}
check "F2407-S1 a sheet of one-bit nets (a net with one connection, pins on nothing, a pin of the sheet, the nets 0, VDD! and a global label, a label on nothing, a no-connect, an instance named as a slot, U5:3): every line is the one the code before this issue wrote ([llength $want] lines)" \
  [list [expr {[llength $want] >= 4}] [expr {[found scalar] eq $want}]] {1 1}
set said {}
foreach l [found scalar] { if {[regexp {^WARNING: Net (\S+) has one connection } $l -> n]} { lappend said $n } }
check {F2407-S2 on that sheet the nets said to have one connection are n1, q, n7 and u_q: a net with a pin of the sheet on it (IN, n2), the net 0, the net VDD! and the net of a global label (VDD) are not said} \
  $said {n1 q n7 u_q}

# ---- C: a click on the line
xschem load $F/label.sch
check {F2407-C1 a click on the line of the three output bits selects the converter and highlights T[7], T[6] and T[5], not the five that are connected} \
  [clicked [finding {Output D[7:5] of xadc drives nothing (net T[7:5])}]] [list xadc {{T[5]} {T[6]} {T[7]}}]
xschem load $F/in_alone.sch
check {F2407-C2 a click on the line of an input selects the load and highlights its three bits} \
  [clicked [finding {Input T[4:2] of xload2 is not driven (net V[4:2])}]] [list xload2 {{V[2]} {V[3]} {V[4]}}]
xschem load $F/elem.sch
check {F2407-C3 a click on a line whose nets are written a3,a[1..0] selects the vector and highlights a3, a1 and a0} \
  [clicked [finding {Net a3,a[1..0] has one connection (RA3,RA[1..0] P)}]] [list [list {RA[3..0]}] {a0 a1 a3}]
xschem load $F/unnamed.sch
check {F2407-C4 a click on the line of a pin on nothing selects its instance and highlights no net} \
  [clicked [finding {Output D[7:0] of xadc drives nothing}]] [list xadc {}]

# ---- R: the range writer
# From here on rows hand the check names that do not parse. The parser's box (`Syntax error in
# identifier expansion`) waits for an answer: it is counted, not shown.
set ::F2407_boxes 0
if {$display} {
  rename tk_messageBox F2407_real_box
  proc tk_messageBox {args} { incr ::F2407_boxes ; return ok }
}
check {F2407-R1 runs downwards and upwards, gaps, names with no index, two bases} \
  [safe {list [chksave::ranges {T[7] T[6] T[5]}] [chksave::ranges {T[0] T[1] T[2] T[4] U V[3] V[2]}] \
              [chksave::ranges {T[3]}] [chksave::ranges {LO}] [chksave::ranges {T[7] T[5] T[3]}]}] \
  [list {T[7:5]} {T[0:2],T[4],U,V[3:2]} {T[3]} LO {T[7],T[5],T[3]}]
check {F2407-R2 names of a `..` range go back into that spelling, the base taken from the name as written (d13 is bit 3 of d1); with no such name beside them they stay as they are} \
  [safe {list [chksave::ranges {a3 a2 b a0} {a[3..0],b}] [chksave::ranges {d13 d12 d10} {d1[3..0]}] [chksave::ranges {a3 a2} {}] \
              [chksave::ranges {a3 a2} {a3,a2}]}] \
  [list {a[3..2],b,a0} {d1[3..2],d10} {a3,a2} {a3,a2}]
set rt {}
foreach {names written} [list \
    {T[7] T[6] T[5] T[3] T[1] T[0]} {T[7:0]} {a3 a2 a0} {a[3..0]} {d13 d12 d11} {d1[3..0]} \
    {A[3] A[2] B C E[1] E[0]} {A[3:0],B,C,E[1:0]} {LO} {5*LO} {x[0] x[1] x[2] y[9] y[10]} {x[0:2],y[09:10]} \
    {q[2] q[4] q[6] q[7]} {q[0:7:2],q[7]} {b10 b9 b8} {b[10..8]}] {
  set w [safe {chksave::ranges $names $written}]
  set back [safe {split [lindex [split [xschem expandlabel -nobox $w]] 0] ,}]
  lappend rt [expr {[list {*}$back] eq [list {*}$names]}]
}
check {F2407-R3 what the writer writes expands to exactly the names it was given, in their order (eight lists: colon ranges, `..` ranges, a base that ends in a digit, a list, a repeat, a range written 09:10, a stride, a `..` range that crosses ten)} \
  $rt {1 1 1 1 1 1 1 1}
check {F2407-R4 the names a name stands for: a repeat and a list in the order of the netlist; a plain name and an unnamed net are themselves; nothing for a name that does not parse, for an index that is a parameter, for the tapped end of a tap on an unnamed net} \
  [safe {list [chksave::bits {2*A[1:0],B}] [chksave::bits VSS] [chksave::bits {#net3}] [chksave::bits {a[3..}] \
              [chksave::bits {a[w-1:0]}] [chksave::bits {#net1[4:0]}] [chksave::bits {}]}] \
  [list {{A[1]} {A[0]} {A[1]} {A[0]} B} VSS {{#net3}} {} {} {} {}]

# ---- X: names the check cannot expand
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"
put $D/badpin.sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=primitive\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -40 0 40 0 {}\nB 5 -42.5 -2.5 -37.5 2.5 {name=a\[3.. dir=in}\nB 5 37.5 -2.5 42.5 2.5 {name=Q dir=out}\n"
set t $HEAD
append t "C {$D/badpin.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=n\[2:0\]}\nC {devices/lab_pin.sym} 40 0 0 0 {name=l2 lab=q\[1:0\]}\n"
append t "C {bb_adc8.sym} 0 200 0 0 {name=xadc}\nC {devices/lab_pin.sym} -100 200 0 0 {name=l3 lab=CODE}\nC {devices/lab_pin.sym} 100 200 0 0 {name=l4 lab=T\[w-1:0\]}\n"
append t "C {devices/res.sym} 400 0 0 0 {name=R1 value=1k m=1}\nC {devices/lab_pin.sym} 400 -30 0 0 {name=l5 lab=CODE}\nC {devices/lab_pin.sym} 400 30 0 0 {name=l6 lab=VSS}\n"
append t "C {devices/res.sym} 600 0 0 0 {name=R2 value=1k m=1}\nC {devices/lab_pin.sym} 600 -30 0 0 {name=l7 lab=m\[3..}\nC {devices/lab_pin.sym} 600 30 0 0 {name=l8 lab=VSS}\n"
put $D/xpin.sch $t
xschem load $D/xpin.sch
set x [lines [safe {chksave::connectivity_findings}]]
check {F2407-X1 a pin whose name does not parse (on a net of three and on a net of two), a net whose index is a parameter, a net whose name does not parse: the check answers; the pins on good names are said by the nets of their own, whole (the pin name gives no bits); the two names that cannot be expanded are counted nowhere} \
  $x [list {ERROR: Input a[3.. of x1 is not driven (net n[2:0])} {WARNING: Output Q of x1 drives nothing (net q[1:0])}]

# ---- E: check_and_save itself, on copies of two sheets
foreach s {label in_alone} { file copy -force $F/$s.sch $D/$s.sch }
xschem load $D/label.sch
xschem instance {devices/res.sym} 1000 0 0 0 {name=R77 value=1k}
set st [catch {check_and_save} fs]
check {F2407-E1 check_and_save on a sheet with a floating output: no Tcl error, the line is among its findings, the sheet is saved (the file holds the new device)} \
  [list $st [expr {[lsearch -exact [lines $fs] $OUT3] >= 0}] [xschem get modified] [regexp {name=R77 } [get $D/label.sch]]] {0 1 0 1}
xschem load $D/in_alone.sch
xschem instance {devices/res.sym} 1000 0 0 0 {name=R78 value=1k}
set st [catch {check_and_save} fs]
check {F2407-E2 check_and_save on a sheet with inputs that nothing drives: the two ERROR lines stand first, the sheet is saved all the same, and the status line says both} \
  [list $st [lrange [lines $fs] 0 1] [xschem get modified] [regexp {name=R78 } [get $D/in_alone.sch]] \
        [regexp {^Check and Save: 2 errors, \d+ warnings?, saved$} [xschem get statusmsg]]] \
  [list 0 [list {ERROR: Input T[4:0] of xload is not driven (net U[4:0])} {ERROR: Input T[4:2] of xload2 is not driven (net V[4:2])}] 0 1 1]

# ---- D: on a display
if {$display} {
  wm geometry . {}
  xschem load $D/in_alone.sch
  focus -force .drw ; update
  xschem instance {devices/res.sym} 1200 0 0 0 {name=R79 value=1k}
  set st [catch {check_and_save} fs] ; update
  if {$st} { set fs {} }
  set txt {}
  catch {set txt [.chksave.t get 1.0 end]}
  check {F2407-D1 File > Check and Save on a display: the report opens, its first two lines are the ERROR lines of the two inputs, the sheet is saved} \
    [list $st [winfo exists .chksave] [lrange [split $txt \n] 0 1] [xschem get modified] [regexp {name=R79 } [get $D/in_alone.sch]] \
          [safe {string match {Check and Save: 2 errors, *, saved} [.chksave.sum cget -text]}]] \
    [list 0 1 [list {ERROR: Input T[4:0] of xload is not driven (net U[4:0])} {ERROR: Input T[4:2] of xload2 is not driven (net V[4:2])}] 0 1 1]
  set k 0 ; set tag {}
  foreach d $fs {
    if {[dict get $d text] eq {Input T[4:2] of xload2 is not driven (net V[4:2])}} { set tag f$k }
    incr k
  }
  xschem unselect_all ; xschem unhilight_all
  catch {eval [.chksave.t tag bind $tag <Button-1>]}
  check {F2407-D2 a click on the second line in the report selects xload2 and highlights V[4], V[3] and V[2]} \
    [list [list {*}[xschem selected_set]] [lsort [list {*}[xschem list_hilights]]]] [list xload2 {{V[2]} {V[3]} {V[4]}}]
  xschem unselect_all ; xschem unhilight_all
  catch {destroy .chksave} ; update
  # the parser's box: a clean netlist run first, so that the next name that does not parse would raise it
  put $D/clean.sch "${HEAD}C {devices/res.sym} 0 0 0 0 {name=R1 value=1k m=1}\nC {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=a}\nC {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=b}\n"
  put $D/pinonly.sch "${HEAD}C {$D/badpin.sym} 0 0 0 0 {name=x1}\nC {devices/lab_pin.sym} -40 0 0 0 {name=l1 lab=n\[2:0\]}\nC {devices/lab_pin.sym} 40 0 0 0 {name=l2 lab=q\[1:0\]}\n"
  put $D/badname.sch "${HEAD}C {devices/res.sym} 0 0 0 0 {name=RZ\[3.. value=1k m=1}\nC {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=a}\nC {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=b}\n"
  xschem load $D/clean.sch
  file mkdir $D/sim
  set ::netlist_dir $D/sim
  xschem set netlist_name clean.spice
  xschem netlist
  set ::F2407_boxes 0
  set b {}
  xschem load $D/pinonly.sch
  safe {chksave::connectivity_findings} ; update ; lappend b $::F2407_boxes
  xschem load $D/badname.sch
  xschem check_schematic ; update ; lappend b $::F2407_boxes
  check {F2407-D3 behind a clean netlist run: the count on a sheet whose PIN name does not parse raises no box; a check of a sheet whose INSTANCE name does not parse then raises it once, as it did (the count left the parser's flag as it found it)} \
    $b {0 1}
  rename tk_messageBox {} ; rename F2407_real_box tk_messageBox
} else {
  puts "skip: F2407-D1, F2407-D2, F2407-D3 -- 3 rows need a display (the report of Check and Save, the parser's box); the armed spelling is: tests/headless/run_suites.sh test_floating_bus_bits_2407"
}

set floor [expr {$display ? 27 : 24}]
if {$npass + $fail < $floor} {
  puts "FAIL: F2407-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
