# Issue 2458. A net without a label keeps the #net<N> its wires carry in the file.
#   NK1  loading and naming the nets keeps the file's names, with autotrim_wires 0 and 1
#   NK2  deleting a wire renames no other net; a save and a load keep the names
#   NK3  a new net gets a number that is free
#   NK4  two nets joined: the lower number stays, whatever the order of the wires
#   NK5  two nets that carry one name: the one with the earlier wire keeps it, the other gets a free number
#   NK6  a user's net5 label: no unnamed net is #net5 (the netlist would short them)
#   NK7  a number the program doesn't write (#net07, #net1234567, #foo) is not kept
#   NK8  the netlist has the file's names
#   NK9  a net that was labelled, its label deleted, gets a free number
#   NK10 a label typed as #net2: no unnamed net gets that name too (it joined the two in the netlist)
# Run: tests/headless/run_suites.sh --nogui test_net_names_kept_2458
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set scr [test_scratch net_names_kept]
set npass 0
set fail 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name"; incr npass } else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL"; incr fail }
}
set hdr "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
# a sheet of wires {x1 y1 x2 y2 lab} and further lines, loaded
proc sheet {name wires {more {}}} {
  global scr hdr
  set t $hdr
  foreach w $wires {
    lassign $w x1 y1 x2 y2 lab
    append t "N $x1 $y1 $x2 $y2 {[expr {$lab eq {} ? {} : "lab=$lab"}]}\n"
  }
  set f [open [file join $scr $name.sch] w]; puts -nonewline $f $t$more; close $f
  xschem load [file join $scr $name.sch]
}
# the nets named anew: {y name ...} of the wires, by y then x
proc nets {} {
  xschem rebuild_connectivity 0
  set l {}
  for {set i 0} {$i < [xschem get wires]} {incr i} {
    lassign [xschem wire_coord $i] x1 y1
    lappend l [list [expr {int($y1)}] [expr {int($x1)}] [xschem getprop wire $i lab]]
  }
  set out {}
  foreach r [lsort -integer -index 0 [lsort -integer -index 1 $l]] { lappend out [lindex $r 0] [lindex $r 2] }
  return $out
}
set three {{0 0 100 0 #net7} {0 100 100 100 #net3} {0 200 100 200 #net5}}
set ::autosave_backup 0
foreach at {0 1} {
  set ::autotrim_wires $at
  sheet a$at $three
  check "NK1 autotrim_wires $at: the file's names" [nets] {0 #net7 100 #net3 200 #net5}
}
set ::autotrim_wires 0
sheet b $three
nets
xschem unselect_all
xschem select wire 0
xschem delete
check "NK2 a wire deleted: the others' names stay" [nets] {100 #net3 200 #net5}
xschem saveas [file join $scr b2.sch] schematic
xschem load [file join $scr b2.sch]
check "NK2 saved and loaded" [nets] {100 #net3 200 #net5}
xschem wire 0 300 100 300
xschem wire 0 400 100 400
check "NK3 new nets get free numbers" [nets] {100 #net3 200 #net5 300 #net1 400 #net2}
foreach {o ws} [list one {{0 0 100 0 #net7} {0 100 100 100 #net3} {100 0 100 100 {}}} two {{100 0 100 100 {}} {0 100 100 100 #net3} {0 0 100 0 #net7}}] {
  sheet j$o $ws
  check "NK4 joined nets, wire order $o: the lower number" [nets] {0 #net3 0 #net3 100 #net3}
}
sheet c {{0 0 100 0 #net4} {0 100 100 100 #net4} {0 200 100 200 #net1}}
check "NK5 one name on two nets" [nets] {0 #net4 100 #net2 200 #net1}
sheet d {{0 0 100 0 #net5} {0 100 100 100 {}} {0 200 100 200 #net6}} "C {devices/lab_pin} 0 100 0 0 {name=l1 lab=net5}\n"
check "NK6 a user's net5" [nets] {0 #net1 100 net5 200 #net6}
sheet e {{0 0 100 0 #net07} {0 100 100 100 #net1234567} {0 200 100 200 #foo} {0 300 100 300 #net2}}
check "NK7 numbers that are not kept" [nets] {0 #net1 100 #net3 200 #net4 300 #net2}
sheet f {{0 -30 0 -60 #net9} {0 30 0 60 #net4}} "C {devices/res} 0 0 0 0 {name=R1 value=1k}\nC {devices/res} 0 -90 0 0 {name=R2 value=1k}\nC {devices/res} 0 90 0 0 {name=R3 value=1k}\n"
set ::netlist_dir $scr
xschem set netlist_type spice
xschem netlist
set f [open [file join $scr f.spice]]; set t [read $f]; close $f
check "NK8 the netlist's nets of R1" [lrange [lindex [regexp -inline -line {^R1 .*$} $t] 0] 1 2] {net9 net4}
sheet g {{0 0 100 0 VX} {0 100 100 100 #net2}}
check "NK9 a label that is gone" [nets] {0 #net1 100 #net2}
sheet h {{0 0 100 0 {}} {0 100 100 100 {}} {0 200 100 200 {}}} "C {devices/lab_pin} 0 200 0 0 {name=l1 lab=#net2}\n"
check "NK10 a label typed as #net2" [nets] {0 #net1 100 #net3 200 #net2}
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"; puts "RESULT: ALL PASS ($npass checks)" } else { puts "OVERALL: notok"; puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
