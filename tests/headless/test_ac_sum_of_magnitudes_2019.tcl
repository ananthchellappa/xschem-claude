# tests/headless/test_ac_sum_of_magnitudes_2019.tcl -- issue 2019: an output
# row that adds or subtracts two AC signals says at the row what it holds: the
# difference (or the sum) of the two magnitudes.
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
#   SM1  which rows are named (pure): two AC signals with a `+` or a `-`
#        between them, at any depth
#   SM2  which are not: a ratio, a product, a signal and a number, what a
#        function returns, a transient, a postfix text
#   SM3  the Value cell of such a waveform row and of such a measurement row
#   SM4  nothing of what the row computes moved, and the words are true: the
#        figure of `value(vf(a)-vf(b),f)` is the figure of the one magnitude
#        less the figure of the other
#   SM5  the rows that are not named read as before
#   SM6  the plot: the viewer is handed the same text; a row with no curve
#        says that first
#   SM7  (display) the words fit the Value column of the session window
#   SM8  the legend carries the mark, and the Command window is told the whole
#        sentence at the plot, once per plot per row, with no flood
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
        check "SM1 `$ex` adds or subtracts two AC signals: named, with the sign the two stand with against each other (a term's own sign is counted with the operator before it)" [pcall ase::ui::ac_mags_word $ex] $exp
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
set R_Q   {name ratio expr vf(lp)/vf(div) plot 0 save 0}
set R_DBD {name dbd expr db(vf(lp))-db(vf(div)) plot 0 save 0}
set R_PD  {name phd expr ph(lp)-ph(div) plot 0 save 0}
set R_T   {name td expr vt(lp)-vt(div) plot 0 save 0}
set R_LP  {name lp expr lp plot 1 save 0}

group SM3 {
    set key [rw_session sm3 [list $R_LP $R_D $R_S $R_B $R_M $R_M1 $R_M2 $R_MN $R_MP $R_Q $R_DBD $R_PD $R_T] $::RW_AC]
    if {$GUI} { set top [rw_window $key] } else { rw_stub }
    set res [ase::session_getattr $key results]
    check "SM3 a waveform row that subtracts two AC signals: its Value cell reads `wave $MINUS` (it read `wave`, and nothing said that it is not the differential signal)" \
        [rw_cell $key vf(lp)-vf(div)] "wave $MINUS"
    check "SM3 ...one that adds two: `wave $PLUS`; one that does both: the two signs in one" \
        [list [rw_cell $key vsum] [rw_cell $key vmix]] [list "wave $PLUS" "wave $BOTH"]
    set fig [ase::format_value [ase::ui::output_value $R_M $res]]
    check "SM3 a measurement over such a difference: its figure first, then `$MINUS`" \
        [list [string is double -strict [ase::ui::output_value $R_M $res]] [rw_cell $key mdiff]] [list 1 "$fig $MINUS"]
    # SM4
    check "SM4 the Values themselves are what they were: `wave` for the waveform rows (the sort by Value and the plot's rules read these)" \
        [list [ase::ui::output_value $R_D $res] [ase::ui::output_value $R_S $res] [ase::ui::value_rank [ase::ui::output_value $R_D $res]] [ase::ui::value_rank [ase::ui::output_value $R_M $res]]] {wave wave 2 0}
    set a [ase::ui::output_value $R_M1 $res] ; set b [ase::ui::output_value $R_M2 $res] ; set d [ase::ui::output_value $R_M $res]
    check "SM4 THE WORDS ARE TRUE: the figure of `value(vf(lp)-vf(div),1000)` is the figure of `value(vf(lp),1000)` less the figure of `value(vf(div),1000)`, the difference of the two magnitudes (and both magnitudes are there to subtract)" \
        [list [expr {abs($d - ($a - $b)) <= 1e-9 * (abs($a) + abs($b))}] [expr {$a > 0 && $b > 0}]] {1 1}
    set n [ase::ui::output_value $R_MN $res] ; set p [ase::ui::output_value $R_MP $res]
    check "SM4 THE SIGN OF THE WORD IS TRUE where a term carries a sign of its own: `value(-vf(lp)+vf(div),1000)` is the one magnitude less the other and its cell says `$MINUS` (it said `$PLUS`); `value(vf(lp)--vf(div),1000)` is their sum and its cell says `$PLUS` (it said `$MINUS`)" \
        [list [expr {abs($n - ($b - $a)) <= 1e-9 * (abs($a) + abs($b))}] [rw_cell $key mneg] \
              [expr {abs($p - ($a + $b)) <= 1e-9 * (abs($a) + abs($b))}] [rw_cell $key mpos]] \
        [list 1 "[ase::format_value $n] $MINUS" 1 "[ase::format_value $p] $PLUS"]
    # SM5
    check "SM5 the rows that are not named read as before: a ratio, a difference of two dB rows, a difference of two phases, a difference of two transient signals, a signal" \
        [list [rw_cell $key ratio] [rw_cell $key dbd] [rw_cell $key phd] [rw_cell $key td] [rw_cell $key m1]] \
        [list wave wave wave wave [ase::format_value $a]]
    # SM6
    rw_row_set $key vsum plot 1
    rw_hush
    rw_plot $key
    check "SM6 the plot: the viewer is handed the rows' texts as before the change" \
        [list [rw_texts $key] [rw_cell $key vf(lp)-vf(div)]] [list {{lp {v(lp) v(div) -} {v(lp) v(div) +}}} "wave $MINUS"]
    check "SM8 THE LEGEND carries the mark of the Value cell after the row's name: the row with no name after its expression, the named row after its name (the legend titled the curve with the expression of the difference of the signals, and nothing there said that it is not)" \
        [rw_legend $key] [list [list lp "vf(lp)-vf(div) $MINUS" "vsum $PLUS"]]
    check "SM8 THE COMMAND WINDOW is told the whole sentence at the plot, one line a row" \
        [rw_said {ase: * magnitudes*}] \
        [list "ase: 'vf(lp)-vf(div)' is the difference of the two magnitudes, $MINUS, not of the two signals: do not read a differential gain from it" \
              "ase: 'vsum' (vf(lp)+vf(div)) is the sum of the two magnitudes, $PLUS, not of the two signals: do not read the gain of their sum from it"]
    rw_hush
    rw_plot $key
    check "SM8 ...once per plot: the next plot says the two lines again, once each" [llength [rw_said {ase: * magnitudes*}]] 2
    rw_row_set $key vsum plot 0
    set many {}
    foreach n {a b c d e f} { lappend many [list name d$n expr vf(lp)-vf(div) plot 1 save 0] }
    check "SM8 no flood: six such rows are four lines and one that counts the other two; a row that adds and subtracts is said in its own words; rows that do neither are not said" \
        [list [llength [pcall ase::ui::mags_lines $many]] [lindex [pcall ase::ui::mags_lines $many] end] \
              [pcall ase::ui::mags_lines [list $R_B $R_LP $R_Q]]] \
        [list 5 "ase: 2 more plotted rows add or subtract the magnitudes of AC signals; the Value cell of each says which" \
              [list "ase: 'vmix' (vf(lp)+vf(div)-vf(sq)) is sums and differences of magnitudes, |a|+-|b|, not of the signals: do not read the gain of their sum or difference from it"]]
    if {$GUI} {
        set tv $top.body.outs.tv
        set f [ttk::style lookup [$tv cget -style] -font]
        if {$f eq {}} { set f TkDefaultFont }
        check "SM7 (display) the words of a waveform row, and a figure of five characters with its signs, fit the Value column of the session window as it opens (their width in the pane's own font against the column's)" \
            [list [expr {[font measure $f "wave $BOTH"] + 8 <= [$tv column value -width]}] \
                  [expr {[font measure $f "96.46 $MINUS"] + 8 <= [$tv column value -width]}]] {1 1}
    }
    rw_analyses $key $::RW_BOTH
    rw_plot $key
    check "SM6 the transient in view: the row has no curve, and its cell says that first" [rw_cell $key vf(lp)-vf(div)] {no curve}
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
}
if {!$GUI} { puts "skip: SM7 needs a display (the session window's Value column and its font)" }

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
