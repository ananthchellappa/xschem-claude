# tests/headless/test_ac_sum_of_magnitudes_2019.tcl -- issue 2019: an output
# row that adds or subtracts two AC signals said at the row what it held: the
# difference (or the sum) of the two magnitudes, `|a|-|b|`.
#
# SINCE ISSUE 2043 THE ROW HOLDS THE DIFFERENCE (OR THE SUM) OF THE SIGNALS
# THEMSELVES, and the mark is gone with what it named: it would be untrue. The
# rows below that claimed the mark now claim its absence, at the same places
# (the Value cell, the legend, the Command window at the plot); the rows about
# what is NOT named stand as they were. The numbers of the new arithmetic are
# held by hand in tests/headless/test_ac_real_difference_2043.tcl.
#
# The user's card
# (`difference-of-two-ac-signals-is-the-difference-of-the-magnitudes`, answered
# `say`): "A row that adds or subtracts two AC signals says where you look what
# it is (the difference of the magnitudes), so that no differential gain is
# read from it by mistake; the difference of the signals themselves is sized
# and comes back as a card."
#
# Issue    doc/claude/issues/2019-*.md
# Code     src/ase_window.tcl ase::ui::ac_mags_word, ase::ui::ac_sum_scan,
#          ase::ui::ac_factor_scan, ase::ui::value_cell, ase::ui::mags_lines,
#          ase::ui::plot_legend_name, ase::ui::auto_plot
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   SM1  the rows issue 2019 named (two AC signals with a `+` or a `-`
#        between them, at any depth) carry no mark any more
#   SM2  nor do the others: a ratio, a product, a signal and a number, what a
#        function returns, a transient, a postfix text
#   SM3  the Value cell of such a waveform row and of such a measurement row:
#        `wave`, and the figure alone
#   SM4  the Values are what the sort and the plot's rules read; the figure of
#        `value(-vf(a)+vf(b),f)` is a magnitude, never negative
#   SM5  the rows that were not named read as before
#   SM6  the plot: the viewer is handed the magnitude of the sum of the
#        signals' real and imaginary parts; a row with no curve says that
#   SM8  the legend carries no mark, and the Command window is told no line
#        about magnitudes at the plot
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ac_sum_of_magnitudes_2019
#   tests/headless/run_suites.sh test_ac_sum_of_magnitudes_2019

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch ac_sum_of_magnitudes_2019]

set MINUS "|a|-|b|"
set PLUS  "|a|+|b|"
set BOTH  "|a|\u00b1|b|"

group SM1 {
    foreach {ex exp} [list \
        vf(out)-vf(minus) $MINUS  {vf(out) - vf(minus)} $MINUS  vf(out)+vf(minus) $PLUS \
        if(v1)+if(v2) $PLUS  vf(a)+vf(b)-vf(c) $BOTH  db(vf(out)-vf(minus)) $MINUS \
        value(vf(out)-vf(minus),1k) $MINUS  2e-3*vf(a)-1e-3*vf(b) $MINUS  vf(out)*2-vf(minus)/3 $MINUS \
        -vf(out)-vf(minus) $PLUS  (vf(out)-1)-vf(minus) $MINUS  ((vf(a))-(vf(b))) $MINUS \
        vf(a)*(vf(b)-vf(c)) $MINUS  -(vf(a)-vf(b)) $MINUS  vf(a)-(-vf(b)) $PLUS \
        -vf(lp)+vf(sq) $MINUS  vf(lp)--vf(sq) $PLUS  vf(lp)+-vf(sq) $MINUS  1e-3-vf(sq)+vf(lp) $MINUS \
        -vf(a)+-vf(b) $PLUS  vf(a)-2*-vf(b) $PLUS  vf(a)-(vf(b)-vf(c)) $MINUS  -(-vf(a))-vf(b) $MINUS \
        {vf(a)-vf("in+")} $MINUS  VF(a)-Vf(b) $MINUS  vf(a)**2-vf(b)**2 $MINUS] {
        check "SM1 `$ex` adds or subtracts two AC signals: since issue 2043 it holds the sum of the signals themselves and carries no mark (it was `$exp`)" [pcall ase::ui::ac_mags_word $ex] {}
    }
}
group SM2 {
    foreach ex {vf(out)/vf(minus) vf(out)*vf(minus) 1+vf(loop) vf(out)-1 vf(a)-2e-3 db(vf(out))-db(vf(minus))
                ph(out)-ph(minus) mag(vf(out))-mag(vf(minus)) re(vf(out),ph(out))-re(vf(minus),ph(minus))
                vt(out)-vt(minus) vdc(a)-vdc(b) vf(a)-vt(b) out phout ph(out) vf(out) db(vf(out)) {v(a) v(b) -} {} ( )(} {
        check "SM2 `$ex` is not named (a ratio or a product of magnitudes is the magnitude of the ratio or the product; a function returns a figure of its own; one AC signal, or none)" \
            [pcall ase::ui::ac_mags_word $ex] {}
    }
}

set R_D   {expr vf(lp)-vf(div) plot 1 save 0}
set R_S   {name vsum expr vf(lp)+vf(div) plot 0 save 0}
set R_B   {name vmix expr vf(lp)+vf(div)-vf(sq) plot 0 save 0}
set R_M   {name mdiff expr value(vf(lp)-vf(div),1000) plot 0 save 0}
set R_M1  {name m1 expr value(vf(lp),1000) plot 0 save 0}
set R_M2  {name m2 expr value(vf(div),1000) plot 0 save 0}
set R_MN  {name mneg expr value(-vf(lp)+vf(div),1000) plot 0 save 0}
set R_MP  {name mpos expr value(vf(lp)--vf(div),1000) plot 0 save 0}
set R_MQ  {name msq expr value(vf(lp)-vf(sq),1000) plot 0 save 0}
set R_Q   {name ratio expr vf(lp)/vf(div) plot 0 save 0}
set R_DBD {name dbd expr db(vf(lp))-db(vf(div)) plot 0 save 0}
set R_PD  {name phd expr ph(lp)-ph(div) plot 0 save 0}
set R_T   {name td expr vt(lp)-vt(div) plot 0 save 0}
set R_LP  {name lp expr lp plot 1 save 0}

group SM3 {
    set key [rw_session sm3 [list $R_LP $R_D $R_S $R_B $R_M $R_M1 $R_M2 $R_MN $R_MP $R_MQ $R_Q $R_DBD $R_PD $R_T] $::RW_AC]
    if {$GUI} { set top [rw_window $key] } else { rw_stub }
    set res [ase::session_getattr $key results]
    check "SM3 a waveform row that subtracts two AC signals: its Value cell reads `wave` (it read `wave $MINUS`: the row now holds the difference of the signals)" \
        [rw_cell $key vf(lp)-vf(div)] "wave"
    check "SM3 ...one that adds two, and one that does both: `wave`" \
        [list [rw_cell $key vsum] [rw_cell $key vmix]] [list "wave" "wave"]
    set fig [ase::format_value [ase::ui::output_value $R_M $res]]
    check "SM3 a measurement over such a difference: its figure alone (it was followed by `$MINUS`)" \
        [list [string is double -strict [ase::ui::output_value $R_M $res]] [rw_cell $key mdiff]] [list 1 "$fig"]
    # SM4
    check "SM4 the Values themselves are what they were: `wave` for the waveform rows (the sort by Value and the plot's rules read these)" \
        [list [ase::ui::output_value $R_D $res] [ase::ui::output_value $R_S $res] [ase::ui::value_rank [ase::ui::output_value $R_D $res]] [ase::ui::value_rank [ase::ui::output_value $R_M $res]]] {wave wave 2 0}
    set a [ase::ui::output_value $R_M1 $res] ; set b [ase::ui::output_value $R_M2 $res] ; set d [ase::ui::output_value $R_M $res]
    check "SM4 fixture: `div` is 0 in this file's AC analysis (the reader keeps a floor for it) and `lp` is not, so the difference of the two signals has the magnitude of `lp`" \
        [list [expr {$a > 0.1}] [expr {$b > 0 && $b < 1e-30}]] {1 1}
    check "SM4 the figure of `value(vf(lp)-vf(div),1000)` is the magnitude of the difference of the signals: on this file the magnitude of `lp`" \
        [expr {abs($d - $a) <= 1e-9 * abs($a)}] 1
    ## THE ROW THAT CAN GO RED FOR THE ARITHMETIC: `sq` is the source, 1 at
    ## every frequency, and `lp` is at its corner at 1 kHz. The magnitude of
    ## the difference of the two signals is 0.7071 there (worked out from the
    ## file's real and imaginary parts in band CD1 of
    ## test_ac_real_difference_2043 and in Python); the difference of the two
    ## magnitudes, which the row held before issue 2043, is -0.2929
    set q [ase::ui::output_value $R_MQ $res]
    check "SM4 `value(vf(lp)-vf(sq),1000)` is 0.7071, the magnitude of the difference of the signals, and its cell the figure alone (the difference of the magnitudes is -0.2929)" \
        [list [expr {[string is double -strict $q] ? [format %.4f $q] : $q}] [rw_cell $key msq]] [list 0.7071 [ase::format_value $q]]
    set n [ase::ui::output_value $R_MN $res] ; set p [ase::ui::output_value $R_MP $res]
    check "SM4 `value(-vf(lp)+vf(div),1000)` is the magnitude of `div - lp`, a positive figure (it was the one magnitude less the other, a negative one), and its cell is the figure alone; `value(vf(lp)--vf(div),1000)` is the magnitude of their sum, the figure alone" \
        [list [expr {abs($n - $a) <= 1e-9 * abs($a)}] [rw_cell $key mneg] \
              [expr {abs($p - $a) <= 1e-9 * abs($a)}] [rw_cell $key mpos]] \
        [list 1 "[ase::format_value $n]" 1 "[ase::format_value $p]"]
    # SM5
    check "SM5 the rows that were not named read as before: a ratio, a difference of two dB rows, a difference of two phases, a difference of two transient signals, a signal" \
        [list [rw_cell $key ratio] [rw_cell $key dbd] [rw_cell $key phd] [rw_cell $key td] [rw_cell $key m1]] \
        [list wave wave wave wave [ase::format_value $a]]
    # SM6
    rw_row_set $key vsum plot 1
    rw_hush
    rw_plot $key
    check "SM6 the plot: the viewer is handed the magnitude of the difference and of the sum of the signals, by their real and imaginary parts (it was handed `v(lp) v(div) -` and `v(lp) v(div) +`, the difference and the sum of the magnitudes)" \
        [list [rw_texts $key] [rw_cell $key vf(lp)-vf(div)]] \
        [list {{lp {v(lp) ph(lp) re() v(div) ph(div) re() - dup() * v(lp) ph(lp) im() v(div) ph(div) im() - dup() * + sqrt()} {v(lp) ph(lp) re() v(div) ph(div) re() + dup() * v(lp) ph(lp) im() v(div) ph(div) im() + dup() * + sqrt()}}} "wave"]
    check "SM8 THE LEGEND shows the row with no name under its expression and the named row under its name, with no mark after either (the curve is what the expression says)" \
        [rw_legend $key] [list [list lp "vf(lp)-vf(div)" "vsum"]]
    check "SM8 THE COMMAND WINDOW is told no line about magnitudes at the plot (it was told one a row)" \
        [rw_said {ase: * magnitudes*}] {}
    rw_row_set $key vsum plot 0
    set many {}
    foreach n {a b c d e f} { lappend many [list name d$n expr vf(lp)-vf(div) plot 1 save 0] }
    check "SM8 the lines of a plot for six such rows, and for a row that adds and subtracts: none" \
        [list [pcall ase::ui::mags_lines $many] [pcall ase::ui::mags_lines [list $R_B $R_LP $R_Q]]] [list {} {}]
    rw_analyses $key $::RW_BOTH
    rw_plot $key
    check "SM6 the transient in view: the row has no curve, and its cell says that first" [rw_cell $key vf(lp)-vf(div)] {no curve}
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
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
