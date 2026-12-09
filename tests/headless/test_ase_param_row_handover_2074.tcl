# tests/headless/test_ase_param_row_handover_2074.tcl -- issue 2074: an ASE-L
# output row that IS a device's parameter as a save line spells it,
# `@device[parameter]`, is handed to the Waveform Viewer under the results'
# own name for it, `i(@device[parameter])`.
#
# The user's card (`oscillator-benchs-two-current-rows-can-never-plot-as-
# saved`, answered `step`): "Build the hand-over step: a row
# `@device[parameter]` is drawn from the results' `i(@device[parameter])`.
# The two lines go away on this bench."
#
# Issue    doc/claude/issues/2074-*.md
# Code     src/ase_window.tcl ase::ui::plot_param_name, ase::ui::plot_params,
#          ase::ui::plot_params_line, ase::ui::auto_plot, ase::ui::row_owns
#
# Bands
#   S2074-1  both arms: which row text is handed over under which name, asked
#            of the engine as the Calculator asks it
#   S2074-2  both arms: the one line that says which spelling was plotted
#   S2074-3  both arms: the waveform drawn under the results' name is the
#            row's own (the viewer's reload asks)
#   S2074-4  display: a run that ends with two such rows: both are drawn, no
#            row is refused, one line says the spellings; the rows keep their
#            text; the legend shows the rows' names
#   S2074-5  display: the plot button once more: the same, nothing doubled
#   S2074-6  display: Ctrl-R: the rows keep their waveforms, no line
#   S2074-7  display: a formula over the current, and a parameter the results
#            hold under neither name, keep the line of issue 2023
#   S2074-8  display: a parameter the results hold under its own name is
#            plotted as it is, with no line
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_ase_param_row_handover_2074
#   tests/headless/run_suites.sh test_ase_param_row_handover_2074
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
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

set no_recent_files 1
set scratch [test_scratch ase_param_row_handover_2074]
set GUI [expr {[info commands toplevel] ne {} && [info commands winfo] ne {}}]
set ::ph_bg {}
proc bgerror {msg} { lappend ::ph_bg $msg }

set ::ph_id4 {@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]}
set ::ph_id5 {@m.x5.xm1.msky130_fd_pr__nfet_01v8[id]}
set ::ph_gm  {@m.xm9[gm]}
set ::ph_no  {@m.xm7[id]}
## a transient that holds two nets, two devices' currents under the name the
## simulator writes a current with, and one device's parameter under its own
proc ph_tran {path} {
    set f [open $path w]
    fconfigure $f -translation binary
    set np 41
    puts -nonewline $f "Title: ph fixture\nDate: Tue Dec  8 00:00:00  2026\nPlotname: Transient Analysis\nFlags: real\nNo. Variables: 6\nNo. Points: $np\nVariables:\n\t0\ttime\ttime\n\t1\tv(a)\tvoltage\n\t2\tv(b)\tvoltage\n\t3\ti($::ph_id4)\tcurrent\n\t4\ti($::ph_id5)\tcurrent\n\t5\t$::ph_gm\tnotype\nBinary:\n"
    for {set i 0} {$i < $np} {incr i} {
        set t [expr {10e-9 * $i / ($np - 1.0)}]
        set a [expr {1.0 * $i / ($np - 1.0)}]
        puts -nonewline $f [binary format q6 [list $t $a [expr {1.0 - $a}] [expr {1e-6 * $a}] [expr {2e-6 * $a}] [expr {1e-3 * $a}]]]
    }
    close $f
}

# ----------------------------------------------------------------------------
# S2074-1 to S2074-3: both arms
# ----------------------------------------------------------------------------
group S2074-1 {
    set tf [file join $scratch r1.raw]
    ph_tran $tf
    catch {xschem raw clear}
    set rr [pcall xschem raw read $tf tran]
    check "S2074-1 a row text that is ONE name `@device\[parameter\]` which the results do not answer and whose `i(...)` spelling they do: the results' own name for it, also for a text in other capitals" \
        [list $rr [pcall ase::ui::plot_param_name $::ph_id4] [pcall ase::ui::plot_param_name " $::ph_id5 "] [pcall ase::ui::plot_param_name [string toupper $::ph_id4]]] \
        [list 1 "i($::ph_id4)" "i($::ph_id5)" "i($::ph_id4)"]
    check "S2074-1 nothing for: a parameter the results hold under its own name, one they hold under neither, a net, the results' own spelling, a formula over the current, an empty text" \
        [list [pcall ase::ui::plot_param_name $::ph_gm] [pcall ase::ui::plot_param_name $::ph_no] [pcall ase::ui::plot_param_name v(a)] \
              [pcall ase::ui::plot_param_name "i($::ph_id4)"] [pcall ase::ui::plot_param_name "$::ph_id4 -1 *"] [pcall ase::ui::plot_param_name {}]] \
        {{} {} {} {} {} {}}
    check "S2074-1 THE CALCULATOR AND THE HAND-OVER AGREE: the Calculator reads the row through the same spelling (calc::et_resolve), and leaves alone what the hand-over leaves alone" \
        [list [pcall calc::et_resolve $::ph_id4] [pcall calc::et_resolve $::ph_gm] [pcall calc::et_resolve $::ph_no]] \
        [list "i($::ph_id4)" $::ph_gm $::ph_no]
    catch {xschem raw clear}
    check "S2074-1 with no results loaded: nothing" [pcall ase::ui::plot_param_name $::ph_id4] {}
}
group S2074-2 {
    check "S2074-2 the line for one row names the row's text and the name it is plotted under; none for no row" \
        [list [pcall ase::ui::plot_params_line [list $::ph_id4 "i($::ph_id4)"]] [pcall ase::ui::plot_params_line {}]] \
        [list "ase: plotting the row '$::ph_id4' as 'i($::ph_id4)', the results' own name for it" {}]
    check "S2074-2 ONE line for the rows of a plot: two rows named" \
        [pcall ase::ui::plot_params_line [list $::ph_id4 "i($::ph_id4)" $::ph_id5 "i($::ph_id5)"]] \
        "ase: plotting 2 rows under the results' own names for them: '$::ph_id4' as 'i($::ph_id4)', '$::ph_id5' as 'i($::ph_id5)'"
    set six {}
    foreach n {1 2 3 4 5 6} { lappend six "@m$n\[id\]" "i(@m$n\[id\])" }
    check "S2074-2 ...six rows: the first four named, the rest counted" \
        [pcall ase::ui::plot_params_line $six] \
        "ase: plotting 6 rows under the results' own names for them: '@m1\[id\]' as 'i(@m1\[id\])', '@m2\[id\]' as 'i(@m2\[id\])', '@m3\[id\]' as 'i(@m3\[id\])', '@m4\[id\]' as 'i(@m4\[id\])' and 2 more"
}
group S2074-3 {
    set row [dict create name idx4 expr $::ph_id4 plot 1 save 1]
    set bare [dict create name {} expr $::ph_id4 plot 1 save 1]
    check "S2074-3 a waveform drawn as `i(<the row's text>)` under the row's name is the row's own, and under the vector's own name for a row with no name; a waveform of another device's current is not" \
        [list [pcall ase::ui::row_owns $row "i($::ph_id4)" idx4 1] [pcall ase::ui::row_owns $bare "i($::ph_id4)" "i($::ph_id4)" 1] \
              [pcall ase::ui::row_owns $row "i($::ph_id5)" idx4 1] [pcall ase::ui::row_owns $row v(a) idx4 1]] \
        {1 1 0 0}
}

# ----------------------------------------------------------------------------
# S2074-4 to S2074-8: the real plot
# ----------------------------------------------------------------------------
set ::ph_said {}
rename ::ase::echo ::ph_echo_orig
proc ::ase::echo {msg args} { lappend ::ph_said [list $msg [lindex $args 0]] ; return [::ph_echo_orig $msg {*}$args] }
proc ph_lines {pat} { return [lmap e [lsearch -all -inline -glob -index 0 $::ph_said $pat] {lindex $e 0}] }
proc ph_tags {pat} { return [lmap e [lsearch -all -inline -glob -index 0 $::ph_said $pat] {lindex $e 1}] }
## how many lines said hold every one of the texts given (no pattern: a
## device's name holds brackets)
proc ph_with {args} {
    set n 0
    foreach e $::ph_said {
        set ok 1
        foreach s $args { if {[string first $s [lindex $e 0]] < 0} { set ok 0 ; break } }
        incr n $ok
    }
    return $n
}
proc ph_session {sub cell outs} {
    set d [file join $::scratch $sub]
    file delete -force $d
    file mkdir $d
    set ::ph_raw [file join $d ${cell}_ase.raw]
    set sf [file join $d s.state]
    set f [open $sf w]
    puts $f "version 1"
    puts $f "simulator ngspice"
    puts $f "design {lib ph cell $cell view schematic}"
    puts $f "rundir [list $d]"
    puts $f "temperature 27"
    puts $f "analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0 points 10 start 1 stop 1e6} {type tran enabled 1 stop 10n step 100p}}"
    puts $f "outputs [list $outs]"
    close $f
    set key ph/$cell/$sub
    catch {ase::session_close $key}
    ase::session_open $key $sf
    return $key
}
proc ph_ready {key} {
    set top [wviewer::window_for $key]
    for {set i 0} {$i < 300} {incr i} {
        update
        set top [wviewer::window_for $key]
        if {$top ne {} && [winfo exists $top.drw] && [winfo ismapped $top.drw]} { return 1 }
        after 20
    }
    return 0
}
proc ph_drw {key} { return [wviewer::window_for $key].drw }
proc ph_gs {key} {
    if {[catch {dict get [wviewer::layout_for $key] graphs} gs]} { return {} }
    return $gs
}
## the waveforms of the viewer: the text each draws and the name its legend shows
proc ph_trs {key} { return [concat {*}[lmap G [ph_gs $key] {lmap t [wviewer::dget $G traces {}] {list [wviewer::dget $t expr ?] [wviewer::trace_label $t]}}]] }
## a run of the session that ends well: its plot is made at the next idle moment
proc ph_finished {key} {
    set ::execute(exitcode,last) 0
    set ::execute(data,last) {}
    catch {ase::session_setattr $key stopped 0}
    pcall ase::ui::run_finished $key
    catch {after cancel [list ase::ui::annot_refresh_idle $key]}
    update
    ph_ready $key
    update
}
proc ph_key {key seq} {
    set drw [ph_drw $key]
    catch {raise [winfo toplevel $drw]}
    focus -force $drw
    for {set i 0} {$i < 100 && [focus] ne $drw} {incr i} { update ; after 10 }
    set had [expr {[focus] eq $drw}]
    event generate $drw $seq
    update
    return $had
}
proc ph_done {key} {
    catch {wviewer::close $key}
    catch {ase::session_close $key}
    update
}

if {$GUI} {
    group S2074-4 {
        set key [ph_session s4 tbph [list [list name idx4 expr $::ph_id4 save 1 plot 1] [list name idx5 expr $::ph_id5 save 1 plot 1] \
                                          {name A expr v(a) save 1 plot 1}]]
        ph_tran $::ph_raw
        set ::ph_said {}
        ph_finished $key
        check "S2074-4 a run that ends, two rows ticked that name a transistor's current as a save line spells it: BOTH ARE DRAWN, from the results' `i(...)`, under the rows' names, beside the net's row (neither was drawn)" \
            [ph_trs $key] [list [list "i($::ph_id4)" idx4] [list "i($::ph_id5)" idx5] {v(a) A}]
        check "S2074-4 ...no row is refused (two lines `cannot auto-plot ... unknown token` were said at every run)" \
            [ph_lines {ase: cannot auto-plot*}] {}
        check "S2074-4 ...and ONE line, a note, says which spellings were plotted" \
            [list [ph_lines {ase: plotting*}] [ph_tags {ase: plotting*}]] \
            [list [list "ase: plotting 2 rows under the results' own names for them: '$::ph_id4' as 'i($::ph_id4)', '$::ph_id5' as 'i($::ph_id5)'"] note]
        check "S2074-4 ...the session's rows keep the text they had (nothing is rewritten)" \
            [lmap o [ase::state_get [ase::session_state $key] outputs] {ase::state_get $o expr}] [list $::ph_id4 $::ph_id5 v(a)]
        check "S2074-4 no background error" $::ph_bg {}
        # S2074-5
        set ::ph_said {}
        pcall ase::ui::plot_outputs $key
        update
        check "S2074-5 the plot button once more: the same three waveforms, none doubled, no refusal, the one line again" \
            [list [ph_trs $key] [ph_lines {ase: cannot auto-plot*}] [llength [ph_lines {ase: plotting*}]]] \
            [list [list [list "i($::ph_id4)" idx4] [list "i($::ph_id5)" idx5] {v(a) A}] {} 1]
        # S2074-6
        set ::ph_said {}
        set had [ph_key $key <Control-Key-r>]
        check "S2074-6 Ctrl-R in the viewer: the rows keep their waveforms and nothing is said of a row with no curve" \
            [list $had [ph_trs $key] [ph_lines {ase: *no curve*}] [ph_lines {ase: cannot*}]] \
            [list 1 [list [list "i($::ph_id4)" idx4] [list "i($::ph_id5)" idx5] {v(a) A}] {} {}]
        check "S2074-6 no background error" $::ph_bg {}
        ph_done $key
    }
    group S2074-7 {
        set key [ph_session s7 tbph [list [list name I4 expr "-$::ph_id4" save 1 plot 1] [list name N7 expr $::ph_no save 1 plot 1] \
                                          {name A expr v(a) save 1 plot 1}]]
        ph_tran $::ph_raw
        set ::ph_said {}
        ph_finished $key
        check "S2074-7 a FORMULA over the current, and a parameter the results hold under neither name: each keeps its line of issue 2023 (the card names the row that is the name alone); the net's row is drawn" \
            [list [ph_trs $key] [ph_with "ase: cannot auto-plot 'I4' (-$::ph_id4): unknown token" "write 'it($::ph_id4)' for it in the row"] \
                  [ph_with "ase: cannot auto-plot 'N7' ($::ph_no): unknown token" "check the name against the design"] [ph_lines {ase: plotting*}]] \
            [list [list {v(a) A}] 1 1 {}]
        ph_done $key
    }
    group S2074-8 {
        set key [ph_session s8 tbph [list [list name gm9 expr $::ph_gm save 1 plot 1]]]
        ph_tran $::ph_raw
        set ::ph_said {}
        ph_finished $key
        check "S2074-8 a parameter the results hold under its own name is plotted as it is, with no line, as before" \
            [list [ph_trs $key] [ph_lines {ase: plotting*}] [ph_lines {ase: cannot auto-plot*}]] [list [list [list $::ph_gm gm9]] {} {}]
        check "S2074-8 no background error" $::ph_bg {}
        ph_done $key
    }
} else {
    puts "skip: S2074-4 to S2074-8 need a display (a run's plot in the real viewer, a real Ctrl-R)"
}

catch {test_scratch_drop $scratch}
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
