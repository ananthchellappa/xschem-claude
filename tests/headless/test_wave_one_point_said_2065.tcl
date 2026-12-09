# tests/headless/test_wave_one_point_said_2065.tcl -- issue 2065: a result
# that holds one point is said, and draws no curve.
#
# The user's card (`result-of-one-point-is-not-in-view-on-its-strip`, answered
# `say`): "The viewer says that the result holds one point and draws no curve."
#
# Issue    doc/claude/issues/2065-*.md
# Code     src/wave_viewer.tcl wviewer::one_point, wviewer::one_point_say,
#          wviewer::attach_raw, wviewer::rawbar_load
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   P2065-1  the question: does the data read hold one point
# Bands (display arm only)
#   P2065-2  a run's plot over a result of one point: the line, once
#   P2065-3  the totals of a noise analysis typed in the viewer's own bar: the
#            line, once; the strips are as they were
#   P2065-4  a result of two points and one of many say nothing
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_one_point_said_2065
#   tests/headless/run_suites.sh test_wave_one_point_said_2065

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch wave_one_point_said_2065]

set R_LP   {name lp expr lp plot 1 save 0}
set ONE "holds one point: no curve is drawn from it (a curve needs two points)"

## the question asked of a file read into the current sheet's data, which is
## cleared again (no viewer and no display are needed for it)
proc p_one {file type} {
    set r {}
    if {[catch {
        xschem raw clear
        xschem raw read $file $type
        set r [wviewer::one_point]
        xschem raw clear
    } e]} { return ERR:$e }
    return $r
}

group P2065-1 {
    set d [file join $scratch q]
    file mkdir $d
    ws_tran_file [file join $d one.raw] 1
    ws_tran_file [file join $d two.raw] 2
    ws_totals_file [file join $d totals.raw]
    check "P2065-1 does the data read hold one point: a transient of one point yes; of two points no; the fixture's transient and its AC sweep no; with no data read, no" \
        [list [p_one [file join $d one.raw] tran] [p_one [file join $d two.raw] tran] [p_one $::rw_fixture tran] [p_one $::rw_fixture ac] [pcall wviewer::one_point]] \
        {1 0 0 0 0}
    ## a stepped run: three data sets of one point each; and one of one point beside one of two
    set f [open [file join $d step3.raw] w] ; fconfigure $f -translation binary
    foreach i {1 2 3} { ws_block $f {Transient Analysis} real [ws_vars time {lp div}] 1 }
    close $f
    set f [open [file join $d mixed.raw] w] ; fconfigure $f -translation binary
    ws_block $f {Transient Analysis} real [ws_vars time {lp div}] 1
    ws_block $f {Transient Analysis} real [ws_vars time {lp div}] 2
    close $f
    check "P2065-1 a result of several data sets (a stepped run): three of one point each are counted, and the line then says `in each of its 3 data sets`; one of one point beside one of two is not such a result" \
        [list [p_one [file join $d step3.raw] tran] [p_one [file join $d mixed.raw] tran] [ws_body ::wviewer::one_point_say { in each of its $nd data sets}]] {3 0 1}
    check "P2065-1 a load that read asks it: the load every plot and the reload make (wviewer::attach_raw), and a file typed in the viewer's own bar (wviewer::rawbar_load)" \
        [list [ws_body ::wviewer::attach_raw {wviewer::one_point_say $token}] [ws_body ::wviewer::rawbar_load {wviewer::one_point_say $token}]] {1 1}
}

if {$GUI} {
    group P2065-2 {
        set key [rw_session p2 [list $R_LP] $::RW_TR]
        ws_tran_file $::rw_raw 1
        ws_results $key
        set top [rw_window $key]
        rw_hush
        rw_finished $key
        check "P2065-2 A RUN'S PLOT OVER A RESULT OF ONE POINT: one line says that the result holds one point and that no curve is drawn (nothing was said: the strip showed its name and no curve)" \
            [rw_said {wviewer: *holds one point*}] [list "wviewer: tbrw_ase.raw (tran) $ONE"]
        rw_hush
        rw_key $key <Control-Key-r>
        check "P2065-2 Ctrl-R on it says the line again, once, after every read" [llength [rw_said {wviewer: *holds one point*}]] 1
        check "P2065-2 no background error" $::rw_bg {}
        ws_close $key
    }
    group P2065-3 {
        set key [rw_session p3 [list $R_LP] $::RW_TR]
        set top [rw_window $key]
        rw_finished $key
        set l0 [rw_legend $key]
        set tf [file join [file dirname $::rw_raw] totals.raw]
        ws_totals_file $tf
        rw_hush
        set r [pcall wviewer::rawbar_load $key $tf]
        update
        check "P2065-3 THE TOTALS OF A NOISE ANALYSIS (one point, no frequency) typed in the viewer's own bar: the line, once, names the file and no kind (it read `totals.raw (op)`: the engine reads the totals as an operating point, which they are not); the strips and their names are as they were" \
            [list $r [rw_said {wviewer: *holds one point*}] [expr {[rw_legend $key] eq $l0}]] \
            [list 1 [list "wviewer: totals.raw $ONE"] 1]
        ws_close $key
    }
    group P2065-4 {
        set key [rw_session p4 [list $R_LP] $::RW_TR]
        ws_tran_file $::rw_raw 2
        ws_results $key
        set top [rw_window $key]
        rw_hush
        rw_finished $key
        set two [rw_said {wviewer: *holds one point*}]
        ws_tran_file $::rw_raw 300
        ws_results $key
        rw_finished $key
        rw_key $key <Control-Key-r>
        check "P2065-4 a result of two points, and one of three hundred at the run's plot and at Ctrl-R: the line is not said" \
            [list $two [rw_said {wviewer: *holds one point*}]] {{} {}}
        ws_close $key
    }
} else {
    puts "skip: P2065-2 to P2065-4 need a display (the real viewer's load, its bar and a real Ctrl-R)"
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
