# tests/headless/test_noise_spectra_log_y_2208.tcl -- issue 2208: the strip
# of a noise spectrum is logarithmic in Y.
#
# The user's card
# (`three-things-of-the-noise-plot-that-your-card-did-not-ask`, answered
# `log-y`: "A logarithmic Y for the spectra"): the strips of the spectra were
# linear in Y, and two spectra of different size on one strip left the smaller
# one flat on the X axis. The other two things of the card (a strip for each
# spectrum in single plot mode, noise beside AC) are not built.
#
# Issue    doc/claude/issues/2208-*.md
# Code     src/wave_viewer.tcl wviewer::axis_hint_logy, wviewer::spectrum_name,
#          wviewer::axis_apply
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#          (their headers); tests/headless/data/noise_stock_ngspice_2146.raw (a
#          noise run of stock ngspice: 61 points of two spectra, and the totals)
#
# Bands (both arms)
#   V2208-A  the PURE questions: which trace text is a spectrum by name, which
#            strip the rule makes logarithmic in Y, what it does to a strip's
#            model; wviewer::axis_hint's answer keeps its two keys
#   V2208-1  a run with noise alone and two spectra ticked: one strip in single
#            plot mode, logarithmic in Y (the model; with a display the strip
#            on screen, and both spectra inside its Y window); a strip each in
#            multi plot mode; the plot button
# Bands (display arm only)
#   V2208-4  the card's picture: two spectra a thousand times apart on one
#            strip, both inside its Y window
#   V2208-2  Linear Y picked in the strip's axis menu is taken, one step of
#            the undo; `u` gives the logarithmic Y back; the pick is kept at
#            the plot button and at the next run
#   V2208-3  AS BEFORE: a formula over a spectrum, typed in Graph > Add
#            Trace's way, comes on a linear Y; a spectrum added to a strip
#            that holds traces leaves that strip's Y as it is
#   V2208-5  A SHARE THAT IS ZERO AT EVERY FREQUENCY (a real noise run writes
#            them: the flicker share of a resistor) does not make a fresh
#            strip logarithmic in Y; put on a strip that is logarithmic it
#            cannot be drawn, and ONE sentence names it and Linear Y; a share
#            with a single zero sample is a spectrum like any other
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_noise_spectra_log_y_2208
#   tests/headless/run_suites.sh test_noise_spectra_log_y_2208
#   tests/headless/run_suites.sh --logdir test_noise_spectra_log_y_2208

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch noise_spectra_log_y_2208]
set ::autosave_backup 0

set D [file join [file normalize [file dirname [info script]]] data]
set F_NOISE [file join $D noise_stock_ngspice_2146.raw]
## a noise run of ngspice over a four-device circuit, every device's shares
## written: six of them are zero at every frequency
set F_ZERO [file join $D noise_zero_shares_2208.raw]
set A_OFF  {{type op enabled 0} {type dc enabled 0} {type ac enabled 0 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set A_NZ   [concat $A_OFF {{type noise enabled 1 out v(out) insrc V1 sweep dec points 10 start 1 stop 1e6}}]
set R_ON  {name on expr onoise_spectrum plot 1 save 0}
set R_IN  {name inz expr inoise_spectrum plot 1 save 0}

## a session whose viewer can come up: the real one with a display, the model without
proc ly_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc ly_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        catch {update}
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
## the Log Y of each strip that holds a trace, as the model says it
proc ly_logy {key} {
    set o {}
    foreach G [rw_gs $key] {
        if {![llength [wviewer::dget $G traces {}]]} { continue }
        lappend o [expr {[string is true -strict [wviewer::dget $G logy 0]] ? 1 : 0}]
    }
    return $o
}
## what the strip gi on screen holds: its `logy` and its Y window
proc ly_rect {key gi} {
    if {[catch {
        xschem new_schematic switch [rw_drw $key]
        set r [list [xschem getprop rect 2 $gi logy] [xschem getprop rect 2 $gi y1] [xschem getprop rect 2 $gi y2]]
    } e]} { return ERR:$e }
    return $r
}
## the smallest and the largest sample above zero of a vector of the result in view
proc ly_range {key vec} {
    if {[catch {
        xschem new_schematic switch [rw_drw $key]
        set vs [xschem raw values $vec]
    } e]} { return ERR:$e }
    set lo {} ; set hi {}
    foreach v $vs {
        if {![string is double -strict $v] || $v <= 0} { continue }
        if {$lo eq {} || $v < $lo} { set lo $v }
        if {$hi eq {} || $v > $hi} { set hi $v }
    }
    return [list $lo $hi]
}
## a noise result as the simulator writes one: 21 points from 1 Hz to 1 MHz,
## the output spectrum falling from 1e-6, the input-referred one rising from
## 1e-9 (a thousand times apart at the first point)
proc ly_noise_file {path} {
    set f [open $path w] ; fconfigure $f -translation binary ; set np 21
    puts -nonewline $f "Title: v2208 fixture\nDate: Sat Dec 12 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tinoise_spectrum\tvoltage-density\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        puts -nonewline $f [binary format q3 [list $fr [expr {1e-6 / (1.0 + $i)}] [expr {1e-9 * (1.0 + 0.2 * $i)}]]]
    }
    close $f
}
## the same with a share that is zero at ONE frequency
proc ly_noise_gap_file {path} {
    set f [open $path w] ; fconfigure $f -translation binary ; set np 21
    puts -nonewline $f "Title: v2208 fixture\nDate: Sat Dec 12 00:00:00  2026\nPlotname: Noise Spectral Density Curves\nFlags: real\nNo. Variables: 3\nNo. Points: $np\nVariables:\n\t0\tfrequency\tfrequency\n\t1\tonoise_spectrum\tvoltage-density\n\t2\tonoise_m1\tvoltage-density\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set fr [expr {pow(10.0, 6.0 * $i / ($np - 1.0))}]
        puts -nonewline $f [binary format q3 [list $fr [expr {1e-6 / (1.0 + $i)}] [expr {$i == 5 ? 0.0 : 1e-8}]]]
    }
    close $f
}
## the sentences about a curve with no value above zero that are really
## delivered while `script` runs and in the event loop's next turn (the viewer
## says its sentence once an add is over): the real wviewer::echo runs, and
## the notice channel is counted on its way (the call goes on)
set ::ly_lines {}
if {![catch {rename ::xschem::notify ::xschem::v2208_notify}]} {
    proc ::xschem::notify {msg args} { lappend ::ly_lines $msg ; return [uplevel 1 [linsert $args 0 ::xschem::v2208_notify $msg]] }
}
proc ly_said {script} {
    set ::ly_lines {}
    catch {uplevel 1 $script}
    update
    return [lsearch -all -inline -glob $::ly_lines {*no value above zero*}]
}
proc ly_depth {key} { set n -1 ; catch {set n [llength $::wviewer::undo_hist($key)]} ; return $n }
proc ly_G {args} { return [dict replace [wviewer::empty_graph] {*}$args] }
proc ly_tr {ex} { return [dict create expr $ex name {} vec $ex color 4] }

# ------------------------------------------------------------ both arms
group V2208-A {
    check "V2208-A1 PURE: a noise spectrum BY NAME: `onoise_spectrum`, `inoise_spectrum`, a device's share, bare, inside v( ) and in capitals; a total, a net, a formula over a spectrum and an empty text are none" \
        [lmap e {onoise_spectrum inoise_spectrum v(onoise_spectrum) onoise.m1.id ONOISE_SPECTRUM { inoise_spectrum } onoise_total inoise_total v(onoise_total) v(out) out {onoise_spectrum db20()} {onoise_spectrum inoise_spectrum /} {}} {pcall wviewer::spectrum_name $e}] \
        {1 1 1 1 1 1 0 0 0 0 0 0 0 0}
    check "V2208-A2 PURE: the strips the plot's own rule makes logarithmic in Y: a noise result whose every trace is a spectrum by name; not a strip with a net or a formula on it, not a trace against its own X column, not an empty strip, not another analysis" \
        [list [pcall wviewer::axis_hint_logy noise {onoise_spectrum}] [pcall wviewer::axis_hint_logy noise {onoise_spectrum inoise_spectrum}] \
              [pcall wviewer::axis_hint_logy noise {onoise_spectrum v(out)}] [pcall wviewer::axis_hint_logy noise {{onoise_spectrum db20()}}] \
              [pcall wviewer::axis_hint_logy noise {onoise_spectrum} {mysweep}] [pcall wviewer::axis_hint_logy noise {}] \
              [pcall wviewer::axis_hint_logy ac {onoise_spectrum}] [pcall wviewer::axis_hint_logy tran {onoise_spectrum}] \
              [pcall wviewer::axis_hint_logy op {onoise_spectrum}] [pcall wviewer::axis_hint_logy {} {onoise_spectrum}]] \
        {1 1 0 0 0 0 0 0 0 0}
    check "V2208-A3 PURE: a FRESH strip that takes a spectrum of a noise result is logarithmic in Y and a Y range kept from the linear axis is blanked; a strip that held traces keeps its Y as it is" \
        [list [lmap k {logy y1 y2 logx} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr onoise_spectrum]] y1 0 y2 2] 1 noise] $k ?}] \
              [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr v(out)] [ly_tr onoise_spectrum]] y1 0 y2 2] 0 noise] $k ?}]] \
        {{1 {} {} 1} {0 0 2}}
    check "V2208-A3 AS BEFORE: a fresh strip of a formula over a spectrum, of an AC trace and of a transient trace stays linear in Y with its range; a strip that is logarithmic in Y already keeps its range; a digital strip is never made logarithmic" \
        [list [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr {onoise_spectrum db20()}]] y1 0 y2 2] 1 noise] $k ?}] \
              [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr v(a)]] y1 0 y2 2] 1 ac] $k ?}] \
              [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr v(a)]] y1 0 y2 2] 1 tran] $k ?}] \
              [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr onoise_spectrum]] logy 1 y1 -9 y2 -6] 1 noise] $k ?}] \
              [lmap k {logy digital} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr onoise_spectrum]] digital 1] 1 noise] $k ?}]] \
        {{0 0 2} {0 0 2} {0 0 2} {1 -9 -6} {0 1}}
    check "V2208-A5 PURE: a spectrum with NO SAMPLE ABOVE ZERO (the caller's `pos` 0) does not make a fresh strip logarithmic in Y: the strip stays linear with its range, as before the issue; one with a sample above zero does; the sentence for such a curve on a logarithmic strip names the curve and Linear Y" \
        [list [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr onoise_r1_1overf]] y1 0 y2 2] 1 noise 0] $k ?}] \
              [lmap k {logy y1 y2} {wviewer::dget [pcall wviewer::axis_apply [ly_G traces [list [ly_tr onoise_r1_1overf]] y1 0 y2 2] 1 noise 1] $k ?}] \
              [string match {*'onoise_r1_1overf' has no value above zero*logarithmic Y axis*Linear Y*} [pcall wviewer::logy_zero_text onoise_r1_1overf]]] \
        {{0 0 2} {1 {} {}} 1}
    check "V2208-A6 PURE: the sentence for SEVERAL curves of one add names the first, counts the others and is one sentence; for one curve it is word for word the single one" \
        [list [pcall wviewer::logy_zero_text z1 5] [pcall wviewer::logy_zero_text z1 0] [pcall wviewer::logy_zero_text z1]] \
        [list "wviewer: 'z1' and 5 more have no value above zero, so they cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see them." \
              "wviewer: 'z1' has no value above zero, so it cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see it." \
              "wviewer: 'z1' has no value above zero, so it cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see it."]
    check "V2208-A4 AS BEFORE: wviewer::axis_hint answers its two keys and no third (the Y scale is a question of its own)" \
        [list [pcall wviewer::axis_hint noise {onoise_spectrum}] [pcall wviewer::axis_hint ac {v(o)}]] {{logx 1 yunit {}} {logx 1 yunit {}}}
}

group V2208-1 {
    set key [ly_open l1 [list $R_ON $R_IN] $A_NZ]
    file copy -force $F_NOISE $::rw_raw
    ws_results $key
    rw_hush
    rw_finished $key
    check "V2208-1 A RUN WITH NOISE ALONE AND TWO SPECTRA TICKED: one strip in single plot mode, both rows on it, on a logarithmic X, and LOGARITHMIC IN Y (before: linear in Y)" \
        [list [pcall wviewer::plot_mode $key] [rw_legend $key] [rw_logs $key] [ly_logy $key]] {single {{on inz}} 1 1}
    if {$GUI} {
        lassign [ly_rect $key 0] lg y1 y2
        check "V2208-1 (display) THE STRIP ON SCREEN is logarithmic in Y, and its Y window is one of powers of ten around the spectra (a few nV per root hertz: between -12 and -6)" \
            [list $lg [expr {[string is double -strict $y1] && [string is double -strict $y2] && $y1 < $y2}] [expr {$y1 > -12 && $y2 < -6}]] {1 1 1}
    } else {
        puts "skip: V2208-1 (display) needs a display (the strip on screen and its Y window)"
    }
    ## multi plot mode: a strip each
    catch {unset ::wviewer::lastread($key)}
    pcall wviewer::set_plot_mode multi $key
    rw_hush
    rw_finished $key
    check "V2208-1 in multi plot mode each spectrum has a strip of its own, each logarithmic in Y" \
        [list [pcall wviewer::plot_mode $key] [lsort [concat {*}[rw_legend $key]]] [ly_logy $key]] {multi {inz on} {1 1}}
    pcall wviewer::set_plot_mode single $key
    rw_hush
    rw_plot $key
    check "V2208-1 the plot button draws the same two spectra on one strip, logarithmic in Y" \
        [list [lsearch -all -inline -not -exact [rw_legend $key] {}] [ly_logy $key]] {{{on inz}} 1}
    check "V2208-1 no background error" $::rw_bg {}
    ly_close $key
}

if {$GUI} {
    group V2208-4 {
        ## the card's picture: two spectra a thousand times apart on one strip
        set key [ly_open l4 [list $R_ON $R_IN] $A_NZ]
        ly_noise_file $::rw_raw
        ws_results $key
        rw_finished $key
        lassign [ly_rect $key 0] lg y1 y2
        lassign [ly_range $key onoise_spectrum] olo ohi
        lassign [ly_range $key inoise_spectrum] ilo ihi
        check "V2208-4 fixture: a noise result of two spectra of different size (the largest sample of one a hundred times the largest of the other, or more), both on ONE strip" \
            [list [rw_legend $key] [expr {$olo > 0 && $ilo > 0}] [expr {$ohi / $ihi >= 100}]] {{{on inz}} 1 1}
        check "V2208-4 TWO SPECTRA OF DIFFERENT SIZE ON ONE STRIP: the strip on screen is logarithmic in Y and its Y window, in powers of ten, reaches from the smaller spectrum's lowest sample to the larger one's highest (on the linear Y the smaller one lay flat on the X axis)" \
            [list $lg [expr {[string is double -strict $y1] && [string is double -strict $y2] && $y1 < $y2}] \
                  [expr {$y1 <= log10($ilo) + 1e-6}] [expr {$y2 >= log10($ohi) - 1e-6}] [expr {$y2 - $y1 < 12}]] {1 1 1 1 1}
        check "V2208-4 no background error" $::rw_bg {}
        ly_close $key
    }
    group V2208-2 {
        set key [ly_open l2 [list $R_ON $R_IN] $A_NZ]
        file copy -force $F_NOISE $::rw_raw
        ws_results $key
        rw_finished $key
        pcall wviewer::clear_history $key
        set d0 [ly_depth $key]
        set r [pcall wviewer::set_axis_scale $key 0 y 0]
        update
        set lin [list $r [ly_logy $key] [lindex [ly_rect $key 0] 0] [expr {[ly_depth $key] - $d0}]]
        pcall wviewer::undo $key
        update
        check "V2208-2 LINEAR Y PICKED IN THE STRIP'S AXIS MENU is taken (the strip is linear in Y, on screen too) and is one step of the undo; `u` gives the logarithmic Y back" \
            [list $lin [ly_logy $key] [lindex [ly_rect $key 0] 0]] {{1 0 0 1} 1 1}
        ## the pick is kept where the strip is filled again (the older rule of
        ## a refilled strip: it gets back the Y scale it showed)
        pcall wviewer::set_axis_scale $key 0 y 0
        rw_plot $key
        set kp [ly_logy $key]
        catch {unset ::wviewer::lastread($key)}
        rw_finished $key
        check "V2208-2 LINEAR Y PICKED BY HAND IS KEPT at the plot button and at the next run (the strip is not made logarithmic in Y again)" \
            [list $kp [ly_logy $key] [lindex [ly_rect $key 0] 0]] {0 0 0}
        check "V2208-2 no background error" $::rw_bg {}
        ly_close $key
    }
    group V2208-3 {
        set key [ly_open l3 [list $R_ON] $A_NZ]
        file copy -force $F_NOISE $::rw_raw
        ws_results $key
        rw_finished $key
        ## a formula over a spectrum on a strip of its own (Graph > Add Graph, then the trace)
        pcall wviewer::add_graph $key
        set n [llength [rw_gs $key]]
        set r1 [pcall wviewer::add_trace $key [expr {$n - 1}] {onoise_spectrum db20()}]
        ## a spectrum onto a strip that holds a trace and is linear in Y
        set r2 [pcall wviewer::add_trace $key [expr {$n - 1}] inoise_spectrum]
        update
        check "V2208-3 AS BEFORE: a formula over a spectrum on a strip of its own comes on a linear Y, and a spectrum added to that strip leaves its Y linear; the run's own strip stays logarithmic in Y" \
            [list $r1 $r2 [ly_logy $key]] {{} {} {1 0}}
        ## and a spectrum typed onto a NEW strip (the Add Trace form's road): logarithmic in Y
        pcall wviewer::add_graph $key
        set r3 [pcall wviewer::add_trace $key $n inoise_spectrum]
        update
        check "V2208-3 a spectrum plotted BY HAND onto a new strip is logarithmic in Y too (one rule at every door that puts a first trace on a strip)" \
            [list $r3 [ly_logy $key] [lindex [ly_rect $key $n] 0]] {{} {1 0 1} 1}
        check "V2208-3 no background error" $::rw_bg {}
        ly_close $key
    }
    group V2208-5 {
        set key [ly_open l5 [list $R_ON] $A_NZ]
        file copy -force $F_ZERO $::rw_raw
        ws_results $key
        rw_finished $key
        check "V2208-5 fixture: a real noise result with shares that are zero at every frequency; the run's own strip holds the output spectrum, logarithmic in Y" \
            [list [ly_range $key onoise_r1_1overf] [ly_range $key onoise_m1_rd] [expr {[lindex [ly_range $key onoise_spectrum] 0] > 0}] [ly_logy $key]] {{{} {}} {{} {}} 1 1}
        pcall wviewer::add_graph $key
        set n [expr {[llength [rw_gs $key]] - 1}]
        set s1 [ly_said { set r1 [pcall wviewer::add_trace $key $n onoise_r1_1overf] }]
        update
        check "V2208-5 A SHARE THAT IS ZERO AT EVERY FREQUENCY ON A FRESH STRIP: the strip stays LINEAR in Y, in the model and on screen, and nothing is said (as before the issue; the first build of it made the strip logarithmic, reading 1e-35 to 1e-34)" \
            [list $r1 [ly_logy $key] [lindex [ly_rect $key $n] 0] [llength $s1]] {{} {1 0} 0 0}
        set s2 [ly_said { set r2 [pcall wviewer::add_trace $key $n onoise_spectrum] }]
        update
        check "V2208-5 a real spectrum added to that linear strip leaves it linear (a strip that holds traces keeps its Y), and nothing is said: both curves are drawn" \
            [list $r2 [ly_logy $key] [llength $s2]] {{} {1 0} 0}
        set s3 [ly_said { set r3 [pcall wviewer::add_trace $key 0 onoise_m1_rd] }]
        update
        check "V2208-5 A ZERO SHARE PUT ON A STRIP THAT IS LOGARITHMIC IN Y (beside the run's spectrum) cannot be drawn there: the strip stays logarithmic and the Command window is told ONE sentence that names the curve and Linear Y" \
            [list $r3 [ly_logy $key] [llength $s3] [string match {*'onoise_m1_rd' has no value above zero*Linear Y*} [lindex $s3 0]]] {{} {1 0} 1 1}
        set s4 [ly_said { set r4 [pcall wviewer::add_trace $key 0 onoise_m1_id] }]
        update
        check "V2208-5 the control: a share with values above zero added to the same strip says nothing" [list $r4 [llength $s4]] {{} 0}
        check "V2208-5 no background error" $::rw_bg {}
        ly_close $key
        ## a share with ONE zero sample is a spectrum like any other (the
        ## curve breaks at that sample on the logarithmic axis: the issue's Limits)
        set key [ly_open l6 [list $R_ON] $A_NZ]
        ly_noise_gap_file $::rw_raw
        ws_results $key
        rw_finished $key
        pcall wviewer::add_graph $key
        set n [expr {[llength [rw_gs $key]] - 1}]
        set s5 [ly_said { set r5 [pcall wviewer::add_trace $key $n onoise_m1] }]
        update
        check "V2208-5 a share with a SINGLE zero sample on a fresh strip is logarithmic in Y like any other spectrum, and nothing is said" \
            [list $r5 [ly_logy $key] [llength $s5]] {{} {1 1} 0}
        check "V2208-5 no background error (the second result)" $::rw_bg {}
        ly_close $key
    }
    group V2208-6 {
        ## ONE SENTENCE FOR ONE ADD: ASE-L's own plot of a run with the
        ## spectrum and six shares that are zero at every frequency ticked
        set ZS {onoise_m1_1overf onoise_m1_rd onoise_m1_rs onoise_r1_1overf onoise_r2_1overf onoise_rl_1overf}
        set outs [list $R_ON] ; set i 0
        foreach z $ZS { incr i ; lappend outs [list name z$i expr $z plot 1 save 0] }
        set key [ly_open l7 $outs $A_NZ]
        file copy -force $F_ZERO $::rw_raw
        ws_results $key
        set s1 [ly_said { rw_finished $key }]
        check "V2208-6 ASE-L'S PLOT AT A RUN'S END, the spectrum and SIX zero shares ticked: all seven on the run's logarithmic strip and ONE sentence, with the first curve's name, the count of the others and the cure (before: six sentences)" \
            [list [rw_legend $key] [ly_logy $key] $s1] \
            [list {{on z1 z2 z3 z4 z5 z6}} 1 [list "wviewer: 'z1' and 5 more have no value above zero, so they cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see them."]]
        set s2 [ly_said { rw_plot $key }]
        catch {unset ::wviewer::lastread($key)}
        set s3 [ly_said { rw_finished $key }]
        check "V2208-6 THE SAME PLOT AGAIN (the plot button; the run made again): the strip holds the same curves and NOTHING is said again (before: six more each time)" \
            [list [rw_legend $key] [llength $s2] [llength $s3]] {{{on z1 z2 z3 z4 z5 z6}} 0 0}
        set s4 [ly_said { set r4 [pcall wviewer::add_trace $key 0 onoise_m1_rd] }]
        check "V2208-6 A SEVENTH curve with no value above zero added to that strip by hand: ONE sentence, word for word the one of a single curve" \
            [list $r4 $s4] [list {} [list "wviewer: 'onoise_m1_rd' has no value above zero, so it cannot be drawn on this strip's logarithmic Y axis: right-click the strip's Y numbers and pick Linear Y to see it."]]
        set s5 [ly_said { rw_plot $key }]
        check "V2208-6 the plot button after it: the seven are the ones the sentence was last said for, and nothing is said" [llength $s5] 0
        check "V2208-6 no background error" $::rw_bg {}
        ly_close $key
    }
} else {
    puts "skip: V2208-2 to V2208-6 need a display (the real viewer: its axis menu's choice, its undo, a trace plotted by hand, the Y window on screen)"
}

rw_bgcheck
catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
