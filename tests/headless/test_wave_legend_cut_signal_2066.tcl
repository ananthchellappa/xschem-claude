# tests/headless/test_wave_legend_cut_signal_2066.tcl -- issue 2066: every
# name of the legend is cut by the room it has, in its middle: the rule of an
# expression row (issue 2020), for a signal's name too.
#
# The user's card
# (`long-signal-name-is-not-cut-in-the-legend-and-runs-into-its-neighbours`,
# answered `cut`): "Cut every name of the legend by the room it has, in its
# middle. The rule that an expression row has since this round, for a
# signal's name too."
#
# Issue    doc/claude/issues/2066-*.md
# Code     src/wave_viewer.tcl wviewer::legend_fit (wviewer::name_cut,
#          wviewer::legend_px, wviewer::trace_label, wviewer::held_cue)
# Fixture  tests/headless/ase_rows_lib.tcl, tests/headless/wave_sentences_lib.tcl
#
# Bands (both arms)
#   P2066-1  the cut is in the middle: two names that differ at their ends
# Bands (display arm only: a name is measured in the legend's own font)
#   P2066-2  the rule on one strip's record: signals and expressions alike;
#            names that the cut would make equal stay whole (sets of names)
#   P2066-3  the real viewer: two long signal rows beside four short ones on
#            one strip, at 683 px (whole: no cut keeps them apart), at 1150 px
#            (cut, apart), at 1900 px (whole: they fit); the model keeps the
#            whole names
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_legend_cut_signal_2066
#   tests/headless/run_suites.sh test_wave_legend_cut_signal_2066

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
source [file join [file dirname [info script]] wave_sentences_lib.tcl]
set scratch [test_scratch wave_legend_cut_signal_2066]

set POS out_differential_positive
set NEG out_differential_negative

group P2066-1 {
    check "P2066-1 the cut is in the middle (wviewer::name_cut, as built by issue 2020): the two names of a differential pair cut to twenty characters still differ, each keeps its head and its tail" \
        [list [pcall wviewer::name_cut $POS 20] [pcall wviewer::name_cut $NEG 20]] {out_diffe...positive out_diffe...negative}
    check "P2066-1 the legend's rule looks at EVERY waveform of a strip, not at the expressions alone: it asks the name the legend shows (wviewer::trace_label) and leaves a digital strip alone" \
        [list [ws_body ::wviewer::legend_fit {wviewer::trace_label $tr}] [ws_body ::wviewer::legend_fit {digital}] \
              [expr {![ws_body ::wviewer::legend_fit {[llength [regexp -all -inline {\S+} [wviewer::dget $tr expr {}]]] > 1}]}]] {1 1 1}
}

if {$GUI} {
    ## the names a strip's record is told to draw: a waveform's `name` where the rule set one, else what it showed
    proc p_names {G} { lmap t [wviewer::dget $G traces {}] {wviewer::trace_label $t} }
    proc p_fits {names px n textpx} {
        set fam Sans-Serif
        if {[info exists ::cairo_font_name] && [string trim $::cairo_font_name] ne {}} { set fam $::cairo_font_name }
        set room [expr {$px / double($n)}]
        lmap nm $names {expr {[font measure [list $fam -[expr {int(round($textpx))}]] $nm] <= $room}}
    }
    group P2066-2 {
        set tp 13
        set G [dict create traces [list \
            [dict create vec v($POS) expr v($POS)] \
            [dict create vec v($NEG) expr v($NEG)] \
            [dict create vec expr1 name db(vf(lp))-db(vf(div))+db(vf(sq)) expr {v(lp) db20() v(div) db20() -}] \
            [dict create vec v(lp) expr v(lp) name lp]]]
        set whole [p_names $G]
        set cut [p_names [pcall wviewer::legend_fit $G 683 $tp]]
        check "P2066-2 fixture: at 683 px four names share the strip and the three long ones do not fit their share" [p_fits $whole 683 4 $tp] {0 0 0 1}
        check "P2066-2 A SIGNAL'S NAME IS CUT AS AN EXPRESSION'S IS: on a strip 683 px wide the two long signals and the long expression are cut in their middle and the short name is whole (the two signals were left whole and ran into each other and into the expression)" \
            [list [lmap n $cut {string match *...* $n}] [lindex $cut 3] [p_fits $cut 683 4 $tp]] {{1 1 1 0} lp {1 1 1 1}}
        check "P2066-2 ...the two names that differ only at their ends are still told apart, and each keeps the net's first and last letters" \
            [list [expr {[lindex $cut 0] ne [lindex $cut 1]}] [string match {v(out_*...*sitive)} [lindex $cut 0]] [string match {v(out_*...*gative)} [lindex $cut 1]]] {1 1 1}
        set N [dict create traces [list [dict create vec v($POS) expr v($POS)] [dict create vec v($NEG) expr v($NEG)] \
            [dict create vec v(a) expr v(a)] [dict create vec v(b) expr v(b)] [dict create vec v(c) expr v(c)] [dict create vec v(d) expr v(d)] \
            [dict create vec v(e) expr v(e)] [dict create vec v(f) expr v(f)]]]
        set nc [p_names [pcall wviewer::legend_fit $N 683 $tp]]
        check "P2066-2 A ROOM NARROWER THAN WHAT THE TWO NAMES DIFFER IN (eight names on 683 px): the middle cut gives both the same nine characters, so no cut within the room keeps them apart: BOTH STAY WHOLE, as before this issue (never two curves under one same name); two waveforms of one same name stay cut" \
            [list [lrange $nc 0 1] [pcall wviewer::name_cut v($POS) 9] [pcall wviewer::name_cut v($NEG) 9] \
                  [lrange [p_names [pcall wviewer::legend_fit [dict create traces [list [dict create vec v($POS) expr v($POS)] [dict create vec v($POS) expr v($POS)] \
                      [dict create vec v(a) expr v(a)] [dict create vec v(b) expr v(b)] [dict create vec v(c) expr v(c)] [dict create vec v(d) expr v(d)] \
                      [dict create vec v(e) expr v(e)] [dict create vec v(f) expr v(f)]]] 683 $tp]] 0 1]] \
            [list [list v($POS) v($NEG)] v(o...ve) v(o...ve) {v(o...ve) v(o...ve)}]
        ## THE RULE, over sets of names: after the legend's cut no two names of a
        ## strip are equal that were apart whole, and no name is a head and dots alone
        proc p_mk {names} { set trs {} ; foreach n $names { lappend trs [dict create vec $n expr $n] } ; return [dict create traces $trs] }
        proc p_rule {names px tp} {
            set shown [p_names [wviewer::legend_fit [p_mk $names] $px $tp]]
            set apart 1
            for {set a 0} {$a < [llength $names]} {incr a} {
                for {set b [expr {$a + 1}]} {$b < [llength $names]} {incr b} {
                    if {[lindex $names $a] ne [lindex $names $b] && [lindex $shown $a] eq [lindex $shown $b]} { set apart 0 }
                }
            }
            set tails 1
            foreach n $shown { if {[string match *... $n]} { set tails 0 } }
            set cutn 0
            foreach n $shown w $names { if {$n ne $w} { incr cutn } }
            return [list $apart $tails $cutn]
        }
        set four {xamp.xstage1.vout_pos xamp.xstage1.vout_neg xamp.xstage2.vout_pos xamp.xstage2.vout_neg}
        check "P2066-2 four names of two differential pairs (`xamp.xstage1.vout_pos` ...): at 683, 500 and 400 px no two read the same and none is a head with dots alone (the second cut of the first writing made `pos` and `neg` of one stage equal, `xam...1.vou` twice); the middle cut makes the two stages equal at every width below the names' own (they differ twelve letters from their start and at their end), so the four stay whole" \
            [list [p_rule $four 683 14] [p_rule $four 500 14] [p_rule $four 400 14] [p_rule $four 300 14]] {{1 1 0} {1 1 0} {1 1 0} {1 1 0}}
        check "P2066-2 ...the same rule over the other sets that broke it: seven names of which three cut the same and one is the head of another; six names of a hierarchy; a name that is another's head beside short ones; three names that differ in their middle" \
            [list [lrange [p_rule {net_abc_long_name_end net_abc_long_name_end_end net_a_long_middle_q_end net_a_long_middle_r_end net_b_long_middle_q_end out_pos_differential_stage out_neg_differential_stage} 683 14] 0 1] \
                  [lrange [p_rule {x1.x2.x3.net_a x1.x2.x3.net_b x1.x2.x4.net_a x1.x2.x4.net_b x1.x5.x3.net_a x1.x5.x3.net_b} 683 14] 0 1] \
                  [lrange [p_rule {net_abc_long_name_end net_abc_long_name_end_end v(aa) v(bb) v(cc) v(dd)} 683 14] 0 1] \
                  [lrange [p_rule {net_a_long_middle_q_end net_a_long_middle_r_end net_b_long_middle_q_end v(aa) v(bb) v(cc)} 683 14] 0 1]] \
            {{1 1} {1 1} {1 1} {1 1}}
        check "P2066-2 with room for every name nothing is cut and the record is handed back as it came (a strip whose names fit is written as before)" \
            [list [expr {[pcall wviewer::legend_fit $G 4000 $tp] eq $G}] [expr {[pcall wviewer::legend_fit $G 0 $tp] eq $G}]] {1 1}
        set D [dict replace $G digital 1]
        check "P2066-2 a digital strip is left alone" [expr {[pcall wviewer::legend_fit $D 683 $tp] eq $D}] 1
    }
    group P2066-3 {
        set outs [list [list name $POS expr $POS plot 1 save 0] [list name $NEG expr $NEG plot 1 save 0]]
        foreach n {lp div sq ramp} { lappend outs [list name $n expr $n plot 1 save 0] }
        set key [rw_session p3 $outs $::RW_TR]
        ws_tran_file $::rw_raw 60 [list $POS $NEG lp div sq ramp]
        ws_results $key
        set top [rw_window $key]
        rw_finished $key
        set model [concat {*}[rw_legend $key]]
        check "P2066-3 fixture: the two long signal rows and four short ones are in the viewer, on one strip" \
            [list [expr {[lsearch -exact $model $POS] >= 0}] [expr {[lsearch -exact $model $NEG] >= 0}] [llength $model] [llength [rw_legend $key]]] {1 1 6 1}
        set w [rw_width $key 683]
        set gi 0
        set i -1
        foreach g [rw_legend $key] { incr i ; if {[lsearch -exact $g $POS] >= 0} { set gi $i } }
        set drawn [rw_drawn_names $key $gi]
        set dp [lindex $drawn 0]
        set dn [lindex $drawn 1]
        check "P2066-3 THE WINDOW 683 px WIDE WITH SIX NAMES ON THE STRIP: nine characters fit and the middle cut would give both long names `out...ive`: they are drawn WHOLE, each under its own name, as before this issue (the first writing of this issue cut them again to `out...pos` and `out...neg`); the short names are whole" \
            [list $w $dp $dn [lrange $drawn 2 end]] [list 683 $POS $NEG {lp div sq ramp}]
        set w2 [rw_width $key 1150]
        set drawn [rw_drawn_names $key $gi]
        check "P2066-3 THE CARD'S CASE, a room where the middle cut keeps the two apart (the window 1150 px wide): both are cut in their middle, head and tail kept, and differ (they were drawn whole)" \
            [list $w2 [string match out_*...*sitive [lindex $drawn 0]] [string match out_*...*gative [lindex $drawn 1]] [expr {[lindex $drawn 0] ne [lindex $drawn 1]}] [lrange $drawn 2 end]] \
            {1150 1 1 1 {lp div sq ramp}}
        check "P2066-3 the model keeps the whole names (the readout bar, the waveform's menu and a saved state show them)" \
            [expr {[concat {*}[rw_legend $key]] eq $model}] 1
        rw_width $key 1900
        set drawn [rw_drawn_names $key $gi]
        check "P2066-3 the window made wide again: the names are drawn whole" \
            [list [expr {[lsearch -exact $drawn $POS] >= 0}] [expr {[lsearch -exact $drawn $NEG] >= 0}]] {1 1}
        check "P2066-3 no background error" $::rw_bg {}
        ws_close $key
    }
} else {
    puts "skip: P2066-2 and P2066-3 need a display (a name is measured in the legend's own font; the real viewer at 683 px)"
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
