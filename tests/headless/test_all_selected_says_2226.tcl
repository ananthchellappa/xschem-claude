# test_all_selected_says_2226.tcl -- issue 2226 (doc/claude/issues/2226-*.md):
#
#   `Apply to` ON `All Selected` SAYS WHAT IT DID NOT WRITE, AND KEEPS A TYPED VALUE. The
#   form writes into the selected devices of the cell it shows and no other. Two doors of
#   that one rule said nothing:
#     (1) devices of two cells selected: only the shown cell's were written;
#     (2) nothing of the shown cell selected (a click on the empty sheet): nothing was
#         written, OK closed the form and what was typed was gone.
#   Now (1) is said after the write, with the count of the devices left as they were, and
#   at (2) the form stays with what was typed and says so (slickprop::do_apply).
#
#   N*  both arms: without a form the new procs answer nothing and raise nothing
#   A*  (a display) devices of two cells: OK, Apply, the cure the sentence names
#   B*  (a display) nothing of the shown cell selected: OK, Apply, the cure the sentence
#       names, the devices selected again, the question asked at a click on another cell's
#       device, and what is as it was
#   L*  the session log (with --logdir): a press that wrote nothing writes no line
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
set scratch [test_scratch all_selected_2226]
set repo [file normalize [file join [file dirname [info script]] .. ..]]

# THE FIXTURE: one bench of three resistors and two capacitors of the tree's own devices.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
puts $fp "DEFINE devices [file join $repo xschem_library devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
file mkdir [file join $scratch alib bench schematic]
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"
puts $fp "C {devices/res.sym} 0 0 0 0 {name=R1 value=1k}"
puts $fp "C {devices/res.sym} 300 0 0 0 {name=R2 value=2k}"
puts $fp "C {devices/res.sym} 600 0 0 0 {name=R3 value=3k}"
puts $fp "C {devices/capa.sym} 0 400 0 0 {name=C1 value=1p}"
puts $fp "C {devices/capa.sym} 300 400 0 0 {name=C2 value=2p}"
# for the roads of a Cancel's restore (rows L6 to L11), after the five above so that every
# row that names R1, R2, R3, C1 or C2 finds what it always found: two devices named R9, one
# with no name, one named 7 (NOT the eighth of the list: a replay reads 7 as a number of the
# list), R[1:0], `R 2`, R6, R7
puts $fp "C {devices/res.sym} 0 800 0 0 {name=R9 value=1k}"
puts $fp "C {devices/res.sym} 300 800 0 0 {name=R9 value=2k}"
puts $fp "C {devices/res.sym} 600 800 0 0 {value=3k}"
puts $fp "C {devices/res.sym} 900 800 0 0 {name=7 value=4k}"
puts $fp "C {devices/res.sym} 0 1200 0 0 {name=R\[1:0\] value=5k}"
puts $fp "C {devices/res.sym} 300 1200 0 0 {name=\"R 2\" value=6k}"
puts $fp "C {devices/res.sym} 600 1200 0 0 {name=R6 value=7k}"
puts $fp "C {devices/res.sym} 900 1200 0 0 {name=R7 value=8k}"
close $fp

set ::told {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2226_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2226_real_echo]]} { catch {::s2226_real_echo $line $tag} }
    return
}
# what the Command window was told by the form itself (with the session log on it is told
# every logged command too: those are not counted)
proc said {} { set n {} ; foreach t $::told { if {[string match {Edit properties:*} $t]} { lappend n $t } } ; return $n }
proc val {inst} { return [pcall xschem getprop instance $inst value] }
proc vals {} { set r {} ; foreach i {R1 R2 R3 C1 C2} { lappend r [val $i] } ; return $r }
proc clear_line {} { set ::told {} ; catch {xschem statusmsg { }} }
proc sline {} {
    set t {}
    if {$::GUI} { update ; catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
proc sel {args} { xschem unselect_all ; foreach i $args { xschem select instance $i } ; xschem get lastsel }
set START {1k 2k 3k 1p 2p}
# the sentences, as the Command window and the status line have them
proc NOT {n total} {
    return "Edit properties: $n of the $total selected devices [expr {$n == 1 ? {was} : {were}}] not written: `All Selected` writes the selected devices of the cell the form shows, and [expr {$n == 1 ? {this one is} : {these are}}] of another cell. Show one of them in the form with Prev or Next and press OK or Apply there."
}
proc NOTS {n total} { return "$n of the $total selected devices [expr {$n == 1 ? {was} : {were}}] not written (another cell): show one of them with Prev or Next and apply there" }
proc NIL {nm} { return "Edit properties: nothing was written, because `Apply to` is on `All Selected` and no device of the form's cell is selected. What you typed is still in the form: set `Apply to` to `Only Current` and press OK to write it to $nm." }
set NILS {Nothing was written: `Apply to` is on `All Selected` and no device of this cell is selected. Set `Apply to` to `Only Current` and press OK}
# the question's Yes with nothing to write to: what the Command window and the form's line have
# (the ending `was not written; it is still in the form`, for a form that kept its device, is not
# met any more: since issue 2281 the Yes after a press on the empty sheet writes the named device)
proc UNK {nm} { return "Edit properties: nothing was written: `Apply to` is on `All Selected` and no device of that cell was selected, so what you typed for $nm was not kept." }
proc UNKS {nm} { return "Nothing was written: `Apply to` is on `All Selected` and no device of that cell was selected, so what you typed for $nm was not kept" }
proc selnames {} {
    set r {}
    foreach o [xschem objects -type instance -selected] { catch {lappend r [xschem getprop instance [xschem instance_index [dict get $o id]] name]} }
    return [lsort $r]
}

pcall xschem load $bench

group N {
    clear_line
    set a [pcall slickprop::scope_written]
    set b [pcall slickprop::left_out_say 1 3]
    set c [pcall slickprop::unwritten_say]
    check "T2226-N1 with no form up the question of what `All Selected` would write answers nothing, and the two sentences are told to the Command window and raise nothing (no display is asked for a window)" \
        [list $a [string match raised:* $b] [string match raised:* $c] [lindex $::told 0] [lindex $::told 1]] \
        [list {} 0 0 [NOT 1 3] [NIL {this instance}]]
    clear_line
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
    proc fld {tok} { set r {} ; catch {set r [[ent $tok] get]} ; return $r }
    ## the form on the device <nm> of the selected ones (Prev or Next until it is shown), nothing typed
    proc show {nm} {
        for {set k 0} {$k < 8 && [shown] ne $nm} {incr k} {
            set i [lsearch -exact $::slickprop::nav(ids) [idof $nm]]
            slickprop::nav [expr {$i > $::slickprop::nav(pos) ? 1 : -1}] ; settle
        }
        f_stable
        return [shown]
    }
    proc idof {name} {
        set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i name] eq $name} { return [xschem instance_id $i] } }
        return -1
    }
    ## 1 when the widget is drawn whole inside the form
    proc whole {b} {
        if {![winfo exists $b] || ![winfo viewable $b]} { return 0 }
        set x [winfo rootx $b] ; set y [winfo rooty $b] ; set tx [winfo rootx .dialog] ; set ty [winfo rooty .dialog]
        expr {[winfo width $b] >= [winfo reqwidth $b] && [winfo height $b] >= [winfo reqheight $b]
              && $x >= $tx && $y >= $ty && $x + [winfo width $b] <= $tx + [winfo width .dialog]
              && $y + [winfo height $b] <= $ty + [winfo height .dialog]}
    }
    proc btn5 {} { set r {} ; foreach b {.dialog.fb.ok .dialog.fb.apply .dialog.fb.cancel .dialog.fnav.prev .dialog.fnav.next} { lappend r [whole $b] } ; return $r }
    ## a click on the empty sheet, as the editor leaves it: nothing selected, and the form told
    proc click_empty {} { xschem unselect_all ; xschem get lastsel ; catch {slickprop::on_selection_changed} ; settle }
    ## the question `Apply your changes ... before switching?` is answered by the row
    set ::boxes {} ; set ::box_answer cancel
    rename ::tk_messageBox ::s2226_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return $::box_answer }
    proc logged_commands {text} {
        set out {} ; set cmd {}
        foreach l [split $text \n] {
            append cmd [expr {$cmd eq {} ? {} : "\n"}] $l
            if {[info complete $cmd]} { if {[string trim $cmd] ne {}} { lappend out $cmd } ; set cmd {} }
        }
        return $out
    }
    proc applies {n0} {
        set fd [open $::LOGF r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
        set k 0 ; foreach c [logged_commands $t] { if {[string match {xschem apply_properties *} $c]} { incr k } }
        return $k
    }
    proc lines_since {n0} {
        set fd [open $::LOGF r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
        set r {} ; foreach c [logged_commands $t] { if {![string match {#*} [string trim $c]]} { lappend r $c } }
        return $r
    }
    ## 1 when the form with what is drawn round it ends above the screen's foot
    proc in_view {} {
        regexp {\+(-?[0-9]+)\+(-?[0-9]+)$} [wm geometry .dialog] -> gx gy
        expr {$gy >= 0 && $gy + [winfo height .dialog] + [lindex [screen_frame_drawn .dialog] 1] <= [winfo screenheight .]}
    }
    set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
    set haslog [expr {$LOGF ne {} && [file exists $LOGF]}]
    set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
    unset -nocomplain ::slickprop_geometry

    group A {
        set up [form_on R1 R2 C1 C2] ; f_stable
        set on [show R1]
        set ::slickprop_apply_scope selected
        if {$haslog} { catch {xschem log_action {# s2226 mark A}} ; set nA [file size $LOGF] }
        clear_line
        type_into value 5k
        .dialog.fb.ok invoke
        settle ; f_stable
        set a [list $up $on [vals] [said] [sline] [winfo exists .dialog] [fline] [btn5] [pcall in_view]]
        catch {.dialog.fb.ok invoke}
        settle
        set a2 [list [winfo exists .dialog] [llength [said]] [vals]]
        set lA {} ; if {$haslog} { set lA [applies $nA] }
        pcall xschem undo
        check "T2226-A1 two resistors and two capacitors selected, the form on a resistor, `Apply to` on All Selected, a value typed, OK: the two resistors have it, the two capacitors are as they were, and ONE sentence says that 2 of the 4 selected devices were not written and how to write them, in the Command window and, short, in the status line AND IN THE FORM'S OWN LINE: the form STAYS UP with it, the five buttons whole and the form's foot on the screen. OK again: the form closes, nothing more is said or written; ONE `u` gives the resistors back" \
            [list $a $a2 [vals]] [list [list 1 R1 {5k 5k 3k 1p 2p} [list [NOT 2 4]] [NOTS 2 4] 1 [NOTS 2 4] {1 1 1 1 1} 1] [list 0 1 {5k 5k 3k 1p 2p}] $START]

        form_on R1 R2 C1 C2 ; f_stable
        show R1
        set ::slickprop_apply_scope selected
        clear_line
        type_into value 5k
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [vals] [said] [winfo exists .dialog] [fline] [btn5]]
        ## the cure the sentence names: show one of the others with Prev or Next, type, Apply there
        set on2 [show C1]
        clear_line
        type_into value 7p
        .dialog.fb.apply invoke
        settle ; f_stable
        set b [list $on2 [vals] [said] [fline]]
        close_form
        pcall xschem undo ; pcall xschem undo
        check "T2226-A2 the same with Apply: the form stays up and its own line holds the short sentence, the five buttons whole. The cure followed as it is written: a capacitor shown with Prev or Next, a value typed, Apply there: both capacitors have it, and the sentence now counts the two resistors" \
            [list $a $b [vals]] \
            [list [list {5k 5k 3k 1p 2p} [list [NOT 2 4]] 1 [NOTS 2 4] {1 1 1 1 1}] \
                  [list C1 {5k 5k 3k 7p 7p} [list [NOT 2 4]] [NOTS 2 4]] $START]

        form_on R1 R2 C1 ; f_stable
        show R2
        set ::slickprop_apply_scope selected
        clear_line
        type_into value 6k
        event generate [ent value] <Return>
        settle ; f_stable
        set a [list [vals] [said] [sline] [winfo exists .dialog] [fline]]
        catch {focus -force [ent value] ; f_wait {[focus] eq [ent value]} ; event generate [ent value] <Return>}
        settle
        lappend a [winfo exists .dialog] [llength [said]]
        pcall xschem undo
        set u1 [vals]
        form_on R1 R2 R3 ; f_stable
        set ::slickprop_apply_scope selected
        clear_line
        type_into value 6k
        .dialog.fb.ok invoke
        settle
        set b [list [vals] [said] [winfo exists .dialog]]
        pcall xschem undo
        check "T2226-A3 ONE device of another cell among three, Return in the field: the sentence says `1 of the 3 selected devices was not written` and the form stays with it; Return again closes the form, and one `u` gives the two back. Three devices of one cell: all three are written, nothing is said and the OK closes the form at once, as before" \
            [list $a $u1 $b [vals]] [list [list {6k 6k 3k 1p 2p} [list [NOT 1 3]] [NOTS 1 3] 1 [NOTS 1 3] 0 1] $START [list {6k 6k 6k 1p 2p} {} 0] $START]
        if {!$haslog} {
            puts "skip: T2226-L1 the session log is off on this arm (run with --logdir)"
        } else {
            check "T2226-L1 the two OK of A1 wrote ONE line into the session log (the first, as before; the sentence and the OK that closed wrote none)" $lA 1
        }
    }

    group B {
        set up [form_on R1 R2] ; f_stable
        set on [shown]
        set ::slickprop_apply_scope selected
        click_empty
        set mod0 [xschem get modified]
        if {$haslog} { catch {xschem log_action {# s2226 mark B}} ; set nB [file size $LOGF] }
        clear_line
        set kb [type_into value 9k]
        catch {.dialog.fb.ok invoke}
        settle ; f_stable
        set a [list $up $kb [vals] [winfo exists .dialog] [fld value] [said] [sline] [fline] [btn5] [expr {[xschem get modified] == $mod0}]]
        clear_line
        catch {.dialog.fb.apply invoke}
        settle ; f_stable
        set b [list [vals] [winfo exists .dialog] [fld value] [llength [said]] [fline]]
        set lB {} ; if {$haslog} { set lB [applies $nB] }
        ## the cure the sentence names: `Apply to` set to Only Current, OK
        set ::slickprop_apply_scope current ; settle
        clear_line
        catch {.dialog.fb.ok invoke}
        settle
        set c [list [val $on] [winfo exists .dialog] [said]]
        pcall xschem undo
        check "T2226-B1 the form on a resistor of two, `Apply to` on All Selected, a click on the empty sheet, a value typed, OK: nothing is written and nothing is marked changed, the form STAYS with the typed value in its field, and one sentence says why and what to do, in the Command window, the status line and the form's own line; the five buttons whole. Apply: the same, the value still there. The cure followed: `Apply to` set to Only Current and OK writes the value to the device the form shows and closes the form" \
            [list $a $b $c [vals]] \
            [list [list 1 1 $START 1 9k [list [NIL $on]] $NILS $NILS {1 1 1 1 1} 1] [list $START 1 9k 1 $NILS] [list 9k 0 {}] $START]
        if {!$haslog} {
            puts "skip: T2226-L2 the session log is off on this arm (run with --logdir)"
        } else {
            check "T2226-L2 the OK and the Apply that wrote nothing wrote no line into the session log: a replay ends where the session ended" $lB 0
        }

        ## after the stay a press on a device asks, as the form always did with something typed.
        ## The presses of a hand, one by one, each answered Cancel: the form stays and keeps the
        ## typed value. (What a Yes there writes: issue 2281, the user's answer of 12 December
        ## 2026, and its suite test_yes_writes_named_device_2281.)
        form_on R1 R2 ; f_stable
        set on [shown]
        set ::slickprop_apply_scope selected
        click_empty
        type_into value 9k
        clear_line
        catch {.dialog.fb.apply invoke} ; settle ; f_stable
        set a [list [said] [winfo exists .dialog] [fld value]]
        set ::boxes {} ; set ::box_answer cancel
        xschem select instance R1 ; xschem get lastsel ; catch {slickprop::on_selection_changed} ; settle
        set b [list [llength $::boxes] [winfo exists .dialog] [fld value] [vals]]
        xschem select instance R2 ; xschem get lastsel ; catch {slickprop::on_selection_changed} ; settle
        set c [list [llength $::boxes] [winfo exists .dialog] [fld value] [vals]]
        close_form
        check "T2226-B2 after the Apply that wrote nothing (the sentence said, the form up, the typed value in its field), a press on one resistor and then on the other, each answered Cancel at the question the form always asked with something typed: each press asks once, the form stays, the typed value is kept and nothing is written" \
            [list $a $b $c] [list [list [list [NIL $on]] 1 9k] [list 1 1 9k $START] [list 2 1 9k $START]]

        ## the question's Yes after a press on a device of ANOTHER cell. TURNED on 14 December
        ## 2026 (issue 2281, the user's answer "Yes writes into the device the question names"):
        ## that Yes had nothing to write to and said what was not kept; now it writes the device
        ## the question names. The form goes over as it always did and nothing is put back
        form_on R1 ; f_stable
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        xschem unselect_all ; xschem select instance C1 ; xschem get lastsel
        set nY 0 ; if {$haslog} { catch {xschem log_action {# s2226 mark Y}} ; set nY [file size $LOGF] }
        catch {slickprop::on_selection_changed} ; settle ; f_stable
        set a [list [llength $::boxes] [vals] [winfo exists .dialog] [expr {[winfo exists .dialog] ? [shown] : {}}] [said] [fline] [selnames]]
        set lY {} ; if {$haslog} { set lY [lines_since $nY] }
        close_form
        pcall xschem undo
        check "T2226-B3 the form on a resistor with a value typed, `Apply to` on All Selected, a press on a capacitor, Yes at `Apply your changes ... before switching?`: the resistor, which the question names, has the value (issue 2281; before it nothing could be written and one sentence said what was not kept); the form goes over to the capacitor as it always did, the capacitor alone is selected (nothing is put back), nothing is said, and one `u` gives the resistor back" \
            [list $a [vals]] [list [list 1 {9k 2k 3k 1p 2p} 1 C1 {} {} C1] $START]
        if {!$haslog} {
            puts "skip: T2226-L3 the session log is off on this arm (run with --logdir)"
        } else {
            check "T2226-L3 that Yes wrote ONE line into the session log, the write of the device the question names (`xschem apply_properties current ...`: issue 2281; before it wrote none), and no `xschem unselect_all`: nothing is put back" \
                [list [llength $lY] [string match {xschem apply_properties current *} [lindex $lY 0]]] {1 1}
        }

        ## the question's Yes with nothing to write to, where it is still met: asked at Next
        ## (which writes as Apply does) after a typed command emptied the selection behind the
        ## form. The form goes on to the next device and one sentence says what was not kept
        form_on R1 R2 ; f_stable
        show R1
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        xschem unselect_all ; xschem get lastsel
        slickprop::nav 1 ; settle ; f_stable
        set a [list [llength $::boxes] [vals] [winfo exists .dialog] [expr {[winfo exists .dialog] ? [shown] : {}}] [said] [fline]]
        close_form
        check "T2226-B3b the question's Yes with nothing to write to, at the door where it is still met: the form on a resistor of two with a value typed, `Apply to` on All Selected, the selection emptied by a typed command (the form is not told), Next, Yes: nothing can be written; the form goes on to the next resistor, and ONE sentence says that what was typed for the first was not kept, in the Command window and in the form's own line" \
            $a [list 1 $START 1 R2 [list [UNK R1]] [UNKS R1]]

        ## the same Yes after a press on the EMPTY sheet with something typed. TURNED on 14
        ## December 2026 (issue 2281): it wrote nothing and said so; now it writes the device
        ## the question names. Nothing is selected and the form keeps its device, as it always did.
        ## TURNED again with that issue's sentence for the devices left as they were: the other resistor was selected
        ## with the named one when the value was typed and is left as it was, and one sentence
        ## says so, in the Command window and in the form's line
        form_on R1 R2 ; f_stable
        set on [show R1]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        click_empty ; f_stable
        set a [list [llength $::boxes] [selnames] [vals] [winfo exists .dialog] [expr {[winfo exists .dialog] ? [shown] : {}}] [fld value] [pcall slickprop::is_dirty] [said] [fline]]
        check "T2226-B5 the form on a resistor of two with a value typed, `Apply to` on All Selected, a press on the EMPTY sheet, Yes: the resistor the question names has the value and the other has not (issue 2281; before it nothing was written and one sentence said `was not written; it is still in the form`); nothing is selected (the press is not undone), the form keeps its device, its field shows the value as the device's own (nothing typed is left), and ONE SENTENCE says that the named resistor alone was written and the other, which was selected with it when the value was typed, was left as it was (issue 2281's sentence; at first nothing was said)" \
            $a [list 1 {} {9k 2k 3k 1p 2p} 1 $on 9k 0 [list "Edit properties: the changes were written to $on alone, the device the question named: 1 other device that was selected was left as it was."] "Written to $on alone, the device the question named: 1 other device that was selected was left as it was"]
        ## from there OK: nothing is left to write, the form closes and says nothing
        set ::told {}
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [vals] [winfo exists .dialog] [said]]
        close_form
        pcall xschem undo
        ## the sentence of the empty selection and its cure (row B1's road): the held status line
        ## comes down at the press that writes
        form_on R1 R2 ; f_stable
        set on [shown]
        set ::slickprop_apply_scope selected
        click_empty
        type_into value 9k
        set ::told {}
        catch {.dialog.fb.ok invoke} ; settle ; f_stable
        set c0 [list [vals] [winfo exists .dialog] [said] [sline]]
        set ::slickprop_apply_scope current ; settle
        set ::told {}
        catch {.dialog.fb.ok invoke} ; settle
        set c [list [val $on] [winfo exists .dialog] [said] [expr {[sline] eq $NILS}]]
        pcall xschem undo
        check "T2226-B6 from the Yes of row B5, OK: the form closes, nothing more is written and nothing is said (the value is the device's own now). And after a press on the empty sheet, a value typed and OK (nothing is written, the form stays and says the sentence of the empty selection), the cure it names (`Apply to` on Only Current, OK) writes the value to the device the form shows and closes the form, AND THE STATUS LINE NO LONGER READS `Nothing was written`: the press that wrote took the held line down" \
            [list $b $c0 $c [vals]] [list [list {9k 2k 3k 1p 2p} 0 {}] [list $START 1 [list [NIL $on]] $NILS] [list 9k 0 {} 0] $START]

        ## what is as it was
        form_on R1 R2 ; f_stable
        set ::slickprop_apply_scope selected
        click_empty
        clear_line
        catch {.dialog.fb.ok invoke} ; settle
        set a [list [winfo exists .dialog] [said] [vals]]
        form_on R1 R2 ; f_stable
        set on [shown]
        set ::slickprop_apply_scope current
        click_empty
        clear_line
        type_into value 9k
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [winfo exists .dialog] [said] [val $on]]
        pcall xschem undo
        check "T2226-B4 as before: with NOTHING typed the OK after a click on the empty sheet closes the form and says nothing; with `Apply to` on Only Current the typed value is written to the device the form shows" \
            [list $a $b [vals]] [list [list 0 {} $START] [list 0 {} 9k] $START]
    }
    close_form
    if {!$haslog} {
        puts "skip: T2226-L4 T2226-L5 T2226-L6 T2226-L7 T2226-L8 T2226-L9 T2226-L10 T2226-L11 the session log is off on this arm (run with --logdir)"
    } else {
        group R {
            ## THE SESSION'S LOG GIVEN AGAIN IN A FRESH XSCHEM ENDS WHERE THE SESSION ENDED, at the
            ## question's Yes followed by OK. Real presses on the sheet, so that the log holds
            ## the selection the way a session's does (the place of each press).
            proc px {x y} { set z [xschem get zoom] ; return [list [expr {int(($x + [xschem get xorigin]) / $z)}] [expr {int(($y + [xschem get yorigin]) / $z)}]] }
            proc press {x y {state 0}} {
                set d [xschem get top_path].drw ; if {![winfo exists $d]} { set d .drw }
                lassign [px $x $y] a b
                event generate $d <Motion> -x $a -y $b -warp 1 ; settle 2
                after 600 ; settle 2    ;# no double press
                event generate $d <ButtonPress-1> -x $a -y $b -state $state ; settle 2
                event generate $d <ButtonRelease-1> -x $a -y $b -state [expr {$state | 256}] ; settle 3
            }
            proc road {answer} {
            close_form
            unset -nocomplain ::slickprop_geometry
            xschem unselect_all ; xschem zoom_full ; settle
            catch {xschem log_action "# s2226 mark R $answer"} ; set nR [file size $::LOGF]
            press 0 0 ; press 300 0 1
            set s0 [selnames]
            xschem edit_prop ; settle ; f_stable
            set on {} ; catch {set on [show R1]}
            catch {.dialog.fscope.cb set {All Selected} ; event generate .dialog.fscope.cb <<ComboboxSelected>> ; settle}
            catch {type_into value 6k}
            set ::boxes {} ; set ::box_answer $answer
            press 0 400
            f_stable
            set asked [llength $::boxes]
            if {[winfo exists .dialog]} { catch {.dialog.fb.ok invoke} ; settle }
            close_form
            set ses [list [vals] [selnames]]
            ## the road's lines, given to a fresh xschem on the sheet as the file has it
            set fd [open $::LOGF r] ; seek $fd $nR ; set road [read $fd] ; close $fd
            set dir [file join $::scratch replay_$answer] ; file mkdir $dir
            set fd [open [file join $dir road.log] w] ; puts $fd "# xschem action log" ; puts -nonewline $fd $road ; close $fd
            set fd [open [file join $dir child.tcl] w]
            puts $fd [string map [list @DEFS@ [file join $::scratch library.defs] @BENCH@ $::bench @LOG@ [file join $dir road.log] @REP@ [file join $dir report.txt]] {
set ::autosave_backup 0
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load {@BENCH@}
set r [replay_action_log_run {@LOG@}]
set v {} ; foreach i {R1 R2 R3 C1 C2} { lappend v [xschem getprop instance $i value] }
set s {} ; foreach o [xschem objects -type instance -selected] { catch {lappend s [xschem getprop instance [xschem instance_index [dict get $o id]] name]} }
set fd [open {@REP@} w] ; puts $fd [list $r $v [lsort $s]] ; close $fd
xschem set modified 0
exit 0
}]
            close $fd
            set st 0
            if {[catch {exec timeout 60 [info nameofexecutable] --pipe -q --nolog --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
                set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
            }
            set rep {} ; catch {set fd [open [file join $dir report.txt] r] ; set rep [string trim [read $fd]] ; close $fd}
            for {set k 0} {$k < 3 && [vals] ne $::START} {incr k} { xschem undo }
            xschem unselect_all
            return [list $s0 $on $asked $ses $st $rep]
            }
            set y [road yes]
            check "T2226-L4 TWO XSCHEM: a session presses a resistor and Shift-presses a second, opens the form, sets `Apply to` to All Selected, types a value, presses a capacitor, answers Yes at the question and presses OK; its log's lines are given to a fresh xschem on the same sheet: the door answers 1 and the sheet there is the session's: the resistor the question named has the value and no other (issue 2281; before it that Yes wrote nothing; before issue 2226 the session wrote the two resistors and the replay none); the session ends with the capacitor selected. (What is selected after the replay is not asserted: the press the question answered writes no line, as before the item)" \
                [lreplace $y 5 5 [lrange [lindex $y 5] 0 1]] [list {R1 R2} R1 1 [list {6k 2k 3k 1p 2p} C1] 0 [list 1 {6k 2k 3k 1p 2p}]]
            set c [road cancel]
            check "T2226-L5 TWO XSCHEM, the same road answered CANCEL: the form stays on the resistor with the typed value, the two resistors selected again, and OK writes both. The fresh xschem given the log's lines ends with both written and both selected, as the session did: the devices the Cancel put back are in the log, each by its name (they were not, and the replay wrote none)" \
                $c [list {R1 R2} R1 1 [list {6k 6k 3k 1p 2p} {R1 R2}] 0 [list 1 {6k 6k 3k 1p 2p} {R1 R2}]]
            ## THE LINES OF A CANCEL'S RESTORE ARE WRITTEN ONLY WHERE A REPLAY FINDS EVERY DEVICE
            ## AGAIN BY ITS NAME (the last pass): a second device of one name, a name of digits
            ## (a replay reads it as a number of the list) and a device with no name are not; for
            ## such a restore ONE comment is written and no line, and the replay writes nothing
            close_form
            xschem unselect_all ; xschem zoom_full ; settle
            set ::START2 {1k 2k 3k 4k 5k 6k 7k 8k}
            proc vals2 {} { set r {} ; for {set i 5} {$i < 13} {incr i} { lappend r [pcall xschem getprop instance $i value] } ; return $r }
            set names2 {} ; for {set i 5} {$i < 13} {incr i} { lappend names2 [pcall xschem getprop instance $i name] }
            proc road2 {tag x y} {
                close_form
                unset -nocomplain ::slickprop_geometry
                xschem unselect_all ; settle
                catch {xschem log_action "# s2226 mark R2 $tag"} ; set nR [file size $::LOGF]
                press $x $y ; press 600 1200 1
                xschem edit_prop ; settle ; f_stable
                catch {.dialog.fscope.cb set {All Selected} ; event generate .dialog.fscope.cb <<ComboboxSelected>> ; settle}
                catch {type_into value 9k}
                set ::boxes {} ; set ::box_answer cancel
                press 0 400
                f_stable
                set asked [llength $::boxes]
                if {[winfo exists .dialog]} { catch {.dialog.fb.ok invoke} ; settle }
                close_form
                set ses [vals2]
                set fd [open $::LOGF r] ; seek $fd $nR ; set road [read $fd] ; close $fd
                set sel {} ; set com {}
                foreach c [logged_commands $road] {
                    set c [string trim $c]
                    if {[string match {xschem select instance *} $c]} { lappend sel [lindex $c 3] }
                    if {[string match {# not replayed:*} $c]} { lappend com $c }
                }
                set dir [file join $::scratch replay2_$tag] ; file mkdir $dir
                set fd [open [file join $dir road.log] w] ; puts $fd "# xschem action log" ; puts -nonewline $fd $road ; close $fd
                set fd [open [file join $dir child.tcl] w]
                puts $fd [string map [list @DEFS@ [file join $::scratch library.defs] @BENCH@ $::bench @LOG@ [file join $dir road.log] @REP@ [file join $dir report.txt]] {
set ::autosave_backup 0
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load {@BENCH@}
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2226_child_echo }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line }
set r [replay_action_log_run {@LOG@}]
set v {} ; for {set i 5} {$i < 13} {incr i} { lappend v [xschem getprop instance $i value] }
set fd [open {@REP@} w] ; puts $fd [list $r $v] ; close $fd
set fd [open "@REP@.said" w] ; foreach l [lrange $::said end-3 end] { puts $fd [string range $l 0 300] } ; close $fd
xschem set modified 0
exit 0
}]
                close $fd
                set st 0
                if {[catch {exec timeout 60 [info nameofexecutable] --pipe -q --nolog --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
                    set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
                }
                set rep {} ; catch {set fd [open [file join $dir report.txt] r] ; set rep [string trim [read $fd]] ; close $fd}
                for {set k 0} {$k < 3 && [vals2] ne $::START2} {incr k} { xschem undo }
                xschem unselect_all
                ## (what the second xschem said, where its door did not answer 1: for the reader of a red row)
                set why {}
                if {[lindex $rep 0] ne {1}} {
                    catch {set fd [open [file join $dir report.txt.said] r] ; set why [string trim [read $fd]] ; close $fd}
                }
                set why [string map [list \n { / } \r {}] $why]
                return [list $asked $ses [lsort $sel] $com $st $rep $why]
            }
            proc NOTR {what} { return "# not replayed: the selection the form put back (2 devices): $what is not found again by its name" }
            check "T2226-L6 the fixture of these roads, read from the sheet: two devices named R9, one with no name, one named 7, R\[1:0\], `R 2`, R6, R7" \
                $names2 [list R9 R9 {} 7 {R[1:0]} {R 2} R6 R7]
            set t [road2 twin 300 800]
            check "T2226-L7 TWO XSCHEM, a TWIN NAME: the SECOND device named R9 and R6 selected, a value typed, a press on the capacitor, Cancel, OK: the session writes that second R9 and R6. The log holds NO `xschem select instance` line of the restore and ONE comment that names the device not found again by its name; the fresh xschem given the log writes NOTHING (it wrote the FIRST R9, which the session never touched)" \
                $t [list 1 {1k 9k 3k 4k 5k 6k 9k 8k} {} [list [NOTR R9]] 0 [list 1 $::START2] {}]
            set t [road2 digit 900 800]
            check "T2226-L8 TWO XSCHEM, a NAME OF DIGITS: the device named 7 and R6: the same: no line, one comment, the replay writes nothing (it wrote the device that is the eighth of the sheet's list)" \
                $t [list 1 {1k 2k 3k 9k 5k 6k 9k 8k} {} [list [NOTR 7]] 0 [list 1 $::START2] {}]
            set t [road2 noname 600 800]
            check "T2226-L9 TWO XSCHEM, a device with NO NAME and R6: no line at all (not R6's alone: never a part of the set), one comment, the replay writes nothing" \
                $t [list 1 {1k 2k 9k 4k 5k 6k 9k 8k} {} [list [NOTR {a device with no name}]] 0 [list 1 $::START2] {}]
            set t [road2 bracket 0 1200]
            check "T2226-L10 TWO XSCHEM, as it was: the device named R\[1:0\] and R6: both lines are written, no comment, and the replay ends as the session did" \
                $t [list 1 {1k 2k 3k 4k 9k 6k 9k 8k} [list R6 {R[1:0]}] {} 0 [list 1 {1k 2k 3k 4k 9k 6k 9k 8k}] {}]
            set t [road2 blank 300 1200]
            check "T2226-L11 TWO XSCHEM, as it was: the device named `R 2` and R6: both lines, no comment, the replay ends as the session did" \
                $t [list 1 {1k 2k 3k 4k 5k 9k 9k 8k} [list {R 2} R6] {} 0 [list 1 {1k 2k 3k 4k 5k 9k 9k 8k}] {}]
            xschem unselect_all
        }
    }
    close_form
    set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
    xschem unselect_all
} else {
    puts "skip: T2226-A1 T2226-A2 T2226-A3 T2226-B1 T2226-B2 T2226-B3 T2226-B3b T2226-B4 T2226-B5 T2226-B6 T2226-L1 T2226-L2 T2226-L3 T2226-L4 T2226-L5 T2226-L6 T2226-L7 T2226-L8 T2226-L9 T2226-L10 T2226-L11 the property form needs a display"
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
