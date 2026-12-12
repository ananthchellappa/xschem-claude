# test_terminal_setting_unread_says_one_sentence_2215.tcl -- issue 2215
# (doc/claude/issues/2215-*.md):
#
#   A TERMINAL SETTING THAT CANNOT BE READ SAYS ONE SENTENCE THAT NAMES THE SETTING. With
#   `set terminal {${HOME}/bin/x}` (no variable `HOME` is in view where the command is worked
#   out) a click on Simulate raised, and Tk showed its raw box `Application Error`, `Error:
#   can't read "HOME": no such variable`. The doors that start the terminal program now say
#   one sentence (in a box with a title; on the standard error where there is no display)
#   and start nothing; the folder xschem works in is as it was (issue 2160).
#
#   U*  the setting that cannot be read, at each door: what is said, what the press answers
#   K*  what stays: settings that are read (a plain name, a variable of the environment, a
#       bracket) start as before; a raise that is not the terminal setting's is raised as
#       before; a one-word setting at the tab's two entries shows the older box
#   C*  the cure the sentence names, followed right after it
#   L*  the session log (run with --logdir)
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
set scratch [test_scratch terminal_unread_2215]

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
set HAVE s2215_terminal_here
standin [file join $bin $HAVE]

set ::boxes {} ; set ::errs {}
if {$GUI} {
    rename ::tk_messageBox ::s2215_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return ok }
}
rename ::puts ::s2215_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::s2215_real_puts]
}
proc ran {} {
    set n 0
    while {$n < 500 && ![file exists $::ran]} { update ; after 20 ; incr n }
    update
    return [file exists $::ran]
}
# what the stand-in was started with: {the folder, its words after its own name}
proc ran_with {} {
    if {![file exists $::ran]} { return none }
    set f [open $::ran r] ; set t [split [string trimright [read $f]] \n] ; close $f
    return [list [lindex $t 0] [lrange $t 2 end]]
}
# a run started by Simulate has ended (its pipe is gone)
proc run_over {} {
    set id {} ; catch {set id [set tctx::[xschem get current_win_path]_simulate_id]}
    set n 0
    while {$n < 1500 && $id ne {} && [info exists ::execute(pipe,$id)]} { update ; after 20 ; incr n }
    update
}
# one press of a door: {what it answered or raised, the boxes as {title message}, what was
# said on the standard error, the folder xschem works in after it}
proc press {script} {
    set ::boxes {} ; set ::errs {}
    file delete $::ran
    if {[catch {uplevel #0 $script} e]} { set r "raised: $e" } else { set r "answered: $e" }
    update
    set wd [pwd]
    cd $::here
    set b {}
    foreach x $::boxes {
        set t {} ; set m {}
        catch {set t [dict get $x -title]} ; catch {set m [dict get $x -message]}
        lappend b [list $t $m]
    }
    return [list $r $b $::errs [expr {$wd eq $::here ? {as it was} : $wd}]]
}
proc tabbut {} {
    set w [xschem get current_win_path]
    foreach b [winfo children .tabs] {
        if {![catch {$b cget -command} c] && [lindex $c 3] eq $w} { return $b }
    }
    return {}
}
set SHELL {if { [set_netlist_dir 0] ne "" } { get_shell $netlist_dir }}
# the sentence, as the product says it
proc say {door setting why} {
    return "$door started nothing: the terminal setting '$setting' cannot be read ($why).\n\nName the terminal program you have with `set terminal` in your xschemrc, as a plain name or a whole path."
}
proc box {door setting why} { return [list [list "$door: the terminal setting cannot be read" [say $door $setting $why]]] }

set_sim_defaults
set here [pwd]
# a variable that is not there, in a name of this suite's own (the card's `${HOME}` is the
# same case: no variable `HOME` is in view where the command is worked out)
set RAISES {${S2215_NO_SUCH_VAR}/bin/x}
set WHY {can't read "S2215_NO_SUCH_VAR": no such variable}
# the boxes a row expects: with a display the one box, without one none
proc boxes_exp {door setting why} { return [expr {$::GUI ? [box $door $setting $why] : {}}] }

# ---- U: the setting that cannot be read, at each door ------------------------------------------
group U {
    check "U0 the fixture: the simulator in use opens a terminal, and xschem works in a folder that is not the netlist folder" \
        [list [string range $::sim(spice,$::sim(spice,default),cmd) 0 11] [expr {$here ne $::netlist_dir}]] [list "\$terminal -e" 1]
    set ::terminal $RAISES
    set r [press {simulate_from_button}]
    check "U1 the Simulate button, `set terminal {$RAISES}`: the press raises nothing and starts nothing; one sentence names the door, the setting and why it cannot be read, once on the standard error[expr {$GUI ? { and once in a box with a title} : {}}]; the folder xschem works in is as it was" \
        [list [string match {raised:*} [lindex $r 0]] [lindex $r 1] [lindex $r 2] [lindex $r 3] [file exists $::ran]] \
        [list 0 [boxes_exp Simulate $RAISES $WHY] [list [say Simulate $RAISES $WHY]] {as it was} 0]
    set r [press {simulate}]
    check "U2 `simulate` typed (a script's call): it answers -1, as where no terminal program is found, and says the same" \
        [list [lindex $r 0] [lindex $r 2]] [list {answered: -1} [list [say Simulate $RAISES $WHY]]]
    set SH {Shell [simulation path]}
    set r [press $SHELL]
    check "U3 Simulation > `$SH`, the same setting: no raise, the sentence in this door's words, nothing started, the folder as it was" \
        [list [string match {raised:*} [lindex $r 0]] [lindex $r 1] [lindex $r 2] [lindex $r 3] [file exists $::ran]] \
        [list 0 [boxes_exp $SH $RAISES $WHY] [list [say $SH $RAISES $WHY]] {as it was} 0]
    set save_def $::sim(spicewave,default)
    set ::sim(spicewave,default) 1
    set WV {Waves > External viewer}
    set r [press {waves external}]
    check "U4 Waves > `External viewer` (its command begins with \$terminal), the same setting: no raise, the sentence in this door's words, the folder as it was" \
        [list [string match {raised:*} [lindex $r 0]] [lindex $r 1] [lindex $r 2] [lindex $r 3] [file exists $::ran]] \
        [list 0 [boxes_exp $WV $RAISES $WHY] [list [say $WV $RAISES $WHY]] {as it was} 0]
    set ::sim(spicewave,default) $save_def
    # a setting that a `;` splits: its first command starts the terminal, its second raises.
    # The sentence cannot know what the first did, so it does not say that nothing was started
    set SPLIT "$HAVE -x ; error s2215-after-start"
    set ::terminal $SPLIT
    set r [press $SHELL]
    set started [ran]
    set want "$SH: the terminal setting '$SPLIT' cannot be read (s2215-after-start).\n\nName the terminal program you have with `set terminal` in your xschemrc, as a plain name or a whole path."
    check "U6 `$SH` with a setting a `;` splits (`$SPLIT`): the terminal before the `;` IS started, and the sentence says that the setting cannot be read without the words `started nothing`" \
        [list [string match {raised:*} [lindex $r 0]] $started [lindex $r 2] [string match {*started nothing*} [lindex $r 1]]] \
        [list 0 1 [list $want] 0]
    set ::terminal $RAISES
    if {$GUI && [winfo exists .tabs] && [tabbut] ne {}} {
        # several words whose first cannot be read: these two entries work the setting out
        # word by word (issue 2216) and say the sentence where that raises
        set MANY "$RAISES -geometry 100x35"
        foreach {what door} {term {Open circuit dir. term.} simterm {Open sim. dir. term.}} {
            set ::terminal $MANY
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            check "U5.$what the tab's `$door`, a setting of several words that cannot be read (`$MANY`): no raise, the sentence in this door's words, nothing started, the folder as it was" \
                [list [string match {raised:*} [lindex $r 0]] [lindex $r 1] [lindex $r 2] [lindex $r 3] [file exists $::ran]] \
                [list 0 [box $door $MANY $WHY] [list [say $door $MANY $WHY]] {as it was} 0]
        }
    } else {
        puts "skip: U5 the tab menu's entries exist only with a display"
    }
}

# ---- K: what stays --------------------------------------------------------------------------
group K {
    set ::env(S2215_TERM) $HAVE
    set ::s2215_have $HAVE
    set got {} ; set exp {}
    foreach setting [list $HAVE {$env(S2215_TERM)} {[set ::s2215_have]} {$::s2215_have}] {
        set ::terminal $setting
        set r [press {simulate_from_button}]
        set started [ran]
        run_over
        lappend got [list $setting [string match {raised:*} [lindex $r 0]] [lindex $r 1] [llength [lsearch -all -glob [lindex $r 2] {*cannot be read*}]] $started]
        lappend exp [list $setting 0 {} 0 1]
    }
    check "K1 settings that ARE read start the run as before and nothing is said: a plain name, a variable of the environment, a bracket, a variable of the session" $got $exp
    # a raise that is not the terminal setting's: the simulator's own command cannot be read
    set def $::sim(spice,default)
    set save_cmd $::sim(spice,$def,cmd)
    set ::terminal $HAVE
    set ::sim(spice,$def,cmd) "\$terminal -e \{ngspice"
    set r [press {simulate_from_button}]
    set ::sim(spice,$def,cmd) $save_cmd
    check "K2 a command that cannot be read where the terminal setting can (an open brace in the simulator's own command): the press raises what it raised, as before, and nothing is said of the terminal setting" \
        [list [string match {raised:*} [lindex $r 0]] [lindex $r 1] [llength [lsearch -all -glob [lindex $r 2] {*terminal setting*}]] [lindex $r 3]] {1 {} 0 {as it was}}
    if {$GUI && [winfo exists .tabs] && [tabbut] ne {}} {
        set ::terminal $RAISES
        set got {}
        foreach what {term simterm} {
            set r [press [list tab_ctx_cmd [tabbut] $what]]
            lappend got [list [string match {raised:*} [lindex $r 0]] [llength [lindex $r 1]] [string match {Can not execute*} [lindex [lindex [lindex $r 1] 0] 1]] [lindex $r 3]]
        }
        check "K3 the tab's two entries with the ONE-word setting `$RAISES`: as before, they start the word as it is written and show the older box `Can not execute`; no raise, the folder as it was" \
            $got {{0 1 1 {as it was}} {0 1 1 {as it was}}}
    } else {
        puts "skip: K3 the tab menu's entries exist only with a display"
    }
    unset ::env(S2215_TERM)
}

# ---- C: the cure the sentence names ----------------------------------------------------------
group C {
    set ::terminal $RAISES
    set r [press {simulate_from_button}]
    # ... `set terminal`, a plain name, typed as the Command window takes it
    uplevel #0 [list set terminal $HAVE]
    set r2 [press {simulate_from_button}]
    set started [ran]
    set where [lindex [ran_with] 0]
    run_over
    check "C1 after the sentence, `set terminal <a plain name>` and Simulate again: the run starts in the netlist folder, nothing is said, and xschem works where it worked" \
        [list [llength [lindex $r 2]] [lindex $r2 1] [lindex $r2 2] $started [expr {$where eq $::netlist_dir}] [lindex $r2 3]] {1 {} {} 1 1 {as it was}}
    set ::terminal $RAISES
    set r [press $SHELL]
    uplevel #0 [list set terminal [file join $bin $HAVE]]
    set r2 [press $SHELL]
    check "C2 the same at `Shell \[simulation path\]` with a whole path: the terminal is started in the netlist folder" \
        [list [llength [lindex $r 2]] [lindex $r2 1] [lindex $r2 2] [ran] [expr {[lindex [ran_with] 0] eq $::netlist_dir}]] {1 {} {} 1 1}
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
        set ::terminal $RAISES
        set ::boxes {} ; set ::errs {} ; set n0 [file size $LOG]
        catch {.menubar.simulation invoke $i} ; update
        check "L1 the entry `Shell \[simulation path\]` with the setting that cannot be read: the session log holds one comment for the press, not the entry's own words (given again, the log starts nothing)" \
            [list [llength $::boxes] [logsince $n0]] [list 1 [list "# Shell \[simulation path\] started nothing: the terminal setting cannot be read"]]
        set bi {} ; catch {set bi [.menubar index Simulate]}
        set ::boxes {} ; set ::errs {} ; set n0 [file size $LOG]
        catch {.menubar invoke $bi} ; update
        check "L2 the bar's Simulate with the same setting: one comment for the press, not the button's own words" \
            [list [expr {$bi ne {} && $bi ne {none}}] [llength $::boxes] [logsince $n0]] [list 1 1 [list "# Simulate started nothing: the terminal setting cannot be read"]]
    }
} else {
    puts "skip: L1 L2 the session log is read with a display and --logdir"
}

rename ::puts {} ; rename ::s2215_real_puts ::puts
if {$GUI} { rename ::tk_messageBox {} ; rename ::s2215_real_box ::tk_messageBox }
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
