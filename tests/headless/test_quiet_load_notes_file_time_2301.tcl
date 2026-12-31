## test_quiet_load_notes_file_time_2301.tcl -- issue 2301.
##
## A WINDOW NOTES THE TIME OF ITS SHEET'S FILE AT EVERY LOAD, A QUIET ONE TOO. A load that keeps
## the undo list (a quiet walk's way down and up: `xschem descend -inst <name> 0`, `xschem
## go_back 2`, as the hierarchy walks, the operating point's walk and the cell view dialog go;
## `xschem load -noundoreset`) left the window with no time of its cell, where a hand's load
## notes it (load_schematic(), src/save.c). An earlier session's unsaved work beside the sheet
## was then compared with the file's time on the disk at the edit: a sheet's file that got a
## new time before the first edit made that work "older", and the edit wrote over it with
## nothing kept (backup_aside_due(); issue 2291, its limit).
##
## The rows read the files from the disk, by their bytes, after the user's next action (an
## edit, a pointer motion, a save). Nothing of the tree is written, and this suite deletes and
## renames nothing: every bench is made new under the suite's scratch folder (test_scratch),
## which goes as a whole when the suite ends.
##
## Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R14-U-fix.md.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch quiet_load_time_2301]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE: a bench top_<tag> (R1, R2, R3 and an instance x1 of blk_<tag>) and its block
# (two pins, R1, R2), made new for every row. The earlier session's work is the sheet with one
# device more, REARLIER, so that it is found again by its bytes.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set HIER [file join $scratch lib]
file mkdir $HIER
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set SYMTEXT $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 0 0 0 {name=R2 value=2k}\n"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $HIER"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    unset -nocomplain ::autosave_aside_said ::autosave_failed_said
    set ::ASKED {}
}
# a bench and its block, both 100 s old, the bench loaded as a script loads it
proc hier {tag} {
    fresh
    set ::T0 [clock seconds]
    set ::TOP [file join $::HIER top_$tag.sch] ; set ::BLK [file join $::HIER blk_$tag.sch]
    wbin [file join $::HIER blk_$tag.sym] $::SYMTEXT
    set ::TOPTEXT "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 200 200 0 0 {name=R2 value=1k}\nC {devices/res} 200 400 0 0 {name=R3 value=1k}\nC {colib/blk_$tag.sym} 500 0 0 0 {name=x1}\n"
    wbin $::TOP $::TOPTEXT
    wbin $::BLK $::BLKTEXT
    file mtime $::TOP [expr {$::T0 - 100}] ; file mtime $::BLK [expr {$::T0 - 100}]
    xschem load $::TOP ; xschem unselect_all
}
# the earlier session's file beside cell file c, `age` seconds old: the cell's text and REARLIER
proc plant {c age text} {
    set b "[file rootname $c]~[file extension $c]"
    wbin $b "${text}C {devices/res} 800 0 0 0 {name=REARLIER value=77k}\n"
    file mtime $b [expr {[clock seconds] - $age}]
    return $b
}
# the cell's file gets the time of NOW, as a touch, a checkout or another program's save gives it
proc now {c} { file mtime $c [clock seconds] }
# where the earlier session's work is after the action: KEPT (in a kept file), IN-THE-FILE
# (the autosave file still holds it) or GONE; and how many files were kept
proc outcome {c} {
    set d [file dirname $c] ; set r [file rootname [file tail $c]] ; set e [file extension $c]
    set b [file join $d $r~$e]
    set kept [lsort [glob -nocomplain -tails -directory $d ${r}_unsaved_*]]
    set inbak 0 ; set inkept 0
    if {[file exists $b]} { set inbak [regexp {name=REARLIER\M} [rbin $b]] }
    foreach k $kept { if {[regexp {name=REARLIER\M} [rbin [file join $d $k]]]} { set inkept 1 } }
    return [list [expr {$inkept ? "KEPT" : ($inbak ? "IN-THE-FILE" : "GONE")}] [llength $kept]]
}
proc down {} { xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; return [xschem get currsch] }
proc motion {} { catch {xschem callback [xschem get current_win_path] 6 100 100 0 0 0 0} }

# the question of a save over a file that changed is recorded and answered Yes
set ::ASKED {}
if {[llength [info procs ::ask_save]]} { rename ::ask_save ::q_real_ask_save }
proc ::ask_save {args} { lappend ::ASKED [string range [lindex $args 0] 0 200] ; return yes }
# issue 2453: the save of these rows is a hand's; a script's is not asked and writes nothing over a changed file
proc ::save_file_changed_ask {f told} { if {$told} { return yes } ; return [save_changed_file_box [save_file_changed_words $f]] }
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::q_real_box }
proc ::tk_messageBox {args} { return ok }

group {Q, the quiet roads} {
    # ---- the way down by hand, the QUIET way up, the file's time moved, the first edit ----
    hier q1
    set l [down]
    xschem go_back 2
    plant $::TOP 50 $::TOPTEXT
    now $::TOP
    del R1
    check "U2301-Q1 A QUIET WAY UP (`xschem go_back 2`), an earlier session's file 50 s old beside the bench, the\
           bench's FILE given the time of now, then the first edit: the earlier work is kept aside (one file)" \
        [list $l [xschem get currsch] [outcome $::TOP]] {1 0 {KEPT 1}}
    xschem set_modify 0

    # ---- a load that keeps the undo list ----
    hier q2
    xschem load -noundoreset $::TOP
    plant $::TOP 50 $::TOPTEXT
    now $::TOP
    del R1
    check "U2301-Q2 `xschem load -noundoreset` of the bench (as the cell view dialog loads), the same file and\
           the same new time, then the first edit: kept aside" \
        [outcome $::TOP] {KEPT 1}
    xschem set_modify 0

    # ---- a quiet way DOWN: the block's own file ----
    hier q3
    xschem descend -inst x1 0
    set l [xschem get currsch]
    plant $::BLK 50 $::BLKTEXT
    now $::BLK
    del R2
    set o [outcome $::BLK]
    xschem set_modify 0
    xschem go_back 2
    check "U2301-Q3 A QUIET WAY DOWN (`xschem descend -inst x1 0`), an earlier session's file beside the BLOCK,\
           the block's file given the time of now, then the first edit in the block: kept aside" \
        [list $l $o] {1 {KEPT 1}}
    xschem set_modify 0

    # ---- the whole quiet walk, down and up ----
    hier q4
    xschem descend -inst x1 0
    xschem go_back 2
    plant $::TOP 50 $::TOPTEXT
    now $::TOP
    del R1
    check "U2301-Q4 a whole quiet walk (down and up, both quiet), the new time, the first edit: kept aside" \
        [list [xschem get currsch] [outcome $::TOP]] {0 {KEPT 1}}
    xschem set_modify 0
}
group {Q, what else reads the time} {
    # ---- the pointer's next motion: as after a hand's load ----
    hier q5
    set l [down]
    xschem go_back 2
    plant $::TOP 50 $::TOPTEXT
    now $::TOP
    set m0 [xschem get modified]
    motion
    set quiet [list $m0 [xschem get modified] [outcome $::TOP]]
    xschem set_modify 0
    hier q5c
    plant $::TOP 50 $::TOPTEXT
    now $::TOP
    set m0 [xschem get modified]
    motion
    set hand [list $m0 [xschem get modified] [outcome $::TOP]]
    if {[lindex $hand 1] eq {0}} {
        puts "skip: U2301-Q5 the pointer's next motion after a quiet walk (a motion marks no sheet on this arm: $hand)"
    } else {
        check "U2301-Q5 AFTER A QUIET WALK THE WINDOW ANSWERS A FILE'S NEW TIME AS AFTER A HAND'S LOAD: the\
               pointer's next motion does the same in both (the sheet marked, the earlier work kept before the\
               mark's autosave write), and the earlier work is in a file" \
            [list [expr {$quiet eq $hand}] [lindex $quiet 2 0] [lindex $hand 2 0]] {1 KEPT KEPT}
    }
    puts "note: U2301-Q5 after the quiet walk {modified before, after, the earlier work}: $quiet ; after a hand's load: $hand"
    xschem set_modify 0

    # ---- File > Save over a file that got a new time: asked, as after a hand's load ----
    hier q6
    set l [down]
    xschem go_back 2
    set ::autosave_backup 0
    del R1
    set h_ [open $::TOP a] ; puts $h_ {} ; close $h_ ; now $::TOP ;# (the bytes change too: issue 2453)
    set ::ASKED {}
    xschem save
    set quiet [llength [lsearch -all -glob $::ASKED {*Has been changed since opening*}]]
    set ::autosave_backup 1
    hier q6c
    set ::autosave_backup 0
    del R1
    set h_ [open $::TOP a] ; puts $h_ {} ; close $h_ ; now $::TOP ;# (the bytes change too: issue 2453)
    set ::ASKED {}
    xschem save
    set hand [llength [lsearch -all -glob $::ASKED {*Has been changed since opening*}]]
    set ::autosave_backup 1
    check "U2301-Q6 an edit after a quiet walk, the bench's file given a new time, File > Save: the question `Has\
           been changed since opening` is asked once, as after a hand's load" \
        [list $quiet $hand] {1 1}
}
group {Q, as before} {
    # ---- a hand's way down and up ----
    hier q7
    set l [down]
    xschem go_back 0
    plant $::TOP 50 $::TOPTEXT
    now $::TOP
    del R1
    check "U2301-Q7 a hand's way down and up (it noted the time before this issue too): kept aside" \
        [list $l [outcome $::TOP]] {1 {KEPT 1}}
    xschem set_modify 0

    # ---- an OLDER file is still not kept ----
    hier q8
    set l [down]
    xschem go_back 2
    plant $::TOP 150 $::TOPTEXT
    del R1
    check "U2301-Q8 after a quiet walk an earlier file OLDER than the bench's file is written over as before\
           (never offered: issue 1959): nothing kept" \
        [outcome $::TOP] {GONE 0}
    xschem set_modify 0

    # ---- the netlister's walk puts the window's own time back ----
    hier q9
    file mtime $::BLK [expr {$::T0 - 10}]
    set rc [catch {xschem netlist} e]
    plant $::TOP 50 $::TOPTEXT
    del R1
    check "U2301-Q9 a netlist of the hierarchy reads the block (its file is NEWER than the earlier work) and\
           comes back: the window holds the bench's time, not the block's, and the earlier work beside the\
           bench is kept aside at the first edit" \
        [list $rc [xschem get currsch] [outcome $::TOP]] {0 0 {KEPT 1}}
    xschem set_modify 0
}

catch {fresh}
if {$fail} {
    puts "RESULT: $fail check(s) FAILED ($npass passed)"
} else {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
