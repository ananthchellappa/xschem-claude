# tests/headless/ase_rows_lib.tcl -- the shared fixture of the four suites
# about the Waveform Viewer's rows (issues 2019, 2020, 2021 and 2022):
#   test_ac_sum_of_magnitudes_2019.tcl   test_row_legend_and_value_cell_2020.tcl
#   test_reload_row_with_no_curve_2021.tcl   test_phase_own_strip_2022.tcl
# Sourced by each of them right after scratch.tcl; it starts nothing itself.
#
# Fixture  tests/headless/data/calc_fixture.raw (two transients, an AC
#          analysis of 20 points and an operating point in one file, as a run
#          of a bench with all three writes it), copied into scratch as a
#          session's `<cell>_ase.raw`.
# Arms     without a display the viewer is stood in for by its own model (the
#          strips and the traces ase::ui::auto_plot lays out are the claim);
#          with a display the real viewer and the real session window are
#          driven and what they show is read: the strips, the legend names,
#          the unit of a strip, the Value cells.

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
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        lappend ::abortnames $name
        incr ::fail
    }
}
## the end of a suite's rows: a background error is a failure of the suite
proc rw_bgcheck {} {
    global fail
    if {[llength $::rw_bg]} { puts "FAIL: background errors -> $::rw_bg : FAIL" ; incr fail }
}

set no_recent_files 1
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::rw_bg {}
proc bgerror {msg} { lappend ::rw_bg $msg }
set ::rw_fixture [file join [file normalize [file dirname [info script]]] data calc_fixture.raw]

set ::RW_AC {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set ::RW_TR {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 1 stop 10m step 100u}}
set ::RW_BOTH {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 5} {type tran enabled 1 stop 10m step 100u}}

## a session on the fixture: `outs` its output rows, `an` its analyses
proc rw_session {sub outs an} {
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::rw_raw [file join $d tbrw_ase.raw]
    file copy -force $::rw_fixture $::rw_raw
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib rw cell tbrw view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key rw/tbrw/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    ase::session_setattr $key results [ase::ui::results_from_disk $key]
    return $key
}
proc rw_analyses {key an} {
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $an]
}
## one row's field changed in the state (the Plot box, the expression)
proc rw_row_set {key name field value} {
    set st [ase::session_state $key]
    set out {}
    foreach o [ase::state_get $st outputs] {
        if {[ase::ui::output_result_key $o] eq $name} { dict set o $field $value }
        lappend out $o
    }
    pcall ase::session_update $key [dict replace $st outputs $out]
}

## every sentence the Command window is told, by ASE-L and by the viewer
set ::rw_said {}
rename ::ase::echo ::rw_ase_echo_orig
proc ::ase::echo {msg args} { lappend ::rw_said $msg ; return [::rw_ase_echo_orig $msg {*}$args] }
rename ::wviewer::echo ::rw_wv_echo_orig
proc ::wviewer::echo {msg args} { lappend ::rw_said $msg ; return [::rw_wv_echo_orig $msg {*}$args] }
proc rw_said {pat} { lsearch -all -inline -glob $::rw_said $pat }
proc rw_hush {} { set ::rw_said {} }

## what the Value cell of the row kept under `name` shows: the proc that fills
## the cell without a display, the cell itself with one
proc rw_cell {key name} {
    set rows [ase::state_get [ase::session_state $key] outputs]
    set i -1
    foreach o $rows {
        incr i
        if {[ase::ui::output_result_key $o] ne $name} { continue }
        set top [pcall ase::ui::window_for $key]
        if {$::GUI && $top ne {} && [winfo exists $top.body.outs.tv]} {
            update
            if {[catch {$top.body.outs.tv set $i value} v]} { return ERR:$v }
            return $v
        }
        return [pcall ase::ui::value_cell $key $o [ase::session_getattr $key results]]
    }
    return NOROW
}

## the viewer's strips: the names the legend shows on each, the texts the
## viewer was handed, the unit of each strip
proc rw_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
proc rw_legend {key} {
    return [lmap G [rw_gs $key] {lmap t [wviewer::dget $G traces {}] {
        expr {[dict exists $t vec] ? [wviewer::trace_label $t] : [wviewer::dget $t label [wviewer::dget $t expr ?]]}}}]
}
proc rw_texts {key} { return [lmap G [rw_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}}] }
proc rw_units {key} { return [lmap G [rw_gs $key] {wviewer::dget $G yunit -}] }

## THE VIEWER STOOD IN FOR BY ITS OWN MODEL (the arm without a display): the
## strips are the model's, readied by the real wviewer::auto_plot_strips; a
## trace added is noted with the display name armed for it
proc rw_stub {} {
    set ::rw_up 0
    foreach p {open window_for attach_raw regenerate capture_live_view_state
               add_trace repair_currents} {
        rename ::wviewer::$p ::rw_orig_$p
    }
    proc ::wviewer::open {token} {
        if {!$::rw_up} {
            dict set ::wviewer::layouts $token \
                [dict create sharedx 0 graphs [list [wviewer::empty_graph]]]
            dict set ::wviewer::windows $token top .rw
            if {![info exists ::wviewer::mode($token)]} { set ::wviewer::mode($token) [wviewer::default_plot_mode] }
            set ::wviewer::target($token) 0
            set ::rw_up 1
        }
        return 1
    }
    proc ::wviewer::window_for {token} { expr {$::rw_up ? {.rw} : {}} }
    proc ::wviewer::attach_raw {token args} { set ::wviewer::lastread($token) 1 ; return {} }
    proc ::wviewer::regenerate {args} { return {} }
    proc ::wviewer::capture_live_view_state {args} { return 0 }
    proc ::wviewer::repair_currents {token exprs} { list $exprs {} }
    proc ::wviewer::add_trace {token gi rpn {name {}} args} {
        set label [wviewer::expr_label_take $token]
        set gs [dict get [wviewer::layout_for $token] graphs]
        set G [lindex $gs $gi]
        set many [expr {[llength [regexp -all -inline {\S+} $rpn]] > 1}]
        set shown [expr {$many ? ($label ne {} ? $label : ($name ne {} ? $name : {expr1})) : ($name ne {} ? $name : $rpn)}]
        set tr [dict create expr $rpn label $shown]
        if {[wviewer::owner_take $token]} { dict set tr byase 1 }
        set fresh [expr {![llength [wviewer::dget $G traces {}]]}]
        dict lappend G traces $tr
        ## the strip's unit and axis are the viewer's own decision
        catch {set G [wviewer::axis_apply $G $fresh [ase::plot_sim_type [ase::session_state $token]]]}
        wviewer::set_graphs $token [lreplace $gs $gi $gi $G]
        return {}
    }
}
proc rw_unstub {key} {
    foreach p {open window_for attach_raw regenerate capture_live_view_state
               add_trace repair_currents} {
        rename ::wviewer::$p {}
        rename ::rw_orig_$p ::wviewer::$p
    }
    catch {dict unset ::wviewer::layouts $key}
    catch {dict unset ::wviewer::windows $key}
    catch {unset ::wviewer::mode($key)}
    catch {unset ::wviewer::target($key)}
    catch {unset ::wviewer::lastread($key)}
}

## the session window and the viewer, real (the display arm)
proc rw_window {key} {
    set top [pcall ase::ui::open $key rw tbrw schematic]
    update
    return $top
}
proc rw_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        set top [wviewer::window_for $key]
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
## the plot button
proc rw_plot {key} {
    set r [pcall ase::ui::plot_outputs $key]
    if {$::GUI} { rw_ready $key ; update }
    return $r
}
## a run of the session that ends well: its plot is made at the next idle moment
proc rw_finished {key} {
    set ::execute(exitcode,last) 0
    set ::execute(data,last) {}
    catch {ase::session_setattr $key stopped 0}
    ## the Values the run left, as ase::run_done notes them before this call
    catch {dict set ::ase::last_run results [ase::ui::results_from_disk $key]}
    pcall ase::ui::run_finished $key
    catch {after cancel [list ase::ui::annot_refresh_idle $key]}
    update
    if {$::GUI} { rw_ready $key ; update }
}
proc rw_drw {key} { return [wviewer::window_for $key].drw }
## the names the strip gi is TOLD TO DRAW in its legend (the rect's own text):
## the display name of a waveform that has one, else its vector
proc rw_drawn_names {key gi} {
    if {[catch {
        xschem new_schematic switch [rw_drw $key]
        set node [xschem getprop rect 2 $gi node]
    } e]} { return ERR:$e }
    set out {}
    foreach tok [split $node \n] {
        set tok [string trim $tok]
        if {$tok eq {}} { continue }
        set tok [string trim $tok \"]
        lappend out [lindex [split $tok {;}] 0]
    }
    return $out
}
## the viewer's window brought to a width, and its canvas seen at that width
proc rw_width {key w} {
    set top [wviewer::window_for $key]
    wm geometry $top ${w}x[winfo height $top]
    for {set i 0} {$i < 200} {incr i} {
        update
        if {[winfo width [rw_drw $key]] == $w} { break }
        after 20
    }
    update
    return [winfo width [rw_drw $key]]
}
## the analysis the viewer shows
proc rw_cur {key} {
    if {[catch {
        xschem new_schematic switch [rw_drw $key]
        set r [xschem raw sim_type]
    } e]} { return ERR:$e }
    return $r
}
## the Y window drawn on strip gi, and its logarithmic X
proc rw_y {key gi} {
    if {[catch {
        xschem new_schematic switch [rw_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
    } e]} { return ERR:$e }
    return $r
}
proc rw_logs {key} { return [lmap G [rw_gs $key] {expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}}] }
## a real key press on the viewer canvas, the keyboard there first
proc rw_key {key seq} {
    set drw [rw_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    for {set i 0} {$i < 100 && [focus] ne $drw} {incr i} { update ; after 10 }
    set had [expr {[focus] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
## Results > Select of a row of the session's own results file, and of a saved one
proc rw_select {key file type kind} {
    pcall ase::ui::rsel_arm $key $file $type $kind
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
## the session's results saved under `name`: the saved copy's results file
proc rw_save_as {key name} {
    pcall ase::saved_save $key $name {} {} 0
    foreach e [pcall ase::saved_list $key] {
        if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq $name} {
            return [file join [dict get $e dir] [file tail $::rw_raw]]
        }
    }
    return {}
}
