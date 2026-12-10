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
# SINCE ISSUE 2144 THE CODE OF THE MARK IS GONE TOO (the proc that answered the
# mark's word, the proc that made the Command window's lines and its call at
# the plot, the branches of the Value cell and of the legend's name that asked
# for the word). Rows SM1, SM2 and the last row of SM8 asked those procs; they
# now ask the places a user looks: the legend's name of a row with the text,
# and what the Command window is told at a plot. Band S2144 holds that the
# code is gone and names the one piece that stays, with what still reaches it.
#
# Issue    doc/claude/issues/2019-*.md, doc/claude/issues/2144-*.md
# Code     src/ase_window.tcl ase::ui::value_cell, ase::ui::plot_legend_name,
#          ase::ui::auto_plot; src/wave_viewer.tcl wviewer::name_cut
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   SM1  the rows issue 2019 named (two AC signals with a `+` or a `-`
#        between them, at any depth): the legend's name of each is its text
#        alone
#   SM2  and of the others: a ratio, a product, a signal and a number, what a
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
#   S2144  the code of the mark is gone from `src/`; the legend's cut still
#        keeps a mark in bars whole, for a name a state of before issue 2043
#        stored on a waveform whose row is gone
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
        check "SM1 `$ex` adds or subtracts two AC signals: since issue 2043 it holds the sum of the signals themselves, and the legend's name of a row with this text is the text alone (issue 2019 wrote `$exp` after it)" \
            [pcall ase::ui::plot_legend_name [list expr $ex plot 1]] [string trim $ex]
    }
}
group SM2 {
    foreach ex {vf(out)/vf(minus) vf(out)*vf(minus) 1+vf(loop) vf(out)-1 vf(a)-2e-3 db(vf(out))-db(vf(minus))
                ph(out)-ph(minus) mag(vf(out))-mag(vf(minus)) re(vf(out),ph(out))-re(vf(minus),ph(minus))
                vt(out)-vt(minus) vdc(a)-vdc(b) vf(a)-vt(b) out phout ph(out) vf(out) db(vf(out)) {v(a) v(b) -} {} ( )(} {
        check "SM2 `$ex` was never marked (a ratio or a product of magnitudes is the magnitude of the ratio or the product; a function returns a figure of its own; one AC signal, or none): the legend's name of a row with this text is the text alone" \
            [pcall ase::ui::plot_legend_name [list expr $ex plot 1]] [string trim $ex]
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
    ## the row that adds AND subtracts, plotted as well: issue 2019 said a
    ## line of its own for it; the proc that made the lines is gone (issue
    ## 2144), so the claim is what the Command window is told at the plot
    rw_row_set $key vmix plot 1
    rw_hush
    rw_plot $key
    check "SM8 a plot with the row that adds and subtracts as well: the Command window is told no line about magnitudes, and the legend shows that row under its name with nothing after it" \
        [list [rw_said {ase: * magnitudes*}] [expr {{vmix} in [concat {*}[rw_legend $key]]}] [lsearch -all -inline -glob [concat {*}[rw_legend $key]] {* |*}]] [list {} 1 {}]
    rw_row_set $key vmix plot 0
    rw_analyses $key $::RW_BOTH
    rw_plot $key
    check "SM6 the transient in view: the row has no curve, and its cell says that first" [rw_cell $key vf(lp)-vf(div)] {no curve}
    if {$GUI} { catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update } else { rw_unstub $key }
    catch {ase::session_close $key}
}
group S2144 {
    set src [file join [file dirname [file dirname [file normalize [file dirname [info script]]]]] src]
    set gone [list ase::ui::ac_mags[join {_ word} {}] ase::ui::mags[join {_ lines} {}]]
    set defined {} ; set named {}
    foreach p $gone {
        if {[llength [info commands ::$p]]} { lappend defined $p }
        set w [namespace tail $p]
        foreach f [glob -nocomplain -directory $src *.tcl *.c *.h *.awk] {
            set fh [open $f r] ; set txt [read $fh] ; close $fh
            if {[string first $w $txt] >= 0} { lappend named "[file tail $f]:$w" }
        }
    }
    check "S2144-1 fixture: the sources are found beside the tests (the Tcl of the session window among them)" \
        [file isfile [file join $src ase_window.tcl]] 1
    check "S2144-1 the proc that answered the mark's word and the proc that made the Command window's lines are not defined, and no file of `src/` names either (code, comment or proof)" \
        [list $defined $named] [list {} {}]
    check "S2144-2 the Value cell's proc and the legend's proc ask for no word after a row: neither body holds a branch for one" \
        [list [regexp {\$m\M|\$mark\M} [info body ::ase::ui::value_cell]] [regexp {\$m\M|\$mark\M} [info body ::ase::ui::plot_legend_name]]] {0 0}
    check "S2144-3 the legend's name is what it was: {} for a row whose name can name a vector, the name where it holds a blank, the expression where there is none" \
        [list [pcall ase::ui::plot_legend_name {name vd expr vf(out)-vf(minus)}] [pcall ase::ui::plot_legend_name {name {v d} expr vf(out)-vf(minus)}] [pcall ase::ui::plot_legend_name {expr vf(out)-vf(minus)}]] \
        [list {} {v d} vf(out)-vf(minus)]
    ## THE ONE PIECE THAT STAYS: a state saved before issue 2043 stores the
    ## name with the mark; restored, a waveform whose row is gone keeps it
    ## (ase::ui::viewer_rehand takes the mark off only where the row is found),
    ## and the legend's cut (wviewer::name_cut) keeps such a last word whole
    set old [dict create graphs [list [dict create traces [list \
        [dict create expr {v(lp) v(sq) -} name "vf(lp)-vf(sq) $MINUS" vec expr1 color 5 byase 1]]]]]
    set st [dict create outputs [list {name lp expr lp plot 1 save 0}]]
    set back [pcall ase::ui::viewer_rehand $st $old]
    set nm [pcall dict get [lindex [pcall dict get [lindex [pcall dict get $back graphs] 0] traces] 0] name]
    check "S2144-4 a state of before issue 2043 whose row is gone: the waveform is restored under the name it stored, mark and all, and the legend's cut of that name keeps the mark whole (the piece of the mark's code that is still reached, and stays)" \
        [list $nm [pcall wviewer::name_cut $nm 20]] [list "vf(lp)-vf(sq) $MINUS" "vf(lp...(sq) $MINUS"]
    ## THE JOIN OF THE ELEVENTH ROUND (J_VIEW): items P (issue 2137), T (issue
    ## 2147) and this one changed the same procs. What the merged copy keeps,
    ## by the second reader's join lines: the Value cell's proc has P's test
    ## of the mark of a plot with no row as the first statement of its `wave`
    ## branch and reads no expression of the row; the plot's proc keeps P's
    ## step for a plot under Replace (issue 2140) and T's rule for a noise run
    ## (issue 2147), and the lines that made the Command window's lines after
    ## the rows are not back; the measurement's apply hands the translated
    ## arguments to the evaluation and the typed ones to the two that show them.
    set vb [info body ::ase::ui::value_cell]
    set w_at [string first "if {\$t eq {wave}} \{" $vb]
    set p_at [string first {if {[ase::ui::nowave_is $key]} { return [ase::ui::lbl_value_nocurve] }} $vb]
    set stm 0
    if {$w_at >= 0 && $p_at > $w_at} {
        foreach l [lrange [split [string range $vb $w_at [expr {$p_at - 1}]] \n] 1 end] {
            set l [string trim $l]
            if {$l ne {} && [string index $l 0] ne {#}} { incr stm }
        }
    }
    check "S2144-J1 (the join with issue 2137) the Value cell's proc: the test of the mark of a plot with no row is the FIRST statement inside its `wave` branch (only comment lines stand before it), and the proc reads no expression of the row (`set ex` is not back)" \
        [list [expr {$w_at >= 0}] [expr {$p_at > $w_at}] $stm [regexp {\mset ex\M} $vb]] {1 1 0 0}
    set ab [info body ::ase::ui::auto_plot]
    check "S2144-J2 (the join with issues 2140 and 2147) the plot's proc: the lines that told the Command window of the rows drawn that add or subtract are not back (`drawn_` is named nowhere in it), while P's step of a plot under Replace and T's rule for a noise run stand in it" \
        [list [regexp {drawn_} $ab] [expr {[string first {## issue 2019: the rows drawn that add or subtract} $ab] >= 0}] \
              [expr {[string first "if {\$ut2140 ne {}} \{" $ab] >= 0}] [expr {[string first {[ase::ui::plot_shown $st $sim_t [ase::last_rawfile $key]]} $ab] >= 0}]] {0 0 1 1}
    set mb [info body ::calc::meas_apply]
    check "S2144-J3 (issue 2145 in the merged Calculator) the measurement's apply hands the translated arguments (`\$call`) to the evaluation, never the typed ones, and the typed ones (`\$vals`) to the line of what was computed and to the text that is kept" \
        [list [regexp {calc::meas_numeric \$name \$call\]} $mb] [regexp {calc::meas_numeric \$name \$vals\]} $mb] \
              [regexp {calc::arg_provenance \$name \$vals \$num} $mb] [regexp {calc::meas_compose \$name \$vals\]} $mb]] {1 0 1 1}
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
