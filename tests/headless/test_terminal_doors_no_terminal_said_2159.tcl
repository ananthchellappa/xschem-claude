# test_terminal_doors_no_terminal_said_2159.tcl -- issue 2159 (doc/claude/issues/2159-*.md):
#
#   THE OTHER DOORS THAT START THE TERMINAL PROGRAM SAY WHAT THE SIMULATE BUTTON SAYS. With no
#   terminal program, Simulation > `Shell [simulation path]`, a tab's `Open circuit dir. term.`
#   and `Open sim. dir. term.`, and Waves > `External viewer` where the viewer's command begins
#   with `$terminal` showed a box with no title: `Can not execute 'xterm': ensure it is
#   available on the system. Error: couldn't execute "xterm": no such file or directory`. They
#   now show the box of issue 2061 (simulate_no_terminal, called by each door): a title that
#   names the door, what was not found, the ways on.
#
#   S*  Simulation > `Shell [simulation path]`
#   B*  a tab's two entries (the tab menu needs a display)
#   W*  Waves > `External viewer`
#   O*  the Simulate button's words, and every other failure, as before
#   L*  the session log (run with --logdir)
#
# The terminal program is a name of this suite's own; the stand-ins are small scripts in the
# suite's scratch folder, put on PATH here: nothing is installed and no terminal is started.
# Rows read what the box and the standard error were given, and what the stand-in was started
# with and where. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R11-Y-fix.md.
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
set scratch [test_scratch terminal_doors_2159]

# THE FIXTURE: one sheet in a folder of its own, a netlist folder of its own, the stand-ins
set cdir [file join $scratch circuit] ; file mkdir $cdir
set fx [file join $cdir fx.sch]
set f [open $fx w]
puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}
C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"
close $f
xschem load $fx
set ::netlist_dir [file join $scratch sim] ; file mkdir $::netlist_dir
set bin [file join $scratch bin] ; file mkdir $bin
set ran [file join $scratch ran.txt]
# a stand-in: it writes the folder it was started in and the words it was started with, one
# per line, and ends
proc standin {path} {
    set f [open $path w]
    puts $f "#!/bin/sh\n{ pwd; for a in \"\$0\" \"\$@\"; do printf '%s\\n' \"\$a\"; done; } > '$::ran.tmp'\nmv '$::ran.tmp' '$::ran'"
    close $f
    file attributes $path -permissions 0755
}
set path0 $::env(PATH)
set ::env(PATH) "$bin:$path0"
set NONE s2159_no_such_terminal
set HAVE s2159_terminal_here
standin [file join $bin $HAVE]

# what the box and the standard error are given
set ::boxes {} ; set ::errs {}
if {$GUI} {
    rename ::tk_messageBox ::s2159_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return ok }
}
rename ::puts ::s2159_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::s2159_real_puts]
}
# the stand-in's record is there (bounded): 1 when it ran
proc ran {} {
    set n 0
    while {$n < 500 && ![file exists $::ran]} { update ; after 20 ; incr n }
    update
    return [file exists $::ran]
}
# {the folder it was started in, its name, its words}
proc ran_with {} {
    if {![file exists $::ran]} { return none }
    set f [open $::ran r] ; set t [split [string trimright [read $f]] \n] ; close $f
    return [lreplace $t 1 1 [file tail [lindex $t 1]]]
}
# one press of a door: {outcome boxes errs}
proc press {script} {
    set ::boxes {} ; set ::errs {}
    file delete -force $::ran
    set r ok
    if {[catch {uplevel #0 $script} e]} { set r "raised: $e" }
    update
    return [list $r $::boxes $::errs]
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
# the words of a door that only opens the terminal
proc say_term {door prog} {
    return "$door started nothing: the terminal program '$prog' was not found in any folder of PATH.\n\nInstall '$prog', or name the terminal program you have with `set terminal` in your xschemrc."
}
proc say_term2 {door prog what} {
    return "$door started nothing: the terminal program '$prog' $what.\n\nName the terminal program you have with `set terminal` in your xschemrc."
}
proc say_waves {prog} {
    return "Waves > External viewer started nothing: the viewer's command opens a terminal, and the terminal program '$prog' was not found in any folder of PATH.\n\nChoose another viewer in Simulation > Configure simulators and tools (one whose command does not begin with \$terminal), or install '$prog', or name the terminal program you have with `set terminal` in your xschemrc."
}
proc say_sim {prog} {
    return "Simulate started nothing: the simulator's command opens a terminal, and the terminal program '$prog' was not found in any folder of PATH.\n\nChoose another simulator in Simulation > Configure simulators and tools (one whose command does not begin with \$terminal), or install '$prog', or name the terminal program you have with `set terminal` in your xschemrc."
}
# what the entry Simulation > `Shell [simulation path]` runs: read from the menu where there
# is one, else the words the menu is built with (build_widgets, src/xschem.tcl)
proc shell_cmd {} {
    if {$::GUI && [winfo exists .menubar.simulation] &&
        ![catch {.menubar.simulation index {Shell \[simulation path\]}} i] && $i ne {none}} {
        return [.menubar.simulation entrycget $i -command]
    }
    return {if { [set_netlist_dir 0] ne "" } { get_shell $netlist_dir }}
}
# the tab button of the tab in front
proc tabbut {} {
    set w [xschem get current_win_path]
    foreach b [winfo children .tabs] {
        if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { return $b }
    }
    return {}
}

set_sim_defaults
set here [pwd]

# ---- S: Simulation > `Shell [simulation path]` ----------------------------------------------
group S {
    set SH {Shell [simulation path]}
    set ::terminal $NONE
    lassign [press [shell_cmd]] r b e
    check "S1 `$SH` with no terminal program: nothing is started, and it is said once on the standard error: the door, what was not found, the ways on" \
        [list $r $e [file exists $::ran]] [list ok [list [say_term $SH $NONE]] 0]
    if {$GUI} {
        check "S1b the box has a title that names the door and the same words; no box says `Can not execute`" \
            [boxes $b] [list [list "$SH: no terminal program" [say_term $SH $NONE]]]
    } else {
        puts "skip: S1b the box exists only with a display"
    }
    check "S2 nothing is left behind: no command under way, and the folder xschem works in is as it was" \
        [list [llength [array names ::execute pipe,*]] [expr {[pwd] eq $here}]] {0 1}
    set ::terminal [list $NONE -geometry 100x35]
    lassign [press [shell_cmd]] r b e
    check "S3 a terminal setting of several words: the program is its first word" [list $r $e] [list ok [list [say_term $SH $NONE]]]
    set ::terminal [file join $scratch nowhere $HAVE]
    lassign [press [shell_cmd]] r b e
    check "S4 a terminal setting with a folder that is not there: `is not there`, and no word about PATH or installing" \
        [list $r $e] [list ok [list [say_term2 $SH [file join $scratch nowhere $HAVE] {is not there}]]]
    # the ways on, each followed right after the refusal
    set ::terminal $NONE
    lassign [press [shell_cmd]] r0 b e
    standin [file join $bin $NONE]
    lassign [press [shell_cmd]] r b e
    check "S5 the terminal program installed after a refused press: the next press starts it in the netlist folder and says nothing" \
        [list $r $b $e [ran] [ran_with] [expr {[pwd] eq $here}]] [list ok {} {} 1 [list $::netlist_dir $NONE] 1]
    file delete -force [file join $bin $NONE]
    set ::terminal [list $HAVE -geometry 100x35]
    lassign [press [shell_cmd]] r b e
    check "S6 `set terminal` to a program that is there (several words): the press starts it with its words, as before" \
        [list $r $b $e [ran] [ran_with]] [list ok {} {} 1 [list $::netlist_dir $HAVE -geometry 100x35]]
    set ::terminal {$::s2159_myt}
    set ::s2159_myt $NONE
    lassign [press [shell_cmd]] r b e
    check "S7 a terminal setting that is a variable is worked out when the command is started: the words it always said" \
        [list $r [llength $e] [string match "Proc execute error: couldn't execute \"$NONE\"*" [lindex $e 0]]] {ok 1 1}
}

# ---- B: a tab's `Open circuit dir. term.` and `Open sim. dir. term.` ------------------------
if {$GUI && [winfo exists .tabs] && [tabbut] ne {}} {
    group B {
        set tb [tabbut]
        foreach {what door dir} [list term {Open circuit dir. term.} $cdir simterm {Open sim. dir. term.} $::netlist_dir] {
            set ::terminal $NONE
            lassign [press [list tab_ctx_cmd $tb $what]] r b e
            check "B1.$what the tab's `$door` with no terminal program: nothing is started; the box has a title that names the door, what was not found and the ways on; the standard error holds the same words once" \
                [list $r [boxes $b] $e [file exists $::ran] [expr {[pwd] eq $here}]] \
                [list ok [list [list "$door: no terminal program" [say_term $door $NONE]]] [list [say_term $door $NONE]] 0 1]
            set ::terminal $HAVE
            lassign [press [list tab_ctx_cmd $tb $what]] r b e
            check "B2.$what the way on followed (`set terminal` to a program that is there): the entry starts it in its folder and says nothing" \
                [list $r $b $e [ran] [ran_with] [expr {[pwd] eq $here}]] [list ok {} {} 1 [list $dir $HAVE] 1]
        }
        # a terminal that lives in the circuit's folder alone: the look is made from the folder
        # the entry starts it in
        standin [file join $cdir s2159_cterm]
        set ::terminal ./s2159_cterm
        lassign [press [list tab_ctx_cmd $tb term]] r b e
        check "B3 `set terminal ./s2159_cterm`, the program in the circuit's folder alone: `Open circuit dir. term.` starts it there and says nothing" \
            [list $r $b $e [ran] [ran_with]] [list ok {} {} 1 [list $cdir s2159_cterm]]
        lassign [press [list tab_ctx_cmd $tb simterm]] r b e
        check "B3b and `Open sim. dir. term.`, whose folder holds no such program, says that it is not there" \
            [list $r $e] [list ok [list [say_term2 {Open sim. dir. term.} ./s2159_cterm {is not there}]]]
        file delete -force [file join $cdir s2159_cterm]
        # a terminal program whose path holds a space: these two entries start the whole
        # setting as one program name, so such a path is one program here, and it starts
        set spdir [file join $scratch {sp ace}] ; file mkdir $spdir
        standin [file join $spdir s2159_sterm]
        set ::terminal [file join $spdir s2159_sterm]
        foreach {what door dir} [list term {Open circuit dir. term.} $cdir simterm {Open sim. dir. term.} $::netlist_dir] {
            lassign [press [list tab_ctx_cmd $tb $what]] r b e
            check "B4.$what `set terminal` to a program that is there and whose path holds a space: the tab's `$door` starts it in its folder, with no box and no word" \
                [list $r [boxes $b] $e [ran] [ran_with]] [list ok {} {} 1 [list $dir s2159_sterm]]
        }
    }
} else {
    puts "skip: B1 B2 B3 B3b B4 the tab menu's entries exist only with a display"
}

# ---- W: Waves > `External viewer` -----------------------------------------------------------
group W {
    set save_def $::sim(spicewave,default)
    set ::sim(spicewave,default) 1
    check "W0 the fixture: the viewer in use is `Ngspice Viewer` of the list as it ships, and its command begins with \$terminal" \
        [list $::sim(spicewave,1,name) [string range $::sim(spicewave,1,cmd) 0 11]] [list {Ngspice Viewer} "\$terminal -e"]
    set ::terminal $NONE
    lassign [press {waves external}] r b e
    check "W1 Waves > `External viewer` with no terminal program: nothing is started, and it is said once on the standard error: the door, what was not found, the three ways on" \
        [list $r $e [file exists $::ran] [expr {[pwd] eq $here}]] [list ok [list [say_waves $NONE]] 0 1]
    if {$GUI} {
        check "W1b the box has a title and the same words" [boxes $b] [list [list {Waves > External viewer: no terminal program} [say_waves $NONE]]]
    } else {
        puts "skip: W1b the box exists only with a display"
    }
    set ::terminal $HAVE
    lassign [press {waves external}] r b e
    check "W2 the terminal program there: the viewer is started in it, in the netlist folder, as before" \
        [list $r $b $e [ran] [ran_with] [expr {[pwd] eq $here}]] [list ok {} {} 1 [list $::netlist_dir $HAVE -e ngspice] 1]
    # another viewer, one whose command opens no terminal: the way on the box names
    set ::terminal $NONE
    set save_cmd $::sim(spicewave,0,cmd)
    standin [file join $bin s2159_viewer]
    set ::sim(spicewave,0,cmd) {s2159_viewer "$n.raw"}
    set ::sim(spicewave,default) 0
    lassign [press {waves external}] r b e
    check "W3 another viewer chosen (its command opens no terminal): it is started, with no terminal program on the machine" \
        [list $r $b $e [ran] [ran_with]] [list ok {} {} 1 [list $::netlist_dir s2159_viewer [file join $::netlist_dir fx.raw]]]
    set ::sim(spicewave,0,cmd) {s2159_no_such_viewer "$n.raw"}
    lassign [press {waves external}] r b e
    check "W4 a viewer program that is not there (no terminal in its command): the words it always said" \
        [list $r [llength $e] [string match {Proc execute error: couldn't execute "s2159_no_such_viewer"*} [lindex $e 0]]] {ok 1 1}
    set ::sim(spicewave,0,cmd) $save_cmd
    set ::sim(spicewave,default) $save_def
}

# ---- O: the Simulate button, as before ------------------------------------------------------
group O {
    set ::terminal $NONE
    lassign [press {simulate_from_button}] r b e
    check "O1 the Simulate button with no terminal program says the words of issue 2061, unchanged" \
        [list $r $e] [list ok [list [say_sim $NONE]]]
    if {$GUI} {
        check "O1b under its own title" [lindex [boxes $b] 0 0] {Simulate: no terminal program}
    } else {
        puts "skip: O1b the box exists only with a display"
    }
    set ::terminal {}
    lassign [press [shell_cmd]] r b e
    check "O2 an empty terminal setting names no program: `Shell \[simulation path\]` says nothing about a terminal program and starts nothing" \
        [list [string match {*terminal program*} $e] [file exists $::ran] [expr {[pwd] eq $here}]] {0 0 1}
}

# ---- L: the session log (run with --logdir) -------------------------------------------------
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$GUI && $LOG ne {} && [file exists $LOG] && [winfo exists .menubar.simulation]} {
    group L {
        # the lines written since, the viewer's window reports (`#=`) left out
        proc logsince {n} {
            set fd [open $::LOG r] ; seek $fd $n ; set t {}
            foreach l [split [string trimright [read $fd]] \n] {
                set l [string trim $l]
                if {$l ne {} && ![string match {#=*} $l]} { lappend t $l }
            }
            close $fd ; return $t
        }
        set i [.menubar.simulation index {Shell \[simulation path\]}]
        set ::terminal $HAVE
        file delete -force $::ran
        set n0 [file size $LOG]
        catch {.menubar.simulation invoke $i} ; update
        set started [logsince $n0]
        check "L0 a press that starts the terminal is in the log as the entry's own words, as before" \
            [list [join $started { }] [ran]] [list {if { [set_netlist_dir 0] ne "" } { get_shell $netlist_dir }} 1]
        set ::terminal $NONE
        set ::boxes {} ; set ::errs {} ; set n0 [file size $LOG]
        catch {.menubar.simulation invoke $i} ; update
        check "L1 the entry refused: the session log holds one comment for the press, not the entry's own words" \
            [list [llength $::boxes] [logsince $n0]] [list 1 [list "# Shell \[simulation path\] started nothing: the terminal program '$NONE' was not found"]]
    }
} else {
    puts "skip: L0 L1 the session log is read with a display and --logdir"
}

rename ::puts {} ; rename ::s2159_real_puts ::puts
if {$GUI} { rename ::tk_messageBox {} ; rename ::s2159_real_box ::tk_messageBox }
set ::env(PATH) $path0
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
