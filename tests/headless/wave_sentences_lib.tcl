# tests/headless/wave_sentences_lib.tcl -- the results files the five suites of
# the Waveform Viewer's sentences write for themselves (issues 2063 to 2067):
#   test_wave_is_empty_names_saved_2063.tcl   test_wave_other_doors_no_curve_2064.tcl
#   test_wave_one_point_said_2065.tcl         test_wave_legend_cut_signal_2066.tcl
#   test_ase_row_other_kind_cause_2067.tcl
# Sourced by each of them right after ase_rows_lib.tcl (whose session, window
# and Command window helpers they use); it starts nothing itself.

## one binary block of a results file: its header, then `np` points of
## `nv` real numbers each (`complex` 1: of `nv` pairs)
proc ws_block {f plot flags vars np} {
    puts -nonewline $f "Title: ws fixture\nDate: Wed Dec  9 00:00:00  2026\nPlotname: $plot\nFlags: $flags\nNo. Variables: [llength $vars]\nNo. Points: $np\nVariables:\n"
    set i -1
    foreach v $vars { puts -nonewline $f "\t[incr i]\t[lindex $v 0]\t[lindex $v 1]\n" }
    puts -nonewline $f "Binary:\n"
    set cx [expr {$flags eq {complex}}]
    for {set p 0} {$p < $np} {incr p} {
        set k -1
        foreach v $vars {
            incr k
            if {$k == 0} {
                set x [expr {[lindex $v 1] eq {time} ? $p * 1e-6 : pow(10.0, 6.0 * $p / ($np > 1 ? $np - 1.0 : 1.0))}]
            } else {
                set x [expr {$k * 0.25 * (1.0 + sin($p / 5.0))}]
            }
            puts -nonewline $f [binary format q $x]
            if {$cx} { puts -nonewline $f [binary format q [expr {$k == 0 ? 0.0 : 0.1 * $k}]] }
        }
    }
}
proc ws_vars {x nets} {
    set out [list [list $x $x]]
    foreach n $nets { lappend out [list v($n) voltage] }
    return $out
}
## a transient alone, of `np` points, with the nets `nets`
proc ws_tran_file {path np {nets {lp div}}} {
    set f [open $path w]
    fconfigure $f -translation binary
    ws_block $f {Transient Analysis} real [ws_vars time $nets] $np
    close $f
}
## a noise sweep alone (versus frequency, 1 Hz to 1 MHz)
proc ws_noise_file {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    ws_block $f {Noise Spectral Density Curves} real \
        {{frequency frequency} {onoise_spectrum voltage-density} {inoise_spectrum voltage-density}} 21
    close $f
}
## the totals of a noise analysis alone: one point, no frequency
proc ws_totals_file {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    puts -nonewline $f "Title: ws fixture\nDate: Wed Dec  9 00:00:00  2026\nPlotname: Integrated Noise\nFlags: real\nNo. Variables: 2\nNo. Points: 1\nVariables:\n\t0\tv(onoise_total)\tvoltage\n\t1\tv(inoise_total)\tvoltage\nBinary:\n"
    puts -nonewline $f [binary format q2 {1e-5 2e-5}]
    close $f
}
## a transient, an AC sweep and a noise sweep in one file, as one run writes them
proc ws_three_file {path {nets {lp div}}} {
    set f [open $path w]
    fconfigure $f -translation binary
    ws_block $f {Transient Analysis} real [ws_vars time $nets] 40
    ws_block $f {AC Analysis} complex [ws_vars frequency $nets] 21
    ws_block $f {Noise Spectral Density Curves} real \
        {{frequency frequency} {onoise_spectrum voltage-density} {inoise_spectrum voltage-density}} 21
    close $f
}
## the session's own results file replaced by one of the above, and its Values read again
proc ws_results {key} {
    catch {ase::session_setattr $key results [ase::ui::results_from_disk $key]}
}
proc ws_close {key} {
    catch {wviewer::close $key}
    catch {ase::ui::close $key}
    catch {update}
    catch {ase::session_close $key}
}
## does the proc `p` hold the text `what`?
proc ws_body {p what} { return [expr {[string first $what [info body $p]] >= 0}] }
## as ws_body, over the body's STATEMENTS only: a line that holds nothing but
## a comment, and an empty line, are left out before the search, so a row
## holds the order of two statements and none of the words of a comment
## between them (a comment may be worded anew; the row then still stands)
proc ws_body_code {p what} {
    set code {}
    foreach l [split [info body $p] \n] {
        set t [string trimleft $l]
        if {$t eq {} || [string index $t 0] eq {#}} continue
        lappend code $l
    }
    return [expr {[string first $what [join $code \n]] >= 0}]
}
