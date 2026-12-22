# tests/headless/test_wave_follow_at_reload_1987.tcl -- Waveform Viewer: the
# strips take the axis of the analysis in view at every load that brings the
# waveforms to a result of another analysis and fills no strip (issue 1987).
#
# The user (2026-12-07, the card of issue 1971's Open 3): "Measure the three
# doors first, then repair what shows the old picture". Measured in the user's
# form: Results > Select of a saved AC result over a transient plot plots
# nothing and names Ctrl-R; that Ctrl-R drew the AC data on every strip's
# linear X. The plot button with no output ticked, a file typed in the viewer's
# own bar, a Direct Plot and a Plot Difference make the same load.
#
# Issue    doc/claude/issues/1987-*.md
# Code     src/wave_viewer.tcl wviewer::strips_follow, wviewer::follow_due,
#          wviewer::follow_was, wviewer::follow_moved, wviewer::reload,
#          wviewer::rawbar_load; src/ase_window.tcl ase::ui::auto_plot (its
#          branch with no output ticked), ase::ui::dp_finish, ase::ui::pd_finish
# Fixture  a results file written here that holds a transient and an AC
#          analysis (fr_both), as a run of a bench with both writes it.
#
# Bands (both arms; no row reads the text of a source line)
#   FR1  when a load owes the strips the rule (wviewer::follow_due)
#   FO1  nothing filled, a transient brought to AC: a strip that follows does
#        not take the X window of the strip whose kind the user set
#   FO2  the same, AC brought to a transient
#   FO3  a plot into a second subwindow: the strips of the first do not take it
#   FO4  a strip beside the one the plot filled takes that strip's window
# Bands (display arm only)
#   FV1  the door: Select of the AC row plots nothing, the strips are as they were
#   FV2  Ctrl-R: the strips take the logarithmic X, the user's own kind stays,
#        no undo step
#   FV3  the way back to the transient: linear again, the user's Log X stays
#   FV4  a reload of the same analysis moves no axis
#   FV5  the plot button with no output ticked: the same; a press that reads
#        nothing moves no axis
#   FV6  u and U after the reload: the hand list, and the kind the strips show
#   FV7  a typed X on the user's strip, transient to AC: Ctrl-R, then the plot
#        button with nothing ticked after it
#   FV8  ...AC to transient with Linear X and a typed X
#   FV9  ...the plot button with nothing ticked
#   FV10 a run's plot into a second subwindow with that typed X in the first
#   FV11 a file of another analysis typed in the viewer's bar
#   FV12 Direct Plot with a result of another analysis selected, and u
#   FV13 Plot Difference in that state
#   FV14 a typed X on a strip that follows goes, and what u brings back
#   FV15 the Y of a strip that drops a typed X is fitted to what it then shows;
#        a Y the user typed stays
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_follow_at_reload_1987
#   tests/headless/run_suites.sh test_wave_follow_at_reload_1987

source [file join [file dirname [info script]] scratch.tcl]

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
set scratch [test_scratch wave_follow_1987]
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::fr_bg {}
proc bgerror {msg} { lappend ::fr_bg $msg }

# ----------------------------------------------------------------------------
# FR: both arms
# ----------------------------------------------------------------------------
group FR1 {
    check "FR1 a load owes the strips the rule when a waveform showed another analysis than the one now in view: a transient brought to AC, AC brought to a transient, two analyses brought to one; not when every waveform showed that analysis already, when nothing was shown, or when nothing is in view" \
        [list [pcall wviewer::follow_due {tran} ac] [pcall wviewer::follow_due {ac} tran] [pcall wviewer::follow_due {ac tran} ac] \
              [pcall wviewer::follow_due {ac} ac] [pcall wviewer::follow_due {} ac] [pcall wviewer::follow_due {tran} {}]] \
        {1 1 1 0 0 0}
}
## strips of the model: a trace, the kind, the stored X, the subwindow, the mark
proc fr_g {vec logx x1 x2 {sw {}} {by {}}} {
    set G [dict create traces [list [dict create expr $vec name $vec vec $vec color 4]] logx $logx x1 $x1 x2 $x2]
    if {$sw ne {}} { dict set G sw $sw }
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
## what the pure rule answers: per strip `kind x1 x2 mark`, then the strips it changed
proc fr_fo {gs filled st} {
    set r [pcall wviewer::strips_follow $gs $filled $st]
    if {[llength $r] != 2} { return $r }
    set o {}
    foreach G [lindex $r 0] {
        lappend o [list [wviewer::dget $G logx -] [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}] [wviewer::dget $G xkindby -]]
    }
    return [list $o [lindex $r 1]]
}
group FO {
    check "FO1 nothing filled (a reload, the plot button with nothing ticked), a transient brought to AC: the two plain strips take the logarithmic X with an AUTOMATIC window; they do not take the range typed in seconds on the strip whose Log X the user set (they did: every strip was empty), and that strip is left as it is" \
        [fr_fo [list [fr_g a 0 0 1e-8] [fr_g b 0 {} {}] [fr_g c 1 -9 -8 {} user]] {} ac] \
        {{{1 {} {} -} {1 {} {} -} {1 -9 -8 user}} {0 1}}
    check "FO2 the other direction, AC brought to a transient: the plain strips turn linear with an automatic window, not the 1 kHz .. 1 MHz typed on the strip the user set to Linear X" \
        [fr_fo [list [fr_g a 1 0 6] [fr_g b 1 {} {}] [fr_g c 0 1e3 1e6 {} user]] {} tran] \
        {{{0 {} {} -} {0 {} {} -} {0 1e3 1e6 user}} {0 1}}
    check "FO3 a run's plot into a SECOND subwindow (it filled strip 3 there): the strips of the first subwindow follow with an automatic window, not the typed range of the user's strip beside them" \
        [fr_fo [list [fr_g a 0 0 1e-8 1] [fr_g b 0 {} {} 1] [fr_g c 1 -9 -8 1 user] [fr_g a 1 0 6 2]] {3} ac] \
        {{{1 {} {} -} {1 {} {} -} {1 -9 -8 user} {1 0 6 -}} {0 1}}
    check "FO4 ...and a strip BESIDE the one the plot filled, in its subwindow, still takes that strip's X window (issue 1971, as before)" \
        [fr_fo [list [fr_g a 1 2 5] [fr_g b 0 0 1e-8]] {0} ac] \
        {{{1 2 5 -} {1 2 5 -}} 1}
}

# ----------------------------------------------------------------------------
# FV: the real viewer
# ----------------------------------------------------------------------------
proc fr_tran {path tend amp {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: fr fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {$amp * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q3 [list $t $a [expr {$amp - $a}]]]
    }
    close $f
}
## a results file that holds a transient and an AC analysis
proc fr_both {path amp} {
    fr_tran $path 10e-9 $amp
    set f [open $path a]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: fr fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {$amp / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}
set ::fr_an_both {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
set ::fr_an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
set ::fr_an_tran {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
proc fr_session {sub cell {outs {}}} {
    set an $::fr_an_both
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::fr_raw [file join $d ${cell}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib fr cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key fr/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc fr_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc fr_drw {key} { return [wviewer::window_for $key].drw }
proc fr_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## what the strips SHOW: the Log X of each, the X window drawn on each, whose kind
proc fr_logs {key} { return [lmap G [fr_gs $key] {expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}}] }
proc fr_by {key} { return [lmap G [fr_gs $key] {wviewer::dget $G xkindby -}] }
proc fr_x {key gi} {
    if {[catch {
        xschem new_schematic switch [fr_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi x1]] [format %.4g [xschem getprop rect 2 $gi x2]]]
    } e]} { return ERR:$e }
    return $r
}
proc fr_y {key gi} {
    if {[catch {
        xschem new_schematic switch [fr_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
    } e]} { return ERR:$e }
    return $r
}
proc fr_xs {key} { set o {} ; set i -1 ; foreach G [fr_gs $key] { incr i ; lappend o [fr_x $key $i] } ; return $o }
proc fr_cur {key} {
    if {[catch {
        xschem new_schematic switch [fr_drw $key]
        set r [xschem raw sim_type]
    } e]} { return ERR:$e }
    return $r
}
## a real key press on the viewer canvas, the keyboard there first
proc fr_key {key seq} {
    set drw [fr_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
## the dialog's Select of a row of the session's own results file
proc fr_select {key type} {
    pcall ase::ui::rsel_arm $key $::fr_raw $type lastrun
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
## the axis menu's entry `label` on strip gi, invoked
proc fr_axis {key gi label} {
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
proc fr_base {sub {inview tran}} {
    set key [fr_session $sub tbfr]
    fr_both $::fr_raw 1.0
    pcall wviewer::open $key
    fr_ready $key
    pcall wviewer::attach_raw $key $::fr_raw $inview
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
proc fr_three {sub} {
    set key [fr_base $sub tran]
    fr_axis $key 2 {Log X}
    update
    return $key
}
## Graph > Axes... on strip gi: the fields typed, OK pressed
proc fr_axes {key gi fields} {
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
proc fr_stored {key gi} {
    set G [lindex [fr_gs $key] $gi]
    return [list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]]
}
## the traces of each strip, by name
proc fr_trs {key} { return [lmap G [fr_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}}] }
## a run of the session that ends well: its plot is made at the next idle moment
proc fr_finished {key} {
    set ::execute(exitcode,last) 0
    set ::execute(data,last) {}
    catch {ase::session_setattr $key stopped 0}
    pcall ase::ui::run_finished $key
    catch {after cancel [list ase::ui::annot_refresh_idle $key]}
    update
}
## an AC result alone
proc fr_ac {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: fr fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {1.0 / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}
## A SAVED result of another analysis under a session that plots its
## transient: the session's AC run is saved as `acgold` (::fr_sraw is its
## results file), then the session plots its transient again and that is in
## view on three strips, the third on the user's own Log X
proc fr_saved_ac {sub} {
    set key [fr_session $sub tbfr]
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::fr_an_ac]
    fr_ac $::fr_raw
    pcall ase::saved_save $key acgold {} {} 0
    set ::fr_sraw {}
    foreach e [pcall ase::saved_list $key] {
        if {[ase::state_get [ase::saved_meta [dict get $e dir]] name] eq {acgold}} {
            set ::fr_sraw [file join [dict get $e dir] [file tail $::fr_raw]]
        }
    }
    pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::fr_an_tran]
    fr_tran $::fr_raw 10e-9 1.0
    file mtime $::fr_raw [expr {[file mtime $::fr_raw] + 5}]
    pcall wviewer::open $key
    fr_ready $key
    pcall wviewer::attach_raw $key $::fr_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 2 v(b)
    update
    pcall wviewer::clear_history $key
    fr_axis $key 2 {Log X}
    update
    return $key
}
## the dialog's Select of that saved result
proc fr_select_saved {key} {
    pcall ase::ui::rsel_arm $key $::fr_sraw ac saved
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
## every sentence ASE-L says
set ::fr_said {}
rename ::ase::echo ::fr_echo_orig
proc ::ase::echo {msg args} { lappend ::fr_said $msg ; return [::fr_echo_orig $msg {*}$args] }

if {$GUI} {
    group FV {
        set key [fr_three fv]
        set l0 [fr_logs $key] ; set x0 [fr_xs $key] ; set d0 [pcall wviewer::history_depth $key]
        check "FV1 fixture: a transient on three strips, the third on the user's own Log X (the axis menu), one undo step" \
            [list [fr_cur $key] $l0 [fr_by $key] $d0] {tran {0 0 1} {- - user} {1 0}}
        set r [fr_select $key ac]
        check "FV1 the door: Results > Select of the AC row plots nothing: every strip shows what it showed, on the axis it had" \
            [list $r [fr_logs $key] [expr {[fr_xs $key] eq $x0}] [pcall wviewer::history_depth $key]] {1 {0 0 1} 1 {1 0}}
        set had [fr_key $key <Control-Key-r>]
        set xs [fr_xs $key]
        check "FV2 Ctrl-R in the viewer (the key the dialog names) brings the waveforms to the AC result: the two strips take the logarithmic X and show the whole sweep, 1 Hz to 1 MHz (before: the AC curves on a linear X); the strip of the user's own Log X keeps its mark; no undo step is taken" \
            [list $had [fr_cur $key] [fr_logs $key] [fr_by $key] [lrange $xs 0 1] [pcall wviewer::history_depth $key]] \
            {1 ac {1 1 1} {- - user} {{0 6} {0 6}} {1 0}}
        set lac [fr_logs $key]
        fr_select $key tran
        fr_key $key <Control-Key-r>
        set xs [fr_xs $key]
        check "FV3 the way back, Select of the transient row and Ctrl-R: the two strips are linear again over the whole transient; the strip whose Log X the user chose stays logarithmic" \
            [list $lac [fr_cur $key] [fr_logs $key] [fr_by $key] [lrange $xs 0 1]] {{1 1 1} tran {0 0 1} {- - user} {{0 1e-08} {0 1e-08}}}
        check "FV no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV4 {
        ## a strip that stands on a logarithmic X with no mark (as a step taken
        ## back across a run leaves it): a reload of the SAME analysis moves nothing
        set key [fr_three fv4]
        set gs [fr_gs $key]
        wviewer::set_graphs $key [lreplace $gs 1 1 [dict replace [lindex $gs 1] logx 1]]
        wviewer::regenerate $key
        update
        set l0 [fr_logs $key]
        set had [fr_key $key <Control-Key-r>]
        check "FV4 a reload of the same analysis (Ctrl-R on the transient in view) moves no axis: a strip that stood on a logarithmic X with no mark of the user stays there, as before this issue" \
            [list $had [fr_cur $key] $l0 [fr_logs $key]] {1 tran {0 1 1} {0 1 1}}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV5 {
        set key [fr_three fv5]
        fr_select $key ac
        set l0 [fr_logs $key]
        set r [pcall ase::ui::plot_outputs $key]
        update
        check "FV5 the plot button with no output ticked for plotting, after Select of the AC row: it reads the result into the viewer and plots nothing, and the strips take the logarithmic X all the same (before: the AC curves on a linear X); the user's own kind stays; no undo step" \
            [list $l0 [fr_cur $key] [fr_logs $key] [fr_by $key] [lrange [fr_xs $key] 0 1] [pcall wviewer::history_depth $key]] \
            {{0 0 1} ac {1 1 1} {- - user} {{0 6} {0 6}} {1 0}}
        check "FV5 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
        ## the file written again with the transient alone after the Select of
        ## its AC row: the press reads nothing as AC
        set key [fr_three fv5b]
        fr_select $key ac
        set x0 [fr_xs $key]
        fr_tran $::fr_raw 10e-9 1.0
        file mtime $::fr_raw [expr {[file mtime $::fr_raw] + 5}]
        pcall ase::ui::plot_outputs $key
        update
        check "FV5 ...and a press that reads NOTHING (the file no longer holds the analysis of the row selected) moves no axis: every strip shows what it showed" \
            [list [fr_logs $key] [expr {[fr_xs $key] eq $x0}] [fr_by $key]] {{0 0 1} 1 {- - user}}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV6 {
        set key [fr_three fv6]
        fr_select $key ac
        fr_key $key <Control-Key-r>
        set walk [list [pcall wviewer::history_depth $key]]
        fr_key $key <Key-u>
        lappend walk [pcall wviewer::history_depth $key]
        set byu [fr_by $key] ; set lu [fr_logs $key] ; set xu [fr_xs $key]
        fr_key $key <Key-u>
        lappend walk [pcall wviewer::history_depth $key]
        fr_key $key <Shift-Key-U>
        lappend walk [pcall wviewer::history_depth $key]
        set lU [fr_logs $key] ; set byU [fr_by $key]
        fr_key $key <Shift-Key-U>
        lappend walk [pcall wviewer::history_depth $key]
        check "FV6 u and U after that Ctrl-R, against the hand list: the reload is no step; u takes the axis menu's Log X back (the last edit before it) and a second u finds nothing; U gives that choice back with the strips on the logarithmic X, and a second U finds nothing" \
            [list $walk $byu $lU $byU] {{{1 0} {0 1} {0 1} {1 0} {1 0}} {- - -} {1 1 1} {- - user}}
        ## (item V of the tenth round, issue 2085: the row held the linear X of
        ## that edit's time over the AC result, `{0 0 0}` and 1 .. 1e+06 on every
        ## strip. The user's answer of 2026-12-08: no `u` leaves the result in
        ## view on the X kind of another analysis; the steps of before a Ctrl-R
        ## onto another analysis follow with the strips, wviewer::hist_follow.)
        check "FV6 ...what the strips SHOW after that first u: the kind of the result in view, logarithmic, the whole sweep on every strip (issue 2085; before: the kind of that edit's time, linear, 1 Hz to 1 MHz, over the AC result)" \
            [list $lu $xu] {{1 1 1} {{0 6} {0 6} {0 6}}}
        check "FV6 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV7 {
        ## the second reader's F1: a typed X on the strip whose kind the user set
        set key [fr_three fv7]
        set t [fr_axes $key 2 {x1 1e-9 x2 1e-8}]
        set x2a [fr_x $key 2]
        fr_select $key ac
        fr_key $key <Control-Key-r>
        check "FV7 a typed X (1n .. 10n) on the strip of the user's Log X, Select of the AC row, Ctrl-R: the two plain strips take the logarithmic X and show the WHOLE sweep with an automatic window (they showed 1n .. 10n of a frequency axis, every strip empty); the user's own strip is as it was" \
            [list $t $x2a [fr_cur $key] [fr_logs $key] [lrange [fr_xs $key] 0 1] [fr_stored $key 0] [fr_stored $key 1] [fr_x $key 2] [fr_by $key]] \
            {ok {-9 -8} ac {1 1 1} {{0 6} {0 6}} {{} {}} {{} {}} {-9 -8} {- - user}}
        set xs [fr_xs $key] ; set d [pcall wviewer::history_depth $key]
        pcall ase::ui::plot_outputs $key
        update
        check "FV7 ...then the plot button with no output ticked: the same analysis is read again, and nothing moves" \
            [list [fr_logs $key] [expr {[fr_xs $key] eq $xs}] [expr {[pcall wviewer::history_depth $key] eq $d}]] {{1 1 1} 1 1}
        check "FV7 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV8 {
        set key [fr_base fv8 ac]
        set l0 [fr_logs $key]
        fr_axis $key 2 {Linear X}
        set t [fr_axes $key 2 {x1 1e3 x2 1e6}]
        set x2a [fr_x $key 2]
        fr_select $key tran
        fr_key $key <Control-Key-r>
        check "FV8 the other direction: AC in view, a strip set to Linear X in the axis menu with X typed 1k .. 1Meg, Select of the transient row, Ctrl-R: the two plain strips turn linear and show the WHOLE transient, 0 to 10 ns (they showed 1000 s .. 1e6 s, nothing drawn); the user's own strip is as it was" \
            [list $l0 $t $x2a [fr_cur $key] [fr_logs $key] [lrange [fr_xs $key] 0 1] [fr_stored $key 0] [fr_stored $key 1] [fr_x $key 2] [fr_by $key]] \
            {{1 1 1} ok {1000 1e+06} tran {0 0 0} {{0 1e-08} {0 1e-08}} {{} {}} {{} {}} {1000 1e+06} {- - user}}
        check "FV8 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV9 {
        set key [fr_three fv9]
        fr_axes $key 2 {x1 1e-9 x2 1e-8}
        fr_select $key ac
        pcall ase::ui::plot_outputs $key
        update
        check "FV9 that typed X, Select of the AC row, the plot button with no output ticked: the two plain strips show the whole sweep on a logarithmic X (they showed 1n .. 10n, empty)" \
            [list [fr_cur $key] [fr_logs $key] [lrange [fr_xs $key] 0 1] [fr_x $key 2] [fr_by $key]] \
            {ac {1 1 1} {{0 6} {0 6}} {-9 -8} {- - user}}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV10 {
        ## the door of issue 1971 (a run that ends), the plot's target a second
        ## subwindow, the typed X on the user's strip of the first
        set key [fr_session fv10 tbfr {{name A expr v(a) save 1 plot 1}}]
        fr_both $::fr_raw 1.0
        fr_finished $key
        fr_ready $key
        set t0 [fr_trs $key]
        pcall wviewer::add_graph $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(b)
        pcall wviewer::add_trace $key 2 v(b)
        update
        fr_axis $key 2 {Log X}
        fr_axes $key 2 {x1 1e-9 x2 1e-8}
        pcall wviewer::new_subwin $key
        update
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::fr_an_ac]
        file mtime $::fr_raw [expr {[file mtime $::fr_raw] + 5}]
        fr_finished $key
        set sws [lmap G [fr_gs $key] {wviewer::gsw $G}]
        check "FV10 a transient plotted by a run, two strips by hand, the typed X on the user's Log X strip, Graph > New SubWin, then an AC run that ends: its plot lands in the second subwindow, and the two plain strips of the FIRST take the logarithmic X and show the whole sweep (they showed 1n .. 10n, empty); the user's own strip is as it was" \
            [list $t0 [fr_cur $key] [lrange [fr_trs $key] 0 2] [lrange $sws 0 2] [expr {[lindex $sws 3] ne [lindex $sws 0]}] [lrange [fr_logs $key] 0 2] [lrange [fr_xs $key] 0 1] [fr_x $key 2] [lrange [fr_by $key] 0 2]] \
            {v(a) ac {v(a) v(b) v(b)} {1 1 1} 1 {1 1 1} {{0 6} {0 6}} {-9 -8} {- - user}}
        check "FV10 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV11 {
        ## the second reader's F2: the viewer's own bar
        set key [fr_three fv11]
        set f2 [file join [file dirname $::fr_raw] other_ac.raw]
        fr_ac $f2
        set d [pcall wviewer::history_depth $key]
        set r [pcall wviewer::rawbar_load $key $f2]
        update
        check "FV11 a results file of the AC analysis typed in the viewer's own bar over the transient: the two plain strips take the logarithmic X and show the whole sweep (they stood on a linear X, 1 .. 1e+06); the user's own kind stays; no undo step" \
            [list $r [fr_cur $key] [fr_logs $key] [lrange [fr_xs $key] 0 1] [fr_by $key] [expr {[pcall wviewer::history_depth $key] eq $d}]] \
            {1 ac {1 1 1} {{0 6} {0 6}} {- - user} 1}
        check "FV11 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV12 {
        ## ...and Direct Plot with a result of another analysis selected
        set key [fr_saved_ac fv12]
        set sel [fr_select_saved $key]
        set ::fr_said {}
        set d [pcall wviewer::history_depth $key]
        set r [pcall ase::ui::dp_finish $key {v(a)}]
        update
        set plain {}
        set i -1
        foreach G [fr_gs $key] { incr i ; if {[wviewer::dget $G xkindby -] ne {user}} { lappend plain [list [lindex [fr_logs $key] $i] [fr_x $key $i]] } }
        check "FV12 Direct Plot of a net with a SAVED AC result selected over the transient: the line in the Command window says the waveforms show the result read, and they do on its own axis: every strip but the one of the user's kind is logarithmic and shows the whole sweep (the strips that were there stood on a linear X beside the net just drawn on a logarithmic one)" \
            [list $sel $r [lsearch -all -inline -glob $::fr_said {Direct Plot: the result read is of another analysis*}] [fr_cur $key] [lsort -unique $plain] [lrange [fr_by $key] 0 2]] \
            [list 1 1 [list {Direct Plot: the result read is of another analysis, so 3 traces kept on an earlier run show it again.}] ac {{1 {0 6}}} {- - user}]
        set n1 [llength [concat {*}[fr_trs $key]]]
        fr_key $key <Key-u>
        check "FV12 ...u takes out the net of that Direct Plot and nothing more: the strips stay on the logarithmic X of what they show" \
            [list $d [expr {$n1 - [llength [concat {*}[fr_trs $key]]]}] [lrange [fr_logs $key] 0 2] [lrange [fr_xs $key] 0 1] [pcall wviewer::history_depth $key]] \
            {{1 0} 1 {1 1 1} {{0 6} {0 6}} {1 1}}
        check "FV12 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV13 {
        set key [fr_saved_ac fv13]
        fr_select_saved $key
        set ::fr_said {}
        set r [pcall ase::ui::pd_finish $key ac v(a) v(b)]
        update
        set plain {}
        set i -1
        foreach G [fr_gs $key] { incr i ; if {[wviewer::dget $G xkindby -] ne {user}} { lappend plain [list [lindex [fr_logs $key] $i] [fr_x $key $i]] } }
        check "FV13 Plot Difference of two nets in that state: the same, every strip but the user's is logarithmic and shows the whole sweep" \
            [list $r [fr_cur $key] [lsort -unique $plain] [lrange [fr_by $key] 0 2]] {1 ac {{1 {0 6}}} {- - user}}
        check "FV13 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV14 {
        ## the second reader's F3, kept as built: a typed X on a strip that follows
        set key [fr_base fv14 tran]
        set t [fr_axes $key 1 {x1 2e-9 x2 6e-9}]
        fr_axis $key 2 {Log X}
        set xa [fr_x $key 1]
        fr_select $key ac
        fr_key $key <Control-Key-r>
        set xb [fr_x $key 1]
        fr_select $key tran
        fr_key $key <Control-Key-r>
        set xc [fr_x $key 1]
        fr_key $key <Key-u>
        ## (item V of the tenth round, issue 2085: the row ended "u ... shows
        ## the typed range again", `{2e-09 6e-09}`. The step that held the range
        ## was taken before the Ctrl-R onto the AC result and follows that load
        ## with the strips: over the AC result it must not put a window in
        ## seconds back, and the range typed on a strip whose kind nobody set
        ## goes with it there, as it goes on the strip itself.)
        check "FV14 an X range typed on a plain strip (2n .. 6n): Ctrl-R onto the AC result drops it (a range in seconds shows nothing over hertz) and the strip shows the whole sweep; the way back shows the whole transient, NOT the typed range; u, which takes the user's last edit back (the axis menu's Log X on the other strip), leaves the strip on the whole transient (issue 2085: the step followed the AC result with the strips; before: u showed the typed range again)" \
            [list $t $xa $xb $xc [fr_x $key 1] [fr_by $key] [pcall wviewer::history_depth $key]] \
            {ok {2e-09 6e-09} {0 6} {0 1e-08} {0 1e-08} {- - -} {1 1}}
        check "FV14 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group FV15 {
        ## the closing read's C1: the Y of a strip that drops a typed X at the follow
        set key [fr_base fv15 tran]
        set t0 [fr_axes $key 0 {x1 1e3 x2 1e6 y1 0.2 y2 0.8}]
        set t1 [fr_axes $key 1 {x1 1e3 x2 1e6}]
        fr_select $key ac
        fr_key $key <Control-Key-r>
        check "FV15 an X range typed on two plain strips over the transient (1k .. 1Meg, numbers that lie inside the AC sweep), Select of the AC row, Ctrl-R: the strips drop the typed X and show the whole sweep, and the Y of the strip whose Y nobody set is fitted to the curve it now shows, as on the strip beside it with the same trace (it stayed fitted to the part of the curve inside the typed window, the curve cut); the Y the user typed on the other strip (0.2 .. 0.8) stays" \
            [list $t0 $t1 [fr_logs $key] [fr_xs $key] [expr {[fr_y $key 1] eq [fr_y $key 2]}] [fr_y $key 0]] \
            {ok ok {1 1 1} {{0 6} {0 6} {0 6}} 1 {0.2 0.8}}
        check "FV15 no background error" $::fr_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
} else {
    puts "skip: FV1 to FV15 need a display (the real viewer, a real Ctrl-R, the axis menu, Graph > Axes...)"
}

catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
