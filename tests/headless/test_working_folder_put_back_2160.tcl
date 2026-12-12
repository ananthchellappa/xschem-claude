# test_working_folder_put_back_2160.tcl -- issue 2160 (doc/claude/issues/2160-*.md):
#
#   THE FOLDER XSCHEM WORKS IN IS PUT BACK WHEN A PRESS FAILS. The doors that start a command
#   in another folder (the Simulate button, Waves > `External viewer`, Simulation > `Shell
#   [simulation path]`, a tab's `Open circuit dir. term.` and `Open sim. dir. term.`) go to
#   that folder, start the command and come back. A terminal setting that raises when it is
#   worked out (`set terminal {${HOME}/bin/x}`: `can't read "HOME": no such variable`) raised
#   between the two, and xschem went on working in the netlist folder: every relative path
#   typed later started from there. The folder is now put back whatever the start did. A
#   press that raises still raises what it raised; where the terminal setting is what cannot
#   be read, the press says one sentence since issue 2215 and raises nothing (rows R1 to R3).
#
#   R*  a setting that raises, at each door: the folder after the press
#   N*  the user's next action after it: a relative name
#   F*  a press that fails without raising, and one that works: the folder, and where the
#       command was started
#   E*  the other doors that go to the netlist folder around a start: `Utile Stimuli
#       Translate`, `Edit Netlist`, the tab menu's `Edit netlist`
#   P*  a terminal started through another program: silent as before (not this issue's)
#
# Nothing is installed and no terminal is started: the stand-in is a small script in the
# suite's scratch folder. Seen red on the code before the cure:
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
set scratch [test_scratch working_folder_2160]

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
set NONE s2160_no_such_terminal
set HAVE s2160_terminal_here
standin [file join $bin $HAVE]

set ::boxes {} ; set ::errs {}
if {$GUI} {
    rename ::tk_messageBox ::s2160_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return ok }
}
rename ::puts ::s2160_real_puts
proc ::puts {args} {
    if {[llength $args] == 2 && [lindex $args 0] eq {stderr}} { lappend ::errs [lindex $args 1] ; return }
    uplevel 1 [linsert $args 0 ::s2160_real_puts]
}
proc ran {} {
    set n 0
    while {$n < 500 && ![file exists $::ran]} { update ; after 20 ; incr n }
    update
    return [file exists $::ran]
}
# the folder the stand-in was started in
proc ran_in {} {
    if {![file exists $::ran]} { return none }
    set f [open $::ran r] ; set t [split [string trimright [read $f]] \n] ; close $f
    return [lindex $t 0]
}
# one press of a door: {outcome, the folder xschem works in after it}. The row has its
# answer then; the folder is put back for the rows that follow (on the code before the cure
# the press left it in the netlist folder)
proc press {script} {
    set ::boxes {} ; set ::errs {}
    file delete -force $::ran
    set r ok
    if {[catch {uplevel #0 $script} e]} { set r "raised: $e" }
    update
    set wd [pwd]
    cd $::here
    return [list $r $wd]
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
# a variable that is not there, in a name of this suite's own (the card's `${HOME}` is the
# same case: no variable `HOME` is in view where the command is worked out)
set RAISES {${S2160_NO_SUCH_VAR}/bin/x}
set WHY {can't read "S2160_NO_SUCH_VAR": no such variable}

# ---- R: a terminal setting that raises when it is worked out --------------------------------
group R {
    check "R0 the fixture: xschem works in a folder that is not the netlist folder, and the simulator in use opens a terminal" \
        [list [expr {$here ne $::netlist_dir}] [string range $::sim(spice,$::sim(spice,default),cmd) 0 11]] [list 1 "\$terminal -e"]
    set ::terminal $RAISES
    lassign [press {simulate_from_button}] r wd
    check "R1 the Simulate button, the terminal setting `$RAISES`: the press says its sentence and raises nothing (issue 2215; before: it raised), and the folder xschem works in is as it was" \
        [list $r [llength [lsearch -all -glob $::errs "*cannot be read ($WHY)*"]] [expr {$wd eq $here ? {as it was} : $wd}]] [list ok 1 {as it was}]
    lassign [press $SHELL] r wd
    check "R2 Simulation > `Shell \[simulation path\]`, the same setting: its sentence, no raise, and the folder is as it was" \
        [list $r [llength [lsearch -all -glob $::errs "*cannot be read ($WHY)*"]] [expr {$wd eq $here ? {as it was} : $wd}]] [list ok 1 {as it was}]
    set save_def $::sim(spicewave,default)
    set ::sim(spicewave,default) 1
    lassign [press {waves external}] r wd
    check "R3 Waves > `External viewer` (its command begins with \$terminal), the same setting: its sentence, no raise, and the folder is as it was" \
        [list $r [llength [lsearch -all -glob $::errs "*cannot be read ($WHY)*"]] [expr {$wd eq $here ? {as it was} : $wd}]] [list ok 1 {as it was}]
    set ::sim(spicewave,default) $save_def
    if {$GUI && [winfo exists .tabs] && [tabbut] ne {}} {
        foreach {what door} {term {Open circuit dir. term.} simterm {Open sim. dir. term.}} {
            lassign [press [list tab_ctx_cmd [tabbut] $what]] r wd
            check "R4.$what a pin (green before: these two entries do not raise): the tab's `$door`, the same setting: the folder is as it was" \
                [expr {$wd eq $here ? {as it was} : $wd}] {as it was}
        }
    } else {
        puts "skip: R4 the tab menu's entries exist only with a display"
    }
}

# ---- N: the user's next action --------------------------------------------------------------
group N {
    set ::terminal $RAISES
    catch {uplevel #0 simulate_from_button}
    catch {uplevel #0 $SHELL}
    set rel [file normalize s2160_rel.txt]
    cd $here
    check "N1 after the two presses a relative name typed in the Command window starts from the folder xschem was started in" \
        [expr {$rel eq [file join $here s2160_rel.txt] ? {from there} : $rel}] {from there}
    set ::terminal $HAVE
    lassign [press {simulate_from_button}] r wd
    check "N2 the setting corrected (`set terminal` to a program that is there): the next press starts the run in the netlist folder, and xschem works where it worked" \
        [list [string match {raised:*} $r] [ran] [expr {[ran_in] eq $::netlist_dir}] [expr {$wd eq $here}]] {0 1 1 1}
    set id {} ; catch {set id [set tctx::[xschem get current_win_path]_simulate_id]}
    set n 0
    while {$n < 1500 && $id ne {} && [info exists ::execute(pipe,$id)]} { update ; after 20 ; incr n }
    update
}

# ---- F: a press that fails without raising, and one that works ------------------------------
group F {
    set ::terminal $NONE
    foreach {tag script} [list simulate {simulate_from_button} shell $SHELL] {
        lassign [press $script] r wd
        check "F1.$tag no terminal program: the press starts nothing and the folder is as it was" \
            [list [string match {raised:*} $r] [file exists $::ran] [expr {$wd eq $here}]] {0 0 1}
    }
    set ::terminal $HAVE
    lassign [press $SHELL] r wd
    check "F2 `Shell \[simulation path\]` with the terminal program there: it is started in the netlist folder, and xschem works where it worked" \
        [list $r [ran] [expr {[ran_in] eq $::netlist_dir}] [expr {$wd eq $here}]] {ok 1 1 1}
    # a netlist folder that cannot be gone into: the press raises before anything moved
    set gone [file join $scratch gone]
    lassign [press [list get_shell $gone]] r wd
    check "F3 a folder that is not there: the press raises and the folder is as it was" \
        [list [string match {raised:*} $r] [expr {$wd eq $here}]] {1 1}
}

# ---- E: the other doors that go to the netlist folder around a start ------------------------
group E {
    lassign [press [list inutile_translate [file join $scratch s2160_no_such_stimuli]]] r wd
    check "E1 Simulation > `Utile Stimuli Translate` with a stimuli file that is not there: the press raises as before, and the folder is as it was" \
        [list [string match {raised:*} $r] [expr {$wd eq $here ? {as it was} : $wd}]] {1 {as it was}}
    set save_ed $::editor
    set ::editor "$HAVE \${S2160_NO_SUCH_VAR}"
    set fd [open [file join $::netlist_dir fx.spice] w] ; puts $fd {* a netlist of the suite's own} ; close $fd
    lassign [press {edit_netlist [xschem get netlist_name fallback]}] r wd
    check "E2 Simulation > `Edit Netlist`, an editor setting that raises when it is worked out: raised, and the folder is as it was" \
        [list $r [expr {$wd eq $here ? {as it was} : $wd}]] [list "raised: $WHY" {as it was}]
    if {$GUI && [winfo exists .tabs] && [tabbut] ne {}} {
        set w0 [xschem get current_win_path]
        lassign [press [list tab_ctx_cmd [tabbut] netlist]] r wd
        check "E3 the tab menu's `Edit netlist`, the same setting: raised, the folder is as it was, and the tab in front is the one it was" \
            [list $r [expr {$wd eq $here ? {as it was} : $wd}] [expr {[xschem get current_win_path] eq $w0}]] [list "raised: $WHY" {as it was} 1]
        # three tabs, the third in front, the entry of the SECOND tab's menu: the way back is
        # to the third (before the cure the second tab stayed in front)
        foreach n {two three} {
            set fn [file join $cdir $n.sch]
            file copy -force $fx $fn
            xschem new_schematic create {} $fn
            set fd [open [file join $::netlist_dir [xschem get netlist_name fallback]] w] ; puts $fd {* a netlist of the suite's own} ; close $fd
            set w_$n [xschem get current_win_path]
        }
        update
        set b2 {}
        foreach b [winfo children .tabs] { if {![catch {$b cget -command} c] && [lindex $c 3] eq $w_two} { set b2 $b } }
        set front0 [xschem get current_win_path]
        lassign [press [list tab_ctx_cmd $b2 netlist]] r wd
        set front [xschem get current_win_path]
        check "E3b three tabs, the third in front, `Edit netlist` of the second tab's menu, the same setting: raised, the folder is as it was, and the tab in front is still the third" \
            [list [expr {$b2 ne {} && $w_two ne $w_three && $front0 eq $w_three}] $r [expr {$wd eq $here ? {as it was} : $wd}] [expr {$front eq $w_three ? {the third} : $front}]] \
            [list 1 "raised: $WHY" {as it was} {the third}]
        xschem new_schematic switch $w0 {} 0
    } else {
        puts "skip: E3 E3b the tab menu's entries exist only with a display"
    }
    set ::editor $HAVE
    lassign [press {edit_netlist [xschem get netlist_name fallback]}] r wd
    check "E4 an editor that is there: it is started in the netlist folder with the netlist's name, as before, and xschem works where it worked" \
        [list $r [ran] [expr {[ran_in] eq $::netlist_dir}] [expr {$wd eq $here}]] {ok 1 1 1}
    set ::editor $save_ed
}

# ---- P: a terminal started through another program (silent as before) ----------------------
group P {
    set ::terminal [list env FOO=1 $NONE]
    lassign [press {simulate_from_button}] r wd
    set id {} ; catch {set id [set tctx::[xschem get current_win_path]_simulate_id]}
    set n 0
    while {$n < 1500 && $id ne {} && [info exists ::execute(pipe,$id)]} { update ; after 20 ; incr n }
    update
    check "P1 `set terminal {env FOO=1 $NONE}`: the press shows no box about a terminal program, as before, and the folder is as it was" \
        [list [string match {raised:*} $r] [string match {*no terminal program*} $::boxes] [expr {$wd eq $here}] [expr {[pwd] eq $here}]] {0 0 1 1}
}

rename ::puts {} ; rename ::s2160_real_puts ::puts
if {$GUI} { rename ::tk_messageBox {} ; rename ::s2160_real_box ::tk_messageBox }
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
