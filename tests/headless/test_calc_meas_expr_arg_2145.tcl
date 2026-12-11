# tests/headless/test_calc_meas_expr_arg_2145.tcl -- issue 2145: a measurement
# typed into the Calculator window reads its arguments as an ASE-L output row
# reads them.
#
# The user's card
# (`measurement-with-an-expression-as-its-argument-is-refused-in-the-calculator-window`,
# answered `fix`): "A measurement typed into the Calculator window reads its
# argument as an output row does."  What they saw: `value(vf(out)-vf(minus),1e6)`
# typed in the buffer and Eval said `Cannot measure: unknown token ...`, while
# the same text as an output row read a figure.
#
# Issue    doc/claude/issues/2145-*.md
# Code     src/calculator.tcl calc::meas_eval, calc::meas_apply (the window's
#          measurement arm); the mapping itself is the row's own,
#          calc::ix_meas_prep, called and not copied
# Fixture  tests/headless/ase_rows_lib.tcl (its header): calc_fixture.raw, whose
#          AC analysis has `lp` at its corner at 1 kHz and `sq` 1 at every
#          frequency, so the difference of the two signals has the magnitude
#          0.7071 there and the difference of the two magnitudes is -0.2929
#
# Bands (both arms unless said)
#   ME1  every measurement of the catalogue that takes an expression: the verb
#        is handed, from the window's arm, what the row's road hands it
#   ME2  the figures: the window's arm and the row give one number for one
#        text, in the engine, on the fixture
#   ME3  an argument of several words that the row's road refuses is refused
#        by the window's arm with the row's sentence, before the result is
#        asked; an argument that is ONE WORD and that the row's road refuses
#        goes to the engine as typed, as before this issue, and is refused in
#        the engine's words; a text refused after its read says the row's
#        sentence
#   ME4  what was typed is what the sentence and the stack keep
#   ME5  what the window's arm handed on before, it hands on as before
#   ME6  (display) the press itself: the buffer, Eval, the status line, the
#        stack, beside the row's Value cell in the session window
#   ME7  ONE-WORD ARGUMENTS THAT A ROW REFUSES READ IN THE WINDOW AS THEY DID
#        BEFORE THIS ISSUE: a net whose name ends in a sign or holds
#        parentheses, a lone number in a spelling the translator refuses. A
#        row still refuses each. Inside `vt( )` such a net reads in both
#        places. A number in front of a signal (`2*vt(out)`) reads the
#        product, where the engine read the number alone before this issue
#
# In ME1 to ME5 the loan of the result's window (calc::meas_in_token) is stood
# in for: a recorder in ME1, the database that is current in ME2 to ME5.  ME6
# presses the button with nothing stood in for.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_calc_meas_expr_arg_2145
#   tests/headless/run_suites.sh test_calc_meas_expr_arg_2145

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch calc_meas_expr_arg_2145]

set SUB  {vf(lp)-vf(sq)}
set HALF 0.7071

## a dict field, with a sentinel rather than a raise
proc fld {d k} {
    if {[string match ERR:* $d]} { return $d }
    if {[catch {dict get $d $k} v]} { return "NOKEY:$k" }
    return $v
}
## the window's measurement arm for a typed text, as calc::eval_click reaches
## it: the call is split, the analysis the text names goes in the press's dict
proc me_arm {text} {
    set m [calc::meas_split $text]
    if {$m eq {}} { return NOTACALL }
    set g [dict create ok 1 token ME analysis [dict get [calc::aq_plan $text] type]]
    return [pcall calc::meas_eval $m $g $text]
}
## the loan stood in for: `rec` notes what the verb is handed and answers a
## number; `cur` runs the verb in the database that is current and notes its
## answer
set ::me_seen {}
set ::me_ans {}
proc me_loan {how} {
    catch {rename ::calc::meas_in_token ::me_keep_mit}
    if {$how eq {rec}} {
        proc ::calc::meas_in_token {tok name vals {an {}}} {
            lappend ::me_seen [list $name $vals]
            return [dict create ok 1 value 1 msg {}]
        }
    } else {
        proc ::calc::meas_in_token {tok name vals {an {}}} {
            lappend ::me_seen [list $name $vals]
            set ::me_ans [calc::meas_in_ctx $name $vals $an]
            return $::me_ans
        }
    }
}
proc me_loan_back {} {
    catch {rename ::calc::meas_in_token {}}
    catch {rename ::me_keep_mit ::calc::meas_in_token}
}
## a call of verb `nm` with `ex` in every argument that is an expression and
## the form's own default (else 1) in every other
proc me_call {nm ex} {
    set keys [calc::ix_rpnkeys $nm]
    set args {}
    foreach k [calc::meas_formals $nm] {
        if {$k in $keys} { lappend args $ex ; continue }
        set v 1
        foreach f [calc::fn_argspec $nm] {
            if {[lindex $f 0] eq $k && [string trim [lindex $f 4]] ne {}} { set v [lindex $f 4] }
        }
        lappend args $v
    }
    return "${nm}([join $args {, }])"
}

group ME1 {
    set verbs {}
    foreach row [pcall calc::catalogue] {
        set nm [lindex $row 0]
        if {[pcall calc::meas_verb $nm] eq {1}} { lappend verbs $nm }
    }
    check "ME1 fixture: the catalogue holds measurements that take an expression, `value` among them" \
        [list [expr {[llength $verbs] > 5}] [expr {{value} in $verbs}]] {1 1}
    me_loan rec
    set notsame {} ; set notreached {} ; set astyped {}
    foreach nm $verbs {
        set text [me_call $nm $::SUB]
        set ::me_seen {}
        me_arm $text
        set c [pcall calc::et_check $text]
        if {[fld $c ok] ne {1} || [llength $::me_seen] != 1} { lappend notreached $nm ; continue }
        set row [pcall calc::meas_numeric $nm [fld $c vals]]
        set win [lindex $::me_seen 0 1]
        if {$win ne $row} { lappend notsame $nm }
        foreach {k v} $win { if {$k in [calc::ix_rpnkeys $nm] && $v eq $::SUB} { lappend astyped $nm ; break } }
    }
    me_loan_back
    check "ME1 a call of every such measurement with `$::SUB` in each expression argument reaches the verb from the window's arm and passes the row's own check" $notreached {}
    check "ME1 ...and the verb is handed what the row's road hands it, argument for argument (it was handed the text as typed, which the engine reads as one unknown name)" \
        [list $notsame $astyped] [list {} {}]
}

set R_M   [list name msub expr "value($::SUB,1000)" plot 0 save 0]
set R_DB  {name mdb expr value(db(vf(lp)),1000) plot 0 save 0}
set R_ADD {name madd expr value(1+vf(lp),1000) plot 0 save 0}
set R_PF  {name mpf expr {value(vf(lp) vf(sq) -,1000)} plot 0 save 0}
set R_LP  {name lp expr lp plot 1 save 0}

group ME2 {
    set key [rw_session me2 [list $R_LP $R_M $R_DB $R_ADD $R_PF] $::RW_AC]
    set res [ase::session_getattr $key results]
    catch {xschem raw clear}
    check "ME2 fixture: the AC analysis of the session's results file is the database that is current" \
        [pcall xschem raw read $::rw_raw ac] 1
    me_loan cur
    set got {}
    foreach R [list $R_M $R_DB $R_ADD $R_PF] {
        set ::me_ans {}
        me_arm [ase::state_get $R expr]
        set w [fld $::me_ans value] ; set r [ase::ui::output_value $R $res]
        lappend got [expr {[string is double -strict $w] && [string is double -strict $r] && abs($w - $r) <= 1e-6 * abs($r) ? {same} : "window $w / row $r"}]
    }
    check "ME2 `value($::SUB,1000)`, `value(db(vf(lp)),1000)`, `value(1+vf(lp),1000)` and the postfix `value(vf(lp) vf(sq) -,1000)`: the window's arm gives the figure the row's Value holds, to the seven figures a Value carries (the first three were refused with `unknown token`)" \
        $got {same same same same}
    set ::me_ans {}
    me_arm "value($::SUB,1000)"
    set w [fld $::me_ans value]
    set ::me_ans {}
    me_arm {value(vf(lp) vf(sq) -,1000)}
    set p [fld $::me_ans value]
    check "ME2 by hand: at 1 kHz `lp` is 0.5-0.5j and `sq` is 1, so the difference of the signals has the magnitude $::HALF, which is what `value($::SUB,1000)` reads; the postfix text is still the difference of the two magnitudes, -0.2929" \
        [list [expr {[string is double -strict $w] ? [format %.4f $w] : $w}] [expr {[string is double -strict $p] ? [format %.4f $p] : $p}]] [list $::HALF -0.2929]
    set got {}
    foreach t [list "ymax($::SUB)" "cross($::SUB, 0.5, 1, rising)" "bandwidth(2*vf(lp), 3, magnitude, low, 0)"] {
        set ::me_ans {}
        me_arm $t
        set r [pcall calc::eval_text $t $::rw_raw {}]
        lappend got [expr {[fld $r ok] eq {1} && [fld $::me_ans value] eq [fld $r value] ? {same} : "window [fld $::me_ans value] [fld $::me_ans msg] / row [fld $r value] [fld $r msg]"}]
    }
    check "ME2 other measurements over an expression (`ymax`, `cross`, `bandwidth`): the window's arm and the row's reader (calc::eval_text on the same file) give one number" \
        $got {same same same}
    me_loan_back
    catch {xschem raw clear}
    catch {ase::session_close $key}
}

group ME3 {
    catch {xschem raw clear}
    pcall xschem raw read $::rw_fixture ac
    me_loan cur
    set got {} ; set asked {}
    foreach t [list {value(vf(lp)-cross(vf(sq), 0.5, 1, rising),1000)} {value(vf(lp) - ,1000)} {value(vf(lp) + vf(sq) *,1000)}] {
        set ::me_seen {}
        set w [me_arm $t]
        set r [pcall calc::eval_text $t $::rw_fixture {}]
        lappend got [expr {[fld $r ok] eq {0} && $w ne {} && $w eq [fld $r msg] ? {same} : "window `$w` / row `[fld $r msg]`"}]
        lappend asked [llength $::me_seen]
    }
    check "ME3 an argument of several words that the row's road refuses before it reads anything (a measurement inside the expression, an operand missing, an operator at the end) is refused by the window's arm with the row's sentence" \
        $got {same same same}
    check "ME3 ...and the result is not asked for any of them" $asked {0 0 0}
    ## ONE WORD that the row's road refuses: handed to the engine as typed, as
    ## before this issue; the engine refuses these three in its own words
    set got {} ; set asked {} ; set rows {}
    foreach {t arg} [list {value(vf(lp)+*vf(sq),1000)} {vf(lp)+*vf(sq)} {value(vf(lp)-,1000)} {vf(lp)-} {value(vf(lp)-cross(vf(sq),0.5,1,rising),1000)} {vf(lp)-cross(vf(sq),0.5,1,rising)}] {
        set ::me_seen {}
        set w [me_arm $t]
        set handed {}
        foreach {k v} [lindex $::me_seen 0 1] { if {$k eq {rpn}} { set handed $v } }
        lappend got [list [expr {$handed eq $arg ? {as typed} : "handed `$handed`"}] [string match {Cannot measure: unknown token '*' (not an operator/function, number or raw variable).} $w]]
        lappend asked [llength $::me_seen]
        lappend rows [fld [pcall calc::eval_text $t $::rw_fixture {}] ok]
    }
    check "ME3 an argument that is ONE WORD and that the row's road refuses (two operators side by side, an operand missing, a measurement inside the expression with no blank in it) goes to the engine as typed, as before this issue, and the engine refuses it in its own words" \
        $got {{{as typed} 1} {{as typed} 1} {{as typed} 1}}
    check "ME3 ...the result is asked once for each, and a row still refuses each" [list $asked $rows] {{1 1 1} {0 0 0}}
    set got {}
    foreach t [list {value(vf(nosuch)-vf(sq),1000)} {value(vf(lp)-vf(sq),1e12)}] {
        set w [me_arm $t]
        set r [pcall calc::eval_text $t $::rw_fixture {}]
        lappend got [expr {[fld $r ok] eq {0} && $w ne {} && $w eq [fld $r msg] ? {same} : "window `$w` / row `[fld $r msg]`"}]
    }
    check "ME3 a text the row's road refuses after its read (a signal the results do not hold, a frequency outside the sweep) is refused by the window's arm with the row's sentence" \
        $got {same same}
    check "ME3 the sentence names the signal as it was typed: `vf(nosuch)`" \
        [string match {*vf(nosuch)*} [me_arm {value(vf(nosuch)-vf(sq),1000)}]] 1
    me_loan_back
    catch {xschem raw clear}
}

group ME4 {
    catch {xschem raw clear}
    pcall xschem raw read $::rw_fixture ac
    me_loan cur
    set was [pcall calc::stk_get]
    pcall calc::stk_set {}
    set t "value($::SUB,1000)"
    set w [me_arm $t]
    check "ME4 the sentence of the measurement names the expression as it was typed, and nothing of the postfix the verb was handed" \
        [list [string match "value($::SUB,*" $w] [string match {*re()*} $w]] {1 0}
    check "ME4 the stack keeps the typed call" [lindex [pcall calc::stk_get] 0] $t
    pcall calc::stk_set $was
    me_loan_back
    catch {xschem raw clear}
}

group ME5 {
    me_loan rec
    set got {}
    foreach t [list {value(vt(lp), 1m)} {value(vt(lp) 2 *, 1m)} {cross(vt("lp"), 0.5, 1, "rising")} {value(lp, 1m)} \
                    {value(v("in+"), 1m)} {value(@m1[id], 1m)} {delay(vt(lp), 0.5, rising, 1, vt(sq), 0.5, rising, 1)}] {
        set m [calc::meas_split $t]
        set ::me_seen {}
        me_arm $t
        set before [pcall calc::meas_numeric [dict get $m verb] [fld [pcall calc::meas_prepare $m] vals]]
        lappend got [expr {[lindex $::me_seen 0 1] eq $before ? {same} : "handed `[lindex $::me_seen 0 1]`, was `$before`"}]
    }
    check "ME5 a call over one signal, over a postfix text, with quoted names, over a bare name, a device's parameter and a call of two expressions: the verb is handed what it was handed before this issue" \
        $got {same same same same same same same}
    me_loan_back
}

group ME7 {
    ## a results file made here: one transient of five points, 0 to 4 ms; the
    ## nets and what each reads at point i: `in+` 1+i, `in-` 10-i, `x.y+` 20+i,
    ## `q[2]-` 30+i, `a(b)` 40+i, `out` 100+i
    set f [file join $scratch sign.raw]
    set fh [open $f wb]
    puts -nonewline $fh "Title: issue 2145\nDate: none\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 7\nNo. Points: 5\nVariables:\n\t0\ttime\ttime\n\t1\tv(in+)\tvoltage\n\t2\tv(in-)\tvoltage\n\t3\tv(x.y+)\tvoltage\n\t4\tv(q\[2\]-)\tvoltage\n\t5\tv(a(b))\tvoltage\n\t6\tv(out)\tvoltage\nBinary:\n"
    for {set i 0} {$i < 5} {incr i} {
        puts -nonewline $fh [binary format q7 [list [expr {$i * 1e-3}] [expr {1.0 + $i}] [expr {10.0 - $i}] [expr {20.0 + $i}] [expr {30.0 + $i}] [expr {40.0 + $i}] [expr {100.0 + $i}]]]
    }
    close $fh
    catch {xschem raw clear}
    check "ME7 fixture: a results file whose nets end in a sign or hold parentheses (`in+`, `in-`, `x.y+`, `q\[2\]-`, `a(b)`) beside `out` is the database that is current" \
        [pcall xschem raw read $f tran] 1
    me_loan cur
    set got {}
    foreach t [list {value(vt(in+), 2m)} {value(vt("in-"), 2m)} {value(vt(in+)-vt(in-), 2m)}] {
        set ::me_ans {}
        me_arm $t
        set r [pcall calc::eval_text $t $f {}]
        lappend got [expr {[fld $r ok] eq {1} && [fld $::me_ans value] == [fld $r value] ? [format %g [fld $r value]] : "window [fld $::me_ans value] [fld $::me_ans msg] / row [fld $r value] [fld $r msg]"}]
    }
    check "ME7 such a net inside `vt( )`, quoted or not, and the difference of the two: the window's arm and the row read 3, 8 and -5 (the difference was refused with `unknown token`)" \
        $got {3 8 -5}
    ## ONE WORD THAT A ROW REFUSES: the window's arm hands it to the engine as
    ## typed and it reads what it read before this issue; the figures are the
    ## file's own (the nets at 2 ms) and the engine's reading of a lone number
    set got {} ; set rows {} ; set astyped {}
    foreach {arg want} [list in+ 3 in- 8 x.y+ 22 {q[2]-} 32 a(b) 42 1M 0.001 0x10 16] {
        set t "value($arg, 2m)"
        set ::me_ans {} ; set ::me_seen {}
        me_arm $t
        set v [fld $::me_ans value]
        lappend got [expr {[string is double -strict $v] && abs($v - $want) <= 1e-12 ? {same} : "$arg: `$v` `[fld $::me_ans msg]` (it read $want)"}]
        set handed {}
        foreach {k hv} [lindex $::me_seen 0 1] { if {$k eq {rpn}} { set handed $hv } }
        if {$handed ne $arg} { lappend astyped "$arg handed `$handed`" }
        lappend rows [fld [pcall calc::eval_text $t $f {}] ok]
    }
    check "ME7 ONE WORD THAT A ROW REFUSES READS IN THE WINDOW WHAT IT READ BEFORE THIS ISSUE: `value(in+, 2m)` 3, `in-` 8, `x.y+` 22, `q\[2\]-` 32, `a(b)` 42 (the nets at 2 ms), and the lone numbers `1M` 0.001 and `0x10` 16 as the engine reads them" \
        $got {same same same same same same same}
    check "ME7 ...each is handed to the engine as typed, and an output row still refuses each of the seven" \
        [list $astyped $rows] [list {} {0 0 0 0 0 0 0}]
    ## issue 2163 turned two texts of this list: `1_0` and `1k5` were read by
    ## the engine as their leading number (1 and 1000), which that issue cures
    ## in the engine. The window still hands each on as typed; the engine now
    ## refuses it in its sentence (test_calc_number_token_2163, band NT6)
    set got {} ; set astyped {} ; set rows {}
    foreach arg {1_0 1k5} {
        set t "value($arg, 2m)"
        set ::me_ans {} ; set ::me_seen {}
        set w [me_arm $t]
        lappend got [list [string is double -strict [fld $::me_ans value]] [string match "Cannot measure: '$arg' is not a number and not a vector; write 1.5k or 2ms." $w]]
        set handed {}
        foreach {k hv} [lindex $::me_seen 0 1] { if {$k eq {rpn}} { set handed $hv } }
        if {$handed ne $arg} { lappend astyped "$arg handed `$handed`" }
        lappend rows [fld [pcall calc::eval_text $t $f {}] ok]
    }
    check "ME7 the lone words `1_0` and `1k5`, which the engine cut to 1 and 1000: handed to the engine as typed, as before, and refused there in the sentence of issue 2163; an output row still refuses each" \
        [list $got $astyped $rows] [list {{0 1} {0 1}} {} {0 0}]
    ## A NUMBER IN FRONT OF A SIGNAL is an expression the row's road takes: it
    ## is translated, and reads the product (the engine, handed `2*vt(out)` as
    ## one word, read the number 2 and dropped the rest, with no word)
    set got {}
    foreach t [list {value(2*vt(out), 2m)} {value(1+vt(out), 2m)}] {
        set ::me_ans {}
        me_arm $t
        set r [pcall calc::eval_text $t $f {}]
        lappend got [list [format %g [fld $::me_ans value]] [format %g [fld $r value]]]
    }
    set ::me_ans {}
    set w [me_arm {value(2*vt(nosuch), 2m)}]
    check "ME7 `value(2*vt(out), 2m)` reads 204 and `value(1+vt(out), 2m)` 103, in the window's arm and as a row (the window read 2 and 1, the number in front alone); `value(2*vt(nosuch), 2m)` is refused naming the signal (it read 2)" \
        [list $got [string match {*unknown token 'vt(nosuch)'*} $w]] [list {{204 204} {103 103}} 1]
    me_loan_back
    catch {xschem raw clear}
}

if {$GUI} {
    group ME6 {
        set key [rw_session me6 [list $R_LP $R_M] $::RW_AC]
        set top [rw_window $key]
        rw_plot $key
        check "ME6 fixture: the session's viewer is up on its AC analysis and the Calculator finds that result" \
            [list [rw_cur $key] [pcall calc::open] [fld [pcall calc::require_result] ok] [fld [pcall calc::require_result] token]] \
            [list ac .calc 1 $key]
        update
        pcall calc::stk_set {}
        proc me_press {txt} {
            .calc.buf delete 1.0 end
            .calc.buf insert end $txt
            event generate .calc.mode.eval <Enter> -x 5 -y 5
            event generate .calc.mode.eval <ButtonPress-1> -x 5 -y 5
            event generate .calc.mode.eval <ButtonRelease-1> -x 5 -y 5
            event generate .calc.mode.eval <Leave>
            update
            return [lindex [pcall calc::status_history] 0]
        }
        set t "value($::SUB,1000)"
        set said [me_press $t]
        set buf [string trim [.calc.buf get 1.0 end-1c]]
        set row [ase::ui::output_value $R_M [ase::session_getattr $key results]]
        check "ME6 `$t` typed in the buffer and Eval pressed: the buffer holds the figure of the row's Value, $::HALF (the press was refused with `Cannot measure: unknown token 'v(lp)-v(sq)' ...`)" \
            [list [expr {[string is double -strict $buf] && [string is double -strict $row] && abs($buf - $row) <= 1e-6 * abs($row) ? {same} : "buffer `$buf` / row `$row`"}] \
                  [expr {[string is double -strict $buf] ? [format %.4f $buf] : $buf}]] [list same $::HALF]
        check "ME6 ...the row's Value cell in the session window reads that figure, and the status line names the call as typed with its number" \
            [list [rw_cell $key msub] [string match "value($::SUB,*=*" $said] [string match {*re()*} $said]] \
            [list [ase::format_value $row] 1 0]
        check "ME6 ...and the typed call is on the stack" [lindex [pcall calc::stk_get] 0] $t
        set t2 {value(vf(nosuch)-vf(sq),1000)}
        set said [me_press $t2]
        check "ME6 a signal the results do not hold: the press is refused with the row's sentence, and the buffer keeps the text" \
            [list [expr {$said eq [fld [pcall calc::eval_text $t2 $::rw_raw {}] msg] ? {same} : "window `$said`"}] [string trim [.calc.buf get 1.0 end-1c]]] \
            [list same $t2]
        set said [me_press {value(1M, 1000)}]
        check "ME6 a lone number that a row refuses, `value(1M, 1000)`: the press answers what it answered before this issue, the engine's reading of `1M`, 0.001" \
            [string trim [.calc.buf get 1.0 end-1c]] 0.001
        set t3 {value(lp-, 1000)}
        set said [me_press $t3]
        check "ME6 one word that names no net, `$t3`: the press is refused in the engine's words, as before this issue, and the buffer keeps the text" \
            [list [string match {Cannot measure: unknown token 'lp-' (not an operator/function, number or raw variable).} $said] [string trim [.calc.buf get 1.0 end-1c]]] [list 1 $t3]
        set said [me_press {value(lp, 1000)}]
        check "ME6 a bare name with no sign in it, `value(lp, 1000)`: the press is refused by the rule that a signal names its analysis, as before this issue" \
            [string match {*lp names no analysis*} $said] 1
        pcall calc::stk_set {}
        catch {calc::close}
        catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update
        catch {ase::session_close $key}
    }
} else {
    puts "skip: ME6 the Eval press in the Calculator window needs a display (the arm without one drives the window's measurement arm in ME1 to ME5)"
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
