# Issue 2024: a noise result takes a logarithmic X, as an AC result does.
#
# The user's card (answered 2026-12-08, option `log`): the viewer's rule was a
# logarithmic X for an AC result alone; a noise result picked by Path in
# Results > Select and brought with Ctrl-R was drawn on a linear X,
# `1 .. 1e+06` ("a spectrum from 1 Hz to 1 MHz on a linear axis shows only its
# last decade"). The rule is wviewer::axis_hint, asked at every door: a trace
# on a fresh strip (a run's plot, Direct Plot, the Add Trace dialog), and the
# follow at a load (Ctrl-R, the plot button with nothing ticked, the viewer's
# bar). Only a noise result that is versus frequency: the one-point totals of
# the analysis have none (wviewer::axis_simtype).
#
#   NX1  pure, both arms: the rule, and an AC result reads as it did
#   NX2  pure: the follow (wviewer::strips_follow) and the user's mark
#   NX3  both arms: which results are versus frequency (wviewer::axis_simtype)
#   NX4  display: a trace of a noise result on a fresh strip
#   NX5  display: the card: a transient, a noise result by Path, Ctrl-R; back
#   NX6  display: the viewer's bar; the plot button with nothing ticked
#   NX7  display: the user's Linear X on a noise strip stays, and its mark
#   NX8  display: the totals alone move no strip to a logarithmic X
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
set scratch [test_scratch wave_noise_2024]
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::nx_bg {}
proc bgerror {msg} { lappend ::nx_bg $msg }
proc nx_tran {path tend amp {np 41}} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: nx fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {$tend * $i / ($np - 1.0)}]
        set a [expr {$amp * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q3 [list $t $a [expr {$amp - $a}]]]
    }
    close $f
}
## a results file that holds a transient and an AC analysis
proc nx_both {path amp} {
    nx_tran $path 10e-9 $amp
    set f [open $path a]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: nx fixture\nDate: Mon Dec  7 00:00:00  2026\nPlotname: AC Analysis\nFlags: complex\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {$amp / (1.0 + $i)}]
        puts -nonewline $f [binary format q6 [list $fr 0.0 $m 0.0 [expr {2 * $m}] 0.0]]
    }
    close $f
}
set ::nx_an_both {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
set ::nx_an_ac {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 points 10 start 1 stop 1e6} {type tran enabled 0 stop 10n step 100p}}
set ::nx_an_tran {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}
proc nx_session {sub cell {outs {}}} {
    set an $::nx_an_both
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::nx_raw [file join $d ${cell}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib nx cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key nx/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc nx_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc nx_drw {key} { return [wviewer::window_for $key].drw }
proc nx_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## what the strips SHOW: the Log X of each, the X window drawn on each, whose kind
proc nx_logs {key} { return [lmap G [nx_gs $key] {expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}}] }
proc nx_by {key} { return [lmap G [nx_gs $key] {wviewer::dget $G xkindby -}] }
proc nx_x {key gi} {
    if {[catch {
        xschem new_schematic switch [nx_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi x1]] [format %.4g [xschem getprop rect 2 $gi x2]]]
    } e]} { return ERR:$e }
    return $r
}
proc nx_y {key gi} {
    if {[catch {
        xschem new_schematic switch [nx_drw $key]
        set r [list [format %.4g [xschem getprop rect 2 $gi y1]] [format %.4g [xschem getprop rect 2 $gi y2]]]
    } e]} { return ERR:$e }
    return $r
}
proc nx_xs {key} { set o {} ; set i -1 ; foreach G [nx_gs $key] { incr i ; lappend o [nx_x $key $i] } ; return $o }
proc nx_cur {key} {
    if {[catch {
        xschem new_schematic switch [nx_drw $key]
        set r [xschem raw sim_type]
    } e]} { return ERR:$e }
    return $r
}
## a real key press on the viewer canvas, the keyboard there first
proc nx_key {key seq} {
    set drw [nx_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    update
    set had [expr {[test_keyboard_where $drw] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
## the dialog's Select of a row of the session's own results file
proc nx_select {key type} {
    pcall ase::ui::rsel_arm $key $::nx_raw $type lastrun
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
## the axis menu's entry `label` on strip gi, invoked
proc nx_axis {key gi label} {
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
proc nx_base {sub {inview tran}} {
    set key [nx_session $sub tbnx]
    nx_both $::nx_raw 1.0
    pcall wviewer::open $key
    nx_ready $key
    pcall wviewer::attach_raw $key $::nx_raw $inview
    pcall wviewer::add_trace $key 0 v(a)
    pcall wviewer::add_graph $key
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 2 v(b)
    update
    pcall wviewer::clear_history $key
    return $key
}
## Graph > Axes... on strip gi: the fields typed, OK pressed
proc nx_axes {key gi fields} {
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
proc nx_stored {key gi} {
    set G [lindex [nx_gs $key] $gi]
    return [list [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}]]
}
## the traces of each strip, by name
proc nx_trs {key} { return [lmap G [nx_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}}] }

## a noise result as the simulator writes it: the spectral density curves
## (versus frequency, 1 Hz to 1 MHz), then with `totals` the one-point totals
proc nx_noise {path {totals 1}} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 21
    puts -nonewline $f "Title: nx fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\tgrid=3\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        set m [expr {1e-6 / (1.0 + $i)}]
        puts -nonewline $f [binary format q3 [list $fr $m [expr {2 * $m}]]]
    }
    close $f
    if {$totals} { nx_totals $path a }
}
## the totals alone (`Integrated Noise`: one point, no frequency)
proc nx_totals {path {mode w}} {
    set f [open $path $mode]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: nx fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Integrated Noise\nFlags: real\nNo. Variables: 2\nNo. Points: 1\nVariables:\n\t0\tv(onoise_total)\tvoltage\n\t1\tv(inoise_total)\tvoltage\nBinary:\n"
    puts -nonewline $f [binary format q2 [list 1e-5 2e-5]]
    close $f
}
proc nx_t {vec {st {}}} {
    set t [dict create expr $vec name $vec vec $vec color 4]
    if {$st ne {}} { dict set t rawfile /x/kept.raw@held1 ; dict set t sim_type $st }
    return $t
}
proc nx_g {vec logx x1 x2 {by {}} {st {}}} {
    set G [dict create traces [list [nx_t $vec $st]] logx $logx x1 $x1 x2 $x2]
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
proc nx_fo {gs filled st} {
    set r [pcall wviewer::strips_follow $gs $filled $st]
    if {[llength $r] != 2} { return $r }
    return [list [lmap G [lindex $r 0] {list [wviewer::dget $G logx -] [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}] [wviewer::dget $G xkindby -]}] [lindex $r 1]]
}

# ----------------------------------------------------------------------------
# NX1 to NX3: both arms
# ----------------------------------------------------------------------------
group NX1 {
    check "NX1 the plot's own axis for a strip of a noise result is a logarithmic X (it was linear); no unit is given; a trace drawn against an X column of its own, and a strip with no trace, stay linear" \
        [list [pcall wviewer::axis_hint noise {onoise_spectrum}] [pcall wviewer::axis_hint noise {onoise_spectrum inoise_spectrum}] \
              [pcall wviewer::axis_hint noise {w} {mysweep}] [pcall wviewer::axis_hint noise {}]] \
        {{logx 1 yunit {}} {logx 1 yunit {}} {logx 0 yunit {}} {logx 0 yunit {}}}
    check "NX1 an AC result reads as it did (a logarithmic X, the unit its traces share), and a transient, a DC sweep and an operating point stay linear" \
        [list [pcall wviewer::axis_hint ac {v(a)}] [pcall wviewer::axis_hint ac {{db(v(a))}}] [pcall wviewer::axis_hint tran {v(a)}] \
              [pcall wviewer::axis_hint dc {v(a)}] [pcall wviewer::axis_hint op {v(a)}] [pcall wviewer::axis_hint {} {v(a)}]] \
        {{logx 1 yunit {}} {logx 1 yunit dB} {logx 0 yunit {}} {logx 0 yunit {}} {logx 0 yunit {}} {logx 0 yunit {}}}
    check "NX1 a trace on a fresh strip of a noise result: the strip turns logarithmic and a range kept from the linear axis goes; a strip that already held a trace keeps the kind it has" \
        [list [lmap k {logx x1 x2} {wviewer::dget [pcall wviewer::axis_apply [nx_g onoise_spectrum 0 0 1e-8] 1 noise] $k ?}] \
              [lmap k {logx x1 x2} {wviewer::dget [pcall wviewer::axis_apply [nx_g onoise_spectrum 0 0 1e-8] 0 noise] $k ?}]] \
        {{1 {} {}} {0 0 1e-8}}
}
group NX2 {
    check "NX2 the follow at a load (Ctrl-R, the plot button with nothing ticked, the viewer's bar): a transient's strips brought to a noise result take the logarithmic X with an automatic window (they stayed linear); the strip whose kind the user set is left" \
        [nx_fo [list [nx_g a 0 0 1e-8] [nx_g b 0 {} {}] [nx_g c 0 {} {} user]] {} noise] \
        {{{1 {} {} -} {1 {} {} -} {0 {} {} user}} {0 1}}
    check "NX2 the way back, a noise result's strips brought to a transient: linear again" \
        [nx_fo [list [nx_g a 1 0 6] [nx_g b 1 {} {}]] {} tran] {{{0 {} {} -} {0 {} {} -}} {0 1}}
    check "NX2 noise brought to AC and AC to noise move no strip: both are logarithmic" \
        [list [nx_fo [list [nx_g a 1 0 6]] {} ac] [nx_fo [list [nx_g a 1 0 6]] {} noise]] {{{{1 0 6 -}} {}} {{{1 0 6 -}} {}}}
    check "NX2 a waveform kept on an earlier noise run, on a linear strip under a transient in view, takes the logarithmic X of what it shows" \
        [nx_fo [list [nx_g a 0 {} {} {} noise]] {} tran] {{{1 {} {} -}} 0}
    check "NX2 the user's mark stands only for a kind that differs from the plot's own: Linear X set on a noise strip is the user's (it was no mark: linear was the plot's own), Log X set there is not" \
        [list [wviewer::dget [pcall wviewer::xkind_user [nx_g a 0 {} {}] noise] xkindby -] [wviewer::dget [pcall wviewer::xkind_user [nx_g a 1 {} {}] noise] xkindby -] \
              [wviewer::dget [pcall wviewer::xkind_user [nx_g a 1 {} {}] tran] xkindby -]] \
        {user - user}
}
group NX3 {
    check "NX3 a record with no vector names and no viewer to look it up in answers the linear side" \
        [list [pcall wviewer::axis_simtype [dict create type noise idx 1]] [pcall wviewer::axis_simtype [dict create type noise idx 1] nosuchviewer]] {op op}
    check "NX3 versus frequency or not, of a database named by a trace: a noise result whose X is `frequency` is asked as noise, one whose X is another vector (the totals) as an operating point; every other analysis as it is" \
        [list [pcall wviewer::axis_simtype [dict create type noise names {frequency onoise_spectrum}]] \
              [pcall wviewer::axis_simtype [dict create type noise names {FREQUENCY onoise_spectrum}]] \
              [pcall wviewer::axis_simtype [dict create type noise names {v(onoise_total) v(inoise_total)}]] \
              [pcall wviewer::axis_simtype [dict create type noise names {}]] \
              [pcall wviewer::axis_simtype [dict create type ac names {frequency v(a)}]] \
              [pcall wviewer::axis_simtype [dict create type tran names {time v(a)}]]] \
        {noise noise op op ac tran}
    set nf [file join $scratch nz.raw]
    set tf [file join $scratch tot.raw]
    nx_noise $nf
    nx_totals $tf
    catch {xschem raw clear}
    set r1 [pcall xschem raw read $nf noise]
    set a [list [pcall xschem raw sim_type] [lindex [split [pcall xschem raw list] "\n"] 0] [pcall wviewer::axis_simtype {}]]
    catch {xschem raw clear}
    set r2 [pcall xschem raw read $tf noise]
    set b [list [pcall xschem raw sim_type] [lindex [split [pcall xschem raw list] "\n"] 0] [pcall wviewer::axis_simtype {}]]
    catch {xschem raw clear}
    check "NX3 of the data in view: a noise result as the simulator writes it (the curves, then the totals) is versus frequency; a file that holds the totals alone, read as noise, is not" \
        [list $a $b] {{noise frequency noise} {noise v(onoise_total) op}}
}

# ----------------------------------------------------------------------------
# NX4 to NX8: the real viewer
# ----------------------------------------------------------------------------
proc nx_strips {key} {
    set o {}
    set i -1
    foreach G [nx_gs $key] {
        incr i
        lappend o [list [lmap t [wviewer::dget $G traces {}] {wviewer::dget $t expr ?}] \
                        [expr {[string is true -strict [wviewer::dget $G logx 0]] ? 1 : 0}] [nx_x $key $i] [wviewer::dget $G xkindby -]]
    }
    return $o
}
## Results > Select of a file typed as Path
proc nx_select_path {key path type} {
    pcall ase::ui::rsel_arm $key $path $type path
    set r [pcall ase::ui::rsel_commit $key]
    update
    return $r
}
if {$GUI} {
    group NX4 {
        set key [nx_session nx4 tbnx]
        nx_noise $::nx_raw
        pcall wviewer::open $key
        nx_ready $key
        pcall wviewer::attach_raw $key $::nx_raw noise
        set r [pcall wviewer::add_trace $key 0 onoise_spectrum]
        pcall wviewer::add_graph $key
        set r2 [pcall wviewer::add_trace $key 1 inoise_spectrum]
        update
        check "NX4 a trace of a noise result on a fresh strip: the strip is logarithmic and shows the sweep decade by decade, 1 Hz to 1 MHz (it showed 1 .. 1e+06 on a linear X)" \
            [list $r $r2 [nx_cur $key] [nx_strips $key]] \
            {{} {} noise {{onoise_spectrum 1 {0 6} -} {inoise_spectrum 1 {0 6} -}}}
        check "NX4 no background error" $::nx_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
        ## a trace of a noise result that is NOT the data in view: a second
        ## database loaded beside the transient, its vector asked for by name
        set key [nx_session nx4b tbnx]
        nx_tran $::nx_raw 10e-9 1.0
        set nf [file join [file dirname $::nx_raw] beside_noise.raw]
        nx_noise $nf
        pcall wviewer::open $key
        nx_ready $key
        pcall wviewer::attach_raw $key $::nx_raw tran
        pcall wviewer::add_trace $key 0 v(a)
        pcall xschem new_schematic switch [nx_drw $key]
        set rr [pcall xschem raw read $nf noise]
        pcall xschem raw switch 0
        pcall wviewer::add_graph $key
        set r [pcall wviewer::add_trace $key 1 onoise_spectrum]
        update
        check "NX4 a noise result loaded beside the transient in view, its vector plotted by name on a fresh strip: that strip is logarithmic, the transient's strip linear (the record a name search answers carries no vector names: the database is looked up by its index)" \
            [list $rr $r [nx_cur $key] [nx_logs $key] [lmap G [nx_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t sim_type -}}]] \
            {1 {} tran {0 1} {- noise}}
        ## (issue 2073: the strip takes the range of its own result's X and
        ## stores it; it showed the range of both files, -9.602 .. 6)
        check "NX4 ...and the window DRAWN on that strip is the sweep of its own result, 1 Hz to 1 MHz, which the strip stores (issue 2073); the transient's strip beside it stores none: it is automatic and reads the range of both files, as every automatic strip does once a second file is read (the older rule, not changed)" \
            [list [nx_x $key 1] [lmap v [nx_stored $key 1] {format %.4g $v}] [nx_stored $key 0]] {{0 6} {0 6} {{} {}}}
        check "NX4 no background error (the second database)" $::nx_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group NX5 {
        set key [nx_base nx5 tran]
        nx_axis $key 2 {Log X}
        set nf [file join [file dirname $::nx_raw] picked_noise.raw]
        nx_noise $nf
        set d [pcall wviewer::history_depth $key]
        set sel [nx_select_path $key $nf noise]
        set s0 [nx_strips $key]
        set had [nx_key $key <Control-Key-r>]
        set s1 [nx_strips $key]
        set d1 [pcall wviewer::history_depth $key]
        check "NX5 the card: a transient on three strips (the third on the user's own Log X), a noise result picked by Path in Results > Select: nothing moves; then Ctrl-R in the viewer: the two plain strips take the logarithmic X and show the whole sweep, 1 Hz to 1 MHz (they showed 1 .. 1e+06 on a linear X); the user's own strip keeps its kind; no undo step" \
            [list $sel $had $s0 [nx_cur $key] $s1 [expr {$d eq $d1}]] \
            {1 1 {{v(a) 0 {0 1e-08} -} {v(b) 0 {0 1e-08} -} {v(b) 1 {-9.602 -8} user}} noise {{v(a) 1 {0 6} -} {v(b) 1 {0 6} -} {v(b) 1 {0 6} user}} 1}
        nx_select $key tran
        nx_key $key <Control-Key-r>
        check "NX5 ...and the way back, the transient selected again and Ctrl-R: linear again, the user's own strip logarithmic still" \
            [list [nx_cur $key] [nx_logs $key] [lrange [nx_xs $key] 0 1] [nx_by $key]] {tran {0 0 1} {{0 1e-08} {0 1e-08}} {- - user}}
        check "NX5 no background error" $::nx_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group NX6 {
        set key [nx_base nx6 tran]
        set nf [file join [file dirname $::nx_raw] other_noise.raw]
        nx_noise $nf
        set r [pcall wviewer::rawbar_load $key $nf]
        update
        check "NX6 a noise result typed in the viewer's own bar over the transient: every strip takes the logarithmic X and shows the whole sweep" \
            [list $r [nx_cur $key] [nx_logs $key] [nx_xs $key]] {1 noise {1 1 1} {{0 6} {0 6} {0 6}}}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
        set key [nx_base nx6b tran]
        nx_select_path $key $nf noise
        pcall ase::ui::plot_outputs $key
        update
        check "NX6 ...and picked by Path, then the plot button with no output ticked: the same" \
            [list [nx_cur $key] [nx_logs $key] [nx_xs $key]] {noise {1 1 1} {{0 6} {0 6} {0 6}}}
        check "NX6 no background error" $::nx_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group NX7 {
        set key [nx_session nx7 tbnx]
        nx_noise $::nx_raw
        pcall wviewer::open $key
        nx_ready $key
        pcall wviewer::attach_raw $key $::nx_raw noise
        pcall wviewer::add_trace $key 0 onoise_spectrum
        pcall wviewer::add_graph $key
        pcall wviewer::add_trace $key 1 inoise_spectrum
        update
        set a [nx_axis $key 1 {Linear X}]
        set s1 [nx_strips $key]
        nx_key $key <Control-Key-r>
        set s2 [nx_strips $key]
        nx_axis $key 1 {Log X}
        check "NX7 Linear X chosen in the axis menu of a noise strip is the user's own kind: the strip is linear, 1 .. 1e+06, and marked; Ctrl-R on the same result leaves it; Log X chosen again takes the mark off" \
            [list $a $s1 $s2 [nx_strips $key]] \
            {1 {{onoise_spectrum 1 {0 6} -} {inoise_spectrum 0 {1 1e+06} user}} {{onoise_spectrum 1 {0 6} -} {inoise_spectrum 0 {1 1e+06} user}} {{onoise_spectrum 1 {0 6} -} {inoise_spectrum 1 {0 6} -}}}
        check "NX7 no background error" $::nx_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
    group NX8 {
        set key [nx_base nx8 tran]
        set tf [file join [file dirname $::nx_raw] totals.raw]
        nx_totals $tf
        set r [pcall wviewer::rawbar_load $key $tf]
        update
        check "NX8 a file that holds the totals alone (one point, no frequency) typed in the viewer's bar over the transient: no strip turns logarithmic" \
            [list [nx_logs $key] [nx_by $key]] {{0 0 0} {- - -}}
        check "NX8 no background error" $::nx_bg {}
        catch {wviewer::close $key}
        catch {ase::session_close $key}
    }
} else {
    puts "skip: NX4 to NX8 need a display (the real viewer, a real Ctrl-R, the axis menu)"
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
