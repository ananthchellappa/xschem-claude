# test_count_word_own_count_2201.tcl -- issue 2201 (doc/claude/issues/2201-*.md):
#
#   A WORD TYPED AS A COUNT LEAVES EACH DEVICE ITS OWN COUNT. In Edit Properties with
#   `Apply to` on several devices, what is no number typed into a count was put back to
#   the SHOWN device's old count on every one of them: counts of 3, 5000, 7 and 1000 all
#   became the shown device's 2. Now each device is put back to the count it held itself
#   (devlim_clamp_own(), src/editprop.c; devlim::corrections reads the device's own text).
#
#   Z*  both arms: the rule asked directly, and the command the form's OK gives
#       (`xschem apply_properties selected ...`), which needs no display
#   F*  the form (a display): the card's case with OK and with Apply, the keyboard still
#       in the field; the field left with Tab is as it was (the check at a loss of focus
#       reads the shown device only: not this issue's question; what OK writes after the
#       Tab is issue 2280's, test_count_word_after_tab_2280)
#   L*  the session log (with --logdir): the OK's line given again ends where the
#       session ended
#
# NO ROW MAKES A NETLIST AND NO ROW SAVES A SHEET. Seen red on the code before the change:
# doc/claude/left_1915_batch/receipts/R12-T-fix.md.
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
proc pcall {args} { if {[catch {uplevel #0 $args} r]} { return "raised: $r" } ; return $r }

set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
if {$GUI} { catch {wm geometry . 900x600+20+20} ; update }
set scratch [test_scratch count_word_2201]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]

# THE FIXTURE: a library of its own with one bench of five sky130 resistors, whose counts
# are 2, 3, 5000 (written before the ceiling was), 7 and 1000, and a plain one.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
puts $fp "DEFINE sky130_fd_pr $LIB"
puts $fp "DEFINE devices [file join $repo xschem_library devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=1\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"
file mkdir [file join $scratch alib bench schematic]
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
set x 0
foreach {n c} {RA 2 RB 3 RC 5000 RD 7 RE 1000} { puts $fp [format $RES $x $n $c] ; incr x 300 }
puts $fp "C {devices/res.sym} 0 400 0 0 {name=R9 value=1k}"
close $fp
set have_res [file exists [file join $LIB res_high_po_0p35 symbol res_high_po_0p35.sym]]

set ::told {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2201_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2201_real_echo]]} { catch {::s2201_real_echo $line $tag} }
    return
}
proc warnings {} { set n {} ; foreach t $::told { if {[string match {warning: *} $t]} { lappend n $t } } ; return $n }
proc ns {inst} { return [pcall xschem getprop instance $inst ns] }
proc counts {} { set r {} ; foreach i {RA RB RC RD RE} { lappend r [ns $i] } ; return $r }
proc W {inst val set} { return "warning: $inst (res_high_po_0p35): ns=$val must be a whole number from 1 to 1000; ns set to $set" }
proc SL {inst val set} { return "ns set to $set on $inst: ns=$val must be a whole number from 1 to 1000" }
proc clear_line {} { set ::told {} ; catch {set ::devlim::last {}} ; catch {xschem statusmsg { }} }
proc sline {} {
    set t {}
    if {$::GUI} { update ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# the session's own number of a device, by its name
proc idof {name} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i name] eq $name} { return [xschem instance_id $i] } }
    return -1
}
# (the engine's list of what is selected is read once after the commands, as a click leaves it)
proc sel {args} { xschem unselect_all ; foreach i $args { xschem select instance $i } ; xschem get lastsel }
set START {2 3 5000 7 1000}
set OWN {2 3 1000 7 1000}

if {!$have_res} {
    puts "skip: Z1-Z7 F1-F3 L1 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench
uplevel #0 [list source [file join $LIB sky130_limits.tcl]]
uplevel #0 [list source [file join $LIB sky130_res.tcl]]

group Z {
    set M res_high_po_0p35
    set r [pcall devlim::corrections RB $M $M {name=RA ns=2} {name=RA ns=abc} {name=RB ns=abc} {name=RB ns=3}]
    check "T2201-Z1 the rule, given the device's own text as its seventh word: a word in the count is put back to the count THIS device held, 3, not the shown device's 2, and the sentence names that count" \
        [list [xschem get_tok [lindex $r 0] ns] [lindex $r 1 0 1] [lindex $r 1 0 2] [lindex $r 1 0 3]] \
        [list 3 3 "RB ($M): ns=abc must be a whole number from 1 to 1000; ns set to 3" [SL RB abc 3]]
    set r [pcall devlim::corrections RA $M $M {name=RA ns=2} {name=RA ns=abc} {name=RA ns=abc}]
    check "T2201-Z2 the rule without that word reads the old text it is given, as ever (the form's check when a field is left; a script): back to 2" \
        [list [xschem get_tok [lindex $r 0] ns] [lindex $r 1 0 1]] {2 2}
    set a [pcall devlim::corrections RC $M $M {name=RA ns=2} {name=RA ns=abc} {name=RC ns=abc} {name=RC ns=5000}]
    set b [pcall devlim::corrections RX $M $M {name=RA ns=2} {name=RA ns=abc} {name=RX ns=abc} {name=RX}]
    set c [pcall devlim::corrections RX $M $M {name=RA ns=2} {name=RA ns=abc} {name=RX ns=abc} {name=RX ns=k}]
    check "T2201-Z3 the device's own count by the rule the shown device always had: one above the ceiling comes back as the ceiling, one that is not written or is itself a word as the minimum" \
        [list [lindex $a 1 0 1] [lindex $b 1 0 1] [lindex $c 1 0 1]] {1000 1 1}

    # the command the form's OK gives: `Apply to` on All Selected, the form on RA, `abc` typed
    sel RA RB RC RD RE
    set old [xschem getprop instance RA]
    set new [xschem subst_tok $old ns abc]
    clear_line
    set did [pcall xschem apply_properties selected [idof RA] $new $old 1]
    set after [counts]
    set w [warnings]
    pcall xschem undo
    check "T2201-Z4 `Apply to` on All Selected over five resistors whose counts are 2, 3, 5000, 7 and 1000, the form on the first, a word typed as the count: each keeps its own (the one above the ceiling comes to the ceiling), each is told once with its own count, and one undo gives all five back" \
        [list $did $after $w [counts]] \
        [list 1 $OWN [list [W RA abc 2] [W RB abc 3] [W RC abc 1000] [W RD abc 7] [W RE abc 1000]] $START]

    sel RA RB RC RD RE
    clear_line
    set did [pcall xschem apply_properties selected [idof RA] [xschem subst_tok $old ns 2.5] $old 1]
    set after [counts]
    pcall xschem undo
    sel RA RB RC RD RE
    set did2 [pcall xschem apply_properties selected [idof RA] [xschem subst_tok $old ns 5000] $old 1]
    set after2 [counts]
    pcall xschem undo
    check "T2201-Z5 a NUMBER typed as the count goes to every device as before: 2.5 makes each 3, 5000 makes each the ceiling" \
        [list $did $after $did2 $after2 [counts]] [list 1 {3 3 3 3 3} 1 {1000 1000 1000 1000 1000} $START]

    sel RB
    clear_line
    set rc [catch {xschem setprop instance RB ns abc} msg]
    set a [list $rc [string match {*the value was not taken*ns is still 3*} $msg] [ns RB]]
    set p [xschem getprop instance RB]
    pcall xschem setprop instance RB allprops [xschem subst_tok $p ns abc]
    set b [ns RB]
    pcall xschem undo
    check "T2201-Z6 the typed commands are as they were: `xschem setprop instance RB ns abc` is refused and RB keeps 3; the whole string with a word in the count puts the count back to 3" \
        [list $a $b [counts]] [list {1 1 3} 3 $START]

    sel RA RB
    clear_line
    set did [pcall xschem apply_properties current [idof RB] [xschem subst_tok [xschem getprop instance RB] ns abc] [xschem getprop instance RB] 1]
    set after [counts]
    pcall xschem undo
    check "T2201-Z7 `Apply to` on Only Current: the one device is put back to its own count and no other is touched, as before" \
        [list $did $after [warnings]] [list 1 $START [list [W RB abc 3]]]
    xschem unselect_all
}

if {$GUI} {
    proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
    proc close_form {} { catch {while {[winfo exists .dialog]} { catch {slickprop::cancel}; catch {destroy .dialog}; update }} }
    proc form_on {args} { close_form ; sel {*}$args ; xschem edit_prop ; settle ; return [winfo exists .dialog] }
    proc ent {tok} { return $::slickprop::cur(entry,$tok) }
    proc f_wait {cond {bound_ms 3000}} {
        set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < $bound_ms} { settle 2 ; if {[uplevel #0 [list expr $cond]]} { return 1 } ; after 40 }
        return 0
    }
    proc f_stable {{w .dialog} {bound_ms 4000}} {
        set t0 [clock milliseconds] ; set last {} ; set since $t0
        while {[clock milliseconds] - $t0 < $bound_ms} {
            settle 2
            if {![winfo exists $w]} { return 0 }
            set g [wm geometry $w]
            if {$g ne $last} { set last $g ; set since [clock milliseconds] }
            if {[clock milliseconds] - $since >= 300} { return 1 }
            after 40
        }
        return 0
    }
    proc type_into {tok v} {
        set ::f_e [ent $tok]
        focus -force $::f_e
        f_wait {[focus] eq $::f_e}
        $::f_e delete 0 end ; $::f_e insert 0 $v
        event generate $::f_e <KeyRelease> -keysym 0
        settle
        return [expr {[focus] eq $::f_e}]
    }
    proc fline {} { if {![winfo exists .dialog.flim] || ![winfo ismapped .dialog.flim]} { return {} } ; return [.dialog.flim cget -text] }
    proc shown {} { return [lindex [.dialog.hdr cget -text] 0] }
    # the commands of a piece of the session log, each whole (a property text has line ends in it)
    proc logged_commands {text} {
        set out {} ; set cmd {}
        foreach l [split $text \n] {
            append cmd [expr {$cmd eq {} ? {} : "\n"}] $l
            if {[info complete $cmd]} { if {[string trim $cmd] ne {}} { lappend out $cmd } ; set cmd {} }
        }
        return $out
    }
    set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
    set haslog [expr {$LOGF ne {} && [file exists $LOGF]}]

    group F {
        unset -nocomplain ::slickprop_geometry
        set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
        set up [form_on RA RB RC RD RE] ; f_stable
        set on [shown]
        set own [ns $on] ; if {$own > 1000} { set own 1000 }
        set ::slickprop_apply_scope selected
        if {$haslog} { catch {xschem log_action {# s2201 mark}} ; set n0 [file size $LOGF] }
        clear_line
        set kb [type_into ns abc]
        .dialog.fb.ok invoke
        settle ; f_stable
        set fl [split [fline] \n]
        set a [list $up $kb [counts] [llength [warnings]] [winfo exists .dialog] [lindex $fl 0] [lindex $fl end] [sline]]
        set fld {} ; catch {set fld [[ent ns] get]}
        catch {.dialog.fb.ok invoke} ; settle
        set b [list $fld [winfo exists .dialog] [llength [warnings]]]
        set added {}
        if {$haslog} { set fd [open $LOGF r] ; seek $fd $n0 ; set added [logged_commands [read $fd]] ; close $fd }
        close_form
        pcall xschem undo
        check "T2201-F1 key q on five selected resistors (counts 2, 3, 5000, 7, 1000), `Apply to` on All Selected, `abc` typed into ns and OK with the keyboard still in the field: each keeps its own count, five warnings, the form stays up, its line begins with the sentence of the device it shows and ends by counting the three it has no room for, its field shows that device's count, the status line counts the other four; a second OK closes the form; one `u` gives all five back" \
            [list $a $b [counts]] \
            [list [list 1 1 $OWN 5 1 [SL $on abc $own] {and 3 more: see the Command window} "[SL $on abc $own] (+4 more)"] [list $own 0 5] $START]

        form_on RA RB RC RD RE ; f_stable
        set on [shown]
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns abc
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [counts] [llength [warnings]] [winfo exists .dialog]]
        close_form
        pcall xschem undo
        check "T2201-F2 the same with Apply: each device keeps its own count, five warnings, the form stays; one `u` gives all five back" \
            [list $a [counts]] [list [list $OWN 5 1] $START]

        form_on RA RB RC RD RE ; f_stable
        set on [shown]
        set own [ns $on] ; if {$own > 1000} { set own 1000 }
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns abc
        tk::TabToWindow [tk_focusNext [ent ns]] ; settle ; f_stable
        set a [list [[ent ns] get] [counts] [llength [warnings]]]
        close_form
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        check "T2201-F3 the field LEFT with Tab is as it was: the form's field goes back to the count of the device the form shows, said once, and nothing is on the sheet" \
            $a [list $own $START 1]
        xschem unselect_all

        if {!$haslog} {
            puts "skip: T2201-L1 the session log is off on this arm (run with --logdir)"
        } else {
            set lines {} ; foreach l $added { if {[string match {xschem apply_properties *} $l]} { lappend lines $l } }
            sel RA RB RC RD RE
            set did {} ; if {[llength $lines] == 1} { set did [pcall uplevel #0 [lindex $lines 0]] }
            set again [counts]
            pcall xschem undo
            xschem unselect_all
            check "T2201-L1 the OK of F1 wrote ONE line into the session log (the second OK, which wrote nothing, none); that line given again with the five selected ends where the session ended: each device its own count" \
                [list [llength $lines] $did $again [counts]] [list 1 1 $OWN $START]
        }
    }
} else {
    puts "skip: T2201-F1 T2201-F2 T2201-F3 T2201-L1 the property form needs a display"
}
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
