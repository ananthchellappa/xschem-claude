# tests/headless/test_phase_rows_plot_1986.tcl -- issue 1986: an output row
# `ph(<signal>)` and the Calculator's phase reach the plot, and a ticked row
# that is left out of a plot is named.
#
# The user's card (`phase-output-row-never-reaches-the-plot`, answered `all`):
# "Plot `ph(<signal>)`, plot the Calculator's phase, and name each ticked row
# that is left out."
#
# Issue    doc/claude/issues/1986-a-phase-output-row-reaches-the-plot-and-a-row-left-out-is-named.md
# Code     src/calculator.tcl calc::ix_lex, calc::ix_ph_tok, calc::ix_ph_reads,
#          calc::et_plan, calc::et_ph_analysis, calc::ix_call, calc::ix_primary,
#          calc::ix_msg, calc::ix_simfn_cure
#          src/ase_window.tcl ase::ui::plot_targets, ase::ui::plot_left_lines,
#          ase::ui::auto_plot, ase::ui::plot_map_expr, ase::ui::plot_row_refusal,
#          ase::ui::plot_refusal_cure, ase::ui::plot_refused_line
#          src/wave_viewer.tcl wviewer::trace_yunit, wviewer::one_call
# Fixture  tests/headless/data/calc_fixture.raw (two transients, an AC of 20
#          points, an operating point), copied into scratch as a session's
#          `<cell>_ase.raw`. The viewer is stood in for (what it is HANDED is the
#          claim; the engine that reads it is the Calculator's own evaluation).
#          tests/headless/data/phase_wrap_1986.raw (deck beside it): an AC
#          result whose phase wraps once and whose current has a phase, for the
#          numbers of band PH15.
#
# Bands (both arms; no Tk)
#   PH1  `ph(<signal>)` is the phase read from the results file: a waveform of
#        the AC analysis's points, in every spelling of the signal, any case
#   PH2  what `ph(...)` refuses, each with the cure in the sentence
#   PH3  nothing of the Calculator's arithmetic moved: the translations of the
#        verbs that were already read are the same texts
#   PH4  an AC bench's rows: `ph(lp)` reads `wave` and is offered to the viewer;
#        the rows left out for their Value are listed with the sentence
#   PH5  the plot: the viewer is handed the phase column and the Calculator's
#        phase as its postfix; each row left out is named once, with its
#        sentence; no "cannot auto-plot" line for the Calculator's phase
#   PH6  no flood: rows left out for one same sentence are one line with a
#        count, and many different sentences stop at a bound with a count
#   PH7  with the transient in view a `ph(...)` row is refused with a sentence
#        (it is an AC column), not handed to the viewer to fail there
#   PH8  an older state's postfix row `ph(lp) cph()` reads the AC analysis
#   PH9  a spelling of the simulator's the Calculator does not read says what
#        to write instead
#   PH10 a measurement row and a figure are not named as left out
#   PH11 the lines themselves (pure): one row left over is said, not counted;
#        a count never stands for one row
#   PH12 a results file with no AC analysis: `ph(lp)` says so
#   PH13 the plot button with only a left-out row ticked names the row and does
#        not say that no waveform output is ticked
#   PH14 (pass 2) the viewer's unit rule: `deg` for a trace that IS a phase
#        (`ph(out)`, a postfix ending `cph()`), no unit for what is computed
#        from one (`ph(out) deriv()`), over the second reader's eighteen texts
#   PH15 (pass 2) THE NUMBERS: the phase the viewer is handed, sample by
#        sample, against atan2 of the fixture's own real and imaginary parts
#        (parsed from the binary file here, with no help from the reader); a
#        voltage and a current; the unwrapped recipe; `re(m,p)`/`im(m,p)`. The
#        comparison is shown not to be blind: radians, the magnitude and the
#        negated phase each differ
#   PH16 (pass 2) the line for a row refused for the analysis in view names the
#        row and what to press, and the press, followed in the state, shows it
#   (pass 3, in PH2 and PH15) a quoted name inside `ph("...")` is one name; the
#        cure a sentence writes for a CURRENT is the current's own spelling,
#        and each written cure, evaluated, equals the file's own figure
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
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        lappend ::abortnames $name
        incr ::fail
    }
}
proc dg {d k} {
    if {[catch {dict get $d $k} v]} { return ABSENT }
    return $v
}

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set scratch [test_scratch phase_rows_plot_1986]
set fixture [file join $here data calc_fixture.raw]

## Every ase::echo is recorded: what the Command window is told is the claim.
set ::ph_echoes {}
rename ::ase::echo ::ph_echo_orig
proc ::ase::echo {msg args} {
    lappend ::ph_echoes $msg
    return [::ph_echo_orig $msg {*}$args]
}
proc ph_said {pat} { lsearch -all -inline -glob $::ph_echoes $pat }

set AC_AN {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 5} {type tran enabled 0 stop 10m step 100u}}
set TR_AN {{type op enabled 1} {type dc enabled 0} {type ac enabled 1 start 1 stop 1e6 points 5} {type tran enabled 1 stop 10m step 100u}}

proc ph_session {sub outs an} {
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    file copy -force $::fixture [file join $d tbph_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib ph cell tbph view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses [list $an]"
    puts $f "outputs [list $outs]"
    close $f
    set key ph/tbph/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    ase::session_setattr $key results [ase::ui::results_from_disk $key]
    return $key
}
proc ph_value {key name} {
    foreach o [ase::state_get [ase::session_state $key] outputs] {
        if {[ase::state_get $o name] eq $name} {
            return [ase::ui::output_value $o [ase::session_getattr $key results]]
        }
    }
    return NOROW
}
proc ph_names {rows} { lmap o $rows {ase::state_get $o name} }

## The viewer, stood in for: what it is handed.
proc ph_stub {} {
    set ::ph_up 0
    set ::ph_adds {}
    foreach p {open window_for attach_raw regenerate capture_live_view_state
               add_trace repair_currents} {
        rename ::wviewer::$p ::ph_orig_$p
    }
    proc ::wviewer::open {token} {
        if {!$::ph_up} {
            dict set ::wviewer::layouts $token \
                [dict create sharedx 0 graphs [list [wviewer::empty_graph]]]
            dict set ::wviewer::windows $token top .ph
            set ::wviewer::mode($token) [wviewer::default_plot_mode]
            set ::wviewer::target($token) 0
            set ::ph_up 1
        }
        return 1
    }
    proc ::wviewer::window_for {token} { expr {$::ph_up ? {.ph} : {}} }
    proc ::wviewer::attach_raw {token args} { set ::wviewer::lastread($token) 1 ; return {} }
    proc ::wviewer::regenerate {args} { return {} }
    proc ::wviewer::capture_live_view_state {args} { return 0 }
    proc ::wviewer::repair_currents {token exprs} { list $exprs {} }
    proc ::wviewer::add_trace {token gi rpn args} {
        lappend ::ph_adds $rpn
        set gs [dict get [wviewer::layout_for $token] graphs]
        set G [lindex $gs $gi]
        set tr [dict create expr $rpn]
        if {[wviewer::owner_take $token]} { dict set tr byase 1 }
        dict lappend G traces $tr
        wviewer::set_graphs $token [lreplace $gs $gi $gi $G]
        return {}
    }
}
proc ph_unstub {key} {
    foreach p {open window_for attach_raw regenerate capture_live_view_state
               add_trace repair_currents} {
        rename ::wviewer::$p {}
        rename ::ph_orig_$p ::wviewer::$p
    }
    catch {dict unset ::wviewer::layouts $key}
    catch {dict unset ::wviewer::windows $key}
    catch {unset ::wviewer::mode($key)}
    catch {unset ::wviewer::target($key)}
    catch {unset ::wviewer::lastread($key)}
}

# =============================================================================
# PH1 -- ph(<signal>) IS THE PHASE READ FROM THE RESULTS FILE
# =============================================================================
group PH1 {
    set ctl [pcall calc::eval_text {phaseDegUnwrapped(vf(lp))} $fixture {}]
    check "PH1 control: the Calculator's own phase is a waveform of the AC analysis's points" \
        [list [dg $ctl ok] [dg $ctl kind] [dg $ctl points]] {1 wave 20}
    foreach t {ph(lp) ph(vf(lp)) ph(v(lp)) PH(lp) {ph( lp )} {ph("lp")}} {
        set a [pcall calc::eval_text $t $fixture {}]
        check "PH1 `$t` is a waveform of the AC analysis's points (an op, two transients and an AC in the file)" \
            [list [dg $a ok] [dg $a kind] [dg $a points] [dg $a msg]] {1 wave 20 {}}
    }
    set r [pcall calc::ix_route {ph(vf(lp))}]
    check "PH1 `ph(vf(lp))` is handed on as the file's column name" [list [dg $r mode] [dg $r rpn]] {infix ph(lp)}
    set r [pcall calc::ix_route {ph(if(v1))}]
    check "PH1 a current's phase column is spelled as the reader names it" [list [dg $r mode] [dg $r rpn]] {infix ph(i(v1))}
    set r [pcall calc::ix_route {ph(lp) + 180}]
    check "PH1 the column is an operand of an infix expression" [list [dg $r mode] [dg $r rpn]] {infix {ph(lp) 180 +}}
    check "PH1 the save list of `ph(lp)` reads one name, as the Calculator's phase does" \
        [list [pcall calc::eval_text_signals {ph(lp)}] [pcall calc::eval_text_signals {phaseDegUnwrapped(vf(lp))}]] {ph(lp) ph(lp)}
    set a [pcall calc::eval_text {ph(nosuch)} $fixture {}]
    check "PH1 a signal the file does not hold is a sentence, not a waveform" [dg $a ok] 0
}

# =============================================================================
# PH2 -- WHAT ph(...) REFUSES, WITH THE CURE
# =============================================================================
group PH2 {
    set a [pcall calc::eval_text {ph(vt(lp))} $fixture {}]
    check "PH2 the phase of a transient signal is refused, and the sentence writes the AC spelling" \
        [list [dg $a ok] [string match {*ph(vf(lp))*} [dg $a msg]] [string match {Cannot evaluate:*} [dg $a msg]]] {0 1 1}
    set a [pcall calc::eval_text {ph(lp*2)} $fixture {}]
    check "PH2 the phase of an expression that names no AC signal is refused with a sentence about AC signals" \
        [list [dg $a ok] [string match {*AC signal*} [dg $a msg]] [string match {*unknown function*} [dg $a msg]]] {0 1 0}
    ## issue 2043: the phase of an expression of AC signals can be formed
    ## (`ph(vf(lp)*2)`); the sentence says which form has one, and still names
    ## no net the bench may not have beyond its own example
    check "PH2 ...and says what the phase of an expression needs: its signals written with vf() or if() (issue 2043; it said that the phase of an expression cannot be formed)" \
        [dg $a msg] {Cannot evaluate: ph() reads the phase of an AC signal or of an expression of AC signals written with vf() or if(), such as ph(vf(out)-vf(minus)); 'ph(lp*2)' is not one.}
    set a [pcall calc::eval_text {ph()} $fixture {}]
    check "PH2 `ph()` is refused: no signal is named" \
        [list [dg $a ok] [dg $a msg]] {0 {Cannot evaluate: ph() reads the phase of one AC signal, and none is named.}}
    ## pass 2 (the reader's F5): one word that is not a plain name may be a net
    foreach {t net} {ph(in+) in+ ph(net-1) net-1 ph(1out) 1out ph(lp-sq) lp-sq} {
        set a [pcall calc::eval_text $t $fixture {}]
        check "PH2 `$t`: the sentence writes the user's own text in the vf() form, and the form the phase of an expression takes (issue 2043; it said that an expression has no phase)" \
            [list [dg $a ok] [dg $a msg]] \
            [list 0 "Cannot evaluate: ph() reads the phase of one AC signal. If '$net' is one net, write ph(vf($net)); for the phase of an expression write each signal with vf(), as in ph(vf(out)-vf(minus))."]
        set r [pcall calc::ix_route "ph(vf($net))"]
        check "PH2 the cure of `$t` is read as one name (pass 2)" [list [dg $r mode] [dg $r rpn]] [list infix "ph($net)"]
        ## pass 3 (the closing read's C3): quotes say it is ONE name; it was
        ## called an expression, with no cure
        set r [pcall calc::ix_route "ph(\"$net\")"]
        check "PH2 the same name in quotes, `ph(\"$net\")`, is read as that one name, as `ph(vf(\"$net\"))` is (pass 3)" \
            [list [dg $r mode] [dg $r rpn] [dg [pcall calc::ix_route "ph(vf(\"$net\"))"] rpn]] [list infix "ph($net)" "ph($net)"]
    }
    set a [pcall calc::eval_text {ph("lp")} $fixture {}]
    check "PH2 control: a quoted plain name reads the waveform, as before" [list [dg $a ok] [dg $a kind] [dg $a points]] {1 wave 20}
    set a [pcall calc::eval_text {ph("lp*2 ")} $fixture {}]
    check "PH2 quotes around a text with a blank are not a name: still refused (pass 3)" \
        [list [dg $a ok] [string match {*unknown function*} [dg $a msg]] [expr {[dg $a msg] ne {}}]] {0 0 1}
}

# =============================================================================
# PH3 -- NOTHING OF THE ARITHMETIC MOVED
# =============================================================================
group PH3 {
    foreach {t exp} {
        {db(vf(lp))}                 {vf(lp) abs() db20()}
        {db20(vf(lp))}               {vf(lp) abs() db20()}
        {mag(vf(lp))}                {vf(lp) abs()}
        {phaseDegUnwrapped(vf(lp))}  {ph(lp) dup() -180 == 360 * + cph()}
        {phaseDegUnwrapped(-vf(lp))} {ph(lp) 180 + dup() 180 > 360 * - dup() -180 == 360 * + cph()}
        {vt(lp)*2}                   {vt(lp) 2 *}
    } {
        set r [pcall calc::ix_route $t]
        check "PH3 `$t` translates as it did" [list [dg $r mode] [dg $r rpn]] [list infix $exp]
    }
    set r [pcall calc::ix_route {ph(lp) cph()}]
    check "PH3 a postfix text is still postfix, untouched" [list [dg $r mode] [dg $r rpn]] {rpn {ph(lp) cph()}}
    set a [pcall calc::eval_text {foo(vf(lp))} $fixture {}]
    check "PH3 a function nobody knows keeps its sentence" [dg $a msg] {Cannot evaluate: unknown function 'foo'.}
    set a [pcall calc::eval_text {db(lp)} $fixture {}]
    check "PH3 `db(lp)` still names no analysis, and its sentence still names the cure" \
        [dg $a msg] {Cannot evaluate: lp names no analysis; write vt(lp), vf(lp) or vdc(lp)}
}

set PH_TROW {{name trow expr vt(lp) save 0 plot 1}}
set PH_OUTS [list {name phout expr ph(lp) save 1 plot 1} \
                  {name sig expr vf(lp) save 1 plot 1} \
                  {name dbbad expr db(lp) save 1 plot 1} \
                  {name {} expr vp(lp) save 1 plot 1} \
                  {name unw expr phaseDegUnwrapped(vf(lp)) save 1 plot 1} \
                  {name off expr vdb(lp) save 1 plot 0}]

# =============================================================================
# PH4 -- AN AC BENCH'S ROWS
# =============================================================================
group PH4 {
    set key [ph_session ph4 $::PH_OUTS $::AC_AN]
    check "PH4 the viewer shows the AC analysis" [pcall ase::plot_sim_type [ase::session_state $key]] ac
    check "PH4 the Value of `ph(lp)` reads wave" [ph_value $key phout] wave
    check "PH4 the Value of the Calculator's phase reads wave" [ph_value $key unw] wave
    set t [pcall ase::ui::plot_targets $key]
    check "PH4 `ph(lp)`, the signal and the Calculator's phase are offered to the viewer" \
        [ph_names [dg $t rows]] {phout sig unw}
    set left [dg $t left]
    check "PH4 the two ticked rows left out for their Value are listed, the unticked one is not" \
        [lmap l $left {lindex $l 1}] {db(lp) vp(lp)}
    check "PH4 each is listed with the sentence its Value cell shows" \
        [lmap l $left {expr {[lindex $l 2] eq [ase::ui::output_value [dict create name [lindex $l 0] expr [lindex $l 1]] [ase::session_getattr $key results]] && [lindex $l 2] ne {}}}] {1 1}
    set t [pcall ase::ui::plot_targets $key 1]
    check "PH4 with a file picked by path every row is offered and none is listed as left out" \
        [list [llength [dg $t rows]] [dg $t left]] {5 {}}
    catch {ase::session_close $key}
}

# =============================================================================
# PH5 -- THE PLOT
# =============================================================================
group PH5 {
    set key [ph_session ph5 $::PH_OUTS $::AC_AN]
    ph_stub
    set saved_mode [expr {[info exists ::wviewer_plot_mode] ? $::wviewer_plot_mode : {}}]
    set ::wviewer_plot_mode single
    set ::ph_echoes {}
    pcall ase::ui::auto_plot $key run
    check "PH5 the viewer is handed the phase column, the signal and the Calculator's phase as postfix" \
        $::ph_adds [list {ph(lp)} {v(lp)} {ph(lp) dup() -180 == 360 * + cph()}]
    check "PH5 no `cannot auto-plot` line" [ph_said {*cannot auto-plot*}] {}
    set said [ph_said {ase: not plotted:*}]
    check "PH5 one line for each row left out, naming the row and carrying its Value's sentence" \
        $said [list \
        "ase: not plotted: 'dbbad' (db(lp)): [ph_value $key dbbad]" \
        "ase: not plotted: 'vp(lp)': [ase::ui::output_value {name {} expr vp(lp)} [ase::session_getattr $key results]]"]
    check "PH5 the sentence of `db(lp)` names what to write" [string match {*write*vf(lp)*} [lindex $said 0]] 1
    check "PH5 the sentence of `vp(lp)` names what to write" [string match {*ph(lp)*} [lindex $said 1]] 1
    set ::ph_echoes {}
    set ::ph_adds {}
    pcall ase::ui::auto_plot $key user
    check "PH5 the plot button says the same lines once more, once" [llength [ph_said {ase: not plotted:*}]] 2
    check "PH5 the plot button hands the viewer the same three" [llength $::ph_adds] 3
    ph_unstub $key
    if {$saved_mode ne {}} { set ::wviewer_plot_mode $saved_mode }
    catch {ase::session_close $key}
}

# =============================================================================
# PH6 -- NO FLOOD
# =============================================================================
group PH6 {
    set outs {}
    for {set i 0} {$i < 30} {incr i} { lappend outs [list name s$i expr 1/0 save 0 plot 1] }
    set key [ph_session ph6a $outs $::AC_AN]
    ph_stub
    set ::ph_echoes {}
    pcall ase::ui::auto_plot $key run
    set said [ph_said {ase: not plotted:*}]
    check "PH6 thirty rows left out for one same sentence are ONE line" [llength $said] 1
    check "PH6 that line counts the rows it does not name, and carries the sentence" \
        [list [string match {*'s0'*} [lindex $said 0]] [regexp {and (\d+) more} [lindex $said 0] -> n] [expr {[info exists n] ? $n : {}}] \
              [string match "*[ph_value $key s0]" [lindex $said 0]]] {1 1 26 1}
    ph_unstub $key
    catch {ase::session_close $key}
    set outs {}
    for {set i 0} {$i < 30} {incr i} { lappend outs [list name d$i expr db(n$i) save 0 plot 1] }
    set key [ph_session ph6b $outs $::AC_AN]
    ph_stub
    set ::ph_echoes {}
    pcall ase::ui::auto_plot $key run
    set said [ph_said {ase: not plotted:*}]
    check "PH6 thirty rows left out for thirty sentences stop at a bound, and the last line counts the rest" \
        [list [expr {[llength $said] <= 7}] [regexp {(\d+) more ticked rows} [lindex $said end] -> n] \
              [expr {[info exists n] ? $n + [llength $said] - 1 : {}}]] {1 1 30}
    ph_unstub $key
    catch {ase::session_close $key}
}

# =============================================================================
# PH7 -- THE TRANSIENT IN VIEW
# =============================================================================
group PH7 {
    ## (a row of the transient beside them: with none the plot shows AC since
    ## issue 2446, and nothing is refused)
    set key [ph_session ph7 [concat $::PH_OUTS $::PH_TROW] $::TR_AN]
    check "PH7 the viewer shows the transient" [pcall ase::plot_sim_type [ase::session_state $key]] tran
    check "PH7 the Value of `ph(lp)` still reads wave (the AC analysis is in the file)" [ph_value $key phout] wave
    set t [pcall ase::ui::plot_targets $key]
    set why {}
    foreach r [dg $t refused] { if {[lindex $r 0] eq {ph(lp)}} { set why [lindex $r 1] } }
    check "PH7 `ph(lp)` is refused for the plot with a sentence that names ph() and what the viewer shows" \
        [list [expr {{phout} in [ph_names [dg $t rows]]}] [string match {Cannot plot ph():*} $why]] {0 1}
    check "PH7 the sentence, whole" $why {Cannot plot ph(): the waveform viewer shows transient}
    check "PH7 the pure rule: an AC view takes it, an AC-qualified spelling follows the qualifier" \
        [list [pcall ase::ui::plot_row_refusal {ph(lp)} ac] [string match {Cannot plot vf():*} [pcall ase::ui::plot_row_refusal {ph(vf(lp))} tran]] \
              [pcall ase::ui::plot_row_refusal {vt(lp)} tran] [pcall ase::ui::plot_row_refusal {lp} tran]] {{} 1 {} {}}
    catch {ase::session_close $key}
}

# =============================================================================
# PH8 -- AN OLDER STATE'S POSTFIX ROW
# =============================================================================
group PH8 {
    set outs [list {name old expr {ph(lp) cph()} save 0 plot 1} {name neg expr -i(v1) save 1 plot 0}]
    set key [ph_session ph8 $outs $::AC_AN]
    check "PH8 a postfix row over the phase column reads the AC analysis: wave" [ph_value $key old] wave
    check "PH8 it is handed to the viewer as it was written" [pcall ase::ui::plot_map_expr {ph(lp) cph()}] {ph(lp) cph()}
    check "PH8 the negated-signal idiom maps as it did" [pcall ase::ui::plot_map_expr {-idc(v1)}] {i(v1) -1 *}
    check "PH8 an infix row maps as it did" [pcall ase::ui::plot_map_expr {db(vf(lp))}] {v(lp) abs() db20()}
    check "PH8 a plain signal maps as it did" [pcall ase::ui::plot_map_expr {vf(lp)}] {v(lp)}
    check "PH8 the Calculator's phase maps to the postfix the viewer's engine reads" \
        [pcall ase::ui::plot_map_expr {phaseDegUnwrapped(vf(lp))}] {ph(lp) dup() -180 == 360 * + cph()}
    set a [pcall calc::eval_text {ph(lp) dup() -180 == 360 * + cph()} $fixture ac]
    check "PH8 and the engine reads that postfix: a waveform of the AC points" \
        [list [dg $a ok] [dg $a kind] [dg $a points]] {1 wave 20}
    catch {ase::session_close $key}
}

# =============================================================================
# PH9 -- THE SIMULATOR'S OTHER SPELLINGS SAY WHAT TO WRITE
# =============================================================================
group PH9 {
    foreach {t want} {
        vp(lp)    {ph(lp)}
        phase(lp) {ph(lp)}
        vdb(lp)   {db(vf(lp))}
        vm(lp)    {mag(vf(lp))}
    } {
        set a [pcall calc::eval_text $t $fixture {}]
        check "PH9 `$t` is refused and the sentence writes `$want`" \
            [list [dg $a ok] [string match "*$want*" [dg $a msg]]] {0 1}
    }
    set a [pcall calc::eval_text {vp(lp)} $fixture {}]
    check "PH9 the sentence of `vp(lp)`, whole: the phase READ FROM the results file (pass 2)" [dg $a msg] \
        {Cannot evaluate: unknown function 'vp'; write ph(lp), the phase read from the results file (degrees, wrapped), or phaseDegUnwrapped(vf(lp)).}
    ## pass 2 (the reader's F3): the simulator's one-argument real and imaginary
    ## part say the spelling that works, and that spelling reads a waveform
    foreach {t msg cure} {
        re(lp)   {Cannot evaluate: re takes 2 arguments, a magnitude and a phase; write re(vf(lp),ph(lp)).}  {re(vf(lp),ph(lp))}
        im(lp)   {Cannot evaluate: im takes 2 arguments, a magnitude and a phase; write im(vf(lp),ph(lp)).}  {im(vf(lp),ph(lp))}
        vr(lp)   {Cannot evaluate: unknown function 'vr'; write re(vf(lp),ph(lp)).}    {re(vf(lp),ph(lp))}
        vi(lp)   {Cannot evaluate: unknown function 'vi'; write im(vf(lp),ph(lp)).}    {im(vf(lp),ph(lp))}
        real(lp) {Cannot evaluate: unknown function 'real'; write re(vf(lp),ph(lp)).}  {re(vf(lp),ph(lp))}
        imag(vf(lp)) {Cannot evaluate: unknown function 'imag'; write im(vf(lp),ph(lp)).}  {im(vf(lp),ph(lp))}
    } {
        set a [pcall calc::eval_text $t $fixture {}]
        check "PH9 `$t` says the spelling that works (pass 2)" [list [dg $a ok] [dg $a msg]] [list 0 $msg]
        set a [pcall calc::eval_text $cure $fixture {}]
        check "PH9 ...and `$cure` reads a waveform of the AC points (pass 2)" [list [dg $a ok] [dg $a kind] [dg $a points]] {1 wave 20}
    }
    set a [pcall calc::eval_text {re(lp*2)} $fixture {}]
    check "PH9 where the argument is not one signal the cure names no net (pass 2)" [dg $a msg] \
        {Cannot evaluate: re takes 2 arguments, a magnitude and a phase; write re(vf(<signal>),ph(<signal>)).}
    set a [pcall calc::eval_text {re(vf(lp),ph(lp),1)} $fixture {}]
    check "PH9 control: three arguments keep the plain sentence" [dg $a msg] {Cannot evaluate: re takes 2 arguments.}
    ## pass 2 (the reader's F4): an unknown name comes back as it was typed
    foreach {t msg} {
        phaseDeg(vf(lp))          {Cannot evaluate: unknown function 'phaseDeg'.}
        phaseRadUnwrapped(vf(lp)) {Cannot evaluate: unknown function 'phaseRadUnwrapped'.}
        FOO(vf(lp))               {Cannot evaluate: unknown function 'FOO'.}
        foo(vf(lp))               {Cannot evaluate: unknown function 'foo'.}
        VP(lp)                    {Cannot evaluate: unknown function 'VP'; write ph(lp), the phase read from the results file (degrees, wrapped), or phaseDegUnwrapped(vf(lp)).}
    } {
        set a [pcall calc::eval_text $t $fixture {}]
        check "PH9 `$t`: the name as typed (pass 2)" [dg $a msg] $msg
    }
    set a [pcall calc::eval_text {DB(vf(lp))} $fixture {}]
    check "PH9 control: a known function is read in any case, as before" [list [dg $a ok] [dg $a kind]] {1 wave}
}

# =============================================================================
# PH10 -- A MEASUREMENT WHOSE VALUE IS A SENTENCE IS NAMED; A FIGURE IS NOT
# =============================================================================
## Pass 2, the driver's ruling by the card's letter ("one line for each ticked
## row that was left out, with its Value's sentence"): the first cut left a
## measurement call out of the list.
group PH10 {
    set outs [list {name m1 expr {bandwidth(vf(nosuch), 3, "low")} save 0 plot 1} \
                   {name mok expr {ymax(vf(lp))} save 0 plot 1} \
                   {name fig expr vdc(lp) save 0 plot 1} \
                   {name sum expr vdc(lp)*2 save 0 plot 1}]
    set key [ph_session ph10 $outs $::AC_AN]
    set t [pcall ase::ui::plot_targets $key]
    check "PH10 fixture: m1's Value is a sentence, mok's and sum's a figure" \
        [list [ase::ui::value_rank [ph_value $key m1]] [expr {[string trim [ph_value $key m1]] ne {}}] \
              [ase::ui::value_rank [ph_value $key mok]] [ase::ui::value_rank [ph_value $key sum]]] {1 1 0 0}
    check "PH10 the measurement whose Value is a sentence is listed with it; the measurement and the expression whose Value is a figure are not" \
        [dg $t left] [list [list m1 {bandwidth(vf(nosuch), 3, "low")} [string trim [ph_value $key m1]]]]
    ph_stub
    set ::ph_echoes {}
    pcall ase::ui::auto_plot $key run
    check "PH10 the plot names the measurement once, with its Value's sentence, and says nothing of the figures" \
        [ph_said {ase: not plotted:*}] \
        [list "ase: not plotted: 'm1' (bandwidth(vf(nosuch), 3, \"low\")): [string trim [ph_value $key m1]]"]
    ph_unstub $key
    catch {ase::session_close $key}
}

# =============================================================================
# PH11 -- THE LINES, PURE
# =============================================================================
group PH11 {
    set left {}
    foreach i {1 2 3 4 5 6 7} { lappend left [list {} e$i "sentence $i"] }
    set l [pcall ase::ui::plot_left_lines $left]
    check "PH11 seven sentences are seven lines: a last line never stands for one sentence" \
        [list [llength $l] [lindex $l end]] {7 {ase: not plotted: 'e7': sentence 7}}
    lappend left [list {} e8 "sentence 8"]
    set l [pcall ase::ui::plot_left_lines $left]
    check "PH11 eight sentences are six lines and one that counts two rows" \
        [list [llength $l] [lindex $l end]] {7 {ase: not plotted: 2 more ticked rows; the Value cell of each says why.}}
    set left {}
    foreach i {1 2 3 4 5} { lappend left [list n$i e "same"] }
    check "PH11 five rows of one sentence are all named: a count never stands for one row" \
        [pcall ase::ui::plot_left_lines $left] {{ase: not plotted: 'n1' (e), 'n2' (e), 'n3' (e), 'n4' (e), 'n5' (e): same}}
    check "PH11 no row left out, no line" [pcall ase::ui::plot_left_lines {}] {}
    check "PH11 a row whose name is its expression is named once" \
        [pcall ase::ui::plot_left_lines {{out out why}}] {{ase: not plotted: 'out': why}}
}

# =============================================================================
# PH12 -- A RESULTS FILE WITH NO AC ANALYSIS
# =============================================================================
group PH12 {
    set fh [open $fixture rb] ; set raw [read $fh] ; close $fh
    set parts {}
    set i 0
    while {[set j [string first "Title:" $raw [expr {$i + 1}]]] >= 0} {
        lappend parts [string range $raw $i [expr {$j - 1}]]
        set i $j
    }
    lappend parts [string range $raw $i end]
    set noac [file join $scratch noac.raw]
    set fh [open $noac wb]
    foreach p $parts { if {[string first "AC Analysis" [string range $p 0 400]] < 0} { puts -nonewline $fh $p } }
    close $fh
    check "PH12 fixture: the cut file holds no AC analysis" [expr {{ac} in [pcall calc::raw_analyses $noac]}] 0
    set a [pcall calc::eval_text {ph(lp)} $noac {}]
    check "PH12 `ph(lp)` on a file with no AC analysis says that, and reads no other analysis" \
        [list [dg $a ok] [dg $a msg]] [list 0 [calc::aq_msg absent ac]]
    set a [pcall calc::eval_text {vdc(lp)*2} $noac {}]
    check "PH12 control: the cut file still reads" [dg $a ok] 1
}

# =============================================================================
# PH13 -- THE PLOT BUTTON WITH ONLY A LEFT-OUT ROW TICKED
# =============================================================================
group PH13 {
    set key [ph_session ph13 [list {name dbbad expr db(lp) save 0 plot 1}] $::AC_AN]
    set ::ph_echoes {}
    set rc [pcall ase::ui::plot_outputs $key]
    check "PH13 the button names the row once, and does not say that no waveform output has Plot ticked" \
        [list $rc [llength [ph_said {ase: not plotted: 'dbbad' (db(lp)):*}]] \
              [expr {[ase::ui::lbl_plot_outputs_nowave] in $::ph_echoes}]] {1 1 0}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    set key [ph_session ph13b [list {name off expr db(lp) save 0 plot 0}] $::AC_AN]
    set ::ph_echoes {}
    pcall ase::ui::plot_outputs $key
    check "PH13 control: with nothing ticked the button still says so, and names no row" \
        [list [expr {[ase::ui::lbl_plot_outputs_nowave] in $::ph_echoes}] [ph_said {ase: not plotted:*}]] {1 {}}
    catch {wviewer::close $key}
    catch {ase::session_close $key}
}

# =============================================================================
# PH14 -- THE VIEWER'S UNIT RULE (pass 2, the reader's F1)
# =============================================================================
## The reader's eighteen texts as the viewer is handed them. As handed back by
## the first pass four of them read `deg` for a curve that is not a phase:
## `ph(out) deriv()`, `ph(out) abs()`, `... sin()`, `ph(out) 2 * exp()`.
group PH14 {
    foreach {handed unit} {
        {ph(out)}                                               deg
        {ph(out) dup() -180 == 360 * + cph()}                   deg
        {v(out) abs() db20()}                                   dB
        {ph(out) -1 *}                                          {}
        {ph(out) 180 +}                                         {}
        {ph(out) deriv()}                                       {}
        {ph(out) abs()}                                         {}
        {ph(out) 3.14159265 * 180 /}                            {}
        {ph(out) 3.14159265 * 180 / sin()}                      {}
        {ph(out) ph(minus) -}                                   {}
        {ph(out) v(out) /}                                      {}
        {ph(out) dup() -180 == 360 * + cph() 3.14159265 * 180 /} {}
        {ph(out) cph()}                                         deg
        {ph(out) cph() deriv() -360 /}                          {}
        {v(out) ph(out) *}                                      {}
        {v(out) abs() db20() ph(out) +}                         {}
        {ph(out) 0 <}                                           {}
        {ph(out) 2 * exp()}                                     {}
    } {
        check "PH14 `$handed` reads [expr {$unit eq {} ? {no unit} : $unit}]" [pcall wviewer::trace_yunit $handed] $unit
    }
    foreach {handed unit} {
        {ph(i(v1))}        deg
        {ph(x1.mid)}       deg
        {db( v(out) )}     dB
        {vdb(out)}         dB
        {db(v(out)/v(in))} dB
        {db(v(out)) v(in) sin()} {}
        {out}              {}
    } {
        check "PH14 the call rule beside the reader's texts: `$handed` reads [expr {$unit eq {} ? {no unit} : $unit}]" \
            [pcall wviewer::trace_yunit $handed] $unit
    }
    check "PH14 a strip of a phase and what is computed from it has no unit; a strip of two phases reads deg" \
        [list [dg [pcall wviewer::axis_hint ac [list {ph(out)} {ph(out) deriv()}]] yunit] \
              [dg [pcall wviewer::axis_hint ac [list {ph(out)} {ph(minus) cph()}]] yunit]] {{} deg}
}

# =============================================================================
# PH15 -- THE NUMBERS (pass 2, the reader's F6)
# =============================================================================
## The fixture's AC block, read here from the binary file: {names points values}
## with `values` the block's doubles (real, imaginary of every variable of every
## point). No help from xschem's reader.
proc ph_ac_block {file} {
    set fh [open $file rb] ; set raw [read $fh] ; close $fh
    set a [string first "Plotname: AC Analysis" $raw]
    set b [string first "Binary:\n" $raw $a]
    set hdr [string range $raw $a $b]
    regexp {No\. Variables:\s*(\d+)} $hdr -> nv
    regexp {No\. Points:\s*(\d+)} $hdr -> np
    set names {}
    foreach {- nm} [regexp -all -inline -line {^\t\d+\t(\S+)\t} $hdr] { lappend names $nm }
    binary scan [string range $raw [expr {$b + 8}] [expr {$b + 8 + $nv * $np * 16 - 1}]] q* vals
    return [list $names $np $vals]
}
## {re im} of variable `name` at every point.
proc ph_parts {blk name} {
    lassign $blk names np vals
    set k [lsearch -exact $names $name]
    set nv [llength $names]
    set out {}
    for {set i 0} {$i < $np} {incr i} {
        set j [expr {($i * $nv + $k) * 2}]
        lappend out [list [lindex $vals $j] [lindex $vals [expr {$j + 1}]]]
    }
    return $out
}
## My own phase in degrees, wrapped, of {re im} pairs; and my own unwrap: the
## first point lifted into (-180,180], each step taken to the nearest branch.
proc ph_own {parts} {
    set out {}
    foreach p $parts {
        lassign $p re im
        lappend out [expr {($re == 0 && $im == 0) ? 0.0 : atan2($im, $re) * 180.0 / acos(-1)}]
    }
    return $out
}
proc ph_unwrap {deg} {
    set out {}
    set prev {}
    foreach d $deg {
        if {$prev eq {}} {
            if {$d == -180.0} { set d 180.0 }
        } else {
            while {$d - $prev > 180.0} { set d [expr {$d - 360.0}] }
            while {$d - $prev < -180.0} { set d [expr {$d + 360.0}] }
        }
        lappend out $d
        set prev $d
    }
    return $out
}
## The samples the viewer's engine holds for an output row's text: the text is
## mapped as ASE-L hands it over (ase::ui::plot_map_expr); a column is read, an
## expression is added to the loaded result as the viewer adds it.
set ::ph_tmpn 0
proc ph_samples {text} {
    set handed [ase::ui::plot_map_expr $text]
    set col $handed
    if {[llength $handed] != 1 || [xschem raw index $handed] < 0} {
        set col ph_tmp[incr ::ph_tmpn]
        xschem raw add $col $handed
        if {[xschem raw index $col] < 0} { error "the engine does not read `$handed`" }
    }
    set out {}
    set n [xschem raw points]
    for {set i 0} {$i < $n} {incr i} { lappend out [xschem raw value $col $i 0 full] }
    return $out
}
## The largest difference between two lists of numbers, or a word saying why
## they cannot be compared.
proc ph_maxdiff {a b} {
    if {[llength $a] != [llength $b] || ![llength $a]} { return "LENGTHS [llength $a] [llength $b]" }
    set m 0.0
    foreach x $a y $b {
        if {![string is double -strict $x] || ![string is double -strict $y]} { return "NOTNUMBER {$x} {$y}" }
        set d [expr {abs($x - $y)}]
        if {$d > $m} { set m $d }
    }
    return $m
}
proc ph_close {a b {tol 1e-9}} {
    set m [ph_maxdiff $a $b]
    if {![string is double -strict $m]} { return $m }
    return [expr {$m <= $tol ? {agree} : "DIFFER by $m"}]
}
group PH15 {
    ## A second fixture: the first one's only phase that moves is `lp`'s (-6 to
    ## -63 degrees, no wrap) and every current of it has phase 0. This one's
    ## `out` runs from 0 to -360 and wraps once; its `i(v1)` runs -90 to -180.
    set wfx [file join $here data phase_wrap_1986.raw]
    set blk [ph_ac_block $wfx]
    check "PH15 fixture: the AC block read here has the points and the variables the file's header says" \
        [list [lindex $blk 1] [lindex $blk 0] [llength [lindex $blk 2]]] {21 {frequency v(in) v(out) i(v1)} 168}
    xschem raw read $wfx ac
    check "PH15 fixture: the engine holds the same number of points" [xschem raw points] 21
    set own [ph_own [ph_parts $blk v(out)]]
    set jumps 0
    set prev {}
    foreach d $own { if {$prev ne {} && abs($d - $prev) > 180} { incr jumps } ; set prev $d }
    check "PH15 fixture: my own phase of out wraps once, and stays within -180 .. 180" \
        [list $jumps [expr {[lindex [lsort -real $own] 0] >= -180 && [lindex [lsort -real $own] end] <= 180}]] {1 1}
    set got [pcall ph_samples {ph(out)}]
    check "PH15 `ph(out)`: every sample equals atan2(imaginary, real) of the file, in degrees, wrapped" [ph_close $got $own] agree
    foreach t {ph(vf(out)) ph(v(out)) PH(out)} {
        check "PH15 `$t`: the same samples" [ph_close [pcall ph_samples $t] $own] agree
    }
    ## THE COMPARISON IS NOT BLIND: each of the three wrong columns differs.
    set pi [expr {acos(-1)}]
    check "PH15 the comparison goes red for radians" \
        [string match {DIFFER*} [ph_close [pcall ph_samples "ph(out)*$pi/180"] $own]] 1
    check "PH15 the comparison goes red for the magnitude" \
        [string match {DIFFER*} [ph_close [pcall ph_samples {mag(vf(out))}] $own]] 1
    check "PH15 the comparison goes red for the wrong sign" \
        [string match {DIFFER*} [ph_close [pcall ph_samples {-ph(out)}] $own]] 1
    set unw [ph_unwrap $own]
    check "PH15 my own unwrap of it runs on past -300 degrees" [expr {[lindex $unw end] < -300}] 1
    check "PH15 `phaseDegUnwrapped(vf(out))`: every sample of the handed recipe equals my own unwrap" \
        [ph_close [pcall ph_samples {phaseDegUnwrapped(vf(out))}] $unw] agree
    check "PH15 the unwrapped curve is not the wrapped one" \
        [string match {DIFFER*} [ph_close [pcall ph_samples {phaseDegUnwrapped(vf(out))}] $own]] 1
    ## a current
    set iown [ph_own [ph_parts $blk i(v1)]]
    check "PH15 fixture: my own phase of the current through v1 is a curve of negative degrees" \
        [list [expr {[lindex $iown 0] - [lindex $iown end] > 80}] [expr {[lindex [lsort -real $iown] end] < -90}]] {1 1}
    foreach t {ph(i(v1)) ph(if(v1)) ph(I(V1))} {
        check "PH15 a current, `$t`: every sample equals atan2 of the file's parts" [ph_close [pcall ph_samples $t] $iown] agree
    }
    check "PH15 the current's comparison goes red for the wrong sign, for radians and for the magnitude" \
        [list [string match {DIFFER*} [ph_close [pcall ph_samples {-ph(i(v1))}] $iown]] \
              [string match {DIFFER*} [ph_close [pcall ph_samples "ph(i(v1))*$pi/180"] $iown]] \
              [string match {DIFFER*} [ph_close [pcall ph_samples {mag(if(v1))}] $iown]]] {1 1 1}
    check "PH15 the current's unwrapped phase: my own unwrap" \
        [ph_close [pcall ph_samples {phaseDegUnwrapped(if(v1))}] [ph_unwrap $iown]] agree
    ## the spelling the `re(x)` / `im(x)` sentence writes
    set parts [ph_parts $blk v(out)]
    check "PH15 `re(vf(out),ph(out))` is the file's real part" \
        [ph_close [pcall ph_samples {re(vf(out),ph(out))}] [lmap p $parts {lindex $p 0}] 1e-12] agree
    check "PH15 `im(vf(out),ph(out))` is the file's imaginary part" \
        [ph_close [pcall ph_samples {im(vf(out),ph(out))}] [lmap p $parts {lindex $p 1}] 1e-12] agree
    ## pass 3 (the closing read's C1): THE CURE THE SENTENCE WRITES FOR A
    ## CURRENT is the current's own spelling, and it works: each written cure
    ## is taken out of the sentence, evaluated, and compared with the file's
    ## own parts of i(v1). Before, `re(if(v1))` answered `re(vf(v1),ph(v1))`:
    ## the voltage of a net called v1.
    set iparts [ph_parts $blk i(v1)]
    set ire [lmap p $iparts {lindex $p 0}]
    set iim [lmap p $iparts {lindex $p 1}]
    set imag [lmap p $iparts {expr {hypot([lindex $p 0], [lindex $p 1])}}]
    foreach {t msg ref tol} [list \
        {re(if(v1))}   {Cannot evaluate: re takes 2 arguments, a magnitude and a phase; write re(if(v1),ph(if(v1))).} $ire 1e-12 \
        {im(i(v1))}    {Cannot evaluate: im takes 2 arguments, a magnitude and a phase; write im(if(v1),ph(if(v1))).} $iim 1e-12 \
        {vr(if(v1))}   {Cannot evaluate: unknown function 'vr'; write re(if(v1),ph(if(v1))).} $ire 1e-12 \
        {imag(I(v1))}  {Cannot evaluate: unknown function 'imag'; write im(if(v1),ph(if(v1))).} $iim 1e-12 \
        {vm(if(v1))}   {Cannot evaluate: unknown function 'vm'; write mag(if(v1)).} $imag 1e-12 \
        {vdb(i(v1))}   {Cannot evaluate: unknown function 'vdb'; write db(if(v1)).} [lmap m $imag {expr {20 * log10($m)}}] 1e-9 \
    ] {
        set a [pcall calc::eval_text $t $wfx {}]
        check "PH15 a current, `$t`: the sentence writes the current's own spelling (pass 3)" [list [dg $a ok] [dg $a msg]] [list 0 $msg]
        set cure {}
        regexp {write (.+)\.$} [dg $a msg] -> cure
        check "PH15 ...and the cure as written, `$cure`, evaluated, equals the file's own figure for the current (pass 3)" \
            [ph_close [pcall ph_samples $cure] $ref $tol] agree
    }
    foreach t {vp(i(v1)) phase(if(v1))} {
        set a [pcall calc::eval_text $t $wfx {}]
        set c1 {} ; set c2 {}
        regexp {write (\S+), the phase read from the results file \(degrees, wrapped\), or (\S+)\.$} [dg $a msg] -> c1 c2
        check "PH15 a current, `$t`: the two cures the sentence writes (pass 3)" [list [dg $a ok] $c1 $c2] {0 ph(if(v1)) phaseDegUnwrapped(if(v1))}
        check "PH15 ...and each, evaluated, is the current's phase and its unwrap (pass 3)" \
            [list [ph_close [pcall ph_samples $c1] $iown] [ph_close [pcall ph_samples $c2] [ph_unwrap $iown]]] {agree agree}
    }
    check "PH15 control: the old cure, a voltage of a net called v1, is not the current's real part on this file" \
        [expr {[ph_close [pcall ph_samples {re(vf(v1),ph(v1))}] $ire 1e-12] ne {agree}}] 1
    set a [pcall calc::eval_text {re(out)} $wfx {}]
    check "PH15 control: a voltage keeps its cure" [dg $a msg] \
        {Cannot evaluate: re takes 2 arguments, a magnitude and a phase; write re(vf(out),ph(out)).}
    catch {xschem raw clear}
    ## the measurement door: a figure of the phase at a point of the sweep
    set f [lindex [lindex [ph_parts $blk frequency] 7] 0]
    set a [pcall calc::eval_text "value(ph(out), [format %.17g $f])" $wfx {}]
    check "PH15 `value(ph(out), f)` at a point of the sweep is that point's phase" \
        [list [dg $a ok] [ph_close [list [dg $a value]] [list [lindex $own 7]] 1e-6]] {1 agree}
    ## and on the first fixture, whose `lp` does not wrap
    set blk1 [ph_ac_block $fixture]
    xschem raw read $fixture ac
    check "PH15 the first fixture's `ph(lp)`: every sample equals atan2 of its parts" \
        [ph_close [pcall ph_samples {ph(lp)}] [ph_own [ph_parts $blk1 v(lp)]]] agree
    catch {xschem raw clear}
}

# =============================================================================
# PH16 -- THE LINE FOR A ROW REFUSED FOR THE ANALYSIS IN VIEW (pass 2, F2)
# =============================================================================
## The state's analyses with exactly `on` ticked.
proc ph_an {on} {
    set out {}
    foreach ty {op dc ac tran} { lappend out [dict create type $ty enabled [expr {$ty in $on}]] }
    return $out
}
group PH16 {
    set key [ph_session ph16 [concat $::PH_OUTS $::PH_TROW] $::TR_AN]
    set t [pcall ase::ui::plot_targets $key]
    set r {}
    foreach e [dg $t refused] { if {[lindex $e 0] eq {ph(lp)}} { set r $e } }
    check "PH16 the refused row carries its name and what to press" [lrange $r 2 3] \
        {phout {untick the transient analysis and press ~ to plot the AC rows}}
    ph_stub
    set ::ph_echoes {}
    pcall ase::ui::auto_plot $key run
    check "PH16 the line names the row as the `not plotted` lines do, and ends with what to press; one line per refused row" \
        [ph_said {ase: cannot auto-plot*}] [list \
        {ase: cannot auto-plot 'phout' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows} \
        {ase: cannot auto-plot 'sig' (vf(lp)): Cannot plot vf(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows} \
        {ase: cannot auto-plot 'unw' (phaseDegUnwrapped(vf(lp))): Cannot plot vf(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows}]
    ## THE CURE FOLLOWED: the transient's box unticked (the handler of the
    ## click), then the plot button, with no new run
    set i 0
    foreach a [ase::state_get [ase::session_state $key] analyses] {
        if {[ase::state_get $a type] eq {tran}} { pcall ase::ui::toggle_flag $key analyses $i enabled }
        incr i
    }
    ## (the transient's own row is not what the cure is about)
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $::PH_OUTS]
    set ::ph_echoes {}
    set ::ph_adds {}
    pcall ase::ui::plot_outputs $key
    check "PH16 the cure followed: the row is handed to the viewer, and no `cannot auto-plot` line is said" \
        [list [expr {{ph(lp)} in $::ph_adds}] [ph_said {ase: cannot auto-plot*}]] {1 {}}
    ph_unstub $key
    catch {ase::session_close $key}
    ## every other shape of the cure, and each one followed in the state: with
    ## the boxes it names changed, the viewer shows the row's analysis
    foreach {on ex cure after} {
        {op ac tran}    vf(lp)  {untick the transient analysis and press ~ to plot the AC rows}                          {op ac}
        {op tran}       vf(lp)  {tick the AC analysis, untick the transient analysis and run to plot the AC rows}        {op ac}
        {op ac}         vt(lp)  {tick the transient analysis and run to plot the transient rows}                         {op ac tran}
        {op dc ac tran} vs(lp)  {untick the AC and transient analyses and press ~ to plot the DC sweep rows}             {op dc}
        {op dc}         ph(lp)  {tick the AC analysis and run to plot the AC rows}                                       {op dc ac}
        {op tran}       vdc(lp) {an operating point has no waveform to plot}                                             {}
    } {
        set st [dict create simulator ngspice analyses [ph_an $on]]
        set simt [ase::plot_sim_type $st]
        check "PH16 analyses {$on}, row `$ex`: what to press" \
            [list [expr {[ase::ui::plot_row_refusal $ex $simt] ne {}}] [pcall ase::ui::plot_refusal_cure $st $ex $simt]] [list 1 $cure]
        if {$after ne {}} {
            set st2 [dict create simulator ngspice analyses [ph_an $after]]
            check "PH16 ...and with the boxes as it says ({$after}) the row is not refused" \
                [pcall ase::ui::plot_row_refusal $ex [ase::plot_sim_type $st2]] {}
        }
    }
    set st [dict create simulator ngspice analyses [ph_an {op ac tran}]]
    check "PH16 a row that mixes two analyses, and a row of the analysis in view, get no cure" \
        [list [pcall ase::ui::plot_refusal_cure $st {vt(lp)*vf(lp)} tran] [pcall ase::ui::plot_refusal_cure $st {vt(lp)} tran]] {{} {}}
    check "PH16 the line, pure: a row with no name is named by its expression, a refusal with no cure ends at its sentence" \
        [list [pcall ase::ui::plot_refused_line vf(g) why {} {press x}] [pcall ase::ui::plot_refused_line vf(g) why A {}]] \
        {{ase: cannot auto-plot 'vf(g)': why; press x} {ase: cannot auto-plot 'A' (vf(g)): why}}
}

foreach a $::abortnames { puts "ABORTED band: $a" }
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
exit [expr {$fail ? 1 : 0}]
