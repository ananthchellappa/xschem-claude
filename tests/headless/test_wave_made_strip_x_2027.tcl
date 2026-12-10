# Issue 2027: a strip that a plot MAKES never takes the X window of a strip
# whose X kind the user set.
#
# The user's card (answered 2026-12-08, option `repair`): with X typed
# `1n .. 10n` on the strip whose Log X they set, Results > Select of a saved AC
# result and a Direct Plot of a net: the strip the plot made read `X -9 .. -8`
# and the net just asked for showed nothing. A fresh strip joins the X window
# its subwindow shows (wviewer::view_align), and the only strip of its kind
# that stored a window was the user's own, typed over the analysis before.
#
#   MS1  pure, both arms: wviewer::xkind_user_strips
#   MS2  pure: wviewer::view_align: a fresh strip takes no window from a strip
#        named as one that gives none; it still takes the window of any other
#   MS3  pure: wviewer::view_within_x hands the list on; the same rule at
#        the u of a run's plot (wviewer::replace_step_kind)
#   MS4  display: the card: Direct Plot under a saved AC result, and its u
#   MS5  display: Plot Difference in that state
#   MS6  display: a net put on a new strip by hand (Add Graph, a trace)
#   MS7  display: the other direction (AC, the user's Linear X, a transient)
#   MS8  display: a run's plot into the subwindow of the user's strip
#   MS9  display: the ruling of 2026-11-16 holds: a new strip still joins the
#        window typed on a strip whose kind nobody set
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
set scratch [test_scratch wave_made_strip_2027]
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
proc ms_session {sub cell {outs {}}} {
    set an $::ms_an_both
    set d [file join $::scratch $sub]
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

# ----------------------------------------------------------------------------
# MS1 to MS3: both arms, the pure rules
# ----------------------------------------------------------------------------
proc ms_t {vec} { return [dict create expr $vec name $vec vec $vec color 4] }
## a strip of the model: a trace, the kind, the stored X, the subwindow, the mark
proc ms_g {vec logx x1 x2 {sw {}} {by {}}} {
    set G [dict create traces [list [ms_t $vec]] logx $logx x1 $x1 x2 $x2]
    if {$sw ne {}} { dict set G sw $sw }
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
## a strip as wviewer::axis_sigs says it: its stored X, its X kind, its traces
proc ms_sig {x1 x2 logx trs} { return [dict create x [list $x1 $x2 $logx] y [list {} {} 0] tr [lmap v $trs {ms_t $v}]] }
## the X window each entry of a `keep` list carries, `-` for none
proc ms_kx {keep} {
    if {[string match ERR:* $keep]} { return $keep }
    return [lmap e $keep {expr {![catch {dict size $e}] && [dict exists $e x1] ? [list [dict get $e x1] [dict get $e x2]] : {-}}}]
}
group MS1 {
    check "MS1 the strips whose X kind the user set are named by their place: the second and the fourth of four here; a strip with no mark, an empty strip and something that is no strip are not" \
        [pcall wviewer::xkind_user_strips [list [ms_g a 0 {} {}] [ms_g b 1 -9 -8 {} user] {} [dict create traces {} logx 1 xkindby user] [ms_g c 1 0 6]]] \
        {1 3}
    check "MS1 ...none of them, and no strips at all" \
        [list [pcall wviewer::xkind_user_strips [list [ms_g a 0 {} {}]]] [pcall wviewer::xkind_user_strips {}]] {{} {}}
}
group MS2 {
    set user [ms_sig -9 -8 1 b]
    set fresh [ms_sig {} {} 1 a]
    check "MS2 a fresh strip beside ONE strip that stores an X window: it joins that window (the user's report of 2026-11-16, as before)" \
        [ms_kx [pcall wviewer::view_align {{} {}} [list $user $fresh] {{0 1}} {1}]] {- {-9 -8}}
    check "MS2 ...and takes nothing from it when that strip is one whose kind the user set: the fresh strip is fitted to its data (it took -9 .. -8, a range typed in seconds, over an AC result)" \
        [ms_kx [pcall wviewer::view_align {{} {}} [list $user $fresh] {{0 1}} {1} {} {0}]] {- -}
    check "MS2 with a plain strip that stores a window further away, the fresh strip takes THAT one, not the nearer window of the user's strip" \
        [ms_kx [pcall wviewer::view_align {{} {} {}} [list [ms_sig 2 5 1 a] $user $fresh] {{0 2}} {2} {} {1}]] {- - {2 5}}
    check "MS2 a strip that carries its X on screen (a zoom) and is the user's gives nothing either; the plain one beside it does" \
        [ms_kx [pcall wviewer::view_align [list {x1 3 x2 4} {x1 -9 x2 -8} {}] [list [ms_sig {} {} 1 a] [ms_sig {} {} 1 b] $fresh] {{0 2}} {2} {} {1}]] {{3 4} {-9 -8} {3 4}}
    check "MS2 the user's strip still TAKES when it is itself the fresh one (nothing of it is on screen yet): it joins the window its subwindow shows" \
        [ms_kx [pcall wviewer::view_align {{} {}} [list [ms_sig 2 5 1 a] [ms_sig {} {} 1 b]] {{0 1}} {1} {} {1}]] {- {2 5}}
}
group MS3 {
    set live [list [dict create x {-9 -8 1} y {{} {} 0} tr [list [ms_t b]] cur {}] [dict create x {{} {} 1} y {{} {} 0} tr {} cur {}]]
    set sigs [list [ms_sig -9 -8 1 b] [ms_sig {} {} 1 a]]
    check "MS3 the rebuild of one subwindow (a run's plot) hands the list on: the strip the plot made joins the stored window of a plain strip, and not that of the user's" \
        [list [ms_kx [pcall wviewer::view_within_x $live {} $sigs $sigs {} {} {{0 1}}]] \
              [ms_kx [pcall wviewer::view_within_x $live {} $sigs $sigs {} {} {{0 1}} {} {0}]]] \
        {{- {-9 -8}} {- -}}
}
group MS3b {
    ## `u` of a run's plot: a strip of the step that comes back with other
    ## traces takes the axis of the analysis in view (issue 1971)
    proc ms_rk {now} {
        set r [pcall wviewer::replace_step_kind [list [list [ms_g a 0 0 1e-8]] {} {} replace] $now ac]
        if {[llength $r] != 4} { return $r }
        set A [lindex $r 0 0]
        return [list [wviewer::dget $A logx -] [wviewer::dget $A x1 {}] [wviewer::dget $A x2 {}]]
    }
    check "MS3 u of a run's plot over an AC result: the strip that comes back turns logarithmic and takes the X window of a plain strip of that kind on screen (as before), and NOT the window of a strip whose kind the user set (it took -9 .. -8, typed in seconds): its X is then automatic" \
        [list [ms_rk [list [ms_g b 1 2 5] [ms_g c 1 -9 -8 {} user]]] [ms_rk [list [ms_g b 1 -9 -8 {} user] [ms_g c 1 2 5]]] [ms_rk [list [ms_g b 1 -9 -8 {} user]]]] \
        {{1 2 5} {1 2 5} {1 {} {}}}
}

# ----------------------------------------------------------------------------
# MS4 to MS9: the real viewer
# ----------------------------------------------------------------------------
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
if {$GUI} {
    group MS4 {
        set key [ms_saved_ac ms4]
        set t [ms_axes $key 2 {x1 1e-9 x2 1e-8}]
        set sel [ms_select_saved $key]
        ## each picked net on a strip of its own, as in the user's form
        pcall wviewer::set_plot_mode multi $key
        set d [pcall wviewer::history_depth $key]
        set r [pcall ase::ui::dp_finish $key {v(b)}]
        update
        set s [ms_strips $key]
        check "MS4 the card: X typed 1n .. 10n on the strip whose Log X the user set, Results > Select of a saved AC result, Direct Plot of a net: the strip the plot MADE shows the whole sweep on a logarithmic X with the net in it (it read X -9 .. -8, the range typed in seconds on the user's strip, and showed nothing); the strips that were there show the sweep; the user's own strip is as it was" \
            [list $t $sel $r [ms_cur $key] $s] \
            {ok 1 1 ac {{v(b) 1 {0 6} -} {v(a) 1 {0 6} -} {v(b) 1 {0 6} -} {v(b) 1 {-9 -8} user}}}
        ms_key $key <Key-u>
        check "MS4 ...u takes out the net of that Direct Plot and nothing more" \
            [list $d [ms_strips $key] [pcall wviewer::history_depth $key]] \
            {{2 0} {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -} {v(b) 1 {-9 -8} user}} {2 1}}
        check "MS4 no background error" $::ms_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group MS5 {
        set key [ms_saved_ac ms5]
        ms_axes $key 2 {x1 1e-9 x2 1e-8}
        ms_select_saved $key
        pcall wviewer::set_plot_mode multi $key
        set r [pcall ase::ui::pd_finish $key ac v(a) v(b)]
        update
        check "MS5 Plot Difference of two nets in that state: the strip it made shows the whole sweep too" \
            [list $r [ms_cur $key] [lmap e [ms_strips $key] {lrange $e 1 3}]] \
            {1 ac {{1 {0 6} -} {1 {0 6} -} {1 {0 6} -} {1 {-9 -8} user}}}
        check "MS5 no background error" $::ms_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group MS6 {
        set key [ms_three ms6]
        ms_axes $key 2 {x1 1e-9 x2 1e-8}
        ms_select $key ac
        ms_key $key <Control-Key-r>
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 3 v(a)]
        update
        check "MS6 the same by hand: after Ctrl-R onto the AC result, Graph > Add Graph and a trace on the new strip: it shows the whole sweep (it read X -9 .. -8, nothing drawn)" \
            [list $r [ms_cur $key] [ms_strips $key]] \
            {{} ac {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -} {v(b) 1 {-9 -8} user} {v(a) 1 {0 6} -}}}
        check "MS6 no background error" $::ms_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group MS7 {
        set key [ms_base ms7 ac]
        ms_axis $key 2 {Linear X}
        ms_axes $key 2 {x1 1e3 x2 1e6}
        ms_select $key tran
        ms_key $key <Control-Key-r>
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 3 v(a)]
        update
        check "MS7 the other direction: AC in view, a strip set to Linear X with X typed 1k .. 1Meg, Ctrl-R onto the transient, a trace on a new strip: it shows the whole transient, 0 to 10 ns (it read 1000 s .. 1e6 s, nothing drawn)" \
            [list $r [ms_cur $key] [ms_strips $key]] \
            {{} tran {{v(a) 0 {0 1e-08} -} {v(b) 0 {0 1e-08} -} {v(b) 0 {1000 1e+06} user} {v(a) 0 {0 1e-08} -}}}
        check "MS7 no background error" $::ms_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group MS8 {
        ## a run that ends: its plot makes the strip of its row again, in the
        ## subwindow that holds the user's strip
        set key [ms_session ms8 tbms {{name A expr v(a) save 1 plot 1}}]
        ms_both $::ms_raw 1.0
        ms_finished $key
        ms_ready $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 v(b)
        pcall wviewer::add_trace $key 2 v(b)
        update
        ms_axis $key 2 {Log X}
        ms_axes $key 2 {x1 1e-9 x2 1e-8}
        pcall ase::session_update $key [dict replace [ase::session_state $key] analyses $::ms_an_ac]
        file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
        ms_finished $key
        ## (item V of the tenth round, issue 2083: the row held `{0 6}` for the
        ## user's strip: the run's plot blanked the X it stored. The user's
        ## answer of 2026-12-08 keeps a range typed on a strip whose kind the
        ## user set, at a run as at a reload; it still hands no window on.)
        check "MS8 a transient plotted by a run, two strips by hand, the typed X on the user's Log X strip, then an AC run that ends: the strip its plot fills and the plain strip beside it show the whole sweep on a logarithmic X, as before; the user's strip keeps the range typed on it (issue 2083; before: the run's plot blanked it and the strip showed the sweep) and hands no window on" \
            [list [ms_cur $key] [ms_strips $key]] \
            {ac {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -} {v(b) 1 {-9 -8} user}}}
        check "MS8 no background error" $::ms_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group MS9 {
        set key [ms_base ms9 ac]
        set t [ms_axes $key 1 {x1 1e3 x2 1e5}]
        set x1 [ms_x $key 1]
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 3 v(a)]
        update
        check "MS9 the ruling of 2026-11-16 holds where nobody set a kind: AC in view, X typed 1k .. 100k on a plain strip, a trace on a new strip: the new strip comes up at that window" \
            [list $t $r $x1 [ms_x $key 3] [ms_by $key]] {ok {} {3 5} {3 5} {- - - -}}
        check "MS9 no background error" $::ms_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
} else {
    puts "skip: MS4 to MS9 need a display (the real viewer, Graph > Axes..., a real Ctrl-R)"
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
