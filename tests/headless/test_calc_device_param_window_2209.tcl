# tests/headless/test_calc_device_param_window_2209.tcl -- issue 2209: a
# device's parameter typed bare (`@m1[id]`) reads in the Calculator window as
# in an ASE-L output row, in a plain expression and in a measurement alike.
#
# The user's card
# (`a-devices-parameter-typed-bare-reads-in-an-output-row-and-not-in-the-calculator-window`,
# answered `read`): "The window reads it as a row does, in a plain expression
# and in a measurement alike."  What was seen: a row `@m1[id]` reads a figure
# (the results hold the current under the name `i(@m1[id])`), and the same text
# typed in the Calculator window was refused with `unknown token '@m1[id]'`,
# alone and inside `value( )`.
#
# Issue    doc/claude/issues/2209-*.md
# Code     src/calculator.tcl calc::eval_win (a plain expression),
#          calc::aq_arg_invoke (a measurement); the reader itself is the row's
#          own, calc::et_resolve and calc::et_resolve_vals, called and not copied
# Fixture  a results file made here: a transient of five points, 0 to 4 ms,
#          and an operating point. In the transient the net `a` reads 1+i at
#          point i, the current of `m1` reads (1+i) uA under the name
#          `i(@m1[id])`, and `@m2[gm]` reads (1+i) mS under its own name. The
#          operating point HOLDS THE DEVICE'S VECTORS TOO, as the results of
#          both simulators do (the net `a` 7, the current 8 uA, the gm 9 mS:
#          other figures than the transient's last point). A second file
#          whose operating point holds the net alone, which no simulator
#          writes, is kept for the one rule DP4 proves with it.
#
# Bands (both arms unless said)
#   DP1  a plain expression: the window's road reads the figure of the row
#   DP2  a measurement: the window's arm reads the figure of the row
#   DP3  what the window read before it reads as before; what a row refuses
#        the window refuses with the same sentence
#   DP4  the name is asked of the analysis the text names, not of the one in
#        view
#   DP5  what was typed is what the sentence and the stack keep
#   DP6  (display) the press itself: the buffer, Eval, the status line, beside
#        the row's Value cell in the session window
#   DP7  an answer over a device's parameter typed bare NAMES THE ANALYSIS IT
#        WAS READ FROM; a text with no such name keeps its answer byte for
#        byte (the press itself: the last rows of DP6)
#
# In DP1 to DP5 the loan of the result's window is stood in for by the
# database that is current (as in test_calc_meas_expr_arg_2145).  DP6 presses
# the button with nothing stood in for.
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_calc_device_param_window_2209
#   tests/headless/run_suites.sh test_calc_device_param_window_2209

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch calc_device_param_window_2209]

## the results file; `opdev` 1: the operating point holds the device's vectors
proc dp_mkraw {path opdev} {
    set fh [open $path wb]
    puts -nonewline $fh "Title: issue 2209\nDate: none\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 4\nNo. Points: 5\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\ti(@m1\[id\])\tcurrent\n\t3\t@m2\[gm\]\tnotype\nBinary:\n"
    for {set i 0} {$i < 5} {incr i} {
        puts -nonewline $fh [binary format q4 [list [expr {$i * 1e-3}] [expr {1.0 + $i}] [expr {1e-6 * (1 + $i)}] [expr {1e-3 * (1 + $i)}]]]
    }
    if {$opdev} {
        puts -nonewline $fh "Title: issue 2209\nDate: none\nPlotname: Operating Point\nFlags: real\nNo. Variables: 3\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\n\t1\ti(@m1\[id\])\tcurrent\n\t2\t@m2\[gm\]\tnotype\nBinary:\n"
        puts -nonewline $fh [binary format q3 [list 7.0 8e-6 9e-3]]
    } else {
        puts -nonewline $fh "Title: issue 2209\nDate: none\nPlotname: Operating Point\nFlags: real\nNo. Variables: 1\nNo. Points: 1\nVariables:\n\t0\tv(a)\tvoltage\nBinary:\n"
        puts -nonewline $fh [binary format q1 [list 7.0]]
    }
    close $fh
    return $path
}
set ::dp_raw [dp_mkraw [file join $scratch dev.raw] 1]
set ::dp_raw0 [dp_mkraw [file join $scratch dev0.raw] 0]

## a dict field, with a sentinel rather than a raise
proc fld {d k} {
    if {[string match ERR:* $d]} { return $d }
    if {[catch {dict get $d $k} v]} { return "NOKEY:$k" }
    return $v
}
## the loan of the result's window stood in for by the database that is
## current: the verb runs there, and its answer is noted
set ::dp_ans {}
proc dp_loan {} {
    catch {rename ::calc::meas_in_token ::dp_keep_mit}
    proc ::calc::meas_in_token {tok name vals {an {}}} {
        set ::dp_ans [calc::meas_in_ctx $name $vals $an]
        return $::dp_ans
    }
}
proc dp_loan_back {} {
    catch {rename ::calc::meas_in_token {}}
    catch {rename ::dp_keep_mit ::calc::meas_in_token}
}
## THE WINDOW'S ROAD FOR A TYPED TEXT, step for step as calc::eval_click walks
## it, with the loan stood in for: {ok value msg said}. `said` is what the
## press writes on the status line (for a plain text: calc::eval_fmt with the
## word calc::at_read answers, as calc::eval_click calls them; where that proc
## is not there, the code before the issue, the sentence without it).
proc dp_fmt {text d} {
    if {[llength [info commands ::calc::at_read]]} { return [pcall calc::eval_fmt $d [calc::at_read $text]] }
    return [pcall calc::eval_fmt $d]
}
proc dp_win {text} {
    set u [pcall calc::uq_first $text]
    if {$u ne {}} { return [list 0 {} [pcall calc::uq_say $u [calc::raw_analyses $::dp_raw]] {}] }
    set q [pcall calc::aq_plan $text]
    if {[fld $q ok] ne {1}} { return [list 0 {} [fld $q msg] {}] }
    set an [fld $q type]
    set m [calc::meas_split $text]
    if {$m ne {}} {
        set ::dp_ans {}
        set said [pcall calc::meas_eval $m [dict create ok 1 token DP analysis $an] $text]
        if {$::dp_ans eq {}} { return [list 0 {} $said $said] }
        return [list [fld $::dp_ans ok] [fld $::dp_ans value] [fld $::dp_ans msg] $said]
    }
    set r [pcall calc::buf_route $text]
    if {[fld $r ok] ne {1}} { return [list 0 {} [fld $r msg] {}] }
    if {[llength [fld $r subs]]} {
        set a [pcall calc::aq_run $an [list calc::eval_subs [fld $r rpn] [fld $r subs] 0]]
        if {[fld $a ok] ne {1}} { return [list 0 {} [fld $a msg] {}] }
        set d [fld $a value]
    } else {
        set d [pcall calc::eval_in_ctx [fld $r rpn] 0 $an]
    }
    return [list [fld $d ok] [fld $d value] [fld $d msg] [dp_fmt $text $d]]
}
## the row's reader for the same text: {ok value msg}
proc dp_row {text {an tran}} {
    set d [pcall calc::eval_text $text $::dp_raw $an]
    return [list [fld $d ok] [fld $d value] [fld $d msg]]
}
## one text in both places: `same <figure>` when both read one number (to the
## seven figures a Value carries), else what each said
proc dp_both {text {an tran}} {
    lassign [dp_win $text] wok wv wmsg
    lassign [dp_row $text $an] rok rv rmsg
    if {$wok eq {1} && $rok eq {1} && [string is double -strict $wv] && [string is double -strict $rv]
        && abs($wv - $rv) <= 1e-6 * abs($rv)} {
        return "same [format %.4g $rv]"
    }
    return "window `$wv` `$wmsg` / row `$rv` `$rmsg`"
}
proc dp_tran {} {
    catch {xschem raw clear}
    return [pcall xschem raw read $::dp_raw tran]
}

group DP1 {
    check "DP1 fixture: the transient of the results file is the database that is current; it holds the current of m1 under the name `i(@m1\[id\])` and not under `@m1\[id\]`, and `@m2\[gm\]` under its own name" \
        [list [dp_tran] [pcall xschem raw index {@m1[id]}] [expr {[pcall xschem raw index {i(@m1[id])}] >= 0}] [expr {[pcall xschem raw index {@m2[gm]}] >= 0}]] {1 -1 1 1}
    dp_loan
    check "DP1 `@m1\[id\]` typed alone: the window's road reads the figure of the row, 5 uA at the last point (it was refused with `Cannot evaluate: unknown token '@m1\[id\]' ...`)" \
        [dp_both {@m1[id]}] {same 5e-06}
    set got {}
    foreach t [list {2*@m1[id]} {@m1[id]*2} {@m1[id] 2 *} {@m1[id]/@m2[gm]} {@M1[ID]}] { lappend got [dp_both $t] }
    check "DP1 inside arithmetic, typed as a formula and as postfix, beside a parameter the results hold under its own name, and in other capitals: the window's road and the row read one number (each was refused in the window)" \
        $got {{same 1e-05} {same 1e-05} {same 1e-05} {same 0.001} {same 5e-06}}
    check "DP1 beside a measurement in one formula, `@m1\[id\] + value(vt(a), 2m)`: the window's road and the row read 3.000005 (the window refused it)" \
        [dp_both {@m1[id] + value(vt(a), 2m)}] {same 3}
    lassign [dp_win {@m1[id] + value(vt(a), 2m)}] ok v
    check "DP1 ...by hand: the net at 2 ms is 3, the current at the last point 5 uA" \
        [expr {$ok eq {1} && [string is double -strict $v] ? [format %.6f $v] : "$ok $v"}] 3.000005
    dp_loan_back
    catch {xschem raw clear}
}

group DP2 {
    check "DP2 fixture: the transient is current" [dp_tran] 1
    dp_loan
    check "DP2 `value(@m1\[id\], 2m)`: the window's measurement arm reads the figure of the row, 3 uA (it was refused with `Cannot measure: unknown token '@m1\[id\]' ...`)" \
        [dp_both {value(@m1[id], 2m)}] {same 3e-06}
    set got {}
    foreach t [list {value(2*@m1[id], 2m)} {value(@m1[id] 2 *, 2m)} {ymax(@m1[id])} {cross(@m1[id], 2.5u, 1, rising)} {value(@m1[id]/@m2[gm], 2m)}] {
        lappend got [dp_both $t]
    }
    check "DP2 other measurements over the parameter (a formula and a postfix text in `value`, `ymax`, `cross`, a quotient of two parameters): the window's arm and the row read one number (each was refused in the window)" \
        $got {{same 6e-06} {same 6e-06} {same 5e-06} {same 0.0015} {same 0.001}}
    dp_loan_back
    catch {xschem raw clear}
}

group DP3 {
    check "DP3 fixture: the transient is current" [dp_tran] 1
    dp_loan
    set got {}
    foreach t [list {@m2[gm]} {it(@m1[id])} {vt(a)} {value(vt(a), 2m)} {value(@m2[gm], 2m)} {value(it(@m1[id]), 2m)} {1+value(@m1[id], 2m)}] {
        lappend got [dp_both $t]
    }
    check "DP3 what the window read before this issue it reads as before, the row's figure: a parameter the results hold under its own name, the current with its analysis named (`it( )`), a net, and each inside `value( )`; a measurement of the parameter as an operand" \
        $got {{same 0.005} {same 5e-06} {same 5} {same 3} {same 0.003} {same 3e-06} {same 1}}
    set got {}
    foreach t [list {@m9[id]} {value(@m9[id], 2m)} {2*@m9[id]}] {
        lassign [dp_win $t] wok wv wmsg
        lassign [dp_row $t] rok rv rmsg
        lappend got [list $wok $rok [expr {$wmsg eq $rmsg}] [string match "*unknown token '@m9\\\[id\\\]'*" $wmsg]]
    }
    check "DP3 a parameter the results hold under NEITHER name is refused in the window and as a row with one sentence, which names it as it was typed" \
        $got {{0 0 1 1} {0 0 1 1} {0 0 1 1}}
    lassign [dp_win {i(@m1[id])}] wok wv wmsg
    lassign [dp_row {i(@m1[id])} {}] rok rv rmsg
    check "DP3 the results' own spelling with no analysis named, `i(@m1\[id\])`: refused in both places by the rule that a signal names its analysis, as before (`write it(@m1\[id\])`)" \
        [list $wok $rok [expr {$wmsg eq $rmsg}] [string match {*i(@m1\[id\]) names no analysis; write it(@m1\[id\])*} $wmsg]] {0 0 1 1}
    dp_loan_back
    catch {xschem raw clear}
}

group DP4 {
    catch {xschem raw clear}
    set dp_keep $::dp_raw
    set ::dp_raw $::dp_raw0
    check "DP4 fixture (the second file): the OPERATING POINT is the database that is current, and it holds the parameter under neither name" \
        [list [pcall xschem raw read $::dp_raw op] [pcall xschem raw index {@m1[id]}] [pcall xschem raw index {i(@m1[id])}]] {1 -1 -1}
    dp_loan
    set got {}
    foreach t [list {vt(a)*@m1[id]} {value(vt(a)*@m1[id], 2m)}] { lappend got [dp_both $t {}] }
    check "DP4 a text that names the transient, `vt(a)*@m1\[id\]`, alone and inside `value( )`, with the operating point in view: the name is asked of the analysis that is read, and the window reads the row's figure (25 uV A at the last point, 9 at 2 ms)" \
        $got {{same 2.5e-05} {same 9e-06}}
    lassign [dp_win {@m1[id]}] wok wv wmsg
    check "DP4 `@m1\[id\]` alone with an analysis in view that does not hold it: refused naming it as typed, as before (never the vector of another analysis)" \
        [list $wok [string match "*unknown token '@m1\\\[id\\\]'*" $wmsg]] {0 1}
    dp_loan_back
    set ::dp_raw $dp_keep
    catch {xschem raw clear}
}

group DP5 {
    check "DP5 fixture: the transient is current" [dp_tran] 1
    dp_loan
    set was [pcall calc::stk_get]
    pcall calc::stk_set {}
    set t {value(@m1[id], 2m)}
    lassign [dp_win $t] ok v msg said
    check "DP5 the sentence of the measurement names the parameter as it was typed, and nothing of the results' spelling" \
        [list [string match {transient: value(@m1\[id\], x=2m) = *} $said] [string match {*i(@*} $said]] {1 0}
    check "DP5 the stack keeps the typed call" [lindex [pcall calc::stk_get] 0] $t
    pcall calc::stk_set $was
    dp_loan_back
    catch {xschem raw clear}
}

# =============================================================================
# DP7 -- THE ANSWER NAMES THE ANALYSIS IT WAS READ FROM
# =============================================================================
group DP7 {
    check "DP7 fixture: the transient is current; the operating point of the file holds the current and the gm too, with other figures (8 uA and 9 mS against 5 uA and 5 mS at the transient's last point)" \
        [list [dp_tran] [pcall format %.4g [lindex [dp_row {it(@m1[id])}] 1]] [pcall format %.4g [lindex [dp_row {i(@m1[id])} op] 1]] [pcall format %.4g [lindex [dp_row {@m2[gm]} op] 1]]] {1 5e-06 8e-06 0.009}
    dp_loan
    set got {}
    foreach t [list {@m1[id]} {2*@m1[id]} {@m2[gm]/@m1[id]} {@m2[gm]}] { lappend got [lindex [dp_win $t] 3] }
    check "DP7 the transient in view: the answer over a bare parameter says `transient` in its note (alone, in a formula, the gm/id quotient, a parameter the results hold under its own name)" \
        $got {{= 5e-06  (transient, at the last point)} {= 1e-05  (transient, at the last point)} {= 1000  (transient, at the last point)} {= 0.005  (transient, at the last point)}}
    set got {}
    foreach t [list {value(@m1[id], 2m)} {value(@m2[gm]/@m1[id], 2m)}] { lappend got [regsub { = .*$} [lindex [dp_win $t] 3] { =}] }
    check "DP7 ...and a measurement over it says the analysis in FRONT of its sentence (the number that ends it needs the window's buffer: DP6)" \
        $got {{transient: value(@m1[id], x=2m) =} {transient: value(@m2[gm]/@m1[id], x=2m) =}}
    set got {}
    foreach t [list {@m1[id] + value(vt(a), 2m)} {1+value(@m1[id], 2m)} {1+value(vt(a), 2m)}] { lappend got [regsub {^= \S+} [lindex [dp_win $t] 3] {=}] }
    check "DP7 ...and a formula with a measurement as an operand: the bare parameter beside it (a wave: the last point) or inside it (one number, read at no point of the sweep) brings the word; with none the answer is the number alone, as it was (the figures: DP1, DP3)" \
        $got {{=  (transient, at the last point)} {=  (transient)} =}
    set got {}
    foreach t [list {vt(a)} {it(@m1[id])} {1 2 +} {value(vt(a), 2m)} {value(it(@m1[id]), 2m)}] { lappend got [regsub { = $} [lindex [dp_win $t] 3] { =}] }
    check "DP7 a text with NO bare parameter keeps its answer byte for byte: a net, the current with its analysis named, numbers, and two measurements" \
        $got {{= 5  (at the last point)} {= 5e-06  (at the last point)} {= 3} {value(vt(a), x=2m) =} {value(it(@m1[id]), x=2m) =}}
    catch {xschem raw clear}
    set got [list [pcall xschem raw read $::dp_raw op]]
    foreach t [list {@m1[id]} {@m2[gm]/@m1[id]} {vt(a)*@m1[id]}] { lappend got [lindex [dp_win $t] 3] }
    check "DP7 the OPERATING POINT in view: the same texts read the operating point's figures and say `operating point`; a text that names the transient beside the bare name says `transient`" \
        $got {1 {= 8e-06  (operating point)} {= 1125  (operating point)} {= 2.5e-05  (transient, at the last point)}}
    check "DP7 THE OPEN CARD, pinned as it is: a row of the same bare text with no analysis named reads the operating point (8 uA, gm/id 1125), whatever the window has in view" \
        [list [pcall format %.4g [lindex [dp_row {@m1[id]} {}] 1]] [pcall format %.4g [lindex [dp_row {@m2[gm]/@m1[id]} {}] 1]]] {8e-06 1125}
    dp_loan_back
    catch {xschem raw clear}
}

if {$GUI} {
    group DP6 {
        set ::rw_fixture $::dp_raw
        set R_A   {name a expr a plot 1 save 0}
        set R_VAL [list name vid expr {value(@m1[id], 2m)} plot 0 save 0]
        set key [rw_session dp6 [list $R_A $R_VAL] $::RW_TR]
        set top [rw_window $key]
        rw_plot $key
        check "DP6 fixture: the session's viewer is up on its transient and the Calculator finds that result" \
            [list [rw_cur $key] [pcall calc::open] [fld [pcall calc::require_result] ok] [fld [pcall calc::require_result] token]] \
            [list tran .calc 1 $key]
        update
        pcall calc::stk_set {}
        proc dp_press {txt} {
            .calc.buf delete 1.0 end
            .calc.buf insert end $txt
            event generate .calc.mode.eval <Enter> -x 5 -y 5
            event generate .calc.mode.eval <ButtonPress-1> -x 5 -y 5
            event generate .calc.mode.eval <ButtonRelease-1> -x 5 -y 5
            event generate .calc.mode.eval <Leave>
            update
            return [lindex [pcall calc::status_history] 0]
        }
        set said [dp_press {@m1[id]}]
        check "DP6 `@m1\[id\]` typed in the buffer and Eval pressed: the status line reads the figure at the last point, 5 uA, and the buffer keeps the text (the press was refused with `Cannot evaluate: unknown token '@m1\[id\]' ...`)" \
            [list $said [string trim [.calc.buf get 1.0 end-1c]]] [list {= 5e-06  (transient, at the last point)} {@m1[id]}]
        set t {value(@m1[id], 2m)}
        set said [dp_press $t]
        set buf [string trim [.calc.buf get 1.0 end-1c]]
        set row [ase::ui::output_value $R_VAL [ase::session_getattr $key results]]
        check "DP6 `$t` typed and Eval pressed: the buffer holds the figure of the row's Value, 3 uA (the press was refused with `Cannot measure: unknown token '@m1\[id\]' ...`)" \
            [list [expr {[string is double -strict $buf] && [string is double -strict $row] && abs($buf - $row) <= 1e-6 * abs($row) ? {same} : "buffer `$buf` / row `$row`"}] \
                  [pcall format %.4g $buf]] {same 3e-06}
        check "DP6 ...the row's Value cell in the session window reads that figure, the status line names the call as typed with its number, and the typed call is on the stack" \
            [list [rw_cell $key vid] $said [lindex [pcall calc::stk_get] 0]] \
            [list [ase::format_value $row] {transient: value(@m1[id], x=2m) = 3e-06} $t]
        set said [dp_press {@m9[id]}]
        check "DP6 a parameter the results do not hold, `@m9\[id\]`: the press is refused naming it as typed, as before, and the buffer keeps the text" \
            [list $said [string trim [.calc.buf get 1.0 end-1c]]] \
            [list {Cannot evaluate: unknown token '@m9[id]' (not an operator/function, number or raw variable).} {@m9[id]}]
        set said [dp_press {@m2[gm]}]
        check "DP6 a parameter the results hold under its own name, `@m2\[gm\]`: the figure as before, and the note now names the analysis (DP7)" $said {= 0.005  (transient, at the last point)}
        check "DP6 (DP7) a text with no bare parameter keeps its answer byte for byte at the press: `vt(a)`, `it(@m1\[id\])`" \
            [list [dp_press {vt(a)}] [dp_press {it(@m1[id])}]] {{= 5  (at the last point)} {= 5e-06  (at the last point)}}
        set sel [pcall rw_select $key $::rw_raw op lastrun]
        update
        check "DP6 (DP7) the operating point chosen in Results > Select, the same window: `@m1\[id\]` and the gm/id quotient read the operating point's figures and say `operating point`" \
            [list [rw_cur $key] [dp_press {@m1[id]}] [dp_press {@m2[gm]/@m1[id]}]] {op {= 8e-06  (operating point)} {= 1125  (operating point)}}
        pcall calc::stk_set {}
        catch {calc::close}
        catch {wviewer::close $key} ; catch {ase::ui::close $key} ; update
        catch {ase::session_close $key}
    }
} else {
    puts "skip: DP6 the Eval press in the Calculator window needs a display (the arm without one drives the window's roads in DP1 to DP5)"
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
