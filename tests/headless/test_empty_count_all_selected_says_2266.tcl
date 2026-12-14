# test_empty_count_all_selected_says_2266.tcl -- issue 2266 (doc/claude/issues/2266-*.md):
#
#   AN EMPTIED COUNT UNDER `All Selected` SAYS ONE SENTENCE. In Edit Properties with `Apply
#   to` on `All Selected`, the count field emptied and OK: the count is taken off every
#   selected device of the shown cell (a device that had 5000 or 7 then takes the symbol's
#   own), the form closes, and nothing was said. Now one sentence says it, with the number
#   of devices, in the Command window and in the status line of the schematic window.
#   WHAT IS WRITTEN IS AS IT WAS (the driver's ruling 4 of 12 December 2026: the sentence only).
#
#   Z*  both arms: the command the form's OK gives (`xschem apply_properties selected ...`):
#       what it writes is as it was, and it says nothing (the sentence is the form's)
#   F*  the form (a display): OK and Apply with the count emptied; the sentence's count; one
#       `u`; and the presses that say nothing (Only Current, one device, a number typed)
#   M*  the form: every field left empty, not the counts alone; several in one sentence; the
#       form's own line at Apply; and a press that also corrects a number (issue 2167's lines
#       first, this issue's sentence as a line of its own under them)
#   L*  the session log (with --logdir): the OK's line given again ends where the session ended
#
# NO ROW MAKES A NETLIST AND NO ROW SAVES A SHEET.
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
set scratch [test_scratch empty_count_2266]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]

# THE FIXTURE: a library of its own with one bench of six sky130 resistors, whose counts are
# 2, 3, 5000 (written before the ceiling was), 7, 1000 and none of its own (RF), and a plain one.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
puts $fp "DEFINE sky130_fd_pr $LIB"
puts $fp "DEFINE devices [file join $repo xschem_library devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=1\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1%s}"
file mkdir [file join $scratch alib bench schematic]
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
set x 0
foreach {n c} {RA { ns=2} RB { ns=3} RC { ns=5000} RD { ns=7} RE { ns=1000} RF {}} { puts $fp [format $RES $x $n $c] ; incr x 300 }
puts $fp "C {devices/res.sym} 0 400 0 0 {name=R9 value=1k}"
close $fp
set have_res [file exists [file join $LIB res_high_po_0p35 symbol res_high_po_0p35.sym]]

set ::told {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2266_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2266_real_echo]]} { catch {::s2266_real_echo $line $tag} }
    return
}
# the sentences of this issue among what the Command window was told
proc said {} { set n {} ; foreach t $::told { if {[string match {Edit properties: * left empty with *} $t]} { lappend n $t } } ; return $n }
proc ns {inst} { return [pcall xschem getprop instance $inst ns] }
proc counts {} { set r {} ; foreach i {RA RB RC RD RE RF} { lappend r [ns $i] } ; return $r }
# the two sentences, as the product says them
proc SW {n who {scope {All Selected}} {tok ns}} { return "Edit properties: $tok was left empty with `Apply to` on `$scope`, so $tok was taken off $n devices ($who). Undo (u) puts it back." }
proc SL {n {scope {All Selected}} {tok ns}} { return "$tok taken off $n devices: the field was empty and `Apply to` is on `$scope` (u undoes it)" }
## ruling R4: several fields left empty in one press, named in one sentence
proc SW2 {n who toks {scope {All Selected}}} { return "Edit properties: $toks were left empty with `Apply to` on `$scope`, so they were taken off $n devices ($who). Undo (u) puts them back." }
proc SL2 {n toks {scope {All Selected}}} { return "$toks taken off $n devices: the fields were empty and `Apply to` is on `$scope` (u undoes it)" }
proc mults {} { set r {} ; foreach i {RA RB RC RD RE RF} { lappend r [pcall xschem getprop instance $i mult] } ; return $r }
proc clear_line {} { set ::told {} ; catch {xschem statusmsg -hold {the line of the row}} }
proc sline {} {
    set t {}
    if {$::GUI} { update }
    catch {set t [xschem get statusmsg]}
    return [string trim $t]
}
proc idof {name} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i name] eq $name} { return [xschem instance_id $i] } }
    return -1
}
proc sel {args} { xschem unselect_all ; foreach i $args { xschem select instance $i } ; xschem get lastsel }
set START {2 3 5000 7 1000 {}}
set NONE  {{} {} {} {} {} {}}

if {!$have_res} {
    puts "skip: Z1 F1-F9 M1-M5 L1 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench
uplevel #0 [list source [file join $LIB sky130_limits.tcl]]
uplevel #0 [list source [file join $LIB sky130_res.tcl]]

group Z {
    # the command the form's OK gives: `Apply to` on All Selected, the form on RA, the count emptied
    sel RA RB RC RD RE RF
    set old [xschem getprop instance RA]
    set new [xschem subst_tok $old ns <NULL>]
    clear_line
    set did [pcall xschem apply_properties selected [idof RA] $new $old 1]
    set after [counts]
    set s [said]
    pcall xschem undo
    check "T2266-Z1 the command of the form's OK with the count taken out, over six selected resistors (counts 2, 3, 5000, 7, 1000 and none): as before, the count is taken off every one, the command says nothing, and one undo gives all back" \
        [list $did $after $s [counts]] [list 1 $NONE {} $START]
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
    # the hand types <v> into the field of <tok> ({}: the field is emptied), the keyboard stays there
    proc type_into {tok v} {
        set ::f_e [ent $tok]
        focus -force $::f_e
        f_wait {[focus] eq $::f_e}
        $::f_e delete 0 end ; if {$v ne {}} { $::f_e insert 0 $v }
        event generate $::f_e <KeyRelease> -keysym 0
        settle
        return [expr {[focus] eq $::f_e}]
    }
    proc shown {} { return [lindex [.dialog.hdr cget -text] 0] }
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
    # the five that have a count of their own, in the order the sentence names them
    set WHO5 {RA, RB, RC and 2 more}

    group F {
        unset -nocomplain ::slickprop_geometry
        set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
        set up [form_on RA RB RC RD RE RF] ; f_stable
        set on [shown]
        set ::slickprop_apply_scope selected
        if {$haslog} { catch {xschem log_action {# s2266 mark}} ; set n0 [file size $LOGF] }
        clear_line
        set kb [type_into ns {}]
        .dialog.fb.ok invoke
        settle
        set a [list $up $on $kb [counts] [winfo exists .dialog] [said] [sline]]
        set added {}
        if {$haslog} { set fd [open $LOGF r] ; seek $fd $n0 ; set added [logged_commands [read $fd]] ; close $fd }
        close_form
        # one key further on: `u` on the sheet, then the redo, then `u` again
        xschem callback .drw 2 300 300 117 0 0 0 ; settle
        set b [counts]
        pcall xschem redo ; settle
        set c [counts]
        pcall xschem undo
        check "T2266-F1 key q on six selected resistors (counts 2, 3, 5000, 7, 1000 and none), `Apply to` on All Selected, the ns field emptied and OK with the keyboard still in the field: as before the count is taken off every one and the form closes; now the Command window has the sentence once, with the five devices that lost a count of their own, and the status line its short form; one `u` gives all back, the redo takes them off again" \
            [list $a $b $c [counts]] \
            [list [list 1 RA 1 $NONE 0 [list [SW 5 $WHO5]] [SL 5]] $START $NONE $START]

        form_on RA RB RC RD RE RF ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns {}
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        check "T2266-F2 the same with Apply: the count is taken off every one, the form stays, the same sentence once in the Command window and its short form in the status line; one `u` gives all back" \
            [list $a [counts]] [list [list $NONE 1 [list [SW 5 $WHO5]] [SL 5]] $START]

        form_on RA RB RC RD RE RF ; f_stable
        set ::slickprop_apply_scope current
        clear_line
        type_into ns {}
        .dialog.fb.ok invoke
        settle
        set a [list [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        check "T2266-F3 `Apply to` on Only Current, the count emptied and OK: as before, the shown device alone loses its count and nothing is said" \
            [list $a [counts]] [list [list {{} 3 5000 7 1000 {}} 0 {} {the line of the row}] $START]

        form_on RA ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns {}
        .dialog.fb.ok invoke
        settle
        set a [list [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        check "T2266-F4 `All Selected` with the shown device alone selected: it loses its count as before and nothing is said (no other device was written)" \
            [list $a [counts]] [list [list {{} 3 5000 7 1000 {}} 0 {} {the line of the row}] $START]

        form_on RA RF ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns {}
        .dialog.fb.ok invoke
        settle
        set a [list [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        check "T2266-F5 `All Selected` over the shown device and one that has no count of its own: the shown one loses its count, the other had none to lose, and nothing is said" \
            [list $a [counts]] [list [list {{} 3 5000 7 1000 {}} 0 {} {the line of the row}] $START]

        form_on RA RB RC RD RE RF ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns 4
        .dialog.fb.ok invoke
        settle
        set a [list [counts] [winfo exists .dialog] [said]]
        close_form
        pcall xschem undo
        check "T2266-F6 a NUMBER typed as the count under `All Selected` goes to every device as before, and this sentence is not said" \
            [list $a [counts]] [list [list {4 4 4 4 4 4} 0 {}] $START]

        form_on RB RD ; f_stable
        set on [shown]
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns {}
        .dialog.fb.ok invoke
        settle
        set a [list $on [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        check "T2266-F7 two devices selected, both with a count of their own: the sentence names the two" \
            [list $a [counts]] [list [list RB {2 {} 5000 {} 1000 {}} 0 [list [SW 2 {RB, RD}]] [SL 2]] $START]

        form_on RB ; f_stable
        set ::slickprop_apply_scope all
        clear_line
        type_into ns {}
        .dialog.fb.ok invoke
        settle
        set a [list [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        check "T2266-F8 one device selected and `Apply to` on `All (same symbol)`, the count emptied and OK: as before the count is taken off every resistor of that symbol on the sheet; the sentence says so with that setting's name" \
            [list $a [counts]] [list [list $NONE 0 [list [SW 5 $::WHO5 {All (same symbol)}]] [SL 5 {All (same symbol)}]] $START]

        form_on RA RB R9 ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns {}
        .dialog.fb.ok invoke
        settle ; f_stable
        set fl {} ; catch {if {[winfo exists .dialog.flim] && [winfo ismapped .dialog.flim]} { set fl [.dialog.flim cget -text] }}
        set other [llength [lsearch -all -glob $::told {Edit properties: 1 of the 3 selected devices was not written*}]]
        set a9 [list [lrange [counts] 0 1] [winfo exists .dialog] [said] [sline] [string match {1 of the 3 selected devices was not written*} $fl] $other]
        close_form
        pcall xschem undo
        check "T2266-F9 two resistors and a device of another cell selected, `All Selected`, the count emptied and OK: the two lose their counts, the form stays up with issue 2226's sentence in its own line (one device of another cell was not written), both sentences are in the Command window, each once, and this issue's is the one in the status line" \
            [list $a9 [counts]] [list [list {{} {}} 1 [list [SW 2 {RA, RB}]] [SL 2] 1 1] $START]
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        xschem unselect_all

        ## ── M: EVERY FIELD LEFT EMPTY, NOT THE COUNTS ALONE (ruling R4) ──────────────────────
        proc formline {} {
            set w .dialog.flim
            if {![winfo exists $w]} { return {} }
            catch {update idletasks}
            if {![winfo viewable $w]} { return NOT-DRAWN }
            set x [winfo rootx $w] ; set y [winfo rooty $w]
            if {$x < 0 || $y < 0 || $y + [winfo height $w] > [winfo screenheight $w] || $x >= [winfo screenwidth $w]} { return OFF-SCREEN }
            if {$y + [winfo height $w] > [winfo rooty .dialog] + [winfo height .dialog]} { return CUT-OFF }
            return [$w cget -text]
        }
        set m0 [mults]
        form_on RA RB RC ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into mult {}
        .dialog.fb.ok invoke
        settle
        set a [list [mults] [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        xschem callback .drw 2 300 300 117 0 0 0 ; settle
        check "T2266-M1 (ruling R4) three resistors selected, `Apply to` on All Selected, the mult field\
 emptied and OK: as before mult is taken off the three (the counts stay) and the form closes;\
 now the sentence names mult and the three devices, in the Command window and in the status\
 line; one `u` gives all back ({mult of the six; ns of the six; a form is up; the Command\
 window; the status line}; mult after `u`)" \
            [list $a [mults]] [list [list {{} {} {} 1 1 1} $START 0 [list [SW 3 {RA, RB, RC} {All Selected} mult]] [SL 3 {All Selected} mult]] $m0]

        form_on RA RB RC ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into mult {}
        type_into ns {}
        .dialog.fb.ok invoke
        settle
        set a [list [mults] [counts] [winfo exists .dialog] [said] [sline]]
        close_form
        pcall xschem undo
        check "T2266-M2 (ruling R4) the same with mult AND ns emptied in one press: both go off the\
 three, and ONE sentence names both fields" \
            [list $a [mults] [counts]] [list [list {{} {} {} 1 1 1} {{} {} {} 7 1000 {}} 0 [list [SW2 3 {RA, RB, RC} {mult and ns}]] [SL2 3 {mult and ns}]] $m0 $START]

        form_on RA RB RC ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into mult {}
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [mults] [winfo exists .dialog] [said] [formline]]
        close_form
        pcall xschem undo
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        check "T2266-M3 (ruling R1) the same with Apply: the form stays, and the short sentence stands\
 in the form's own line, drawn, inside the form and on the screen ({mult of the six; a form\
 is up; the Command window; the form's own line}; mult after the undo)" \
            [list $a [mults]] [list [list {{} {} {} 1 1 1} 1 [list [SW 3 {RA, RB, RC} {All Selected} mult]] [SL 3 {All Selected} mult]] $m0]

        ## ── ruling L2 of the last pass: THE PRESS ALSO CORRECTS A NUMBER (issue 2167's lines) ──
        ## mult and ns emptied and L typed below its minimum on three resistors: three
        ## corrections (the form's line holds two and the closing one), and this issue's sentence
        ## as a line of its own under them. L is typed last: the press corrects it, not the
        ## leaving of its field.
        proc btns_in_view {} {
            foreach b {.dialog.fb.ok .dialog.fb.apply .dialog.fb.cancel} {
                if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
                set y1 [expr {[winfo rooty $b] + [winfo height $b]}]
                if {[winfo rooty $b] < 0 || $y1 > [winfo screenheight $b] || $y1 > [winfo rooty .dialog] + [winfo height .dialog]} { return 0 }
            }
            return 1
        }
        proc Ls {} { set r {} ; foreach i {RA RB RC} { lappend r [pcall xschem getprop instance $i L] } ; return $r }
        proc m_press {btn} {
            form_on RA RB RC ; f_stable
            set ::slickprop_apply_scope selected
            clear_line
            type_into mult {}
            type_into ns {}
            type_into L 0.1
            .dialog.fb.$btn invoke
            settle ; f_stable
            set fl [split [formline] \n]
            set a [list [Ls] [winfo exists .dialog] [said] [llength $fl] [string match {L set to 0.5 on RA: *} [lindex $fl 0]] [lindex $fl end-1] [lindex $fl end] [btns_in_view]]
            close_form
            for {set k 0} {$k < 4 && ([counts] ne $::START || [Ls] ne {1 1 1})} {incr k} { pcall xschem undo }
            return $a
        }
        set want [list {0.5 0.5 0.5} 1 [list [SW2 3 {RA, RB, RC} {mult and ns}]] 4 1 {and 1 more: see the Command window} [SL2 3 {mult and ns}] 1]
        set a [m_press apply]
        check "T2266-M4 (ruling L2) three resistors, `All Selected`, mult and ns emptied AND L typed below\
 its minimum, Apply: the limits correct L on the three and the form's own line holds their\
 lines as before (two and the closing one); this issue's sentence stands under them as a line\
 of its own, and the form's buttons are in view ({L of the three; a form is up; the Command\
 window's sentence of this issue; lines in the form's line; the first is the correction of the\
 shown device; the last but one; the last; OK, Apply and Cancel are in view}; the sheet after\
 the undo)" \
            [list $a [counts] [Ls]] [list $want $START {1 1 1}]
        set a [m_press ok]
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        check "T2266-M5 (ruling L2) the same at OK, which issue 2167 keeps up for the corrections: the\
 same lines in the form's own line" \
            [list $a [counts] [Ls]] [list $want $START {1 1 1}]
        xschem unselect_all

        if {!$haslog} {
            puts "skip: T2266-L1 the session log is off on this arm (run with --logdir)"
        } else {
            set lines {} ; foreach l $added { if {[string match {xschem apply_properties *} $l]} { lappend lines $l } }
            sel RA RB RC RD RE RF
            set did {} ; if {[llength $lines] == 1} { set did [pcall uplevel #0 [lindex $lines 0]] }
            set again [counts]
            pcall xschem undo
            xschem unselect_all
            check "T2266-L1 the OK of F1 wrote ONE line into the session log; that line given again with the six selected ends where the session ended: no device has a count of its own" \
                [list [llength $lines] $did $again [counts]] [list 1 1 $NONE $START]
        }
    }
} else {
    puts "skip: T2266-F1 T2266-F2 T2266-F3 T2266-F4 T2266-F5 T2266-F6 T2266-F7 T2266-F8 T2266-F9 T2266-M1 T2266-M2 T2266-M3 T2266-M4 T2266-M5 T2266-L1 the property form needs a display"
}
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
