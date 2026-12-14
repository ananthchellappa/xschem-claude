# test_yes_writes_named_device_2281.tcl -- issue 2281 (doc/claude/issues/2281-*.md):
#
#   `Yes` AT `Apply your changes to <name> before switching?` WRITES INTO THE DEVICE THE
#   QUESTION NAMES. With Edit Properties up, `Apply to` on `All Selected` and something
#   typed, a press on another device (or on the empty sheet) asks that question. Its Yes
#   wrote the selection as the press had left it: the device just pressed had the typed
#   value and the device the question named had not. Now that Yes writes the named device
#   and no other; then the form goes over as before. No and Cancel are as they were, and so
#   is the Yes asked at Prev or Next (the selection is what the form took: it writes as
#   Apply does).
#
#   WHAT THAT YES LEFT, AND WHAT THE BOX SAYS. Where that Yes leaves devices unwritten that
#   were selected with the named one when the edit was typed, ONE SENTENCE names the written
#   device and says how many were left as they were (the Command window and the form's
#   line); nothing is said where no other was selected. Where the Yes writes MORE than one
#   device (Prev and Next under `All Selected`, every door under `All (same symbol)`) the
#   box says how many devices and by which setting; where it writes one, it names the device
#   it will write. After the Yes at a press on the empty sheet the keyboard is in the field
#   it was in.
#
#   Z*  both arms: the mark of a selection change is taken by the one call it was set for;
#       the command the Yes now gives (the engine's part, as before)
#   Y*  the form (a display): every state the box is asked in and each of its wordings
#       (the shown device's name, or `this instance` for a device with no name; a count
#       and the setting where the Yes writes more than one): one device selected, several,
#       a Shift-press, a press on a selected device, a device of another cell, the empty
#       sheet; one key further on; No, Cancel; Prev and Next; the other two settings; the
#       sentence for the devices left as they were, and where it is not said; the keyboard
#   R*  the user's case by a hand's presses on the sheet, and a rectangle (a display)
#   L*  the session log (with --logdir): the Yes writes one line that names its device, and
#       the log given to a fresh xschem ends where the session ended
#
# NO ROW MAKES A NETLIST AND NO ROW SAVES A SHEET. Seen red on the code before the change:
# doc/claude/left_1915_batch/receipts/R14-F-fix.md.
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
# (the rows of group R work a press out from the zoom: the window's size is set here, before
# the first sheet, so that the size another suite left does not move them)
if {$GUI} { catch {wm geometry . 900x600+20+20} ; update }
set scratch [test_scratch yes_named_2281]
set repo [file normalize [file join [file dirname [info script]] .. ..]]

# THE FIXTURE: one bench of four resistors, one capacitor and a resistor with no name, of the
# tree's own devices.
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
puts $fp "C {devices/res.sym} 0 0 0 0 {name=RA value=1k}"
puts $fp "C {devices/res.sym} 300 0 0 0 {name=RB value=2k}"
puts $fp "C {devices/res.sym} 600 0 0 0 {name=RC value=3k}"
puts $fp "C {devices/res.sym} 900 0 0 0 {name=RD value=4k}"
puts $fp "C {devices/capa.sym} 0 400 0 0 {name=CX value=1p}"
puts $fp "C {devices/res.sym} 300 400 0 0 {value=5k}"
close $fp

set ::told {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2281_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2281_real_echo]]} { catch {::s2281_real_echo $line $tag} }
    return
}
# what the Command window was told by the form itself (with the session log on it is told
# every logged command too: those are not counted)
proc said {} { set n {} ; foreach t $::told { if {[string match {Edit properties:*} $t]} { lappend n $t } } ; return $n }
# the six values, in the file's order: RA RB RC RD CX and the resistor with no name
proc vals {} { set r {} ; for {set i 0} {$i < 6} {incr i} { lappend r [pcall xschem getprop instance $i value] } ; return $r }
proc clear_line {} { set ::told {} ; catch {xschem statusmsg { }} }
proc sel {args} { xschem unselect_all ; foreach i $args { xschem select instance $i } ; xschem get lastsel }
proc idof {name} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { if {[xschem getprop instance $i name] eq $name} { return [xschem instance_id $i] } }
    return -1
}
# the names of what is selected (a device with no name reads `-`)
proc selnames {} {
    set r {}
    foreach o [xschem objects -type instance -selected] {
        catch { set nm [xschem getprop instance [xschem instance_index [dict get $o id]] name] ; lappend r [expr {$nm eq {} ? {-} : $nm}] }
    }
    return [lsort $r]
}
set START {1k 2k 3k 4k 1p 5k}
proc Q {nm} { return "Apply your changes to $nm before switching?" }
# the box where its Yes writes more than one device: <n> selected devices; all <n> of the symbol
proc QS {n} { return "Apply your changes to $n selected devices (Apply to: All Selected) before switching?" }
proc QA {n} { return "Apply your changes to all $n devices of this symbol (Apply to: All (same symbol)) before switching?" }
# the sentence for the devices that Yes left as they were: the form's line, the Command window
proc LEFT {n} { return [expr {$n == 1 ? {1 other device that was selected was left as it was} : "$n other devices that were selected were left as they were"}] }
proc ALONE {nm n} { return "Written to $nm alone, the device the question named: [LEFT $n]" }
proc ALONE_CIW {nm n} { return "Edit properties: the changes were written to $nm alone, the device the question named: [LEFT $n]." }

pcall xschem load $bench

group Z {
    set ::z_ran 0
    set ::slickprop::selmoved 1
    set r [pcall slickprop::maybe_apply_then {set ::z_ran 1} {}]
    set left {} ; catch {set left $::slickprop::selmoved}
    check "F2281-Z1 with no form up the question's proc runs what it was given and raises nothing (no window is asked for), and the mark that a selection change sets for it is taken by that one call: a later Prev or Next does not find it" \
        [list [string match raised:* $r] $::z_ran $left] {0 1 0}
    sel RA RB RC
    set old [xschem getprop instance RA]
    set did [pcall xschem apply_properties current [idof RA] [xschem subst_tok $old value 9k] $old 1]
    set after [vals]
    pcall xschem undo
    xschem unselect_all
    check "F2281-Z2 as before, the engine's part: the command that Yes now gives (`xschem apply_properties current <the named device> ...`) with three resistors selected writes the one it names and no other; one undo gives it back" \
        [list $did $after [vals]] [list 1 {9k 2k 3k 4k 1p 5k} $START]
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
    proc dirty {} { set d {} ; catch {set d [slickprop::is_dirty]} ; return $d }
    ## the form on the device <nm> of the selected ones (Prev or Next until it is shown), nothing typed
    proc show {nm} {
        for {set k 0} {$k < 8 && [shown] ne $nm} {incr k} {
            set i [lsearch -exact $::slickprop::nav(ids) [idof $nm]]
            slickprop::nav [expr {$i > $::slickprop::nav(pos) ? 1 : -1}] ; settle
        }
        f_stable
        return [shown]
    }
    ## the presses of a hand, as the editor leaves them and tells the form: a press on a
    ## device (it alone is selected), a Shift-press (it is added), a press on the empty sheet
    proc press_dev {i} { xschem unselect_all ; xschem select instance $i ; xschem get lastsel ; catch {slickprop::on_selection_changed} ; settle ; f_stable }
    proc shift_press {i} { xschem select instance $i ; xschem get lastsel ; catch {slickprop::on_selection_changed} ; settle ; f_stable }
    proc click_empty {} { xschem unselect_all ; xschem get lastsel ; catch {slickprop::on_selection_changed} ; settle ; f_stable }
    ## the question is answered by the row; what it asked is kept
    set ::boxes {} ; set ::box_answer cancel
    rename ::tk_messageBox ::s2281_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return $::box_answer }
    proc asked {} { set r {} ; foreach b $::boxes { catch {lappend r [dict get $b -message]} } ; return $r }
    ## the buttons of the boxes asked (the question keeps its three)
    proc asked_types {} { set r {} ; foreach b $::boxes { catch {lappend r [dict get $b -type]} } ; return [lsort -unique $r] }
    ## 1 where the keyboard is in the field <tok> of the form as it stands now
    proc kbd_in {tok} { set e {} ; catch {set e [ent $tok]} ; return [expr {$e ne {} && [focus] eq $e}] }
    proc logged_commands {text} {
        set out {} ; set cmd {}
        foreach l [split $text \n] {
            append cmd [expr {$cmd eq {} ? {} : "\n"}] $l
            if {[info complete $cmd]} { if {[string trim $cmd] ne {}} { lappend out $cmd } ; set cmd {} }
        }
        return $out
    }
    proc lines_since {n0} {
        set fd [open $::LOGF r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
        set r {} ; foreach c [logged_commands $t] { if {![string match {#*} [string trim $c]]} { lappend r $c } }
        return $r
    }
    proc undo_to_start {} { for {set k 0} {$k < 4 && [vals] ne $::START} {incr k} { xschem undo } ; return $k }
    set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
    set haslog [expr {$LOGF ne {} && [file exists $LOGF]}]
    set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
    unset -nocomplain ::slickprop_geometry

    group Y {
        ## Y1 THE USER'S CASE
        set up [form_on RA RB] ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        click_empty
        set kb [type_into value 9k]
        set ::boxes {} ; set ::box_answer yes
        clear_line
        set nY 0 ; if {$haslog} { catch {xschem log_action {# s2281 mark Y1}} ; set nY [file size $LOGF] }
        press_dev RD
        set a [list $up $on $kb [asked] [vals] [winfo exists .dialog] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [said] [fline] [dirty]]
        set lY {} ; if {$haslog} { set lY [lines_since $nY] }
        ## one key further on: OK in the form that went over (nothing typed there), u, the redo
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [winfo exists .dialog] [vals]]
        pcall xschem undo
        set u1 [vals]
        pcall xschem redo
        set r1 [vals]
        pcall xschem undo
        check "F2281-Y1 THE USER'S CASE: Edit Properties up on RA, `Apply to` on All Selected, a press on the empty sheet, a value typed, a press on another device RD. The box asks `Apply your changes to RA before switching?`; Yes writes the value INTO RA and into no other (before: into RD, and RA had not); then the form goes to RD, which alone is selected, with nothing typed in it, and nothing is said" \
            $a [list 1 RA 1 [list [Q RA]] {9k 2k 3k 4k 1p 5k} 1 RD RD {} {} 0]
        check "F2281-Y2 ONE KEY FURTHER ON: OK in the form (now on RD, nothing typed) closes it and writes nothing; one `u` gives RA its value back, the redo writes RA again and no other, `u` gives it back" \
            [list $b $u1 $r1 [vals]] [list [list 0 {9k 2k 3k 4k 1p 5k}] $START {9k 2k 3k 4k 1p 5k} $START]
        if {!$haslog} {
            puts "skip: F2281-L1 the session log is off on this arm (run with --logdir)"
        } else {
            set ap {} ; foreach c $lY { if {[string match {xschem apply_properties *} $c]} { lappend ap $c } }
            set l0 [lindex $ap 0]
            check "F2281-L1 that Yes wrote ONE line into the session log, and the line names its device: `xschem apply_properties current <RA's number> ...` (before: `selected`, which a replay writes into whatever is selected there)" \
                [list [llength $ap] [lindex $l0 2] [expr {[lindex $l0 3] eq [idof RA]}] [xschem get_tok [lindex $l0 4] value]] [list 1 current 1 9k]
        }

        ## Y3 SEVERAL SELECTED, a plain press on a fourth device
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        press_dev RD
        set a [list $on [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [said] [fline]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y3 SEVERAL SELECTED (RA, RB, RC), the form on RA, `Apply to` on All Selected, a value typed, a press on RD: the box has the same wording and names RA alone; Yes writes RA and no other (before: RD alone, the one just pressed), the form goes to RD. RB and RC were selected with RA when the value was typed and are left as they were, and ONE SENTENCE says so, in the Command window and in the form's line (at first: nothing was said). ONE `u` gives it back" \
            [list $a $nu] [list [list RA [list [Q RA]] {9k 2k 3k 4k 1p 5k} RD RD [list [ALONE_CIW RA 2]] [ALONE RA 2]] 1]

        ## Y4 SEVERAL SELECTED, a Shift-press adds a fourth
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        shift_press RD
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [fld value] [dirty] [said] [fline]]
        ## from there the typed value is RA's own: OK has nothing to write and closes
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [winfo exists .dialog] [vals]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y4 SEVERAL SELECTED, a SHIFT-press that adds RD: the box names RA; Yes writes RA and no other (before: all four, RD too). The form stays on RA, which is still selected among the four, its field shows the written value and holds nothing typed. the sentence says RA alone was written and 2 others were left as they were (RB and RC; RD was not selected when the value was typed and is not counted), in the Command window and in the form's line (at first: nothing). OK then closes the form and writes nothing more; ONE `u` gives RA back" \
            [list $a $b $nu] [list [list [list [Q RA]] {9k 2k 3k 4k 1p 5k} RA {RA RB RC RD} 9k 0 [list [ALONE_CIW RA 2]] [ALONE RA 2]] [list 0 {9k 2k 3k 4k 1p 5k}] 1]

        ## Y5 a press on a device of ANOTHER CELL
        form_on RA ; f_stable
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        press_dev CX
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [said] [fline]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y5 a press on a device of ANOTHER CELL (a capacitor): Yes writes RA, the device the question names (before: nothing, and a sentence said what was typed for RA was not kept); the form goes to the capacitor and nothing is said; ONE `u` gives RA back" \
            [list $a $nu] [list [list [list [Q RA]] {9k 2k 3k 4k 1p 5k} CX CX {} {}] 1]

        ## Y6 a press on the EMPTY sheet with something typed
        form_on RA RB ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        set kb6 [type_into value 9k]
        set ::boxes {} ; set ::box_answer yes
        clear_line
        click_empty
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [fld value] [dirty] [said] [fline]]
        set k6 [kbd_in value]
        ## from there OK: the value IS RA's; nothing is written again and the form closes
        clear_line
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [winfo exists .dialog] [vals] [said]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y6 a press on the EMPTY sheet with something typed (RA and RB selected, the form on RA): the box names RA; Yes writes RA and no other (before: nothing, and a sentence said so). Nothing is selected, the form keeps RA and shows the written value as RA's own (nothing typed is left). RB was selected with RA when the value was typed and is left as it was: the sentence says so with `1 other device` (at first: nothing was said). OK from there closes the form, writes nothing again and says nothing; ONE `u` gives RA back (the Yes made one step, the OK none)" \
            [list $a $b $nu] [list [list [list [Q RA]] {9k 2k 3k 4k 1p 5k} RA {} 9k 0 [list [ALONE_CIW RA 1]] [ALONE RA 1]] [list 0 {9k 2k 3k 4k 1p 5k} {}] 1]
        if {!$kb6} {
            puts "skip: F2281-Y6k the keyboard did not reach the field `value` when the value was typed (the window manager did not give it within the row's wait): where it is after the Yes then says nothing about the form"
        } else {
            check "F2281-Y6k after that Yes the fields are shown anew, and the keyboard is in the field it was in (`value`, where the value had been typed); at first it was left in the form's window, in no field" $k6 1
        }

        ## Y7 THE OTHER WORDING: a device with no name
        close_form
        xschem unselect_all ; xschem select instance 5 ; xschem get lastsel
        xschem edit_prop ; settle ; f_stable
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        press_dev RD
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y7 THE BOX'S OTHER WORDING: the form on a device with NO NAME, a value typed, a press on RD: the box asks `Apply your changes to this instance before switching?`; Yes writes that device (the sixth of the sheet) and no other (before: RD); the form goes to RD; ONE `u` gives it back" \
            [list $a $nu] [list [list [list [Q {this instance}]] {1k 2k 3k 4k 1p 9k} RD RD] 1]

        ## WHAT IS AS IT WAS
        form_on RA RB ; f_stable
        show RA
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer no
        press_dev RD
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames]]
        form_on RA RB ; f_stable
        show RA
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer cancel
        press_dev RD
        set b [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [fld value]]
        close_form
        check "F2281-Y8 as before: No writes nothing and the form goes to the device pressed; Cancel writes nothing, the form stays on RA with the typed value and the two resistors are selected again" \
            [list $a $b [vals]] [list [list [list [Q RA]] $START RD RD] [list [list [Q RA]] $START RA {RA RB} 9k] $START]

        form_on RA RB RC ; f_stable
        show RA
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        slickprop::nav 1 ; settle ; f_stable
        set a [list [asked] [asked_types] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [said] [fline]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y9 the question asked at NEXT (the selection is the one the form took): Yes writes as Apply does under All Selected, the three selected resistors, and the form goes to the next: the write is as it was. the box says what that Yes will write, `Apply your changes to 3 selected devices (Apply to: All Selected) before switching?`, with its three buttons (at first it named RA alone and three were written). Nothing is said after it" \
            [list $a $nu] [list [list [list [QS 3]] yesnocancel {9k 9k 9k 4k 1p 5k} RB {RA RB RC} {} {}] 1]

        form_on RA RB ; f_stable
        show RA
        set ::slickprop_apply_scope all
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        press_dev RD
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        close_form
        set nu [undo_to_start]
        form_on RA RB ; f_stable
        show RA
        set ::slickprop_apply_scope current
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        press_dev RD
        set b [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        close_form
        set nu2 [undo_to_start]
        check "F2281-Y10 under the other two settings, a press on RD answered Yes, the writes as they were: `All (same symbol)` writes every device of the symbol on the sheet; `Only Current` writes RA alone. under `All (same symbol)` the box says `Apply your changes to all 5 devices of this symbol (Apply to: All (same symbol)) before switching?` (at first it named RA alone and five were written); under `Only Current` it names RA, as ever" \
            [list $a $nu $b $nu2] [list [list [list [QA 5]] {9k 9k 9k 9k 1p 9k} RD] 1 [list [list [Q RA]] {9k 2k 3k 4k 1p 5k} RD] 1]

        ## the same reload under Only Current: a press on the empty sheet answered Yes, then OK
        form_on RA RB ; f_stable
        show RA
        set ::slickprop_apply_scope current
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        ## (the keyboard is taken out of the field first, onto the form's OK button)
        catch {focus -force .dialog.fb.ok ; f_wait {[focus] eq {.dialog.fb.ok}}}
        click_empty
        set a [list [vals] [fld value] [dirty]]
        set k11 [list [focus] [kbd_in value]]
        set nL 0 ; if {$haslog} { catch {xschem log_action {# s2281 mark Y11}} ; set nL [file size $LOGF] }
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [winfo exists .dialog] [vals]]
        set lL {} ; if {$haslog} { set lL [lines_since $nL] }
        close_form
        set nu [undo_to_start]
        check "F2281-Y11 under Only Current, a press on the empty sheet with something typed, Yes: RA is written, the form keeps RA and its field shows the value as RA's own (nothing typed is left); OK from there closes the form; ONE `u` gives RA back (the OK found no edit to write a second time)" \
            [list $a $b $nu] [list [list {9k 2k 3k 4k 1p 5k} 9k 0] [list 0 {9k 2k 3k 4k 1p 5k}] 1]
        if {!$haslog} {
            puts "skip: F2281-L2 the session log is off on this arm (run with --logdir)"
        } else {
            check "F2281-L2 that OK wrote no line into the session log (the Yes had written the edit; a second line of the same edit would make a replay write it twice)" $lL {}
        }
        check "F2281-Y11k where the keyboard was NOT in a field at that Yes (it was on the form's OK button), it is not put into one" $k11 {.dialog.fb.ok 0}

        ## ---- the other doors of the sentence, and where it is not said
        ## Y12 a press on a device that WAS selected
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        press_dev RB
        set a [list $on [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [selnames] [said] [fline]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y12 a press on a device that WAS SELECTED: RA, RB, RC selected, the form on RA, a value typed, a press on RB: the box names RA; Yes writes RA alone, the form goes to RB; the sentence says RA alone was written and 2 others were left as they were (RB, the one pressed, is one of them), in the Command window and in the form's line (at first: nothing was said). ONE `u` gives RA back" \
            [list $a $nu] [list [list RA [list [Q RA]] {9k 2k 3k 4k 1p 5k} RB RB [list [ALONE_CIW RA 2]] [ALONE RA 2]] 1]

        ## Y13 the sentence counts the devices of the form's cell only, and is not said for others
        form_on RA CX ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        press_dev RD
        set a [list $on [asked] [vals] [selnames] [said] [fline]]
        close_form
        set nu [undo_to_start]
        form_on RA RB CX ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer no
        clear_line
        press_dev RD
        set b [list [asked] [vals] [said] [fline]]
        close_form
        check "F2281-Y13 WHERE NOTHING IS SAID: RA and a capacitor selected (a device of another cell, which an OK under All Selected would not have written either), a press on RD, Yes: RA is written and nothing is said, in the Command window or in the form's line; and with RA, RB and the capacitor selected the answer No writes nothing and says nothing. (Rows Y1, Y5 and Y7 hold the other silent cases: no other device was selected.)" \
            [list $a $nu $b [vals]] [list [list RA [list [Q RA]] {9k 2k 3k 4k 1p 5k} RD {} {}] 1 [list [list [Q RA]] $START {} {}] $START]

        ## ---- the other doors where the box says what it will write
        ## Y14 Prev, the form on the middle one of three
        form_on RA RB RC ; f_stable
        set on [show RB]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        clear_line
        slickprop::nav -1 ; settle ; f_stable
        set a [list $on [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [said]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y14 at PREV: RA, RB, RC selected, the form on RB (the middle one), a value typed, Prev: the box says `Apply your changes to 3 selected devices (Apply to: All Selected) before switching?` (at first: it named RB alone); Yes writes the three, the form goes to RA; ONE `u` gives them back" \
            [list $a $nu] [list [list RB [list [QS 3]] {9k 9k 9k 4k 1p 5k} RA {}] 1]

        ## Y15 the count is the write's: a device selected behind the form; devices of two cells
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        xschem select instance RD ; xschem get lastsel
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav 1 ; settle ; f_stable
        set a [list [asked] [vals]]
        close_form
        set nu [undo_to_start]
        form_on RA RB CX ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav 1 ; settle ; f_stable
        set b [list [asked] [vals]]
        close_form
        set nu2 [undo_to_start]
        check "F2281-Y15 THE COUNT IS THE WRITE'S OWN: with RD selected by a typed command behind the form (three in the form's list, four selected) Next's box says 4 selected devices and Yes writes the four; with RA, RB and a capacitor selected it says 2 selected devices (an OK under All Selected writes the devices of the form's cell) and Yes writes the two. At first both boxes named RA alone" \
            [list $a $nu $b $nu2] [list [list [list [QS 4]] {9k 9k 9k 9k 1p 5k}] 1 [list [list [QS 2]] {9k 9k 3k 4k 1p 5k}] 1]

        ## Y16 where Next's Yes writes ONE device the box names it, as ever
        form_on RA CX ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav 1 ; settle ; f_stable
        set a [list $on [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        close_form
        set nu [undo_to_start]
        check "F2281-Y16 ONE DEVICE WRITTEN, THE SHOWN ONE: RA and a capacitor selected under All Selected, the form on RA, a value typed, Next: the Yes writes RA alone (the one selected device of its cell) and the box names it, `Apply your changes to RA before switching?`; the form goes to the capacitor" \
            [list $a $nu] [list [list RA [list [Q RA]] {9k 2k 3k 4k 1p 5k} CX] 1]

        ## Y17 All (same symbol) at Next and at Prev; No and Cancel at such a box
        form_on RA RB ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope all
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav 1 ; settle ; f_stable
        set a [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        close_form
        set nu [undo_to_start]
        form_on RA RB ; f_stable
        set on [show RB]
        set ::slickprop_apply_scope all
        type_into value 9k
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav -1 ; settle ; f_stable
        set b [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        close_form
        set nu2 [undo_to_start]
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer no
        slickprop::nav 1 ; settle ; f_stable
        set c [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        set ::boxes {} ; set ::box_answer cancel
        slickprop::nav 1 ; settle ; f_stable
        set d [list [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}] [fld value]]
        close_form
        check "F2281-Y17 under `All (same symbol)` at NEXT and at PREV (two selected, five devices of the symbol on the sheet): the box says `Apply your changes to all 5 devices of this symbol (Apply to: All (same symbol)) before switching?` and Yes writes the five (at first: it named the shown device alone); and at a box that says 3 selected devices, No writes nothing and the form goes on, Cancel writes nothing and the form stays with the typed value" \
            [list $a $nu $b $nu2 $c $d [vals]] [list [list [list [QA 5]] {9k 9k 9k 9k 1p 9k} RB] 1 [list [list [QA 5]] {9k 9k 9k 9k 1p 9k} RA] 1 [list [list [QS 3]] $START RB] [list [list [QS 3]] $START RA 9k] $START]

        ## Y18 Next where the ONE selected device of the cell is not the shown one; none selected
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        xschem unselect_all ; xschem select instance RD ; xschem get lastsel
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav 1 ; settle ; f_stable
        set a [list $on [asked] [vals] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        close_form
        set nu [undo_to_start]
        form_on RA RB RC ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        type_into value 9k
        xschem unselect_all ; xschem get lastsel
        set ::boxes {} ; set ::box_answer yes
        slickprop::nav 1 ; settle ; f_stable
        set b [list [asked] [vals]]
        close_form
        check "F2281-Y18 ONE DEVICE WRITTEN THAT IS NOT THE SHOWN ONE: RA, RB, RC selected, the form on RA, a value typed; behind the form the selection is changed by typed commands to RD alone (no press: the form is not told); Next: the box names the device its Yes will write, `Apply your changes to RD before switching?` (it named RA, the shown one, while RD was written); Yes writes RD and no other, the form goes on to RB; ONE `u` gives RD back. With NOTHING selected the same way the box names the shown device, as ever, and nothing is written" \
            [list $a $nu $b [vals]] [list [list RA [list [Q RD]] {1k 2k 3k 9k 1p 5k} RB] 1 [list [list [Q RA]] $START] $START]
        set ::box_answer cancel
        xschem unselect_all
    }
    close_form
    group R {
        ## THE USER'S CASE BY A HAND'S PRESSES ON THE SHEET (the editor's own press and release,
        ## which tell the form), and, with the session log on, THE SESSION'S LOG GIVEN TO A
        ## FRESH XSCHEM: it ends where the session ended.
        proc px {x y} { set z [xschem get zoom] ; return [list [expr {int(($x + [xschem get xorigin]) / $z)}] [expr {int(($y + [xschem get yorigin]) / $z)}]] }
        proc press {x y {state 0}} {
            set d [xschem get top_path].drw ; if {![winfo exists $d]} { set d .drw }
            lassign [px $x $y] a b
            event generate $d <Motion> -x $a -y $b -warp 1 ; settle 2
            after 600 ; settle 2    ;# no double press
            event generate $d <ButtonPress-1> -x $a -y $b -state $state ; settle 2
            event generate $d <ButtonRelease-1> -x $a -y $b -state [expr {$state | 256}] ; settle 3
        }
        close_form
        unset -nocomplain ::slickprop_geometry
        xschem unselect_all ; xschem zoom_full ; settle
        set nR 0 ; if {$haslog} { catch {xschem log_action "# s2281 mark R"} ; set nR [file size $::LOGF] }
        press 0 0 ; press 300 0 1
        set s0 [selnames]
        xschem edit_prop ; settle ; f_stable
        set on {} ; catch {set on [show RA]}
        catch {.dialog.fscope.cb set {All Selected} ; event generate .dialog.fscope.cb <<ComboboxSelected>> ; settle}
        set ::boxes {} ; set ::box_answer yes
        press 750 250
        f_stable
        set s1 [selnames]
        catch {type_into value 6k}
        press 900 0
        f_stable
        set q [asked]
        set on2 {} ; catch {set on2 [shown]}
        set mid [list [vals] [selnames]]
        if {[winfo exists .dialog]} { catch {.dialog.fb.ok invoke} ; settle }
        set up2 [winfo exists .dialog]
        close_form
        set ses [list [vals] [selnames]]
        check "F2281-R1 THE USER'S CASE BY A HAND'S PRESSES: a press on RA and a Shift-press on RB, key q's form (on RA), `Apply to` set to All Selected at the form's own list, a press on the empty sheet (nothing is selected), a value typed, a press on RD: the box asks `Apply your changes to RA before switching?` once; Yes: RA has the value and no other (before: RD), the form shows RD, RD alone is selected; OK there closes the form and writes nothing more" \
            [list $s0 $on $s1 $q $on2 $mid $up2 $ses] \
            [list {RA RB} RA {} [list [Q RA]] RD [list {6k 2k 3k 4k 1p 5k} RD] 0 [list {6k 2k 3k 4k 1p 5k} RD]]
        if {!$haslog} {
            puts "skip: F2281-L3 the session log is off on this arm (run with --logdir)"
        } else {
            ## the road's lines, given to a fresh xschem on the sheet as the file has it
            set fd [open $::LOGF r] ; seek $fd $nR ; set road [read $fd] ; close $fd
            set dir [file join $::scratch replay_yes] ; file mkdir $dir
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
set v {} ; for {set i 0} {$i < 6} {incr i} { lappend v [xschem getprop instance $i value] }
set fd [open {@REP@} w] ; puts $fd [list $r $v] ; close $fd
xschem set modified 0
exit 0
}]
            close $fd
            set st 0
            if {[catch {exec timeout 60 [info nameofexecutable] --pipe -q --nolog --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
                set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
            }
            set rep {} ; catch {set fd [open [file join $dir report.txt] r] ; set rep [string trim [read $fd]] ; close $fd}
            check "F2281-L3 TWO XSCHEM: the log's lines of row R1's session, given to a fresh xschem on the same sheet: the door answers 1 and the sheet there is the session's, the value in RA alone (before: the session wrote RD, the device pressed)" \
                [list $st $rep] [list 0 [list 1 {6k 2k 3k 4k 1p 5k}]]
        }
        undo_to_start
        xschem unselect_all

        ## THE SENTENCE BY A RECTANGLE: the editor's own press, drag and release over RB
        ## and RC, with RA, RB, RC selected and the form on RA
        proc drag {x0 y0 x1 y1} {
            set d [xschem get top_path].drw ; if {![winfo exists $d]} { set d .drw }
            lassign [px $x0 $y0] a b ; lassign [px $x1 $y1] c e
            xschem callback $d 6 $a $b 0 0 0 0 ; xschem callback $d 4 $a $b 0 1 0 0
            foreach f {0.3 0.6 1.0} { xschem callback $d 6 [expr {int($a + ($c - $a) * $f)}] [expr {int($b + ($e - $b) * $f)}] 0 0 0 256 ; update idletasks }
            xschem callback $d 5 $c $e 0 1 0 256 ; settle 3
        }
        close_form
        xschem unselect_all ; xschem zoom_box -200 -250 1100 650 ; settle
        form_on RA RB RC ; f_stable
        set on {} ; catch {set on [show RA]}
        set ::slickprop_apply_scope selected
        catch {type_into value 7k}
        set ::boxes {} ; set ::box_answer yes
        clear_line
        drag 180 -90 720 90
        f_stable
        set a [list $on [asked] [vals] [selnames] [expr {[winfo exists .dialog] ? [shown] : {}}] [said] [fline]]
        close_form
        set nu [undo_to_start]
        check "F2281-R2 BY A RECTANGLE: RA, RB, RC selected, the form on RA, `Apply to` on All Selected, a value typed, a rectangle dragged over RB and RC (the editor's own press, drag and release): the box names RA once; Yes writes RA alone (before this issue: RB and RC, the ones in the rectangle); RB and RC are selected and the form goes to RB; the sentence says RA alone was written and 2 others were left as they were, in the Command window and in the form's line (at first: nothing was said). ONE `u` gives RA back" \
            [list $a $nu] [list [list RA [list [Q RA]] {7k 2k 3k 4k 1p 5k} {RB RC} RB [list [ALONE_CIW RA 2]] [ALONE RA 2]] 1]
        xschem unselect_all
    }
    close_form
    set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
    xschem unselect_all
    rename ::tk_messageBox {} ; rename ::s2281_real_box ::tk_messageBox
} else {
    puts "skip: F2281-Y1 F2281-Y2 F2281-Y3 F2281-Y4 F2281-Y5 F2281-Y6 F2281-Y6k F2281-Y7 F2281-Y8 F2281-Y9 F2281-Y10 F2281-Y11 F2281-Y11k F2281-Y12 F2281-Y13 F2281-Y14 F2281-Y15 F2281-Y16 F2281-Y17 F2281-Y18 F2281-R1 F2281-R2 F2281-L1 F2281-L2 F2281-L3 the property form needs a display"
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
