# issue 2417: the search for a new instance name has an end
#
# A device placed, copied or pasted under a name that an instance holds gets a new name by a
# number (new_prop_string(), token.c). For a name of several pieces (`RA,RB`) the number
# reached one piece only, the other piece stayed in use under every number, and the search
# never ended: the program stood still at the second device.
#
#   P  a name of several pieces placed again: every piece gets a new name of its own, the
#      devices of the name stay as many as they were, no name is held twice
#   K  a name for which no number helps (`a*2`: the number is a count) keeps its name, one line
#      says so, and the netlist's check of names used twice names the pair
#   S  a name whose search by one number ended before gets the name it got before
#   F  a name that would come out as itself (`RA),RB`: each piece alone is held by nothing,
#      the whole name is) is no new name: the device keeps its attributes and the line is said,
#      placed, copied, pasted and at the rename of names used twice
#   B  the two guards of the search each under a row of its own: the bound (a piece that a
#      piece chosen before holds under every number) and the test before the search (a count
#      behind a star on a sheet with more names than the parser takes for one name)
#   D  the same by the Create Instance form on a display: the name typed into its field, two
#      presses in the sheet, a copy by the key c, undo by the key u
#
# Every name is handed to a CHILD under a timeout (new_name_search_child.tcl): a program whose
# search does not end reddens the row by the child's status, it does not stall the suite.
#
# Run: tests/headless/run_suites.sh [--nogui] test_new_name_search_ends_2417
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch nns2417]
# the regression hands this script as a path relative to tests/ and the child below is started
# from a folder of its own: the suite's folder is made absolute once, here
set here [file dirname [file normalize [info script]]]
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]
set xbin [info nameofexecutable]
set child [file join $here new_name_search_child.tcl]
set kidn 0
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }

# One bounded process. Answers the child's exit status (0: it ended by itself; the status of
# `timeout` where it did not) and sets ::fact(<word>) from its `NNS` lines, ::kidlog its lines.
proc kid {what names {arm nogui} {secs 20}} {
  global D xbin child kidn
  set w $D/kid[incr kidn] ; file mkdir $w
  array set ::env [list NNS_DIR $w NNS_WHAT $what NNS_NAMES $names NNS_XBIN $xbin \
    NNS_CHILD $child NNS_SECS $secs NNS_NG [expr {$arm eq {nogui} ? {--nogui} : {}}]]
  set st 0
  if {[catch {exec sh -c {cd "$NNS_DIR" && ulimit -v 2097152 && exec timeout "$NNS_SECS" "$NNS_XBIN" $NNS_NG --pipe -q --nolog --script "$NNS_CHILD" > "$NNS_DIR/out.log" 2>&1}} msg opt]} {
    set ec [dict get $opt -errorcode]
    set st [expr {[lindex $ec 0] eq {CHILDSTATUS} ? [lindex $ec 2] : -1}]
  }
  array unset ::fact ; set ::kidlog {}
  if {[file exists $w/out.log]} {
    set ::kidlog [split [get $w/out.log] \n]
    foreach l $::kidlog {
      if {[string match {NNS *} $l]} { set ::fact([lindex [split $l { }] 1]) [string range $l [expr {5 + [string length [lindex [split $l { }] 1]]}] end] }
    }
  }
  return $st
}
proc fact {word} { return [expr {[info exists ::fact($word)] ? $::fact($word) : {<none>}}] }
# the names of a child's sheet as a list, in the order the devices were placed
proc sheet {} { set f [fact names] ; return [expr {[catch {list {*}$f} l] ? $f : $l}] }
# every single name of the pieces of a list of names, and whether no two are the same
proc all_differ {names} {
  set all {}
  foreach n $names { foreach p [split $n ,] { lappend all [string toupper $p] } }
  return [list [llength $all] [expr {[llength [lsort -unique $all]] == [llength $all]}]]
}

# ---- P: a name of several pieces placed again
foreach {id names want} {
  P1  {aaaaa,bbbbb aaaaa,bbbbb}        {aaaaa,bbbbb aaaaa1,bbbbb1}
  P2  {RA,RB RA,RB RA,RB}              {RA,RB RA1,RB1 RA2,RB2}
  P3  {A,B1 A,B1}                      {A,B1 A1,B2}
  P4  {{x[1:0],y} {x[1:0],y}}          {{x[1:0],y} {x1[1:0],y1}}
  P5  {{y,x[1:0]} {y,x[1:0]}}          {{y,x[1:0]} {y1,x1[1:0]}}
  P6  {{x[1:0],y[1:0]} {x[1:0],y[1:0]}} {{x[1:0],y[1:0]} {x1[1:0],y1[1:0]}}
  P7  {a,b,c a,b,c}                    {a,b,c a1,b1,c1}
  P8  {a,,b a,,b}                      {a,,b a1,,b1}
  P9  {a, a,}                          {a, a1,}
  P10 {RA,RA RA,RA}                    {RA,RA RA1,RA2}
  P11 {RA,RB RA,RC}                    {RA,RB RA1,RC}
} {
  set st [kid place $names]
  check "$id the names of the sheet after [list $names] (the child ended by itself: status 0)" \
    [list $st [sheet]] [list 0 [list {*}$want]]
  if {$id eq {P2}} {
    check "P2b three devices of two pieces: six single names, no two the same, and the netlist names no pair" \
      [list [all_differ [sheet]] [fact twice]] {{6 1} 0}
  }
}

# ---- K: no number helps: the name stays, one line says so, the netlist names the pair
set LINE {Instance name a*2 is in use and no free name was found for it: the name is kept, rename one of the two instances}
set st [kid place {a*2 a*2}]
check "K1 `a*2` placed twice: the child ended by itself and both devices are named a*2" \
  [list $st [sheet]] {0 {a*2 a*2}}
check "K2 one line says that the name is kept, on the terminal and in the status line" \
  [list [llength [lsearch -all -exact $::kidlog $LINE]] [lindex [fact status] 0]] [list 1 $LINE]
check "K3 the netlist's check of names used twice names them" [expr {[fact twice] > 0}] 1

# ---- S: a name whose search by one number ended before gets the name it got before; S1 and
# S7, which lost a device by it, get a new name for each piece (issue 2423)
foreach {id names want} {
  S1 {x1,x2 x1,x2}          {x1,x2 x3,x4}
  S2 {RB RA,RB}             {RB RA,RB1}
  S3 {RB RB RB}             {RB RB1 RB2}
  S4 {{x[1:0]} {x[1:0]}}    {{x[1:0]} {x1[1:0]}}
  S5 {{x[1,0]} {x[1,0]}}    {{x[1,0]} {x1[1,0]}}
  S6 {R1 R1 R1}             {R1 R2 R3}
  S7 {RA1,RB1 RA1,RB1}      {RA1,RB1 RA2,RB2}
} {
  set st [kid place $names]
  check "$id the names of the sheet after [list $names] (status 0)" \
    [list $st [sheet]] [list 0 [list {*}$want]]
}

# ---- F: a name that would come out as itself is no new name
proc line {n} { return "Instance name $n is in use and no free name was found for it: the name is kept, rename one of the two instances" }
# how often the line for $n stands in the child's lines behind the fact $from up to the fact $to
proc said_between {n from to} {
  set a [lsearch -glob $::kidlog "NNS $from *"] ; set b [lsearch -glob $::kidlog "NNS $to *"]
  if {$a < 0 || $b < 0} { return {<no such fact>} }
  return [llength [lsearch -all -exact [lrange $::kidlog $a $b] [line $n]]]
}
foreach {id n} {F1 RA),RB  F2 a],b  F3 a@,b  F4 a',b} {
  set st [kid named [list $n $n]]
  check "$id `$n` placed twice: the second device has its attributes, the line is said once (status 0)" \
    [list $st [fact attrs] [llength [lsearch -all -exact $::kidlog [line $n]]] [lindex [fact status] 0]] \
    [list 0 [list "name=$n value=1k" "name=$n value=1k"] 1 [line $n]]
}
set n {RA),RB} ; set A "name=$n value=1k m=2"
set st [kid roads [list $n]]
check "F5 `$n` by its roads: the child ended by itself, the first device has its attributes, four lines in all" \
  [list $st [fact first] [llength [lsearch -all -exact $::kidlog [line $n]]] [fact rename]] \
  [list 0 [list $A] 4 [list $A $A $A]]
check "F6 a copy by copy_objects keeps its attributes and the line is said once" \
  [list [fact copy] [said_between $n first copy]] [list [list $A $A] 1]
check "F7 a paste keeps its attributes and the line is said once" \
  [list [fact paste] [said_between $n copy paste]] [list [list $A $A $A] 1]
check "F8 the rename of names used twice leaves the three devices their attributes and says the line for the second and the third" \
  [list [fact rename] [said_between $n paste rename]] [list [list $A $A $A] 2]

# ---- B: the two guards of the search, each under a row of its own
# B1: `a` is on the sheet; of `a,c,c*2` the piece a becomes a1, c stays, and c*2 holds the
# chosen c under every number, which the test before the search (it asks the table) does not
# see: the bound ends that search and the whole name is kept and said.
set st [kid named {a a,c,c*2}]
check "B1 `a` then `a,c,c*2`: the child ended by itself, the name is kept and said once" \
  [list $st [sheet] [llength [lsearch -all -exact $::kidlog [line a,c,c*2]]]] {0 {a a,c,c*2} 1}
# B2: two wide devices give the table more names than the parser takes for one name; `a*2`
# placed twice: no search is begun, for the number is a count and the names of two numbers are
# not equally many (issue 2423; before that the test before the search said so). A search would
# run number by number to the count the parser refuses and take that name.
set st [kid named {{x[40000:0]} {y[40000:0]} a*2 a*2}]
check "B2 `a*2` twice beside two wide devices: the child ended by itself, the name is kept and said once" \
  [list $st [lrange [sheet] 2 end] [llength [lsearch -all -exact $::kidlog [line a*2]]]] {0 {a*2 a*2} 1}

# ---- D: the Create Instance form on a display
if {!$display} {
  puts "skip: D1 to D7 the name typed into the Create Instance form, the presses, the copy by its key, undo (no display: the form is a window)"
} else {
  set st [kid keys {RA,RB} disp 120]
  check "D1 the child ended by itself and the form's field holds the typed name" \
    [list $st [fact form] [lindex [fact field] 0]] {0 1 RA,RB}
  check "D2 the first press: the device is placed and the next one waits under a new name" \
    [fact press1] {RA,RB RA1,RB1}
  check "D3 the second press: three devices in all" [fact press2] {RA,RB RA1,RB1 RA2,RB2}
  check "D4 six single names, no two the same, and the program answers" \
    [list [all_differ [fact press2]] [fact answers]] {{6 1} 1}
  check "D5 Escape drops the waiting one: two devices" [fact escape] {RA,RB RA1,RB1}
  check "D6 a copy of the first device by the key c is a third device, again no two names the same" \
    [list [llength [fact copy]] [all_differ [fact copy]]] {3 {6 1}}
  check "D7 the key u takes each away" [fact undo] {2 1 0}
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
