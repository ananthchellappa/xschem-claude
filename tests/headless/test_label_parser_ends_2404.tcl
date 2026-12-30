# issue 2404: the label parser ends (the index rules, expandlabel_range_count(),
# expandlabel_mult_too_many() and expandlabel_join_too_many() in src/expandlabel.y).
#
# A range with a step of zero or below (`a[3..0..0]`, `a[0..3..-1]`) never left the loop that
# makes its indices, and a range of very many (`a[400000000..0]`) took all the memory there
# is: the program died at a check of the sheet where one stood as an instance name or a net
# label, and at a netlist where one stood as a pin name. The parser now works the count out
# before it makes an index, and answers a step of zero or below, and more names than its
# bound, as it answers any name it cannot read: the name stands as written, the multiplicity
# is -1.
#   L2404-M*  nothing else moves: a matrix of names of every form the grammar knows, each
#             answered byte for byte as the program before this issue answered it
#   L2404-E*  the names that did not end, family by family, and the bound itself
#   L2404-R*  the roads a name reaches the parser by: an instance name, a net label and a pin
#             name at a check, a pin name and an instance name at a netlist, Check and Save
#   L2404-K*  a refused name leaves nothing allocated (the allocation log of two processes)
#   L2404-T*  the parser's word on the terminal: which of the two reasons, and what to write
#             instead; a plain syntax error keeps the line it had
#   L2404-D*  on a display: File > Check and Save saves; the parser's box and its text, for
#             both reasons, at a netlist and at a check (display arm only)
#   L2404-W*  issue 2413: a piece of a name longer than the lexer takes (its array of YYLMAX
#             characters) is refused with a line that says so; before, the lexer's fatal
#             error ended the program, and a longer piece still wrote past a buffer. The
#             edge is the lexer's own: the names just inside it are answered as before
#   L2404-S*  issue 2415: an instance name with a colon. The text behind the colon was read
#             into a block of the size of a pointer wherever a pin's number is asked (a
#             slotted device, `U1:2`): a vector name with colons wrote past it at the load
#             of the sheet, a long one ended the program there
#   L2404-G*  issue 2416: a text read into a block of fixed size. atof_eng() (the number
#             with an engineering suffix of a graph's bounds and cursors) read the letters
#             behind the number into its array with no bound: a graph whose x1 was a number
#             and 300 letters ended the program at the draw. And `xschem getprop
#             instance_pin` used a slot it had not read where no number stands behind the
#             colon of the instance name
#   L2404-Y*  issue 2412: the keyboard after the box. The box is raised when the program is
#             idle, and by then a netlist with an ERC error has shown the Info window: the
#             Netlist key pressed in the sheet must be in the sheet again for its next press
#   L2404-B*  issue 2412: the REAL box. The D rows put a proc that returns at once in the
#             box's place, so they never met what the box's own event loop runs; a second
#             netlist with an instance name the parser cannot read ended the program there
#             (signal 11) and D3 stayed green. Here the box comes up, runs its event loop and
#             is answered by its own button, on every road a refused name takes: an instance
#             name, a net label, a pin name; netlists, checks, Check and Save, redraws and
#             highlights in a row; the name changed between; a second window open
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_label_parser_ends_2404
#
# EVERY ROW THAT HANDS A NAME TO THE PARSER RUNS IN A CHILD PROCESS
# (label_parser_ends_child.tcl) under a memory ceiling and a timeout, see kid: a red row is a
# child that died, never this process and never a machine without memory. That holds for
# the matrix too: its names end today, and they are the names that do not end after a slip
# in one of the loops that make indices. Keep it so for every name added here: this file
# itself calls `xschem expandlabel` nowhere.
#
# The matrix fixture was written by the program before this issue: LPE2404_GOLD_OUT=<file>
# makes this suite write the answers of the build under test there (through the same child)
# and run no row.
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch lpe2404]
# the regression hands this script as a path relative to tests/ and the child below is started
# from a folder of its own: the suite's folder is made absolute once, here
set here [file dirname [file normalize [info script]]]
set GOLD [file join $here fixtures label_parser_2404 matrix.txt]
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]
proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }

# ---- M: nothing else moves
# Two dots, colons, steps, repeats, lists inside an index, lists, multipliers on either side,
# nested lists, names with no index, an index that is a parameter, trailers, a comment line,
# two long ones, and names the parser refused before this issue too. No name of the E rows
# is here: the program that wrote the fixture does not end on those.
set matrix {
  {a[3..0]} {a[0..3]} {a[7..4]} {a[-1..1]} {a[1..-2]} {a[0..0]} {a[10..8]} {a[3..0]b} {A[1..0]_n}
  {a[3:0]} {a[0:3]} {a[7:4]} {a[2:2]} {a[3:0]_n} {DATA[15:12]} {a[-2:1]}
  {a[6:0:2]} {a[0:6:2]} {a[6..0..2]} {a[0..6..3]} {a[7:0:3]} {a[3..3..2]} {a[5..5..1]}
  {a[0:9:10]} {a[9..0..4]x} {a[0:7:100]} {a[7..0..7]} {a[-3..3..3]}
  {a[1:0:2:3]} {a[0:1:2:3]} {a[3..2..4..2]} {a[3:0:1:0]} {a[3..0..1..0]} {a[3:0:1:-1]}
  {a[1:0:-2:2]} {a[2:0:0:2]} {a[0..1..10..2]s}
  {a[3,1]} {a[5,3:2]} {a[7:6,3:2,0]} {a[4:0:2,9]} {a[1:0:2:2,7]} {a[3..2,7]} {a[3..2,5..4]}
  {a[6..0..3,1]} {a[1..0..2..2,9]} {a[9,1:0:2:2]} {a[0,2:6:2]} {a[1..0,6..0..3]}
  {a[1..0,1..0..2..2]} {a[7,3..2]}
  {a,b,c} {a , b} {a[1:0],b} {b,a[1..0]} {a[1:0],b[2:1],c} {x1,x2,x3,x4} {a[3],b[2]}
  {2*a} {a*2} {3*a[1:0]} {a[1:0]*3} {2*(a,b)} {(a,b)*2} {2*a,b} {a,2*b} {2*a[1..0],c*2}
  {2*(a[1:0],b)*2} {0*a} {a*0} {2*(0*a)} {0*a,b} {a,0*b} {1*a} {a*1} {-1*a} {a*-1} {2*3*a}
  {a*2*3} {2 * a} {a * 2}
  {2*(a,3*(b,c))} {((a,b))} {(a)} {2*((a[1:0],b)*2,c)} {(a[1..0],(b,c[2:1]))*2}
  {a[3]} {a} {a[b]} {$a,b} {net1} {a.b} {a:b} {#net,net2} {a<3>,b} {1,2,3} {3} {a b,c}
  {a[w-1:0]} {a[0:w-1]} {a[w..0]} {a[n:m:2]} {a[w-1:0],b} {2*a[w:0]} {(a[w:0],b)*2}
  {a[3:0]_b} {a[1:0]x,c} {a[1..0]n} {2*a[1:0]_s}
  {* a,b} {a[1023..0]} {64*a[15:0]}
  {a[3..} {a[} {a,,b} {a[3:0} {a**2} {a[3:0:]} {,a}
}
# (the rows of the matrix stand behind the child they need, below)

# ---- the child: one bounded process for every name that is handed to the parser
set xbin [info nameofexecutable]
set child [file join $here label_parser_ends_child.tcl]
set kidn 0
# Answers {status facts}: status 0 where the child ended by itself with exit 0, facts its
# `LPE` lines. The ceiling is 2 GB of address space, the timeout $secs seconds: a program
# without the cure dies at the first within a second or two (measured), it does not wait.
proc kid {what role name {arm nogui} {secs 60} {more {}}} {
  global D xbin child kidn
  set w $D/kid[incr kidn] ; file mkdir $w
  array set ::env [list LPE_DIR $w LPE_ROLE $role LPE_WHAT $what LPE_NAME $name LPE_XBIN $xbin \
    LPE_CHILD $child LPE_SECS $secs LPE_NG [expr {$arm eq {nogui} ? {--nogui} : {}}] LPE_MORE $more]
  set st [catch {exec sh -c {cd "$LPE_DIR" && ulimit -v 2097152 && exec timeout "$LPE_SECS" "$LPE_XBIN" $LPE_NG --pipe -q --nolog $LPE_MORE --script "$LPE_CHILD" > "$LPE_DIR/out.log" 2>&1}}]
  set facts {} ; set ::kidlog {}
  if {[file exists $w/out.log]} {
    set ::kidlog [split [get $w/out.log] \n]
    foreach l $::kidlog { if {[string match {LPE *} $l]} { lappend facts [string range $l 4 end] } }
  }
  return [list $st $facts]
}
# of the last child: the parser's line on the terminal for $name and the line under it
proc said {name} {
  set k [lsearch -exact $::kidlog "syntax error in $name"]
  if {$k < 0} { return {} }
  return [lrange $::kidlog $k [expr {$k + 1}]]
}
# the two lines the parser adds to its word, as the program says them
set WHY_STEP {The step of a range, its third number, is zero or below here. Write a step of 1 or more (a[6..0..2] is a6,a4,a2,a0), or leave the step out.}
set WHY_MANY {This would expand to more than 65536 names. Write a shorter range or a smaller multiplier.}
# what a `list` child answers where every name of $names is refused: the name as written
# (the child counts the commas of what it was answered, here those of the name itself)
proc refused {names} {
  set f {} ; set k 0
  foreach n $names { lappend f "list [incr k] m=-1 names=[llength [split $n ,]] head=[string range $n 0 23]" }
  return [list 0 [concat $f END]]
}

# ---- M, the rows: the matrix is answered by ONE child, which writes each answer to a file
put $D/matrix_names.txt $matrix
set r [kid matrix - $D/matrix_names.txt]
set answers {}
if {[file exists $D/kid$kidn/answers.txt]} { set answers [split [string trimright [get $D/kid$kidn/answers.txt] \n] \n] }
if {[info exists ::env(LPE2404_GOLD_OUT)]} {
  if {[lindex $r 0] != 0 || [llength $answers] != [llength $matrix]} {
    puts "the child did not answer the whole matrix ([llength $answers] of [llength $matrix]): nothing written"
    exit 1
  }
  put $::env(LPE2404_GOLD_OUT) "[join $answers \n]\n"
  puts "wrote [llength $answers] answers to $::env(LPE2404_GOLD_OUT); no row was run"
  exit 0
}
set gold [split [string trimright [get $GOLD] \n] \n]
check {L2404-M1 the matrix holds at least 80 names, no name twice} \
  [list [expr {[llength $matrix] >= 80}] [expr {[llength [lsort -unique $matrix]] == [llength $matrix]}]] {1 1}
set differ {}
foreach n $matrix a $answers g $gold { if {$a ne $g} { lappend differ $n } }
check {L2404-M2 the child that answers the matrix ends by itself, and every name is answered byte for byte as the program before this issue answered it (the child's end, its last word, the names that differ or were not answered)} \
  [list [lindex $r 0] [lindex $r 1 end] $differ] {0 END {}}
set gnames {} ; foreach g $gold { lappend gnames [lindex $g 0] }
check {L2404-M3 the fixture holds the names of the matrix, in its order, no more and no fewer} \
  [expr {$gnames eq [lrange $matrix 0 end]}] 1
check {L2404-M4 this file hands no name to the parser itself: its text holds no call of the expander (every name goes through the child)} \
  [string first [string cat {[xschem expand} label] [get [info script]]] -1

# ---- E: the names that did not end
set z {{a[3..0..0]} {a[3:0:0]} {a[3..3..0]} {a[0:3:0]}}
check {L2404-E1 a step of zero, two dots and colons, up, down and on one index: the name stands as written, multiplicity -1} \
  [kid list - $z] [refused $z]
set z {{a[0..3..-1]} {a[3..0..-1]} {a[3:0:-2]} {a[0:3:-2]}}
check {L2404-E2 a step below zero, in either direction: refused the same way} [kid list - $z] [refused $z]
set z {{a[400000000..0]} {a[0:400000000]} {a[65536..0]} {a[-2000000000:2000000000]} {a[65535:0:1:2]} {a[0..131072..2]}
       {a[-2147483648:2147483647]} {a[2147483647..-2147483648]}}
check {L2404-E3 a range, a repeat and a stepped range of more names than the bound, and the range over every number there is, up and down: refused before an index is made} \
  [kid list - $z] [refused $z]
set z {{b[3:0,400000000:0]} {b[1..0,3..0..0]} {b[1,0:3:0]} {b[1..0,65535..0]} {b[1,400000000:0:1:1]}
       {a[1:0,-2147483648:2147483647]} {a[65535:0,7]}}
check {L2404-E4 the same in a later piece of an index: the pieces before it are counted in, also for the range over every number there is and for ONE index after a range that is full} [kid list - $z] [refused $z]
set z {{2000000*a} {a*65537} {65*a[1023..0]} {a[1023..0]*65} {(a[w:0],b)*32768*2} {a[65535..0],b} {b,a[65535..0]}}
check {L2404-E5 a multiplier on either side and a join that would hold more names than the bound, also where an index is a parameter: refused} \
  [kid list - $z] [refused $z]
check {L2404-E6 the bound itself is answered, by a range, a multiplier, a repeat, a stepped range and a list whose index is a parameter; a step wider than the range, and one that passes the largest number, give their indices} \
  [kid list - {{a[65535..0]} {64*a[1023..0]} {a[1023:0:0:64]} {a[0..131070..2]} {(a[w:0],b)*32768}
               {a[-2000000000..2000000000..2000000000]} {a[0..2147483647..2000000000]} {a[3..0..9]}}] \
  [list 0 [list {list 1 m=65536 names=65536 head=a65535,a65534,a65533,a65} \
    {list 2 m=65536 names=65536 head=a1023,a1022,a1021,a1020,} \
    {list 3 m=65536 names=65536 head=a[1023],a[1022],a[1021],} \
    {list 4 m=65536 names=65536 head=a0,a2,a4,a6,a8,a10,a12,a} \
    {list 5 m=0 names=65536 head=a[w:0],a[w:0],a[w:0],a[w} {list 6 m=3 names=3 head=a-2000000000,a0,a2000000} \
    {list 7 m=2 names=2 head=a0,a2000000000} {list 8 m=1 names=1 head=a3} END]]

# ---- R: the roads
set odd {a[3..0..0]}
check {L2404-R1 an instance name with a step of zero: a check of the sheet ends, and a second one} \
  [kid check name $odd] {0 {{loaded instances=3} {check alive boxes=0} {box {}} {check-again alive boxes=0} END}}
check {L2404-R2 a net label with a step of zero: a check ends} \
  [kid check net $odd] {0 {{loaded instances=3} {check alive boxes=0} {box {}} {check-again alive boxes=0} END}}
check {L2404-R3 a pin name with a step of zero: the netlist is written, twice} \
  [kid netlist pin $odd] {0 {{loaded instances=3} {netlist status=0 file=1 as-written=0 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}}
check {L2404-R4 a pin name with a step of zero: a check ends} \
  [kid check pin $odd] {0 {{loaded instances=3} {check alive boxes=0} {box {}} {check-again alive boxes=0} END}}
check {L2404-R5 an instance name with a step of zero: the netlist is written and holds the name as it is written} \
  [kid netlist name $odd] {0 {{loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}}
set r [kid chksave name $odd]
check {L2404-R6 Check and Save's own run on that sheet answers, with no Tcl error} \
  [list [lindex $r 0] [regexp {^chksave status=0 findings=[0-9]+ boxes=0$} [lindex $r 1 1]] [lindex $r 1 end]] {0 1 END}
check {L2404-R7 a step below zero as an instance name: a check ends} \
  [kid check name {a[0..3..-1]}] {0 {{loaded instances=3} {check alive boxes=0} {box {}} {check-again alive boxes=0} END}}
check {L2404-R8 a range of four hundred million as a net label: the netlist is written and holds the label as it is written} \
  [kid netlist net {a[400000000..0]}] {0 {{loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}}

# ---- K: a refused name leaves nothing allocated
# With one allocation id for every call only a slope means something: two processes hand the
# same refused names to the parser a different number of times, and src/track_memory.awk
# reads what each left allocated at its end.
proc left_allocated {rounds} {
  global D kidn
  set r [kid leak - $rounds nogui 120 "-d 3 -l $D/alloc_$rounds.log"]
  set ::leakfacts($rounds) [lindex $r 1]
  if {[lindex $r 0] != 0 || ![file exists $D/alloc_$rounds.log]} { return "ERR:$r" }
  set awk [file normalize [file join $::here .. .. src track_memory.awk]]
  if {[catch {exec awk -f $awk $D/alloc_$rounds.log nosource} rep]} { return "ERR:$rep" }
  if {[regexp {Total leaked memory = ([0-9]+)} $rep -> n]} { return $n }
  return NOTOTAL
}
set k1 [left_allocated 3] ; set k2 [left_allocated 43]
check {L2404-K0 both processes gave a total that track_memory.awk could read} \
  [list [string is integer -strict $k1] [string is integer -strict $k2]] {1 1}
check {L2404-K1 forty rounds more of names the parser refuses (a syntax error, a step of zero, too many names in a range, in a later piece, by a multiplier, by the join of two ranges that fit one by one, by one index after a full range, a piece longer than the lexer takes) leave not one byte more allocated} \
  [list $k1 $k2] [list $k1 $k1]
check {L2404-K2 ...and the two processes did not do the same work (their allocation logs differ in size)} \
  [expr {[file exists $D/alloc_3.log] && [file exists $D/alloc_43.log] && [file size $D/alloc_3.log] < [file size $D/alloc_43.log]}] 1
check {L2404-K3 ...and every name of that list was refused in every round} \
  [list $::leakfacts(3) $::leakfacts(43)] {{{leak rounds=3 names=13 refused=39 of 39} END} {{leak rounds=43 names=13 refused=559 of 559} END}}

# ---- T: the parser's word on the terminal
set r [kid netlist name $odd]
check {L2404-T1 a step of zero at a netlist: under the parser's line stands the line that says the step is zero or below and what to write} \
  [said $odd] [list "syntax error in $odd" "  $WHY_STEP"]
set r [kid check net {a[65536..0]}]
check {L2404-T2 one name more than the bound at a check: under the parser's line stands the line that says how many names is too many and what to write} \
  [said {a[65536..0]}] [list {syntax error in a[65536..0]} "  $WHY_MANY"]
set r [kid netlist name {a[3..}]
check {L2404-T3 a plain syntax error keeps its one line: neither of the two lines is in what the program said} \
  [list [lindex [said {a[3..}] 0] [lsearch -glob $::kidlog {*The step of a range*}] [lsearch -glob $::kidlog {*This would expand*}]] \
  [list {syntax error in a[3..} -1 -1]

# ---- W: a piece of a name longer than the lexer takes (issue 2413)
# The lexer's array holds YYLMAX characters, the last of them the end of the text: a piece of
# one character less is read, and the same piece where the text ends is not (the lexer looks
# one character further there). Every figure below is a length of a name handed to the
# program, and the rows are what it answers: the edge is measured, not copied.
proc A {n} { return [string repeat a $n] }
set WHY_LONG {One piece of this name (a word, a number, a run of spaces) is longer than the 8191 characters the parser takes. Write it shorter.}
check {L2404-W1 just inside the edge, answered as before this issue: 8190 and 8191 letters before an index, 8190 letters behind a comma, 8190 and 8191 letters before one} \
  [kid list - [list "[A 8190]\[3:0\]" "[A 8191]\[3:0\]" "x,[A 8190]" "[A 8190],x" "[A 8191],x"]] \
  [list 0 [list "list 1 m=4 names=4 head=[A 24]" "list 2 m=4 names=4 head=[A 24]" "list 3 m=2 names=2 head=x,[A 22]" \
    "list 4 m=2 names=2 head=[A 24]" "list 5 m=2 names=2 head=[A 24]" END]]
set long "[A 8192]\[3:0\]"
check {L2404-W2 the first length that is refused, 8192 letters before an index: the name as written, the multiplicity -1, and the program goes on} \
  [kid list - [list $long b]] [list 0 [list "list 1 m=-1 names=1 head=[A 24]" {list 2 m=1 names=1 head=b} END]]
check {L2404-W3 ...and under the parser's line stands the line that says what is too long and what to write} \
  [said $long] [list "syntax error in $long" "  $WHY_LONG"]
check {L2404-W4 8191 letters where the text ends are refused too: the lexer looks one character further there} \
  [kid list - [list "x,[A 8191]" b]] [list 0 [list "list 1 m=-1 names=2 head=x,[A 22]" {list 2 m=1 names=1 head=b} END]]
check {L2404-W5 66000 letters before an index (the program wrote past a buffer there, signal 11): refused} \
  [kid list - [list "[A 66000]\[3:0\]" b]] [list 0 [list "list 1 m=-1 names=1 head=[A 24]" {list 2 m=1 names=1 head=b} END]]
check {L2404-W6 a number of 9000 digits in an index, and a run of 9000 spaces: refused} \
  [kid list - [list "a\[[string repeat 1 9000]:0\]" "a[string repeat { } 9000],b" b]] \
  [list 0 [list {list 1 m=-1 names=1 head=a[1111111111111111111111} "list 2 m=-1 names=2 head=a[string repeat { } 23]" {list 3 m=1 names=1 head=b} END]]
set l1 {} ; for {set i 0} {$i < 12000} {incr i} { lappend l1 n$i }
set l2 {} ; for {set i 0} {$i < 9000} {incr i} { lappend l2 "q$i\[1:0\]" }
check {L2404-W7 a long name of short pieces is no such name: a list of 12000 names and one of 9000 buses are answered whole} \
  [list [kid list - [list [join $l1 ,]]] [kid list - [list [join $l2 ,]]]] \
  [list {0 {{list 1 m=12000 names=12000 head=n0,n1,n2,n3,n4,n5,n6,n7,} END}} {0 {{list 1 m=18000 names=18000 head=q0[1],q0[0],q1[1],q1[0],} END}}]
check {L2404-W8 such a piece as an instance name: the netlist is written, twice, and a check ends} \
  [list [kid netlist name $long] [kid check name $long]] \
  [list {0 {{loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}} \
        {0 {{loaded instances=3} {check alive boxes=0} {box {}} {check-again alive boxes=0} END}}]
check {L2404-W9 ...as a net label and as a pin of a symbol: the netlist is written} \
  [list [lindex [kid netlist net $long] 0] [lindex [kid netlist pin $long] 0] [lindex [kid check pin $long] 0]] {0 0 0}
# The length test itself: the lexer counts the end of the text in, so a text that is ONE
# piece up to its end is refused one character earlier than a piece before an index or a
# comma. These names are the shortest that are refused and the longest that is not.
check {L2404-W11 a text that is one piece up to its end, 8191 characters (a: and 8189 letters, * and 8190 letters, a. and 8189 letters), and a comma and 8191 letters: each refused, and the program goes on} \
  [kid list - [list "a:[A 8189]" "*[A 8190]" "a.[A 8189]" ",[A 8191]" b]] \
  [list 0 [list "list 1 m=-1 names=1 head=a:[A 22]" "list 2 m=-1 names=1 head=*[A 23]" "list 3 m=-1 names=1 head=a.[A 22]" \
    "list 4 m=-1 names=2 head=,[A 23]" {list 5 m=1 names=1 head=b} END]]
check {L2404-W12 ...with the line that says what is too long under the parser's line for the first of them} \
  [said "a:[A 8189]"] [list "syntax error in a:[A 8189]" "  $WHY_LONG"]
check {L2404-W13 one character less, a: and 8188 letters, is answered as before this issue} \
  [kid list - [list "a:[A 8188]" b]] [list 0 [list "list 1 m=1 names=1 head=a:[A 22]" {list 2 m=1 names=1 head=b} END]]

# ---- S: an instance name with a colon (issue 2415)
# The names are loaded and netlisted in a child, which must end by itself with status 0:
# before this issue the second and the third ended the program at the load (the heap was
# broken), and the first wrote past its block without a word.
set V {R1[3:0],R2[3:0],R3[3:0],R4[3:0]}
check {L2404-S1 a vector name of four buses with colons: loaded, the netlist written twice} \
  [kid netlist name $V] {0 {{loaded instances=3} {netlist status=0 file=1 as-written=0 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}}
check {L2404-S2 R: and 509 letters: loaded, the netlist written twice, the name in it as written} \
  [kid netlist name "R:[A 509]"] {0 {{loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}}
check {L2404-S3 R: and 8188 letters: the same} \
  [kid netlist name "R:[A 8188]"] {0 {{loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=0} {box {}} {netlist-again status=0 boxes=0} END}}
check {L2404-S4 a slotted device is as it was: U1:2 on pins numbered a:b:c:d and e:f:g:h has the numbers b and f in its netlist line, and the pin of number b is found, the pin of number a is not} \
  [kid slot slot U1:2] {0 {{loaded instances=3} {slot netlist status=0 line={{U1:2 b f slot}}} {slot pin-of-number a {}} {slot pin-of-number b D} {slot pin-of-number f Q} END}}
check {L2404-S5 ...and with nothing behind its colon, or a word, a name picks no slot: the numbers stand as written (the netlist writes U1: as U1, as it did)} \
  [list [lindex [kid slot slot U1:] 1] [lindex [kid slot slot U1:x] 1]] \
  [list {{loaded instances=3} {slot netlist status=0 line={{U1 a:b:c:d e:f:g:h slot}}} {slot pin-of-number a {}} {slot pin-of-number b {}} {slot pin-of-number f {}} END} \
        {{loaded instances=3} {slot netlist status=0 line={{U1:x a:b:c:d e:f:g:h slot}}} {slot pin-of-number a {}} {slot pin-of-number b {}} {slot pin-of-number f {}} END}]

# ---- G: a text read into a block of fixed size (issue 2416)
# The values are what the program before this issue answered too, wherever it lived: the
# bound cuts letters that were never looked at.
check {L2404-G1 a number with its suffix, as the expression evaluator reads it through atof_eng(): k, meg, u, n, x, M and m, G; a blank, no text, letters only; a number and 99, 100 and 300 letters} \
  [kid eng - [list 1 1k 2.5meg 3u 1e-9 4.7n 1x {1 k} {} abc 1M 1m 2G "1[A 99]" "1[A 100]" "1[A 300]"]] \
  [list 0 [list {eng 1 1} {eng 2 1000} {eng 3 2500000} {eng 4 3e-06} {eng 5 1e-09} {eng 6 4.7e-09} {eng 7 1000000} {eng 8 {1 k}} \
    {eng 9 {}} {eng 10 abc} {eng 11 1000000} {eng 12 0.001} {eng 13 2000000000} "eng 14 1[A 99]" "eng 15 1[A 100]" "eng 16 1[A 300]" END]]
# the pin's number asked by the pin's name: {status {the line that answers}}
proc number_of_pin {name} {
  set ::env(LPE_NAME2) getprop
  set r [kid slot slot $name]
  unset ::env(LPE_NAME2)
  return [list [lindex $r 0] [lsearch -inline -glob [lindex $r 1] {slot number-of-pin *}]]
}
set PICK {0 {slot number-of-pin D b Q f}} ; set WRITTEN {0 {slot number-of-pin D a:b:c:d Q e:f:g:h}}
check {L2404-G3 xschem getprop instance_pin on pins numbered a:b:c:d and e:f:g:h: U1:2 and U1:2:3 pick b and f; with no number behind the colon (U1:, U1:x, U1: 2) and with no colon the number stands as written; a slot that is not there (U1:9) gives none} \
  [list [number_of_pin U1:2] [number_of_pin U1:2:3] [number_of_pin U1:] [number_of_pin U1:x] [number_of_pin {U1: 2}] [number_of_pin U1] [number_of_pin U1:9]] \
  [list $PICK $PICK $WRITTEN $WRITTEN $WRITTEN $WRITTEN {0 {slot number-of-pin D {} Q {}}}]

# ---- D: on a display
if {$display} {
  # A graph whose x1, y2 and first cursor are the text: loaded, drawn, written as SVG. The
  # row reads that the child came to its end, how many graphs it drew, that the three long
  # texts (all the number 1) give one and the same SVG, and that 1k gives another.
  set r [kid graph - [list 1k "1[A 99]" "1[A 100]" "1[A 300]"] disp]
  set svg {} ; foreach f [lindex $r 1] { if {[regexp {^graph [0-9]+ drawn svg=(.*)$} $f -> s]} { lappend svg $s } }
  check {L2404-G2 a graph whose x1, y2 and cursor are a number and 99, 100 and 300 letters is drawn (the program ended there at 300), each as the number alone; 1k is drawn as another} \
    [list [lindex $r 0] [lindex [lindex $r 1] end] [llength $svg] [llength [lsort -unique [lrange $svg 1 3]]] [expr {[lindex $svg 0] ne [lindex $svg 1]}]] {0 END 4 1 1}
  check {L2404-W10 on a display: the parser's box once, the name cut in it, with the line that says what is too long; a second netlist once more} \
    [kid netlist name "[A 66000]\[3:0\]" disp] [list 0 [list {loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=1} \
      "box [list [list "Syntax error in identifier expansion: [A 400] ..." $WHY_LONG schematic:]]" {netlist-again status=0 boxes=2} END]]
  check {L2404-D1 File > Check and Save, by its menu entry, on a sheet whose instance name has a step of zero: the sheet is saved and the report is up; the parser said its one box} \
    [kid menu name $odd disp] {0 {{loaded instances=3} {menu entry=1 modified-before=1} {menu status=0 modified=0 saved=1 report=1 boxes=1} END}}
  check {L2404-D2 the same where the name is a pin of a symbol: saved, and no box (a check asks a pin's width without a word from the parser)} \
    [kid menu pin $odd disp] {0 {{loaded instances=3} {menu entry=1 modified-before=1} {menu status=0 modified=0 saved=1 report=1 boxes=0} END}}
  check {L2404-D3 a step of zero at a netlist: the parser's box once, with the line that says the step is zero or below and what to write between its two old lines; a second netlist once more} \
    [kid netlist name $odd disp] [list 0 [list {loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=1} \
      "box [list [list "Syntax error in identifier expansion: $odd" $WHY_STEP schematic:]]" {netlist-again status=0 boxes=2} END]]
  check {L2404-D4 a step of zero at a check: the box once, with that line; a second check not again} \
    [kid check name $odd disp] [list 0 [list {loaded instances=3} {check alive boxes=1} \
      "box [list [list "Syntax error in identifier expansion: $odd" $WHY_STEP schematic:]]" {check-again alive boxes=1} END]]
  check {L2404-D5 one name more than the bound at a netlist: the box once, with the line that says how many names is too many and what to write} \
    [kid netlist net {a[65536..0]} disp] [list 0 [list {loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=1} \
      "box [list [list {Syntax error in identifier expansion: a[65536..0]} $WHY_MANY schematic:]]" {netlist-again status=0 boxes=2} END]]
  check {L2404-D6 one name more than the bound at a check: the box once, with that line} \
    [kid check name {64*a[1023..0],b} disp] [list 0 [list {loaded instances=3} {check alive boxes=1} \
      "box [list [list {Syntax error in identifier expansion: 64*a[1023..0],b} $WHY_MANY schematic:]]" {check-again alive boxes=1} END]]
  check {L2404-D7 a plain syntax error at a netlist: the box has the two lines it had and no third} \
    [kid netlist name {a[3..} disp] [list 0 [list {loaded instances=3} {netlist status=0 file=1 as-written=1 boxes=1} \
      "box [list [list {Syntax error in identifier expansion: a[3..} schematic:]]" {netlist-again status=0 boxes=2} END]]

  # ---- B: the real box, answered by its own button (issue 2412)
  # A road is a list of steps done one after the other in one child; after every step the
  # child says how many boxes came up so far. Every step ends with status 0, and the child
  # reaches its last line: before issue 2412 the second netlist of B1 ended the program.
  set BOX {Syntax error in identifier expansion:}
  proc road {role name steps} { set ::env(LPE_STEPS) $steps ; return [kid road $role $name disp 120] }
  proc road_is {steps counts texts second} {
    set f {{loaded instances=3}} ; set k 0
    foreach s $steps c $counts { lappend f "road [incr k] $s status=0 boxes=$c" }
    lappend f "texts [list $texts]" "second-window $second"
    return [list 0 [concat $f END]]
  }
  proc times {n text} { set l {} ; for {set i 0} {$i < $n} {incr i} { lappend l $text } ; return $l }
  set s {netlist netlist netlist}
  check {L2404-B1 an instance name the parser cannot read, three netlists in a row: the box each time, answered by its own button, and the program goes on} \
    [road name {RA[3..} $s] [road_is $s {1 2 3} [times 3 "$BOX RA\[3.."] 0]
  set s {netlist netlist}
  check {L2404-B2 the same for a step of zero} \
    [road name {RA[3..0..0]} $s] [road_is $s {1 2} [times 2 "$BOX RA\[3..0..0\]"] 0]
  set s {netlist {rename:RB[2..} netlist {rename:RC[1..0..0]} netlist rename:RD netlist}
  check {L2404-B3 the name changed between the netlists: each box names the name of its netlist, and a name the parser reads brings none} \
    [road name {RA[3..} $s] [road_is $s {1 1 2 2 3 3 3} [list "$BOX RA\[3.." "$BOX RB\[2.." "$BOX RC\[1..0..0\]"] 0]
  set s {check check netlist check chksave chksave redraw hilight netlist hilight redraw netlist unhilight netlist}
  check {L2404-B4 checks, netlists, Check and Save, redraws and highlights in a row on that instance name} \
    [road name {RA[3..} $s] [road_is $s {1 1 2 2 2 2 2 2 3 3 3 4 4 5} [times 5 "$BOX RA\[3.."] 0]
  set s {netlist netlist netlist check chksave hilight netlist redraw netlist}
  check {L2404-B5 the same where the name is a net label} \
    [road net {A[3..} $s] [road_is $s {1 2 3 3 3 3 4 4 5} [times 5 "$BOX A\[3.."] 0]
  set s {netlist netlist check chksave hilight netlist netlist}
  check {L2404-B6 the same where the name is a pin of a symbol} \
    [road pin {D[3..} $s] [road_is $s {1 2 2 2 2 3 4} [times 4 "$BOX D\[3.."] 0]
  set s {netlist second netlist netlist first netlist netlist}
  check {L2404-B7 with a second window open on a sheet of that name: netlists in the second window, then in the first again} \
    [road name {RA[3..} $s] [road_is $s {1 1 2 3 3 4 5} [times 5 "$BOX RA\[3.."] 1]

  # ---- Y: the keyboard after the box (issue 2412)
  # The key goes to the drawing window through callback(), the real box is answered by its
  # own button. The sheet's pin name cannot be read AND its netlist has an ERC error, so the
  # Info window comes up beside the box. Without the keyboard given back, the first press
  # left it in the Info window and every later press wrote no netlist.
  set ::env(LPE_NAME2) 2
  check {L2404-Y1 the Netlist key pressed twice in the drawing window, on the sheet whose pin name the parser cannot read: after each press and its box the keyboard is in the drawing window and a netlist file was written} \
    [kid keys pin {D[3..} disp 120] {0 {{loaded instances=3} {key 1 keyboard=.drw written=1 boxes=1 info-window=1} {key 2 keyboard=.drw written=1 boxes=2 info-window=1} END}}
} else {
  puts "skip: L2404-G2 -- 1 row needs a display (a graph whose bounds are a number and hundreds of letters, drawn); the armed spelling is: tests/headless/run_suites.sh test_label_parser_ends_2404"
  puts "skip: L2404-Y1 -- 1 row needs a display (the Netlist key pressed in the drawing window, the keyboard after the parser's box); the armed spelling is: tests/headless/run_suites.sh test_label_parser_ends_2404"
  puts "skip: L2404-W10 -- 1 row needs a display (the parser's box for a piece longer than the lexer takes); the armed spelling is: tests/headless/run_suites.sh test_label_parser_ends_2404"
  puts "skip: L2404-B1, L2404-B2, L2404-B3, L2404-B4, L2404-B5, L2404-B6, L2404-B7 -- 7 rows need a display (the parser's real box, answered by its own button); the armed spelling is: tests/headless/run_suites.sh test_label_parser_ends_2404"
  puts "skip: L2404-D1, L2404-D2, L2404-D3, L2404-D4, L2404-D5, L2404-D6, L2404-D7 -- 7 rows need a display (File > Check and Save by its menu entry, the parser's box and its text); the armed spelling is: tests/headless/run_suites.sh test_label_parser_ends_2404"
}

set floor [expr {$display ? 61 : 44}]
if {$npass + $fail < $floor} {
  puts "FAIL: L2404-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
