# tests/headless/wave_xy_lib.tcl -- the shared fixture of the four suites about
# the Waveform Viewer's X and Y windows (issues 2082 to 2085):
#   test_wave_sharedx_user_strip_2082.tcl   test_wave_typed_x_kept_2083.tcl
#   test_wave_y_zoom_at_follow_2084.tcl     test_wave_undo_follows_view_2085.tcl
# Sourced by each of them right after scratch.tcl and after `set scratch
# [test_scratch <name>]`; it starts nothing itself. The procs are the ones of
# tests/headless/test_wave_made_strip_x_2027.tcl (a results file that holds a
# transient and an AC analysis, a session on it, the real viewer driven by its
# menus, its Axes dialog and real keys), kept under their names there.

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc pcall {args} {
    if {[catch {uplevel 1 $args} r]} { return "ERR:[string map [list \{ ( \} )] $r]" }
    return $r
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set no_recent_files 1
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::ms_bg {}
proc bgerror {msg} { lappend ::ms_bg $msg }
proc ms_tran {path tend amp {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ms fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {$amp * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q3 [list $t $a [expr {$amp - $a}]]]
    }
    close $f
}
## a results file that holds a transient and an AC analysis
proc ms_both {path amp} {
    ms_tran $path 10e-9 $amp
    set f [open $path a]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: ms fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {$amp / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}
set ::ms_an_both {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
set ::ms_an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
set ::ms_an_tran {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
## (COMMON point 117; issue 2279's last pass) THE ONE FOLDER ms_session MAY EMPTY is
## `sub` as a folder INSIDE the suite's own scratch folder. With ::scratch empty
## `file join` answers `sub` alone, a folder of the working directory (the tree's
## root under run_suites.sh); an absolute `sub`, or one that climbs out by `..`,
## names a folder outside the scratch. Each is refused here by an error that
## names the reason, before the delete. Answers the folder.
proc ms_session_dir {sub} {
    if {![info exists ::scratch] || $::scratch eq {}} {
        error "ms_session: refused: ::scratch is empty, so '$sub' would name a folder of the working directory"
    }
    set root [file normalize $::scratch]
    set d [file join $::scratch $sub]
    set n [file normalize $d]
    if {$sub eq {} || $n eq $root || [string first $root/ $n] != 0} {
        error "ms_session: refused: '$sub' does not name a folder inside the scratch folder $root"
    }
    if {[file exists $n] && ![file isdirectory $n]} {
        error "ms_session: refused: '$sub' in the scratch folder $root is not a folder"
    }
    return $d
}
proc ms_session {sub cell {outs {}}} {
    set an $::ms_an_both
    set d [ms_session_dir $sub]
    file delete -force $d
    file mkdir $d
    set ::ms_raw [file join $d ${cell}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib ms cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key ms/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc ms_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc ms_drw {key} { return [wviewer::window_for $key].drw }
proc ms_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## what the strips SHOW: the Log X of each, the X window drawn on each, whose kind
proc ms_logs {key} { return [lmap G [ms_gs $key] {expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}}] }
proc ms_by {key} { return [lmap G [ms_gs $key] {wviewer::dget $G xkindby -}] }
proc ms_x {key gi} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi x1]] [format %.4g [xschem getprop rect 2 $gi x2]]]
    } e]} { return ERR:$e }
    return $r
}
proc ms_y {key gi} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
    } e]} { return ERR:$e }
    return $r
}
proc ms_xs {key} { set o {} ; set i -1 ; foreach G [ms_gs $key] { incr i ; lappend o [ms_x $key $i] } ; return $o }
proc ms_cur {key} {
    if {[catch {
        xschem new_schematic switch [ms_drw $key]
        set r [xschem raw sim_type]
    } e]} { return ERR:$e }
    return $r
}
## a real key press on the viewer canvas, the keyboard there first
proc ms_key {key seq} {
    set drw [ms_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[focus] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
## the dialog's Select of a row of the session's own results file
proc ms_select {key type} {
    pcall ase::ui::rsel_arm $key $::ms_raw $type lastrun
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
## the axis menu's entry `label` on strip gi, invoked
proc ms_axis {key gi label} {
    set m [pcall wviewer::axis_menu_build $key $gi x]
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[$m type $i] in {separator tearoff}} { continue }
        if {[$m entrycget $i -label] eq $label} { $m invoke $i ; update ; return 1 }
    }
    return 0
}
## three strips with a trace each (v(a), v(b), v(b)) over the analysis `inview`
## of a file that holds a transient and an AC analysis; the history starts there
proc ms_base {sub {inview tran}} {
    set key [ms_session $sub tbms]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw $inview
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 2 v(b)
    update
    pcall wviewer::clear_history $key
    return $key
}
## ...the transient, the third strip on the user's own Log X (the axis menu)
proc ms_three {sub} {
    set key [ms_base $sub tran]
    ms_axis $key 2 {Log X}
    update
    return $key
}
## Graph > Axes... on strip gi: the fields typed, OK pressed
proc ms_axes {key gi fields} {
    set aw [pcall wviewer::axes_dialog $key]
    update
    if {![winfo exists $aw]} { return "NO DIALOG: $aw" }
    if {[$aw.graph get] ne $gi} {
        $aw.graph set $gi
        event generate $aw.graph <<ComboboxSelected>>
        update
    }
    foreach {en v} $fields {
        $aw.$en delete 0 end
        $aw.$en insert 0 $v
    }
    update
    $aw.btns.proceed invoke
    update
    return [expr {[winfo exists $aw] ? "STILL UP: [pcall $aw.err cget -text]" : {ok}}]
}
## the X window the model stores for strip gi ({} {} is automatic)
proc ms_stored {key gi} {
    set G [lindex [ms_gs $key] $gi]
    return [list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]]
}
## the traces of each strip, by name
proc ms_trs {key} { return [lmap G [ms_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}}] }
## a run of the session that ends well: its plot is made at the next idle moment
proc ms_finished {key} {
    set ::execute(exitcode,last) 0
    set ::execute(data,last) {}
    catch {ase::session_setattr $key stopped 0}
    pcall ase::ui::run_finished $key
    catch {after cancel [list ase::ui::annot_refresh_idle $key]}
    update
}
## an AC result alone
proc ms_ac {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: ms fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {1.0 / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}
## A SAVED result of another analysis under a session that plots its
## transient: the session's AC run is saved as `acgold` (::ms_sraw is its
## results file), then the session plots its transient again and that is in
## view on three strips, the third on the user's own Log X
proc ms_saved_ac {sub} {
    set key [ms_session $sub tbms]
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_ac]
    ms_ac $::ms_raw
    pcall ase::saved_save $key acgold {} {} 0
    set ::ms_sraw {}
    foreach e [pcall ase::saved_list $key] {
        if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq {acgold}} {
            set ::ms_sraw [file join [dict get $e dir] [file tail $::ms_raw]]
        }
    }
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_tran]
    ms_tran $::ms_raw 10e-9 1.0
    file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 2 v(b)
    update
    pcall wviewer::clear_history $key
    ms_axis $key 2 {Log X}
    update
    return $key
}
## the dialog's Select of that saved result
proc ms_select_saved {key} {
    pcall ase::ui::rsel_arm $key $::ms_sraw ac saved
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}

## per strip: its traces, its Log X, the X window DRAWN, whose kind
proc ms_strips {key} {
    set o {}
    set i -1
    foreach G [ms_gs $key] {
        incr i
        lappend o [list [lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}] \
                        [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}] [ms_x $key $i] [wviewer::dget $G xkindby -]]
    }
    return $o
}
## the Y window DRAWN on each strip
proc ms_ys {key} { set o {} ; set i -1 ; foreach G [ms_gs $key] { incr i ; lappend o [ms_y $key $i] } ; return $o }
## the Y window the model stores for strip gi ({} {} is automatic)
proc ms_ystored {key gi} {
    set G [lindex [ms_gs $key] $gi]
    return [list [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}]]
}
## Graph > Shared X Axis, switched on or off as the menu's entry does it
proc ms_shared {key on} {
    set ::wviewer::sharedx($key) $on
    pcall wviewer::sharedx_toggle $key
    update
}
## the viewer and its session closed
proc ms_done {key} {
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}
## --- the pointer and the keys, as a hand sends them (the rows of
## test_wave_axis_undo_and_follow_1971.tcl do the same) -------------------
set ::ms_evt 0
proc ms_ev {key seq args} {
    set ::ms_evt [expr {$::ms_evt + 1000}]
    eval [list event generate [ms_drw $key] $seq -time $::ms_evt] $args
    update
}
proc ms_ctx {key} {
    for {set i 0} {$i < 100} {incr i} {
        catch {xschem new_schematic switch [ms_drw $key]}
        if {[pcall xschem get current_win_path] eq [ms_drw $key]} { return 1 }
        catch {update}
        after 20
    }
    return 0
}
## Tk hands a generated key to the window that has the keyboard: give the
## plot the keyboard and wait, with a bound, until Tk says it has it.
## AS A DESIGNER'S CLICK GIVES IT. The plot of a run that ended brings the
## Waveforms window forward, and a watch then keeps the keyboard where it was
## (ase::ui::kbd_back, issue 2121): it takes the keyboard back from that
## window unless the user went there, and a button pressed in the window is
## the sign it reads (ase::ui::kbd_clicked). A keyboard forced there with no
## such sign is one the watch takes back at its next tick: a tick that fell
## between this proc's answer and the key put the keyboard on the sheet, and
## the key then reached the plot only where the real pointer rested over the
## Waveforms window (wviewer::key_door). A row passed or failed by the clock
## and by where an earlier suite left the pointer of a shared display. So the
## sign is given first, each time: the watch ends at its next tick and the
## keyboard stays. Row H2270-W of test_wave_emptied_undo_plot_2270.tcl puts
## a tick in that gap and holds this.
proc ms_focus {key} {
    set drw [ms_drw $key]
    for {set i 0} {$i < 200} {incr i} {
        catch {ase::ui::kbd_clicked [winfo toplevel $drw]}
        catch {raise [winfo toplevel $drw]}
        catch {focus -force $drw}
        update
        if {[focus -displayof $drw] eq $drw} { return 1 }
        after 50
    }
    return 0
}
## the plot box of strip gi in pixels of the canvas
proc ms_box {key gi} {
    ms_ctx $key
    set b {}
    foreach v [lindex [wviewer::strip_bands_px [ms_drw $key]] $gi] { lappend b [expr {int($v)}] }
    if {[llength $b] != 4} { return {} }
    lassign $b ux1 uy1 ux2 uy2
    set sx {}; set sy {}
    for {set y [expr {$uy1 + 4}]} {$y <= $uy2} {incr y 4} {
        for {set x [expr {$ux1 + 4}]} {$x <= $ux2} {incr x 4} {
            if {[xschem get graph_plotbox_at $gi $x $y]} { set sx $x; set sy $y; break }
        }
        if {$sx ne {}} break
    }
    if {$sx eq {}} { return {} }
    set x1 $sx
    while {$x1 > $ux1 - 5 && [xschem get graph_plotbox_at $gi [expr {$x1 - 1}] $sy]} { incr x1 -1 }
    set x2 $sx
    while {$x2 < $ux2 + 5 && [xschem get graph_plotbox_at $gi [expr {$x2 + 1}] $sy]} { incr x2 }
    set cx [expr {($x1 + $x2) / 2}]
    set y1 $sy
    while {$y1 > $uy1 - 5 && [xschem get graph_plotbox_at $gi $cx [expr {$y1 - 1}]]} { incr y1 -1 }
    set y2 $sy
    while {$y2 < $uy2 + 5 && [xschem get graph_plotbox_at $gi $cx [expr {$y2 + 1}]]} { incr y2 }
    return [list $x1 $y1 $x2 $y2]
}
proc ms_inpix {key gi} {
    ## the strip's box is asked for until the canvas has drawn it (a bound of
    ## two hundred rounds: a viewer just opened has no box yet)
    set b {}
    for {set i 0} {$i < 200} {incr i} {
        set b [ms_box $key $gi]
        if {[llength $b] == 4} { break }
        update
        after 20
    }
    lassign $b x1 y1 x2 y2
    return [list [expr {$x1 + int(($x2 - $x1) * 0.25)}] [expr {$y2 - int(($y2 - $y1) * 0.25)}]]
}
## a right-button box in strip gi (the engine's zoom of X and Y), from a
## quarter in to `dx` right and `dy` up
proc ms_b3box {key gi {dx 200} {dy 40}} {
    lassign [ms_inpix $key $gi] px py
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <ButtonPress-3> -x $px -y $py -state 0
    ms_ev $key <B3-Motion> -x [expr {$px + $dx / 3}] -y [expr {$py - $dy / 3}] -state 1024
    ms_ev $key <B3-Motion> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ms_ev $key <ButtonRelease-3> -x [expr {$px + $dx}] -y [expr {$py - $dy}] -state 1024
    ms_ctx $key
}
## the keys `u` and `U` on the plot, the pointer over strip 0, the keyboard there first
proc ms_keyu {key} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-u> -x $px -y $py
    ms_ev $key <KeyRelease-u> -x $px -y $py
    ms_ctx $key
    return ok
}
proc ms_keyU {key} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 1
    ms_ev $key <KeyPress-U> -x $px -y $py -state 1
    ms_ev $key <KeyRelease-U> -x $px -y $py -state 1
    ms_ctx $key
    return ok
}
## Ctrl-R on the plot, the pointer over strip 0, the keyboard there first
proc ms_ctrlr {key} {
    lassign [ms_inpix $key 0] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <Control-KeyPress-r> -x $px -y $py -state 4
    ms_ctx $key
    return ok
}
## what a designer sees: per strip its traces, its Log X, the X and the Y window drawn
proc ms_seen {key} {
    set o {}
    set i -1
    foreach G [ms_gs $key] {
        incr i
        lappend o [list [lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}] \
                        [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}] [ms_x $key $i] [ms_y $key $i]]
    }
    return $o
}
## the word of the viewer's status line (behind the plot mode, before the readout)
proc ms_word {key} {
    set t {}
    catch {set t [[wviewer::window_for $key].wvstatus.l cget -text]}
    regsub {^Plot: \S+ *} $t {} t
    regsub {\s*x: \S+\s+y: \S+$} $t {} t
    return $t
}
## the suite's last lines
proc ms_end {} {
    global fail npass scratch
    catch {test_scratch_drop $scratch}
    if {$fail == 0} {
        puts "OVERALL: ok ($npass checks)"
        puts "RESULT: ALL PASS ($npass checks)"
    } else {
        puts "RESULT: $fail FAILED ($npass passed)"
    }
    flush stdout
    exit [expr {$fail == 0 ? 0 : 1}]
}
