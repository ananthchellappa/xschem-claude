# test_simulate_no_terminal_said_2061.tcl -- issue 2061 (doc/claude/issues/2061-*.md):
#
#   THE SIMULATE BUTTON WITH NO TERMINAL PROGRAM NAMES THE WAY OUT. The first simulator of
#   the list as it ships opens a terminal (`$terminal -e {ngspice -i "$N" -a || sh}`). On a
#   machine with no terminal program a press started nothing and said, in a box with no
#   title, `Can not execute 'xterm -e {...}': ensure it is available on the system`. The box
#   now has a title and names the three ways on: another simulator in Simulation >
#   `Configure simulators and tools`, the program installed, or another program named with
#   `set terminal`. Every other failure to start says what it said.
#
#   T*  the terminal program is on no folder of PATH, is not there, or cannot be executed: the
#       box, its title, its words, what is left untouched
#   V*  a terminal setting that is a variable or a bracket: the run starts as it always did
#   X*  a terminal that lives in the netlist folder: the look is made from there
#   W*  each way on the box names, followed right after the refusal
#   O*  the other failures and the other commands, as before
#
# The terminal program is a name of this suite's own, so the rows do not depend on what is
# installed; the stand-ins are small scripts in the suite's scratch folder, put on PATH here.
# Rows read what the box and the standard error were given, and what the stand-in was
# started with. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R10-M-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
catch {test_sim_registry_isolate}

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

set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set scratch [test_scratch simulate_2061]

# THE FIXTURE: one sheet, a netlist folder of its own, and two stand-in programs
set fx [file join $scratch fx.sch]
set f [open $fx w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"
close $f
xschem load $fx
set ::netlist_dir [file join $scratch sim] ; file mkdir $::netlist_dir
set bin [file join $scratch bin] ; file mkdir $bin
set ran [file join $scratch ran.txt]
# a stand-in: it writes the words it was started with, one per line, and ends
proc standin {path} {
    set f [open $path w]
    puts $f "#!/bin/sh\nfor a in \"\$0\" \"\$@\"; do printf '%s\\n' \"\$a\"; done > '$::ran.tmp'\nmv '$::ran.tmp' '$::ran'"
    close $f
    file attributes $path -permissions 0755
}
set path0 $::env(PATH)
set ::env(PATH) "$bin:$path0"
set NONE s2061_no_such_terminal
set HAVE s2061_terminal_here
standin [file join $bin $HAVE]
standin [file join $bin s2061_sim]

# what the box and the standard error are given
set ::boxes {} ; set ::errs {}
if {$GUI} {
    rename ::tk_messageBox ::s2061_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return ok }
}
rename ::puts ::s2061_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::s2061_real_puts]
}
# one press of the Simulate button: {answer boxes errs}; the answer is what `simulate` gives
# a script (-1: nothing started)
proc press {} {
    set ::boxes {} ; set ::errs {}
    file delete -force $::ran
    set ::last_id {}
    if {[catch {set ::last_id [simulate_from_button]} e]} { return [list "raised: $e" $::boxes $::errs] }
    return [list $::last_id $::boxes $::errs]
}
# the run a press started has ended and the stand-in's record is there (bounded)
proc ended {id} {
    set n 0
    while {$n < 1500 && ([info exists ::execute(pipe,$id)] || ![file exists $::ran])} { update ; after 20 ; incr n }
    update
    return [expr {![info exists ::execute(pipe,$id)] && [file exists $::ran]}]
}
proc ran_with {} {
    if {![file exists $::ran]} { return none }
    set f [open $::ran r] ; set t [split [string trimright [read $f]] \n] ; close $f
    return [lreplace $t 0 0 [file tail [lindex $t 0]]]
}
proc orange {} {
    set v tctx::[xschem get current_win_path]_simulate
    return [expr {[info exists $v] && [set $v] eq {orange}}]
}
proc say {prog} {
    return "Simulate started nothing: the simulator's command opens a terminal, and the terminal program '$prog' was not found in any folder of PATH.\n\nChoose another simulator in Simulation > Configure simulators and tools (one whose command does not begin with \$terminal), or install '$prog', or name the terminal program you have with `set terminal` in your xschemrc."
}
# the same for a name with a folder that is not there, and for a file that cannot be executed:
# what was found, and no word about installing
proc say2 {prog what} {
    return "Simulate started nothing: the simulator's command opens a terminal, and the terminal program '$prog' $what.\n\nChoose another simulator in Simulation > Configure simulators and tools (one whose command does not begin with \$terminal), or name the terminal program you have with `set terminal` in your xschemrc."
}
# the box as the rows read it: {title message} of each
proc boxes {l} {
    set out {}
    foreach b $l {
        set t {} ; set m {}
        catch {set t [dict get $b -title]} ; catch {set m [dict get $b -message]}
        lappend out [list $t $m]
    }
    return $out
}

set_sim_defaults
set N [file join $::netlist_dir fx.spice]

# ---- T: the terminal program is not there ---------------------------------------------------
group T {
    set ::terminal $NONE
    check "T0 the fixture: the simulator in use is the first of the list as it ships, its command begins with \$terminal, and the terminal program named is on no folder of PATH" \
        [list $::sim(spice,default) [string range $::sim(spice,0,cmd) 0 11] [auto_execok $NONE]] [list 0 "\$terminal -e" {}]
    set here [pwd]
    lassign [press] id b e
    check "T1 a press starts nothing and says it once on the standard error: what was not found, and the three ways on" \
        [list $id $e] [list -1 [list [say $NONE]]]
    if {$GUI} {
        check "T1b the box has a title and the same words; no box says `Can not execute`" \
            [boxes $b] [list [list {Simulate: no terminal program} [say $NONE]]]
    } else {
        puts "skip: T1b the box exists only with a display"
    }
    check "T2 nothing was started and nothing is left behind: no run under way, the button not marked, the folder xschem works in as it was, the simulator in use as it was" \
        [list [llength [array names ::execute pipe,*]] [orange] [simulate_runs_under_way] [expr {[pwd] eq $here}] $::sim(spice,default)] \
        [list 0 0 {} 1 0]
    lassign [press] id b e
    check "T3 a second press says it again, once" [list $id [llength $e] [expr {$GUI ? [llength $b] : 1}]] {-1 1 1}
    set ::terminal [list $NONE -geometry 100x35]
    lassign [press] id b e
    check "T4 a terminal setting of several words: the program is its first word" [list $id $e] [list -1 [list [say $NONE]]]
    set ::terminal [file join $scratch nowhere $HAVE]
    lassign [press] id b e
    check "T5 a terminal setting with a folder that is not there: the file is asked, and the words say that it is not there, not that PATH was searched" \
        [list $id $e] [list -1 [list [say2 [file join $scratch nowhere $HAVE] {is not there}]]]
    # a file of that name that is there and cannot be executed: said so, and not "install it"
    set noexec [file join $scratch noexec] ; file mkdir $noexec
    standin [file join $noexec s2061_noexec] ; file attributes [file join $noexec s2061_noexec] -permissions 0644
    set ::env(PATH) "$noexec:$bin:$path0"
    set ::terminal s2061_noexec
    lassign [press] id b e
    check "T6 a terminal program that is on PATH and cannot be executed: refused, and the words say where it is and that it cannot be executed; nothing about PATH or installing" \
        [list $id $e] [list -1 [list [say2 s2061_noexec "is there ([file join $noexec s2061_noexec]) and cannot be executed"]]]
    set ::env(PATH) "$bin:$path0"
    set ::terminal [file join $noexec s2061_noexec]
    lassign [press] id b e
    check "T6b the same named with its folder" \
        [list $id $e [expr {$GUI ? [lindex [boxes $b] 0 0] : {Simulate: no terminal program}}]] \
        [list -1 [list [say2 [file join $noexec s2061_noexec] {is there and cannot be executed}]] {Simulate: no terminal program}]
}

# ---- V: a terminal setting worked out when the command is started ---------------------------
# (a variable, a bracket): it names no file to look for, and the run starts as it always did
group V {
    set ::s2061_myt [file join $bin $HAVE]
    set ::s2061_bin $bin
    set ::env(S2061_TERM) $HAVE
    foreach {tag setting} [list variable {$::s2061_myt} env-variable {$env(S2061_TERM)} \
                                bracket {[file join $::s2061_bin s2061_terminal_here]} bracket-set {[set ::s2061_myt]}] {
        set ::terminal $setting
        lassign [press] id b e
        check "V1.$tag the terminal setting `$setting`, the program there: the press starts the run in it and says nothing" \
            [list [expr {[string is integer -strict $id] && $id >= 0}] $b $e [ended $id] [ran_with]] \
            [list 1 {} {} 1 [list $HAVE -e "ngspice -i \"$N\" -a || sh"]]
    }
    set ::s2061_myt $NONE
    set ::terminal {$::s2061_myt}
    lassign [press] id b e
    check "V2 such a setting that names a program that is not there: the words it always said (the name is known only when the command is started)" \
        [list $id [llength $e] [string match "Proc execute error: couldn't execute \"$NONE\"*" [lindex $e 0]]] {-1 1 1}
    unset ::env(S2061_TERM)
    set ::terminal $NONE
}

# ---- W: the ways on the box names -----------------------------------------------------------
group W {
    # the program installed: the same press starts the run
    set ::terminal $NONE
    lassign [press] id0 b e
    standin [file join $bin $NONE]
    lassign [press] id b e
    check "W1 the terminal program installed after a refused press: the next press starts the run and says nothing" \
        [list $id0 [expr {[string is integer -strict $id] && $id >= 0}] $b $e] {-1 1 {} {}}
    check "W1b the terminal program was started with the simulator's command" \
        [list [ended $id] [ran_with]] [list 1 [list $NONE -e "ngspice -i \"$N\" -a || sh"]]
    file delete -force [file join $bin $NONE]
    lassign [press] id b e
    check "W1c the program taken away again: refused again (PATH is read at every press)" [list $id [llength $e]] {-1 1}
    # another program named with `set terminal`
    set ::terminal $HAVE
    lassign [press] id b e
    check "W2 `set terminal` to a program that is there: the press starts the run in it" \
        [list [expr {[string is integer -strict $id] && $id >= 0}] $e [ended $id] [ran_with]] \
        [list 1 {} 1 [list $HAVE -e "ngspice -i \"$N\" -a || sh"]]
    set ::terminal [file join $bin $HAVE]
    lassign [press] id b e
    check "W2b the same with the program's full path" \
        [list [expr {[string is integer -strict $id] && $id >= 0}] $e [ended $id] [lindex [ran_with] 0]] [list 1 {} 1 $HAVE]
    # another simulator, one whose command opens no terminal
    set ::terminal $NONE
    set save_cmd $::sim(spice,2,cmd) ; set save_st $::sim(spice,2,st)
    set ::sim(spice,2,cmd) {s2061_sim "$N"}
    set ::sim(spice,2,st) 0   ;# no report window at the end of the stand-in
    set ::sim(spice,default) 2
    lassign [press] id b e
    check "W3 another simulator chosen (its command opens no terminal): the press starts it, with no terminal program on the machine" \
        [list [expr {[string is integer -strict $id] && $id >= 0}] $b $e [ended $id] [ran_with]] [list 1 {} {} 1 [list s2061_sim $N]]
    set ::sim(spice,2,cmd) $save_cmd ; set ::sim(spice,2,st) $save_st
    set ::sim(spice,default) 0
}

# ---- X: a terminal that lives in the netlist folder -----------------------------------------
# (`simulate` starts the command from there: the look is made from there too)
group X {
    standin [file join $::netlist_dir s2061_simterm]
    set here [pwd]
    set ::terminal ./s2061_simterm
    lassign [press] id b e
    check "X1 `set terminal ./s2061_simterm`, the program in the netlist folder alone: the press starts the run in it, says nothing, and xschem works in the folder it worked in" \
        [list [expr {[string is integer -strict $id] && $id >= 0}] $b $e [ended $id] [ran_with] [expr {[pwd] eq $here}]] \
        [list 1 {} {} 1 [list s2061_simterm -e "ngspice -i \"$N\" -a || sh"] 1]
    set ::env(PATH) ".:$bin:$path0"
    set ::terminal s2061_simterm
    lassign [press] id b e
    check "X2 `set terminal s2061_simterm` with `.` first in PATH: the same" \
        [list [expr {[string is integer -strict $id] && $id >= 0}] $b $e [ended $id] [ran_with] [expr {[pwd] eq $here}]] \
        [list 1 {} {} 1 [list s2061_simterm -e "ngspice -i \"$N\" -a || sh"] 1]
    set ::terminal ./s2061_not_in_the_netlist_folder
    lassign [press] id b e
    check "X3 a name with a folder that is in no such place from the netlist folder: refused, `is not there`, and the folder xschem works in is as it was" \
        [list $id $e [expr {[pwd] eq $here}]] [list -1 [list [say2 ./s2061_not_in_the_netlist_folder {is not there}]] 1]
    set ::env(PATH) "$bin:$path0"
    set ::terminal $NONE
    lassign [press] id b e
    check "X4 a name that is nowhere still gets the box" [list $id $e] [list -1 [list [say $NONE]]]
    file delete -force [file join $::netlist_dir s2061_simterm]
}

# ---- L: the session log (run with --logdir) -------------------------------------------------
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$GUI && $LOG ne {} && [file exists $LOG] && ![catch {.menubar index Simulate} bi] && $bi ne {none}} {
    group L {
        proc logsince {n} { set fd [open $::LOG r] ; seek $fd $n ; set t {} ; foreach l [split [string trimright [read $fd]] \n] { if {[string trim $l] ne {}} { lappend t [string trim $l] } } ; close $fd ; return $t }
        set ::terminal $NONE
        set ::boxes {} ; set ::errs {} ; set n0 [file size $LOG]
        catch {.menubar invoke $bi} ; update
        check "L1 the bar's Simulate, refused: the session log holds one comment for the press, not the button's own words" \
            [list [llength $::boxes] [logsince $n0]] [list 1 [list "# Simulate started nothing: the terminal program '$NONE' was not found"]]
        set ::terminal $HAVE
        file delete -force $::ran
        set ::boxes {} ; set n0 [file size $LOG]
        catch {.menubar invoke $bi} ; update
        set v tctx::[xschem get current_win_path]_simulate_id
        set id [expr {[info exists $v] ? [set $v] : -1}]
        check "L2 a press that starts the run is in the log as the button's own words, as before" \
            [list [llength $::boxes] [logsince $n0] [ended $id]] [list 0 [list simulate_from_button] 1]
    }
} else {
    puts "skip: L1 L2 the session log is read with a display and --logdir"
}

# ---- O: the other failures, as before -------------------------------------------------------
group O {
    set ::terminal $NONE
    set save_cmd $::sim(spice,2,cmd)
    set ::sim(spice,default) 2
    set ::sim(spice,2,cmd) {s2061_no_such_simulator "$N"}
    lassign [press] id b e
    check "O1 a simulator program that is not there (no terminal in its command): the words it always said, on the standard error" \
        [list $id [llength $e] [string match {Proc execute error: couldn't execute "s2061_no_such_simulator"*} [lindex $e 0]]] {-1 1 1}
    if {$GUI} {
        check "O1b and in its box, which has no title" \
            [list [llength $b] [lindex [boxes $b] 0 0] [string match {Can not execute 's2061_no_such_simulator *': ensure it is available on the system. Error: *} [lindex [boxes $b] 0 1]]] {1 {} 1}
    } else {
        puts "skip: O1b the box exists only with a display"
    }
    set ::sim(spice,2,cmd) "$NONE -e sh"
    lassign [press] id b e
    check "O2 a command that names a missing terminal program by its own name, not by \$terminal: the words it always said" \
        [list $id [llength $e] [string match "Proc execute error: couldn't execute \"$NONE\"*" [lindex $e 0]]] {-1 1 1}
    set ::sim(spice,2,cmd) $save_cmd
    set ::sim(spice,default) 0
    set ::terminal {}
    lassign [press] id b e
    check "O3 an empty terminal setting names no program: the words it always said, and none about a terminal program" \
        [list $id [llength $e] [string match {Proc execute error: *} [lindex $e 0]] [string match {*terminal program*} [lindex $e 0]]] {-1 1 1 0}
    set ::terminal $NONE
}

rename ::puts {} ; rename ::s2061_real_puts ::puts
if {$GUI} { rename ::tk_messageBox {} ; rename ::s2061_real_box ::tk_messageBox }
set ::env(PATH) $path0
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
