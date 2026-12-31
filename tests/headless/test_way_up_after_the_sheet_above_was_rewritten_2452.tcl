## Issue 2452: THE WAY UP WHEN THE FILE OF THE SHEET ABOVE WAS WRITTEN MEANWHILE. A net is
## highlighted in a block, the sheet above is saved by another tab, another xschem or a
## version-control tool with devices taken out or added before the block, and the designer goes
## up: xschem ended with a signal, or lit the net of another device. File:
## doc/claude/issues/2452-*.md
##
## Each row is a run of its own, as the fault ends the program.
## U1 nothing written  U2 two devices fewer  U3 the block alone is left  U4 two more devices
## U5 the block itself is gone: nothing is lit on the sheet above, and the program goes on
## U6 a block of three (x[2:0]), entered at its second copy, with devices taken out before it
source [file join [file dirname [info script]] scratch.tcl]
set fail 0; set npass 0
proc check {name got exp} {
  if {$got eq $exp} { puts "ok:   $name"; incr ::npass } else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr ::fail }
  flush stdout
}
set S [test_scratch way_up_2452]
proc wfile {f b} { set p [open $f w] ; puts $p $b ; close $p }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
wfile $S/ch.sym "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=X1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}\nB 5 -22.5 -2.5 -17.5 2.5 {name=P dir=inout}"
wfile $S/ch.sch "$head\nN 0 0 100 0 {lab=P}\nC {devices/iopin.sym} 0 0 0 0 {name=p1 lab=P}"
## the sheet above: `n` blocks Y0, Y1 ... on the nets N0, N1 ..., then the block `name` on `lab`
proc above {f n name lab} {
  set b $::head
  for {set i 0} {$i < $n} {incr i} {
    set y [expr {-200 - 100 * $i}]
    append b "\nC {$::S/ch.sym} 100 $y 0 0 {name=Y$i}\nC {devices/lab_pin.sym} 80 $y 0 0 {name=m$i lab=N$i}"
  }
  if {$name ne {}} { append b "\nC {$::S/ch.sym} 100 0 0 0 {name=$name}\nC {devices/lab_pin.sym} 80 0 0 0 {name=l1 lab=$lab}" }
  wfile $f $b
}
proc run {row name lab n0 n1 {gone 0} {copy {}}} {
  set f $::S/$row.sch ; set g $::S/$row.after.sch
  above $f $n0 $name $lab ; above $g $n1 [expr {$gone ? {} : $name}] $lab
  wfile $::S/$row.tcl "xschem load {$f}\nxschem unselect_all ; xschem select instance {$name}\nputs \"DOWN \[xschem descend $copy\] \[xschem get sch_path\]\"\nxschem unselect_all ; xschem select instance p1 ; xschem hilight ; xschem unselect_all\nfile copy -force {$g} {$f}\nxschem go_back\nputs \"UP \[xschem get sch_path\] \[xschem get instances\] {\[lsort \[xschem list_hilights\]\]}\"\nexit 0"
  set rc [catch {exec timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --script $::S/$row.tcl < /dev/null 2>@1} out]
  set r {} ; foreach l [split $out \n] { if {[regexp {^(DOWN|UP) (.*)$} $l -> a b]} { lappend r $b } elseif {[string match {FATAL*} $l]} { lappend r $l } }
  return $r
}
check "U1 the sheet above as it was: the net of the block's pin is lit" [run U1 X1 VDD 5 5] {{1 .X1.} {. 12 {VDD}}}
check "U2 two devices taken out before the block: the same net, no other" [run U2 X1 VDD 5 3] {{1 .X1.} {. 8 {VDD}}}
check "U3 the block alone is left" [run U3 X1 VDD 5 0] {{1 .X1.} {. 2 {VDD}}}
check "U4 two devices added before the block: the same net, no other" [run U4 X1 VDD 5 7] {{1 .X1.} {. 16 {VDD}}}
check "U5 the block itself taken out: nothing is lit above, and the program goes on" [run U5 X1 VDD 5 3 1] {{1 .X1.} {. 6 {}}}
check "U6 the second copy of a block of three, two devices taken out: the net of that copy" [run U6 {X[2:0]} {D[2:0]} 5 3 0 2] {{1 .X[1].} {. 8 {{D[1]}}}}
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
exit [expr {$fail == 0 ? 0 : 1}]
