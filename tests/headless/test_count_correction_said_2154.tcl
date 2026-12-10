# test_count_correction_said_2154.tcl -- issue 2154 (doc/claude/issues/2154-*.md):
#
#   A COUNT THE LIMITS CORRECT IS SAID WHERE YOU LOOK. The property form (`q`) and the
#   whole-string form of `xschem setprop` correct a count that is no number (and one that is
#   not whole, below the minimum or above the ceiling), and the only word of it was a warning
#   in the Command window, which in the user's layout lies under the schematic window. The
#   road still corrects; the schematic window's status line now says a short form of the
#   same sentence too (issue 1988's rule: xschem::field_say), beside the Command window's
#   line.
#
#   S*  the whole-string form and the typed command: what the Command window is told, what
#       the status line reads, the answer, the attribute
#   K*  as before: a value that is taken, a value the typed command does not take, a size
#       and a finger count the limits correct (the Command window alone)
#   F*  the property form itself (a display): leaving the field (said as a thing of the form:
#       nothing is on the sheet yet), OK, Apply, a read-only sheet
#   L*  the session log (with --logdir): the typed line and nothing of the status line
#   E*  without a display (no Command window): the same sentence, once, on stderr, and
#       nothing on stdout; with a display nothing is added there
#   M*  the unsaved mark; G* the form again (a display): Return, Escape, a click as the way
#       out of the field, another tab in front; C1 a scope of several
#
# NO ROW MAKES A NETLIST. Rows read the status line (the label of the window with a display,
# the editor's own record of the line without), what the Command window was told, and the
# attribute. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R11-W-fix.md.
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

set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set scratch [test_scratch count_said_2154]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]

# THE FIXTURE: a library of its own with one bench of two sky130 resistors and a plain one.
# Nothing of it is ever saved by a row, and the bench is never netlisted.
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
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n[format $RES 0 RS1 2]\n[format $RES 300 RD2 2]\nC {devices/res.sym} 600 0 0 0 {name=R9 value=1k}"
close $fp
set have_res [file exists [file join $LIB res_high_po_0p35 symbol res_high_po_0p35.sym]]

# what the Command window is told, on both arms. The stand-in answers nothing, as the
# product's own proc does.
set ::told {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2154_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2154_real_echo]]} { catch {::s2154_real_echo $line $tag} }
    return
}
proc warnings {} { set n {} ; foreach t $::told { if {[string match {warning: *} $t]} { lappend n $t } } ; return $n }
proc ns {inst} { return [pcall xschem getprop instance $inst ns] }
proc typed {args} { set rc [catch {uplevel #0 $args} r] ; return [list $rc $r] }
set LOGON 0 ; catch {set LOGON [expr {[xschem get actionlog_filename] ne {}}]}
proc done {name} { return [list 0 [expr {$::LOGON ? {} : $name}]] }
# the status line: the label of the window the editor is on (a display), else the editor's
# own record of the line
proc sline {} {
    set t {}
    if {$::GUI} { update ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
proc clear_line {} { set ::told {} ; set ::devlim::last {} ; catch {xschem statusmsg { }} }
# does the status line read a correction (the short form's words)? After a form's OK the
# line is the editor's own readout again, not an empty one
proc corrected_line {} { return [regexp { set to } [sline]] }
# the Command window's sentence and the status line's short form of it
proc W {inst val set} { return "warning: $inst (res_high_po_0p35): ns=$val must be a whole number from 1 to 1000; ns set to $set" }
proc SL {inst val set} { return "ns set to $set on $inst: ns=$val must be a whole number from 1 to 1000" }
# ... and as the form says it when a field is left: it is the field that is set, not yet the sheet
proc SLF {inst val set} { return "In the form: [SL $inst $val $set]" }
# what a command writes on stdout and stderr while it runs: {rc answer stdout {stderr lines}}
proc cap_tr {which cmd handle args} {
    switch -- $cmd {
        initialize { return {initialize finalize write} }
        finalize { return }
        write { append ::cap($which) [lindex $args 0] ; return {} }
    }
}
proc captured {args} {
    set ::cap(out) {} ; set ::cap(err) {}
    catch {flush stdout} ; catch {flush stderr}
    chan push stdout [list cap_tr out] ; chan push stderr [list cap_tr err]
    set rc [catch {uplevel #0 $args} r]
    catch {flush stdout} ; catch {flush stderr}
    chan pop stderr ; chan pop stdout
    return [list $rc $r [string trim $::cap(out)] [split [string trimright $::cap(err) \n] \n]]
}
# the stderr lines a correction must give: the sentence once without a display, none with one
proc onerr {args} { return [expr {$::GUI ? {} : $args}] }
proc allprops {inst tok val} {
    set p [xschem getprop instance $inst]
    return [typed xschem setprop instance $inst allprops [xschem subst_tok $p $tok $val]]
}

if {!$have_res} {
    puts "skip: S1-L1 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench
uplevel #0 [list source [file join $LIB sky130_res.tcl]]

# ---- S: the roads that correct ------------------------------------------------------------------
group S {
    clear_line
    set r [allprops RD2 ns abc]
    check "S1 the whole-string form with a count that is no number (`ns=abc`): still corrected (the count reads what it held) and answered with the instance's name; the Command window has the warning once, and the status line says the short form of it" \
        [list $r [ns RD2] [warnings] [sline]] [list [done RD2] 2 [list [W RD2 abc 2]] [SL RD2 abc 2]]
    clear_line
    set r [allprops RD2 ns 5000]
    set a [list $r [ns RD2] [warnings] [sline]]
    pcall xschem undo
    check "S2 the whole-string form with a count above the ceiling: 1000, the warning once, the short form in the status line; one `u` gives the count back" \
        [list $a [ns RD2]] [list [list [done RD2] 1000 [list [W RD2 5000 1000]] [SL RD2 5000 1000]] 2]
    clear_line
    set r [allprops RD2 ns 0]
    check "S3 below the minimum on that road: 1, the warning once, the short form" \
        [list $r [ns RD2] [warnings] [sline]] [list [done RD2] 1 [list [W RD2 0 1]] [SL RD2 0 1]]
    clear_line
    set r [typed xschem setprop instance RD2 ns 2.5]
    check "S4 the typed command with a number the rule corrects (2.5): stored as 3 and answered as before, the warning once, and the status line says it too" \
        [list $r [ns RD2] [warnings] [sline]] [list [done RD2] 3 [list [W RD2 2.5 3]] [SL RD2 2.5 3]]
    clear_line
    set r [allprops RS1 ns 7]
    set r2 [allprops RS1 ns abc]
    set r3 [allprops RD2 ns 4000]
    check "S5 two corrections one after the other: the Command window has both, and the status line holds the one said last" \
        [list $r2 $r3 [ns RS1] [ns RD2] [warnings] [sline]] \
        [list [done RS1] [done RD2] 7 1000 [list [string map {RD2 RS1} [W RD2 abc 7]] [W RD2 4000 1000]] [SL RD2 4000 1000]]
}

# ---- K: as before --------------------------------------------------------------------------------
group K {
    clear_line
    set r [typed xschem setprop instance RD2 ns 5]
    set r2 [allprops RD2 ns 6]
    check "K1 a count that is taken (the typed command, the whole-string form): nothing is told and the status line is as it was" \
        [list $r $r2 [ns RD2] [warnings] [corrected_line]] [list [done RD2] [done RD2] 6 {} 0]
    clear_line
    set r [typed xschem setprop instance RD2 ns abc]
    check "K2 the typed command with what is no number is not taken, as before (issue 2062): it raises its sentence, no warning is told and the status line is as it was" \
        [list [lindex $r 0] [string match {xschem setprop: the value was not taken. *} [lindex $r 1]] [ns RD2] [warnings] [corrected_line]] {1 1 6 {} 0}
    # a size and a finger count the limits correct: the Command window alone, as before
    proc ::s2154_others {cell model} {
        if {$cell ne {res}} { return {} }
        return [dict create unit u rules [list [list value 1 {} {} {}] [list m 1 {} {} whole]]]
    }
    devlim::register ::s2154_others
    clear_line
    set r [typed xschem setprop instance R9 value 0.5u]
    set a [list $r [pcall xschem getprop instance R9 value] [llength [warnings]] [corrected_line]]
    clear_line
    set r [typed xschem setprop instance R9 m 2.5]
    check "K3 a size below its minimum and a finger count that is not whole are corrected with the warning in the Command window, and the status line is as it was (as before: not this issue's)" \
        [list $a [list $r [pcall xschem getprop instance R9 m] [llength [warnings]] [corrected_line]]] \
        [list [list [done R9] 1u 1 0] [list [done R9] 3 1 0]]
    set ::devlim::providers [lsearch -all -inline -not -exact $::devlim::providers ::s2154_others]
    check "K4 the short form is one line and begins with what the count now is" \
        [list [lindex [devlim::corrections RD2 res_high_po_0p35 res_high_po_0p35 {ns=2} {ns=abc} {ns=abc}] 1]] \
        [list [list [list ns 2 [string range [W RD2 abc 2] 9 end] [SL RD2 abc 2]]]]
}

# ---- E: without a display the sentence goes to stderr, once ---------------------------------------
group E {
    set got {} ; set want {}
    foreach {v n} {5000 1000 2.5 3 0 1 1001.5 1000} {
        pcall xschem setprop instance RD2 ns 2
        clear_line
        lappend got [captured xschem setprop instance RD2 ns $v] [llength [warnings]]
        lappend want [list 0 [lindex [done RD2] 1] {} [onerr [W RD2 $v $n]]] 1
    }
    check "E1 the typed command with a count the rule corrects (5000, 2.5, 0, 1001.5): rc and the answer as before, nothing on stdout; without a display the sentence stands once on stderr, with a display nothing is written there (the Command window has it, once)" $got $want
    set got {} ; set want {}
    foreach v {5000 1001.5} {
        pcall xschem setprop instance RD2 ns 2
        clear_line
        set r [captured xschem setprop -fastundo instance RD2 ns $v]
        lappend got [list [lindex $r 0] [lindex $r 2] [lindex $r 3]] [ns RD2]
        lappend want [list 0 {} [onerr [W RD2 $v 1000]]] 1000
        pcall xschem setprop instance RD2 ns 2
        clear_line
        set p [xschem getprop instance RD2]
        set r [captured xschem setprop instance RD2 allprops [xschem subst_tok $p ns $v]]
        lappend got [list [lindex $r 0] [lindex $r 2] [lindex $r 3]] [ns RD2]
        lappend want [list 0 {} [onerr [W RD2 $v 1000]]] 1000
    }
    check "E2 the -fastundo form and the whole-string form: the same, the sentence once on stderr without a display" $got $want
    pcall xschem setprop instance RD2 ns 2
    clear_line
    set r [captured xschem setprop instance RD2 ns 7]
    set r2 [captured xschem setprop instance RD2 ns abc]
    check "E3 a count that is taken, and what the typed command does not take: nothing on stdout or stderr (the refusal is the command's raise, as before)" \
        [list [lrange $r 0 0] [lrange $r 2 3] [lindex $r2 0] [lrange $r2 2 3] [ns RD2]] [list 0 {{} {}} 1 {{} {}} 7]
    devlim::register ::s2154_others
    clear_line
    set r [captured xschem setprop instance R9 value 0.5u]
    set ::devlim::providers [lsearch -all -inline -not -exact $::devlim::providers ::s2154_others]
    check "E4 a size the limits correct goes the same way: without a display its sentence stands once on stderr" \
        [list [lindex $r 0] [lindex $r 2] [llength [lindex $r 3]] [string match {warning: R9 *value set to 1u} [lindex $r 3 0]]] \
        [list 0 {} [expr {$GUI ? 0 : 1}] [expr {$GUI ? 0 : 1}]]
}

# ---- M: the unsaved mark (the typed command) -------------------------------------------------------
group M {
    pcall xschem setprop instance RD2 ns 2
    pcall xschem set_modify 0
    catch {xschem setprop instance RD2 ns abc}
    set a [pcall xschem get modified]
    pcall xschem setprop instance RD2 ns 5000
    check "M1 the unsaved mark: what is not taken leaves the sheet unmarked; a corrected count marks it, as any edit" \
        [list $a [pcall xschem get modified] [ns RD2]] {0 1 1000}
}

# ---- C: a scope of several -------------------------------------------------------------------------
group C {
    pcall xschem setprop instance RS1 ns 2
    pcall xschem setprop instance RD2 ns 2
    clear_line
    pcall xschem unselect_all
    pcall xschem select instance RS1
    pcall xschem select instance RD2
    set old [xschem getprop instance RS1]
    # the form's door reads the form's Symbol field from the Tcl variable `symbol` (doc/claude/TEST_LESSONS.md)
    set ::symbol sky130_fd_pr/res_high_po_0p35 ; set ::no_change_attrs 0 ; set ::user_wants_copy_cell 0 ; set ::copy_cell 0
    set rc [catch {xschem apply_properties all [xschem instance_id RS1] [xschem subst_tok $old ns 1001.5] $old 1} r]
    set a [list $rc [ns RS1] [ns RD2] [lsort [warnings]] [sline]]
    pcall xschem undo
    check "C1 the form's road over a scope of several (both sky130 resistors, 1001.5): each is corrected and has its line in the Command window; the status line holds the one said last; one `u` gives both back" \
        [list $a [ns RS1] [ns RD2]] \
        [list [list 0 1000 1000 [lsort [list [string map {RD2 RS1} [W RD2 1001.5 1000]] [W RD2 1001.5 1000]]] [SL RD2 1001.5 1000]] 2 2]
    pcall xschem unselect_all
}

# ---- F: the property form -------------------------------------------------------------------------
if {$GUI} {
    proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
    proc close_form {} { catch {while {[winfo exists .dialog]} { catch {slickprop::cancel}; catch {destroy .dialog}; update }} }
    proc form_on {inst} {
        close_form
        xschem unselect_all
        xschem select instance $inst
        xschem edit_prop
        settle
        return [winfo exists .dialog]
    }
    proc ent {tok} { return $::slickprop::cur(entry,$tok) }
    proc type_into {tok v} {
        set e [ent $tok]
        focus -force $e ; settle
        $e delete 0 end ; $e insert 0 $v
        event generate $e <KeyRelease> -keysym 0
        settle
    }
    # leave <tok>'s field as Tab does (the `all` binding for Tab runs exactly this)
    proc tab_out {tok} { tk::TabToWindow [tk_focusNext [ent $tok]] ; settle }
    group F {
        pcall xschem setprop instance RD2 ns 2
        set up [form_on RD2]
        clear_line
        type_into ns abc
        tab_out ns
        check "F1 key q on the resistor, `abc` typed into ns and the field left: the field shows the count the form opened with, the Command window has the warning once, and the status line of the schematic window says the short form, as a thing of the form (nothing is on the sheet yet)" \
            [list $up [[ent ns] get] [warnings] [sline] [ns RD2]] [list 1 2 [list [W RD2 abc 2]] [SLF RD2 abc 2] 2]
        set w [xschem get top_path].statusbar.1
        puts "note: the status line has [winfo width $w] px on a screen of [winfo screenwidth .]x[winfo screenheight .]; this line needs [font measure [$w cget -font] [$w cget -text]] px"
        clear_line
        type_into ns 5000
        .dialog.fb.ok invoke
        settle
        check "F2 5000 typed and OK pressed with the keyboard still in the field: the count reads 1000, the warning is told once (not once for the field and once for OK), and the status line says the short form after the form has gone" \
            [list [ns RD2] [warnings] [sline] [winfo exists .dialog]] [list 1000 [list [W RD2 5000 1000]] [SL RD2 5000 1000] 0]
        close_form
        pcall xschem setprop instance RD2 ns 2
        form_on RD2
        clear_line
        type_into ns 3
        .dialog.fb.ok invoke
        settle
        check "F3 a count that is taken: OK stores it, nothing is told and the status line is as it was" \
            [list [ns RD2] [warnings] [corrected_line]] {3 {} 0}
        close_form
        pcall xschem setprop instance RD2 ns 2
        form_on RD2
        clear_line
        type_into ns 5000
        .dialog.fb.apply invoke
        settle
        check "F4 5000 typed and Apply pressed with the keyboard still in the field: the count reads 1000, the form stays, the warning is told once and the status line says the short form" \
            [list [ns RD2] [winfo exists .dialog] [warnings] [sline]] [list 1000 1 [list [W RD2 5000 1000]] [SL RD2 5000 1000]]
        close_form
        # the unsaved mark: the field's correction is the form's; only OK puts it on the sheet
        pcall xschem setprop instance RD2 ns 2
        pcall xschem set_modify 0
        form_on RD2
        type_into ns 5000
        tab_out ns
        set m1 [pcall xschem get modified]
        close_form
        set m2 [pcall xschem get modified]
        form_on RD2
        type_into ns 5000
        .dialog.fb.ok invoke
        settle
        check "G1 the unsaved mark: none while only the form's field is corrected, none after Cancel, one after OK" \
            [list $m1 $m2 [pcall xschem get modified] [ns RD2]] {0 0 1 1000}
        close_form
        # Return in the field is OK; Escape is Cancel
        pcall xschem setprop instance RD2 ns 2
        form_on RD2
        clear_line
        type_into ns 5000
        event generate [ent ns] <Key-Return>
        settle
        set a [list [ns RD2] [winfo exists .dialog] [warnings] [sline]]
        close_form
        pcall xschem setprop instance RD2 ns 2
        form_on RD2
        clear_line
        type_into ns 5000
        event generate [ent ns] <Key-Escape>
        settle
        check "G2 Return in the field stores 1000 and says it once, as OK does; Escape in the field leaves the count, and nothing is said" \
            [list $a [list [ns RD2] [winfo exists .dialog] [warnings] [corrected_line]]] \
            [list [list 1000 0 [list [W RD2 5000 1000]] [SL RD2 5000 1000]] [list 2 0 {} 0]]
        close_form
        # a click in another field is a way out of the field too
        form_on RD2
        clear_line
        type_into ns 5000
        set e2 [ent L]
        event generate $e2 <ButtonPress-1> -x 5 -y 5 ; event generate $e2 <ButtonRelease-1> -x 5 -y 5
        settle
        check "G3 a click in another field of the form is a way out of the field: the field shows 1000, the warning once, the form's sentence in the status line" \
            [list [[ent ns] get] [warnings] [sline]] [list 1000 [list [W RD2 5000 1000]] [SLF RD2 5000 1000]]
        close_form
        # another tab or window in front while the form's field is left: the sentence stands in
        # the status line of the one in front, and its first words keep it true there
        form_on RD2
        clear_line
        set w1 [xschem get current_win_path]
        catch {xschem new_schematic create {} {}} ; update
        set w2 [xschem get current_win_path]
        type_into ns 5000
        tab_out ns
        set a [list [expr {$w2 ne $w1}] [[ent ns] get] [sline] [xschem get current_win_path]]
        close_form
        catch {xschem new_schematic switch $w1} ; update
        catch {xschem new_schematic destroy $w2 {}} ; update
        check "G4 with another tab or window in front while the form's field is left, the form's sentence stands in the status line of the one in front (as built: its first words say whose it is); the count on the sheet is as it was" \
            [list $a [ns RD2]] [list [list 1 1000 [SLF RD2 5000 1000] $w2] 2]
        pcall xschem setprop instance RD2 ns 2
        pcall xschem set readonly 1
        form_on RD2
        clear_line
        type_into ns 5000
        tab_out ns
        set a [list [[ent ns] get] [warnings] [sline]]
        close_form
        pcall xschem set readonly 0
        check "F5 on a read-only sheet the field is corrected and said the same way when it is left (the Command window's warning, the status line's short form as a thing of the form), and the count on the sheet is as it was" \
            [list $a [ns RD2]] [list [list 1000 [list [W RD2 5000 1000]] [SLF RD2 5000 1000]] 2]
    }
} else {
    puts "skip: F1 F2 F3 F4 F5 G1 G2 G3 G4 the property form is a Tk dialog: the display arm runs them"
}

# ---- L: the session log ---------------------------------------------------------------------------
if {$GUI && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$GUI && [winfo exists .ciw.c.e] && $LOG ne {} && [file exists $LOG]} {
    group L {
        pcall xschem setprop instance RD2 ns 2
        clear_line
        set n0 [file size $LOG]
        .ciw.c.e delete 1.0 end
        .ciw.c.e insert end "xschem setprop instance RD2 ns 5000"
        ciw_exec
        update
        set fd [open $LOG r] ; seek $fd $n0 ; set added [split [string trimright [read $fd]] \n] ; close $fd
        set live {} ; foreach l $added { if {![string match {#*} $l]} { lappend live $l } }
        check "L1 typed in the Command window with the session log on: the count reads 1000, and the log holds the typed line and no line of the status line (a replay runs the command, which corrects again)" \
            [list [ns RD2] $live [sline]] [list 1000 [list {xschem setprop instance RD2 ns 5000}] [SL RD2 5000 1000]]
        pcall xschem setprop instance RD2 ns 2
        set f [file join $scratch replay.tcl]
        set fp [open $f w] ; puts $fp [join $live \n] ; close $fp
        set r [pcall replay_action_log_run $f]
        check "L2 those lines given again with Tools > `Replay action log...`: the replay ends well, and the count reads 1000 as it did in the session" \
            [list $r [ns RD2]] {1 1000}
    }
} else {
    puts "skip: L1 L2 the session log is read with --logdir, on the display arm"
}
}

rename ::ciw_echo {}
if {[llength [info commands ::s2154_real_echo]]} { rename ::s2154_real_echo ::ciw_echo }
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
