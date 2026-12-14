## test_wave_emptied_fit_y_2279.tcl -- issue 2279: in the Waveform Viewer a
## strip whose last waveform was deleted, and that is then given a waveform by
## a plot, is fitted in Y to the new waveform, with a unit or without.
##
## THE USER'S ANSWER (2026-12-12, on issue 1945, Open 5): "Every such strip is
## fitted in Y to the new waveform. The old window belonged to curves that are
## gone, and a new curve outside it would not be seen. While the strip is empty
## it goes on showing what it showed, as today."
##
## WHAT IT DID: the delete holds the Y window the strip showed in the strip
## (the empty strip goes on showing it). A plot into the strip took that window
## as the strip's own: a waveform in dB or deg was fitted all the same, a
## waveform without a unit was drawn in the window of the curves that had
## left. A run five times as high, plotted into a strip emptied at 0 to 1,
## showed a sliver of itself.
## NOW the delete marks the strip it empties (wviewer::emptied_mark_y) and the
## plot that gives a marked strip its first waveform gives the held window up
## (wviewer::emptied_fit_y, asked by wviewer::add_trace and
## wviewer::display_raw).
## THE REPAIR PASS: ONE rule, whatever stood on the strip: a Y range typed in
## Graph > Axes... (before the delete or on the empty strip) and a box drawn
## in the empty strip are given up by that plot too (band T); under Shared X
## the emptied strip reads the X the other strips of its sub-window read, at
## every door (wviewer::emptied_shared_x, band S); and a strip whose last
## waveform was MOVED to another strip is marked like one a delete emptied
## (wviewer::move_trace_in_graphs, band M; the user's answer of 2026-12-13).
## THE LAST PASS: when Shared X is unticked such a strip keeps the X it read
## with the others; the untick stores it (wviewer::emptied_untick_x, band U).
## The test library's own delete is guarded (ms_session; row A10).
##
## Bands (both arms)
##   H2279-A  the mark and the rule, pure; where the viewer's code asks them;
##            the guard of the test library's own delete (ms_session)
## Bands (display arm only)
##   H2279-D  the doors that plot onto the emptied strip
##   H2279-E  while the strip is empty; the controls (a typed Y range, a
##            waveform MOVED onto the strip, a strip in dB, a state saved
##            before this issue); a saved state
##   H2279-T  one rule whatever stood on the strip: a typed Y range, a box in
##            the empty strip; the control, a strip no delete emptied
##   H2279-K  one key further on: u, U, f, Ctrl-R, the next run
##   H2279-S  under Shared X the emptied strip reads the X of its sub-window
##            at every door; what stays (Shared X off, every strip empty)
##   H2279-M  a strip a MOVE emptied: the plot fits it, u and U, Shared X; the
##            controls (a strip that still holds a waveform, a waveform moved
##            ONTO an emptied strip)
##   H2279-U  the untick of Shared X: the emptied strip keeps the X it read
##            with the others, a pan goes on from it, the plot is in view; it
##            stays at f, the results bar, a saved state; the controls
## Band (display arm with the session log on: --logdir)
##   H2279-L  the lines of the delete and the plot, given again
##
## REGISTERED IN `hcases` AND `dcases`.
##
## Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
##   tests/headless/run_suites.sh --nogui test_wave_emptied_fit_y_2279
##   tests/headless/run_suites.sh test_wave_emptied_fit_y_2279
##   tests/headless/run_suites.sh --logdir test_wave_emptied_fit_y_2279

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_emptied_fit_y_2279]
source [file join [file dirname [info script]] wave_xy_lib.tcl]
set repo [file normalize [file join [file dirname [info script]] .. ..]]
proc hf_slurp {f} { set fd [open $f r] ; set t [read $fd] ; close $fd ; return $t }
## the lines of proc `name` that are no comment
proc hf_code {src name} {
    set i [string first "\nproc $name " $src]
    if {$i < 0} { return {} }
    set j [string first "\nproc " $src [expr {$i + 5}]]
    set code {}
    foreach l [split [string range $src $i [expr {$j < 0 ? [string length $src] : $j}]] \n] {
        if {![regexp {^\s*#} $l]} { append code $l \n }
    }
    return $code
}

## a proc's body without its comment lines
proc hf_nocomment {body} {
    set code {}
    foreach l [split $body \n] { if {![regexp {^\s*#} $l]} { append code $l \n } }
    return $code
}

group H2279-A {
    set T [dict create traces {t1} logx 0 logy 0 x1 {} x2 {} y1 {} y2 {}]
    set E [dict create traces {} logx 0 logy 0 x1 {} x2 {} y1 0 y2 1]
    set m [pcall wviewer::emptied_mark_y [list $T $E $T] {1 1}]
    check "H2279-A1 THE DELETE'S MARK (wviewer::emptied_mark_y): the strip the delete emptied (the second of three) is marked and no other is; with no emptied strip the list comes back to the letter; a strip named as emptied that holds a waveform is not marked: {the emptied strip marked; strips that hold the mark; no emptied strip: as it is; a named strip that holds a waveform}" \
        [list [dict exists [lindex $m 1] yemptied] [llength [lsearch -all -inline -regexp $m yemptied]] \
              [expr {[pcall wviewer::emptied_mark_y [list $T $E $T] {}] eq [list $T $E $T]}] \
              [dict exists [lindex [pcall wviewer::emptied_mark_y [list $T $E $T] {0 0}] 0] yemptied]] {1 1 1 0}
    set M [dict replace $E yemptied 1]
    set f [pcall wviewer::emptied_fit_y $M]
    check "H2279-A2 THE PLOT'S RULE (wviewer::emptied_fit_y): a marked strip gives up the Y window it holds and the mark; a strip with no mark comes back to the letter, its Y window with it (a strip Graph > Add Graph made and never filled); so does anything that is no strip: {Y of the marked strip after; its mark; an unmarked strip as it is; no strip as it is}" \
        [list [list [wviewer::dget $f y1 -] [wviewer::dget $f y2 -]] [dict exists $f yemptied] \
              [expr {[pcall wviewer::emptied_fit_y $E] eq $E}] [pcall wviewer::emptied_fit_y "a \{"]] \
        [list {{} {}} 0 1 "a \{"]
    # TURNED BY THE REPAIR PASS (the driver's ruling Y1 on the second reading):
    # until then a typed range stayed where the plot had no unit and went
    # where it had one. ONE rule now: the marked strip gives up whatever it holds
    set Ty [pcall wviewer::ytyped_mark [dict replace $M y1 0 y2 0.5]]
    set ft [pcall wviewer::emptied_fit_y $Ty]
    set Un [dict remove $Ty yemptied]
    check "H2279-A3 ...ONE RULE, WHATEVER STOOD ON THE STRIP: a Y range the user typed (Graph > Axes...) is given up by the marked strip like any held window, and the word that it was typed goes with it; a strip with NO mark keeps its typed range to the letter (a strip no delete emptied is not asked): {typed and marked: Y after; the mark; the typed word; typed and not marked: as it is}" \
        [list [list [wviewer::dget $ft y1 -] [wviewer::dget $ft y2 -]] [dict exists $ft yemptied] [dict exists $ft ytyped] \
              [expr {[pcall wviewer::emptied_fit_y $Un] eq $Un}]] \
        [list {{} {}} 0 0 1]
    set full [dict replace $M traces {t1} xemptied {0 2e-4}]
    set tidy [pcall wviewer::emptied_note_tidy [list $full $M $T]]
    check "H2279-A4 the mark goes when a waveform is in the strip, by any road (wviewer::emptied_note_tidy, at every write of the model), with the note of the X; an empty strip keeps it; a list with nothing to tidy comes back to the letter: {the filled strip's mark; its note of the X; the empty strip's mark; as it is}" \
        [list [dict exists [lindex $tidy 0] yemptied] [dict exists [lindex $tidy 0] xemptied] [dict exists [lindex $tidy 1] yemptied] \
              [expr {[pcall wviewer::emptied_note_tidy [list $T $M $E]] eq [list $T $M $E]}]] {0 0 1 1}
    set rec [dict create cur [dict create x1 0 x2 1e-8 y1 0 y2 1]]
    set vd [dict create open 1 sharedx 0 graphs [list $T [dict replace $M xemptied {0 1e-8}]]]
    set off [pcall wviewer::state_note_off $vd]
    check "H2279-A5 nobody sees the mark (wviewer::seen_of: a step of u that differs by the mark alone shows nothing new), and A SAVED STATE KEEPS IT, where the note of the X is taken off: {the two pictures are one; the state's emptied strip: the mark; its note of the X}" \
        [list [expr {[pcall wviewer::seen_of [list $T $M] [list $rec $rec]] eq [pcall wviewer::seen_of [list $T $E] [list $rec $rec]]}] \
              [dict exists [lindex [dict get $off graphs] 1] yemptied] [dict exists [lindex [dict get $off graphs] 1] xemptied]] {1 1 0}
    set src [hf_slurp [file join $repo src wave_viewer.tcl]]
    set at [hf_code $src wviewer::add_trace]
    set dr [hf_code $src wviewer::display_raw]
    check "H2279-A6 where the viewer's code asks them: the delete marks once, for the strips it emptied; wviewer::add_trace asks the rule once, for a strip that held no waveform, before the model is written; wviewer::display_raw the same for its first strip; and no other proc of the viewer asks it (a move, a split, a paste are no plot): {the delete; add_trace; before its write; display_raw; before its write; procs that ask the rule}" \
        [list [regexp -all {wviewer::emptied_mark_y \$out \[wviewer::emptied_by_delete \$gs \$out \$delg\]} [hf_code $src wviewer::delete_items]] \
              [regexp -all {if \{\$fresh\} \{ set G \[wviewer::emptied_fit_y \$G\] \}} $at] \
              [expr {[string first {wviewer::emptied_fit_y} $at] >= 0 && [string first {wviewer::emptied_fit_y} $at] < [string first {wviewer::set_graphs $token [lreplace $gs $gi $gi $G]} $at]}] \
              [regexp -all {if \{!\[llength \$trs\]\} \{ set G \[wviewer::emptied_fit_y \$G\] \}} $dr] \
              [expr {[string first {wviewer::emptied_fit_y} $dr] >= 0 && [string first {wviewer::emptied_fit_y} $dr] < [string first {wviewer::set_graphs $token [lreplace $gs 0 0 $G]} $dr]}] \
              [lsort [lmap p [info procs ::wviewer::*] {expr {[string first {wviewer::emptied_fit_y} [hf_nocomment [info body $p]]] >= 0 ? [namespace tail $p] : [continue]}}]]] \
        [list 1 1 1 1 1 {add_trace display_raw}]
    # the repair pass (ruling Y2): the one proc that gives a strip a delete
    # emptied the X of its sub-window under Shared X, and where it is asked
    set rg [hf_code $src wviewer::regenerate]
    set ft [hf_code $src wviewer::fit]
    set noS [dict create sharedx 0 graphs [list $T $M $T]]
    check "H2279-A7 UNDER SHARED X (wviewer::emptied_shared_x): with Shared X off the proc answers no strip and asks the engine nothing; the rebuild asks it once, after the strips were fitted and before what each axis shows is read back; Fit asks it once, for its target sub-window, after its own fit; and no other proc of the viewer asks it: {Shared X off; in the rebuild; before the read-back; in Fit; after its fit; procs that ask it}" \
        [list [pcall wviewer::emptied_shared_x $noS] \
              [regexp -all {catch \{wviewer::emptied_shared_x \$lay\}} $rg] \
              [expr {[string first {wviewer::emptied_shared_x $lay} $rg] >= 0 && [string first {wviewer::emptied_shared_x $lay} $rg] < [string first {set lefts_ [wviewer::rect_axes [llength $gs]]} $rg] && [string first {wviewer::emptied_shared_x $lay} $rg] > [string last {fullyzoom} $rg]}] \
              [regexp -all {wviewer::emptied_shared_x \[wviewer::layout_for \$token\] \[list \$fswf_ \$fswl_\]} $ft] \
              [expr {[string first {wviewer::emptied_shared_x} $ft] > [string first {xschem setprop -fast rect 2 $gi_ fullyzoom} $ft]}] \
              [lsort [lmap p [info procs ::wviewer::*] {expr {[string first {wviewer::emptied_shared_x} [hf_nocomment [info body $p]]] >= 0 ? [namespace tail $p] : [continue]}}]]] \
        [list {} 1 1 1 1 {fit regenerate}]
    # the repair pass (ruling Y6, from the user's answer of 2026-12-13 on the
    # decisions page): a MOVE that takes a strip's last waveform marks it, as a
    # delete does. Every move of the viewer passes wviewer::move_trace_in_graphs
    proc hf_T {nm} { dict create expr $nm name $nm vec $nm color 4 }
    set S2 [dict create traces [list [hf_T a] [hf_T b]] logx 0 logy 0 x1 0 x2 1 y1 0 y2 1]
    set S1 [dict create traces [list [hf_T c]] logx 0 logy 0 x1 0 x2 1 y1 0 y2 1]
    set mk {gs {lmap G $gs {dict exists $G yemptied}}}
    set last [pcall wviewer::move_trace_in_graphs [list $S2 $S1 $S1] 1 0 0]
    set oneof [pcall wviewer::move_trace_in_graphs [list $S2 $S1 $S1] 0 0 1]
    set both [pcall wviewer::move_traces_in_graphs [list $S2 $S1 $S1] {{0 0} {0 1}} 2]
    set onto [pcall wviewer::move_trace_in_graphs [list $S2 [dict replace $E yemptied 1] $S1] 2 0 1]
    set split [pcall wviewer::split_graph_in_graphs [list $S2 $S1] 0]
    check "H2279-A8 A MOVE THAT TAKES A STRIP'S LAST WAVEFORM MARKS IT (wviewer::move_trace_in_graphs, which every move of the viewer passes): the strip that lost its one waveform is marked and keeps the Y it held; a strip that still holds a waveform after the move is not; both waveforms of a strip moved at once (wviewer::move_traces_in_graphs) mark it; a waveform moved ONTO a marked strip leaves its own strip marked and the strip it lands on holds a waveform; a split marks none (the strip it splits keeps its first waveform): {marks after the last one moved; the Y it holds; marks after one of two moved; marks after both moved; moved onto a marked strip: waveforms a strip, marks; a split: waveforms a strip, marks}" \
        [list [apply $mk $last] [list [wviewer::dget [lindex $last 1] y1 -] [wviewer::dget [lindex $last 1] y2 -]] [apply $mk $oneof] [apply $mk $both] \
              [lmap G $onto {llength [wviewer::dget $G traces {}]}] [lrange [apply $mk $onto] 0 0] [lindex [apply $mk $onto] 2] \
              [lmap G $split {llength [wviewer::dget $G traces {}]}] [apply $mk $split]] \
        [list {0 1 0} {0 1} {0 0 0} {1 0 0} {2 1 0} 0 1 {1 1 1} {0 0 0}]
    check "H2279-A9 where the viewer's code writes the mark: the delete's proc and the one proc every move passes, and no other: {procs that write it}" \
        [lsort [lmap p [info procs ::wviewer::*] {expr {[regexp {dict replace \$[A-Za-z]+ yemptied 1} [hf_nocomment [info body $p]]] ? [namespace tail $p] : [continue]}}]] \
        {emptied_mark_y move_trace_in_graphs}
    # the last pass (ruling L6; COMMON point 117): ms_session of wave_xy_lib.tcl
    # empties a folder it names from ::scratch and its `sub`. With ::scratch
    # empty that folder was `sub` under the working directory (the tree's root
    # under run_suites.sh); an absolute `sub`, or one with `..`, named a folder
    # outside the scratch. Each refused state is called here with a name that
    # exists nowhere, and while the row runs `file delete`, `file mkdir` and
    # `file rename` are answered by an error that says the proc REACHED them,
    # so a guard that fails removes and makes nothing and the row says which
    # path it would have touched.
    set nm hf2279_no_such_[pid]
    set keepscratch $::scratch
    rename ::file ::hf_file_real
    proc ::file {args} {
        if {[lindex $args 0] in {delete mkdir rename}} { error "REACHED file [lindex $args 0] [lindex $args end]" }
        return [uplevel 1 [linsert $args 0 ::hf_file_real]]
    }
    set got {}
    foreach {state scr sub} [list {scratch empty} {} $nm {an absolute name} $keepscratch /$nm/x {a name with ..} $keepscratch ../$nm] {
        set ::scratch $scr
        set c [catch {ms_session $sub tbhf} e]
        lappend got [list $c [string match {ms_session: refused*} $e] [string match *REACHED* $e]]
    }
    set ::scratch $keepscratch
    rename ::file {} ; rename ::hf_file_real ::file
    check "H2279-A10 THE TEST LIBRARY'S OWN DELETE IS GUARDED (ms_session of wave_xy_lib.tcl; COMMON point 117): called with ::scratch empty, with an absolute name and with a name that climbs out by .., each time with a name that exists nowhere, it answers an error that begins `ms_session: refused` and reaches no delete, no mkdir and no rename; the scratch folder is the suite's again and nothing by that name exists: {a state: an error, it names the refusal, a delete or mkdir was reached; the scratch as it was; the three names exist}" \
        [list $got [expr {$::scratch eq $keepscratch}] [list [file exists $nm] [file exists /$nm] [file exists [file join $keepscratch .. $nm]]]] \
        [list {{1 1 0} {1 1 0} {1 1 0}} 1 {0 0 0}]
}

if {!$GUI} {
    puts "skip: H2279-D, H2279-E, H2279-T, H2279-K, H2279-S, H2279-M and H2279-U need a display (the real viewer, a real right-button box and real keys)"
    puts "skip: H2279-L rows need a display and the session log (--logdir)"
    ms_end
}

## four plain strips over the transient: {v(a)} {v(b) v(a)} {v(b)} {v(a)}; the
## fixture's run is 10 ns long and 1 V high; the history starts there
proc hf_base {sub} {
    set key [ms_session $sub tbhf]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw tran
    pcall wviewer::add_trace $key 0 v(a)
    foreach i {1 2 3} { pcall wviewer::add_graph $key }
    pcall wviewer::add_trace $key 1 v(b)
    pcall wviewer::add_trace $key 1 v(a)
    pcall wviewer::add_trace $key 2 v(b)
    pcall wviewer::add_trace $key 3 v(a)
    update
    pcall wviewer::clear_history $key
    return $key
}
## the same four strips over the AC result, every waveform in dB (the strips
## read in dB): the ground of the rows that plot a waveform WITH a unit
proc hf_base_ac {sub} {
    set key [ms_session $sub tbhf]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw ac
    pcall wviewer::add_trace $key 0 {v(a) db20()}
    foreach i {1 2 3} { pcall wviewer::add_graph $key }
    pcall wviewer::add_trace $key 1 {v(b) db20()}
    pcall wviewer::add_trace $key 1 {v(a) db20()}
    pcall wviewer::add_trace $key 2 {v(b) db20()}
    pcall wviewer::add_trace $key 3 {v(a) db20()}
    update
    pcall wviewer::clear_history $key
    return $key
}
## a session whose setup plots two outputs, run and plotted: in multi-plot
## mode two strips, v(b) and v(a); in single-plot mode one strip that holds
## both; the history starts there
proc hf_run_base {sub {mode multi}} {
    set key [ms_session $sub tbhf {{name A expr v(a) save 1 plot 1} {name B expr v(b) save 1 plot 1}}]
    ms_both $::ms_raw 1.0
    ms_finished $key
    ms_ready $key
    if {$mode eq {multi}} {
        pcall wviewer::set_plot_mode multi $key
        file mtime $::ms_raw [expr {[file mtime $::ms_raw] + 5}]
        ms_finished $key
    }
    update
    pcall wviewer::clear_history $key
    return $key
}
## the next run of that session, `amp` volts high, ends well and is plotted
set ::hf_bump 5
proc hf_run {key amp} {
    ms_both $::ms_raw $amp
    incr ::hf_bump 5
    file mtime $::ms_raw [expr {[clock seconds] + $::hf_bump}]
    ms_finished $key
    update
}
proc hf_hist {key} { return [pcall wviewer::history_depth $key] }
## a state's viewer dict as a build before this issue wrote it: the mark out of
## every strip, the flat strips and each tab's
proc hf_unmark {vd} {
    if {[catch {dict size $vd}]} { return $vd }
    if {[dict exists $vd graphs]} { dict set vd graphs [lmap G [dict get $vd graphs] {dict remove $G yemptied}] }
    if {[dict exists $vd tabs]} {
        set tabs {}
        foreach t [dict get $vd tabs] {
            if {![catch {dict size $t}] && [dict exists $t layout] && [dict exists [dict get $t layout] graphs]} {
                set lay [dict get $t layout]
                dict set lay graphs [lmap G [dict get $lay graphs] {dict remove $G yemptied}]
                dict set t layout $lay
            }
            lappend tabs $t
        }
        dict set vd tabs $tabs
    }
    return $vd
}
proc hf_marks {key} { return [lmap G [ms_gs $key] {dict exists $G yemptied}] }
proc hf_counts {key} { return [lmap t [ms_trs $key] {llength $t}] }
## what the row reads of strip gi: the Y window drawn, the Y the model stores, the mark
proc hf_y {key gi} { return [list [ms_y $key $gi] [ms_ystored $key $gi] [dict exists [lindex [ms_gs $key] $gi] yemptied]] }
## a key on the plot, the pointer over strip gi, the keyboard there first
proc hf_key {key sym {gi 0}} {
    lassign [ms_inpix $key $gi] px py
    if {![ms_focus $key]} { return NOFOCUS }
    ms_ev $key <Motion> -x $px -y $py -state 0
    ms_ev $key <KeyPress-$sym> -x $px -y $py
    ms_ev $key <KeyRelease-$sym> -x $px -y $py
    ms_ctx $key
    return ok
}
## the doors: each plots a waveform five times as high as the old window onto
## strip `gi` of the viewer `key` and answers what the door answered
proc hf_door {door key gi {ex {v(a) 5 *}}} {
    set r {}
    switch -- $door {
        seam { set r [pcall wviewer::add_trace $key $gi $ex big] }
        form {
            set w [pcall wviewer::add_trace_dialog $key]
            update
            if {![winfo exists $w]} { return "NO FORM: $w" }
            $w.graph set $gi
            catch {event generate $w.graph <<ComboboxSelected>>}
            update
            $w.expr delete 0 end
            $w.expr insert 0 $ex
            update
            $w.btns.proceed invoke
            update
            set r [expr {[winfo exists $w] ? "STILL UP: [pcall $w.err cget -text]" : {}}]
        }
        signals {
            pcall wviewer::set_target_strip $gi $key
            set r [pcall wviewer::plot_signals $key [list $ex]]
        }
        calc {
            pcall wviewer::set_target_strip $gi $key
            set r [pcall calc::plot_rpn $key $ex append]
        }
        direct {
            # a Direct Plot from the schematic: the net's waveform of a run five times as high
            ms_both $::ms_raw 5.0
            incr ::hf_bump 5
            file mtime $::ms_raw [expr {[clock seconds] + $::hf_bump}]
            pcall wviewer::set_target_strip $gi $key
            set r [pcall ase::ui::dp_finish $key [list v(a)]]
        }
    }
    update
    return $r
}

group H2279-D {
    foreach {id door what} {
        D1 seam    {the command wviewer::add_trace (the one door every plot passes)}
        D2 form    {Graph > Add Trace..., the expression typed, OK}
        D3 signals {wviewer::plot_signals with the emptied strip as the strip plots go to (the line the signal browser and a replay give)}
    } {
        set key [hf_base d$id]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set e [list [hf_counts $key] [hf_y $key 2]]
        set r [hf_door $door $key 2]
        check "H2279-$id A PLOT ONTO THE STRIP A DELETE EMPTIED FITS ITS Y, $what: the third strip emptied at Y 0 to 1, a waveform five times as high plotted onto it: it reads 0 to 5 and stores no Y (before: 0 to 1, the window of the curve that left, and four fifths of the new one out of sight): {the emptied strip before the plot: waveforms a strip, then its Y drawn, stored, the mark; the door's answer; after the plot: waveforms; Y drawn, stored, the mark}" \
            [list $e $r [hf_counts $key] [hf_y $key 2]] \
            [list {{1 2 0 1} {{0 1} {0 1} 1}} {} {1 2 1 1} {{0 5} {{} {}} 0}]
        check "H2279-$id ...and the other strips are as they were: {Y drawn}" [list [ms_y $key 0] [ms_y $key 1] [ms_y $key 3]] {{0 1} {0 1} {0 1}}
        ms_done $key
    }
    # the Calculator's plot and a Direct Plot from the schematic: both hand
    # their waveform to wviewer::plot_signals
    foreach {id door what} {
        D4 calc   {the Calculator's plot (calc::plot_rpn, Append)}
        D5 direct {a Direct Plot of a net after a run five times as high (ase::ui::dp_finish)}
    } {
        set key [hf_base d$id]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        set r [hf_door $door $key 2]
        check "H2279-$id ...$what onto the emptied strip: fitted, 0 to 5, nothing stored: {waveforms a strip; Y drawn, stored, the mark}" \
            [list [hf_counts $key] [hf_y $key 2]] [list {1 2 1 1} {{0 5} {{} {}} 0}]
        ms_done $key
    }
    # ASE-L's plot of a finished run, multi-plot mode: one strip an output
    set key [hf_run_base d6]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    set e [list [ms_trs $key] [hf_y $key 1]]
    hf_run $key 5.0
    check "H2279-D6 ASE-L'S PLOT OF A FINISHED RUN, one strip an output: the second strip's waveform deleted, the next run five times as high: its plot fills the strip again and the strip is fitted, 0 to 5, like the first (before: 0 to 1 beside a first strip on 0 to 5): {before the run: waveforms; the emptied strip's Y drawn, stored, the mark; after: waveforms; the first strip's Y; the second's Y drawn, stored, the mark}" \
        [list $e [ms_trs $key] [ms_y $key 0] [hf_y $key 1]] \
        [list [list {v(b) {}} {{0 1} {0 1} 1}] {v(b) v(a)} {0 5} {{0 5} {{} {}} 0}]
    ms_done $key
    # ...and single-plot mode: the run's one strip, both its waveforms deleted
    set key [hf_run_base d7 single]
    set t0 [ms_trs $key]
    pcall wviewer::delete_items {} {{0 0} {0 1}} {} $key
    update
    set e [list [hf_counts $key] [hf_y $key 0]]
    hf_run $key 5.0
    check "H2279-D7 ...and in single-plot mode: the run's one strip, both its waveforms deleted, the next run five times as high: the strip is fitted, 0 to 5 (before: 0 to 1): {the strip before the delete; emptied: waveforms, Y drawn, stored, the mark; after the run: waveforms; Y drawn, stored, the mark}" \
        [list $t0 $e [hf_counts $key] [hf_y $key 0]] \
        [list {{v(a) v(b)}} {0 {{0 1} {0 1} 1}} 2 {{0 5} {{} {}} 0}]
    ms_done $key
    # the command wviewer::display_raw (no menu of the product calls it): a
    # node of a results file onto the first strip
    set key [hf_base d8]
    pcall wviewer::delete_items {} {{0 0}} {} $key
    update
    set five [file join [file dirname $::ms_raw] five.raw]
    ms_tran $five 10e-9 5.0
    set r [pcall wviewer::display_raw $key $five tran v(a)]
    update
    check "H2279-D8 ...and the command wviewer::display_raw, a node of a file five times as high onto the first strip, emptied by a delete: fitted, 0 to 5 (before: 0 to 1): {the answer; waveforms a strip; Y drawn, stored, the mark}" \
        [list $r [hf_counts $key] [hf_y $key 0]] [list 1 {1 2 1 1} {{0 5} {{} {}} 0}]
    check "H2279-D no background error" $::ms_bg {}
    ms_done $key
}

group H2279-E {
    # WHILE THE STRIP IS EMPTY it goes on showing what it showed (a zoom first,
    # so that the window is not the one a strip is born with)
    set key [hf_base e1]
    ms_b3box $key 2
    set x0 [ms_x $key 2]
    set y0 [ms_y $key 2]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    check "H2279-E1 WHILE THE STRIP IS EMPTY IT GOES ON SHOWING WHAT IT SHOWED, as before this issue: a right-button box drawn in the third strip, then its waveform deleted: the strip stays on the box in X and in Y, and it is marked: {a zoom was made; X as before the delete; Y as before the delete; the mark; waveforms a strip}" \
        [list [expr {$x0 ne {0 1e-08} && $y0 ne {0 1}}] [expr {[ms_x $key 2] eq $x0}] [expr {[ms_y $key 2] eq $y0}] [dict exists [lindex [ms_gs $key] 2] yemptied] [hf_counts $key]] \
        {1 1 1 1 {1 2 0 1}}
    set r [hf_door seam $key 2]
    set xa [ms_x $key 2]
    check "H2279-E2 ...and the plot onto it gives the zoomed Y up too: the waveform five times as high is fitted over the X window the strips show (the box), and the X stays on the box: {the answer; X still the box; the Y is no longer the box's; nothing stored; the Y drawn holds the curve: it spans more than 1}" \
        [list $r [expr {$xa eq $x0}] [expr {[ms_y $key 2] ne $y0}] [ms_ystored $key 2] [expr {[lindex [ms_y $key 2] 1] - [lindex [ms_y $key 2] 0] > 1.0}]] \
        [list {} 1 1 {{} {}} 1]
    ms_done $key
    # TURNED BY THE REPAIR PASS (ruling Y1): a Y range typed in Graph > Axes...
    # before the delete is given up by the plot that fills the strip, as any
    # window the strip held (until then: kept by a plot without a unit)
    set key [hf_base e3]
    set a [ms_axes $key 2 {y1 0 y2 0.5}]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set ye [hf_y $key 2]
    set r [hf_door seam $key 2]
    check "H2279-E3 A Y RANGE YOU TYPED IS GIVEN UP TOO: 0 to 0.5 typed for the third strip in Graph > Axes..., its waveform deleted (the empty strip goes on showing 0 to 0.5), a waveform five times as high plotted onto it: the strip is fitted, 0 to 5, stores no Y and is no longer a strip with a typed range (until the repair pass: 0 to 0.5, nine tenths of the new waveform out of sight): {Axes; while empty: Y drawn, stored, the mark; the plot's answer; waveforms; Y drawn, stored, the mark; the typed word}" \
        [list $a $ye $r [hf_counts $key] [hf_y $key 2] [dict exists [lindex [ms_gs $key] 2] ytyped]] [list ok {{0 0.5} {0 0.5} 1} {} {1 2 1 1} {{0 5} {{} {}} 0} 0]
    ms_done $key
    # CONTROL: a waveform MOVED onto the emptied strip is no plot: as before
    set key [hf_base e4]
    pcall wviewer::add_trace $key 3 {v(a) 5 *} big
    update
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    set r [pcall wviewer::move_trace 3 1 2 $key]
    update
    check "H2279-E4 CONTROL, A WAVEFORM MOVED ONTO THE EMPTIED STRIP IS NO PLOT and is not asked the rule (the move and the split are other points of issue 1945, not built here): the waveform five times as high, moved from the fourth strip onto the emptied third, lands as it landed before this issue (the move answers the waveform's place in the strip; the strip reads 0 to 5 on both codes), and the mark is gone with the waveform's arrival: {the move's answer; waveforms a strip; Y drawn; the mark}" \
        [list $r [hf_counts $key] [ms_y $key 2] [dict exists [lindex [ms_gs $key] 2] yemptied]] [list 0 {1 2 1 1} {0 5} 0]
    ms_done $key
    # CONTROL: a strip in dB was fitted already
    set key [ms_session e5 tbhf]
    ms_both $::ms_raw 1.0
    pcall wviewer::open $key
    ms_ready $key
    pcall wviewer::attach_raw $key $::ms_raw ac
    pcall wviewer::add_trace $key 0 {v(a) db20()}
    pcall wviewer::add_graph $key
    pcall wviewer::add_trace $key 1 {v(b) db20()}
    update
    pcall wviewer::clear_history $key
    set yb [ms_y $key 1]
    ms_b3box $key 1 150 10
    set yz [ms_y $key 1]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    set r [pcall wviewer::add_trace $key 1 {v(b) db20()}]
    update
    check "H2279-E5 CONTROL, A STRIP IN dB WAS FITTED ALREADY and is as before: a box drawn in the second strip, its waveform deleted, the same waveform plotted onto it again: the strip reads in dB, stores no Y and does not show the box's Y: {the box changed the Y; the plot's answer; the unit; Y stored; the Y is not the box's; the mark}" \
        [list [expr {$yz ne $yb}] $r [wviewer::dget [lindex [ms_gs $key] 1] yunit -] [ms_ystored $key 1] [expr {[ms_y $key 1] ne $yz}] [dict exists [lindex [ms_gs $key] 1] yemptied]] \
        [list 1 {} dB {{} {}} 1 0]
    ms_done $key
    # A SAVED STATE: the strip emptied before Save State is fitted by the
    # first plot after Load State. The state is saved as Session > Save State
    # does it, the FILE on disk is read, the window and the session are closed
    # and the session is opened again from that file
    set key [hf_base e6]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    pcall ase::ui::viewer_snapshot $key
    pcall ase::session_save $key
    set sf [file join [file dirname $::ms_raw] s.state]
    set txt [hf_slurp $sf]
    pcall wviewer::close $key
    update
    pcall ase::session_close $key
    pcall ase::session_open $key $sf
    set rr [pcall ase::ui::viewer_restore $key]
    ms_ready $key
    update
    set e [list [hf_counts $key] [ms_x $key 2] [hf_y $key 2]]
    set r [hf_door seam $key 2]
    check "H2279-E6 A SAVED STATE: the third strip emptied, the state saved as Session > Save State does it, the Waveforms window and the session closed, the session opened again from the file: the file holds the mark of the one emptied strip (and no note of its X), the empty strip shows what it showed, and the first plot onto it fits it, 0 to 5 (before: no mark, and 0 to 1 after the plot): {the file: the mark, the note of the X; the restore's answer; after the load: waveforms; the emptied strip's X; its Y drawn, stored, the mark; the plot's answer; after the plot: Y drawn, stored, the mark}" \
        [list [list [regexp -all yemptied $txt] [regexp -all xemptied $txt]] $rr $e $r [hf_y $key 2]] [list {1 0} 1 {{1 2 0 1} {0 1e-08} {{0 1} {0 1} 1}} {} {{0 5} {{} {}} 0}]
    ms_done $key
    # CONTROL (a Limit): a state saved BEFORE this issue holds the emptied
    # strip with its Y window and no mark: the saved dict is handed back with
    # the key taken out of every strip, as the older build wrote it
    set key [hf_base e7]
    pcall wviewer::delete_items {} {{2 0}} {} $key
    update
    pcall ase::ui::viewer_snapshot $key
    set st [ase::session_state $key]
    pcall ase::session_update $key [dict replace $st viewer [hf_unmark [ase::state_get $st viewer]]]
    pcall wviewer::close $key
    update
    set rr [pcall ase::ui::viewer_restore $key]
    ms_ready $key
    update
    set e [list [hf_counts $key] [hf_y $key 2]]
    set r [hf_door seam $key 2]
    check "H2279-E7 CONTROL, A STATE SAVED BEFORE THIS ISSUE (its emptied strip holds the Y window and no mark) reads as it did: loaded, the empty strip shows 0 to 1, and a plot without a unit onto it keeps that window, as before this issue (the issue's Limits): {after the load: waveforms; the emptied strip's Y drawn, stored, the mark; the plot's answer; after the plot: Y drawn, stored, the mark}" \
        [list $e $r [hf_y $key 2]] [list {{1 2 0 1} {{0 1} {0 1} 0}} {} {{0 1} {0 1} 0}]
    check "H2279-E no background error" $::ms_bg {}
    ms_done $key
}

## ONE RULE (the driver's ruling Y1 on the second reading): the plot that fills
## a strip a delete emptied fits its Y whatever stood on the strip: a Y range
## typed before the delete, one typed on the empty strip, a box drawn in the
## empty strip; with a unit or without; here at two doors each.
## T9 TO T12 (the box) ARE CONTROLS OF THAT RULING: they were green on the
## copy before it was built, because the plot onto a marked strip gave a box
## up already (a box is not stored; the mark makes the plot fit). They guard
## that the one rule holds for a box too: the X stays on the box and the Y
## frames the part of the waveform over it. Their one red is on the code
## before the item (the binary of the tree before part 2), where the plot
## kept the Y the delete held.
group H2279-T {
    set n 0
    foreach {st stwhat} {
        before {a Y range 0 to 0.5 typed in Graph > Axes... BEFORE the delete}
        after  {a Y range 0 to 0.5 typed in Graph > Axes... on the EMPTY strip, after the delete}
        box    {a right-button box drawn in the EMPTY strip, after the delete}
    } {
        foreach {door dwhat} {seam {the command wviewer::add_trace} form {Graph > Add Trace...}} {
            foreach {un ex uwhat} {plain {v(a) 5 *} {a waveform without a unit, five times as high} db {v(b) db20()} {a waveform in dB (the AC result, every strip in dB)}} {
                incr n
                set key [expr {$un eq {db} ? [hf_base_ac t$n] : [hf_base t$n]}]
                set a ok
                if {$st eq {before}} { set a [ms_axes $key 2 {y1 0 y2 0.5}] }
                pcall wviewer::delete_items {} {{2 0}} {} $key
                update
                set x0 [ms_x $key 2]
                set y0 [ms_y $key 2]
                if {$st eq {after}} { set a [ms_axes $key 2 {y1 0 y2 0.5}] }
                if {$st eq {box}} { ms_b3box $key 2 150 10 }
                update
                set xe [ms_x $key 2]
                set ye [ms_y $key 2]
                set me [dict exists [lindex [ms_gs $key] 2] yemptied]
                # while empty the strip shows what it was given: the typed range, or the box
                set shown [expr {$st eq {box} ? ($ye ne $y0 && $xe ne $x0) : ($ye eq {0 0.5})}]
                set r [hf_door $door $key 2 $ex]
                set G [lindex [ms_gs $key] 2]
                set ya [ms_y $key 2]
                if {$un eq {db}} {
                    set fit [list [wviewer::dget $G yunit -] [expr {$ya ne $ye}]]
                    set want {dB 1}
                    set say "the strip reads in dB and its Y is not the one it was given"
                } elseif {$st eq {box}} {
                    # THE FIT UNDER A ZOOMED X: the engine fits the samples the X
                    # shown holds, so the window frames the curve's part over that X
                    # to within the step between two samples; the piece between an
                    # edge of the X window and the nearest sample inside can lie
                    # outside it (older, every automatic strip; not cured here)
                    lassign [ms_x $key 2] xa xb
                    set lo [expr {5.0 * $xa / 1e-8}]
                    set hi [expr {5.0 * $xb / 1e-8}]
                    set fit [list [expr {[ms_x $key 2] eq $xe}] [expr {abs([lindex $ya 0] - $lo) < 0.2 && abs([lindex $ya 1] - $hi) < 0.2}]]
                    set want {1 1}
                    set say "the X stays on the box and the Y window frames the part of the waveform over that X (its ends there, 5 V times the X over 10 ns, to within 0.2)"
                } else {
                    set fit [list [ms_x $key 2] $ya]
                    set want {{0 1e-08} {0 5}}
                    set say "the strip reads the whole waveform, X 0 to 10 ns and Y 0 to 5"
                }
                check "H2279-T$n ONE RULE, WHATEVER STOOD ON THE STRIP: $stwhat, then $uwhat plotted by $dwhat: while empty the strip showed what it was given and was marked; the plot fits it: $say; nothing is stored, the mark and the typed word are gone: {Axes or box; shown while empty; the mark then; the door's answer; waveforms; the fit; Y stored; the mark; the typed word}" \
                    [list $a $shown $me $r [hf_counts $key] $fit [ms_ystored $key 2] [dict exists $G yemptied] [dict exists $G ytyped]] \
                    [list ok 1 1 {} {1 2 1 1} $want {{} {}} 0 0]
                ms_done $key
            }
        }
    }
    # WHAT MUST NOT CHANGE: a strip no delete emptied keeps a typed range
    set key [hf_base t13]
    pcall wviewer::add_graph $key
    update
    set a [ms_axes $key 4 {y1 0 y2 0.5}]
    set r [hf_door seam $key 4]
    set a2 [ms_axes $key 0 {y1 0 y2 0.5}]
    set r2 [hf_door seam $key 0]
    check "H2279-T13 CONTROL, A STRIP NO DELETE EMPTIED KEEPS A Y RANGE YOU TYPED, as before: a strip Graph > Add Graph made and never filled, 0 to 0.5 typed, a waveform five times as high plotted onto it: 0 to 0.5; and a strip that holds a waveform, 0 to 0.5 typed, a second waveform plotted onto it: 0 to 0.5: {Axes; the plot; the new strip's Y drawn, stored, the mark; Axes; the plot; the first strip's Y drawn, stored, the mark}" \
        [list $a $r [hf_y $key 4] $a2 $r2 [hf_y $key 0]] [list ok {} {{0 0.5} {0 0.5} 0} ok {} {{0 0.5} {0 0.5} 0}]
    check "H2279-T no background error" $::ms_bg {}
    ms_done $key
}

group H2279-K {
    # one key further on, after a run's plot filled the emptied strip
    set key [hf_run_base k1]
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    hf_run $key 5.0
    set h0 [hf_hist $key]
    set u [ms_keyu $key]
    set s1 [list [hf_counts $key] [ms_x $key 1] [dict exists [lindex [ms_gs $key] 1] yemptied] [hf_hist $key]]
    set U [ms_keyU $key]
    set s2 [list [hf_counts $key] [hf_y $key 1] [hf_hist $key]]
    check "H2279-K1 ONE KEY FURTHER ON: u after the run's plot takes the plot back, the strip is empty again on the X it showed and is still a strip a delete emptied; U gives the plot back, fitted, 0 to 5: {steps before; u; then: waveforms, the strip's X, the mark, steps; U; then: waveforms, Y drawn, stored, the mark, steps}" \
        [list $h0 $u $s1 $U $s2] [list {2 0} ok {{1 0} {0 1e-08} 1 {1 1}} ok {{1 1} {{0 5} {{} {}} 0} {2 0}}]
    # K2 IS A CONTROL: green on the code before the item too (f fits a strip
    # whatever it stored, there as here). It guards that the plot's fit and
    # the keys after it store nothing: the next run is fitted in both strips
    set f [hf_key $key f 0]
    set s3 [list [ms_y $key 0] [ms_y $key 1]]
    set c [ms_ctrlr $key]
    set s4 [list [ms_y $key 0] [ms_y $key 1]]
    hf_run $key 1.0
    check "H2279-K2 ...f and Ctrl-R leave both strips fitted, and THE NEXT RUN, 1 V high again, is fitted in both strips too: nothing was stored by the fit: {f; Y drawn of both; Ctrl-R; Y drawn; after the next run: waveforms; Y drawn of both; Y stored of both}" \
        [list $f $s3 $c $s4 [ms_trs $key] [list [ms_y $key 0] [ms_y $key 1]] [list [ms_ystored $key 0] [ms_ystored $key 1]]] \
        [list ok {{0 5} {0 5}} ok {{0 5} {0 5}} {v(b) v(a)} {{0 1} {0 1}} {{{} {}} {{} {}}}]
    # the strip emptied a second time, then plotted again
    pcall wviewer::delete_items {} {{1 0}} {} $key
    update
    set e [hf_y $key 1]
    hf_run $key 5.0
    check "H2279-K3 ...the same strip emptied a second time and filled by the next run, five times as high: marked again at the delete, fitted again by the plot: {emptied: Y drawn, stored, the mark; after the run: Y drawn, stored, the mark}" \
        [list $e [hf_y $key 1]] [list {{0 1} {0 1} 1} {{0 5} {{} {}} 0}]
    check "H2279-K no background error" $::ms_bg {}
    ms_done $key
}

## the doors of the rows under Shared X, each on one strip or on the window
proc hf_step {key d} {
    switch -glob -- $d {
        shon  { ms_shared $key 1 ; return on }
        shoff { ms_shared $key 0 ; return off }
        uu    { return [hf_key $key u 0] }
        UU    { return [hf_key $key U 0] }
        del?  { pcall wviewer::delete_items {} [list [list [string index $d 3] 0]] {} $key ; update ; return del }
        dall  { pcall wviewer::delete_items {} {{0 0} {1 0} {1 1} {2 0} {3 0}} {} $key ; update ; return del }
        box?  { ms_b3box $key [string index $d 3] 150 10 ; return box }
        pan?  { return [hf_key $key Right [string index $d 3]] }
        f?    { return [hf_key $key f [string index $d 1]] }
        res   { set r [pcall wviewer::rawbar_load $key $::ms_raw] ; update ; return $r }
        ctrlr {
            # a longer run of the same session, 20 ns, read with Ctrl-R
            ms_tran $::ms_raw 20e-9 1.0
            incr ::hf_bump 60
            file mtime $::ms_raw [expr {[clock seconds] + $::hf_bump}]
            set r [ms_ctrlr $key] ; update ; return $r
        }
        ac    { return [ms_select $key ac] }
        tran  { return [ms_select $key tran] }
        own2  {
            # the third strip ALONE stores an X (the state a saved state of
            # before the repair pass, or Shared X ticked after a results-bar
            # door, can hold): written into the model
            set gs [ms_gs $key]
            lset gs 2 [dict replace [lindex $gs 2] x1 5e-10 x2 1.05e-8]
            pcall wviewer::set_graphs $key $gs
            return written
        }
        plot? { set r [pcall wviewer::add_trace $key [string index $d 4] {v(a) 5 *} big] ; update ; return $r }
        mv??? { set r [pcall wviewer::move_trace [string index $d 2] [string index $d 3] [string index $d 4] $key] ; update ; return $r }
    }
}
## the doors of `steps` one after another; answers the X windows the strips
## show after EACH door, each window once (one element: every strip on one X)
proc hf_road {key steps} {
    set o {}
    foreach d $steps { hf_step $key $d ; update ; lappend o [lsort -unique [ms_xs $key]] }
    return $o
}
proc hf_sto {key} { set o {} ; set i -1 ; foreach G [ms_gs $key] { incr i ; lappend o [ms_stored $key $i] } ; return $o }

## UNDER SHARED X A STRIP A DELETE EMPTIED READS THE X THE OTHER STRIPS OF ITS
## SUB-WINDOW READ, AT EVERY DOOR (the repair pass; the driver's ruling Y2 on
## the second reading; the second reader's table of doors is the acceptance).
## Until then a zoom and a pan took the emptied strip with the others, f and a
## longer run read with Ctrl-R left it behind, and where it alone stored an X
## the results bar and a saved state drew it on 0 to 10u.
group H2279-S {
    set run {0 1e-08}
    set long {0 2e-08}
    set dflt {0 1e-05}
    set key [hf_base s1]
    hf_road $key {shon del2 box0}
    set xz [ms_xs $key]
    set f [hf_step $key f0]
    set xf [ms_xs $key]
    set sf [list [ms_stored $key 2] [ms_y $key 2] [dict exists [lindex [ms_gs $key] 2] yemptied]]
    set p [hf_step $key pan0]
    set xp [ms_xs $key]
    set f2 [hf_step $key f0]
    set xf2 [ms_xs $key]
    check "H2279-S1 UNDER SHARED X (the emptied strip the third of four), STAYS: a right-button box in the first strip puts every strip on the box, the emptied one too: {every strip on one X; and it is not the whole run}" \
        [list [expr {[llength [lsort -unique $xz]] == 1}] [expr {[lindex $xz 2] ne $run}]] {1 1}
    check "H2279-S2 ...f then fits EVERY strip to the whole run, THE EMPTIED ONE WITH THE OTHERS (until the repair pass it stayed on the box beside three strips on 0 to 10 ns); it stores no X, its Y is the one the delete held and it is still a strip a delete emptied: {f; the X of the four strips; the emptied strip: X stored, Y drawn, the mark}" \
        [list $f $xf $sf] [list ok [list $run $run $run $run] {{{} {}} {0 1} 1}]
    check "H2279-S3 ...the key Right in the first strip (a pan) puts every strip on the first strip's new X, the emptied one too (STAYS), and f after it takes all four back to the whole run and leaves no X stored in any (until the repair pass the emptied strip stayed on the pan's X and was the only strip that stored one): {the pan; every strip on one X; it is neither the box nor the whole run; f; the X of the four strips; the X each stores}" \
        [list $p [expr {[llength [lsort -unique $xp]] == 1}] [expr {[lindex $xp 2] ne [lindex $xz 2] && [lindex $xp 2] ne $run}] $f2 $xf2 [hf_sto $key]] \
        [list ok 1 1 ok [list $run $run $run $run] {{{} {}} {{} {}} {{} {}} {{} {}}}]
    ms_done $key
    # a longer run read with Ctrl-R; then a box, and Ctrl-R again
    set key [hf_base s4]
    set r4 [hf_road $key {shon del2 ctrlr}]
    hf_step $key box0
    set xb [ms_xs $key]
    hf_step $key ctrlr
    check "H2279-S4 ...A LONGER RUN READ WITH Ctrl-R (20 ns for 10 ns): every strip shows the longer run, THE EMPTIED ONE WITH THE OTHERS (until the repair pass it stayed on 0 to 10 ns); and a box in the first strip, then Ctrl-R again: every strip stays on the box (STAYS): {after the delete, after Ctrl-R: the X windows in sight; after the box: every strip on one X, not the longer run; after Ctrl-R: the X of the four as after the box}" \
        [list [lrange $r4 1 2] [expr {[llength [lsort -unique $xb]] == 1 && [lindex $xb 2] ne $long}] [expr {[ms_xs $key] eq $xb}]] \
        [list [list [list $run] [list $long]] 1 1]
    ms_done $key
    # the results bar where the emptied strip stores no X: issue 2221's Limit, as written
    set key [hf_base s5]
    hf_road $key {shon box0 del2}
    set xd [ms_xs $key]
    set r [hf_step $key res]
    set st [hf_sto $key]
    check "H2279-S5 ...THE RESULTS BAR WHERE THE EMPTIED STRIP STORES NO X STAYS as issue 2221's Limit says it: a box in the first strip, the third strip emptied on it, the same file shown again: every strip is held on the X of the delete, the box, which the door writes into the first strip and into the emptied one: {the door; the X of the four as at the delete; the first and the emptied strip store one X; the second and the fourth store none}" \
        [list $r [expr {[ms_xs $key] eq $xd && [llength [lsort -unique $xd]] == 1 && [lindex $xd 2] ne $run}] \
              [expr {[lindex $st 0] ne {{} {}} && [lindex $st 0] eq [lindex $st 2]}] [list [lindex $st 1] [lindex $st 3]]] \
        [list 1 1 1 {{{} {}} {{} {}}}]
    ms_done $key
    # the results dialog: the AC analysis and back, after a box
    set key [hf_base s6]
    hf_road $key {shon del2 box0}
    set xb [ms_xs $key]
    set r6 [hf_road $key {ac tran}]
    check "H2279-S6 ...THE AC ANALYSIS AND BACK after a box (the results dialog) STAYS: at each of the two the strips show one X, and back on the transient it is the box: {one X window in sight after the AC, after the transient; the X of the four as after the box}" \
        [list [lmap x $r6 {llength $x}] [expr {[ms_xs $key] eq $xb}]] {{1 1} 1}
    ms_done $key
    # the emptied strip ALONE stores an X: never the window of a strip that never held a waveform
    set key [hf_base s7]
    set r7 [hf_road $key {del2 res shon res}]
    set st7 [hf_sto $key]
    ms_done $key
    set key [hf_base s7b]
    set r7b [hf_road $key {shon del2 own2 res}]
    check "H2279-S7 ...WHERE THE EMPTIED STRIP ALONE STORES AN X IT READS THE X OF THE OTHERS, NEVER 0 TO 10u, by two roads: Shared X off, the results bar (the door stores the strip's X in it), Shared X ticked, the results bar again; and an X written into the emptied strip's model under Shared X, then the results bar (until the repair pass the emptied strip came up on 0 to 10u beside three strips on 0 to 10 ns, the first road as soon as Shared X was ticked): {road 1: the X windows in sight after Shared X is ticked, after the results bar; the strip that stored an X before Shared X was ticked; road 2: after the results bar}" \
        [list [lrange $r7 2 3] [lsearch -all -not -exact [lrange $st7 0 3] {{} {}}] [lindex $r7b 3]] \
        [list [list [list $run] [list $run]] 2 [list $run]]
    ms_done $key
    # ...and a saved state loaded
    set key [hf_base s8]
    hf_road $key {shon del2 own2}
    set st8 [hf_sto $key]
    pcall ase::ui::viewer_snapshot $key
    pcall wviewer::close $key
    update
    set rr [pcall ase::ui::viewer_restore $key]
    ms_ready $key
    update
    check "H2279-S8 ...and A SAVED STATE LOADED in which the emptied strip alone stores an X: the strips come up on one X, the whole run (until the repair pass: the emptied strip on 0 to 10u, and f left it there): {the strips that stored an X at the save; the load; waveforms a strip; the X windows in sight; the mark came back}" \
        [list [lsearch -all -not -exact $st8 {{} {}}] $rr [hf_counts $key] [lsort -unique [ms_xs $key]] [dict exists [lindex [ms_gs $key] 2] yemptied]] \
        [list 2 1 {1 2 0 1} [list $run] 1]
    ms_done $key
    # a plot onto the emptied strip joins the others, Y fitted
    set key [hf_base s9]
    hf_road $key {shon box0 del2 f0}
    set r [hf_step $key plot2]
    check "H2279-S9 ...A PLOT ONTO THE EMPTIED STRIP joins the others with its Y fitted (STAYS): a box, the delete, f, then a waveform five times as high plotted onto the strip: the four strips on the whole run, the filled strip on 0 to 5 with nothing stored: {the plot; the X of the four; the strip's Y drawn, stored, the mark; the X it stores}" \
        [list $r [ms_xs $key] [hf_y $key 2] [ms_stored $key 2]] [list {} [list $run $run $run $run] {{0 5} {{} {}} 0} {{} {}}]
    ms_done $key
    # Shared X OFF: nothing changes
    set key [hf_base s10]
    hf_road $key {box2 del2}
    set xd [lindex [ms_xs $key] 2]
    hf_step $key f0
    set xf [ms_xs $key]
    hf_step $key ctrlr
    set xc [ms_xs $key]
    check "H2279-S10 CONTROL, SHARED X OFF: NOTHING CHANGES: a box in the third strip, its waveform deleted, f: the three strips that hold a waveform go to the whole run and the emptied strip goes on showing the box; a longer run read with Ctrl-R: the three show it, the emptied strip still the box (while the strip is empty it goes on showing what it showed): {the box is not the whole run; after f: the three; the emptied strip on the box; after Ctrl-R: the three; the emptied strip on the box}" \
        [list [expr {$xd ne $run}] [list [lindex $xf 0] [lindex $xf 1] [lindex $xf 3]] [expr {[lindex $xf 2] eq $xd}] \
              [list [lindex $xc 0] [lindex $xc 1] [lindex $xc 3]] [expr {[lindex $xc 2] eq $xd}]] \
        [list 1 [list $run $run $run] 1 [list $long $long $long] 1]
    ms_done $key
    # every strip of the sub-window emptied: as it was
    set key [hf_base s11]
    set r11 [hf_road $key {shon dall box1 f1 res}]
    check "H2279-S11 CONTROL, EVERY STRIP OF THE SUB-WINDOW EMPTIED: AS IT WAS (no strip holds a waveform to read an X from): a box puts the four on the box, f moves none, the results bar holds the four on the X of the delete and writes it into each: {waveforms a strip; one X window in sight after the delete, the box, f, the results bar; the box is not the whole run and f left it; after the results bar; the strips that store an X}" \
        [list [hf_counts $key] [lmap x [lrange $r11 1 4] {llength $x}] [expr {[lindex $r11 2] ne [list $run] && [lindex $r11 3] eq [lindex $r11 2]}] [lindex $r11 4] \
              [lsearch -all -not -exact [hf_sto $key] {{} {}}]] \
        [list {0 0 0 0} {1 1 1 1} 1 [list $run] {0 1 2 3}]
    ms_done $key
    # the emptied strip FIRST in its sub-window
    set key [hf_base s12]
    set r12 [hf_road $key {shon del0 box1 f1 pan1 f1 res ctrlr}]
    check "H2279-S12 ...THE EMPTIED STRIP THE FIRST OF ITS SUB-WINDOW: at every door the four strips show one X and it is never 0 to 10u: a box in the second strip (the box), f (the whole run; until the repair pass the emptied first strip stayed on the box, a pan then made the box its stored X and the results bar took the three others onto it), a pan, f (the whole run, nothing stored), the results bar (the X of the delete, written into the first strip), a longer run read with Ctrl-R (held on that X: issue 2221's Limit): {one X window in sight after each of the eight doors; any door that showed 0 to 10u; after the first f, the second f, the results bar, Ctrl-R}" \
        [list [lmap x $r12 {llength $x}] [lsearch -all -exact $r12 [list $dflt]] [list [lindex $r12 3] [lindex $r12 5] [lindex $r12 6] [lindex $r12 7]]] \
        [list {1 1 1 1 1 1 1 1} {} [list [list $run] [list $run] [list $run] [list $run]]]
    ms_done $key
    # a strip no delete emptied is not asked
    set key [hf_base s13]
    pcall wviewer::add_graph $key
    update
    set r13 [hf_road $key {shon f0}]
    check "H2279-S13 CONTROL, A STRIP NO DELETE EMPTIED IS NOT ASKED: a strip Graph > Add Graph made and never filled, under Shared X, after f, reads what it read before the repair pass (the mark is the delete's): {waveforms a strip; the four strips that hold a waveform; the new strip's X; its mark}" \
        [list [hf_counts $key] [lsort -unique [lrange [ms_xs $key] 0 3]] [ms_x $key 4] [dict exists [lindex [ms_gs $key] 4] yemptied]] \
        [list {1 2 1 1 0} [list $run] $dflt 0]
    ms_done $key
    # ONE KEY FURTHER ON: u and U after the f
    set key [hf_base s14]
    set r14 [hf_road $key {shon del2 box0 f0 uu UU}]
    check "H2279-S14 ...ONE KEY FURTHER ON: a box, f, then u gives the box back to all four strips and U the whole run to all four: {one X window in sight after each door; after the box and after u the same; after f and after U}" \
        [list [lmap x $r14 {llength $x}] [expr {[lindex $r14 4] eq [lindex $r14 2] && [lindex $r14 2] ne [list $run]}] [list [lindex $r14 3] [lindex $r14 5]]] \
        [list {1 1 1 1 1 1} 1 [list [list $run] [list $run]]]
    ms_done $key
    # ticking Shared X is such a door; unticked again the strip stays where it was put
    set key [hf_base s15]
    hf_road $key {del2 box2 f0}
    set x0 [ms_xs $key]
    hf_step $key shon
    set x1 [ms_xs $key]
    hf_step $key shoff
    check "H2279-S15 ...TICKING SHARED X IS SUCH A DOOR: with Shared X off, a box in the emptied strip and f leave it on the box beside three strips on the whole run (as before); Shared X ticked: the emptied strip reads the whole run with the others (until the repair pass it stayed on the box); unticked again, it goes on showing what it showed, the whole run: {Shared X off: the three; the emptied strip is not on the whole run; ticked: the four; unticked: the four}" \
        [list [list [lindex $x0 0] [lindex $x0 1] [lindex $x0 3]] [expr {[lindex $x0 2] ne $run}] $x1 [ms_xs $key]] \
        [list [list $run $run $run] 1 [list $run $run $run $run] [list $run $run $run $run]]
    check "H2279-S no background error" $::ms_bg {}
    ms_done $key
}

## A STRIP A MOVE EMPTIED IS FITTED BY THE PLOT THAT FILLS IT, LIKE A STRIP A
## DELETE EMPTIED (the repair pass; ruling Y6, from the user's answer of
## 2026-12-13 on the decisions page to the card "My recommendation: the same as
## for a delete, the plot that fills it fits Y"). The doors by which a move
## takes a strip's last waveform: the drop of ONE dragged waveform (the command
## wviewer::move_trace) and the drop of SEVERAL (wviewer::move_traces), typed
## or given again from a log. Move to Separate Strip refuses a strip with one
## waveform and a split leaves the strip it splits its first, so neither
## empties a strip (row H2279-A8 for the split).
group H2279-M {
    set run {0 1e-08}
    set long {0 2e-08}
    set n 0
    foreach {mv mvwhat cnt} {
        one     {MOVED to the first strip as one dragged waveform is dropped (wviewer::move_trace ... kind2)} {2 2 0 1}
        several {MOVED to the fourth strip as several dragged waveforms are dropped (wviewer::move_traces ... kind2)} {1 2 0 2}
    } {
        foreach {door dwhat} {seam {the command wviewer::add_trace} form {Graph > Add Trace...}} {
            foreach {un ex uwhat} {plain {v(a) 5 *} {a waveform without a unit, five times as high} db {v(a) db20()} {a waveform in dB (the AC result, every strip in dB)}} {
                incr n
                set key [expr {$un eq {db} ? [hf_base_ac m$n] : [hf_base m$n]}]
                set y0 [ms_y $key 2]
                # the two commands as the drop of a drag gives them, the word kind2 with them
                if {$mv eq {one}} {
                    set a [pcall wviewer::move_trace 2 0 0 $key kind2]
                } else {
                    set a [pcall wviewer::move_traces {{2 0}} 3 $key kind2]
                }
                update
                # while empty the strip shows the Y it showed, held in the strip, and is marked
                set e [list [hf_counts $key] [expr {[ms_y $key 2] eq $y0}] [expr {[ms_ystored $key 2] ne {{} {}}}] [dict exists [lindex [ms_gs $key] 2] yemptied]]
                set r [hf_door $door $key 2 $ex]
                set G [lindex [ms_gs $key] 2]
                if {$un eq {db}} {
                    set fit [list [wviewer::dget $G yunit -]]
                    set want {dB}
                    set say "the strip reads in dB"
                } else {
                    set fit [list [ms_x $key 2] [ms_y $key 2]]
                    set want [list $run {0 5}]
                    set say "the strip reads the whole waveform, X 0 to 10 ns and Y 0 to 5 (before: 0 to 1, a sliver of it)"
                }
                check "H2279-M$n A STRIP A MOVE EMPTIED: the third strip's one waveform $mvwhat, then $uwhat plotted onto the strip it left by $dwhat: while empty the strip showed the Y it showed, held it and was marked; the plot fits it: $say; nothing is stored and the mark is gone: {the move; emptied: waveforms a strip, Y as it showed, Y held, the mark; the door's answer; the fit; Y stored; the mark}" \
                    [list $a $e $r $fit [ms_ystored $key 2] [dict exists $G yemptied]] \
                    [list 1 [list $cnt 1 1 1] {} $want {{} {}} 0]
                ms_done $key
            }
        }
    }
    # u gives the strip back as it stood, and the mark with it (the move here
    # and in the rows below is the command WITHOUT the word kind2, as a line
    # typed or a session log written before that word gives it)
    set key [hf_base m9]
    set y0 [hf_y $key 2]
    hf_step $key mv200
    set s0 [list [hf_counts $key] [hf_marks $key]]
    set u [ms_keyu $key]
    set s1 [list [hf_counts $key] [hf_marks $key] [hf_y $key 2]]
    set U [ms_keyU $key]
    set s2 [list [hf_counts $key] [hf_marks $key]]
    check "H2279-M9 u AFTER THE MOVE GIVES THE STRIP BACK AS IT STOOD, AND THE MARK WITH IT: the move marks the strip it emptied; u: the waveform is back in its strip, the strip as it stood before the move (automatic, nothing stored) and no strip marked; U: the move again, the emptied strip marked again: {as it stood; after the move: waveforms a strip, marks; u; then: waveforms, marks, the strip's Y drawn, stored, the mark; U; then: waveforms, marks}" \
        [list $y0 $s0 $u $s1 $U $s2] \
        [list {{0 1} {{} {}} 0} {{2 2 0 1} {0 0 1 0}} ok {{1 2 1 1} {0 0 0 0} {{0 1} {{} {}} 0}} ok {{2 2 0 1} {0 0 1 0}}]
    # a Direct Plot is a plot that takes a step of u (the command wviewer::add_trace takes none)
    hf_door direct $key 2
    set s3 [list [hf_counts $key] [hf_y $key 2]]
    set u2 [ms_keyu $key]
    set s4 [list [hf_counts $key] [hf_y $key 2]]
    set U2 [ms_keyU $key]
    check "H2279-M10 ...and one key further on, as after a delete: a Direct Plot of a net after a run five times as high fits the strip, 0 to 5; u takes the plot back: the strip is empty again on the Y it showed and is still marked; U gives the plot back, fitted: {after the plot: waveforms, Y drawn, stored, the mark; u; then; U; then}" \
        [list $s3 $u2 $s4 $U2 [list [hf_counts $key] [hf_y $key 2]]] \
        [list {{2 2 1 1} {{0 5} {{} {}} 0}} ok {{2 2 0 1} {{0 1} {0 1} 1}} ok {{2 2 1 1} {{0 5} {{} {}} 0}}]
    ms_done $key
    # WHAT MUST NOT CHANGE: a strip that still holds a waveform after a move
    set key [hf_base m11]
    ms_b3box $key 1 150 10
    update
    set yb [ms_y $key 1]
    set a [hf_step $key mv103]
    set r [hf_door seam $key 1]
    check "H2279-M11 CONTROL, A STRIP THAT STILL HOLDS A WAVEFORM AFTER A MOVE KEEPS ITS WINDOW (issue 2221), as before: a box in the second strip, which holds two, one of the two moved to the fourth strip, a waveform five times as high plotted onto the second: its Y is the box still and it was never marked: {the box is no 0 to 1; the move; the plot; waveforms a strip; the strip's Y is the box; marks}" \
        [list [expr {$yb ne {0 1}}] $a $r [hf_counts $key] [expr {[ms_y $key 1] eq $yb}] [hf_marks $key]] \
        [list 1 1 {} {1 2 1 2} 1 {0 0 0 0}]
    ms_done $key
    # WHAT IS NOT CHANGED, measured: a waveform MOVED ONTO an emptied strip
    set o {}
    foreach {sub road cnt} {m12 {box0 del2 mv302} {1 2 1 0} m13 {box0 mv200 mv302} {2 2 1 0}} {
        set key [hf_base $sub]
        hf_road $key $road
        lappend o [list [hf_counts $key] [expr {[ms_x $key 2] eq [ms_x $key 0] && [ms_x $key 2] ne $run}] \
                        [expr {[ms_y $key 2] ne {0 1}}] [ms_ystored $key 2] [lindex [hf_marks $key] 2]]
        ms_done $key
    }
    check "H2279-M12 CONTROL, A WAVEFORM MOVED ONTO AN EMPTIED STRIP LANDS AS IT LANDED BEFORE (a move is no plot; not changed by this issue): a box in the first strip, the third strip emptied by a DELETE and then by a MOVE, the fourth strip's waveform moved onto it: the strip takes the X of its sub-window (the box) and its Y is fitted to the part of the waveform over that X, nothing stored, no mark: {by a delete: waveforms a strip, X the box, Y not the old 0 to 1, Y stored, the mark; by a move: the same}" \
        $o [list [list {1 2 1 0} 1 1 {{} {}} 0] [list {2 2 1 0} 1 1 {{} {}} 0]]
    # under Shared X the strip a move emptied goes with the others, at every door
    set key [hf_base m14]
    set rd [hf_road $key {shon mv200 box0 f0 ctrlr}]
    set r [hf_step $key plot2]
    check "H2279-M13 UNDER SHARED X THE STRIP A MOVE EMPTIED READS THE X OF ITS SUB-WINDOW AT EVERY DOOR, like one a delete emptied: Shared X on, the move, a box in the first strip, f, a longer run read with Ctrl-R: one X in sight after every door (before: f left the emptied strip on the box and Ctrl-R on 0 to 10u); the plot then joins the others with its Y fitted: {X windows in sight after each door; after f; after Ctrl-R; the plot; the X of the four; the strip's Y drawn, stored, the mark}" \
        [list [lmap x $rd {llength $x}] [lindex $rd 3] [lindex $rd 4] $r [lsort -unique [ms_xs $key]] [hf_y $key 2]] \
        [list {1 1 1 1 1} [list $run] [list $long] {} [list $long] {{0 5} {{} {}} 0}]
    check "H2279-M no background error" $::ms_bg {}
    ms_done $key
}

## AT THE UNTICK OF SHARED X A STRIP A DELETE OR A MOVE EMPTIED READS THE X IT
## READ WITH THE OTHERS THE MOMENT BEFORE (the last pass; the driver's ruling
## L1 on the closing reader's finding F1, whose probe is Hv/c2/pz.tcl). The
## repair pass made `f` under Shared X blank an X the emptied strip stored;
## with Shared X then unticked nothing gave the strip a window and it fell to
## 0 to 10u, a pan stored that, and the plot that filled the strip showed no
## curve. Now the untick stores in such a strip the X it shows
## (wviewer::emptied_untick_x, asked by wviewer::sharedx_toggle).
## the columns of strip gi's plot box that hold a pixel of a waveform, of the columns probed
proc hf_cols {key gi} {
    set d [ms_drw $key] ; set b [ms_box $key $gi]
    if {[llength $b] != 4} { return {-1 0} }
    lassign $b x1 y1 x2 y2 ; set n 0 ; set tot 0
    for {set px [expr {$x1 + 2}]} {$px < $x2 - 2} {incr px 6} {
        incr tot
        for {set py [expr {$y1 + 1}]} {$py < $y2} {incr py 2} { if {[wviewer::trace_at $d $gi $px $py] >= 0} { incr n ; break } }
    }
    return [list $n $tot]
}
group H2279-U {
    set run {0 1e-08}
    set pan {5e-10 1.05e-08}
    set n 0
    foreach {how e o hwhat} {
        del 2 0 {the third strip, in the middle, emptied by a delete}
        mv  2 0 {the third strip emptied by a MOVE of its one waveform to the second, as a drop gives it}
        del 0 1 {the FIRST strip emptied by a delete}
        del 3 0 {the LAST strip emptied by a delete}
    } {
        incr n
        set key [hf_base u$n]
        hf_step $key shon
        if {$how eq {mv}} { pcall wviewer::move_trace $e 0 1 $key kind2 ; update } else { hf_step $key del$e }
        hf_step $key pan$o
        hf_step $key f$o
        set x0 [lsort -unique [ms_xs $key]]
        hf_step $key shoff
        set x1 [lsort -unique [ms_xs $key]]
        hf_step $key pan$o
        set x2 [ms_x $key $e]
        set r [hf_step $key plot$e]
        set c [hf_cols $key $e]
        check "H2279-U$n AT THE UNTICK THE EMPTIED STRIP READS WHAT IT READ WITH THE OTHERS: Shared X on, $hwhat, the key Right in another strip, f (the four on the whole run), Shared X UNTICKED: the emptied strip stays on the whole run with the others (until the last pass: on 0 to 10u); the key Right again: it reads 0.5 to 10.5 ns, panned from there; a waveform five times as high plotted onto it: THE CURVE IS IN VIEW, in more than half of the columns of its plot box, its Y fitted and nothing stored (until the last pass: no column held it, Y 0 to 0.01): {X in sight after f; after the untick; the strip's X after the pan; the plot; the curve in more than half of the columns; the top of its Y above 1; Y stored}" \
            [list $x0 $x1 $x2 $r [expr {[lindex $c 0] * 2 > [lindex $c 1]}] [expr {[lindex [ms_y $key $e] 1] > 1.0}] [ms_ystored $key $e]] \
            [list [list $run] [list $run] $pan {} 1 1 {{} {}}]
        ms_done $key
    }
    # it stays there at the doors that follow
    set key [hf_base u5]
    hf_road $key {shon del2 pan0 f0 shoff}
    set a [ms_x $key 2]
    hf_step $key f0
    set b [ms_x $key 2]
    hf_step $key res
    set c [ms_x $key 2]
    pcall ase::ui::viewer_snapshot $key
    pcall ase::session_save $key
    set sf [file join [file dirname $::ms_raw] s.state]
    pcall wviewer::close $key
    update
    pcall ase::session_close $key
    pcall ase::session_open $key $sf
    set rr [pcall ase::ui::viewer_restore $key]
    ms_ready $key
    update
    check "H2279-U5 ...IT STAYS THERE at f, at the results bar, and through Session > Save State, the window and the session closed, and the session opened again from the file (until the last pass: 0 to 10u at each): {the emptied strip's X after the untick; after f; after the results bar; the restore's answer; after the load: waveforms a strip, the strip's X, its mark}" \
        [list $a $b $c $rr [hf_counts $key] [ms_x $key 2] [lindex [hf_marks $key] 2]] [list $run $run $run 1 {1 2 0 1} $run 1]
    ms_done $key
    # CONTROLS (green before the last pass and after it): the roads beside the
    # fault. They guard that the cure moves no strip that was right
    set o {}
    foreach {sub road} {u6a {shon del2 box0 f0 shoff} u6b {shon del2 pan0 shoff} u6c {shon del2 pan0 f0 uu shoff} u6d {shon pan0 f0 shoff}} {
        set key [hf_base $sub]
        hf_road $key $road
        lappend o [lsort -unique [ms_xs $key]]
        ms_done $key
    }
    check "H2279-U6 CONTROLS, the untick on the roads beside the fault, as before the last pass: a box in place of the first pan (nothing was stored before f): the four on the whole run; no f: the four on the panned window; f then u: the four on the panned window; no strip emptied: the four on the whole run: {X in sight after the untick, a road}" \
        $o [list [list $run] [list $pan] [list $pan] [list $run]]
    # A STRIP THAT NEVER HELD A WAVEFORM is not asked (measured, then pinned)
    set key [hf_base u7]
    pcall wviewer::add_graph $key
    update
    hf_road $key {shon pan0 f0}
    set a [ms_x $key 4]
    hf_step $key shoff
    check "H2279-U7 CONTROL, A STRIP THAT NEVER HELD A WAVEFORM IS NOT ASKED (a strip Graph > Add Graph made; no mark): the same road with it as the fifth strip: under Shared X it reads the panned window with the others, f leaves it there, and the untick gives it back its OWN stored window, the window of an empty strip panned by the same key (0.5u to 10.5u), as before the last pass and on the code before the item: {after f; after the untick; the four that hold a waveform; its mark}" \
        [list $a [ms_x $key 4] [lsort -unique [lrange [ms_xs $key] 0 3]] [lindex [hf_marks $key] 4]] \
        [list $pan {5e-07 1.05e-05} [list $run] 0]
    check "H2279-U no background error" $::ms_bg {}
    ms_done $key
}

set logf [pcall xschem get actionlog_filename]
if {$logf eq {} || [string match ERR:* $logf]} {
    puts "skip: H2279-L rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    proc logsize {} { return [file size $::logf] }
    # the live lines the log gained (the `#` lines are reports and comments, some by a timer)
    proc loggained {n} {
        set fd [open $::logf r] ; seek $fd $n ; set t [read $fd] ; close $fd
        set o {}
        foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend o $l } }
        return $o
    }
    proc replay_lines {lines} {
        set lf [file join $::scratch replay_2279.log]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        set r [pcall replay_action_log $lf]
        update
        return $r
    }
    group H2279-L {
        set key [hf_base la]
        set n0 [logsize]
        pcall wviewer::delete_items {} {{2 0}} {} $key
        update
        hf_door signals $key 2
        set lines [loggained $n0]
        set sess [list [hf_counts $key] [ms_ys $key] [lmap G [ms_gs $key] {list [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}]}]]
        ms_done $key
        check "H2279-L1 the delete writes the line it wrote before this issue and the mark is no line; the plot itself writes none (a plot is not in the session log: only the strip it goes to is): {the live lines}" \
            $lines [list [list wviewer::delete_items {} {{2 0}} {} $key] [list wviewer::set_target_strip 2 $key]]
        set key [hf_base la]
        set r [replay_lines [concat $lines [list [list wviewer::plot_signals $key [list {v(a) 5 *}]]]]]
        check "H2279-L2 THOSE LINES GIVEN AGAIN on a viewer built the same way, WITH THE PLOT AS A LINE TYPED BY HAND HOLDS IT (wviewer::plot_signals), end on the session's picture: the delete given again marks the strip, the plot fills and fits it, 0 to 5, nothing stored (before: the session and its replay both ended on 0 to 1): {the replay answered; as the session; waveforms a strip; the Y drawn}" \
            [list [string match ERR:* $r] [expr {[list [hf_counts $key] [ms_ys $key] [lmap G [ms_gs $key] {list [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}]}]] eq $sess}] [hf_counts $key] [ms_ys $key]] \
            [list 0 1 {1 2 1 1} {{0 1} {0 1} {0 5} {0 1}}]
        check "H2279-L no background error" $::ms_bg {}
        ms_done $key
    }
}

ms_end
