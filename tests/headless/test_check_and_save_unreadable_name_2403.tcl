# issue 2403: Check and Save does not stop at an instance whose name it cannot read
# (chksave::read_instances, chksave::instances, chksave::unreadable_findings and chksave::run
# in src/xschem.tcl).
#
# `xschem instance_list` writes `{name} {symbol} {type}` for every instance, one a line. A name
# with a line end in it (a name script that failed leaves `?` and a line end) or a brace with
# no partner (`R{5`) made a piece that is no list, and chksave::run ended with the Tcl error
# `unmatched open brace in list`: nothing was checked, nothing was saved.
#   C2403-A*  a name script that fails: no Tcl error, one row that says which instance and
#             what to do, the other checks still made
#   C2403-B*  a brace with no partner, a brace at the start, a backslash at the end; two
#             instances of one symbol with the same such name share a row
#   C2403-C*  a sheet with ordinary names (also `[`, `:`, `..`) is read as it was
#   C2403-N*  the netlister's width and name lines (issues 2401, 2402) pass such an instance
#             over: it has ONE row, the one that says what to do
#   C2403-O*  chksave::run asks the cell's own symbol, then the netlister, as it did
#   C2403-E*  check_and_save itself: it answers, the sheet is saved (the file on disk)
#   C2403-D*  the report window: the row, its click selects the instance (display arm only)
# Run: tests/headless/run_suites.sh [--nogui|--logdir] test_check_and_save_unreadable_name_2403
set ::autosave_backup 0
source [file join [file dirname [info script]] scratch.tcl]

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
}

set D [test_scratch chk2403]
set display [expr {[info commands winfo] ne {} && [info exists has_x]}]

proc put {f text} { set fd [open $f w] ; puts -nonewline $fd $text ; close $fd }
proc get {f} { set fd [open $f] ; set t [read $fd] ; close $fd ; return $t }
set HEAD "v {xschem version=3.4.8RC file_version=1.2}\nG {}\nK {}\nV {}\nS {}\nE {}\n"
# `$rows`: {name-as-the-file-writes-it} for resistors 200 apart, pin P on a label of its own
# (n0, n1, ...: each has one connection, so the connectivity check has a row for each),
# pin M on VSS.
proc res_sheet {f rows} {
  set t $::HEAD ; set x 0 ; set k 0 ; set n 0
  foreach name $rows {
    append t "C {devices/res.sym} $x 0 0 0 {name=$name value=1k m=1}\n"
    append t "C {devices/lab_pin.sym} $x -30 0 0 {name=l[incr k] sig_type=std_logic lab=n$n}\n"
    append t "C {devices/lab_pin.sym} $x 30 0 0 {name=l[incr k] sig_type=std_logic lab=VSS}\n"
    incr x 200 ; incr n
  }
  put $f $t
}
# chksave::run's answer as {OK findings}, or {ERR {}} where it raised (the rows that follow
# then read no finding, each on its own)
proc run_rows {} {
  if {[catch {chksave::run} fs]} { return [list ERR {}] }
  return [list OK $fs]
}
# a script's answer, or `ERR: <message>` where it raised
proc safe {script} {
  if {[catch {uplevel 1 $script} r]} { return "ERR: $r" }
  return $r
}
proc unread {fs} {
  set r {}
  foreach d $fs {
    if {[string match {*cannot be read*} [dict get $d text]]} {
      lappend r [list [dict get $d sev] [dict get $d text] [dict get $d inst] [chksave::numbers $d]]
    }
  }
  return $r
}
proc texts {fs} { return [lmap d $fs {dict get $d text}] }
set CURE {: the checks that go by name pass it over. Click this line to select it, then press q and correct its name (no brace without its partner, no line end; a name script must work out)}

# ---- A: a name script that fails
res_sheet $D/a.sch [list R1 {tcleval(RC[[expr \{2+1\}]..0])} R3]
xschem load $D/a.sch
check {C2403-A0 the fixture: the second instance's name is `?` and a line end, and `xschem instance_list` split at line ends holds a piece that is no list} \
  [list [xschem translate 3 @name] [catch {llength [lindex [split [xschem instance_list] \n] 3]}]] [list "?\n" 1]
lassign [run_rows] st fs
check {C2403-A1 chksave::run raises no Tcl error on it} $st OK
check {C2403-A2 ONE row says which instance has a name that cannot be read, and what to do; it is about that instance by its number} \
  [unread $fs] [list [list warning "An instance of res.sym has a name that cannot be read (\"?\\n\")$CURE" 3 3]]
check {C2403-A3 the sheet is checked all the same: the two other resistors' nets with one connection are said} \
  [list [expr {[lsearch -exact [texts $fs] {Net n0 has one connection (R1 P)}] >= 0}] \
        [expr {[lsearch -exact [texts $fs] {Net n2 has one connection (R3 P)}] >= 0}]] {1 1}
foreach d $fs { if {[string match {*cannot be read*} [dict get $d text]]} { chksave::show $d } }
check {C2403-A4 a click on the row selects that instance (the one whose name is `?` and a line end)} \
  [list [llength [xschem selected_set]] [lindex [xschem selected_set] 0]] [list 1 "?\n"]
xschem unselect_all

# ---- B: braces and a backslash
res_sheet $D/b.sch [list R1 {R\{5} R3]
xschem load $D/b.sch
lassign [run_rows] st fs
check {C2403-B1 a name with an open brace that has no partner (R, the brace, 5): no Tcl error, its row, the others checked} \
  [list $st [unread $fs] [expr {[lsearch -exact [texts $fs] {Net n2 has one connection (R3 P)}] >= 0}]] \
  [list OK [list [list warning "An instance of res.sym has a name that cannot be read (\"R\{5\")$CURE" 3 3]] 1]
res_sheet $D/c.sch [list {\{R5} {R6\\\\} {R\{5} {R\{5} R9]
xschem load $D/c.sch
lassign [run_rows] st fs
set u [unread $fs]
check {C2403-B2 a brace at the start of a name, a backslash at its end, and two instances that both carry the name of row B1: no Tcl error, three rows, the two of one name share one with both their numbers} \
  [list $st [llength $u] [lsort [lmap r $u {lindex $r 3}]] \
        [expr {[lsearch -exact [texts $fs] {Net n4 has one connection (R9 P)}] >= 0}]] \
  [list OK 3 {0 3 {6 9}} 1]

# ---- C: ordinary names are read as they were
res_sheet $D/o.sch [list R1 {RA[3..0]} {x1[3:0]} {U1:2}]
xschem load $D/o.sch
check {C2403-C1 a sheet with ordinary names: the same triples as `xschem instance_list` holds, in its order, and no row} \
  [list [expr {[chksave::instances] eq [lmap l [split [xschem instance_list] \n] {lrange $l 0 2}]}] \
        [lmap i [chksave::instances] {lindex $i 0}] [safe {chksave::unreadable_findings}]] \
  [list 1 {R1 l1 l2 {RA[3..0]} l3 l4 {x1[3:0]} l5 l6 U1:2 l7 l8} {}]
xschem clear force
check {C2403-C2 an empty sheet: no instance, no row, no error} [list [chksave::instances] [safe {chksave::unreadable_findings}]] {{} {}}

# ---- N: the netlister's two lines pass an instance over whose name is what a failed script left
set bad {tcleval(RC[[expr \{2+1\}]..0])}
set t $HEAD
set x 0 ; set k 0
foreach {name lab} [list $bad {d[3..0]} $bad {d[3..0]} {RA[3..0]} {a[4..2]}] {
  append t "C {devices/res.sym} $x 0 0 0 {name=$name value=1k m=1}\n"
  append t "C {devices/lab_pin.sym} $x -30 0 0 {name=l[incr k] sig_type=std_logic lab=$lab}\n"
  append t "C {devices/lab_pin.sym} $x 30 0 0 {name=l[incr k] sig_type=std_logic lab=VSS}\n"
  incr x 200
}
put $D/n.sch $t
xschem load $D/n.sch
set L [split [xschem check_schematic] \n]
check {C2403-N1 two instances whose name script fails, each on a net of four drawn for the vector the script should have named, and a vector on three nets beside them: the netlister says the vector's width and nothing of the two (no width line, no name used twice)} \
  [list [xschem translate 0 @name] [llength [lsearch -all -glob $L {*width mismatch*}]] \
        [llength [lsearch -all -glob $L {*instance: RA\[3..0\]: width mismatch*}]] \
        [llength [lsearch -all -glob $L {*name used twice*}]]] [list "?\n" 1 1 0]
lassign [run_rows] st fs
check {C2403-N2 Check and Save has ONE row for the two (they share it, by their numbers), and no other row is about them} \
  [list $st [lmap r [unread $fs] {lindex $r 3}] [llength [lsearch -all -glob [texts $fs] {*[?]*}]]] {OK {{0 3}} 1}

# ---- O: the order chksave::run asks in
set ::C2403_order {}
proc C2403_note {what args} { lappend ::C2403_order $what }
proc C2403_xschem {cmd op} { if {[lindex $cmd 1] eq {check_schematic}} { lappend ::C2403_order netlister } }
xschem load $D/o.sch
catch {trace add execution chksave::own_symbol_findings enter {C2403_note own}}
trace add execution xschem enter C2403_xschem
catch {chksave::run}
trace remove execution xschem enter C2403_xschem
catch {trace remove execution chksave::own_symbol_findings enter {C2403_note own}}
check {C2403-O1 chksave::run asks the cell's own symbol first and the netlister after it, as it did before the names were read whole} \
  $::C2403_order {own netlister}

# ---- E: check_and_save itself, on a copy of the sheet
file copy -force $D/a.sch $D/e.sch
xschem load $D/e.sch
xschem instance {res.sym} 1000 0 0 0 {name=R77 value=1k}
set st [catch {check_and_save} fs]
if {$st} { set fs {} }
check {C2403-E1 check_and_save raises no Tcl error on the sheet with the unread name, answers its findings, and the sheet is saved} \
  [list $st [llength [unread $fs]] [xschem get modified] [regexp {name=R77 } [get $D/e.sch]] \
        [regexp {tcleval\(RC\[\[expr \\\{2\+1\\\}\]\.\.0\]\)} [get $D/e.sch]]] {0 1 0 1 1}
check {C2403-E2 the status line says the count and that it is saved} \
  [regexp {^Check and Save: \d+ errors?, \d+ warnings?, saved$} [xschem get statusmsg]] 1

# ---- D: on a display
if {$display} {
  wm geometry . {}
  xschem load $D/e.sch
  focus -force .drw ; update
  xschem instance {res.sym} 1200 0 0 0 {name=R78 value=1k}
  set st [catch {check_and_save} fs] ; update
  if {$st} { set fs {} }
  set txt {}
  catch {set txt [.chksave.t get 1.0 end]}
  check {C2403-D1 File > Check and Save on a display: no Tcl error, the report opens with the row of the unread name as a WARNING line, the sheet is saved} \
    [list $st [winfo exists .chksave] [regexp -all {WARNING: An instance of res\.sym has a name that cannot be read \("\?\\n"\)} $txt] \
          [xschem get modified] [regexp {name=R78 } [get $D/e.sch]] [safe {string match {*, saved} [.chksave.sum cget -text]}]] {0 1 1 0 1 1}
  set k 0 ; set tag {}
  foreach d $fs {
    if {[string match {*cannot be read*} [dict get $d text]]} { set tag f$k }
    incr k
  }
  xschem unselect_all
  catch {eval [.chksave.t tag bind $tag <Button-1>]}
  check {C2403-D2 a click on that line selects the instance} \
    [list [llength [xschem selected_set]] [lindex [xschem selected_set] 0]] [list 1 "?\n"]
  # the row is long: the report wraps it, and its last words are on the page
  set last {}
  catch {set last [.chksave.t search {a name script must work out} 1.0]}
  check {C2403-D3 the report wraps the row: its last words are on the page} \
    [list [expr {$last ne {}}] [expr {$last ne {} && [llength [.chksave.t bbox $last]] == 4}]] {1 1}
  catch {destroy .chksave} ; update
  xschem unselect_all
} else {
  puts "skip: C2403-D1, C2403-D2, C2403-D3 -- 3 rows need a display (the report of Check and Save); the armed spelling is: tests/headless/run_suites.sh test_check_and_save_unreadable_name_2403"
}

set floor [expr {$display ? 17 : 14}]
if {$npass + $fail < $floor} {
  puts "FAIL: C2403-FLOOR ran [expr {$npass + $fail}] checks, below the floor of $floor : FAIL"
  incr fail
}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
