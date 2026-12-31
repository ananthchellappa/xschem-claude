# tests/headless/test_plot_needed_analysis_2446.tcl -- issue 2446: the plot shows
# an analysis that a row ticked Plot can be drawn from.
#
# What a designer saw: an operating point, a DC sweep and AC ticked, five rows
# ticked Plot, all of the DC sweep (`is(...)`, `vs(...)`). The plot chose AC and
# refused all five ("Cannot plot is(): the waveform viewer shows AC; ..."), and
# nothing was drawn. The rule (ase::plot_state_needed): where no ticked row can
# be drawn from the analysis the registry's order prefers, the plot shows the
# highest ticked one below it that a ticked row needs and the results file holds
# a curve of; one line in the Command window says which and why.
#
#   K  what the text of a row asks for (ase::plot_row_need)
#   R  the rule, over ticks, rows and what the file holds (ase::plot_shown_type)
#   P  a finished run's plot and the plot button; the rows that stay refused
#   D  the other doors: Ctrl-R, Direct Plot, a save's note, Results > Select
#   N  the same with a results file the ngspice on PATH writes (skips by name)
#
# Fixtures: results files written here (an operating point, a DC sweep of 11
# points, an AC analysis of 21, a transient of 11, noise spectra), any subset.
# Arms: as tests/headless/ase_rows_lib.tcl says. REGISTERED IN `hcases`, `dcases`.
#   tests/headless/run_suites.sh [--nogui|--logdir] test_plot_needed_analysis_2446

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch plot_needed_2446]

## one results file (ASCII) that holds the plots named, in the order given
proc pn_raw {path types} {
    set f [open $path w]
    foreach t $types {
        set cx 0 ; set nv 4 ; set x {}
        switch -- $t {
            op    { set nm {Operating Point} ; set np 1 ; set vars {{v(d) voltage} {v(s) voltage} {i(v1) current} {i(v2) current}} }
            dc    { set nm {DC transfer characteristic} ; set np 11 ; set vars {{v(v-sweep) voltage} {v(d) voltage} {i(v1) current} {i(v2) current}} }
            dc1   { set nm {DC transfer characteristic} ; set np 1 ; set vars {{v(v-sweep) voltage} {v(d) voltage} {i(v1) current} {i(v2) current}} }
            ac    { set nm {AC Analysis} ; set np 21 ; set cx 1 ; set vars {{frequency frequency} {v(d) voltage} {i(v1) current} {i(v2) current}} }
            tran  { set nm {Transient Analysis} ; set np 11 ; set vars {{time time} {v(d) voltage} {i(v1) current} {i(v2) current}} }
            noise { set nm {Noise Spectral Density Curves} ; set np 11 ; set vars {{frequency frequency} {onoise_spectrum voltage} {inoise_spectrum voltage} {onoise_m1 voltage}} }
        }
        puts $f "Title: * issue 2446\nDate: Wed Dec 30 12:00:00  2026\nPlotname: $nm\nFlags: [expr {$cx ? {complex} : {real}}]"
        puts $f "No. Variables: $nv\nNo. Points: $np\nVariables:"
        set i 0
        foreach v $vars { puts $f "\t$i\t[lindex $v 0]\t[lindex $v 1]" ; incr i }
        puts $f "Values:"
        for {set p 0} {$p < $np} {incr p} {
            for {set i 0} {$i < $nv} {incr i} {
                set y [expr {$i == 0 && $t in {ac noise} ? pow(10, $p / 5.0) : ($p + 1) * ($i + 1) * 1e-2}]
                set s [format %.15e $y]
                if {$cx} { append s ",[format %.15e 0.0]" }
                puts $f [expr {$i == 0 ? " $p\t$s" : "\t$s"}]
            }
            puts $f {}
        }
    }
    close $f
    return $path
}
set F_ALL   [pn_raw [file join $scratch f_all.raw]   {op dc ac}]
set F_NODC  [pn_raw [file join $scratch f_nodc.raw]  {op ac}]
set F_NOAC  [pn_raw [file join $scratch f_noac.raw]  {op dc}]
set F_DC1   [pn_raw [file join $scratch f_dc1.raw]   {op dc1 ac}]
set F_OP    [pn_raw [file join $scratch f_op.raw]    {op}]
set F_4     [pn_raw [file join $scratch f_4.raw]     {op dc ac tran}]
set F_NZ    [pn_raw [file join $scratch f_nz.raw]    {op dc noise ac}]
set F_NONE  [file join $scratch no_such.raw]
set ::rw_fixture $F_ALL

proc pn_an {args} {
    set out {}
    foreach t {op dc ac tran noise} { lappend out [list type $t enabled [expr {$t in $args}]] }
    return $out
}
## rows ticked Plot, one for each text; a text with a leading ! is not ticked
proc pn_rows {args} {
    set out {} ; set i 0
    foreach e $args {
        set on 1
        if {[string index $e 0] eq {!}} { set on 0 ; set e [string range $e 1 end] }
        lappend out [list name r[incr i] expr $e plot $on save 0]
    }
    return $out
}
proc pn_st {an rows} { return [dict create simulator ngspice analyses $an outputs $rows] }
proc pn_type {an rows f} { return [pcall ase::plot_shown_type [pn_st $an $rows] $f] }

set SAY "ase: the plot shows the DC sweep, not AC: no row ticked Plot can be drawn from AC"

group K {
    set got {}
    foreach e {v(d) d @m1[gm] -i(v1) vt(d) vf(d) is(v1) vs(d) -is(v1) vdc(d) ph(d) {vs(d) 2 *} vs(d)*2 2*vf(d)+1
               is(v1)/vf(d) v(d)*2 onoise_spectrum v(onoise_spectrum) onoise_total onoise.m1.id 3.3 {}} {
        lappend got [pcall ase::plot_row_need $e]
    }
    check "T2446-K1 what the text of a row asks of the viewer: a net, a device's parameter and a signed current any; vt() the transient, vf() and ph() AC, is() and vs() the DC sweep, vdc() the operating point, in a formula too; two analyses, a formula that names none, a noise total and a number none; a noise vector noise" \
        $got {any any any any tran ac dc dc dc op ac dc dc ac none none noise noise none noise none none}
    check "T2446-K2 a measurement call is a number and no curve, alone and inside a formula" \
        [list [pcall ase::plot_row_need {ymax(vf(d))}] [pcall ase::plot_row_need {2*ymax(vf(d))}] \
              [expr {[pcall calc::meas_split {ymax(vf(d))}] ne {}}]] {none none 1}
    check "T2446-K3 the rule and the refusal of a row agree: a row that needs an analysis is refused for the others and taken for its own" \
        [lmap {e t} {vf(d) ac is(v1) dc vt(d) tran ph(d) ac} {
            lmap s {dc ac tran} { expr {([ase::ui::plot_row_refusal $e $s] eq {}) == ($s eq $t)} } }] \
        {{1 1 1} {1 1 1} {1 1 1} {1 1 1}}
}

group R {
    set A3 [pn_an op dc ac]
    set DCR [pn_rows is(v1) is(v2) vs(d) vs(s) vs(sns)]
    check "T2446-R1 THE DESIGNER'S CASE: OP, DC and AC ticked, five rows of the DC sweep ticked Plot, none of AC: the DC sweep; the registry's order still answers ac" \
        [list [pn_type $A3 $DCR $F_ALL] [ase::plot_sim_type [pn_st $A3 $DCR]]] {dc ac}
    check "T2446-R2 one row that AC draws keeps AC: a row of AC, a phase row, a net that names no analysis" \
        [list [pn_type $A3 [concat $DCR [pn_rows vf(d)]] $F_ALL] [pn_type $A3 [concat $DCR [pn_rows ph(d)]] $F_ALL] \
              [pn_type $A3 [concat $DCR [pn_rows v(d)]] $F_ALL] [pn_type $A3 [concat $DCR [pn_rows d]] $F_ALL]] {ac ac ac ac}
    check "T2446-R3 a row of AC with its Plot unticked does not count, nor one that no analysis draws: a measurement of AC, a row that mixes both, a formula that names none" \
        [list [pn_type $A3 [concat $DCR [pn_rows !vf(d)]] $F_ALL] [pn_type $A3 [concat $DCR [pn_rows ymax(vf(d))]] $F_ALL] \
              [pn_type $A3 [concat $DCR [pn_rows is(v1)/vf(d)]] $F_ALL] [pn_type $A3 [concat $DCR [pn_rows v(d)*2]] $F_ALL]] {dc dc dc dc}
    check "T2446-R4 what the file does not hold is not chosen: no DC sweep in it, a DC sweep of one point, an operating point alone, no file" \
        [list [pn_type $A3 $DCR $F_NODC] [pn_type $A3 $DCR $F_DC1] [pn_type $A3 $DCR $F_OP] [pn_type $A3 $DCR $F_NONE] [pn_type $A3 $DCR {}]] {ac ac ac ac ac}
    check "T2446-R5 AC ticked after the run, so not in the file: a row of AC does not hold the plot on it; a net's row does" \
        [list [pn_type $A3 [concat $DCR [pn_rows vf(d)]] $F_NOAC] [pn_type $A3 [concat $DCR [pn_rows v(d)]] $F_NOAC]] {dc ac}
    check "T2446-R6 only a TICKED analysis is chosen: the DC sweep in the file and unticked" [pn_type [pn_an op ac] $DCR $F_ALL] ac
    set A4 [pn_an op dc ac tran]
    check "T2446-R7 the HIGHEST one that a row needs: with the transient ticked too, rows of the DC sweep and of AC give ac, of the DC sweep alone dc, one of the transient tran" \
        [list [pn_type $A4 [pn_rows is(v1) vf(d)] $F_4] [pn_type $A4 [pn_rows is(v1)] $F_4] [pn_type $A4 [pn_rows is(v1) vt(d)] $F_4]] {ac dc tran}
    check "T2446-R8 rows of the operating point have no curve: it is never chosen for them" \
        [list [pn_type $A3 [pn_rows vdc(d)] $F_ALL] [pn_type [pn_an op dc] [pn_rows vdc(d)] $F_ALL]] {ac dc}
    check "T2446-R9 no row ticked: the preferred one" [pn_type $A3 [pn_rows !is(v1)] $F_ALL] ac
    set A5 [pn_an op dc ac noise]
    check "T2446-R10 beside noise: AC with only a spectrum's row ticked shows noise, with a DC row too noise (the higher), with a net ac; a spectrum the file does not hold is not needed; noise above the DC sweep keeps its own rule" \
        [list [pn_type $A5 [pn_rows onoise_spectrum] $F_NZ] [pn_type $A5 [pn_rows onoise_spectrum is(v1)] $F_NZ] [pn_type $A5 [pn_rows onoise_spectrum d] $F_NZ] \
              [pn_type $A5 [pn_rows onoise_spectrum is(v1)] $F_ALL] [pn_type [pn_an op dc noise] [pn_rows is(v1)] $F_NZ] [pn_type [pn_an op dc noise] [pn_rows onoise_spectrum is(v1)] $F_NZ]] \
        {noise noise ac dc dc noise}
    check "T2446-R11 the state of the session is not changed, and without a lower choice it is answered as it was" \
        [list [expr {[ase::plot_state_shown [pn_st $A3 [pn_rows vf(d)]] $F_ALL] eq [pn_st $A3 [pn_rows vf(d)]]}] \
              [ase::state_get [ase::plot_state_shown [pn_st $A3 $DCR] $F_ALL] plot_over]] {1 ac}
    check "T2446-R12 the sentence: one analysis passed over, two, and one that the result does not hold" \
        [list [pcall ase::ui::plot_lowered_line [ase::plot_state_shown [pn_st $A3 $DCR] $F_ALL] $F_ALL] \
              [pcall ase::ui::plot_lowered_line [ase::plot_state_shown [pn_st $A4 $DCR] $F_4] $F_4] \
              [pcall ase::ui::plot_lowered_line [ase::plot_state_shown [pn_st $A4 $DCR] $F_ALL] $F_ALL]] \
        [list $SAY \
              "ase: the plot shows the DC sweep, not the transient or AC: no row ticked Plot can be drawn from the transient or AC" \
              "ase: the plot shows the DC sweep, not the transient or AC: no row ticked Plot can be drawn from the transient or AC (the result holds no curve of the transient)"]
}

proc pn_open {sub rows an {f {}}} {
    set key [rw_session $sub $rows $an]
    if {$f ne {}} {
        file copy -force $f $::rw_raw
        ase::session_setattr $key results [ase::ui::results_from_disk $key]
    }
    if {$::GUI} { rw_window $key } else { rw_stub }
    rw_hush
    return $key
}
proc pn_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        catch {update}
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
proc pn_texts {key} { return [lsort [concat {*}[rw_texts $key]]] }
proc pn_said {} { return [list [llength [rw_said {ase: the plot shows *}]] [llength [rw_said {*Cannot plot*}]]] }

group P {
    set rows [pn_rows is(v1) is(v2) vs(d)]
    set key [pn_open p1 $rows [pn_an op dc ac]]
    rw_finished $key
    check "T2446-P1 A FINISHED RUN DRAWS THE ROWS OF THE DC SWEEP with AC ticked beside it: three curves, one line that says which analysis is shown and why, no refusal" \
        [list [pn_texts $key] [pn_said] [rw_said {ase: the plot shows *}]] [list {i(v1) i(v2) v(d)} {1 0} [list $SAY]]
    if {$GUI} {
        check "T2446-P1 the viewer shows the DC sweep, and the Value cells read wave" \
            [list [rw_cur $key] [rw_cell $key r1] [rw_cell $key r3]] {dc wave wave}
    }
    rw_hush
    rw_plot $key
    check "T2446-P2 the plot button too, with one line per press" [list [pn_texts $key] [pn_said]] {{i(v1) i(v2) v(d)} {1 0}}
    ## a row of AC ticked: today's plot and today's sentences
    pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [concat $rows [list {name ra expr vf(d) plot 1 save 0}]]]
    rw_hush
    rw_plot $key
    check "T2446-P3 one row of AC ticked: AC is shown as before, the three rows of the DC sweep are refused with the sentence they had, and no line of a lower analysis" \
        [list [pn_texts $key] [pn_said] [lindex [rw_said {*Cannot plot is()*}] 0]] \
        [list v(d) {0 3} "ase: cannot auto-plot 'r1' (is(v1)): Cannot plot is(): the waveform viewer shows AC; untick the AC analysis and press ~ to plot the DC sweep rows"]
    ## the cure that sentence names
    rw_analyses $key [pn_an op dc]
    rw_hush
    rw_plot $key
    check "T2446-P4 the cure that sentence names, followed: AC unticked and the plot button: the DC sweep's rows, and no line of a lower analysis (none is ticked above it)" \
        [list [pn_texts $key] [lindex [pn_said] 0]] {{i(v1) i(v2) v(d)} 0}
    pn_close $key

    set key [pn_open p5 [pn_rows is(v1) is(v1)/vf(d)] [pn_an op dc ac]]
    rw_plot $key
    check "T2446-P5 a row that mixes both keeps its sentence, beside the drawn one" \
        [list [pn_texts $key] [pn_said] [string match {*is() and vf() read different analyses*} [lindex [rw_said {*Cannot plot*}] 0]]] {i(v1) {1 1} 1}
    pn_close $key

    set key [pn_open p6 [pn_rows is(v1) vf(d)] [pn_an op dc ac] $F_NOAC]
    rw_plot $key
    check "T2446-P6 AC ticked after the run: the DC row is drawn, the line says the result holds no curve of AC, and the row of AC is told to run" \
        [list [pn_texts $key] [string match {*(the result holds no curve of AC)} [lindex [rw_said {ase: the plot shows *}] 0]] [lindex [rw_said {*Cannot plot*}] 0]] \
        [list i(v1) 1 "ase: cannot auto-plot 'r2' (vf(d)): Cannot plot vf(): the waveform viewer shows DC sweep; the result holds no AC curve: run to plot the AC rows"]
    pn_close $key

    set key [pn_open p7 [pn_rows is(v1)] [pn_an op dc ac] $F_NODC]
    rw_plot $key
    check "T2446-P7 no DC sweep in the result: nothing to show in AC's place, today's refusal" [list [pn_texts $key] [pn_said]] {{} {0 1}}
    pn_close $key
}

group D {
    set key [pn_open d1 [pn_rows is(v1) vs(d)] [pn_an op dc ac]]
    check "T2446-D1 Ctrl-R reads what the plot shows, and a saved result is noted so" \
        [list [lindex [pcall ase::ui::reload_source $key] 1] \
              [pcall ase::saved_viewtype [ase::session_state $key] {op dc ac} $::rw_raw]] {dc dc}
    pcall ase::result_sel_note $key {}
    pcall ase::ui::rsel_note $key $::rw_raw ac lastrun
    rw_hush
    rw_plot $key
    check "T2446-D2 AC CHOSEN IN RESULTS > SELECT IS READ AS CHOSEN: the DC rows are refused, with no line of a lower analysis; Ctrl-R reads it too" \
        [list [pn_said] [lindex [pcall ase::ui::reload_source $key] 1]] {{0 2} ac}
    pn_close $key
    if {$GUI} {
        set key [pn_open d3 [pn_rows is(v1) vs(d)] [pn_an op dc ac]]
        rw_plot $key
        set r [pcall ase::ui::dp_finish $key [list i(v2)]]
        update
        check "T2446-D3 a Direct Plot after it stays on the DC sweep, beside the curves drawn" [list $r [rw_cur $key] [llength [pn_texts $key]]] {1 dc 3}
        rw_hush
        rw_key $key <Control-r>
        update
        check "T2446-D4 Ctrl-R pressed in the viewer keeps the DC sweep and its curves" [list [rw_cur $key] [llength [pn_texts $key]] [llength [rw_said {*Cannot plot*}]]] {dc 3 0}
        pn_close $key
        set key [pn_open d5 [pn_rows onoise_spectrum] [pn_an op dc ac noise] $F_NZ]
        rw_plot $key
        set t [list [rw_cur $key] [pn_texts $key] [lindex [pn_said] 0]]
        set r [pcall ase::ui::dp_finish $key [list v(d)]]
        update
        check "T2446-D5 AC beside noise with only a spectrum's row ticked: noise is drawn; a net picked by Direct Plot is drawn from AC, as before (a noise result holds no net)" \
            [list $t $r [rw_cur $key]] {{noise onoise_spectrum 1} 1 ac}
        pn_close $key
    } else {
        puts "skip: T2446-D3, T2446-D4, T2446-D5 need a display (the real viewer: a Direct Plot, Ctrl-R)"
    }
}

group N {
    set ng [auto_execok ngspice]
    if {$ng eq {}} {
        puts "skip: T2446-N1 needs ngspice on PATH"
    } else {
        set d [file join $scratch ng] ; file mkdir $d
        set f [open [file join $d t.cir] w]
        puts $f "* issue 2446\nV1 a 0 dc 1 ac 1\nR1 a d 1k\nR2 d 0 1k\n.control\nset filetype=ascii\nset appendwrite\ndc V1 0 1 0.1\nwrite t.raw\nac dec 5 1 1k\nwrite t.raw\nop\nwrite t.raw\nquit\n.endc\n.end"
        close $f
        set rc [catch {exec timeout 60 sh -c {cd "$1" && exec "$2" -b t.cir} sh $d [lindex $ng 0] < /dev/null 2>@1} out]
        set nf [file join $d t.raw]
        if {![file isfile $nf]} {
            puts "skip: T2446-N1 the ngspice on PATH wrote no results file"
        } else {
            check "T2446-N1 of a results file ngspice writes: its curves, and the rule" \
                [list [lsort [pcall ase::raw_curve_types $nf]] [pn_type [pn_an op dc ac] [pn_rows is(v1) vs(d)] $nf] [pn_type [pn_an op dc ac] [pn_rows is(v1) vf(d)] $nf]] \
                {{ac dc} dc ac}
        }
    }
}

rw_bgcheck
catch {xschem raw clear}
catch {test_scratch_drop $scratch}
puts "----"
puts "test_plot_needed_analysis_2446: $npass passed, $fail failed"
# `RESULT:` stays last: the regression publishes a case's last `RESULT:` line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } else { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
