# issue 2424: the netlist filter takes the whole multiplier off a subcircuit's line
#
# src/spice.awk and src/spectre.awk take ` m=<number>` off a `.subckt` line: a symbol's m is the
# multiplier of the instance, and ngspice drops an instance's multiplier where the subcircuit
# declares m. The rule matched digits alone: of ` m=0.5` it took ` m=0` and left `.5` as a word.
#
#   F  one line through the filter, SPICE (F) and Spectre (G)
#   N  a sheet with a block whose symbol sets m=0.5, netlisted in both formats
#   S  the simulator: the instance's multiplier counts (stock ngspice, where there is one)
#
# Run: tests/headless/run_suites.sh [--nogui] test_netlist_filter_multiplier_2424
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name\n      got:  $got\n      want: $want" ; incr fail }
}
set D [test_scratch filterm2424]
set ::autosave_backup 0
proc put {f t} { set fd [open $f w] ; puts $fd $t ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
# one line through a filter, its words
proc through {awk line} {
  put $::D/in.txt "$line\n* last"
  exec awk -f $::XSCHEM_SHAREDIR/$awk -- $::D/in.txt > $::D/out.txt
  return [join [regexp -all -inline {\S+} [lindex [split [get $::D/out.txt] \n] 0]]]
}
# ---- F, G: a value that begins with a digit goes whole, anything else stays as it was
foreach {id in want} {
  1  {a b m=0.5}        {a b}
  2  {a b m=0.5 w=1}    {a b w=1}
  3  {a b m=0.5u w=1}   {a b w=1}
  4  {a b m=1e-3 w=1}   {a b w=1}
  6  {a b m=0.5,w=1}    {a b w=1}
  7  {a b m=05 w=1}     {a b w=1}
  8  {a b m=0 w=1}      {a b w=1}
  9  {a b m=1 w=1}      {a b w=1}
  10 {a b m=12}         {a b}
  11 {a b nfm=0.5 w=1}  {a b nfm=0.5 w=1}
  12 {a b M=0.5 w=1}    {a b M=0.5 w=1}
  13 {a b w=0.5}        {a b w=0.5}
  5  {a b m=.5 w=1}     {a b m=.5 w=1}
  16 {a b m={0.5} w=1}  {a b m={0.5} w=1}
} {
  check "F$id spice.awk: .subckt foo $in" [through spice.awk ".subckt foo $in"] ".subckt foo $want"
  check "G$id spectre.awk: subckt foo $in" [through spectre.awk "subckt foo $in"] "subckt foo $want"
}
# the Verilog-A block of issue 2405 declares its m this way: the rule leaves it
check "F14 spice.awk leaves m={1}" [through spice.awk {.subckt foo a b m={1} w=1}] {.subckt foo a b m={1} w=1}
check "F15 an instance's m=0.5 stays" [through spice.awk {x1 a b foo m=0.5}] {x1 a b foo m=0.5}

# ---- N: a sheet
# (S2, S3: a block that reads m in its body, R = 1k/m)
put $D/blk.sym {v {xschem version=3.4.8RC file_version=1.3}
K {type=subcircuit format="@name @pinlist @symname w=@w m=@m" spectre_format="@name ( @pinlist ) @symname w=@w m=@m" template="name=x1 m=0.5 w=2"}
B 5 -2.5 -32.5 2.5 -27.5 {name=A dir=inout}
B 5 -2.5 27.5 2.5 32.5 {name=B dir=inout}}
put $D/blk.sch {v {xschem version=3.4.8RC file_version=1.3}
C {devices/iopin.sym} 0 0 0 0 {name=p1 lab=A}
C {devices/iopin.sym} 0 100 0 0 {name=p2 lab=B}
C {devices/res.sym} 200 30 0 0 {name=R1 value=1k}
C {devices/lab_pin.sym} 200 0 0 0 {name=l1 lab=A}
C {devices/lab_pin.sym} 200 60 0 0 {name=l2 lab=B}}
put $D/top.sch {v {xschem version=3.4.8RC file_version=1.3}
C {blk.sym} 0 0 0 0 {name=x1 m=3 w=2}
C {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=in}
C {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=0}}
set XSCHEM_LIBRARY_PATH $XSCHEM_LIBRARY_PATH:$D
set ::netlist_dir $D
proc words {file re} {
  foreach l [split [get $file] \n] { if {[regexp -nocase $re $l]} { return [join [regexp -all -inline {\S+} $l]] } }
  return {<no such line>}
}
# the Spectre netlister writes a block's parameters on a line of their own, which the rule of
# spectre.awk does not touch: they stand there as the symbol sets them, as before
foreach {id type re want} {
  N1 spice   {^\.subckt blk}  {.subckt blk A B w=2}
  N2 spectre {^parameters}    {parameters m=0.5 w=2}
} {
  xschem load $D/top.sch
  xschem set netlist_type $type
  xschem set netlist_name top.$type
  xschem netlist
  check "$id the line with the parameters of a block whose symbol sets m=0.5 ($type)" [words $D/top.$type $re] $want
}
xschem set netlist_type spice
check "N3 the instance keeps the multiplier of its placement" [words $D/top.spice {^x1 }] {x1 in 0 blk w=2 m=3}

# ---- S: the simulator
set ng /usr/bin/ngspice
if {![file executable $ng]} {
  puts "skip: S1 the current of a block placed three times over (no $ng)"
} else {
  set deck "* t\nv1 in 0 1\n[words $D/top.spice {^x1 }]\n[words $D/top.spice {^\.subckt blk}]\nr1 A B 1k\n.ends"
  put $D/s.cir "$deck\n.control\nop\nprint i(v1)\n.endc\n.end"
  catch {exec timeout 60 $ng -b $D/s.cir < /dev/null 2>@1} t
  set i {<none>} ; regexp {i\(v1\) = (\S+)} $t -> i
  check "S1 one block of 1k placed with m=3 at 1 V draws 3 mA" [expr {[string is double -strict $i] ? [format %.6g $i] : $i}] -0.003
}
foreach {id decl word want} {
  S2 m=.5    {m=.5 stands on the line, as before: the body reads the placement's m once}   -0.002
  S3 m={0.5} {m={0.5}, the cure for a value that begins with a digit, reads the same}      -0.002
} {
  if {![file executable $ng]} { puts "skip: $id $word (no $ng)" ; continue }
  put $D/b.txt ".subckt b A B $decl\nr1 A B r='1k/m'\n.ends"
  exec awk -f $::XSCHEM_SHAREDIR/spice.awk -- $D/b.txt > $D/b.out
  put $D/s.cir "* t\nv1 in 0 1\nx1 in 0 b m=2\n[get $D/b.out]\n.control\nop\nprint i(v1)\n.endc\n.end"
  catch {exec timeout 60 $ng -b $D/s.cir < /dev/null 2>@1} t
  set i {<none>} ; regexp {i\(v1\) = (\S+)} $t -> i
  check "$id $word" [expr {[string is double -strict $i] ? [format %.6g $i] : $i}] $want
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
