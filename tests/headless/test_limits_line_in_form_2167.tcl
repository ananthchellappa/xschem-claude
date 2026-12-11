# test_limits_line_in_form_2167.tcl -- issue 2167 (doc/claude/issues/2167-*.md):
#
#   THE LIMITS' SENTENCE STANDS WHERE THE DESIGNER LOOKS. A value the device limits correct
#   was said in the Command window, and for a count in the schematic window's status line
#   too (issue 2154). The form opened by `q` can lie over that line, and with a schematic
#   window taller than the screen the line is under the screen's edge. Now EVERY correction
#   of the limits has the status line's short form (a size set back as a count), and ONE
#   line in the property form, under its fields, says the same sentence.
#
#   Z*  both arms: every correction carries a short form in the count's shape; the typed
#       command and the whole-string form with a size and with a finger count: the status
#       line; without a display the terminal (stderr), as built; no form up: nothing done
#   F*  the property form (a display): the line when a field is left (a count, a size),
#       where it stands, how long it stands, Apply and OK with the keyboard still in the
#       field, the place kept for the next form, Prev / Next, a read-only sheet, another tab
#       in front, a scope of several
#   G*  issue 2155's rule with the line in the form, in a room of 1366x768: the form grows by
#       the line and is kept inside the screen, its smallest size is read again, dragged
#       short before and after, a form that cannot grow (the field area gives way and the
#       field stays in view), the line taken down, a narrow form
#   L*  the session log (with --logdir): the line writes nothing into it
#
# NO ROW MAKES A NETLIST AND NO ROW SAVES A SHEET. Seen red on the code before the change:
# doc/claude/left_1915_batch/receipts/R12-B-fix.md, part 2.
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
set scratch [test_scratch limits_line_2167]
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
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2167_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2167_real_echo]]} { catch {::s2167_real_echo $line $tag} }
    return
}
proc warnings {} { set n {} ; foreach t $::told { if {[string match {warning: *} $t]} { lappend n $t } } ; return $n }
proc ns {inst} { return [pcall xschem getprop instance $inst ns] }
proc len {inst} { return [pcall xschem getprop instance $inst L] }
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
proc corrected_line {} { return [regexp { set to } [sline]] }
# the sentences: a count's (issue 2154) and a size's, as the Command window has them (W*),
# as the status line has them (S*), and with the form's first words (.. F)
proc W {inst val set} { return "warning: $inst (res_high_po_0p35): ns=$val must be a whole number from 1 to 1000; ns set to $set" }
proc SL {inst val set} { return "ns set to $set on $inst: ns=$val must be a whole number from 1 to 1000" }
proc SLF {inst val set} { return "In the form: [SL $inst $val $set]" }
proc WL {inst val} { return "warning: $inst (res_high_po_0p35): L=$val is below the minimum 0.5; L set to 0.5" }
proc SLL {inst val} { return "L set to 0.5 on $inst: L=$val is below the minimum 0.5" }
proc SLLF {inst val} { return "In the form: [SLL $inst $val]" }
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
proc onerr {args} { return [expr {$::GUI ? {} : $args}] }
proc allprops {inst args} {
    set p [xschem getprop instance $inst]
    foreach {tok val} $args { set p [xschem subst_tok $p $tok $val] }
    return [typed xschem setprop instance $inst allprops $p]
}
## a size and a finger count on the plain resistor (cell `res`: R9), the size's rule first
## and then the other way round; a width with fingers on a made-up string
proc ::s2167_rules {cell model} {
    if {$cell ne {res}} { return {} }
    return [dict create unit u rules [list [list value 1 {} {} {}] [list m 1 {} {} whole]]]
}
proc ::s2167_rules2 {cell model} {
    if {$cell ne {res}} { return {} }
    return [dict create unit u rules [list [list m 1 {} {} whole] [list value 1 {} {} {}]]]
}
proc ::s2167_fingers {cell model} {
    if {$cell ne {s2167fet}} { return {} }
    return [dict create unit u rules [list [list w 1 10 nf total]]]
}
proc lim_drop {p} { set ::devlim::providers [lsearch -all -inline -not -exact $::devlim::providers $p] }
set VS {value set to 1u on R9: value=0.5u is below the minimum 1u}
set MS {m set to 3 on R9: m=2.5 must be a whole number >= 1}

if {!$have_res} {
    puts "skip: Z1-Z7 F1-F17 G1-G7 K1-K5 L1 L2 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench
## the limits as the user's start has them: the table of sizes first, then the resistor's count
uplevel #0 [list source [file join $LIB sky130_limits.tcl]]
uplevel #0 [list source [file join $LIB sky130_res.tcl]]

# ---- Z: every correction has a short form, and the status line says it (both arms) -------------
group Z {
    devlim::register ::s2167_rules
    devlim::register ::s2167_fingers
    set a [lindex [devlim::corrections R9 res {} {value=1k} {value=0.5u} {value=0.5u}] 1]
    set b [lindex [devlim::corrections R9 res {} {m=1} {m=2.5} {m=2.5}] 1]
    set c [lindex [devlim::corrections RD2 res_high_po_0p35 res_high_po_0p35 {ns=2} {ns=abc} {ns=abc}] 1]
    set d [lindex [devlim::corrections M1 s2167fet {} {w=5u nf=1} {w=5u nf=20} {w=5u nf=20}] 1]
    set shape {} ; foreach f [concat $a $b $c $d] { lappend shape [llength $f] }
    check "Z1 every correction the limits make carries the status line's short form, what the value now is first: a size below its minimum, a finger count that is not whole and a count each have one in the same shape; a rule that sets two values says both in ONE short form, and the second value's own sentence and short form are empty" \
        [list $shape [lindex $a 0 3] [lindex $b 0 3] [lindex $c 0 3] \
              [lindex $d 0 0] [lindex $d 0 3] [lrange [lindex $d 1] 0 0] [lrange [lindex $d 1] 2 3]] \
        [list {4 4 4 4 4} $VS $MS [SL RD2 abc 2] nf {nf set to 10, w set to 10u on M1: nf=20 is more fingers than fit: at least 1u each and at most 10u in all allows 10} w {{} {}}]
    lim_drop ::s2167_fingers

    pcall xschem setprop instance RD2 L 1
    clear_line
    set r [typed xschem setprop instance RD2 L 0.1]
    set a [list $r [len RD2] [warnings] [sline]]
    pcall xschem undo
    check "Z2 the typed command with a SIZE the limits set back (a sky130 resistor's L below its minimum): stored at the minimum and answered as before, the Command window has the warning once, and the status line of the schematic window says the short form, as it does for a count; one `u` gives the length back" \
        [list $a [len RD2]] [list [list [done RD2] 0.5 [list [WL RD2 0.1]] [SLL RD2 0.1]] 1]

    clear_line
    set r [typed xschem setprop instance R9 m 2.5]
    set a [list $r [pcall xschem getprop instance R9 m] [llength [warnings]] [sline]]
    pcall xschem undo
    check "Z3 a finger count that is not whole: corrected, the warning once, and the status line says the short form" \
        $a [list [done R9] 3 1 $MS]

    set v0 [pcall xschem getprop instance R9 value]
    clear_line
    set r [allprops R9 value 0.5u m 2.5]
    set a [list $r [llength [warnings]] [sline]]
    pcall xschem undo
    lim_drop ::s2167_rules
    devlim::register ::s2167_rules2
    clear_line
    set r [allprops R9 value 0.5u m 2.5]
    set b [list $r [llength [warnings]] [sline]]
    pcall xschem undo
    lim_drop ::s2167_rules2
    check "Z4 one edit the limits correct twice (a size and a finger count, through the whole-string form): the Command window has both, and the status line holds the FIRST one, whichever kind it is, and counts the other (the rulings on part 2: several corrections at one press are all said; it held the one said last); one `u` gives the values back" \
        [list $a $b [pcall xschem getprop instance R9 value]] [list [list [done R9] 2 "$VS (+1 more)"] [list [done R9] 2 "$MS (+1 more)"] $v0]

    pcall xschem setprop instance RD2 L 1
    clear_line
    set r [captured xschem setprop instance RD2 L 0.1]
    set a [list [lindex $r 0] [lindex $r 2] [lindex $r 3] [llength [warnings]] [sline]]
    pcall xschem undo
    check "Z5 without a display the terminal is told, as built: the size's sentence stands once on stderr, nothing on stdout, and the editor's own record of the status line holds the short form; with a display nothing is written on stderr (the Command window and the status line have it)" \
        $a [list 0 {} [onerr [WL RD2 0.1]] 1 [SLL RD2 0.1]]

    set P [list [list RB 0 s-b {}] [list RA 0 s-a-followed {w 2}] [list RA 1 s-a-typed {nf 3}] [list RC 1 s-c {}]]
    clear_line
    check "Z7 ONE rule for several corrections at one press: one reads word for word; two stand both in the form's line and the status line counts the second; of four the line holds two and `and 2 more: see the Command window`, the status line ` (+3 more)`; the device the form shows comes first, and of its corrections the token that was typed before the one that followed from it" \
        [list [pcall devlim::press_texts {one}] [pcall devlim::press_texts {one two}] [pcall devlim::press_texts {one two three four}] \
              [pcall devlim::press_say $P RA] [sline] [pcall devlim::typed {nf=1 w=2} {nf=2.5 w=2} nf] [pcall devlim::typed {nf=1 w=2} {nf=2.5 w=2} w]] \
        [list {one one} [list {one (+1 more)} "one\ntwo"] [list {one (+3 more)} "one\ntwo\nand 2 more: see the Command window"] \
              [list "s-a-typed\ns-a-followed\nand 2 more: see the Command window" {nf 3}] {s-a-typed (+3 more)} 1 0]
    clear_line

    set e [expr {$GUI ? [winfo exists .dialog] : 0}]
    check "Z6 with no property form up the form's line is nobody's: asked to put a sentence up, or to take one down, it does nothing, raises nothing and makes no window; a geometry is kept as it is" \
        [list [catch {slickprop::limits_line {a sentence}} r1] $r1 [catch {slickprop::limits_line {}} r2] $r2 \
              [catch {slickprop::limits_line_check} r3] $r3 [pcall slickprop::limits_line_less 539x530+10+20] $e \
              [expr {$GUI ? [winfo exists .dialog] : 0}]] \
        [list 0 {} 0 {} 0 {} 539x530+10+20 0 0]
}

# ---- F: the property form -------------------------------------------------------------------------
if {$GUI} {
    proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks; update } }
    proc close_form {} { catch {while {[winfo exists .dialog]} { catch {slickprop::cancel}; catch {destroy .dialog}; update }} }
    proc form_on {args} {
        close_form
        xschem unselect_all
        foreach i $args { xschem select instance $i }
        xschem edit_prop
        settle
        return [winfo exists .dialog]
    }
    proc ent {tok} { return $::slickprop::cur(entry,$tok) }
    ## a bounded wait for `cond` (an expression); then until the form has kept one geometry for 300 ms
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
    ## type into a field with the keyboard there: the focus is read back, with a bound, before
    ## the text (the window manager gives it; doc/claude/TEST_LESSONS.md section 3)
    proc type_into {tok v} {
        set ::f_e [ent $tok]
        focus -force $::f_e
        f_wait {[focus] eq $::f_e}
        $::f_e delete 0 end ; $::f_e insert 0 $v
        event generate $::f_e <KeyRelease> -keysym 0
        settle
        return [expr {[focus] eq $::f_e}]
    }
    ## leave the field that has the keyboard as Tab does (the `all` binding for Tab runs exactly this)
    proc tab_out {{tok {}}} {
        set from [expr {$tok ne {} ? [ent $tok] : [focus]}]
        tk::TabToWindow [tk_focusNext $from] ; settle ; f_stable
    }
    ## the form's line: its text while it is on the screen, {} when there is none
    proc fline {} {
        if {![winfo exists .dialog.flim] || ![winfo ismapped .dialog.flim]} { return {} }
        return [.dialog.flim cget -text]
    }
    ## 1 when the line is drawn whole (all it asks for, the sentence wrapped to the width it
    ## has), inside the form, under the field area and above the row of Prev and Next
    proc line_whole {} {
        set w .dialog.flim
        if {![winfo exists $w] || ![winfo viewable $w]} { return 0 }
        set y [winfo rooty $w] ; set x [winfo rootx $w]
        set r {}
        if {[winfo width $w] < [winfo reqwidth $w]} { lappend r "[winfo width $w] wide, asks [winfo reqwidth $w]" }
        if {[winfo height $w] < [winfo reqheight $w]} { lappend r "[winfo height $w] high, asks [winfo reqheight $w]" }
        if {$x < [winfo rootx .dialog] || $x + [winfo width $w] > [winfo rootx .dialog] + [winfo width .dialog]} { lappend r {past the form's side} }
        if {$y < [winfo rooty .dialog.fa] + [winfo height .dialog.fa]} { lappend r {over the field area} }
        if {$y + [winfo height $w] > [winfo rooty .dialog.fnav]} { lappend r {over Prev and Next} }
        return [expr {[llength $r] ? $r : 1}]
    }
    proc gave {} { set g 0 ; catch {set g [lindex $::slickprop::limline 2]} ; return $g }
    proc in_room {w} {
        lassign $::f_room x0 y0 x1 y1
        set x [winfo rootx $w] ; set y [winfo rooty $w]
        expr {$x >= $x0 && $y >= $y0 && $x + [winfo width $w] <= $x1 && $y + [winfo height $w] <= $y1}
    }
    ## 1 when the widget is drawn whole inside the form: at the size it asks for, in the form's own area
    proc whole {b} {
        if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
        set x [winfo rootx $b] ; set y [winfo rooty $b] ; set tx [winfo rootx .dialog] ; set ty [winfo rooty .dialog]
        expr {[winfo width $b] >= [winfo reqwidth $b] && [winfo height $b] >= [winfo reqheight $b]
              && $x >= $tx && $y >= $ty && $x + [winfo width $b] <= $tx + [winfo width .dialog]
              && $y + [winfo height $b] <= $ty + [winfo height .dialog]}
    }
    ## the five buttons whole in the form; OK, Cancel and the form inside the room
    proc buttons {} {
        set r {}
        foreach b {.dialog.fb.ok .dialog.fb.apply .dialog.fb.cancel .dialog.fnav.prev .dialog.fnav.next} { lappend r [whole $b] }
        foreach b {.dialog.fb.ok .dialog.fb.cancel .dialog} { lappend r [in_room $b] }
        return $r
    }
    set ALL8 {1 1 1 1 1 1 1 1}
    ## is the field's entry inside the part of the field area that is on the screen?
    proc field_in_view {tok} {
        set e [ent $tok] ; set c .dialog.fa.c
        expr {[winfo viewable $e] && [winfo rooty $e] >= [winfo rooty $c]
              && [winfo rooty $e] + [winfo height $e] <= [winfo rooty $c] + [winfo height $c]}
    }
    ## the room issue 2155's rule keeps a form in: a screen of 1366x768, whatever this display is
    set ::f_room {0 0 1366 768}
    if {[llength [info commands ::screen_room]]} { rename ::screen_room ::s2167_real_screen_room }
    proc ::screen_room {win} { return $::f_room }

    group F {
        pcall xschem setprop instance RD2 ns 2
        pcall xschem setprop instance RD2 L 1
        unset -nocomplain ::slickprop_geometry
        set up [form_on RD2] ; f_stable
        set h0 [winfo height .dialog]
        clear_line
        set kb [type_into ns 5000]
        tab_out ns
        ## (the widget after ns in the form's order: a field, a tick or a button)
        set kbnext [expr {[focus] ne {} && [focus] ne [ent ns] && [winfo toplevel [focus]] eq {.dialog}}]
        check "F1 key q on the resistor, `5000` typed into ns and the field left with Tab: the field shows 1000, the Command window has the warning once, the status line says the short form as a thing of the form, and the SAME sentence stands in the form: one line, whole, under the fields and above Prev and Next; the form is taller by that line, the keyboard is still in the form (in what comes after ns), and nothing is on the sheet" \
            [list $up $kb [[ent ns] get] [warnings] [sline] [fline] [line_whole] [expr {[gave] > 0 && [winfo height .dialog] == $h0 + [gave]}] $kbnext [ns RD2]] \
            [list 1 1 1000 [list [W RD2 5000 1000]] [SLF RD2 5000 1000] [SLF RD2 5000 1000] 1 1 1 2]

        clear_line
        set kb [type_into L 0.1]
        tab_out L
        check "F2 a SIZE: `0.1` typed into L and the field left: the field shows the minimum, the warning once, and the status line and the form's line both say the size's sentence in the count's shape (the line now holds the one said last); nothing is on the sheet" \
            [list $kb [[ent L] get] [warnings] [sline] [fline] [line_whole] [len RD2]] \
            [list 1 0.5 [list [WL RD2 0.1]] [SLLF RD2 0.1] [SLLF RD2 0.1] 1 1]

        clear_line
        tab_out ; tab_out
        set a [list [fline] [warnings]]
        type_into L 0.7
        tab_out L
        check "F3 the line stands while other fields are left (the field it is about still holds the value it names), and it goes, with the height it took, when that field is left with another value that is taken; nothing more is told" \
            [list $a [fline] [winfo exists .dialog.flim] [winfo height .dialog] [warnings] [[ent L] get]] \
            [list [list [SLLF RD2 0.1] {}] {} 0 $h0 {} 0.7]
        close_form

        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        clear_line
        type_into ns 5000
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [ns RD2] [winfo exists .dialog] [warnings] [sline] [fline] [line_whole] [[ent ns] get]]
        ## the rulings on part 2 turned the end of this row (it read: a second Apply takes the line
        ## down): a press that wrote nothing and corrected nothing leaves the line; four of them
        set g1 [wm geometry .dialog]
        foreach i {1 2 3 4} { .dialog.fb.apply invoke ; settle }
        f_stable
        set b [list [fline] [line_whole] [warnings] [expr {[wm geometry .dialog] eq $g1}] [ns RD2]]
        type_into ns 7
        .dialog.fb.apply invoke
        settle ; f_stable
        check "F4 `5000` typed and Apply pressed with the keyboard still in the field: the count is stored as 1000, the form stays, the warning is told once, and the form's line says what the status line says (the sheet's count is set, so no `In the form:`); four more presses of Apply with nothing typed write nothing and leave the line where it is (a double click must not take the sentence away), the form not moved, nothing told again; an Apply that writes another count takes it down" \
            [list $a $b [fline] [winfo exists .dialog] [ns RD2]] \
            [list [list 1000 1 [list [W RD2 5000 1000]] [SL RD2 5000 1000] [SL RD2 5000 1000] 1 1000] [list [SL RD2 5000 1000] 1 [list [W RD2 5000 1000]] 1 1000] {} 1 7]
        close_form

        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        clear_line
        type_into ns 5000
        tab_out ns
        set a [fline]
        .dialog.fb.apply invoke
        settle ; f_stable
        check "F5 the line of a field that was left, then Apply: the corrected count is on the sheet, nothing more is told, and the line (`In the form: ...`) is gone with the fields it was about" \
            [list $a [ns RD2] [fline] [warnings] [winfo exists .dialog]] [list [SLF RD2 5000 1000] 1000 {} [list [W RD2 5000 1000]] 1]
        close_form

        ## the rulings on part 2 (`stay`) turned row F6: it read "the form closes ... (the form is
        ## gone: Limits)". An OK at which the limits corrected a number keeps the form up
        ## (reads that answer `no form` where OK closed it: the row is then red by its own check)
        proc fld {tok} { return [expr {[winfo exists .dialog] ? [[ent $tok] get] : {no form}}] }
        proc btn5 {} { return [expr {[winfo exists .dialog] ? [lrange [buttons] 0 4] : {no form}}] }
        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        clear_line
        type_into ns 5000
        .dialog.fb.ok invoke
        settle ; f_stable
        set a [list [ns RD2] [winfo exists .dialog] [warnings] [sline] [fline] [line_whole] [fld ns] [btn5]]
        catch {.dialog.fb.ok invoke}
        settle
        set b [list [winfo exists .dialog] [warnings] [ns RD2]]
        form_on RD2 ; f_stable
        check "F6 `5000` typed and OK pressed with the keyboard still in the field: the corrected count is on the sheet and the form STAYS UP: its field shows 1000, its line says the sentence (the sheet's count is set: no `In the form:`), whole, the five buttons whole, the warning once; a second OK, with nothing more to correct, closes the form and tells nothing more; the next form comes up with no line" \
            [list $a $b [fline] [winfo exists .dialog.flim]] \
            [list [list 1000 1 [list [W RD2 5000 1000]] [SL RD2 5000 1000] [SL RD2 5000 1000] 1 1000 {1 1 1 1 1}] [list 0 [list [W RD2 5000 1000]] 1000] {} 0]
        close_form

        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        clear_line
        type_into ns 5000
        event generate [ent ns] <Key-Return>
        settle ; f_stable
        set a [list [ns RD2] [winfo exists .dialog] [warnings] [fline] [fld ns]]
        ## Return again, where the keyboard now is in the form
        set fw [focus] ; if {$fw eq {} || [catch {winfo toplevel $fw} tl] || $tl ne {.dialog}} { set fw .dialog }
        puts "note: F12 after the first Return the keyboard is in [expr {$fw eq {.dialog} ? {the form itself} : [winfo class $fw]}]"
        catch {event generate $fw <Key-Return>}
        settle
        check "F12 the same with the key Return in the field (the form's hint: `Enter: OK`): the corrected count is on the sheet, the form stays up with 1000 in the field and the sentence in its line; Return again closes it, and nothing more is told" \
            [list $a [winfo exists .dialog] [ns RD2] [warnings]] [list [list 1000 1 [list [W RD2 5000 1000]] [SL RD2 5000 1000] 1000] 0 1000 [list [W RD2 5000 1000]]]
        close_form

        pcall xschem setprop instance RD2 ns 2 ; pcall xschem setprop instance RD2 L 1
        form_on RD2 ; f_stable
        clear_line
        type_into L 0.1
        .dialog.fb.ok invoke
        settle ; f_stable
        set a [list [len RD2] [winfo exists .dialog] [warnings] [sline] [fline] [line_whole] [fld L]]
        catch {.dialog.fb.ok invoke}
        settle
        check "F13 a SIZE at OK: `0.1` typed into L and OK: the minimum is on the sheet, the form stays up with it in the field and the size's sentence in its line and in the status line; a second OK closes it" \
            [list $a [winfo exists .dialog] [len RD2]] [list [list 0.5 1 [list [WL RD2 0.1]] [SLL RD2 0.1] [SLL RD2 0.1] 1 0.5] 0 0.5]
        close_form
        pcall xschem setprop instance RD2 L 1

        pcall xschem setprop instance RS1 ns 2 ; pcall xschem setprop instance RD2 ns 2
        set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
        form_on RS1 RD2 ; f_stable
        set on0 [lindex [.dialog.hdr cget -text] 0] ; set on1 [expr {$on0 eq {RS1} ? {RD2} : {RS1}}]
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns 5000
        .dialog.fb.ok invoke
        settle ; f_stable
        set a [list [ns RS1] [ns RD2] [winfo exists .dialog] [llength [warnings]] [sline] [fline] [line_whole] [btn5]]
        catch {.dialog.fb.ok invoke}
        settle
        set b [list [winfo exists .dialog] [llength [warnings]]]
        close_form
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        pcall xschem undo
        check "F14 OK under `Apply to` = All Selected, two resistors, `5000`: both counts are on the sheet, the form stays up, and its line names the device it SHOWS first and the other one after it, both sentences whole; the status line holds the first and ` (+1 more)`; a second OK closes the form; one `u` gives both counts back" \
            [list $a $b [ns RS1] [ns RD2]] \
            [list [list 1000 1000 1 2 "[SL $on0 5000 1000] (+1 more)" "[SL $on0 5000 1000]\n[SL $on1 5000 1000]" 1 {1 1 1 1 1}] {0 2} 2 2]
        pcall xschem unselect_all

        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        clear_line
        type_into ns 5000
        tab_out ns
        set a [fline]
        .dialog.fb.ok invoke
        settle
        check "F15 an OK after Tab had already corrected the field (nothing is corrected AT the OK): the form closes at once, the corrected count is on the sheet, and nothing more is told" \
            [list $a [winfo exists .dialog] [ns RD2] [warnings]] [list [SLF RD2 5000 1000] 0 1000 [list [W RD2 5000 1000]]]
        close_form
        pcall xschem setprop instance RD2 ns 2

        ## two corrections at ONE leave: the keyboard in the finger count's field, a size written
        ## into its own field without the keyboard, the finger count's field left: the check of that leave corrects both (the size's rule first: ::s2167_rules)
        devlim::register ::s2167_rules
        form_on R9 ; f_stable
        clear_line
        type_into m 2.5
        set e [ent value] ; $e delete 0 end ; $e insert 0 0.5u ; event generate $e <KeyRelease> -keysym 0 ; settle
        tab_out m
        set a [list [fld value] [fld m] [llength [warnings]] [sline] [fline] [line_whole] [btn5]]
        close_form
        lim_drop ::s2167_rules
        check "F16 two corrections at ONE leave of a field: both fields are corrected, each is told once in the Command window, the form's line holds BOTH sentences, whole, each a thing of the form, and the status line the first and ` (+1 more)`; the five buttons whole" \
            $a [list 1u 3 2 "In the form: $VS (+1 more)" "In the form: $VS\nIn the form: $MS" 1 {1 1 1 1 1}]

        ## the last pass (the closing reader's rows E0 to E6): the form on a device, then NOTHING
        ## selected (as after a click on the empty sheet: the form keeps its device and its list
        ## of devices is empty), a count typed, OK. The fields were not shown anew there: the
        ## field kept `5000`, and every further OK wrote, warned and logged again and stayed
        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        xschem unselect_all
        catch {slickprop::on_selection_changed} ; settle
        set sel0 [list [llength $::slickprop::nav(ids)] [lindex [.dialog.hdr cget -text] 0]]
        set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
        set haslog [expr {$LOGF ne {} && [file exists $LOGF]}]
        if {$haslog} { catch {xschem log_action {# s2167 mark 3}} ; set n0 [file size $LOGF] }
        clear_line
        type_into ns 5000
        .dialog.fb.ok invoke
        settle ; f_stable
        set a [list [ns RD2] [winfo exists .dialog] [fld ns] [fline] [line_whole] [llength [warnings]] \
                   [expr {[winfo exists .dialog] ? [llength $::slickprop::nav(ids)] : {no form}}]]
        catch {.dialog.fb.ok invoke}
        settle
        set b [list [winfo exists .dialog] [llength [warnings]] [ns RD2]]
        set cmds {}
        if {$haslog} {
            set fd [open $LOGF r] ; seek $fd $n0 ; set added [split [read $fd] \n] ; close $fd
            set cmds 0 ; foreach l $added { if {[string match {xschem apply_properties *} $l]} { incr cmds } }
        }
        close_form
        pcall xschem undo
        check "F17 the form on a device and then NOTHING selected (the form keeps its device), `5000` typed into ns, OK: the sheet holds 1000, the form stays up and its field shows 1000 (the fields are shown anew by the device the form shows), the line says the sentence, the list of devices is still empty; OK again closes the form: ONE warning in all, ONE `xschem apply_properties` line in the session log (read with --logdir), and ONE `u` gives the old count back" \
            [list $sel0 $a $b $cmds [ns RD2]] \
            [list {0 RD2} [list 1000 1 1000 [SL RD2 5000 1000] 1 1 0] {0 1 1000} [expr {$haslog ? 1 : {}}] 2]
        ## (where the row is red the count may still be the corrected one: the next rows start from 2)
        pcall xschem setprop instance RD2 ns 2

        unset -nocomplain ::slickprop_geometry
        form_on RD2 ; f_stable
        set h0 [winfo height .dialog]
        type_into ns 5000
        tab_out ns
        set h1 [winfo height .dialog] ; set g [gave]
        .dialog.fb.cancel invoke
        settle
        set kept {} ; regexp {^[0-9]+x([0-9]+)} $::slickprop_geometry -> kept
        form_on RD2 ; f_stable
        check "F7 the place the session keeps for its next form is the form's WITHOUT the line: with the line up the form is taller by it, Cancel keeps the height the form had before, and the next form opens at that height with no line" \
            [list [expr {$g > 0 && $h1 == $h0 + $g}] $kept [winfo height .dialog] [fline] [ns RD2]] [list 1 $h0 $h0 {} 2]
        close_form

        pcall xschem setprop instance RS1 ns 2 ; pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        form_on RS1 RD2 ; f_stable
        set h0 [winfo height .dialog]
        set on0 [lindex [.dialog.hdr cget -text] 0]
        clear_line
        type_into ns 5000
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [fline] [ns $on0]]
        foreach dir {1 -1} {
            if {[lindex [.dialog.hdr cget -text] 0] ne $on0} break
            catch {slickprop::nav $dir} ; settle ; f_stable
        }
        set on1 [lindex [.dialog.hdr cget -text] 0]
        check "F8 two resistors selected, a count corrected by Apply (the line names the device shown), then Next or Prev: the form shows the other device's fields, and the line, which was about the fields that went, is gone with the height it took" \
            [list $a [expr {$on1 ne $on0 && $on1 in {RS1 RD2}}] [fline] [winfo exists .dialog.flim] [winfo height .dialog]] \
            [list [list [SL $on0 5000 1000] 1000] 1 {} 0 $h0]
        close_form
        pcall xschem setprop instance RS1 ns 2 ; pcall xschem setprop instance RD2 ns 2
        pcall xschem unselect_all

        pcall xschem set readonly 1
        form_on RD2 ; f_stable
        clear_line
        type_into ns 5000
        tab_out ns
        set a [list [[ent ns] get] [warnings] [sline] [fline] [line_whole] [winfo exists .dialog.robanner]]
        close_form
        pcall xschem set readonly 0
        check "F9 on a read-only sheet the field is corrected and said the same way, and the form's line says it under the fields (the red line that says read-only is at the form's head); the count on the sheet is as it was" \
            [list $a [ns RD2]] [list [list 1000 [list [W RD2 5000 1000]] [SLF RD2 5000 1000] [SLF RD2 5000 1000] 1 1] 2]

        form_on RD2 ; f_stable
        clear_line
        set w1 [xschem get current_win_path]
        catch {xschem new_schematic create {} {}} ; update
        set w2 [xschem get current_win_path]
        type_into ns 5000
        tab_out ns
        set a [list [expr {$w2 ne $w1}] [[ent ns] get] [sline] [fline] [line_whole] [xschem get current_win_path]]
        close_form
        catch {xschem new_schematic switch $w1} ; update
        catch {xschem new_schematic destroy $w2 {}} ; update
        check "F10 with another tab or window in front while the form's field is left, the sentence stands in the form (where the eye is) and, as before, in the status line of the one in front; the count on the sheet is as it was" \
            [list $a [ns RD2]] [list [list 1 1000 [SLF RD2 5000 1000] [SLF RD2 5000 1000] 1 $w2] 2]

        pcall xschem setprop instance RS1 ns 2 ; pcall xschem setprop instance RD2 ns 2
        set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
        form_on RS1 RD2 ; f_stable
        set on0 [lindex [.dialog.hdr cget -text] 0] ; set on1 [expr {$on0 eq {RS1} ? {RD2} : {RS1}}]
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns 1001.5
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [ns RS1] [ns RD2] [llength [warnings]] [sline] [fline] [line_whole]]
        close_form
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        pcall xschem undo
        ## the rulings on part 2 turned this row: it pinned "the form's ONE line holds ... the
        ## correction said last", which in the form of one device named the other
        check "F11 `Apply to` on All Selected, both resistors, `1001.5` typed and Apply with the keyboard still in the field: each is corrected and has its line in the Command window; the form's line names the device the form SHOWS first, then the other, both sentences whole; the status line holds the first and ` (+1 more)`; one `u` gives both counts back" \
            [list $a [ns RS1] [ns RD2]] [list [list 1000 1000 2 "[SL $on0 1001.5 1000] (+1 more)" "[SL $on0 1001.5 1000]\n[SL $on1 1001.5 1000]" 1] 2 2]
        pcall xschem unselect_all
    }

    # ---- G: issue 2155's rule with the line in the form (a room of 1366x768) ---------------------
    group G {
        ## the pointer low in the room, so that the form is one the rule has to move up
        wm geometry . 900x600+200+40 ; settle
        raise . ; settle
        set ptr0 [winfo pointerxy .]
        event generate . <Motion> -warp 1 -x 300 -y 560
        f_wait {abs([winfo pointery .] - ([winfo rooty .] + 560)) <= 2}
        set low [expr {abs([winfo pointery .] - ([winfo rooty .] + 560)) <= 2}]
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        set up [form_on RD2] ; f_stable
        set h0 [winfo height .dialog] ; set m0 [wm minsize .dialog] ; set y0 [winfo rooty .dialog]
        set past [expr {[winfo pointery .] - 35 + $h0 > [lindex $::f_room 3]}]
        clear_line
        set kb [type_into ns 5000]
        tab_out ns
        set g [gave]
        set a [list $up $low $past $kb [fline] [line_whole] [expr {$g > 0 && [winfo height .dialog] == $h0 + $g}] \
                   [expr {[wm minsize .dialog] eq [list [lindex $m0 0] [expr {[lindex $m0 1] + $g}]]}]]
        catch {slickprop::min_size} ; settle
        check "G1 in a room of 1366x768, the pointer low in it (the form put by the pointer was moved up when it opened), `5000` typed into ns and the field left: the line stands whole in the form, the form is taller by it, its smallest height is larger by it (and a second reading gives the same); OK, Apply, Cancel, Prev and Next are whole in the form, and the form with its buttons is inside the room" \
            [list $a [expr {[wm minsize .dialog] eq [list [lindex $m0 0] [expr {[lindex $m0 1] + $g}]]}] [buttons]] [list [list 1 1 1 1 [SLF RD2 5000 1000] 1 1 1] 1 $ALL8]

        set ::f_h [winfo height .dialog]
        wm geometry .dialog [winfo width .dialog]x150
        f_wait {[winfo height .dialog] != $::f_h} ; f_stable
        check "G2 with the line up the form asked to be 150 pixels high stops at its smallest height, which counts the line: the five buttons and the line whole, two rows of fields still there, all inside the room" \
            [list [expr {[winfo height .dialog] == [lindex $m0 1] + $g ? 1 : "[winfo height .dialog] high, smallest [expr {[lindex $m0 1] + $g}]"}] \
                  [buttons] [line_whole] [expr {[winfo viewable .dialog.fa.c] && [winfo height .dialog.fa.c] >= [slickprop::min_fields] - 6}]] \
            [list 1 $ALL8 1 1]
        type_into ns 7
        tab_out ns
        check "G3 the line taken down (the field left with a count that is taken): the form gives the line's height back and its smallest height is the one it had; the buttons whole, inside the room" \
            [list [fline] [winfo exists .dialog.flim] [winfo height .dialog] [wm minsize .dialog] [buttons]] \
            [list {} 0 [lindex $m0 1] $m0 $ALL8]
        clear_line
        type_into ns 5000
        tab_out ns
        set g [gave]
        check "G4 the form dragged to its smallest height FIRST, then a count corrected: the form grows by the line, the field area keeps its two rows, the five buttons and the line are whole, and all of it is inside the room" \
            [list [fline] [expr {$g > 0 && [winfo height .dialog] == [lindex $m0 1] + $g}] [line_whole] [buttons] \
                  [expr {[winfo viewable .dialog.fa.c] && [winfo height .dialog.fa.c] >= [slickprop::min_fields] - 6}]] \
            [list [SLF RD2 5000 1000] 1 1 $ALL8 1]
        close_form

        ## the form standing with its lower edge 5 pixels above the room's: with the line it
        ## would pass the room. The rulings on part 2 turned this row (it asked for 48 pixels and
        ## more free under the moved form): the form is moved up by exactly what is missing
        proc lb {} {
            ## the frame's border, which is drawn under the form's own area too: read at the
            ## form's left side, where no title bar is (0 where no frame is drawn)
            regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] -> gx gy
            set b [expr {[winfo rootx .dialog] - $gx}]
            return [expr {$b >= 0 && $b <= 64 ? $b : 0}]
        }
        ## put the form's own area at a place on the screen, and wait until the watch of issue
        ## 1955 (place_inside_screen_grew: it moves a form that grows right after it opened) has ended
        proc form_at {rx ry} {
            wm geometry .dialog +300+100 ; f_wait {[winfo rooty .dialog] < 160} ; f_stable
            set ox [expr {[winfo rootx .dialog] - 300}] ; set oy [expr {[winfo rooty .dialog] - 100}]
            wm geometry .dialog +[expr {$rx - $ox}]+[expr {$ry - $oy}] ; f_stable
            f_wait {0} [expr {[place_inside_screen_ms] + 400}]
        }
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        form_on RD2 ; f_stable
        set h0 [winfo height .dialog]
        form_at 300 [expr {[lindex $::f_room 3] - 5 - $h0}]
        set x0 [winfo rootx .dialog] ; set y0 [winfo rooty .dialog]
        set free [expr {[lindex $::f_room 3] - ($y0 + $h0 + [lb])}]
        clear_line
        type_into ns 5000
        tab_out ns
        set g [gave]
        set bottom [expr {[winfo rooty .dialog] + [winfo height .dialog] + [lb]}]
        puts "note: G5 the form of $h0 pixels stood from $y0, $free pixels of room under its frame; with the line ($g pixels) it stands from [winfo rooty .dialog] and its frame ends at $bottom of [lindex $::f_room 3]"
        check "G5 the form standing with its lower edge 5 pixels above the room's, a count corrected: the form grows by the line and is moved UP by exactly the pixels that are missing (the line's height less the free room), so that its frame ends on the room's lower edge; not moved sideways; the five buttons and the line whole, all inside the room" \
            [list [expr {$free >= 0 && $free <= 7}] [fline] [expr {$g > 0 && [winfo height .dialog] == $h0 + $g}] [expr {$y0 - [winfo rooty .dialog]}] \
                  $bottom [expr {[winfo rootx .dialog] == $x0}] [line_whole] [buttons]] \
            [list 1 [SLF RD2 5000 1000] 1 [expr {$g - $free}] [lindex $::f_room 3] 1 1 $ALL8]
        close_form

        ## a form that cannot grow: made 120 pixels shorter by hand (its field area scrolls),
        ## scrolled so that the lowest field the limits keep is the last one in view, in a room
        ## that ends where the form ends. The line takes its room from
        ## the field area
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        form_on RD2 ; f_stable
        set h0 [winfo height .dialog]
        wm geometry .dialog [winfo width .dialog]x[expr {$h0 - 120}]+300+20
        f_wait {[winfo height .dialog] != $h0} ; f_stable
        set hs [winfo height .dialog] ; set c0 [winfo height .dialog.fa.c]
        ## a room that ends where the form's frame ends, the form 20 pixels under its upper
        ## edge: moved up by the line's height the form would pass that edge
        set ry0 [winfo rooty .dialog]
        set ::f_room [list 0 0 1366 [expr {$ry0 + $hs + [lb]}]]
        set inroom [in_room .dialog]
        set low_tok ns
        if {[winfo y [ent L]] > [winfo y [ent ns]]} { set low_tok L }
        set bad [expr {$low_tok eq {ns} ? 5000 : 0.1}]
        set want [expr {$low_tok eq {ns} ? [SLF RD2 5000 1000] : [SLLF RD2 0.1]}]
        set e [ent $low_tok] ; set ih [winfo height .dialog.fa.c.inner]
        set yb [expr {[winfo y $e] + [winfo height $e] + 6}]
        if {$yb > $c0} { .dialog.fa.c yview moveto [expr {double($yb - $c0) / $ih}] ; settle }
        set pre [list [field_in_view $low_tok] [expr {$yb - [.dialog.fa.c canvasy 0] > $c0 - 30}]]
        f_wait {0} [expr {[place_inside_screen_ms] + 400}]
        clear_line
        type_into $low_tok $bad
        tab_out $low_tok
        set g [gave]
        puts "note: G6 a room of [lindex $::f_room 3] pixels for a form of $hs (made shorter by hand from $h0): the line was given $g pixels by the form; the field area went from $c0 to [winfo height .dialog.fa.c] pixels; the field `$low_tok` ends at $yb of the $ih pixels of fields"
        check "G6 a form that cannot grow (made shorter by hand, in a room that ends where the form ends), the lowest field the limits keep scrolled to the lower end of the field area, a correction there: the form keeps its height and its place, the line stands whole and takes its room from the field area, which is scrolled so that the field the line is about is still in view; the five buttons whole, all inside the room" \
            [list $inroom $pre [fline] $g [winfo height .dialog] [expr {[winfo rooty .dialog] == $ry0}] [line_whole] [expr {[winfo height .dialog.fa.c] < $c0}] [field_in_view $low_tok] [buttons]] \
            [list 1 {1 1} $want 0 $hs 1 1 1 1 $ALL8]
        close_form
        set ::f_room {0 0 1366 768}

        close_form
        pcall xschem setprop instance RD2 ns 2
        pcall xschem unselect_all
        unset -nocomplain ::slickprop_geometry
        ## the pointer back where it was
        event generate . <Motion> -warp 1 -x [expr {[lindex $ptr0 0] - [winfo rootx .]}] -y [expr {[lindex $ptr0 1] - [winfo rooty .]}]
        settle
    }

    # ---- G7 in a group of its own (the second reading: on code with no line the row was not
    # ---- reached, group G stopped before it). Its reads of the line answer -1 where there is none
    proc lh {} { return [expr {[winfo exists .dialog.flim] ? [winfo height .dialog.flim] : -1}] }
    proc lq {} { return [expr {[winfo exists .dialog.flim] ? [winfo reqwidth .dialog.flim] : -1}] }
    group G7 {
        ## the form made wider and narrow again by hand while the line stands: the sentence
        ## wraps to the width it has (the form's smallest width is its own: it cannot be
        ## made narrower than it opens)
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        form_on RD2 ; f_stable
        type_into ns 5000
        tab_out ns
        set l0 [lh] ; set w0 [winfo width .dialog] ; set q0 [lq]
        wm geometry .dialog [expr {$w0 + 400}]x[winfo height .dialog]
        f_wait {[winfo width .dialog] != $w0} ; f_stable
        set l1 [lh] ; set w1 [winfo width .dialog] ; set q1 [lq]
        set a [list [expr {$w1 > $w0}] [line_whole] [expr {$l1 <= $l0}] [expr {$q1 >= $q0}]]
        wm geometry .dialog ${w0}x[winfo height .dialog]
        f_wait {[winfo width .dialog] != $w1} ; f_stable
        puts "note: G7 the form went from $w0 to $w1 pixels wide and back to [winfo width .dialog]; the line was $l0, $l1 and is [lh] pixels high; it asked for a width of $q0, $q1 and [lq]"
        check "G7 the form made 400 pixels wider by hand while the line stands, and narrow again: the sentence wraps to the width it has each time (on fewer lines or as many in the wide form, and whole again in the narrow one), and the five buttons are whole" \
            [list $a [expr {[winfo width .dialog] == $w0}] [fline] [line_whole] [expr {[lh] == $l0}] [lrange [buttons] 0 4]] \
            [list {1 1 1 1} 1 [SLF RD2 5000 1000] 1 1 {1 1 1 1 1}]
        close_form
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
    }

    # ---- K: the form grows DOWN, moves only by what is missing, never sideways, never wider ------
    # ---- (the rulings on part 2; the second reading's findings F1, F2 and F5) -------------------
    group K {
        ## a LATER form of the session (a place is kept: there the tolerance of a place the user
        ## left was given to a size the program made), its lower edge 30 pixels above the room's
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        form_on RD2 ; f_stable ; .dialog.fb.cancel invoke ; settle
        set kept [expr {[info exists ::slickprop_geometry] && $::slickprop_geometry ne {}}]
        form_on RD2 ; f_stable
        set h0 [winfo height .dialog] ; set w0 [winfo width .dialog]
        form_at 400 [expr {[lindex $::f_room 3] - 30 - $h0}]
        set x0 [winfo rootx .dialog] ; set y0 [winfo rooty .dialog]
        set free [expr {[lindex $::f_room 3] - ($y0 + $h0 + [lb])}]
        clear_line
        type_into ns 5000
        tab_out ns
        set g [gave]
        set bottom [expr {[winfo rooty .dialog] + [winfo height .dialog] + [lb]}]
        puts "note: K1 a later form of $h0 pixels, $free pixels of room under its frame; the line is $g pixels: the form went up by [expr {$y0 - [winfo rooty .dialog]}] and its frame ends at $bottom of [lindex $::f_room 3]"
        check "K1 a later form of the session (a place is kept), its lower edge 30 pixels above the room's, a count corrected: the form grows by the line and goes up by exactly what is missing, with no tolerance: its frame ends on the room's edge and OK, Apply, Cancel, Prev and Next are whole and inside the room; not moved sideways, not wider" \
            [list $kept [expr {$free > 0 && $free <= 30}] [fline] [expr {$g > $free && [winfo height .dialog] == $h0 + $g}] [expr {$y0 - [winfo rooty .dialog]}] \
                  $bottom [expr {[winfo rootx .dialog] == $x0}] [expr {[winfo width .dialog] == $w0}] [line_whole] [buttons]] \
            [list 1 1 [SLF RD2 5000 1000] 1 [expr {$g - $free}] [lindex $::f_room 3] 1 1 1 $ALL8]
        close_form

        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        set h0 [winfo height .dialog] ; set w0 [winfo width .dialog]
        form_at 400 60
        set x0 [winfo rootx .dialog] ; set y0 [winfo rooty .dialog]
        type_into ns 5000
        tab_out ns
        set g [gave]
        set a [list [fline] [expr {$g > 0 && [winfo height .dialog] == $h0 + $g}] [expr {[winfo rootx .dialog] - $x0}] [expr {[winfo rooty .dialog] - $y0}] [expr {[winfo width .dialog] == $w0}]]
        type_into ns 7
        tab_out ns
        check "K2 a form with room under it: the line comes and the form grows DOWN by it, its upper left corner where it was, to the pixel; the line goes and the form has its height and its place again" \
            [list $a [fline] [winfo height .dialog] [expr {[winfo rootx .dialog] - $x0}] [expr {[winfo rooty .dialog] - $y0}]] \
            [list [list [SLF RD2 5000 1000] 1 0 0 1] {} $h0 0 0]
        close_form

        ## the look card's own order: the line comes (the form goes up to the edge), goes at an
        ## Apply, and comes again. The form's own rule moves it no further: it already stands
        ## where the grown form ends on the edge. A window manager that draws more under a form
        ## than at its sides (openbox on a real edge: the 1366x768 arm) lifts it by that
        ## difference when it grows by itself; the row allows those pixels and says them
        pcall xschem setprop instance RD2 ns 2
        unset -nocomplain ::slickprop_geometry
        form_on RD2 ; f_stable
        set h0 [winfo height .dialog]
        form_at 400 [expr {[lindex $::f_room 3] - 5 - $h0}]
        type_into ns 5000
        tab_out ns
        set g1 [gave] ; set y1 [winfo rooty .dialog] ; set b1 [expr {$y1 + [winfo height .dialog] + [lb]}]
        .dialog.fb.apply invoke ; settle ; f_stable
        set y2 [winfo rooty .dialog] ; set h2 [winfo height .dialog]
        type_into ns 7000
        .dialog.fb.apply invoke ; settle ; f_stable
        set g3 [gave] ; set up [expr {$y1 - [winfo rooty .dialog]}]
        puts "note: K5 the form stood from $y1 with its first line ($g1 pixels), from $y2 without it, and stands from [winfo rooty .dialog] with the second ($g3 pixels): $up pixels higher; its frame ends at [expr {[winfo rooty .dialog] + [winfo height .dialog] + [lb]}] of [lindex $::f_room 3]"
        check "K5 a form the first line moved up to the room's edge; Apply takes the line down (the form keeps its place and gives the height back); a second line of the same height: the form is as high as with the first, it does not pass the room's edge, the five buttons are whole, and it stands where it stood with the first line (at most the few pixels higher that a window manager's own lower frame is deeper than its side border)" \
            [list $b1 [expr {$y2 == $y1}] [expr {$h2 == $h0}] [expr {$g3 == $g1}] [expr {$up >= 0 && $up <= 8}] [expr {[winfo rooty .dialog] + [winfo height .dialog] + [lb] <= [lindex $::f_room 3]}] [lrange [buttons] 0 4]] \
            [list [lindex $::f_room 3] 1 1 1 1 1 {1 1 1 1 1}]
        close_form
        pcall xschem setprop instance RD2 ns 2

        ## a form the user dragged half past a side edge of the room (to see the sheet)
        set r {}
        foreach rx [list [expr {[lindex $::f_room 2] - 300}] -300] {
            pcall xschem setprop instance RD2 ns 2
            form_on RD2 ; f_stable
            set h0 [winfo height .dialog]
            form_at $rx 60
            set x0 [winfo rootx .dialog] ; set y0 [winfo rooty .dialog]
            type_into ns 5000
            tab_out ns
            lappend r [list [expr {abs($x0 - $rx) <= 2}] [expr {[fline] ne {}}] [expr {[winfo height .dialog] == $h0 + [gave]}] [expr {[winfo rootx .dialog] - $x0}] [expr {[winfo rooty .dialog] - $y0}]]
            close_form
        }
        check "K3 a form dragged half past the right edge of the room, and one half past the left edge: the line comes, the form grows down by it, and its x is what the user chose (it was thrown back onto the screen)" \
            $r [list {1 1 1 0 0} {1 1 1 0 0}]

        ## the long hint of `All Selected` in the button row (two devices): the line must not
        ## make the form as wide as that hint asks, and no width is kept for the session. The
        ## hint stands while the keyboard is in a field whose value differs between the two
        pcall xschem setprop instance RS1 ns 2 ; pcall xschem setprop instance RD2 ns 3
        set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
        form_on RS1 RD2 ; f_stable
        set w0 [winfo width .dialog] ; set m0 [lindex [wm minsize .dialog] 0]
        form_at 600 60
        set x0 [winfo rootx .dialog]
        set ::slickprop_apply_scope selected ; settle ; f_stable
        clear_line
        type_into ns 5000
        settle ; f_stable
        set asks [winfo reqwidth .dialog.fb] ; set hint [string trim [.dialog.fb.hint cget -text]]
        tab_out ns
        puts "note: K4 the form is $w0 pixels wide; with the hint `$hint` its button row asks $asks; with the line the form is [winfo width .dialog] wide, smallest [wm minsize .dialog]"
        set a [list [expr {$asks > $w0}] [expr {[fline] ne {}}] [winfo width .dialog] [lindex [wm minsize .dialog] 0] [expr {[winfo rootx .dialog] - $x0}]]
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}] ; settle
        .dialog.fb.cancel invoke ; settle
        set keptw {} ; regexp {^([0-9]+)x} $::slickprop_geometry -> keptw
        pcall xschem unselect_all
        form_on RD2 ; f_stable
        check "K4 two devices, `Apply to` = All Selected (the button row holds its long hint and asks more than the form is wide), a count typed and its field left: the line stands and the form is as WIDE as it was, its smallest width too, its x too; Cancel keeps that width for the session and the next form opens at it" \
            [list $a $keptw [winfo width .dialog]] [list [list 1 1 $w0 $m0 0] $w0 $w0]
        close_form
        pcall xschem setprop instance RS1 ns 2 ; pcall xschem setprop instance RD2 ns 2
        pcall xschem unselect_all
        unset -nocomplain ::slickprop_geometry
    }
    rename ::screen_room {}
    if {[llength [info commands ::s2167_real_screen_room]]} { rename ::s2167_real_screen_room ::screen_room }
} else {
    puts "skip: F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12 F13 F14 F15 F16 F17 G1 G2 G3 G4 G5 G6 G7 K1 K2 K3 K4 K5 the property form is a Tk dialog: the display arm runs them"
}

# ---- L: the session log ---------------------------------------------------------------------------
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
if {$GUI && $LOG ne {} && [file exists $LOG]} {
    group L {
        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        clear_line
        catch {xschem log_action {# s2167 mark}}
        set n0 [file size $LOG]
        type_into ns 5000
        tab_out ns
        set a [fline]
        type_into ns 7
        tab_out ns
        set fd [open $LOG r] ; seek $fd $n0 ; set added [split [string trimright [read $fd]] \n] ; close $fd
        set live {} ; foreach l $added { if {$l ne {} && ![string match {#*} $l]} { lappend live $l } }
        close_form
        check "L1 with the session log on: the line put up when a field is left, and taken down again, writes no line a replay would run (the form's field is not the sheet); the count on the sheet is as it was" \
            [list $a $live [ns RD2]] [list [SLF RD2 5000 1000] {} 2]

        pcall xschem setprop instance RD2 ns 2
        form_on RD2 ; f_stable
        catch {xschem log_action {# s2167 mark 2}}
        set n0 [file size $LOG]
        type_into ns 5000
        .dialog.fb.ok invoke
        settle ; f_stable
        set up [winfo exists .dialog]
        catch {.dialog.fb.ok invoke}
        settle
        set fd [open $LOG r] ; seek $fd $n0 ; set added [split [string trimright [read $fd]] \n] ; close $fd
        set live {} ; foreach l $added { if {$l ne {} && ![string match {#*} $l]} { lappend live $l } }
        ## (the command holds the device's whole property string, which has lines of its own)
        set cmds 0 ; foreach l $live { if {[string match {xschem *} $l]} { incr cmds } }
        set a [list $up [winfo exists .dialog] $cmds [string match {xschem apply_properties *} [lindex $live 0]] [ns RD2]]
        ## what was logged run again on the sheet as it was: a replay ends with the same count
        pcall xschem setprop instance RD2 ns 2
        set rr [catch {uplevel #0 [join $live \n]} rmsg]
        if {$rr} { puts "note: L2 the replay raised: $rmsg" }
        check "L2 with the session log on, an OK that corrected (the form stays) and the second OK that closes it: the log holds ONE line a replay would run, the write, and none for the second OK; that line run again on the sheet as it was ends with the same count" \
            [list $a $rr [ns RD2]] [list {1 0 1 1 1000} 0 1000]
        pcall xschem setprop instance RD2 ns 2
    }
} else {
    puts "skip: L1 L2 the session log is read with --logdir, on the display arm"
}
}

rename ::ciw_echo {}
if {[llength [info commands ::s2167_real_echo]]} { rename ::s2167_real_echo ::ciw_echo }
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
