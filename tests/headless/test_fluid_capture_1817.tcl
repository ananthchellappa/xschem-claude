# issue 1817 -- a refused move leaves a test case (doc/claude/issues/1817-*.md;
# src/fluid_case.tcl, fluid_move_said() in src/move.c).
#
# With Help > Debug > Start FLUID trace on, a move the END check refuses, or a wire it holds in
# place, leaves a folder beside the trace log: the sheet before the move, the sheet the move
# would have made, the symbols, this move's part of the trace, why.txt, and case.tcl, which
# makes the same move again in a fresh process.
#
# Bands:
#   O  trace off: no file anywhere, nothing recorded, and a refused move ends as it does with
#      the trace on (wires, selection, modified flag, undo, the file and its backup).
#   C  what a case holds: a device merge, a label short with one that was there before, a held
#      wire, a held wire beside a thing that moved; accepted and aborted moves leave nothing.
#   R  every kind of move, replayed in a FRESH process: the same verdict, reasons and geometry.
#   S  symbols: the case uses its own copies after the originals changed (relative, absolute,
#      a schematic placed as a symbol with symbols of its own, a missing one, a generator).
#   N  hostile names: in instances, labels, texts, the sheet's path and the log's folder.
#   F  a capture that cannot be written; a trace started in mid-move.
#   V  the capture records every variable the commit reads.
#   G  (display arm) a real drag and the m key with pointer events, the CIW lines; replayed
#      without a window and with one.
#
#   tests/headless/run_suites.sh --nogui test_fluid_capture_1817
#   tests/headless/run_suites.sh test_fluid_capture_1817

source [file join [file dirname [info script]] scratch.tcl]

# Issue 1919 (the close): the autosave of the untitled buffer. This suite needs the autosave
# ON (its rows compare a sheet's backup with the trace on and off, and one case goes down the
# hierarchy), so it cannot carry the guard the other suites got. Its first edits are made on
# the untitled buffer of the session, whose autosave lands in the startup directory: tests/
# when tests/run_regression.tcl starts the case, and the suite left `untitled~.sch` there. It
# is this run's own file when it was not there at the start, and the foot takes it away (row
# Z9 says whether there was one and that it is gone).
set ::fc_startup_bak [file join [test_startup_dir] untitled~.sch]
set ::fc_startup_bak_before [file exists $::fc_startup_bak]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

set no_recent_files 1
set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set have_tk [expr {[llength [info commands winfo]] > 0}]
set scratch [test_scratch fluidcap]
set tmp [file join $scratch tmp]
file mkdir $tmp
set ::env(TMPDIR) $tmp
set exe [info nameofexecutable]

# the CIW lines, whether there is a CIW or not
set ::ciw {}
proc ciw_echo {line {tag {}}} { lappend ::ciw $line }
# the last line of a verdict (with --logdir the action log's own lines come in between)
proc ciw_said {} { return [lindex [lsearch -all -inline -regexp $::ciw {^(move refused:|wire not moved:|a wire was not moved:)}] end] }

# a name no label can have raises a message box (expandlabel()): nobody is here to press OK
if {$have_tk} { proc tk_messageBox {args} { return ok } }

proc slurp {f} { set ch [open $f r]; set s [read $ch]; close $ch; return $s }
proc spit {f s} { file mkdir [file dirname $f]; set ch [open $f w]; puts -nonewline $ch $s; close $ch }
proc files_under {d} {
    set o {}
    foreach f [glob -nocomplain -directory $d * .*] {
        if {[file tail $f] in {. ..}} continue
        lappend o $f
        if {[file isdirectory $f]} { set o [concat $o [files_under $f]] }
    }
    return [lsort $o]
}
# the last case folder of the running trace's log
proc cases {} {
    return [lsort -dictionary [glob -nocomplain -directory $::tmp xschem_fltrace_[pid]_refused_*]]
}
proc last_case {} { return [lindex [cases] end] }
proc lines_with {file pat} {
    set o {}
    foreach l [split [slurp $file] \n] {
        set l [string trim $l]
        if {[string match $pat $l]} { lappend o $l }
    }
    return $o
}
# replay a case in a fresh process: its last line, with the folder it kept cut off
proc replay {dir args} {
    set cmd [list env -u DISPLAY TMPDIR=$::tmp timeout 100 $::exe --nogui --pipe -q --nolog \
                 --script [file join $dir case.tcl]]
    if {$args eq {window}} {
        set cmd [list env TMPDIR=$::tmp timeout 100 $::exe --pipe -q --nolog --script [file join $dir case.tcl]]
    }
    catch { eval [list exec] $cmd [list 2>@1] } out
    set ::replayed $out
    set l [lindex [regexp -all -inline -line {^REPLAY: .*$} $out] end]
    regsub { \(kept: .*} $l {} l
    if {$l ne {REPLAY: same}} { puts $out }
    return $l
}

proc fresh {} {
    set ::ciw {}
    xschem clear force
    foreach {v val} {cadence_compat 1 fluid_editing 1 orthogonal_wiring 1 autotrim_wires 1
        enable_stretch 1 unselect_partial_sel_wires 0 cadsnap 10 fluid_enforce_invariants 1
        label_ride 1 wire_exit_stub 1} { uplevel #0 [list set $v $val] }
}
proc segs {} {
    set s {}
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        set w {}
        foreach v [xschem wire_coord $i] { lappend w [expr {int(round($v))}] }
        lappend s [lrange $w 0 3]
    }
    return [lsort $s]
}
proc sel {what args} {
    xschem unselect_all
    foreach n $args { xschem select $what $n }
}
proc wire_at {x1 y1 x2 y2} {
    set nw [xschem get wires]
    for {set i 0} {$i < $nw} {incr i} {
        set w {}
        foreach v [lrange [xschem wire_coord $i] 0 3] { lappend w [expr {int(round($v))}] }
        if {$w eq [list $x1 $y1 $x2 $y2]} { return $i }
    }
    return -1
}
# the named rail of issue 0105: R18 moved by (-90,-40) has both pins on the net VDD
proc build_merge {} {
    fresh
    xschem instance devices/capa    -320 -190 0 0 {name=C12 m=1 value="40u"}
    xschem instance devices/res      -40    0 3 1 {name=R18 m=1 value=200}
    xschem instance devices/ammeter -360  140 3 0 {name=v8}
    xschem instance devices/opin    -270  140 0 0 {name=p5 lab=OUT}
    xschem instance devices/lab_pin -200  -40 0 0 {name=lvdd lab=VDD}
    foreach w {
        {-550 140 -550 160} {-550 120 -550 140} {-330 140 -270 140} {-550 140 -400 140}
        {-400 140 -390 140} {-400 -40 -400 140} {-320 -300 -320 -220} {-420 -300 -320 -300}
        {-320 -160 -320 -150} {-320 -150 -80 -150} {-400 -40 0 -40} {-80 -150 -80 0}
        {0 -40 0 0} {-80 0 -70 0} {-10 0 0 0}
    } { xschem wire {*}$w }
    xschem unselect_all
}
# R1's upper pin is on net $a; moved by (200,0) it lands on the end of a wire of net $b.
# The pair of labels at the bottom is on one wire: a label short that was there before.
proc quoted {s} { return "\"[string map {\\ \\\\ \" \\\"} $s]\"" }
proc build_short {{a A} {b B} {r R1} {t note}} {
    fresh
    xschem instance devices/lab_pin 0 0 0 0 "name=lA lab=[quoted $a]"
    xschem instance devices/res 100 30 0 0 "name=[quoted $r] m=1 value=1k"
    xschem instance devices/lab_pin 300 -100 0 0 "name=lB lab=[quoted $b]"
    xschem instance devices/lab_pin 0 300 0 0 {name=lP lab=P}
    xschem instance devices/lab_pin 100 300 0 1 {name=lQ lab=Q}
    xschem wire 0 0 100 0
    xschem wire 300 -100 300 0
    xschem wire 0 300 100 300
    xschem text 400 100 0 0 $t {} 0.4 1
    xschem unselect_all
}
# H16 of test_wire_drag_junction_1740: the dragged half of a run cannot be laid, it is held
proc build_held {} {
    fresh
    xschem instance devices/lab_pin -130 50 0 0 {name=l2 lab=other}
    xschem instance devices/res 300 300 0 0 {name=R9 m=1 value=1k}
    foreach w {{0 -40 0 0} {0 0 0 60} {-100 0 0 0} {-130 0 -130 50}} { xschem wire {*}$w }
    xschem unselect_all
}
proc refuse_merge {} { build_merge; sel instance R18; xschem move_objects -90 -40 stretch kissing }
proc refuse_short {} { build_short; sel instance R1; xschem move_objects 200 0 stretch kissing }
proc hold {} { build_held; sel wire [wire_at 0 0 0 60]; xschem move_objects -150 0 stretch kissing }

# everything a refused move must leave alone
proc state {} {
    set f [xschem get schname]
    set sel {}
    foreach o [xschem selection] { lappend sel [lrange $o 0 1] }
    return [list [segs] [lsort $sel] [xschem get modified] \
        [expr {[file exists $f] ? [list [slurp $f] [file mtime $f]] : {}}] \
        [expr {[file exists [file rootname $f]~.sch] ? [slurp [file rootname $f]~.sch] : {none}}] \
        [lsort [glob -nocomplain -directory [file dirname $f] *]]]
}

# ============================================================================= O
group O {
    xschem fluid_trace stop
    set sheet [file join $scratch o sheet.sch]
    file mkdir [file dirname $sheet]
    proc o_run {sheet trace} {
        build_merge
        xschem saveas $sheet schematic
        file mtime $sheet 1000000000
        xschem load $sheet
        xschem wire 600 600 700 600
        set r {}
        if {$trace} { fluid_trace_start }
        sel instance R18
        xschem move_objects -90 -40 stretch kissing
        lappend r [state] [string match {*_refused_*} [info exists ::fluid_case_said]]
        xschem undo
        lappend r [segs]
        if {$trace} { xschem fluid_trace stop }
        # a clean sheet stays clean, and has no backup
        xschem load $sheet
        if {$trace} { fluid_trace_start }
        sel instance R18
        xschem move_objects -90 -40 stretch kissing
        lappend r [state]
        # a move that is accepted
        sel instance C12
        xschem move_objects 0 -40 stretch kissing
        lappend r [segs] [xschem get modified]
        xschem undo
        lappend r [segs]
        if {$trace} { xschem fluid_trace stop }
        xschem set modified 0
        return $r
    }
    catch { unset ::fluid_case_said }
    set off [o_run $sheet 0]
    check "O1 trace off: refused moves leave no file in the trace's folder" [files_under $tmp] {}
    check "O2 trace off: nothing is recorded" \
        [list [info exists ::fluid_case_now] [info exists ::fluid_case_said] $::fluid_case::last] {0 0 {}}
    set on [o_run $sheet 1]
    check "O3 trace on: one case for each of the two refused moves" [llength [cases]] 2
    check "O4 wires, selection, modified flag, undo, file, its time, its backup and the folder end the same with the trace on as off, for a dirty sheet, a clean one and an accepted move" \
        $on $off
    check "O5 no temporary file is left, and nothing stays recorded" \
        [list [glob -nocomplain -directory $tmp *.tmp] [info exists ::fluid_case_now]] {{} 0}
    check "O6 the trace's status is off again" [xschem fluid_trace status] off
    foreach f [glob -directory $tmp xschem_fltrace_*] { file delete -force $f }
}

fluid_trace_start
if {$have_tk} {
    check "O7 Start says in the CIW that refused moves will be saved as test cases" \
        [string match {FLUID trace STARTED -> *_[0-9]*.log (a refused move will be saved as a test case beside it)} \
             [lindex [lsearch -all -inline $::ciw {FLUID trace *}] end]] 1
}

# ============================================================================= C
group C {
    build_merge
    set sheet [file join $scratch c merge.sch]
    file mkdir [file dirname $sheet]
    xschem saveas $sheet schematic
    xschem wire 600 600 700 600
    sel instance R18
    set before [segs]
    xschem move_objects -90 -40 stretch kissing
    set d [last_case]
    check "C1 a device merge: the message names the folder" $::fluid_case_said "test case saved in $d"
    check "C2 the folder is beside the log, with its number" [file tail $d] \
        xschem_fltrace_[pid]_refused_1
    check "C3 it holds the five files and the symbols at their reference paths" \
        [lsort [concat [glob -tails -directory $d *] [glob -tails -directory [file join $d symbols] *]]] \
        [lsort {before.sch attempted.sch trace.log why.txt case.tcl symbols
                capa.sym res.sym ammeter.sym opin.sym lab_pin.sym}]
    check "C4 the reason names the instance, both pins, their places, the two nets and the one net" \
        [lines_with [file join $d why.txt] {*R18 at*}] \
        [list {pin P of instance R18 at (-160,-40) was on net #net2 and pin M of instance R18 at (-100,-40) on net VDD; after the move both are on net VDD}]
    check "C5 the same line is in the log and in this move's part of it" \
        [list [llength [lines_with [file join $d trace.log] {FLTRACE why: pin P of instance R18*}]] \
              [llength [lines_with [file rootname [string map {_refused_1 {}} $d]].log {FLTRACE why: pin P of instance R18*}]]] {1 1}
    check "C6 the trace part starts at this move's START" \
        [string match "FLTRACE move: what=END*" [slurp [file join $d trace.log]]] 1
    check "C7 why.txt says the user's selection apart from what the program grabbed" \
        [list [lines_with [file join $d why.txt] {*instance 1 (*}] [lines_with [file join $d why.txt] {*end only*}]] \
        [list [list {instance 1 (-40,0) R18}] \
              [list {wire 13 (-80,0)-(-70,0)   (its second end only)} {wire 14 (-10,0)-(0,0)   (its first end only)}]]
    check "C8 why.txt says the sheet, its unsaved edit, the level and the program" \
        [list [llength [lines_with [file join $d why.txt] "Sheet: $sheet (with unsaved edits, level 0 ., window *)"]] \
              [llength [lines_with [file join $d why.txt] {Program: xschem *}]]] {1 1}
    # before.sch is the sheet as it was, the unsaved wire included: written again with no move
    # it is the same file; attempted.sch has R18 where the move would put it
    xschem fluid_trace write [file join $scratch c now.sch]
    check "C9 before.sch is the sheet as it is after the refusal, unsaved wire included" \
        [list [expr {[slurp [file join $scratch c now.sch]] eq [slurp [file join $d before.sch]]}] \
              [llength [lines_with [file join $d before.sch] {N 600 600 700 600 *}]] [expr {[segs] eq $before}]] {1 1 1}
    check "C10 attempted.sch has the device where the move would put it, before.sch where it was" \
        [list [llength [lines_with [file join $d attempted.sch] {C {res.sym} -130 -40 *}]] \
              [llength [lines_with [file join $d before.sch] {C {res.sym} -40 0 *}]]] {1 1}

    # a second case never overwrites the first
    set kept [slurp [file join $d why.txt]]
    sel instance R18
    xschem move_objects -90 -40 stretch kissing
    check "C11 a second refusal gets the next number and leaves the first alone" \
        [list [file tail [last_case]] [expr {[slurp [file join $d why.txt]] eq $kept}]] \
        [list xschem_fltrace_[pid]_refused_2 1]
    fluid_trace_start
    sel instance R18
    xschem move_objects -90 -40 stretch kissing
    check "C12 ...also after a second Start, which starts the log again" \
        [list [file tail [last_case]] [expr {[slurp [file join $d why.txt]] eq $kept}]] \
        [list xschem_fltrace_[pid]_refused_3 1]
    xschem set modified 0

    # a label short, with one that was there before
    refuse_short
    set d [last_case]
    check "C13 a label short: refused, and the labels are named with their place and the wire's net" \
        [list [segs] [lines_with [file join $d why.txt] {net label*}]] \
        [list [lsort {{0 0 100 0} {300 -100 300 0} {0 300 100 300}}] \
              [list {net label B (instance lB) at (300,-100) touches the wire (300,-100)-(300,0) of net A} \
                    {net label Q (instance lQ) at (100,300) touches the wire (0,300)-(100,300) of net P (it was on another net before the move too)} \
                    {net labels on another net: 2 after the move, 1 before it (the baseline), so 1 count against the move}]]

    # a held wire: nothing moved
    hold
    set d [last_case]
    check "C14 a held wire: the sheet is unchanged and the case says which wire and why" \
        [list [segs] [lines_with [file join $d why.txt] {*not moved*}] [lines_with [file join $d why.txt] {the wire *}]] \
        [list [lsort {{0 -40 0 0} {0 0 0 60} {-100 0 0 0} {-130 0 -130 50}}] \
              [list {The wire was not moved: no place for it was found. The sheet is unchanged.}] \
              [list {the wire (0,0)-(0,60) of net #net1 was held where it is: a wire of net #net1 laid there would touch the wire (-130,0)-(-130,50) of net other}]]
    # ...and H13 of the same suite, a pin in the way
    fresh
    xschem instance devices/res 0 30 0 0 {name=R1 m=1 value=1k}
    foreach w {{-40 0 0 0} {0 0 150 0}} { xschem wire {*}$w }
    sel wire [wire_at -40 0 0 0]
    xschem move_objects 0 70 stretch kissing
    set said $::fluid_case_said
    check "C15 a held wire with a pin in the way: the reason names the pin and the instance" \
        [list [segs] [string match "test case saved in *" $said] [lines_with [file join [last_case] why.txt] {the wire *}]] \
        [list [lsort {{-40 0 0 0} {0 0 150 0}}] 1 \
              [list {the wire (-40,0)-(0,0) of net #net1 was held where it is: a wire laid there would run over pin M of instance R1 at (0,60)}]]
    # a held wire beside something that moved
    build_held
    xschem unselect_all
    xschem select wire [wire_at 0 0 0 60]
    xschem select instance R9
    xschem move_objects -150 0 stretch kissing
    set d [last_case]
    check "C16 a held wire, the rest moved: a case too, and it says so" \
        [list [segs] [lines_with [file join $d why.txt] {*was made*}] [llength [lines_with [file join $d why.txt] {the wire (0,0)-(0,60)*}]]] \
        [list [lsort {{0 -40 0 0} {0 0 0 60} {-100 0 0 0} {-130 0 -130 50}}] \
              [list {The move was made, but a wire in it was not moved.}] 1]
    check "C17 ...its before.sch has the device where it was, attempted.sch where it went" \
        [list [llength [lines_with [file join $d before.sch] {C {res.sym} 300 300 *}]] \
              [llength [lines_with [file join $d attempted.sch] {C {res.sym} 150 300 *}]] \
              [llength [lines_with [file join $d before.sch] {C {res.sym} 150 300 *}]]] {1 1 0}

    # in a sheet reached by descending: the case is about that sheet
    spit [file join $scratch c child.sym] "v {xschem version=3.4.5 file_version=1.2\n}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n}\nV {}\nS {}\nE {}\nL 4 0 0 20 0 {}\n"
    build_merge
    xschem saveas [file join $scratch c child.sch] schematic
    fresh
    xschem instance [file join $scratch c child.sym] 0 0 0 0 {name=x7}
    xschem saveas [file join $scratch c top.sch] schematic
    sel instance x7
    xschem descend
    sel instance R18
    xschem move_objects -90 -40 stretch kissing
    check "C19 a sheet reached by descending: the case has that sheet, its level and its path" \
        [list [llength [lines_with [file join [last_case] why.txt] "Sheet: [file join $scratch c child.sch] (no unsaved edits, level 1 .x7., window *)"]] \
              [replay [last_case]]] {1 {REPLAY: same}}
    xschem go_back
    xschem set modified 0

    # moves that are not refused
    set n [llength [cases]]
    build_short
    sel instance R1
    xschem move_objects 0 50 stretch kissing
    sel instance R1
    xschem move_objects start 0 0 kissing stretch
    xschem move_objects step 200 0
    xschem move_objects abort
    check "C18 an accepted move and an aborted one leave no case and no temporary file" \
        [list [expr {[llength [cases]] - $n}] [glob -nocomplain -directory $tmp *.tmp] [info exists ::fluid_case_now]] {0 {} 0}
    xschem set modified 0
}

# ============================================================================= R
group R {
    proc r_case {name script want} {
        set n [llength [cases]]
        uplevel 1 $script
        set got {}
        if {[llength [cases]] == $n + 1} { set got [replay [last_case]] } else { set got "no case: $::fluid_case_said" }
        set move [lines_with [file join [last_case] why.txt] {The move: *}]
        check $name [list $got [expr {[string match $want [lindex $move 0]] ? $want : $move}]] [list {REPLAY: same} $want]
        xschem set modified 0
    }
    r_case "R1 a device merge, one step" { refuse_merge } \
        {The move: (-90,-40) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    check "R1b the replay prints the verdict and the reason" \
        [list [regexp -line {^replay: verdict: refused$} $::replayed] \
              [regexp -line {^replay: reason: pin P of instance R18 at \(-160,-40\) was on net #net2 and } $::replayed]] {1 1}
    r_case "R2 the same drag made of many small live steps, with a detour" {
        build_merge
        sel instance R18
        xschem move_objects start -40 0 kissing stretch
        for {set i 1} {$i <= 12} {incr i} { xschem move_objects step [expr {-40 - 10*$i}] [expr {$i > 5 ? 30 : 0}] }
        foreach {x y} {-160 0 -150 -20 -140 -40 -130 -40} { xschem move_objects step $x $y }
        xschem move_objects end
    } {The move: (-90,-40) from (-40,0), rotation 0, flip 0, 16 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R3 a label short on a pure-axis move" { refuse_short } \
        {The move: (200,0) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R4 a diagonal move in live steps onto a wire of another net" {
        build_short
        sel instance R1
        xschem move_objects start 100 30 kissing stretch
        foreach {x y} {130 20 170 -10 230 -20 300 -50} { xschem move_objects step $x $y }
        xschem move_objects end
    } {The move: (200,-80) from (100,30), rotation 0, flip 0, 4 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R5 a move rotated in mid-drag, each object about itself" {
        build_short
        sel instance R1
        xschem move_objects start 100 30 kissing stretch
        xschem move_objects step 150 20
        xschem rotate_in_place
        xschem move_objects step 200 10
        xschem move_objects step 270 0
        xschem move_objects step 330 0
        xschem move_objects end
    } {The move: (230,-30) from (100,30), rotation 1, flip 0 (each object about itself), 4 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R6 a move rotated about the anchor, a typed line with its anchor" {
        build_short
        sel instance R1
        xschem move_objects 230 -30 1 0 -anchor 100 30 kissing stretch
    } {The move: (230,-30) from (100,30), rotation 1, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R7 a flip in mid-drag" {
        build_short
        sel instance R1
        xschem move_objects start 100 30 kissing stretch
        xschem flip
        xschem move_objects step 290 30
        xschem move_objects step 300 30
        xschem move_objects end
    } {The move: (200,0) from (100,30), rotation 0, flip 1, 2 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R8 a device, a wire held by one end, a polygon held by one point" {
        build_short
        xschem wire 200 200 250 200
        xschem polygon 205 205 400 205 400 400
        xschem unselect_all
        xschem select_inside 190 190 210 210
        xschem select instance R1
        xschem move_objects start 100 30 kissing stretch
        xschem move_objects step 220 30
        xschem move_objects step 300 30
        xschem move_objects end
    } {The move: (200,0) from (100,30), rotation 0, flip 0, 2 live steps, not a mouse drag (a key, a menu or a script)}
    check "R8b the case has the wire's one end as the user's, not as the program's" \
        [list [llength [lines_with [file join [last_case] why.txt] {wire 3 (200,200)-(250,200)*first end only)}]] \
              [regexp {Selected by the user:[^:]*wire 3 } [slurp [file join [last_case] why.txt]]]] {1 1}
    check "R8c ...the polygon's point is the user's too, and attempted.sch has it moved" \
        [list [llength [lines_with [file join [last_case] why.txt] {poly 0 (205,205) 1 0 0*}]] \
              [llength [lines_with [file join [last_case] attempted.sch] {P 4 * 405 205 400 205 400 400*}]]] {1 1}
    r_case "R9 only a wire's end, dropped on another net" {
        build_short
        xschem wire 100 0 180 0
        xschem unselect_all
        xschem select_inside 170 -10 190 10
        xschem move_objects 120 -50 stretch kissing
    } {The move: (120,-50) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R10 a held wire" { hold } \
        {The move: (-150,0) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R11 a held wire, the rest moved, texts and shapes in the selection" {
        build_held
        xschem text 500 500 0 0 {a note} {} 0.4 1
        xschem line 500 600 600 600
        xschem rect 500 700 600 800
        xschem unselect_all
        xschem select_all
        xschem select wire [wire_at -100 0 0 0] clear
        xschem select wire [wire_at 0 -40 0 0] clear
        xschem select wire [wire_at -130 0 -130 50] clear
        xschem select instance l2 clear
        xschem move_objects -150 0 stretch kissing
    } {The move: (-150,0) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R12 without orthogonal wiring and with other settings" {
        build_short
        set ::orthogonal_wiring 0
        set ::autotrim_wires 0
        set ::cadsnap 5
        sel instance R1
        xschem move_objects start 100 30 stretch
        xschem move_objects step 205 35
        xschem move_objects step 300 30
        xschem move_objects end
    } {The move: (200,0) from (100,30), rotation 0, flip 0, 2 live steps, not a mouse drag (a key, a menu or a script)}
    r_case "R13 wires that a load would split, join or drop are replayed as they were" {
        build_short
        set ::autotrim_wires 0
        xschem wire 500 0 600 0
        xschem wire 600 0 700 0
        xschem wire 540 -50 540 50
        set ::autotrim_wires 1
        sel instance R1
        xschem move_objects 200 0 stretch kissing
    } {The move: (200,0) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    check "R13b ...the split run is in before.sch as two wires" \
        [llength [lines_with [file join [last_case] before.sch] {N [56]00 0 [67]00 0 *}]] 2
    r_case "R18 the boxes of the symbols were measured at another zoom" {
        build_short
        xschem zoom_in
        xschem zoom_in
        xschem zoom_in
        sel instance R1
        xschem move_objects 200 0 stretch kissing
    } {The move: (200,0) from (*), rotation 0, flip 0, 0 live steps, not a mouse drag (a key, a menu or a script)}
    # a replay that does not come out the same says so
    refuse_short
    set d [last_case]
    set ::fluid_enforce_invariants 0
    spit [file join $d case2.tcl] [string map {{fluid_enforce_invariants 1} {fluid_enforce_invariants 0}} [slurp [file join $d case.tcl]]]
    file rename -force [file join $d case2.tcl] [file join $d case.tcl]
    check "R14 a move that is no longer refused: the replay says what is different" \
        [replay $d] {REPLAY: different: the verdict (refused when recorded, not refused now), the reasons, the sheet after the move}
    set ::fluid_enforce_invariants 1
    foreach k [glob -nocomplain -directory $tmp fluid_replay_*] { file delete -force $k }
    refuse_short
    set d [last_case]
    spit [file join $d attempted.sch] "[slurp [file join $d attempted.sch]]N 0 0 10 0 {}\n"
    check "R15 a replay that makes another geometry says so" \
        [replay $d] {REPLAY: different: the geometry the move would make}
    foreach k [glob -nocomplain -directory $tmp fluid_replay_*] { file delete -force $k }
    # the folder handed to somebody else: in another place, not writable, the original gone
    set moved [file join $scratch elsewhere]
    refuse_short
    set d2 [last_case]
    file copy $d2 $moved
    file delete -force $d2
    file attributes $moved -permissions 0555
    foreach f [glob -directory $moved *.sch *.tcl] { file attributes $f -permissions 0444 }
    check "R17 a case moved to another folder that cannot be written" [replay $moved] {REPLAY: same}
    file attributes $moved -permissions 0755
    check "R16 the replay leaves nothing in its folder and changes no file of the case" \
        [list [glob -nocomplain -directory $tmp fluid_replay_*] [lsort [glob -tails -directory $d *]]] \
        [list {} [lsort {attempted.sch before.sch case.tcl symbols trace.log why.txt}]]
}

# ============================================================================= S
group S {
    set lib [file join $scratch s]
    set res [slurp [file join $repo xschem_library devices res.sym]]
    foreach f {mylib/r.sym inner/r.sym ../else/r.sym} { spit [file join $lib $f] $res }
    # a schematic placed as a symbol: its ports are its pins, its inner symbol is drawn in it
    spit [file join $lib mylib/lcc.sch] "v {xschem version=3.4.5 file_version=1.2\n}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n}\nV {}\nS {}\nE {}\nC {inner/r.sym} 0 0 0 0 {name=R1 value=1k}\nC {devices/iopin.sym} 0 -30 0 0 {name=p1 lab=X}\n"
    # a symbol that is gone when the sheet is loaded; with its pins it would bridge the two nets
    set gone "v {xschem version=3.4.5 file_version=1.2\n}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"\n}\nV {}\nS {}\nE {}\nL 4 0 0 10 0 {}\nB 5 -2.5 -2.5 2.5 2.5 {name=p dir=inout}\nB 5 -202.5 -2.5 -197.5 2.5 {name=m dir=inout}\n"
    spit [file join $scratch else gone.sym] $gone
    set ::pathlist [linsert $::pathlist 0 $lib]
    fresh
    xschem instance devices/lab_pin 0 0 0 0 {name=lA lab=A}
    xschem instance mylib/r.sym 100 30 0 0 {name=R1 value=1k}
    xschem instance [file join $scratch else r.sym] 600 30 0 0 {name=R2 value=1k}
    xschem instance mylib/lcc.sch 600 300 0 0 {name=x1}
    xschem instance [file join $scratch else gone.sym] 300 0 0 0 {name=x2}
    xschem instance devices/lab_pin 300 -100 0 0 {name=lB lab=B}
    xschem wire 0 0 100 0
    xschem wire 300 -100 300 0
    xschem saveas [file join $lib s.sch] schematic
    file delete [file join $scratch else gone.sym]
    xschem load [file join $lib s.sch]
    sel instance R1
    set n [llength [cases]]
    xschem move_objects 200 0 stretch kissing
    set d [last_case]
    check "S1 a sheet with a relative, an absolute, a placed schematic and a missing symbol: a case" \
        [expr {[llength [cases]] - $n}] 1
    check "S2 the relative ones are at their reference path, with the inner symbols of the schematic" \
        [list [file exists $d/symbols/mylib/r.sym] [file exists $d/symbols/mylib/lcc.sch] \
              [file exists $d/symbols/inner/r.sym] [llength [glob -nocomplain $d/symbols/_other/*/r.sym]]] {1 1 1 1}
    check "S3 the missing one is listed" [lines_with [file join $d why.txt] {Symbol not copied:*}] \
        [list "Symbol not copied: [file join $scratch else gone.sym] (no such file)"]
    # now every original changes: the pins move, the inner symbol goes
    foreach f {mylib/r.sym ../else/r.sym} { spit [file join $lib $f] [string map {{-2.5 -32.5 2.5 -27.5} {-2.5 -132.5 2.5 -127.5}} $res] }
    file delete [file join $lib inner r.sym]
    spit [file join $scratch else gone.sym] $gone
    check "S4 the originals changed after the capture: the replay uses the copies" [replay $d] {REPLAY: same}
    check "S5 ...and the sheet's own symbols really had changed (the sheet loaded again is not refused)" [catch {
        xschem reload_symbols
        sel instance R1
        xschem move_objects 200 0 stretch kissing
        set now [llength [cases]]
        expr {$now - $n}
    } got] 0
    check "S5b ...no second case" $got 1
    check "S6 the original reference resolves as before in this process" \
        [abs_sym_path mylib/r.sym] [file join $lib mylib r.sym]
    spit [file join $scratch up.sym] $res
    set pwd [pwd]
    cd $lib
    set so [file join $scratch s_out]
    set out [fluid_case::copy_symbols $so {{gen.tcl(a,b)} ../up.sym http://x/y.sym mylib/r.sym} [file join $lib x.sch]]
    cd $pwd
    check "S7 a generator, a reference that climbs out, a web one: listed, nothing written outside symbols/" \
        [list [lindex $out 1 0] [lindex $out 1 3] [lindex $out 2 3] [files_under $so] [lindex $out 0 2]] \
        [list {gen.tcl(a,b)} generator web \
             [lsort [list $so/symbols $so/symbols/mylib $so/symbols/mylib/r.sym $so/symbols/_other \
                         $so/symbols/_other/0 $so/symbols/_other/0/up.sym]] symbols/_other/0/up.sym]
    xschem set modified 0
}

# ============================================================================= N
group N {
    set mark [file join $scratch EXECUTED]
    set evil "\[exec touch $mark\]"
    set i 0
    set ob "\{"; set cb "\}"
    foreach nm [list "R 1" "R${ob}1" "R${cb}${ob}1" {R$x$tmp} {R\n\1} $evil {R;exit} {R[set y]}] {
        incr i
        build_short A B $nm "text $nm"
        sel instance 1
        set n [llength [cases]]
        xschem move_objects 200 0 stretch kissing
        check "N$i an instance name and a text with special characters: a case, replayed the same" \
            [list [expr {[llength [cases]] - $n}] [replay [last_case]]] {1 {REPLAY: same}}
        check "N$i.b ...the case has that name ($nm), and why.txt" \
            [list [lindex [dict get $::fluid_case::last selection] 0 5] \
                  [string first "instance 1 (100,30) $nm\n" [slurp [file join [last_case] why.txt]]]] \
            [list $nm [string first "instance 1 (100,30) " [slurp [file join [last_case] why.txt]]]]
        xschem set modified 0
    }
    foreach nm [list {a$x} {a\b} "a\[exec touch $mark\]" "a${ob}b" "a${cb}b" {a b}] {
        incr i
        build_short $nm B
        sel instance R1
        set n [llength [cases]]
        xschem move_objects 200 0 stretch kissing
        check "N$i a label with special characters ($nm): replayed the same" \
            [list [expr {[llength [cases]] - $n}] [replay [last_case]] [xschem getprop instance 0 lab]] \
            [list 1 {REPLAY: same} $nm]
        xschem set modified 0
    }
    foreach nm [list "sp ace" "br${ob}ace" "br${cb}ace" "ex \[exec touch EXECUTED\]" {do$tmp$x} {ba\ck} {se;mi}] {
        incr i
        build_short
        set dir [file join $scratch n$i $nm]
        file mkdir $dir
        xschem saveas [file join $dir sheet.sch] schematic
        sel instance R1
        xschem move_objects 200 0 stretch kissing
        set d [last_case]
        check "N$i a sheet in a folder named {$nm}: the case has its path and replays the same" \
            [list [dict get $::fluid_case::last sheet] [replay $d]] [list [file join $dir sheet.sch] {REPLAY: same}]
        # and the log itself in such a folder, replayed from there
        set old $::tmp
        set ::tmp $dir
        set ::env(TMPDIR) $dir
        fluid_trace_start
        sel instance R1
        xschem move_objects 200 0 stretch kissing
        set d [last_case]
        check "N$i.b the log and the case in that folder" \
            [list $::fluid_case_said [replay $d]] [list "test case saved in $d" {REPLAY: same}]
        set ::tmp $old
        set ::env(TMPDIR) $old
        fluid_trace_start
        xschem set modified 0
    }
    check "N nothing in any name was run" [list [file exists $mark] [file exists EXECUTED] [glob -nocomplain -directory $scratch -types f EXECUTED*]] {0 0 {}}
}

# ============================================================================= F
group F {
    set ro [file join $scratch ro]
    file mkdir $ro
    set old $tmp
    set ::env(TMPDIR) $ro
    fluid_trace_start
    set ::env(TMPDIR) $old
    set log [lindex [glob -directory $ro *.log] 0]
    file attributes $ro -permissions 0555
    if {[file writable $ro]} {
        puts "skip: F1-F3 a folder cannot be made unwritable here (running as root)"
    } else {
        build_merge
        set before [segs]
        sel instance R18
        xschem move_objects -90 -40 stretch kissing
        check "F1 an unwritable folder: the move ends as refused, and the message says why there is no case" \
            [list [segs] $::fluid_case_said [glob -nocomplain -directory $ro *_refused_*]] \
            [list $before "no test case: cannot write beside $log" {}]
        file attributes $ro -permissions 0755
        sel instance R18
        xschem move_objects start -40 0 kissing stretch
        xschem move_objects step -130 -40
        file attributes $ro -permissions 0555
        xschem move_objects end
        file attributes $ro -permissions 0755
        check "F2 ...and a folder that becomes unwritable in mid-drag" \
            [list [segs] $::fluid_case_said [xschem get lastsel]] [list $before "no test case: cannot write beside $log" 1]
        # the folder of the case itself cannot be filled
        rename fluid_case::copy_symbols copy_symbols_0
        proc fluid_case::copy_symbols {args} { error "no space left\non device" }
        sel instance R18
        xschem move_objects -90 -40 stretch kissing
        set d [lindex [glob -directory $ro *_refused_*] 0]
        check "F3 ...and a case that cannot be finished: one line, no case.tcl" \
            [list [segs] $::fluid_case_said [file exists [file join $d case.tcl]]] \
            [list $before "test case not complete: no space left on device; what there is is in $d" 0]
        rename fluid_case::copy_symbols {}
        rename copy_symbols_0 fluid_case::copy_symbols
    }
    file attributes $ro -permissions 0755
    # the trace started while a move is in hand
    xschem fluid_trace stop
    build_merge
    sel instance R18
    xschem move_objects start -40 0 kissing stretch
    xschem move_objects step -130 -40
    fluid_trace_start
    set n [llength [cases]]
    xschem move_objects end
    check "F4 a trace started in mid-drag: no case, and the message says so" \
        [list [expr {[llength [cases]] - $n}] [info exists ::fluid_case_now]] {0 0}
    if {$have_tk} {
        check "F4b ...in the CIW" [string match {move refused: *no test case: the trace was started during the move). If you moved it just before: Undo that move, then make the whole distance in one drag. Else try another distance, or move it without its wires (Edit > Move objects: the wires stay where they are)} [ciw_said]] 1
    }
    sel instance R18
    xschem move_objects -90 -40 stretch kissing
    check "F5 the next one has its case" [expr {[llength [cases]] - $n}] 1
    # stopped in mid-drag
    sel instance R18
    xschem move_objects start -40 0 kissing stretch
    xschem move_objects step -130 -40
    xschem fluid_trace stop
    xschem move_objects end
    check "F6 a trace stopped in mid-drag: no case, no temporary file" \
        [list [expr {[llength [cases]] - $n}] [glob -nocomplain -directory $tmp *.tmp] [info exists ::fluid_case_now]] {1 {} 0}
    xschem set modified 0
    fluid_trace_start
}

# ============================================================================= V
group V {
    # every Tcl variable read by name in the code a move's commit runs, against the recorded list
    set names {}
    set n 0
    foreach f {move check select netlist node_hash findnet token store clip in_memory_undo} {
        set text [slurp [file join $repo src $f.c]]
        set read [regexp -all -inline {tclget[a-z]*var\(\s*"([^"]*)"} $text]
        foreach {all v} $read { lappend names $v }
        foreach {all v} [regexp -all -inline {Tcl_GetVar\(interp,\s*"([^"]*)"} $text] { lappend names $v }
        foreach {all v} [regexp -all -inline {tclget(cad[a-z]+)\(\)} $text] { lappend names $v }
        foreach {all v} [regexp -all -inline {tclget([a-z]*var)\(\s*[^"\s]} $text] { incr n }
    }
    set missing {}
    foreach v [lsort -unique $names] {
        ## the capture's own answer, not a setting
        if {$v eq {fluid_case_said}} continue
        ## issue 1989: two answers that the netlister's own Tcl leaves for the C that asked
        ## in the same call (the short words for a device left out of a netlist; the reason a
        ## property's Tcl failed, unset before the property is evaluated). Not settings of the
        ## session: nothing a capture could put back would change what a move's commit does.
        if {$v in {netlist_unworked(brief) tclpropeval2_err}} continue
        if {[lsearch -exact $fluid_case::vars $v] < 0} { lappend missing $v }
    }
    check "V1 the capture records every variable the commit code reads" $missing {}
    check "V2 ...and that code names every variable it reads (a computed name would escape V1)" $n 0
    check "V3 the list V1 compares is not empty: it has the ones a move turns on" \
        [list [expr {"fluid_editing" in $names}] [expr {"cadsnap" in $names}] [expr {"orthogonal_wiring" in $names}] \
              [expr {"autotrim_wires" in $names}]] {1 1 1 1}
    build_merge
    sel instance R18
    xschem move_objects -90 -40 stretch kissing
    array set rec [list]
    set c [slurp [file join [last_case] case.tcl]]
    regexp -line {^set fluid_case_data\(settings\) \{(.*)\}$} $c all settings
    array set rec $settings
    check "V4 the case has the value of each, as it was" \
        [list $rec(fluid_editing) $rec(cadsnap) $rec(orthogonal_wiring) $rec(label_ride)] {1 10 1 1}
    xschem set modified 0
}

# ============================================================================= G
group G {
    if {!$have_tk} {
        puts "skip: G1-G10 need a display (the drag, the key and the CIW lines)"
    } else {
        set WIN .drw
        catch { set w [xschem get current_win_path]; if {$w ne {}} { set WIN $w } }
        for {set i 0} {$i < 40} {incr i} {
            if {![catch {winfo viewable $WIN} vv] && $vv} break
            update idletasks; after 100; update
        }
        update idletasks; catch { focus -force $WIN }; update idletasks
        proc scr {sx sy} {
            set xo [xschem get xorigin]; set yo [xschem get yorigin]; set z [xschem get zoom]
            return [list [expr {int(round(($sx+$xo)/$z))}] [expr {int(round(($sy+$yo)/$z))}]]
        }
        proc g_press {x y} { lassign [scr $x $y] a b; xschem callback $::WIN 4 $a $b 0 1 0 0 }
        proc g_move {x y}  { lassign [scr $x $y] a b; xschem callback $::WIN 6 $a $b 0 0 0 256 }
        proc g_hover {x y} { lassign [scr $x $y] a b; xschem callback $::WIN 6 $a $b 0 0 0 0 }
        proc g_rel {x y}   { lassign [scr $x $y] a b; xschem callback $::WIN 5 $a $b 0 1 0 256 }
        proc g_drag {px py dx dy steps} {
            g_press $px $py
            for {set k 1} {$k <= $steps} {incr k} {
                g_move [expr {$px + double($dx) * $k / $steps}] [expr {$py + double($dy) * $k / $steps}]
                update idletasks
            }
            g_rel [expr {$px + $dx}] [expr {$py + $dy}]
            update
        }
        uplevel #0 {set intuitive_interface 1}

        build_short; xschem zoom_full; update
        set n [llength [cases]]
        g_drag 100 30 200 0 25
        set d [last_case]
        check "G1 a real drag in 25 motion steps, onto another net: a case" \
            [list [expr {[llength [cases]] - $n}] [regexp {mouse drag\n} [slurp [file join $d why.txt]]] [regexp {not a mouse drag} [slurp [file join $d why.txt]]]] {1 1 0}
        check "G2 the CIW line of a refused move names the folder" [ciw_said] \
            "move refused: would short/merge nets -- schematic left unchanged (set fluid_enforce_invariants 0 to override; test case saved in $d). If you moved it just before: Undo that move, then make the whole distance in one drag. Else try another distance, or move it without its wires (Edit > Move objects: the wires stay where they are)"
        check "G3 replayed in a fresh process without a window" [replay $d] {REPLAY: same}
        check "G4 ...and with one" [replay $d window] {REPLAY: same}

        # the m key: pick up, motion, click
        build_short; xschem zoom_full; update
        sel instance R1
        set n [llength [cases]]
        g_hover 100 30
        lassign [scr 100 30] a b
        xschem callback $WIN 2 $a $b 109 0 0 0
        foreach {x y} {120 40 180 20 240 10 300 30} { g_hover $x $y; update idletasks }
        g_press 300 30
        g_rel 300 30
        update
        set d [last_case]
        check "G5 the m key, motion and a click: a case, replayed the same without a window" \
            [list [expr {[llength [cases]] - $n}] [regexp {not a mouse drag} [slurp [file join $d why.txt]]] [replay $d]] \
            {1 1 {REPLAY: same}}

        # a drag with Alt-R in the middle
        build_short; xschem zoom_full; update
        set n [llength [cases]]
        g_press 100 30
        foreach {x y} {120 30 150 20} { g_move $x $y; update idletasks }
        lassign [scr 150 20] a b
        xschem callback $WIN 2 $a $b 114 0 0 8
        foreach {x y} {200 10 270 0 330 0} { g_move $x $y; update idletasks }
        g_rel 330 0
        update
        set d [last_case]
        check "G6 a drag with Alt-R in the middle: a case with a rotation, replayed the same" \
            [list [expr {[llength [cases]] - $n}] [regexp {rotation 1,} [slurp [file join $d why.txt]]] [replay $d]] \
            {1 1 {REPLAY: same}}

        hold; update
        set d [last_case]
        check "G7 the CIW line of a held wire names the folder" [ciw_said] \
            "wire not moved: it cannot be laid there without running over a pin or another net (test case saved in $d)"
        build_held
        xschem select wire [wire_at 0 0 0 60]
        xschem select instance R9
        xschem move_objects -150 0 stretch kissing
        check "G8 the CIW line when the rest moved names the folder" [ciw_said] \
            "a wire was not moved: it cannot be laid there without running over a pin or another net (test case saved in [last_case])"

        # a second tab: the case is about the sheet in it
        set win0 [xschem get current_win_path]
        xschem new_schematic create {} {}
        update
        set win1 [xschem get current_win_path]
        build_short b1 b2
        sel instance R1
        xschem move_objects 200 0 stretch kissing
        set d [last_case]
        check "G10 a refused move in a second tab: that tab's sheet, replayed the same" \
            [list [expr {$win1 ne $win0}] [dict get $::fluid_case::last window] [llength [lines_with [file join $d before.sch] {C {lab_pin.sym} 0 0 *b1*}]] [replay $d]] \
            [list 1 $win1 1 {REPLAY: same}]
        xschem set modified 0
        xschem new_schematic destroy $win1 {}
        update

        xschem fluid_trace stop
        set n [llength [cases]]
        set said {}
        refuse_merge; lappend said [ciw_said]
        hold; lappend said [ciw_said]
        check "G9 with the trace off the refusal says how to get a case, a held wire says what it said" \
            [list $said [expr {[llength [cases]] - $n}]] \
            [list [list "move refused: would short/merge nets -- schematic left unchanged (set fluid_enforce_invariants 0 to override; to save a test case: Help > Debug > Start FLUID trace, then repeat the move). If you moved it just before: Undo that move, then make the whole distance in one drag. Else try another distance, or move it without its wires (Edit > Move objects: the wires stay where they are)" \
                        "wire not moved: it cannot be laid there without running over a pin or another net"] 0]
        xschem set modified 0
    }
}

catch { xschem fluid_trace stop }
check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" $::abortnames {}
if {!$::fc_startup_bak_before} { catch {file delete $::fc_startup_bak} }
check "Z9 the startup directory has no autosave of the untitled buffer that this run made" \
  [expr {$::fc_startup_bak_before || ![file exists $::fc_startup_bak]}] 1
puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
