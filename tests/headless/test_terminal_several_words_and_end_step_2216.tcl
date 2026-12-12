# test_terminal_several_words_and_end_step_2216.tcl -- issue 2216 (doc/claude/issues/2216-*.md):
#
#   TWO OLDER SMALL FAULTS BESIDE THE TERMINAL.
#   (1) A terminal setting of several words (`set terminal {xterm -geometry 100x35}`, a
#       program that is there) started at Simulate and at Simulation > `Shell [simulation
#       path]` and failed at a tab's `Open circuit dir. term.` and `Open sim. dir. term.`,
#       which took the whole setting as one program name (`Can not execute '{xterm
#       -geometry 100x35}'`). The two entries start it word by word now. A setting that is
#       ONE program whose name holds a space is still started as one word.
#   (2) A press of Simulate that raised left the step that Simulate hands to the run's end
#       waiting, and the next command xschem started the same way (an editor, a viewer) ran
#       it at its end; with a simulator that runs in the foreground the window's busy mark
#       stayed. Both are taken back where the raise is caught.
#
#   T*  (1) the tab's two entries; what stays (the other doors, a path with a space, one word)
#   E*  (2) the end step and the busy mark after a press that raises or says its sentence
#
# Nothing is installed and no terminal is started: the stand-in is a small script in the
# suite's scratch folder. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R12-XA-fix.md.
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
set scratch [test_scratch terminal_words_2216]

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
proc standin {path} {
    set f [open $path w]
    puts $f "#!/bin/sh\n{ pwd; for a in \"\$0\" \"\$@\"; do printf '%s\\n' \"\$a\"; done; } > '$::ran.tmp'\nmv '$::ran.tmp' '$::ran'"
    close $f
    file attributes $path -permissions 0755
}
set path0 $::env(PATH)
set ::env(PATH) "$bin:$path0"
set HAVE s2216_terminal_here
set NONE s2216_no_such_terminal
standin [file join $bin $HAVE]
# ONE program whose name holds a space
set spaced [file join $scratch {my bin}] ; file mkdir $spaced
set SPACED [file join $spaced {s2216 term}]
standin $SPACED

set ::boxes {} ; set ::errs {}
if {$GUI} {
    rename ::tk_messageBox ::s2216_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return ok }
}
rename ::puts ::s2216_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::s2216_real_puts]
}
proc ran {} {
    set n 0
    while {$n < 500 && ![file exists $::ran]} { update ; after 20 ; incr n }
    update
    return [file exists $::ran]
}
# what the stand-in was started with: {the folder, its own name, its words after its name}
proc ran_with {} {
    if {![ran]} { return none }
    set f [open $::ran r] ; set t [split [string trimright [read $f]] \n] ; close $f
    return [list [lindex $t 0] [file tail [lindex $t 1]] [lrange $t 2 end]]
}
proc run_over {} {
    set id {} ; catch {set id [set tctx::[xschem get current_win_path]_simulate_id]}
    set n 0
    while {$n < 1500 && $id ne {} && [info exists ::execute(pipe,$id)]} { update ; after 20 ; incr n }
    update
}
# one press of a door: {raised or not, the messages of the boxes, the folder after it}
proc press {script} {
    set ::boxes {} ; set ::errs {}
    file delete $::ran
    if {[catch {uplevel #0 $script} e]} { set r "raised: $e" } else { set r ok }
    update
    set wd [pwd]
    cd $::here
    set b {}
    foreach x $::boxes { set m {} ; catch {set m [dict get $x -message]} ; lappend b $m }
    return [list $r $b [expr {$wd eq $::here ? {as it was} : $wd}]]
}
proc tabbut {} {
    set w [xschem get current_win_path]
    foreach b [winfo children .tabs] {
        if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { return $b }
    }
    return {}
}
set SHELL {if { [set_netlist_dir 0] ne "" } { get_shell $netlist_dir }}

set_sim_defaults
set here [pwd]
set WORDS "$HAVE -geometry 100x35"

# ---- T: (1) a terminal setting of several words -----------------------------------------------
group T {
    check "T0 the fixture: the stand-in is on PATH, the circuit's folder, the netlist folder and the folder xschem works in are three" \
        [list [file executable [file join $bin $HAVE]] [expr {$cdir ne $::netlist_dir && $here ne $cdir && $here ne $::netlist_dir}]] {1 1}
    if {$GUI && [winfo exists .tabs] && [tabbut] ne {}} {
        set ::terminal $WORDS
        set r [press [list tab_ctx_cmd [tabbut] term]]
        check "T1 the tab's `Open circuit dir. term.`, `set terminal {$WORDS}`: the program is started in the circuit's folder with its two words, no box, the folder xschem works in as it was" \
            [list $r [ran_with]] [list {ok {} {as it was}} [list $cdir $HAVE {-geometry 100x35}]]
        set r [press [list tab_ctx_cmd [tabbut] simterm]]
        check "T2 the tab's `Open sim. dir. term.`, the same setting: started in the netlist folder with its two words, no box" \
            [list $r [ran_with]] [list {ok {} {as it was}} [list $::netlist_dir $HAVE {-geometry 100x35}]]
        # several words whose first is a variable of the environment, which Simulate reads
        set ::env(S2216_TERM) $HAVE
        set ::terminal {$env(S2216_TERM) -geometry 100x35}
        set got {} ; set exp {}
        foreach {what dir} [list term $cdir simterm $::netlist_dir] {
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            lappend got [list $r [ran_with]]
            lappend exp [list {ok {} {as it was}} [list $dir $HAVE {-geometry 100x35}]]
        }
        unset ::env(S2216_TERM)
        check "T2b several words whose first is a variable of the environment (`\$env(S2216_TERM) -geometry 100x35`), which Simulate reads: worked out and started at both entries" $got $exp
        # what Before took, After takes
        set got {} ; set exp {}
        foreach {what dir} [list term $cdir simterm $::netlist_dir] {
            set ::terminal $SPACED
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            lappend got [list $r [ran_with]]
            lappend exp [list {ok {} {as it was}} [list $dir {s2216 term} {}]]
        }
        check "T3 a pin: ONE program whose name holds a space (`$SPACED`) is started as one word at both entries, as before" $got $exp
        set got {} ; set exp {}
        foreach {what dir} [list term $cdir simterm $::netlist_dir] {
            set ::terminal $HAVE
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            lappend got [list $r [ran_with]]
            lappend exp [list {ok {} {as it was}} [list $dir $HAVE {}]]
        }
        check "T4 a pin: a setting of one word is started at both entries, as before" $got $exp
        set ::terminal "$NONE -geometry 100x35"
        set got {}
        foreach what {term simterm} {
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            lappend got [list [lindex $r 0] [llength [lindex $r 1]] [string match {Can not execute*} [lindex [lindex $r 1] 0]] [file exists $::ran] [lindex $r 2]]
        }
        check "T5 a pin: several words whose program is not there: nothing is started and the box `Can not execute` comes, as before; the folder as it was" \
            $got {{ok 1 1 0 {as it was}} {ok 1 1 0 {as it was}}}
        # a name the file tests cannot take: no raise of its own on the way to the start
        set ::terminal {~s2216_no_such_user/term -geometry 100x35}
        set got {}
        foreach what {term simterm} {
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            lappend got [list [lindex $r 0] [llength [lindex $r 1]] [string match {Can not execute*} [lindex [lindex $r 1] 0]] [lindex $r 2]]
        }
        check "T5b a pin: several words whose first names the home of a user that is not there: the box `Can not execute`, as before, and no raise" \
            $got {{ok 1 1 {as it was}} {ok 1 1 {as it was}}}
    } else {
        puts "skip: T1 T2 T2b T3 T4 T5 T5b the tab menu's entries exist only with a display"
    }
    set ::terminal $WORDS
    set r [press $SHELL]
    set w1 [ran_with]
    set r2 [press {simulate_from_button}]
    set w2 [ran_with]
    run_over
    check "T6 a pin: the same setting at Simulation > `Shell \[simulation path\]` and at Simulate starts the program with its words, as before" \
        [list $r $w1 [lindex $r2 0] [lindex $w2 0] [lrange [lindex $w2 2] 0 2]] \
        [list {ok {} {as it was}} [list $::netlist_dir $HAVE {-geometry 100x35}] ok $::netlist_dir {-geometry 100x35 -e}]
}

# ---- E: (2) the step handed to the run's end, and the busy mark ---------------------------------
group E {
    set RAISES {${S2216_NO_SUCH_VAR}/bin/x}
    set ::terminal $RAISES
    unset -nocomplain ::s2216_end_ran ::execute(callback)
    catch {uplevel #0 {simulate {set ::s2216_end_ran 1}}}
    cd $here
    check "E1 a press of Simulate with a terminal setting that cannot be read: the step handed to the run's end does not stay waiting" \
        [info exists ::execute(callback)] 0
    # the user's next action: another command started the same way (an editor, a viewer)
    file delete $::ran
    set id [execute 0 $HAVE]
    set n 0
    while {$n < 1500 && [info exists ::execute(pipe,$id)]} { update ; after 20 ; incr n }
    update
    check "E2 the next command xschem starts the same way runs to its end, and the end step of the Simulate that started nothing is not run at it" \
        [list [expr {$id >= 0}] [file exists $::ran] [info exists ::execute(pipe,$id)] [info exists ::s2216_end_ran]] {1 1 0 0}
    # a simulator that runs in the foreground: the window's busy mark
    set def $::sim(spice,default)
    set save_fg $::sim(spice,$def,fg)
    set ::sim(spice,$def,fg) 1
    set s0 [xschem get semaphore]
    catch {uplevel #0 simulate}
    cd $here
    set s1 [xschem get semaphore]
    set ::sim(spice,$def,fg) $save_fg
    check "E3 the same press with a simulator that runs in the foreground: the window is not left marked busy" \
        [expr {$s1 - $s0}] 0
    if {$s1 > $s0} { catch {xschem set semaphore $s0} }
    # a raise that is not the terminal setting's takes the step back too
    set save_cmd $::sim(spice,$def,cmd)
    set ::terminal $HAVE
    set ::sim(spice,$def,cmd) "\$terminal -e \{ngspice"
    unset -nocomplain ::execute(callback)
    set raised [catch {uplevel #0 {simulate {set ::s2216_end_ran 1}}}]
    cd $here
    set ::sim(spice,$def,cmd) $save_cmd
    check "E4 a press that raises for another reason (the simulator's own command cannot be read): it raises as before, and its end step does not stay waiting either" \
        [list $raised [info exists ::execute(callback)]] {1 0}
    # a pin: a run that starts keeps its end step and runs it at its end
    unset -nocomplain ::s2216_end_ran
    file delete $::ran
    uplevel #0 {simulate {set ::s2216_end_ran 1}}
    cd $here
    set started [ran]
    run_over
    set n 0
    while {$n < 500 && ![info exists ::s2216_end_ran]} { update ; after 20 ; incr n }
    check "E5 a pin: a run that starts runs its end step at its end, as before" \
        [list $started [info exists ::s2216_end_ran]] {1 1}
}

rename ::puts {} ; rename ::s2216_real_puts ::puts
if {$GUI} { rename ::tk_messageBox {} ; rename ::s2216_real_box ::tk_messageBox }
set ::env(PATH) $path0
set ::terminal xterm
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
