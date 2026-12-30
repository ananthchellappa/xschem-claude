# issue 2423: a copy of a device that is two devices (`x1,x2`) is two devices
#
# A used name was made new by one number that replaced everything behind the first digit:
# `x1,x2` became the one device `x3`, and the netlist lost a device without a word. A new name
# now holds as many single names as the old one (same_width(), src/token.c), on every road:
#
#   W  a device placed under a used name: the shapes that lost devices
#   H  the shapes whose new name had the right width keep that name exactly
#   K  a name for which no number gives the width is kept, and one line says so
#   R  the roads: copy_objects, paste, setprop, the rename of names used twice
#   N  the netlist holds every device of the original and of the copy, each under its own name
#   D  the same by the Create Instance form, the presses and the key c (a display)
#
# Run: tests/headless/run_suites.sh [--nogui] test_copy_keeps_its_devices_2423
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name\n      got:  $got\n      want: $want" ; incr fail }
}
set D [test_scratch copywidth2423]
set here [file dirname [file normalize [info script]]]
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]
set ::autosave_backup 0
proc names {} {
  set r {}
  for {set k 0} {$k < [xschem get instances]} {incr k} { lappend r [xschem getprop instance $k name] }
  return $r
}
# an empty sheet with a resistor under each name, placed one after the other
proc place {args} {
  xschem clear force
  set x 0
  foreach n $args { xschem instance devices/res.sym $x 0 0 0 "name=\"$n\" value=1k" ; incr x 200 }
  return [names]
}
# the same, the names left as they are given (names used twice may come out)
proc place_as_given {args} {
  set ::disable_unique_names 1
  set r [place {*}$args]
  set ::disable_unique_names 0
  return $r
}

# ---- W: the shapes that lost devices, placed three times (W14: the parser reads the name with
# its blanks as x1[1]x2 and x1[0]x2, so x1[1:0] and x2 are free)
foreach {id n want} {
  W1  x1,x2         {x3,x4 x5,x6}
  W2  x1,x2,x3      {x4,x5,x6 x7,x8,x9}
  W3  RA1,RB1       {RA2,RB2 RA3,RB3}
  W4  RA1,RB        {RA2,RB1 RA3,RB2}
  W5  R12,R13       {R1,R2 R3,R4}
  W6  x1,x1         {x2,x3 x4,x5}
  W7  x1,x2[1:0]    {x2,x1[1:0] x3,x3[1:0]}
  W8  x1*2          {x2*2 x3*2}
  W9  {x1 , x2}     {x3,x4 x5,x6}
  W14 {x1[1:0] , x2} {{x1[1:0],x2} {x2[1:0],x1}}
  W15 {x1[1:0], x3}  {{x2[1:0],x1} {x3[1:0],x2}}
  W10 X1,x2         {X3,x4 X5,x6}
  W11 x1,           {x2, x3,}
  W12 U3:1,U3:2     {U1,U2 U3,U4}
} {
  check "$id the second and the third device under the name `$n`" [lrange [place $n $n $n] 1 end] [list {*}$want]
}
check "W13 only the piece that is held gets a new number" [lindex [place x2 x1,x2] 1] x1,x3

# ---- H: a new name of the right width is the one it always was
foreach {id n want} {
  H1  {x[3:0]}          {{x1[3:0]} {x2[3:0]}}
  H2  {x[1:0],y}        {{x1[1:0],y1} {x2[1:0],y2}}
  H3  {x1[1:0],x2[1:0]} {{x3[1:0],x4[1:0]} {x5[1:0],x6[1:0]}}
  H4  {x1[1:0],x3}      {{x2[1:0],x1} {x3[1:0],x2}}
  H5  RA,RB             {RA1,RB1 RA2,RB2}
  H6  R1                {R2 R3}
  H7  x1_a              {x1 x2}
  H8  U3:3              {U1 U2}
  H9  {x[1,0]}          {{x1[1,0]} {x2[1,0]}}
  H10 {x[w-1:0]}        {{x1[w-1:0]} {x2[w-1:0]}}
  H11 {x1[w-1:0],R2}    {{x2[w-1:0],R1} {x3[w-1:0],R3}}
  H12 {[3:0]}           {{1[3:0]} {2[3:0]}}
  H13 {x1[1:0]*2}       {{x2[1:0]*2} {x3[1:0]*2}}
} {
  check "$id the second and the third device under the name `$n`, as before" \
    [lrange [place $n $n $n] 1 end] [list {*}$want]
}

# ---- K: no number gives the width
foreach {id n} {K1 2*x1  K2 (x1,x2)} {
  set r [place $n $n]
  check "$id `$n` placed twice: the name is kept and the status line says so" \
    [list $r [lindex [list [xschem get statusmsg]] 0]] \
    [list [list $n $n] "Instance name $n is in use and no free name was found for it: the name is kept, rename one of the two instances"]
}

# ---- R: the roads
place x1,x2
xschem unselect_all ; xschem select instance 0
xschem copy_objects 200 0
check "R1 xschem copy_objects" [names] {x1,x2 x3,x4}
xschem unselect_all ; xschem select instance 0
xschem copy
xschem unselect_all
xschem paste 400 0
xschem unselect_all
check "R2 copy and paste" [names] {x1,x2 x3,x4 x5,x6}
place x1,x2 R9
xschem setprop instance R9 name x1,x2
check "R3 a name typed into a device that another holds (setprop)" [names] {x1,x2 x3,x4}
check "R4 the sheet for the next row holds the name three times" \
  [place_as_given x1,x2 x1,x2 x1,x2] {x1,x2 x1,x2 x1,x2}
xschem check_unique_names 1
check "R5 the rename of names used twice" [names] {x1,x2 x3,x4 x5,x6}
place_as_given RA,RB RD,RA
xschem check_unique_names 1
check "R6 the rename where the first piece is the device's own and the second is held" \
  [names] {RA,RB RD1,RA1}
place_as_given RA,RB RD,RE
xschem check_unique_names 1
check "R7 the rename leaves names that nothing shares" [names] {RA,RB RD,RE}

# ---- N: the netlist
place x1,x2 x1,x2
set ::netlist_dir $D
xschem set netlist_type spice
xschem set netlist_name w.net
xschem netlist
set fd [open $D/w.net] ; set t [read $fd] ; close $fd
check "N1 the netlist holds four devices, each under its own name" \
  [lsort [regexp -all -inline -line -nocase {^R?x\d+(?= )} $t]] {x1 x2 x3 x4}

# ---- D: the form, the presses and the key c (new_name_search_child.tcl, bounded)
if {!$display} {
  puts "skip: D1 to D4 the name typed into the Create Instance form, the presses, the copy by its key (no display: the form is a window)"
} else {
  array set ::env [list NNS_DIR $D NNS_WHAT keys NNS_NAMES x1,x2 \
    NNS_XBIN [info nameofexecutable] NNS_CHILD [file join $here new_name_search_child.tcl]]
  set st [catch {exec sh -c {cd "$NNS_DIR" && exec timeout 120 "$NNS_XBIN" --pipe -q --nolog --script "$NNS_CHILD" > "$NNS_DIR/out.log" 2>&1}}]
  set fd [open $D/out.log] ; set t [read $fd] ; close $fd
  proc fact {w} { return [expr {[regexp -line "^NNS $w (.*)$" $::t -> v] ? $v : {<none>}}] }
  check "D1 the first press: the device is placed and the next one waits under two new names" \
    [list $st [fact press1]] {0 {x1,x2 x3,x4}}
  check "D2 the second press" [fact press2] {x1,x2 x3,x4 x5,x6}
  check "D3 a copy of the first device by the key c" [fact copy] {x1,x2 x3,x4 x5,x6}
  check "D4 the key u takes each away" [fact undo] {2 1 0}
}

xschem clear force
xschem set_modify 0
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
