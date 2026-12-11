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
#   K*  as before: a value that is taken, a value the typed command does not take; and a
#       size and a finger count the limits correct, which since issue 2167 are said in the
#       status line as a count is (row K3 held "the Command window alone" until then)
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
    # a size and a finger count the limits correct: since issue 2167 every correction of the
    # limits has the status line's short form (this row pinned "the status line is as it
    # was" for them; the card `a-correction-of-the-limits-is-said-in-the-status-line-for-
    # a-count-only-and-not-in-the-form`, answered `both`, replaces that)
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
    check "K3 a size below its minimum and a finger count that is not whole are corrected with the warning in the Command window, and the status line says each too (issue 2167: every correction of the limits, not a count's alone)" \
        [list $a [list $r [pcall xschem getprop instance R9 m] [llength [warnings]] [corrected_line]]] \
        [list [list [done R9] 1u 1 1] [list [done R9] 3 1 1]]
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
        ## issue 2167 (the ruling `stay`) turned this row: it read "after the form has gone". An OK
        ## at which the limits corrected the count keeps the form up; a second OK closes it
        set a [list [ns RD2] [warnings] [sline] [winfo exists .dialog]]
        catch {.dialog.fb.ok invoke}
        settle
        check "F2 5000 typed and OK pressed with the keyboard still in the field: the count reads 1000, the warning is told once (not once for the field and once for OK), the status line says the short form, and the form stays up with the corrected count (issue 2167); a second OK closes it and says nothing more" \
            [list $a [winfo exists .dialog] [warnings]] [list [list 1000 [list [W RD2 5000 1000]] [SL RD2 5000 1000] 1] 0 [list [W RD2 5000 1000]]]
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
        ## (issue 2167 turned the second figure: Return is OK, and an OK that corrected keeps the form up)
        check "G2 Return in the field stores 1000 and says it once, as OK does (the form stays up with the corrected count: issue 2167); Escape in the field leaves the count, and nothing is said" \
            [list $a [list [ns RD2] [winfo exists .dialog] [warnings] [corrected_line]]] \
            [list [list 1000 1 [list [W RD2 5000 1000]] [SL RD2 5000 1000]] [list 2 0 {} 0]]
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

# ---- JN: the join with issue 2155 (the form's smallest size), and who reads a correction ----------
# Every fix with a sentence has four elements, the fourth the short form (issue 2167; until
# then a corrected COUNT's alone, every other fix three). JN1 lists who asks
# devlim::corrections; JN2 and JN3 hand each of them a list that holds BOTH kinds.
# JN4 to JN6: the form in a room of 1366x768 with this issue's sentence up. Since issue 2167
# the sentence stands in the form too, in ONE line under its fields: the form is taller by
# that line and its smallest size (slickprop::min_size, issue 2155) is read again with it
# (JN4 and JN5 pinned "the form has gained no line" until then; the rows of the line itself
# are in test_limits_line_in_form_2167). Another place where the form gains a line after it
# is built is Prev/Next onto a device with more fixed rows (a Limit of issue 2155): JN6
# holds that the buttons stay whole there too.
# The rows fence what stands (doc/claude/left_1915_batch/receipts/R11-JOIN-JN.md).
proc jn_all_procs {{ns ::}} {
    set r [info procs [string trimright $ns :]::*]
    foreach c [namespace children $ns] { lappend r {*}[jn_all_procs $c] }
    return $r
}
## the size rule first and the count second, then the other way round (cell `res`: R9)
proc ::s2154_mixed {cell model} {
    if {$cell ne {res}} { return {} }
    return [dict create unit u rules [list [list value 1 {} {} {}] [list m 1 1000 {} count]]]
}
proc ::s2154_mixed2 {cell model} {
    if {$cell ne {res}} { return {} }
    return [dict create unit u rules [list [list m 1 1000 {} count] [list value 1 {} {} {}]]]
}
proc jn_drop {p} { set ::devlim::providers [lsearch -all -inline -not -exact $::devlim::providers $p] }
set JSL {m set to 1000 on R9: m=5000 must be a whole number from 1 to 1000}
group JN {
    ## a reader CALLS it: the name right after an opening bracket (a text that only names the
    ## proc, as a proof of the quiz bank does, is no reader). Every proc this session holds,
    ## and every Tcl file of src/ (some are read only when their window opens); the sweep
    ## says how many it went through, so that an emptied one is seen
    set call {\[\s*(::)?devlim::corrections\M}
    set readers {} ; set nprocs 0
    foreach p [jn_all_procs] {
        incr nprocs
        if {[regexp $call [info body $p]]} { lappend readers $p }
    }
    set files {} ; set nfiles 0
    foreach f [lsort [glob -nocomplain -directory [file join $repo src] *.tcl]] {
        incr nfiles
        set fp [open $f r] ; set txt [read $fp] ; close $fp
        foreach l [split $txt \n] {
            if {![regexp {^\s*#} $l] && [regexp $call $l]} { lappend files [file tail $f] ; break }
        }
    }
    check "JN1 who reads a correction: three procs call devlim::corrections (the form's check of a field that is left, the clamp of an edit, the typed command's refusal), all in one file of the program; the sweep went through the session's procs and the Tcl files of src/" \
        [list [lsort $readers] $files [expr {$nprocs > 500}] [expr {$nfiles > 20}]] \
        [list {::devlim::clamp_edit ::devlim::not_taken ::slickprop::limits_check} property_form.tcl 1 1]

    ## (R9 is as the rows above left it: what it holds is read here and must be back at the end)
    set v0 [pcall xschem getprop instance R9 value] ; set m0 [pcall xschem getprop instance R9 m]
    devlim::register ::s2154_mixed
    set old [xschem getprop instance R9]
    set new [xschem subst_tok [xschem subst_tok $old value 0.5u] m 5000]
    set a {} ; foreach f [lindex [devlim::corrections R9 res {} $old $new $new] 1] { lappend a [llength $f] }
    clear_line
    set r [typed xschem setprop instance R9 allprops $new]
    set b [list $r [pcall xschem getprop instance R9 value] [pcall xschem getprop instance R9 m] [llength [warnings]] \
        [string match {warning: R9 *value set to 1u} [lindex [warnings] 0]] \
        [string match {warning: R9 *m=5000 must be a whole number from 1 to 1000; m set to 1000} [lindex [warnings] 1]] [sline]]
    pcall xschem undo
    jn_drop ::s2154_mixed
    devlim::register ::s2154_mixed2
    set a2 {} ; foreach f [lindex [devlim::corrections R9 res {} $old $new $new] 1] { lappend a2 [llength $f] }
    clear_line
    set r [typed xschem setprop instance R9 allprops $new]
    set b2 [list $r [pcall xschem getprop instance R9 value] [pcall xschem getprop instance R9 m] [llength [warnings]] [sline]]
    pcall xschem undo
    clear_line
    set r [typed xschem setprop instance R9 m abc]
    set c [list [lindex $r 0] [string match {xschem setprop: the value was not taken. *} [lindex $r 1]] [pcall xschem getprop instance R9 m] [warnings] [corrected_line]]
    jn_drop ::s2154_mixed2
    check "JN2 one edit the limits correct twice, a size and a count (each fix has four elements since issue 2167: the fourth is the short form), through the whole-string form: both are corrected and told once each, and the status line holds the FIRST one, the size's or the count's, and counts the other (` (+1 more)`: issue 2167, several corrections at one press); the typed command's refusal reads the same list and raises as before" \
        [list $a $b $a2 $b2 $c [pcall xschem getprop instance R9 value]] \
        [list {4 4} [list [done R9] 1u 1000 2 1 1 {value set to 1u on R9: value=0.5u is below the minimum 1u (+1 more)}] {4 4} [list [done R9] 1u 1000 2 "$JSL (+1 more)"] [list 1 1 $m0 {} 0] $v0]
}
if {$GUI} {
    ## a bounded wait for `cond` (an expression), then until the form has kept one geometry for 300 ms
    proc jn_wait {cond {bound_ms 3000}} {
        set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < $bound_ms} { settle 2 ; if {[uplevel #0 [list expr $cond]]} { return 1 } ; after 40 }
        return 0
    }
    proc jn_stable {w {bound_ms 4000}} {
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
    proc jn_in_room {w} {
        lassign $::jn_room x0 y0 x1 y1
        set x [winfo rootx $w] ; set y [winfo rooty $w]
        expr {$x >= $x0 && $y >= $y0 && $x + [winfo width $w] <= $x1 && $y + [winfo height $w] <= $y1}
    }
    ## 1 when the widget is drawn whole inside the form: at the size it asks for, in the form's own area
    proc jn_whole {b} {
        if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
        set x [winfo rootx $b] ; set y [winfo rooty $b] ; set tx [winfo rootx .dialog] ; set ty [winfo rooty .dialog]
        expr {[winfo width $b] >= [winfo reqwidth $b] && [winfo height $b] >= [winfo reqheight $b]
              && $x >= $tx && $y >= $ty && $x + [winfo width $b] <= $tx + [winfo width .dialog]
              && $y + [winfo height $b] <= $ty + [winfo height .dialog]}
    }
    proc jn_buttons {} {
        set r {}
        foreach b {.dialog.fb.ok .dialog.fb.apply .dialog.fb.cancel .dialog.fnav.prev .dialog.fnav.next} { lappend r [jn_whole $b] }
        foreach b {.dialog.fb.ok .dialog.fb.cancel .dialog} { lappend r [jn_in_room $b] }
        return $r
    }
    ## type into a field with the keyboard there: the focus is read back, with a bound, before
    ## the keys (the window manager gives it; doc/claude/TEST_LESSONS.md section 3)
    proc jn_type {tok v} {
        set ::jn_e [ent $tok]
        focus -force $::jn_e
        jn_wait {[focus] eq $::jn_e}
        $::jn_e delete 0 end ; $::jn_e insert 0 $v
        event generate $::jn_e <KeyRelease> -keysym 0
        settle
        return [expr {[focus] eq $::jn_e}]
    }
    ## Edit Properties over several instances (Prev and Next go through them)
    proc jn_form_on {args} {
        close_form
        xschem unselect_all
        foreach i $args { xschem select instance $i }
        xschem edit_prop
        settle
        return [winfo exists .dialog]
    }
    ## the form's fixed rows: all it asks for but its field area
    proc jn_fixed {} { return [expr {[winfo reqheight .dialog] - [winfo reqheight .dialog.fa.c]}] }
    ## the room issue 2155's rule keeps a form in: a screen of 1366x768, whatever this display is
    set ::jn_room {0 0 1366 768}
    if {[llength [info commands ::screen_room]]} { rename ::screen_room ::jn_real_screen_room }
    proc ::screen_room {win} { return $::jn_room }
    group JNF {
        ## one field's check with BOTH kinds of fix in its list: the keyboard in the count's
        ## field, the size written into its field without the keyboard, the count's field left
        devlim::register ::s2154_mixed
        form_on R9
        clear_line
        set kb [jn_type m 5000]
        set e [ent value] ; $e delete 0 end ; $e insert 0 0.5u ; event generate $e <KeyRelease> -keysym 0 ; settle
        tab_out m
        set a [list $kb [[ent value] get] [[ent m] get] [llength [warnings]] [sline] [pcall xschem getprop instance R9 value] [pcall xschem getprop instance R9 m]]
        close_form
        jn_drop ::s2154_mixed
        check "JN3 the form's check of a field that is left, with a size and a count both off their limits: both fields are corrected, each is told once, the status line says the first one's short form as a thing of the form and counts the other (issue 2167), and nothing is on the sheet" \
            $a [list 1 1u 1000 2 {In the form: value set to 1u on R9: value=0.5u is below the minimum 1u (+1 more)} $v0 $m0]

        ## the pointer low in the room, so that the form is one the rule has to move up: where
        ## the pointer is, is read back, and a form of this height put by it would pass the room
        wm geometry . 900x600+200+40 ; settle
        raise . ; settle
        set ptr0 [winfo pointerxy .]
        event generate . <Motion> -warp 1 -x 300 -y 560
        jn_wait {abs([winfo pointery .] - ([winfo rooty .] + 560)) <= 2}
        set low [expr {abs([winfo pointery .] - ([winfo rooty .] + 560)) <= 2}]
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        set up [form_on RD2] ; jn_stable .dialog
        set past [expr {[winfo pointery .] - 100 + [winfo height .dialog] > [lindex $::jn_room 3]}]
        set m0 [wm minsize .dialog] ; set h0 [winfo height .dialog]
        clear_line
        set kb [jn_type ns 5000]
        tab_out ns
        jn_stable .dialog
        ## issue 2167: the form's own line, and the height the form gave it
        set jg 0 ; catch {set jg [lindex $::slickprop::limline 2]}
        set m1 [list [lindex $m0 0] [expr {[lindex $m0 1] + $jg}]]
        set a [list $up $low $past $kb [sline] [[ent ns] get] [expr {$jg > 0 && [winfo height .dialog] == $h0 + $jg}] [expr {[wm minsize .dialog] eq $m1}]]
        catch {slickprop::min_size} ; settle
        check "JN4 in a room of 1366x768, the pointer low in it (a form put by the pointer would pass the room), `5000` typed into ns and the field left: the sentence stands in the status line, and since issue 2167 in ONE line of the form too: the form is taller by that line and its smallest size is larger by it (read again when the line came, and a second reading gives the same); OK, Apply, Cancel, Prev and Next are whole in the form, and the form with its buttons is inside the room" \
            [list $a [expr {[wm minsize .dialog] eq $m1}] [jn_buttons]] [list [list 1 1 1 1 [SLF RD2 5000 1000] 1000 1 1] 1 {1 1 1 1 1 1 1 1}]
        set m0 $m1
        set ::jn_h0 [winfo height .dialog]
        wm geometry .dialog [winfo width .dialog]x150
        jn_wait {[winfo height .dialog] != $::jn_h0} ; jn_stable .dialog
        check "JN5 with that sentence up the form asked to be 150 pixels high stops at its smallest height (which counts the form's line since issue 2167): the five buttons whole, the field area still there, all inside the room" \
            [list [expr {[winfo height .dialog] == [lindex $m0 1] ? 1 : "[winfo height .dialog] high, smallest [lindex $m0 1]"}] \
                  [jn_buttons] [expr {[winfo viewable .dialog.fa.c] && [winfo height .dialog.fa.c] >= 20}]] \
            {1 {1 1 1 1 1 1 1 1} 1}
        close_form
        ## a Limit of issue 2155, at the join: the form opened on a device with fewer fixed rows,
        ## then Prev or Next onto the counted resistor. The form gains a line there and the
        ## smallest size is not read again: the rule that holds is the buttons'
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        jn_form_on R9 RD2 ; jn_stable .dialog
        set on0 [lindex [.dialog.hdr cget -text] 0] ; set fx0 [jn_fixed] ; set m0 [wm minsize .dialog]
        foreach dir {-1 1} {
            if {[lindex [.dialog.hdr cget -text] 0] eq {RD2}} break
            catch {slickprop::nav $dir} ; settle ; jn_stable .dialog
        }
        set on1 [lindex [.dialog.hdr cget -text] 0] ; set fx1 [jn_fixed]
        clear_line
        jn_type ns 5000
        tab_out ns
        set line [sline]
        set ::jn_h0 [winfo height .dialog]
        wm geometry .dialog [winfo width .dialog]x150
        jn_wait {[winfo height .dialog] != $::jn_h0} ; jn_stable .dialog
        set ih [winfo reqheight .dialog.fa.c] ; set keep [expr {$ih < [slickprop::min_fields] ? $ih : [slickprop::min_fields]}]
        puts "note: JN6 the form opened on $on0 with fixed rows of $fx0 and a smallest height of [lindex $m0 1]; on $on1 the fixed rows are $fx1; asked to be 150 high it stands at [winfo height .dialog] with a field area of [winfo height .dialog.fa.c]; a reading of the smallest height now would give [expr {[winfo reqheight .dialog] - $ih + $keep}]"
        check "JN6 the form opened on the plain resistor, then moved onto the counted one (the form gains a line; issue 2155 reads its smallest size when it is built), the sentence up, asked to be 150 pixels high: OK, Apply, Cancel, Prev and Next are whole in the form, the field area is still there, and all of it is inside the room" \
            [list $on0 $on1 [expr {$fx1 > $fx0}] $line [jn_buttons] [expr {[winfo viewable .dialog.fa.c] && [winfo height .dialog.fa.c] >= 20}]] \
            [list R9 RD2 1 [SLF RD2 5000 1000] {1 1 1 1 1 1 1 1} 1]
        close_form
        pcall xschem setprop instance RD2 ns 2
        pcall xschem unselect_all
        unset -nocomplain ::slickprop_geometry
        ## the pointer back where it was
        event generate . <Motion> -warp 1 -x [expr {[lindex $ptr0 0] - [winfo rootx .]}] -y [expr {[lindex $ptr0 1] - [winfo rooty .]}]
        settle
    }
    catch {jn_drop ::s2154_mixed}
    rename ::screen_room {}
    if {[llength [info commands ::jn_real_screen_room]]} { rename ::jn_real_screen_room ::screen_room }
} else {
    puts "skip: JN3 JN4 JN5 JN6 the property form is a Tk dialog: the display arm runs them"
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
