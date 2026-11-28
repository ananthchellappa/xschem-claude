# test_obj_pos_bounds_1719.tcl — an insert position from the command line is -1 or 0 .. count,
# and nothing else reaches an object array.  Issue 1719.
#
# Issue  doc/claude/issues/1719-xschem-rect-line-and-wire-take-a-position-argument-that-nothing-bounds-so-a-position-past-the-end-writes-out-of-bounds.md
#
# THE BUG.  `xschem rect|line|wire x1 y1 x2 y2 pos` read `pos` with a bare atoi() and handed
# it to storeobject() / wire_store() (src/store.c), which shift the array up from `pos` and
# write slot `pos` without asking whether the slot exists.  A position past the count but
# inside the spare capacity left a zero object in the saved file and lost the real one, with
# no report from any tool; a position past the capacity or below -1 wrote outside the array
# (rc 134 on most of them).  `xschem rect 4 0 0 100 100`, written by someone who meant layer
# 4, is how it was found: the verb has no layer argument, so 100 was the position.
#
# THE CONTRACT NOW.
#   * the three doors refuse a position that is not -1 and not 0 .. count, before anything is
#     stored, before the undo push and without marking the sheet modified, and the error says
#     what to give instead (scheduler_insert_pos(), src/scheduler.c);
#   * the store factories clamp such a position to an append and say so on stderr, whatever
#     a C caller passes (store_insert_pos(), src/store.c; place_symbol(), src/actions.c);
#   * `xschem select line|rect|arc|poly <layer> <n>` checks the layer before it reads the
#     count of that layer, and `xschem logic_set` / `logic_set_net` refuse a logic level
#     outside the documented ones (the same missing bound, on an index instead of a
#     position; scheduler_logic_level(), src/scheduler.c);
#   * `xschem raw value <node> <point> <dataset>` and `xschem raw values <node> <dataset>`
#     ask whether the results file holds the dataset before they read its point count, and
#     answer nothing for one it does not hold (their arms in xschem_cmds_r, src/scheduler.c).
#
# BANDS.
#   T  the issue's own table: rect, line and wire with the positions it measured, ONE
#      PROCESS PER CALL (tests/headless/obj_pos_bounds_child.tcl, a helper), because every
#      one of them could kill the process on the unfixed tree.  Each call's legs: the
#      refusal and its wording, the sheet untouched by it, the saved file holding exactly
#      what was drawn afterwards, the process alive to the end.
#   S  the store factories' own bound, through `xschem test_store_pos` (a test seam: the
#      doors refuse before a factory is reached, and every other caller passes -1).  One
#      process per call again.  The positions start with the two EDGES of the bound, one
#      past the append slot and one below -1: an off-by-one lets through nothing else.
#   F  the index family: a layer far outside the layer table handed to `xschem select`, a
#      logic level far outside the level table handed to `xschem logic_set[_net]`.
#   R  the same family on a dataset: `xschem raw value` and `xschem raw values` with a
#      dataset the results file does not hold (the first one it does not hold, and ones
#      far out), one process per call with the file loaded; and a dataset it does hold
#      still answers through both verbs.
#   V  this process: a valid position still inserts where it says, the append slot and -1
#      append, a refusal costs no undo step, and the numbers atoi() used to wrap are refused.
#   M  valgrind over every call of T, S, F and R in one process.  Run when valgrind is
#      installed; a `skip:` line when it is not.
#
# NO DISPLAY IS NEEDED: every child runs with --nogui, and band V only stores and saves.
#
# From the repo ROOT:
#   tests/headless/run_suites.sh --nogui test_obj_pos_bounds_1719
#   tests/headless/run_suites.sh test_obj_pos_bounds_1719

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }
# a row must fail, not throw: everything that can raise goes through pcall
proc pcall {args} { if {[catch {uplevel 1 $args} r]} { return "ERR:$r" } ; return $r }
proc ::bgerror {msg} { puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set tmp   [test_scratch objpos1719]
set here  [file dirname [info script]]
set child [file join $here obj_pos_bounds_child.tcl]
set xbin  [info nameofexecutable]

# the child's call lists, sourced from it so the rows here and the valgrind leg there
# are built from the same members
set ::env(OPB_MODE) lists
source $child
check_true "T0 the child's call lists were lifted, not copied" \
    [expr {[info exists opb_door_verbs] && [info exists opb_door_pos]
           && [info exists opb_seam_types] && [info exists opb_seam_pos]
           && [info exists opb_index_far] && [llength [info procs opb_index_near]] == 1
           && [info exists opb_raw_far] && [info exists opb_raw_near]
           && [info exists opb_door_edge]}]
check "T0 the table is the issue's: three verbs, four positions" \
    [list $opb_door_verbs $opb_door_pos] {{rect line wire} {1 100 100000 -5}}

# an empty sheet with a name, so nothing here ever saves an untitled one
set fp [open [file join $tmp empty.sch] w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
close $fp

proc slurp {f} {
    if {[catch {open $f r} fp]} { return {} }
    set d [read $fp] ; close $fp ; return $d
}

# Run the child once.  Returns {exit-code stdout+stderr}.  The exit code comes from the
# shell's own `$?`, so a signal death is a number above 128 and never a Tcl error.
proc run_child {mode args} {
    global xbin child tmp
    set ::env(OPB_MODE) $mode
    set ::env(OPB_DIR) $tmp
    foreach {k v} $args { set ::env($k) $v }
    set logf [file join $tmp child.log]
    file delete -force $logf
    set cmd "timeout 120 $xbin --nogui --pipe -q --nolog --norecent --script $child"
    set rc -1
    if {![catch {exec sh -c "$cmd >$logf 2>&1 ; echo RC=\$?"} out]} {
        foreach l [split $out \n] { if {[string match RC=* $l]} { set rc [string range $l 3 end] } }
    }
    return [list $rc [slurp $logf]]
}
# the value of an `OPB <key> ...` line of a child's output, or {} when it printed none
proc opb_line {log key} {
    foreach l [split $log \n] {
        if {[string match "OPB $key *" $l]} { return [string range $l [string length "OPB $key "] end] }
    }
    return {}
}
# the records of one object type in a saved sheet, in file order
proc records {file type} {
    switch -- $type {
        rect     { set pat "B 4 " }
        line     { set pat "L 4 " }
        wire     { set pat "N " }
        arc      { set pat "A 4 " }
        polygon  { set pat "P 4 " }
        instance { set pat "C \{" }
        default  { return {} }
    }
    set out {}
    foreach l [split [slurp $file] \n] {
        if {[string first $pat $l] == 0} { lappend out $l }
    }
    return $out
}
# the first coordinate of each record of that type, in file order: which object landed where
proc firsts {file type} {
    set out {}
    foreach r [records $file $type] {
        switch -- $type {
            rect - line - arc { lappend out [lindex [split $r] 2] }
            wire              { lappend out [lindex [split $r] 1] }
            polygon           { lappend out [lindex [split $r] 3] }
            instance          { if {[regexp {^C \{[^\}]*\} (\S+) } $r -> x]} { lappend out $x } else { lappend out ? } }
        }
    }
    return $out
}
set what_drawn [dict create rect {{B 4 30 40 130 140 {}}} line {{L 4 30 40 130 140 {}}} \
                            wire {{N 30 40 130 140 {}}}]
set noun [dict create rect {rectangles on layer 4} line {lines on layer 4} wire {wires}]

# ===========================================================================
# T — the issue's table.  One process per call.
# ===========================================================================
# one call of a door on an empty sheet, in a process of its own, and its five legs
proc door_row {tn verb pos} {
    global tmp noun what_drawn
    set id "T$tn `$verb ... $pos`"
    set out [file join $tmp door_${verb}_$tn.sch]
    lassign [run_child door OPB_VERB $verb OPB_POS $pos OPB_OUT $out] rc log
    # the wording is built here from the row's own inputs, never read back from the product
    set want "xschem $verb: position $pos is not in the array of [dict get $noun $verb],\
which holds 0: give -1 to append, or a position from 0 to 0. Usage: xschem $verb x1 y1 x2 y2 \[pos\]"
    check "$id is refused" [opb_line $log refused] "rc=1"
    check_true "$id: the error says what to give instead" \
        [expr {[string first $want [opb_line $log msg]] == 0}]
    check "$id stored nothing and left the sheet unmodified" \
        [opb_line $log after] "modified=0 count=0"
    check "$id: the saved file holds what was drawn afterwards, and only that" \
        [records $out $verb] [dict get $what_drawn $verb]
    check "$id: the process is alive to the end" \
        [list $rc [expr {[string first "OPB end" $log] >= 0}]] {0 1}
}
set tn 0
foreach verb $opb_door_verbs {
    foreach pos $opb_door_pos {
        incr tn
        door_row $tn $verb $pos
    }
}
check "T the table had twelve calls" $tn 12
# the door's lower edge, which the table does not have: -1 is the word that appends, so -2
# is the first position below it.  A process of its own, like the table: with no bound
# anywhere `wire ... -2` kills the process.
foreach verb $opb_door_verbs {
    foreach pos $opb_door_edge {
        incr tn
        door_row $tn $verb $pos
    }
}
check "T the doors' lower edge is one below the word that appends" $opb_door_edge -2

# ===========================================================================
# S — the store factories' own bound, through the test seam.  One process per call.
# Two objects are appended at 100 and 200, then one is stored at the position named, at
# 300.  Clamped to an append, the file reads 100 200 300; unclamped it held a zero object
# in the third slot (a position inside the spare capacity) or the process died.
# Position 3 is the first row of the issue's table at the factory: one past the append slot.
# ===========================================================================
set sym devices/res.sym
set sn 0
foreach type $opb_seam_types {
    incr sn
    set factory [dict get {rect {storeobject() xRECT} line {storeobject() LINE} wire {wire_store()}
                           arc {store_arc()} polygon {store_poly()} instance {}} $type]
    foreach pos $opb_seam_pos {
        set id "S$sn `$type` stored at $pos"
        set out [file join $tmp seam_${type}_[string map {- m} $pos].sch]
        lassign [run_child seam OPB_VERB $type OPB_POS $pos OPB_OUT $out OPB_SYM $sym] rc log
        check "$id: the store answers, with three objects" \
            [opb_line $log seam] "rc=0 res=3 count=3"
        check "$id: it was appended, and the first two stayed where they were" \
            [firsts $out $type] {100 200 300}
        if {$factory ne {}} {
            check_true "$id: the factory says so on stderr" \
                [expr {[string first "$factory: insert position $pos is outside 0..2, the object is appended instead" $log] >= 0}]
        }
        check "$id: the process is alive to the end" \
            [list $rc [expr {[string first "OPB end" $log] >= 0}]] {0 1}
    }
}
check "S the seam drove six factories" $sn 6
check "S the positions start with the two edges of the bound, on a count of 2" \
    [lrange $opb_seam_pos 0 1] {3 -2}

# ===========================================================================
# F — the index family.  `xschem select line|rect|arc|poly <layer> <n>` read the count of
# that layer before it asked whether the layer exists, and `xschem logic_set[_net]` used
# the level as an index with no bound.  A number far outside the table is a read far
# outside the array; one process per call.
# ===========================================================================
set fn 0 ; set nsel 0 ; set nlogic 0
foreach cmd $opb_index_far {
    incr fn
    lassign [run_child index OPB_CMD $cmd] rc log
    set verb [lindex $cmd 1]
    if {$verb eq "select"} {
        incr nsel
        check "F$fn `$cmd` answers 0 (nothing selected)" [opb_line $log index] "rc=0 res=0"
    } else {
        incr nlogic
        check "F$fn `$cmd` is refused, and the error lists the levels" [opb_line $log index] \
            "rc=1 res=xschem $verb: logic level [lindex $cmd end] is not one of 0, 1, 2 (X), 3 (Z) or -1 (toggle)"
    }
    check "F$fn `$cmd`: the process is alive to the end" \
        [list $rc [expr {[string first "OPB end" $log] >= 0}]] {0 1}
}
check "F four object types take a layer, two verbs take a logic level" [list $nsel $nlogic] {4 2}

# ===========================================================================
# R — the same missing bound on a dataset.  `xschem raw value <node> <point> <dataset>`
# and `xschem raw values <node> <dataset>` read the point count of the dataset before they
# asked whether the results file holds it.  One process per call, WITH A RESULTS FILE
# LOADED: without one the verb is refused before its arm is reached, and every call is
# clean for the wrong reason.  The near calls answer nothing on a broken tree too (the
# read lands inside the heap); band M is their witness.
# ===========================================================================
set rawf [file join $here data probe_1724_tran.raw]
# the point count is the one the file's own header states, never one asked of the product
set npts ?
if {![catch {open $rawf rb} fp]} {
    regexp {No\. Points:\s*([0-9]+)} [read $fp 4000] -> npts
    close $fp
}
check_true "R0 the fixture's header states its point count" [string is integer -strict $npts]
set rawfile_want "rc=0 datasets=1 points=$npts"
# {rc n last} of the child's `OPB raw` line
proc raw_ans {log} {
    if {[regexp {^rc=(\S+) n=(\S+) last=(.*)$} [opb_line $log raw] -> rc n last]} {
        return [list $rc $n $last]
    }
    return {? ? ?}
}
set rn 0
foreach cmd [concat $opb_raw_far $opb_raw_near] {
    incr rn
    lassign [run_child raw OPB_CMD $cmd OPB_RAW $rawf] rc log
    check "R$rn `$cmd`: the results file was read, and holds one dataset" \
        [opb_line $log rawfile] $rawfile_want
    check "R$rn `$cmd` answers nothing, without an error" [raw_ans $log] {0 0 {}}
    check "R$rn `$cmd`: the process is alive to the end" \
        [list $rc [expr {[string first "OPB end" $log] >= 0}]] {0 1}
}
# the file holds one dataset (the leg above), so dataset 1 is the edge: the first it lacks
check "R two far calls, four near ones, and each verb's first near call is at dataset 1" \
    [list [llength $opb_raw_far] [llength $opb_raw_near] \
          [lindex $opb_raw_near 0 end] [lindex $opb_raw_near 2 end]] {2 4 1 1}

# a dataset the file holds still answers through both verbs, and -1 still means all of them
set lastpt [expr {[string is integer -strict $npts] ? $npts - 1 : 0}]
proc same_number {a b} {
    if {![string is double -strict $a] || ![string is double -strict $b]} { return 0 }
    return [expr {$b != 0 && abs($a - $b) <= 1e-9 * abs($b)}]
}
lassign [run_child raw OPB_CMD {xschem raw values v(out) 0} OPB_RAW $rawf] rc log
set vlast [lindex [raw_ans $log] 2]
check "R7 `xschem raw values v(out) 0` answers every point of the dataset" \
    [lrange [raw_ans $log] 0 1] [list 0 $npts]
check_true "R7 and its last value is a number other than zero" [same_number $vlast $vlast]
lassign [run_child raw OPB_CMD {xschem raw values v(out) -1} OPB_RAW $rawf] rc log
check "R8 `xschem raw values v(out) -1` answers every point of the file" \
    [raw_ans $log] [list 0 $npts $vlast]
foreach {id ds} {R9 0 R10 -1} {
    set cmd [list xschem raw value v(out) $lastpt $ds full]
    lassign [run_child raw OPB_CMD $cmd OPB_RAW $rawf] rc log
    check "$id `$cmd` answers one number" [lrange [raw_ans $log] 0 1] {0 1}
    check_true "$id and it is the last value `raw values` gave" \
        [same_number [lindex [raw_ans $log] 2] $vlast]
}

# ===========================================================================
# V — this process.  Valid positions still insert where they say.
# ===========================================================================
pcall xschem load [file join $tmp empty.sch]
check "V0 the empty sheet is the current one" [file tail [pcall xschem get schname]] empty.sch
pcall xschem set rectcolor 4
set vn 0
foreach verb $opb_door_verbs {
    incr vn
    set cnt [dict get {rect {xschem get rects 4} line {xschem get lines 4} wire {xschem get wires}} $verb]
    # five objects, told apart by their first coordinate; none touches another (a wire
    # that touched one would be merged or split as it is stored)
    # (what a door answers on success differs between the arms, so these legs read whether
    # it raised, and the file below says where each object went)
    set r {}
    lappend r [catch {xschem $verb 1000 0   1100 10}]         ;# no position: appended   -> 1000
    lappend r [catch {xschem $verb 2000 100 2100 110 -1}]     ;# -1: appended            -> 1000 2000
    lappend r [catch {xschem $verb 3000 200 3100 210 0}]      ;# 0: first                -> 3000 1000 2000
    lappend r [catch {xschem $verb 4000 300 4100 310 1}]      ;# 1: second               -> 3000 4000 1000 2000
    lappend r [catch {xschem $verb 5000 400 5100 410 4}]      ;# the count: appended     -> ... 5000
    check "V$vn `$verb`: five valid positions are accepted" $r {0 0 0 0 0}
    check "V$vn `$verb`: five objects" [pcall {*}$cnt] 5
    set out [file join $tmp valid_$verb.sch]
    pcall xschem saveas $out schematic
    check "V$vn `$verb`: each landed at the position it named" \
        [firsts $out $verb] {3000 4000 1000 2000 5000}

    # a refusal on a sheet that holds objects names the real range, and costs no undo step:
    # ONE undo afterwards takes back the last object stored, not nothing
    set bad [pcall xschem $verb 6000 500 6100 510 6]
    set want "ERR:xschem $verb: position 6 is not in the array of [dict get $noun $verb],\
which holds 5: give -1 to append, or a position from 0 to 5."
    check_true "V$vn `$verb`: one past the append slot is refused, naming 0 to 5" \
        [expr {[string first $want $bad] == 0}]
    check "V$vn `$verb`: still five objects" [pcall {*}$cnt] 5
    pcall xschem undo
    check "V$vn `$verb`: one undo after the refusal takes back the fifth object" [pcall {*}$cnt] 4
    pcall xschem redo
    check "V$vn `$verb`: redo brings it back" [pcall {*}$cnt] 5

    # numbers atoi() wrapped: 4294967295 read as -1 (an append), 4294967296 as 0 (the front)
    foreach big {4294967295 4294967296 99999999999999999999} {
        check_true "V$vn `$verb`: position $big is refused, not wrapped" \
            [string match "ERR:xschem $verb: position *" [pcall xschem $verb 7000 600 7100 610 $big]]
    }
    check "V$vn `$verb`: the wrapped numbers stored nothing" [pcall {*}$cnt] 5

    # text with no number in it is read as 0, as it always was: shipped scripts
    # (tests/create_save/tests) put the attribute string in this slot
    check "V$vn `$verb`: a position that is not a number is still accepted" \
        [catch {xschem $verb 8000 700 8100 710 {lab=x}}] 0
    check "V$vn `$verb`: and stores one object" [pcall {*}$cnt] 6
}
check "V three doors" $vn 3

# the logic levels the two verbs document are still taken (4 is the old spelling of the
# toggle), and the ones next to them are refused
pcall xschem wire 0 9000 100 9000
set lv {}
foreach level {0 1 2 3 -1 4} { lappend lv [catch {xschem logic_set_net OPBNET $level}] }
check "V4 `logic_set_net`: the six documented levels are accepted" $lv {0 0 0 0 0 0}
foreach level {5 -2} {
    check "V4 `logic_set_net`: level $level is refused" [pcall xschem logic_set_net OPBNET $level] \
        "ERR:xschem logic_set_net: logic level $level is not one of 0, 1, 2 (X), 3 (Z) or -1 (toggle)"
    check "V4 `logic_set`: level $level is refused" [pcall xschem logic_set $level] \
        "ERR:xschem logic_set: logic level $level is not one of 0, 1, 2 (X), 3 (Z) or -1 (toggle)"
}

# ===========================================================================
# M — the memory property.  Every call of T, S, F and R (and the near misses of F and R,
# which read inside the heap and so show in nothing else) in one process under valgrind.
# ===========================================================================
if {[auto_execok valgrind] eq ""} {
    puts "skip: M1 -- valgrind is not installed, so the memory leg did not run"
} else {
    set ::env(OPB_MODE) all
    set ::env(OPB_DIR) $tmp
    set ::env(OPB_SYM) $sym
    set ::env(OPB_RAW) $rawf
    set logf [file join $tmp vg.log]
    set rc -1
    if {![catch {exec sh -c "timeout 300 valgrind -q --error-exitcode=42 $xbin --nogui --pipe -q \
--nolog --norecent --script $child >$logf 2>&1 ; echo RC=\$?"} out]} {
        foreach l [split $out \n] { if {[string match RC=* $l]} { set rc [string range $l 3 end] } }
    }
    set log [slurp $logf]
    set ncalls [expr {[llength $opb_door_verbs] * ([llength $opb_door_pos] + [llength $opb_door_edge])
                      + [llength $opb_seam_types] * [llength $opb_seam_pos]
                      + [llength $opb_index_far] + [llength [opb_index_near]]
                      + [llength $opb_raw_far] + [llength $opb_raw_near]}]
    check "M1 valgrind: the process made every call and ended" \
        [list [opb_line $log all] [expr {[string first "OPB end" $log] >= 0}]] [list "calls=$ncalls" 1]
    check "M1 valgrind: the raw calls were made with the results file loaded" \
        [opb_line $log rawfile] $rawfile_want
    check "M1 valgrind: no invalid read or write in any of them" \
        [list $rc [regexp -all -line {^==[0-9]+== (Invalid|Conditional|Use of uninit)} $log]] {0 0}
    if {$rc != 0} { puts "  --- vg.log (tail) ---" ; catch {puts [exec tail -30 $logf]} }
}

} bigerr]} { puts "UNEXPECTED ERROR: $bigerr"; puts $::errorInfo; incr fail }

# `OVERALL: ok` is the line registration needs (banner_complete, tests/banner_rule.tcl);
# `RESULT:` is last and there is one of it; only the success path claims completion.
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
