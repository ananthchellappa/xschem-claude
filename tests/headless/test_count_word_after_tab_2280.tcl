# test_count_word_after_tab_2280.tcl -- issue 2280 (doc/claude/issues/2280-*.md):
#
#   A WORD TYPED AS A COUNT, THE FIELD LEFT WITH TAB, THEN OK: EACH DEVICE KEEPS ITS OWN
#   COUNT. In Edit Properties with `Apply to` on several devices and the form on a device
#   whose count is above the limit, a word typed as the count and the field left (Tab, a
#   click into another field) had the limit put into the field by the check at the loss of
#   focus, and OK wrote that number into every device of the scope: counts of 2, 3 and 7
#   became 1000. Now the write hands the engine the word that was typed, as it does when OK
#   is pressed with the keyboard still in the field, and each device is put back to its own
#   count (issue 2201). What the check reads, puts into the field and says is as it was.
#
#   Z*  both arms: the note and the string the write hands over, asked directly; the engine
#       given that string (issue 2201's part, as before)
#   F*  the form (a display): the user's case with OK, with Apply, with a click into another
#       field and Return, with the question's Yes at Next, under `All (same symbol)`; what
#       is as it was (the shown device inside the limit, a number typed, the field typed in
#       again, `Only Current`); one key further on (u, the redo)
#   L*  the session log (with --logdir): the OK's line holds the word and, given again,
#       ends where the session ended; the whole road by real presses, its log given to
#       a fresh xschem
#
# NO ROW MAKES A NETLIST AND NO ROW SAVES A SHEET. Seen red on the code before the change:
# doc/claude/left_1915_batch/receipts/R14-F-fix.md, `## Part 2`.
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
set scratch [test_scratch count_word_tab_2280]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
set LIB [file join $repo sky130A xschem_libs sky130_fd_pr]

# THE FIXTURE (issue 2201's): a library of its own with one bench of five sky130 resistors,
# whose counts are 2, 3, 5000 (written before the ceiling was), 7 and 1000, and a plain one.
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
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::s2280_real_echo }
proc ::ciw_echo {line {tag {}}} {
    lappend ::told $line
    if {[llength [info commands ::s2280_real_echo]]} { catch {::s2280_real_echo $line $tag} }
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
set ALL1000 {1000 1000 1000 1000 1000}

if {!$have_res} {
    puts "skip: F2280-Z1 F2280-Z2 F2280-Z3 F2280-F1 to F2280-F11 F2280-L1 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench
uplevel #0 [list source [file join $LIB sky130_limits.tcl]]
uplevel #0 [list source [file join $LIB sky130_res.tcl]]

group Z {
    # the note and the string the write hands over, with a stand-in for the form's one field:
    # the field holds 1000 where the device holds 5000 (what the check at a loss of focus
    # leaves of a word typed there)
    set ::z_field 1000
    proc ::z_entry {args} { return $::z_field }
    namespace eval ::slickprop {}
    catch {array unset ::slickprop::cur}
    array set ::slickprop::cur [list tokens ns entry,ns ::z_entry placeholder,ns 0 loaded,ns 5000 orig {name=RC ns=5000}]
    set a [pcall slickprop::result]
    set b0 [pcall slickprop::result_typed]
    set n1 [pcall slickprop::word_note ns abc 1000 {the limits' sentence}]
    set b1 [pcall slickprop::result_typed]
    set c [pcall slickprop::result]
    check "F2280-Z1 the string the write hands over (slickprop::result_typed): with no note it is the form's own (ns=1000); once the check has noted that 1000 stands there in place of the typed word `abc`, it holds the word, and the form's own string is as it was" \
        [list [xschem get_tok $a ns] [xschem get_tok $b0 ns] [string match raised:* $n1] [xschem get_tok $b1 ns] [xschem get_tok $c ns]] {1000 1000 0 abc 1000}
    # the field typed in again: the note goes at the first key that leaves another value
    set ::z_field 999
    pcall slickprop::update_dirty ns
    set d [pcall slickprop::result_typed]
    set ::z_field 1000
    set e [pcall slickprop::result_typed]
    # a NUMBER the limits corrected is no word: no note (the fourth word is empty)
    pcall slickprop::word_note ns 5000 1000 {}
    set f [pcall slickprop::result_typed]
    check "F2280-Z2 the note goes when the field is typed in again (999: that number is handed over, and 1000 typed after it too), and no note is made for a NUMBER the limits corrected (5000 made 1000 goes over as 1000)" \
        [list [xschem get_tok $d ns] [xschem get_tok $e ns] [info exists ::slickprop::cur(word,ns)] [xschem get_tok $f ns]] {999 1000 0 1000}
    catch {array unset ::slickprop::cur}
    rename ::z_entry {}

    # the engine given that string (issue 2201 built this part; as before): the form on RC
    sel RA RB RC RD RE
    set old [xschem getprop instance RC]
    clear_line
    set did [pcall xschem apply_properties selected [idof RC] [xschem subst_tok $old ns abc] $old 1]
    set after [counts]
    set w [warnings]
    pcall xschem undo
    xschem unselect_all
    check "F2280-Z3 as before (issue 2201): the engine given the word for five selected resistors, the form's device the one with 5000, leaves each its own count (that one comes to the ceiling), tells each once, and one undo gives all five back" \
        [list $did $after $w [counts]] \
        [list 1 $OWN [list [W RA abc 2] [W RB abc 3] [W RC abc 1000] [W RD abc 7] [W RE abc 1000]] $START]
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
    proc fld {tok} { set r {} ; catch {set r [[ent $tok] get]} ; return $r }
    # the field left with Tab; waits (with a bound) for what the check at the loss of focus
    # puts into it. Answers what the field then holds
    proc tab_out {tok want} {
        set ::f_e [ent $tok] ; set ::f_want $want
        tk::TabToWindow [tk_focusNext $::f_e]
        f_wait {[focus] ne $::f_e && [$::f_e get] eq $::f_want}
        f_stable
        return [fld $tok]
    }
    proc fline {} { if {![winfo exists .dialog.flim] || ![winfo ismapped .dialog.flim]} { return {} } ; return [.dialog.flim cget -text] }
    proc shown {} { return [lindex [.dialog.hdr cget -text] 0] }
    ## the form on the device <nm> of the selected ones (Prev or Next until it is shown), nothing typed
    proc show {nm} {
        for {set k 0} {$k < 8 && [shown] ne $nm} {incr k} {
            set i [lsearch -exact $::slickprop::nav(ids) [idof $nm]]
            slickprop::nav [expr {$i > $::slickprop::nav(pos) ? 1 : -1}] ; settle
        }
        f_stable
        return [shown]
    }
    # the commands of a piece of the session log, each whole (a property text has line ends in it)
    proc logged_commands {text} {
        set out {} ; set cmd {}
        foreach l [split $text \n] {
            append cmd [expr {$cmd eq {} ? {} : "\n"}] $l
            if {[info complete $cmd]} { if {[string trim $cmd] ne {}} { lappend out $cmd } ; set cmd {} }
        }
        return $out
    }
    ## the question `Apply your changes ... before switching?` is answered by the row
    set ::boxes {} ; set ::box_answer cancel
    rename ::tk_messageBox ::s2280_real_box
    proc ::tk_messageBox {args} { lappend ::boxes $args ; return $::box_answer }
    set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
    set haslog [expr {$LOGF ne {} && [file exists $LOGF]}]
    set TABSAID "In the form: [SL RC abc 1000]"

    group F {
        unset -nocomplain ::slickprop_geometry
        set scope0 {} ; catch {set scope0 $::slickprop_apply_scope}
        set up [form_on RA RB RC RD RE] ; f_stable
        set on [show RC]
        set ::slickprop_apply_scope selected
        if {$haslog} { catch {xschem log_action {# s2280 mark}} ; set n0 [file size $LOGF] }
        clear_line
        set kb [type_into ns abc]
        set tabbed [tab_out ns 1000]
        set t [list $up $on $kb $tabbed [counts] [warnings] [fline] [sline]]
        clear_line
        .dialog.fb.ok invoke
        settle ; f_stable
        set fl [split [fline] \n]
        set a [list [counts] [warnings] [winfo exists .dialog] [lindex $fl 0] [lindex $fl end] [sline] [fld ns]]
        catch {.dialog.fb.ok invoke} ; settle
        set b [list [winfo exists .dialog] [llength [warnings]] [counts]]
        set added {}
        if {$haslog} { set fd [open $LOGF r] ; seek $fd $n0 ; set added [logged_commands [read $fd]] ; close $fd }
        close_form
        pcall xschem undo
        set u1 [counts]
        pcall xschem redo
        set r1 [counts]
        pcall xschem undo
        check "F2280-F1 THE USER'S CASE: key q on five selected resistors (counts 2, 3, 5000, 7, 1000), the form on the one with 5000, `Apply to` on All Selected, `abc` typed into ns, the field left with Tab: as before, the check puts 1000 into the field and says one sentence about the shown device, in the Command window, the form's line and the status line, and nothing is on the sheet" \
            $t [list 1 RC 1 1000 $START [list [W RC abc 1000]] $TABSAID $TABSAID]
        check "F2280-F2 then OK: EACH DEVICE KEEPS ITS OWN COUNT (2, 3, 7 and 1000 as they were, the 5000 at the ceiling); before, all five had 1000. Each is told once with its own count, as at an OK with the keyboard still in the field (issue 2201): the form stays up, its line begins with the sentence of the device it shows and ends by counting the three it has no room for, the status line counts the other four, the field shows 1000" \
            $a [list $OWN [list [W RA abc 2] [W RB abc 3] [W RC abc 1000] [W RD abc 7] [W RE abc 1000]] 1 [SL RC abc 1000] {and 3 more: see the Command window} "[SL RC abc 1000] (+4 more)" 1000]
        check "F2280-F3 ONE KEY FURTHER ON: a second OK closes the form, writes nothing and says nothing more; one `u` gives all five back, the redo makes each its own count again, `u` gives them back" \
            [list $b $u1 $r1 [counts]] [list [list 0 5 $OWN] $START $OWN $START]

        form_on RA RB RC RD RE ; f_stable
        show RC
        set ::slickprop_apply_scope selected
        type_into ns abc
        tab_out ns 1000
        clear_line
        .dialog.fb.apply invoke
        settle ; f_stable
        set a [list [counts] [llength [warnings]] [winfo exists .dialog] [fld ns]]
        close_form
        pcall xschem undo
        check "F2280-F4 the same with Apply after the Tab: each device keeps its own count, five warnings, the form stays; one `u` gives all five back" \
            [list $a [counts]] [list [list $OWN 5 1 1000] $START]

        form_on RA RB RC RD RE ; f_stable
        show RC
        set ::slickprop_apply_scope selected
        type_into ns abc
        ## the field left by a click into another field, and Return there (Return is the form's OK)
        set ::f_m [ent mult]
        focus -force $::f_m
        f_wait {[focus] eq $::f_m && [[ent ns] get] eq {1000}}
        f_stable
        set left [fld ns]
        clear_line
        event generate $::f_m <Return>
        settle ; f_stable
        set a [list $left [counts] [llength [warnings]] [winfo exists .dialog]]
        close_form
        pcall xschem undo
        check "F2280-F5 the field left by a click into ANOTHER FIELD (the check puts 1000 there the same way), then Return in that field: each device keeps its own count, five warnings, the form stays; one `u` gives all five back" \
            [list $a [counts]] [list [list 1000 $OWN 5 1] $START]

        form_on RA RB RC RD RE ; f_stable
        show RC
        set ::slickprop_apply_scope selected
        type_into ns abc
        tab_out ns 1000
        set ::boxes {} ; set ::box_answer yes
        clear_line
        slickprop::nav 1 ; settle ; f_stable
        set msg {} ; catch {set msg [dict get [lindex $::boxes 0] -message]}
        set a [list [llength $::boxes] $msg [counts] [llength [warnings]] [expr {[winfo exists .dialog] ? [shown] : {}}]]
        set ::box_answer cancel
        close_form
        pcall xschem undo
        check "F2280-F6 the same write from the question: after the Tab, Next, and Yes at the box (asked at Next, that Yes writes as Apply does; since issue 2281 the box says what it will write, `Apply your changes to 5 selected devices (Apply to: All Selected) before switching?`, where it named RC alone): each device keeps its own count, five warnings, the form goes on to the next device; one `u` gives all five back" \
            [list $a [counts]] [list [list 1 {Apply your changes to 5 selected devices (Apply to: All Selected) before switching?} $OWN 5 RD] $START]

        form_on RC ; f_stable
        set ::slickprop_apply_scope all
        type_into ns abc
        tab_out ns 1000
        clear_line
        .dialog.fb.ok invoke
        settle ; f_stable
        set a [list [counts] [llength [warnings]] [winfo exists .dialog] [pcall xschem getprop instance R9 ns]]
        close_form
        pcall xschem undo
        check "F2280-F7 `Apply to` on All (same symbol), the form on the resistor with 5000 alone selected, `abc`, Tab, OK: the same write over every device of the symbol on the sheet, and each keeps its own count (before, all five had 1000); the plain resistor of another symbol is not touched; one `u` gives all five back" \
            [list $a [counts]] [list [list $OWN 5 1 {}] $START]

        ## WHAT IS AS IT WAS
        form_on RA RB RC RD RE ; f_stable
        set on [show RA]
        set ::slickprop_apply_scope selected
        clear_line
        type_into ns abc
        set tabbed [tab_out ns 2]
        set said1 [warnings]
        clear_line
        .dialog.fb.ok invoke
        settle
        set a [list $on $tabbed $said1 [counts] [llength [warnings]] [winfo exists .dialog]]
        close_form
        check "F2280-F8 as before: the form on a device INSIDE the limit (2), `abc`, Tab: the field goes back to 2, said once; OK then writes nothing, says nothing and closes the form: every device has what it had (the 5000 too)" \
            $a [list RA 2 [list [W RA abc 2]] $START 0 0]

        form_on RA RB RC RD RE ; f_stable
        show RA
        set ::slickprop_apply_scope selected
        type_into ns 5000
        set tabbed [tab_out ns 1000]
        clear_line
        .dialog.fb.ok invoke
        settle
        set a [list $tabbed [counts] [winfo exists .dialog]]
        close_form
        pcall xschem undo
        set u1 [counts]
        form_on RA RB RC RD RE ; f_stable
        show RC
        set ::slickprop_apply_scope selected
        type_into ns abc
        tab_out ns 1000
        type_into ns 999
        tab_out ns 999
        clear_line
        .dialog.fb.ok invoke
        settle
        set b [list [counts] [llength [warnings]] [winfo exists .dialog]]
        close_form
        pcall xschem undo
        check "F2280-F9 as before, a NUMBER goes to every selected device: 5000 typed and the field left (the check makes it 1000), OK: all five have 1000. And after a word and Tab, the field typed in AGAIN with a number (999), OK: all five have 999, nothing is said and the form closes" \
            [list $a $u1 $b [counts]] [list [list 1000 $ALL1000 0] $START [list {999 999 999 999 999} 0 0] $START]

        form_on RC ; f_stable
        set ::slickprop_apply_scope current
        type_into ns abc
        tab_out ns 1000
        clear_line
        .dialog.fb.ok invoke
        settle
        set a [list [counts] [llength [warnings]] [winfo exists .dialog]]
        close_form
        pcall xschem undo
        check "F2280-F10 as before under Only Current: `abc`, Tab, OK on the resistor with 5000: that one has 1000 (its own count held to the limit), no other is touched, nothing more is said at the OK and the form closes" \
            [list $a [counts]] [list [list $OWN 0 0] $START]
        set ::slickprop_apply_scope [expr {$scope0 ne {} ? $scope0 : {current}}]
        xschem unselect_all

        if {!$haslog} {
            puts "skip: F2280-L1 the session log is off on this arm (run with --logdir)"
        } else {
            set lines {} ; foreach l $added { if {[string match {xschem apply_properties *} $l]} { lappend lines $l } }
            set word {} ; catch {set word [xschem get_tok [lindex [lindex $lines 0] 4] ns]}
            sel RA RB RC RD RE
            set did {} ; if {[llength $lines] == 1} { set did [pcall uplevel #0 [lindex $lines 0]] }
            set again [counts]
            pcall xschem undo
            xschem unselect_all
            check "F2280-L1 the OK of F2 wrote ONE line into the session log (the Tab and the second OK none), and the line holds the WORD that was typed, not the number the check put into the field; given again with the five selected it ends where the session ended: each device its own count" \
                [list [llength $lines] $word $did $again [counts]] [list 1 abc 1 $OWN $START]
        }
    }
    close_form
    if {!$haslog} {
        puts "skip: F2280-L2 the session log is off on this arm (run with --logdir)"
    } else {
        group R {
            ## THE SESSION'S LOG GIVEN TO A FRESH XSCHEM ENDS WHERE THE SESSION ENDED. Real
            ## presses on the sheet, so that the log holds the selection the way a session's
            ## does (the place of each press).
            proc px {x y} { set z [xschem get zoom] ; return [list [expr {int(($x + [xschem get xorigin]) / $z)}] [expr {int(($y + [xschem get yorigin]) / $z)}]] }
            proc press {x y {state 0}} {
                set d [xschem get top_path].drw ; if {![winfo exists $d]} { set d .drw }
                lassign [px $x $y] a b
                event generate $d <Motion> -x $a -y $b -warp 1 ; settle 2
                after 600 ; settle 2    ;# no double press
                event generate $d <ButtonPress-1> -x $a -y $b -state $state ; settle 2
                event generate $d <ButtonRelease-1> -x $a -y $b -state [expr {$state | 256}] ; settle 3
            }
            unset -nocomplain ::slickprop_geometry
            xschem unselect_all ; xschem zoom_full ; settle
            catch {xschem log_action "# s2280 mark R"} ; set nR [file size $LOGF]
            press 0 0 ; foreach x {300 600 900 1200} { press $x 0 1 }
            set s0 [xschem get lastsel]
            xschem edit_prop ; settle ; f_stable
            set on {} ; catch {set on [show RC]}
            catch {.dialog.fscope.cb set {All Selected} ; event generate .dialog.fscope.cb <<ComboboxSelected>> ; settle}
            set tabbed {}
            catch { type_into ns abc ; set tabbed [tab_out ns 1000] }
            catch {.dialog.fb.ok invoke} ; settle ; f_stable
            catch {.dialog.fb.ok invoke} ; settle
            close_form
            set ses [counts]
            ## the road's lines, given to a fresh xschem on the sheet as the file has it
            set fd [open $LOGF r] ; seek $fd $nR ; set road [read $fd] ; close $fd
            set dir [file join $scratch replay_tab] ; file mkdir $dir
            set fd [open [file join $dir road.log] w] ; puts $fd "# xschem action log" ; puts -nonewline $fd $road ; close $fd
            set fd [open [file join $dir child.tcl] w]
            puts $fd [string map [list @DEFS@ [file join $scratch library.defs] @BENCH@ $bench @LIB@ $LIB @LOG@ [file join $dir road.log] @REP@ [file join $dir report.txt]] {
set ::autosave_backup 0
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {@DEFS@}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
xschem load {@BENCH@}
uplevel #0 [list source [file join {@LIB@} sky130_limits.tcl]]
uplevel #0 [list source [file join {@LIB@} sky130_res.tcl]]
set r [replay_action_log_run {@LOG@}]
set v {} ; foreach i {RA RB RC RD RE} { lappend v [xschem getprop instance $i ns] }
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
            for {set k 0} {$k < 3 && [counts] ne $START} {incr k} { xschem undo }
            xschem unselect_all
            check "F2280-L2 TWO XSCHEM, real presses: a session presses the first resistor and Shift-presses the other four, opens the form, goes to the one with 5000, sets `Apply to` to All Selected at the form's own list, types `abc` into ns, leaves the field with Tab (1000 stands in it) and presses OK twice. The session ends with each device's own count; its log's lines given to a fresh xschem on the same sheet: the door answers 1 and the counts there are the session's (before: 1000 in all five, in the session and in the replay)" \
                [list $s0 $on $tabbed $ses $st $rep] [list 5 RC 1000 $OWN 0 [list 1 $OWN]]
        }
    }
    close_form
    rename ::tk_messageBox {} ; rename ::s2280_real_box ::tk_messageBox
} else {
    puts "skip: F2280-F1 F2280-F2 F2280-F3 F2280-F4 F2280-F5 F2280-F6 F2280-F7 F2280-F8 F2280-F9 F2280-F10 F2280-L1 F2280-L2 the property form needs a display"
}
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
