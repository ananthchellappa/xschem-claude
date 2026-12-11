# tests/headless/test_calc_number_token_2163.tcl -- issue 2163: inside a
# postfix text a token that begins with a number and is not a number is
# refused with one sentence, in the Calculator window and in an output row.
#
# The user's card
# (`a-token-that-begins-with-a-number-is-read-as-that-number-and-the-rest-is-dropped`,
# answered `refuse`).  What they saw: `value(2*vt(out) 1 +, 2m)` read 3 (right:
# 225), `value(vt(out) 2*vt(a) +, 2m)` 114, `value(2*nosuch 1 +, 2m)` 3 and
# `value(vt(out) 1k5 *, 2m)` the signal times 1000, with no word.
#
# Issue    doc/claude/issues/2163-*.md (the table "where a number ends")
# Code     src/save.c rpn_number(), the number arm of plot_raw_custom_data();
#          src/wave_viewer.tcl wviewer::rpn_number, wviewer::rpn_number_msg,
#          wviewer::validate_rpn, wviewer::expr_lost_why, wviewer::expr_lost_msg;
#          src/calculator.tcl calc::aq_name_back
# Fixture  a results file made here: one transient of five points, 0 to 4 ms.
#          At point i: `out` 110+i, `a` 140+i, `1_0` 50+i, `3net` 60+i, `2a`
#          80+i, `1` 90+i, `nand` 30+i (nets, stored as v(...)), and two
#          vectors stored bare: `2_x` 70+i, `4k7` 20+i.  At 2 ms `out` is 112.
#
# Bands (both arms unless said)
#   NT1  the card's four texts: refused in the window's arm and as a row, in
#        one sentence that names the token as it was typed
#   NT2  a number that is whole reads the figure it read before
#   NT3  a name that begins with a digit reads as before inside `vt( )`; typed
#        bare in a postfix text it reads the vector where it read its leading
#        number; a bare name of digits and letters only is a number, as before
#   NT4  the engine and the viewer's check agree, token by token
#   NT5  `inf` and `nan` are numbers when whole, as before; with more after
#        them the token is a name
#   NT6  one word as a measurement's whole argument, in the window (issue
#        2145's built choice): what is whole reads as before; what was cut to
#        its leading number is refused in the same sentence
#   NT7  the other doors: `xschem raw add`, the Calculator's Eval text, a plain
#        row, the viewer's check and the sentence of a trace left empty after
#        a load
#   NT8  (display) the press in the Calculator window, the rows' cells in the
#        session window and the plot of a row
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_calc_number_token_2163
#   tests/headless/run_suites.sh test_calc_number_token_2163

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch calc_number_token_2163]
set ::NT_HERE [file dirname [file normalize [info script]]]

## the sentence, as the product says it; written out here so that a row holds
## the words
proc nt_msg {tok} {
    return "'$tok' is not a number and not a vector; write 1.5k or 2ms"
}
proc fld {d k} {
    if {[string match ERR:* $d]} { return $d }
    if {[catch {dict get $d $k} v]} { return "NOKEY:$k" }
    return $v
}
## the window's measurement arm for a typed text, as calc::eval_click reaches it
proc me_arm {text} {
    set m [calc::meas_split $text]
    if {$m eq {}} { return NOTACALL }
    set g [dict create ok 1 token NT analysis [dict get [calc::aq_plan $text] type]]
    return [pcall calc::meas_eval $m $g $text]
}
## the loan of the result's window stood in for: the verb runs in the database
## that is current
set ::me_ans {}
proc me_loan {} {
    catch {rename ::calc::meas_in_token ::nt_keep_mit}
    proc ::calc::meas_in_token {tok name vals {an {}}} {
        set ::me_ans [calc::meas_in_ctx $name $vals $an]
        return $::me_ans
    }
}
proc me_loan_back {} {
    catch {rename ::calc::meas_in_token {}}
    catch {rename ::nt_keep_mit ::calc::meas_in_token}
}
## the window's arm: the figure, or `NO: <sentence>`
proc win {text} {
    set ::me_ans {}
    set w [me_arm $text]
    set v [fld $::me_ans value]
    if {[string is double -strict $v]} { return [format %.9g $v] }
    return "NO: $w"
}
## the row's road: the figure, or `NO: <sentence>`
proc row {text} {
    set r [pcall calc::eval_text $text $::f {}]
    if {[fld $r ok] eq {1}} { return [format %.9g [fld $r value]] }
    return "NO: [fld $r msg]"
}
## the engine alone: a column made empty, a mark put at point 2 (2 ms), the
## text evaluated into it.  The mark still there: the engine refused the text.
set ::nn 0
proc eng {expr} {
    incr ::nn
    set nm "nt$::nn"
    catch {xschem raw add $nm}
    catch {xschem raw set $nm 2 -777}
    catch {xschem raw add $nm $expr}
    set v {}
    catch {set v [xschem raw value $nm 2]}
    if {$v == -777} { return REFUSED }
    return $v
}
proc near {v want} {
    if {![string is double -strict $v]} { return 0 }
    return [expr {abs($v - $want) <= 1e-6 * abs($want)}]
}

set f [file join $scratch num.raw]
set fh [open $f wb]
puts -nonewline $fh "Title: issue 2163\nDate: none\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 10\nNo. Points: 5\nVariables:\n\t0\ttime\ttime\n\t1\tv(out)\tvoltage\n\t2\tv(a)\tvoltage\n\t3\tv(1_0)\tvoltage\n\t4\tv(3net)\tvoltage\n\t5\t2_x\tvoltage\n\t6\tv(2a)\tvoltage\n\t7\tv(1)\tvoltage\n\t8\t4k7\tvoltage\n\t9\tv(nand)\tvoltage\nBinary:\n"
for {set i 0} {$i < 5} {incr i} {
    puts -nonewline $fh [binary format q10 [list [expr {$i * 1e-3}] [expr {110.0 + $i}] [expr {140.0 + $i}] [expr {50.0 + $i}] [expr {60.0 + $i}] [expr {70.0 + $i}] [expr {80.0 + $i}] [expr {90.0 + $i}] [expr {20.0 + $i}] [expr {30.0 + $i}]]]
}
close $fh

## a number that is whole, and the figure the engine reads for it
set ::WHOLE {2 2 -2 -2 +2 2 .5 0.5 2. 2 1e3 1000 1E3 1000 1e-3 0.001 2m 0.002 1k 1000 1K 1000
    1meg 1e6 1MEG 1e6 1M 0.001 1mil 2.54e-5 2ms 0.002 10pF 1e-11 1kohm 1000 1megohm 1e6 5v 5 2s 2
    3hz 3 2db 2 1e3k 1e6 1x 1e6 1t 1e12 1g 1e9 2u 2e-6 2n 2e-9 2p 2e-12 2f 2e-15 2a 2e-18 2nd 2e-9
    3net 3e-9 1st 1 0x10 16 0X1F 31 0x10k 16000 0x1p3 8 1e3ms 1 1. 1 1.k 1000 1e3e 1000}
## a token that begins with a number and is not one (none names a vector of
## the fixture)
set ::CUT {1k5 9_9 2*vt(out) 2*v(out) 2*out 2*nosuch -2*v(out) 1,5 1..2 3/4 2+3 2-1 2m2 1e3k5
    1e 1e+ 2e 5e- 1.5eV 0x 0xg 0x1p 2(3) 1:2 2x3 12abc3 +3_ .5.5 1e3e3 2[0] 2! 2ms_ 1k_ohm}

group NT1 {
    catch {xschem raw clear}
    check "NT1 fixture: a results file with `out` (112 at 2 ms), `a`, nets and vectors whose names begin with a digit, and a net `nand` is the database that is current" \
        [pcall xschem raw read $f tran] 1
    check "NT1 fixture: the sentence of the product is the one this suite holds" [pcall wviewer::rpn_number_msg 1k5] [nt_msg 1k5]
    me_loan
    set got {}
    foreach {t tok} [list {value(2*vt(out) 1 +, 2m)} {2*vt(out)} {value(vt(out) 2*vt(a) +, 2m)} {2*vt(a)} \
                          {value(2*nosuch 1 +, 2m)} {2*nosuch} {value(vt(out) 1k5 *, 2m)} {1k5}] {
        set want "NO: Cannot measure: [nt_msg $tok]."
        set w [win $t]
        set r [row $t]
        lappend got [list [expr {$w eq $want ? {said} : "window `$w`"}] [expr {$r eq $want ? {said} : "row `$r`"}]]
    }
    check "NT1 THE CARD'S FOUR TEXTS, `value(2*vt(out) 1 +, 2m)`, `value(vt(out) 2*vt(a) +, 2m)`, `value(2*nosuch 1 +, 2m)` and `value(vt(out) 1k5 *, 2m)`: each is refused in the window's arm and as an output row, with the one sentence, which names the token as it was typed (they read 3, 114, 3 and 112000, nothing said)" \
        $got {{said said} {said said} {said said} {said said}}
    me_loan_back
}

group NT2 {
    set bad {}
    foreach {tok want} $::WHOLE {
        set v [eng $tok]
        if {![near $v $want]} { lappend bad "$tok: `$v` (it read $want)" }
        set v [eng "v(out) $tok +"]
        if {![near $v [expr {112 + $want}]]} { lappend bad "v(out) $tok +: `$v`" }
    }
    check "NT2 A NUMBER THAT IS WHOLE reads in the engine the figure it read before, alone and after a signal: digits, a sign, an exponent, a scale (`2m`, `1k`, `1meg`, `1M` as milli), a scale and a unit (`2ms`, `10pF`, `1kohm`), a unit alone (`5v`, `3hz`), a scale after an exponent (`1e3k`), hex (`0x10`), and digits with letters only after them (`3net` is 3 nano, `1st` is 1)" $bad {}
    me_loan
    set bad {}
    foreach {tok want} {2 224 2m 0.224 1k 112000 2ms 0.224 1e3k 112000000 0x10 1792 1M 0.112 1meg 112000000 10pF 1.12e-9 3net 3.36e-7} {
        set t "value(vt(out) $tok *, 2m)"
        set w [win $t] ; set r [row $t]
        if {![near $w $want] || ![near $r $want]} { lappend bad "$t: window `$w` row `$r` (it read $want)" }
    }
    check "NT2 ...and inside a measurement's postfix text, in the window's arm and as a row: `value(vt(out) 2ms *, 2m)` is 0.224, `1e3k` 112000000, `0x10` 1792, `1M` 0.112, as before" $bad {}
    me_loan_back
}

group NT3 {
    me_loan
    set got {}
    foreach {t want} {{value(vt(1_0), 2m)} 52 {value(vt(2a), 2m)} 82 {value(vt(1), 2m)} 92 {value(vt(out) vt(1_0) +, 2m)} 164} {
        set w [win $t] ; set r [row $t]
        lappend got [expr {[near $w $want] && [near $r $want] ? {same} : "$t: window `$w` row `$r`"}]
    }
    check "NT3 A NET WHOSE NAME BEGINS WITH A DIGIT reads as before inside `vt( )`, in the window's arm and as a row: `1_0` 52, `2a` 82, `1` 92, and in a sum" $got {same same same same}
    check "NT3 a bare name of digits and letters only is a number, as before, also where a net bears it: `3net` is 3 nano, `2a` 2 atto, `1` is 1 (the nets read 62, 82 and 92 as `v(3net)`, `v(2a)`, `v(1)`)" \
        [list [near [eng 3net] 3e-9] [near [eng 2a] 2e-18] [eng 1] [eng v(3net)] [eng v(2a)] [eng v(1)]] {1 1 1 62 82 92}
    check "NT3 A NAME THAT BEGINS WITH A DIGIT AND HOLDS MORE THAN LETTERS AFTER IT, typed bare in a postfix text, reads the vector of that name: `v(out) 2_x +` is 184, `v(out) 1_0 +` 164, `v(out) 4k7 +` 134 (they read 114, 113 and 4112: the leading number)" \
        [list [eng {v(out) 2_x +}] [eng {v(out) 1_0 +}] [eng {v(out) 4k7 +}]] {184 164 134}
    check "NT3 ...and so in the window's arm and as a row: `value(vt(out) 2_x *, 2m)` is 8064 in both (it read 224)" \
        [list [win {value(vt(out) 2_x *, 2m)}] [row {value(vt(out) 2_x *, 2m)}]] {8064 8064}
    set names [split [string trim [xschem raw list]] "\n"]
    check "NT3 such a name alone passes the viewer's check, as before (a plain trace of it is drawn from the vector)" \
        [list [pcall wviewer::validate_rpn 2_x $names] [pcall wviewer::validate_rpn 1_0 $names] [pcall wviewer::validate_rpn 4k7 $names]] {{} {} {}}
    me_loan_back
}

group NT4 {
    set names [split [string trim [xschem raw list]] "\n"]
    set ebad {} ; set mbad {} ; set vbad {}
    foreach {tok want} $::WHOLE {
        if {[eng $tok] eq {REFUSED}} { lappend ebad $tok }
        if {[pcall wviewer::rpn_number $tok] ne {1}} { lappend mbad $tok }
        if {[pcall wviewer::validate_rpn "v(out) $tok +" $names] ne {}} { lappend vbad $tok }
    }
    check "NT4 every whole number of NT2: the engine takes it, the viewer's own test calls it a number, and the viewer's check passes a text that holds it" [list $ebad $mbad $vbad] {{} {} {}}
    set ebad {} ; set mbad {} ; set vbad {} ; set e2bad {}
    foreach tok $::CUT {
        if {[eng $tok] ne {REFUSED}} { lappend ebad "$tok read [eng $tok]" }
        if {[eng "v(out) $tok +"] ne {REFUSED}} { lappend e2bad $tok }
        if {[pcall wviewer::rpn_number $tok] ne {0}} { lappend mbad $tok }
        if {[pcall wviewer::validate_rpn "v(out) $tok +" $names] ne [nt_msg $tok]} { lappend vbad $tok }
    }
    check "NT4 A TOKEN THAT BEGINS WITH A NUMBER AND IS NOT ONE (`1k5`, `9_9`, `2*v(out)`, `1,5`, `3/4`, `2m2`, `2x3`, `1e3k5`, `1e`, `1.5eV`, `0x`, `2\[0\]` and the rest of the list): the engine refuses the text, alone and after a signal (it read the leading number; 0 for `1e`, `1.5eV` and `0x`)" \
        [list $ebad $e2bad] {{} {}}
    check "NT4 ...the viewer's own test calls none of them a number, and the viewer's check refuses a text that holds one with the sentence, naming the token (it passed each as a number)" [list $mbad $vbad] {{} {}}
}

group NT5 {
    check "NT5 `inf`, `-inf`, `infinity` and `nan` are numbers to the engine when they are the whole token, as before" \
        [list [eng inf] [eng -inf] [eng infinity] [string match *nan [eng nan]]] {inf -inf inf 1}
    check "NT5 with more after them the token is a name: `info`, `nano` and `infx` name nothing and are refused (they read inf, nan and inf); `nand`, a net of the file, reads the net, alone 32 and `v(out) nand +` 144 (it read nan)" \
        [list [eng info] [eng nano] [eng infx] [eng nand] [eng {v(out) nand +}]] {REFUSED REFUSED REFUSED 32 144}
    set names [split [string trim [xschem raw list]] "\n"]
    check "NT5 the viewer's check said so before and says so now: `nand 2 *` passes, `info 2 *` is an unknown token" \
        [list [pcall wviewer::validate_rpn {nand 2 *} $names] [pcall wviewer::validate_rpn {info 2 *} $names]] \
        [list {} {unknown token 'info' (not an operator/function, number or raw variable)}]
}

group NT6 {
    me_loan
    set got {}
    foreach {t want} {{value(1M, 2m)} 0.001 {value(0x10, 2m)} 16 {value(2ms, 2m)} 0.002 {value(2*vt(out), 2m)} 224} {
        set w [win $t]
        lappend got [expr {[near $w $want] ? {same} : "$t: `$w`"}]
    }
    check "NT6 ONE WORD AS THE WHOLE ARGUMENT, IN THE WINDOW: what is whole reads as before, `value(1M, 2m)` 0.001, `value(0x10, 2m)` 16, `value(2ms, 2m)` 0.002, and `value(2*vt(out), 2m)` reads the product, 224" $got {same same same same}
    set got {} ; set rows {}
    foreach tok {1k5 9_9} {
        set t "value($tok, 2m)"
        lappend got [expr {[win $t] eq "NO: Cannot measure: [nt_msg $tok]." ? {said} : "$t: `[win $t]`"}]
        set r [pcall calc::eval_text $t $f {}]
        lappend rows [list [fld $r ok] [string match {*is not a number and not a vector*} [fld $r msg]]]
    }
    check "NT6 one word that the engine cut to its leading number, `value(1k5, 2m)` and `value(9_9, 2m)`: the window hands it to the engine as typed, as before, and the engine refuses it in the sentence (they read 1000 and 9)" $got {said said}
    check "NT6 ...an output row refuses each with the sentence of its own reading, as before" $rows {{0 0} {0 0}}
    me_loan_back
}

group NT7 {
    set names [split [string trim [xschem raw list]] "\n"]
    catch {xschem raw add nt7new {v(out) 1k5 *}}
    catch {xschem raw add nt7unk {v(out) nosuch *}}
    set a {} ; set b {}
    for {set i 0} {$i < 5} {incr i} { lappend a [pcall xschem raw value nt7new $i] ; lappend b [pcall xschem raw value nt7unk $i] }
    check "NT7 `xschem raw add` of `v(out) 1k5 *` into a new vector: the vector is 0 at every point, as for a text with an unknown name (it was the signal times 1000)" [list $a $b] {{0 0 0 0 0} {0 0 0 0 0}}
    set d [pcall calc::eval_rpn {v(out) 1k5 *} 0 0]
    check "NT7 the Calculator's Eval of `v(out) 1k5 *`: refused, `Cannot evaluate:` and the sentence (it answered 114000)" \
        [list [fld $d ok] [fld $d msg]] [list 0 "Cannot evaluate: [nt_msg 1k5]."]
    set d [pcall calc::eval_rpn {v(out) 2 *} 0 0]
    check "NT7 ...and `v(out) 2 *` answers 228 at the last point, as before" [list [fld $d ok] [fld $d value]] {1 228}
    set r [pcall calc::eval_text {vt(out) 1k5 *} $f {}]
    set r2 [pcall calc::eval_text {2*vt(out) 1 +} $f {}]
    check "NT7 a plain row `vt(out) 1k5 *`, and `2*vt(out) 1 +`: refused with the sentence, the token named as typed (they answered 114000 and 3)" \
        [list [fld $r ok] [fld $r msg] [fld $r2 ok] [fld $r2 msg]] [list 0 "Cannot evaluate: [nt_msg 1k5]." 0 "Cannot evaluate: [nt_msg 2*vt(out)]."]
    check "NT7 the viewer's check, which Graph > Add Trace asks first: one such token alone and inside a text are refused with the sentence; a text with an unknown name says `unknown token`, as before" \
        [list [pcall wviewer::validate_rpn 1k5 $names] [pcall wviewer::validate_rpn {v(out) 2*v(a) +} $names] [pcall wviewer::validate_rpn {v(out) nosuch *} $names]] \
        [list [nt_msg 1k5] [nt_msg 2*v(a)] {unknown token 'nosuch' (not an operator/function, number or raw variable)}]
    check "NT7 A SAVED TRACE THAT HOLDS SUCH A TEXT, after a load: the cause is `number` with the tokens, said before any other cause, and the text itself is not touched" \
        [list [pcall wviewer::expr_lost_why {v(out) 1k5 *} $names tran {}] [pcall wviewer::expr_lost_why {v(nosuch) 2*v(a) + 1k5 *} $names tran {}] \
              [pcall wviewer::expr_lost_why {v(out) nosuch *} $names tran {}]] \
        [list {number 1k5} {number {2*v(a) 1k5}} {unknown nosuch}]
    set s [pcall wviewer::expr_lost_msg number gain {1k5} tran [file join $scratch x.raw]]
    set s2 [pcall wviewer::expr_lost_msg number gain {2*v(a) 1k5} tran [file join $scratch x.raw]]
    check "NT7 ...and its sentence names the trace, the token and what to type" \
        [list $s $s2] \
        [list "wviewer: trace 'gain' is empty: '1k5' is not a number and not a vector; plot the trace again with each number written as 1.5k or 2ms, and a blank after it" \
              "wviewer: trace 'gain' is empty: '2*v(a)' and '1k5' are not numbers and not vectors; plot the trace again with each number written as 1.5k or 2ms, and a blank after it"]
    ## a viewer's model under a token no window has (as test_wave_expr_reattach_1734
    ## holds one): two expression traces, as a window saved before this issue
    ## holds them, and the pass a load runs over them
    proc nt_tr {vec ex} { return [dict create expr $ex name $vec vec $vec color 4] }
    dict set ::wviewer::layouts __nt [dict create sharedx 0 graphs [list [dict create traces [list [nt_tr gain {v(out) 1k5 *}] [nt_tr twice {v(out) 2 *}]]]]]
    set a [pcall wviewer::expr_remake __nt {} 1]
    set texts [lmap t [wviewer::dget [lindex [wviewer::dget [wviewer::layout_for __nt] graphs {}] 0] traces {}] {wviewer::dget $t expr ?}]
    check "NT7 A SAVED TRACE THAT HOLDS SUCH A TEXT, the pass a load runs (wviewer::expr_remake) over a strip with `v(out) 1k5 *` and `v(out) 2 *`: one sentence names the trace and the token, the other trace is computed (224 at 2 ms), no vector is made for the refused one, and both texts stand in the strip as they were (the first was computed too, the signal times 1000, nothing said)" \
        [list [fld $a made] [fld $a said] [pcall xschem raw index gain] [pcall xschem raw value twice 2] $texts] \
        [list 1 [list "wviewer: trace 'gain' is empty: '1k5' is not a number and not a vector; plot the trace again with each number written as 1.5k or 2ms, and a blank after it"] -1 224 {{v(out) 1k5 *} {v(out) 2 *}}]
    check "NT7 a row's plot refused with the sentence is not told to save a net and run again: the sentence is no `unknown token` to ase::ui::plot_unknown_token" \
        [list [pcall ase::ui::plot_unknown_token [nt_msg 1k5]] [pcall ase::ui::plot_unknown_token {unknown token 'gain' (not an operator/function, number or raw variable)}]] {{} gain}
    catch {xschem raw clear}
}

## ---- repair pass 2 (rulings R1, R2, R4 of the second reading) --------------
## the short sentence the driver ruled, written out so that a row holds it
proc nt_short {tok} { return "'$tok' is not a number and not a vector; write 1.5k or 2ms" }
## a number with a unit of the closed list, and the figure it read before the
## round (the signs are written as escapes, so the file is read the same in
## any encoding; row NT14 holds that no character above 7F stands in it)
set ::UNIT [list 1V/s 1 1e6V/s 1e6 "50\u2126" 50 "50\u03a9" 50 "90\u00b0" 90 "25\u00b0C" 25 100% 100 10% 10 \
    5nV/rtHz 5e-9 2V/V 2 1m/s 0.001 "1k\u2126" 1000 "2.5e3\u00b0" 2500 1V/ 1 0x10% 16]
## what stays a name (none is a vector of the fixture): refused
set ::NOUNIT [list 1k5 9_9 2*vt(out) 3/4 1/x 10um2 1e+ 1.2.3 1,5 "10\u00b5" "10\u03bc" 5/ 1/V "5\u00b0\u00b5" 1V/2 "2\u00b12" 1%1 "1\u00b0_"]

group NT9 {
    catch {xschem raw clear}
    pcall xschem raw read $f tran
    set names [split [string trim [xschem raw list]] "\n"]
    set CRLF "\r\n"
    set d  [pcall calc::eval_rpn "v(out) 2${CRLF}*" 0 0]
    set r  [pcall calc::eval_text "vt(out) 2${CRLF}*" $f {}]
    set d2 [pcall calc::eval_rpn "v(out) 1.5k${CRLF}*" 0 0]
    me_loan
    set t "value(vt(out) 2${CRLF}*, 2m)"
    set w [win $t] ; set rr [row $t]
    me_loan_back
    check "NT9 A LINE THAT ENDS IN A NUMBER AND A CARRIAGE RETURN (two lines with the line ends of a Windows editor), `v(out) 2<CR><LF>*`: the Calculator's road answers 228 at the last point with no message, a row the same, a measurement 224 at 2 ms in the window's arm and as a row, and `v(out) 1.5k<CR><LF>*` 171000 (after the first cut of issue 2163 each read 0 with no word; before the round they read right)" \
        [list [fld $d ok] [near [fld $d value] 228] [fld $d msg] [fld $r ok] [near [fld $r value] 228] [near $w 224] [near $rr 224] [near [fld $d2 value] 171000]] {1 1 {} 1 1 1 1 1}
    check "NT9 ...`xschem raw add` of the same text into a new vector: 224 at 2 ms (the vector stayed 0)" [near [eng "v(out) 2${CRLF}*"] 224] 1
    check "NT9 THE OLDER HALF, a line that ends in a name, `v(out)<CR><LF>2 *`: 224 in the engine and 228 at the last point on the Calculator's road (0 with no word, before the round too)" \
        [list [near [eng "v(out)${CRLF}2 *"] 224] [near [fld [pcall calc::eval_rpn "v(out)${CRLF}2 *" 0 0] value] 228]] {1 1}
    ## every kind of blank the engine splits at: the six of C's isspace()
    set bad {}
    foreach {nm b} [list space { } tab "\t" LF "\n" CR "\r" FF "\f" VT "\v" CRLF "\r\n" mixed " \r\t\f\n\v "] {
        set e "v(out)${b}2${b}*"
        set v [eng $e]
        if {![near $v 224]} { lappend bad "$nm: engine `$v`" }
        if {[pcall wviewer::validate_rpn $e $names] ne {}} { lappend bad "$nm: the check `[pcall wviewer::validate_rpn $e $names]`" }
        if {[llength [pcall calc::rpn_tokens $e]] != 3} { lappend bad "$nm: calc::rpn_tokens [llength [pcall calc::rpn_tokens $e]]" }
    }
    check "NT9 THE ENGINE SPLITS A TEXT WHERE THE CHECK SPLITS IT: with a space, a tab, a line feed, a carriage return, a form feed or a vertical tab between the tokens of `v(out) 2 *` the engine reads 224, the check passes the text and the Calculator's own splitter counts three tokens" $bad {}
    ## a blank that is no ASCII blank is no separator to either half: the
    ## engine refuses the text AND the check says so (it passed it, and the
    ## engine answered 0 with no word)
    set bad {}
    foreach {nm b} [list NBSP "\u00a0" EM "\u2003" IDEO "\u3000" NEL "\u0085" ZWSP "\u200b"] {
        set e "v(out)${b}2${b}*"
        set v [eng $e]
        if {$v ne {REFUSED}} { lappend bad "$nm: engine `$v`" }
        if {[pcall wviewer::validate_rpn $e $names] eq {}} { lappend bad "$nm: the check passes it" }
        if {[llength [pcall calc::rpn_tokens $e]] != 1} { lappend bad "$nm: calc::rpn_tokens [llength [pcall calc::rpn_tokens $e]]" }
    }
    check "NT9 ...and a blank of another kind (a no-break space, an em space, an ideographic space, a next-line mark, a zero-width space) separates nothing for either half: the engine refuses the text and the check refuses it with a sentence (the check split there and passed the text; the engine answered 0 with no word)" $bad {}
    ## the two halves, every list of this suite, every ASCII blank between the tokens
    set bad {}
    foreach b [list " " "\t" "\n" "\r" "\f" "\v" "\r\n"] {
        foreach {tok want} [concat $::WHOLE $::UNIT] {
            set e "v(out)${b}${tok}${b}+"
            if {![near [eng $e] [expr {112 + $want}]]} { lappend bad "[string map [list "\t" <TAB> "\n" <LF> "\r" <CR> "\f" <FF> "\v" <VT>] $e]: engine `[eng $e]`" }
            if {[pcall wviewer::validate_rpn $e $names] ne {}} { lappend bad "[string map [list "\t" <TAB> "\n" <LF> "\r" <CR> "\f" <FF> "\v" <VT>] $e]: check" }
        }
        foreach tok [concat $::CUT $::NOUNIT] {
            set e "v(out)${b}${tok}${b}+"
            if {[eng $e] ne {REFUSED}} { lappend bad "[string map [list "\t" <TAB> "\n" <LF> "\r" <CR> "\f" <FF> "\v" <VT>] $e]: engine reads `[eng $e]`" }
            if {[pcall wviewer::validate_rpn $e $names] eq {}} { lappend bad "[string map [list "\t" <TAB> "\n" <LF> "\r" <CR> "\f" <FF> "\v" <VT>] $e]: the check passes it" }
        }
    }
    check "NT9 THE TWO HALVES AGREE WITH EVERY KIND OF BLANK BETWEEN THE TOKENS: every whole number and every number with a unit of this suite reads its figure after a signal and passes the check, every token that is none is refused by both, with each of the six blanks and with a carriage return and a line feed" [lrange $bad 0 5] {}
}

group NT10 {
    set names [split [string trim [xschem raw list]] "\n"]
    set ebad {} ; set mbad {} ; set vbad {}
    foreach {tok want} $::UNIT {
        if {![near [eng $tok] $want]} { lappend ebad "$tok: `[eng $tok]` (it read $want)" }
        if {![near [eng "v(out) $tok +"] [expr {112 + $want}]]} { lappend ebad "v(out) $tok +: `[eng "v(out) $tok +"]`" }
        if {[pcall wviewer::rpn_number $tok] ne {1}} { lappend mbad $tok }
        if {[pcall wviewer::validate_rpn "v(out) $tok +" $names] ne {}} { lappend vbad $tok }
    }
    check "NT10 A NUMBER WITH A UNIT OF THE CLOSED LIST (ASCII letters, `%`, the degree sign, the ohm sign and the Greek capital omega, and `/` where it is not the unit's first character) reads in the engine the number it read before the round, alone and after a signal: `1V/s` 1, `1e6V/s` 1e6, `50\u2126` 50, `90\u00b0` 90, `25\u00b0C` 25, `100%` 100, `5nV/rtHz` 5e-9, `2V/V` 2 (the first cut of issue 2163 refused each)" $ebad {}
    check "NT10 ...the viewer's own test calls each a number and the viewer's check passes a text that holds it: one rule written twice" [list $mbad $vbad] {{} {}}
    me_loan
    set bad {}
    foreach {tok want} $::UNIT {
        set t "value(vt(out) $tok *, 2m)"
        set w [win $t] ; set r [row $t]
        if {![near $w [expr {112 * $want}]] || ![near $r [expr {112 * $want}]]} { lappend bad "$t: window `$w` row `$r`" }
    }
    check "NT10 ...and inside a measurement's postfix text, in the window's arm and as a row: `value(vt(out) 100% *, 2m)` is 11200, `value(vt(out) 1V/s *, 2m)` 112, `value(vt(out) 50\u2126 *, 2m)` 5600" $bad {}
    check "NT10 ONE WORD AS THE WHOLE ARGUMENT, IN THE WINDOW: `value(100%, 2m)` reads 100 again" [near [win {value(100%, 2m)}] 100] 1
    set ebad {} ; set mbad {} ; set vbad {} ; set wbad {}
    foreach tok $::NOUNIT {
        if {[eng $tok] ne {REFUSED} || [eng "v(out) $tok +"] ne {REFUSED}} { lappend ebad $tok }
        if {[pcall wviewer::rpn_number $tok] ne {0}} { lappend mbad $tok }
        if {[pcall wviewer::validate_rpn "v(out) $tok +" $names] ne [pcall wviewer::rpn_number_msg $tok]} { lappend vbad $tok }
        if {[string first ( $tok] < 0 && [string first , $tok] < 0} {
            set t "value(vt(out) $tok *, 2m)"
            set want "NO: Cannot measure: [pcall wviewer::rpn_number_msg $tok]."
            if {[win $t] ne $want || [row $t] ne $want} { lappend wbad "$t: window `[win $t]` row `[row $t]`" }
        }
    }
    check "NT10 WHAT STAYS A NAME, refused by the engine, the viewer's test, the check, the window's arm and a row when no vector has that name: `1k5`, `9_9`, `2*vt(out)`, `3/4`, `1/x` (a `/` first), `10um2` (a digit in the unit), `1e+`, `1.2.3`, `1,5`, and the micro sign in both its codes, `10\u00b5`: it read 10 before the round, which was wrong, and is no unit character" [list $ebad $mbad $vbad $wbad] {{} {} {} {}}
    me_loan_back
}

group NT11 {
    check "NT11 THE SENTENCE IS THE SHORT ONE: it names the token, what it is not, and what to type" \
        [list [pcall wviewer::rpn_number_msg 1k5] [nt_msg 1k5]] [list [nt_short 1k5] [nt_short 1k5]]
    set long "1[string repeat k5 30]"
    set m "Cannot evaluate: [nt_short $long]."
    set c24 [pcall wviewer::rpn_number_cut $m 24]
    set c8  [pcall wviewer::rpn_number_cut $m 8]
    check "NT11 A LONG TOKEN IS CUT IN ITS MIDDLE where the sentence stands on one line (wviewer::rpn_number_cut): a token of 61 characters is shown as 24, its first and its last characters with three dots between, and the rest of the sentence is whole; cut to 8 the same; a token of 24 characters, another sentence and an empty text are handed back as they are" \
        [list $c24 $c8 [pcall wviewer::rpn_number_cut "Cannot measure: [nt_short [string range $long 0 23]]." 24] \
              [pcall wviewer::rpn_number_cut {unknown token 'nosuchnosuchnosuchnosuchnosuchnosuch' (not an operator/function, number or raw variable)} 24] [pcall wviewer::rpn_number_cut {} 24]] \
        [list "Cannot evaluate: [nt_short "[string range $long 0 10]...[string range $long end-9 end]"]." "Cannot evaluate: [nt_short "[string range $long 0 2]...[string range $long end-1 end]"]." \
              "Cannot measure: [nt_short [string range $long 0 23]]." {unknown token 'nosuchnosuchnosuchnosuchnosuchnosuch' (not an operator/function, number or raw variable)} {}]
    set R [dict create name r expr "vt(out) $long *" plot 0 save 0]
    set res [dict create r "Cannot evaluate: [nt_short $long]."]
    check "NT11 ...a row's cell shows the token cut (ase::ui::value_cell), and the row's Value keeps it whole (ase::ui::output_value)" \
        [list [pcall ase::ui::value_cell nokey $R $res] [pcall ase::ui::output_value $R $res]] \
        [list "Cannot evaluate: [nt_short "[string range $long 0 10]...[string range $long end-9 end]"]." "Cannot evaluate: [nt_short $long]."]
    catch {xschem raw clear}
}

## ---- the last pass (the closing read's F2): the two halves in a locale that is not UTF-8
group NT14 {
    set xbin [info nameofexecutable]
    set child [file join $::NT_HERE calc_number_token_child.tcl]
    set co [file join $scratch nt14.out]
    set ::env(NT_RAW) $f
    set ::env(NT_OUT) $co
    catch {exec sh -c "LC_ALL=C LANG=C timeout 120 $xbin --nogui --pipe -q --nolog --script $child > [file join $scratch nt14.log] 2>&1"}
    set got {} ; set enc {}
    if {[file exists $co]} {
        set fh [open $co] ; set lines [split [string trim [read $fh]] "\n"] ; close $fh
        foreach l $lines {
            if {[lindex $l 0] eq {encoding}} { set enc [lindex $l 1] ; continue }
            set nm [lindex $l 0] ; catch {unset q14} ; array set q14 [lrange $l 1 end]
            if {$nm in {ohm omega degree}} {
                ## a number with a unit: 5 times 112 in the engine, 5 times 114 at the last point on the Calculator's road
                lappend got [expr {[near $q14(engine) 560] && $q14(check) eq {passes} && $q14(mirror) eq {1} && $q14(ok) eq {1} && [near $q14(value) 570] ? "$nm read" : "$nm: $l"}]
            } else {
                ## no unit character: refused by both halves, and the Calculator says a sentence
                lappend got [expr {$q14(engine) eq {REFUSED} && $q14(check) eq {refuses} && $q14(mirror) eq {0} && $q14(ok) eq {0} && $q14(said) eq {1} ? "$nm said" : "$nm: $l"}]
            }
        }
    }
    check "NT14 IN A LOCALE THAT IS NOT UTF-8 (a child xschem started with LC_ALL=C, where Tcl reads a script in iso8859-1) the two halves of the number rule agree as they do in a UTF-8 locale: `5` and the ohm sign, the Greek capital omega or the degree sign reads 5 in the engine, passes the check and reads on the Calculator's road; `5` and a copyright sign, an A or an a with a circumflex, a broken bar, an I with a circumflex, the micro sign or an e with an acute is refused by both, with a sentence: nothing reads 0 with no word (the check held the three signs as raw characters: it refused the ohm sign and passed five characters that the engine refuses)" \
        [list $enc $got] [list iso8859-1 {{ohm read} {omega read} {degree read} {copyright said} {Acirc said} {acirc said} {brokenbar said} {Icirc said} {micro said} {eacute said}}]
    set fh [open [file join $::NT_HERE .. .. src wave_viewer.tcl] rb] ; set body [read $fh] ; close $fh
    set i [string first "proc wviewer::rpn_number \{" $body] ; set j [string first "proc wviewer::rpn_number_tail" $body]
    set fh [open [info script] rb] ; set me [read $fh] ; close $fh
    check "NT14 ...the code of wviewer::rpn_number holds no character above 7F (the signs are escapes there), and this suite's own file holds none at all" \
        [list [expr {$i > 0 && $j > $i}] [regexp {[^\x00-\x7f]} [string range $body $i $j]] [regexp {[^\x00-\x7f]} $me]] {1 0 0}
}

if {$GUI} {
    group NT8 {
        set R_LP  {name lp expr lp plot 1 save 0}
        set R_CUT {name mcut expr {value(vf(lp) 1k5 *,1000)} plot 0 save 0}
        set R_OK  {name mok expr {value(vf(lp) 1k *,1000)} plot 0 save 0}
        set R_W   {name wcut expr {vf(lp) 1k5 *} plot 1 save 0}
        set key [rw_session nt8 [list $R_LP $R_CUT $R_OK $R_W] $::RW_AC]
        set top [rw_window $key]
        rw_hush
        rw_plot $key
        check "NT8 a row with its Plot box ticked, `vf(lp) 1k5 *`, at the plot: the Command window is told once that the row is not plotted, with the sentence; the row's cell in the session window holds the sentence; the strip holds the other row alone" \
            [list [rw_said {*is not a number and not a vector*}] [rw_cell $key wcut] [rw_legend $key]] \
            [list [list "ase: not plotted: 'wcut' (vf(lp) 1k5 *): Cannot evaluate: [nt_msg 1k5]."] "Cannot evaluate: [nt_msg 1k5]." lp]
        check "NT8 fixture: the session's viewer is up on its AC analysis and the Calculator finds that result" \
            [list [rw_cur $key] [pcall calc::open] [fld [pcall calc::require_result] ok] [fld [pcall calc::require_result] token]] \
            [list ac .calc 1 $key]
        update
        pcall calc::stk_set {}
        proc nt_press {txt} {
            .calc.buf delete 1.0 end
            .calc.buf insert end $txt
            event generate .calc.mode.eval <Enter> -x 5 -y 5
            event generate .calc.mode.eval <ButtonPress-1> -x 5 -y 5
            event generate .calc.mode.eval <ButtonRelease-1> -x 5 -y 5
            event generate .calc.mode.eval <Leave>
            update
            return [lindex [pcall calc::status_history] 0]
        }
        set t {value(vf(lp) 1k5 *,1000)}
        set said [nt_press $t]
        check "NT8 `$t` typed in the buffer and Eval pressed: the status line's history says the sentence, naming `1k5`, and the buffer keeps the text (the buffer took the signal times 1000)" \
            [list $said [string trim [.calc.buf get 1.0 end-1c]]] [list "Cannot measure: [nt_msg 1k5]." $t]
        check "NT8 ...and the status line itself shows the sentence whole" \
            $::calc::statusmsg "Cannot measure: [nt_msg 1k5]."
        set okv [ase::ui::output_value $R_OK [ase::session_getattr $key results]]
        nt_press {value(vf(lp) 1k *,1000)}
        set buf [string trim [.calc.buf get 1.0 end-1c]]
        check "NT8 `value(vf(lp) 1k *,1000)`: the buffer holds the figure of the row's Value, 707.1, as before" \
            [list [expr {[string is double -strict $buf] && [string is double -strict $okv] && abs($buf - $okv) <= 1e-6 * abs($okv) ? {same} : "buffer `$buf` / row `$okv`"}] \
                  [expr {[string is double -strict $buf] ? [format %.1f $buf] : $buf}]] {same 707.1}
        check "NT8 the measurement rows in the session window: the cell of `value(vf(lp) 1k5 *,1000)` holds `Cannot measure:` and the sentence (it held the signal times 1000), the cell of `value(vf(lp) 1k *,1000)` 707.1" \
            [list [rw_cell $key mcut] [rw_cell $key mok]] [list "Cannot measure: [nt_msg 1k5]." 707.1]
        ## ---- repair pass 2, ruling R4: the forms ----
        set r [pcall calc::status_room]
        set s8 "Cannot measure: [nt_short 12345k78]."
        set px [pcall calc::status_span [lindex $r 0] $s8]
        nt_press {value(vf(lp) 12345k78 *,1000)}
        check "NT12 THE SENTENCE STANDS WHOLE ON THE CALCULATOR'S LINE for a token of eight characters: measured in the line's own font it is no wider than the line's room, and after `value(vf(lp) 12345k78 *,1000)` and Eval the line shows it whole, with no dots" \
            [list [expr {[string is double -strict $px] && $px <= [lindex $r 1] ? {fits} : "sentence $px px, room [lindex $r 1] px"}] $::calc::statusmsg] [list fits $s8]
        set long "1[string repeat k5 30]"
        set said [nt_press "vf(lp) $long *"]
        check "NT12 A TOKEN OF 61 CHARACTERS: the line shows the sentence with the token cut in its middle, `is not a number` and what to type in view; the history beside the line holds the token whole" \
            [list [string match "Cannot evaluate: '1k5*...*5k5' is not a number and not a vector; write 1.5k or 2ms." $::calc::statusmsg] [expr {[string first $long $::calc::statusmsg] < 0}] \
                  [expr {[pcall calc::status_span [lindex $r 0] $::calc::statusmsg] <= [lindex $r 1]}] $said] [list 1 1 1 "Cannot evaluate: [nt_short $long]."]
        ## Graph > Add Trace...: the form keeps its size and place for a refusal
        proc nt_geo {w} { return [list [winfo width $w] [winfo height $w] [winfo rootx $w] [winfo rooty $w]] }
        proc nt_settle {} { for {set i 0} {$i < 6} {incr i} { update ; after 50 } ; update }
        proc nt_add {aw key txt} {
            $aw.expr delete 0 end ; $aw.expr insert end $txt
            pcall wviewer::add_trace_ok $key
            nt_settle
            if {![winfo exists $aw]} { return GONE }
            return [list [$aw.err cget -text] [nt_geo $aw]]
        }
        set aw [pcall wviewer::add_trace_dialog $key]
        nt_settle
        set g0 [nt_geo $aw]
        set a1 [nt_add $aw $key {v(lp) 1k5 *}]
        set a2 [nt_add $aw $key "v(lp) $long *"]
        set a3 [nt_add $aw $key {v(lp) nosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuch *}]
        check "NT12 GRAPH > ADD TRACE..., a refused text: the form stays up with the sentence under its entry, and it has the width, the height and the place it had before, for `v(lp) 1k5 *`, for a token of 61 characters (shown cut in its middle, `is not a number` in view) and for the older `unknown token` sentence with a long name (the form grew to hold the sentence and moved)" \
            [list [lindex $a1 0] [expr {[lindex $a1 1] eq $g0 ? {same} : "[lindex $a1 1] was $g0"}] \
                  [string match "'1k5*...*5k5' is not a number and not a vector; write 1.5k or 2ms" [lindex $a2 0]] [expr {[lindex $a2 1] eq $g0 ? {same} : "[lindex $a2 1] was $g0"}] \
                  [string match {unknown token 'nosuch*} [lindex $a3 0]] [expr {[lindex $a3 1] eq $g0 ? {same} : "[lindex $a3 1] was $g0"}]] \
            [list [nt_short 1k5] same 1 same 1 same]
        ## dragged narrow: the sentence wraps inside the form, OK and Cancel stay in view
        wm geometry $aw 420x[lindex $g0 1]
        nt_settle
        set gn [nt_geo $aw]
        set a4 [nt_add $aw $key {v(lp) nosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuchnosuch *}]
        set a5 [nt_add $aw $key "v(lp) $long *"]
        set inview {}
        foreach b [list $aw.btns.proceed $aw.btns.cancel] {
            lappend inview [expr {[winfo ismapped $b] && [winfo rootx $b] >= [winfo rootx $aw] && [winfo rootx $b] + [winfo width $b] <= [winfo rootx $aw] + [winfo width $aw]
                                  && [winfo rooty $b] + [winfo height $b] <= [winfo rooty $aw] + [winfo height $aw] && [winfo rooty $aw] + [winfo height $aw] <= [winfo screenheight $aw]}]
        }
        check "NT12 ...and with the form dragged narrow (420 px): it keeps that size for both sentences, the sentence's line is no wider than the form, and OK and Cancel are whole inside the form and on the screen" \
            [list [lindex $gn 0] [expr {[lindex $a4 1] eq $gn ? {same} : "[lindex $a4 1] was $gn"}] [expr {[lindex $a5 1] eq $gn ? {same} : "[lindex $a5 1] was $gn"}] \
                  [expr {[winfo reqwidth $aw.err] <= [winfo width $aw]}] $inview] {420 same same 1 {1 1}}
        ## ---- the last pass (the closing read's F1): the form dragged SHORT
        proc nt_in {aw} {
            set o {}
            foreach b [list $aw.btns.proceed $aw.btns.cancel] {
                lappend o [expr {[winfo ismapped $b] && [winfo rootx $b] >= [winfo rootx $aw] && [winfo rootx $b] + [winfo width $b] <= [winfo rootx $aw] + [winfo width $aw]
                                 && [winfo rooty $b] >= [winfo rooty $aw] && [winfo rooty $b] + [winfo height $b] <= [winfo rooty $aw] + [winfo height $aw]
                                 && [winfo rooty $aw] + [winfo height $aw] <= [winfo screenheight $aw]}]
            }
            ## the first line of the sentence stands above the buttons
            set ls [font metrics [$aw.err cget -font] -linespace]
            lappend o [expr {[winfo height $aw.err] >= $ls - 2 && [winfo rooty $aw.err] + $ls - 2 <= [winfo rooty $aw.btns]}]
            return $o
        }
        set longname "v(lp) [string repeat nosuch 15] *"
        set bad {}
        foreach sz {420x240 300x220 807x200} {
            wm geometry $aw $sz
            nt_settle
            foreach {nm txt} [list short {v(lp) 1k5 *} long $longname] {
                set a [nt_add $aw $key $txt]
                set g [nt_geo $aw]
                if {"[lindex $g 0]x[lindex $g 1]" ne $sz} { lappend bad "$sz $nm: the form is [lindex $g 0]x[lindex $g 1]" }
                if {[lindex $a 0] eq {}} { lappend bad "$sz $nm: no sentence" }
                if {[nt_in $aw] ne {1 1 1}} { lappend bad "$sz $nm: OK, Cancel, the first line in view = [nt_in $aw]" }
            }
        }
        check "NT13 THE FORM DRAGGED SHORT (420x240, 300x220, 807x200), a refusal of few lines (`v(lp) 1k5 *`) and of many (an unknown name of 90 characters): the form keeps the size it was dragged to, OK and Cancel are whole inside the form, and the sentence's first line stands above them: the list and the sentence's further lines give way, never the buttons (the buttons went below the form's edge)" $bad {}
        catch {destroy $aw}
        set aw [pcall wviewer::add_trace_dialog $key]
        nt_settle
        set up [nt_in $aw]
        wm geometry $aw 420x240
        nt_settle
        nt_add $aw $key $longname
        check "NT13 ...the form as it comes up has OK and Cancel whole inside it and on the screen; a fresh form dragged to 420x240 and then refused for the FIRST time keeps them too" \
            [list $up [nt_in $aw] [lrange [nt_geo $aw] 0 1]] {{1 1 1} {1 1 1} {420 240}}
        catch {destroy $aw}
        pcall calc::stk_set {}
        catch {calc::close}
        catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update
        catch {ase::session_close $key}
    }
} else {
    puts "skip: NT8 the Eval press in the Calculator window and the row's cell in the session window need a display (the arm without one drives the window's measurement arm and the row's road in NT1 to NT7)"
    puts "skip: NT12 the Calculator's line in pixels and the Graph > Add Trace form need a display (the arm without one holds the sentence and the cut of a long token in NT11)"
    puts "skip: NT13 the Graph > Add Trace form dragged short needs a display"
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
