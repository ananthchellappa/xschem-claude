# tests/headless/test_row_legend_and_value_cell_2020.tcl -- issue 2020: an
# output row with no name shows its expression in the legend of the Waveforms
# window, and the Value cell of a ticked row with no curve says so.
#
# The user's two cards:
#   `rows-with-no-name-read-expr1-in-the-legend`, answered `expr`: "A row with
#   no name shows its expression in the legend."
#   `row-with-no-curve-says-so-only-in-the-command-window`, answered `cell`:
#   "A word where you look: the row's Value cell says that the row has no curve
#   in this view. Today the Value cell reads `wave` while the row has no curve."
#
# Issue    doc/claude/issues/2020-*.md
# Code     src/wave_viewer.tcl wviewer::name_cut, wviewer::legend_fit,
#          wviewer::legend_px, wviewer::strip_px, wviewer::regenerate
#          src/ase_window.tcl ase::ui::plot_legend_name, ase::ui::value_cell,
#          ase::ui::nocurve_note, ase::ui::nocurve_rows, ase::ui::auto_plot,
#          ase::ui::populate, ase::ui::refresh_output_values
# Fixture  tests/headless/ase_rows_lib.tcl (its header)
#
# Bands (both arms unless said)
#   LG1  the legend's name of a row (pure): the expression, the name, the cut
#   LG2  the Bode plot of two rows with no name, multi-plot mode: the strips
#        are titled by the expressions
#   LG3  single-plot mode, among named rows; a named row and a plain signal
#        are named as before
#   LG4  a row whose name cannot name a vector shows that name
#   LG5  three plots in a row: the same names, and no vector name grows
#   LG6  (display) what the strip is told to draw: `expression;vector`
#   LG7  (display) u and U keep the name
#   LG8  a layout made before the change reads expr1 until the next plot
#   LG9  (display) an expression with a quote keeps the viewer's own name (the
#        limit)
#   LG10 the cut in the middle, what a cut name keeps, the mark
#   LG11 (display) two to five names at 683 px and at 1110 px: every name, as
#        wide as it is drawn, ends before the next and before the viewer's
#        edge; a name that fits is whole; two rows that differ late are drawn
#        differently
#   VC1  the transient in view, a ticked AC row: the cell reads `no curve`;
#        the Value itself, the other rows and the line are as before
#   VC2  the cure of the line followed: the cell reads `wave` again
#   VC3  the Plot box unticked: `wave`; ticked again with no plot: `no curve`
#   VC4  thirty refused rows: each cell says it
#   VC5  (no display) a row the viewer itself refuses says it too
#   VC6  a second session on the bench keeps its own cells
#   VC7  (display) the words fit the Value column of the session window, and
#        the status word and the line over the status bar are untouched
#   VC8  closing the session drops the record
#   VC9  a press of the plot button that plots nothing leaves the record
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_row_legend_and_value_cell_2020
#   tests/headless/run_suites.sh test_row_legend_and_value_cell_2020

source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] ase_rows_lib.tcl]
set scratch [test_scratch row_legend_value_cell_2020]

set R_LP   {name lp expr lp plot 1 save 0}
set R_DIV  {name div expr div plot 1 save 0}
set R_PH   {name phlp expr ph(lp) plot 1 save 0}
set R_DB   {expr db(vf(lp)) plot 1 save 0}
set R_CPH  {expr phaseDegUnwrapped(vf(lp)) plot 1 save 0}

proc lg_open {sub outs an} {
    set key [rw_session $sub $outs $an]
    if {$::GUI} { rw_window $key } else { rw_stub }
    return $key
}
proc lg_close {key} {
    if {$::GUI} {
        catch {wviewer::close $key}
        catch {ase::ui::close $key}
        update
    } else { rw_unstub $key }
    catch {ase::session_close $key}
}
## the vectors the viewer computes the strips' traces into
proc lg_vecs {key} { return [lmap G [rw_gs $key] {lmap t [wviewer::dget $G traces {}] {wviewer::dget $t vec -}}] }

# ----------------------------------------------------------------------------
# LG: the legend
# ----------------------------------------------------------------------------
group LG1 {
    check "LG1 a row with no name is shown under its expression, whole" \
        [pcall ase::ui::plot_legend_name {expr db(vf(out)) plot 1}] {db(vf(out))}
    check "LG1 a row with a name that cannot name a vector is shown under that name" \
        [pcall ase::ui::plot_legend_name {name {gain dB} expr db(vf(out)) plot 1}] {gain dB}
    check "LG1 a row with a plain name keeps the name of its vector (nothing is armed)" \
        [pcall ase::ui::plot_legend_name {name gdb expr db(vf(out)) plot 1}] {}
    set e60 "db(vf(out)/vf(minus))+db(vf(minus)/vf(out))+db(vf(a_long_net))"
    check "LG1 a long expression is handed over WHOLE (it was cut at 40 characters, at its end): the viewer cuts it to the room it has" \
        [pcall ase::ui::plot_legend_name [list expr $e60]] $e60
}

group LG10 {
    check "LG10 a name is cut in its MIDDLE with three dots; one that fits is whole; a cut name keeps three characters of its head and of its tail at least, also where it is asked to be shorter" \
        [list [pcall wviewer::name_cut vf(out)-vf(minus) 13] [pcall wviewer::name_cut phaseDegUnwrapped(vf(out)) 13] [pcall wviewer::name_cut db(vf(out)) 13] [pcall wviewer::name_cut vf(out)-vf(minus) 4]] \
        {vf(ou...inus) phase...out)) db(vf(out)) vf(...us)}
    set a "db(vf(lp)/vf(sq))+db(vf(sq)/vf(lp))+db(vf(lp))+1"
    set b "db(vf(lp)/vf(sq))+db(vf(sq)/vf(lp))+db(vf(lp))+2"
    check "LG10 two long rows that differ at their END still differ in the legend (cut at their end they were one same text)" \
        [list [pcall wviewer::name_cut $a 23] [pcall wviewer::name_cut $b 23] [expr {[pcall wviewer::name_cut $a 23] ne [pcall wviewer::name_cut $b 23]}]] \
        {db(vf(lp)/...(vf(lp))+1 db(vf(lp)/...(vf(lp))+2 1}
    check "LG10 a mark in bars at the name's end is kept where the name before it still has nine characters; where it has not, the MARK goes and the name is cut alone (the name was cut to `v...)` to keep the mark)" \
        [list [pcall wviewer::name_cut {vf(out)-vf(minus) |a|-|b|} 23] [pcall wviewer::name_cut {vf(out)-vf(minus) |a|-|b|} 13] [pcall wviewer::name_cut {vd |a|-|b|} 13]] \
        {{vf(out...minus) |a|-|b|} vf(ou...inus) {vd |a|-|b|}}
    set G [dict create traces [list [dict create expr {v(a) abs() db20()} name db(vf(a_long_net_name)) vec expr1] \
                                    [dict create expr lp name lp vec lp]]]
    check "LG10 with no width or no text size known (no display, a window not yet on screen) nothing is cut" \
        [list [expr {[pcall wviewer::legend_fit $G 0 12] eq $G}] [expr {[pcall wviewer::legend_fit $G 683 0] eq $G}] [expr {[pcall wviewer::legend_fit $G 683] eq $G}]] {1 1 1}
}

group LG2 {
    set key [lg_open lg2 [list $R_DB $R_CPH] $::RW_AC]
    pcall wviewer::open $key
    if {$GUI} { rw_ready $key }
    pcall wviewer::set_plot_mode multi $key
    rw_plot $key
    check "LG2 the Bode plot of the card, two rows with no name in multi-plot mode: each strip is titled by its row's expression (they read expr2 and expr1: which is the gain?)" \
        [rw_legend $key] {phaseDegUnwrapped(vf(lp)) db(vf(lp))}
    check "LG2 ...and each strip reads its unit" [rw_units $key] {deg dB}
    rw_plot $key
    rw_plot $key
    check "LG5 three plots in a row: the same names on the same strips" [rw_legend $key] {phaseDegUnwrapped(vf(lp)) db(vf(lp))}
    if {$GUI} {
        check "LG5 (display) ...and the vectors the rows are computed into are the same two (no name is handed out one further at every plot)" \
            [lg_vecs $key] {expr2 expr1}
        xschem new_schematic switch [rw_drw $key]
        check "LG6 (display) what the strips are told to draw: the row's expression as the name and the vector it is computed into" \
            [list [string trim [xschem getprop rect 2 1 node]] [string trim [xschem getprop rect 2 0 node]]] \
            [list "\"db(vf(lp));expr1\"" "\"phaseDegUnwrapped(vf(lp));expr2\""]
        check "LG6 (display) both rows have a curve: no waveform of the viewer is without data" [pcall wviewer::undrawn $key] {}
    }
    lg_close $key
}

group LG3 {
    set key [lg_open lg3 [list $R_LP $R_DB {expr vf(div) plot 1 save 0} {name gdb expr db(vf(div)) plot 1 save 0} {name {gain dB} expr db(vf(lp)/vf(div)) plot 1 save 0}] $::RW_AC]
    rw_plot $key
    ## (issue 2071: the three dB rows stand on a strip of their own, under the
    ## strip of the two signals)
    check "LG3 single-plot mode: a row with no name among named ones reads its expression; LG4 a name with a blank, which cannot name a vector, is shown as it is; a name that can, and a plain signal with no name, read as before" \
        [rw_legend $key] {{lp v(div)} {db(vf(lp)) gdb {gain dB}}}
    lg_close $key
}

group LG8 {
    set key [lg_open lg8 [list $R_LP $R_DB] $::RW_AC]
    ## a plot as the code before the change made it: no name is armed
    rename ::ase::ui::plot_legend_name ::lg_name_orig
    proc ::ase::ui::plot_legend_name {row} { return {} }
    rw_plot $key
    rename ::ase::ui::plot_legend_name {}
    rename ::lg_name_orig ::ase::ui::plot_legend_name
    check "LG8 fixture: a layout as a state saved before the change holds it: the row with no name is `expr1`" \
        [rw_legend $key] {lp expr1}
    rw_plot $key
    ## (issue 2071: the dB row on its own strip, before and after)
    check "LG8 the next plot shows the row under its expression" [rw_legend $key] {lp db(vf(lp))}
    lg_close $key
}

if {$GUI} {
    ## the pixels the legend's own font gives a name on strip gi, and the
    ## share of the strip's width one of its names has
    proc lg_px {key gi name} {
        set gs [rw_gs $key]
        set tp [expr {[lindex [wviewer::strip_fonts $gs [wviewer::font_base $key]] $gi] * [wviewer::tk_points_scale]}]
        return [wviewer::legend_px $name $tp]
    }
    group LG11 {
        ## issue 2071: THESE ROWS ASK THE LEGEND'S ROOM ON ONE STRIP THAT HOLDS n
        ## NAMES. Rows of several kinds (a signal, a dB row) stand on a strip each
        ## since that issue, so the rows of this group are of ONE kind, rows with
        ## no unit: where the fixture had the dB rows `db(vf(lp))` and
        ## `db(vf(lp)/vf(div))` it has rows computed from them (`...+0`), which
        ## read no unit and stand with the signal, laid out by the product.
        set long {expr db(vf(lp)/vf(div))+db(vf(div)/vf(lp))+db(vf(lp))+1 plot 1 save 0}
        set long2 {expr db(vf(lp)/vf(div))+db(vf(div)/vf(lp))+db(vf(lp))+2 plot 1 save 0}
        set short {expr db(vf(lp))+0 plot 1 save 0}
        set dq {expr db(vf(lp)/vf(div))+0 plot 1 save 0}
        set key [lg_open lg11 [list $long $long2] $::RW_AC]
        ## two to five names on the strip, at the two widths the viewer opens
        ## with: no name touches the next or runs over the viewer's edge. A
        ## name is drawn some four per cent wider than Tk measures it.
        foreach {n rows} [list 2 [list $long $long2] 3 [list $R_LP $long $long2] 4 [list $R_LP $short $dq $long] 5 [list $R_LP $short $dq $long $long2]] {
            pcall ase::session_update $key [dict replace [ase::session_state $key] outputs $rows]
            rw_plot $key
            foreach w {683 1110} {
                set got [rw_width $key $w]
                set names [rw_drawn_names $key 0]
                set share [expr {$w / double($n)}]
                check "LG11 (display) $n names on a strip of a viewer $w px wide: every name the strip is told to draw, as wide as the legend draws it, ends before the next name begins and before the viewer's edge (two long names touched, and the last lost its last character at the edge); the long rows that differ in their last character are drawn under different names; a cut name keeps three characters of its head and of its tail at least" \
                    [list $got [llength $names] [lsort -unique [lmap x $names {expr {[lg_px $key 0 $x] * 1.04 + 2 < $share}}]] \
                          [expr {[llength [lsort -unique $names]] == $n}] \
                          [lsort -unique [lmap x $names {expr {![string match *...* $x] || [regexp {^.{3,}\.\.\..{3,}$} $x]}}]]] \
                    [list $w $n 1 1 1]
                if {$n >= 4} {
                    check "LG11 (display) ...and `db(vf(lp))+0`, which fits its share of $w px among $n, is WHOLE; the model keeps the whole names, which the readout bar shows" \
                        [list [lindex $names 1] [lindex [rw_legend $key] 0 3]] [list db(vf(lp))+0 db(vf(lp)/vf(div))+db(vf(div)/vf(lp))+db(vf(lp))+1]
                }
            }
        }
        lg_close $key
        ## the row of card 2019 among four at 683 px: its name is what is kept
        set key [lg_open lg11b [list $R_LP $R_DIV {expr vf(lp)-vf(div) plot 1 save 0} $short] $::RW_AC]
        rw_plot $key
        rw_width $key 683
        set nm [lindex [rw_drawn_names $key 0] 2]
        check "LG11 (display) the row `vf(lp)-vf(div)` among four at 683 px: drawn so that it can be read (it was `v...) |a|-|b|`: five characters of the name kept beside the mark), narrower than its share" \
            [list [expr {[string match {vf(*} $nm] && [string length [string map {{ |a|-|b|} {}} $nm]] >= 9}] [expr {[lg_px $key 0 $nm] * 1.04 + 2 < 683 / 4.0}]] {1 1}
        lg_close $key
    }
    group LG9 {
        set key [lg_open lg9 [list $R_LP {expr {db(vf("lp"))} plot 1 save 0}] $::RW_AC]
        rw_plot $key
        check "LG9 (display) the limit: an expression with a quote in it cannot be carried in a strip's name and keeps the viewer's own (`expr1`); it is drawn" \
            [list [rw_legend $key] [pcall wviewer::undrawn $key]] {{lp expr1} {}}
        lg_close $key
    }
    group LG7 {
        set key [lg_open lg7 [list $R_LP] $::RW_AC]
        rw_plot $key
        pcall ase::session_update $key [dict replace [ase::session_state $key] outputs [list $R_LP $R_DB]]
        rw_plot $key
        set a [rw_legend $key]
        rw_key $key <Key-u>
        set b [rw_legend $key]
        rw_key $key <Key-U>
        check "LG7 (display) u takes the row's waveform off and U brings it back under its expression" \
            [list $a $b [rw_legend $key]] {{lp db(vf(lp))} lp {lp db(vf(lp))}}
        lg_close $key
    }
} else {
    puts "skip: LG6, LG7, LG9, LG11 and VC7 need a display (the strip's own text, u and U, the viewer's rule for a name it cannot carry, the session window's cells and status bar)"
}

# ----------------------------------------------------------------------------
# VC: the Value cell
# ----------------------------------------------------------------------------
group VC1 {
    set key [lg_open vc1 [list $R_LP $R_DIV $R_PH $R_DB] $::RW_BOTH]
    check "VC1 before any plot: the rows' cells read their Values" \
        [list [rw_cell $key phlp] [rw_cell $key db(vf(lp))] [rw_cell $key lp]] [list wave wave [ase::format_value [ase::ui::output_value $R_LP [ase::session_getattr $key results]]]]
    if {$GUI} {
        set top [ase::ui::window_for $key]
        set st0 [list [$top.status.stat cget -text] [expr {[winfo exists $top.why] && [winfo ismapped $top.why]}]]
    }
    rw_hush
    rw_plot $key
    check "VC1 the bench as saved (operating point, AC and transient ticked): the viewer shows the transient, and the Value cell of the ticked phase row reads `no curve` (it read `wave` beside its ticked box); so does the dB row's" \
        [list [rw_cell $key phlp] [rw_cell $key db(vf(lp))]] {{no curve} {no curve}}
    check "VC1 ...the rows that are drawn read as before, and the two lines of the Command window are said as before" \
        [list [rw_cell $key lp] [rw_legend $key] \
              [llength [rw_said {ase: cannot auto-plot 'phlp' (ph(lp)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows}]] \
              [llength [rw_said {ase: cannot auto-plot 'db(vf(lp))': Cannot plot vf(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows}]]] \
        [list [ase::format_value [ase::ui::output_value $R_LP [ase::session_getattr $key results]]] {{lp div}} 1 1]
    check "VC1 ...and the row's Value itself is `wave` as before: what sorts the rows and what the plot's rules read did not move" \
        [list [ase::ui::output_value $R_PH [ase::session_getattr $key results]] [ase::ui::value_rank [ase::ui::output_value $R_PH [ase::session_getattr $key results]]]] {wave 2}
    if {$GUI} {
        check "VC7 (display) the status word and the line over the status bar are as they were before the plot" \
            [list [$top.status.stat cget -text] [expr {[winfo exists $top.why] && [winfo ismapped $top.why]}]] $st0
        set tv $top.body.outs.tv
        set f [ttk::style lookup [$tv cget -style] -font]
        if {$f eq {}} { set f TkDefaultFont }
        check "VC7 (display) the words fit the Value column of the session window as it opens (their width in the pane's own font against the column's)" \
            [expr {[font measure $f {no curve}] + 8 <= [$tv column value -width]}] 1
    }
    # VC3
    rw_row_set $key phlp plot 0
    if {$GUI} { pcall ase::ui::populate $key ; update }
    check "VC3 the Plot box of the row unticked: its cell reads `wave` (a row that is not asked for a curve is not missing one)" [rw_cell $key phlp] wave
    rw_row_set $key phlp plot 1
    if {$GUI} { pcall ase::ui::populate $key ; update }
    check "VC3 ...ticked again, no plot made since: `no curve` again" [rw_cell $key phlp] {no curve}
    # VC2: the cure the line names, followed
    rw_analyses $key $::RW_AC
    if {$GUI} { pcall ase::ui::populate $key ; update }
    check "VC2 the cure of the line, first half (the transient unticked, the plot button not pressed yet): the viewer still shows the transient, and the cell still says `no curve`" \
        [rw_cell $key phlp] {no curve}
    # VC9: a press of the plot button that cannot plot leaves the record
    rename ::ase::ui::viewer_refused ::vc9_refused
    proc ::ase::ui::viewer_refused {args} { return 1 }
    rw_plot $key
    rename ::ase::ui::viewer_refused {}
    rename ::vc9_refused ::ase::ui::viewer_refused
    check "VC9 a press of the plot button that is refused before it plots (a campaign's point is waited for): the viewer shows what it showed, and the cell still says `no curve`" \
        [list [rw_cell $key phlp] [rw_legend $key]] {{no curve} {{lp div}}}
    rw_hush
    rw_plot $key
    ## (issue 2071: the dB row on its own strip, between the signals' and the phase's)
    check "VC2 ...second half, the plot button: the row is drawn and its cell reads `wave` again; no line is said" \
        [list [rw_cell $key phlp] [rw_cell $key db(vf(lp))] [rw_legend $key] [rw_said {ase: cannot auto-plot*}]] {wave wave {{lp div} db(vf(lp)) phlp} {}}
    # VC6
    set k2 [rw_session vc6 [list $R_LP $R_PH] $::RW_BOTH]
    check "VC6 another session on a bench of the same rows, which has made no plot: its phase row reads `wave`; and this one's record is its own" \
        [list [pcall ase::ui::value_cell $k2 $R_PH [ase::session_getattr $k2 results]] [pcall ase::ui::nocurve_rows $k2] [pcall ase::ui::nocurve_rows $key]] {wave {} {}}
    catch {ase::session_close $k2}
    # VC8
    rw_analyses $key $::RW_BOTH
    rw_plot $key
    set had [pcall ase::ui::nocurve_rows $key]
    lg_close $key
    check "VC8 the record of a session (the rows of its last plot with no curve) goes with its window" \
        [list $had [expr {$GUI ? [pcall ase::ui::nocurve_rows $key] : {}}]] {{phlp db(vf(lp))} {}}
}

group VC4 {
    set outs [list $R_LP]
    for {set i 0} {$i < 30} {incr i} { lappend outs [list name p$i expr "ph(lp)+$i" plot 1 save 0] }
    set key [lg_open vc4 $outs $::RW_BOTH]
    rw_plot $key
    set cells {}
    for {set i 0} {$i < 30} {incr i} { lappend cells [rw_cell $key p$i] }
    check "VC4 thirty ticked rows of the AC analysis under a transient in view: every one of the thirty cells says `no curve`" \
        [lsort -unique $cells] {{no curve}}
    lg_close $key
}

if {!$GUI} {
    group VC5 {
        set key [lg_open vc5 [list $R_LP $R_DIV] $::RW_AC]
        ## the viewer refuses one of the rows (a text it cannot read)
        rename ::wviewer::add_trace ::vc5_add
        proc ::wviewer::add_trace {token gi rpn args} {
            if {$rpn eq {div}} { wviewer::owner_take $token ; return "unknown token 'div' (not an operator/function, number or raw variable)" }
            return [::vc5_add $token $gi $rpn {*}$args]
        }
        rw_hush
        rw_plot $key
        rename ::wviewer::add_trace {}
        rename ::vc5_add ::wviewer::add_trace
        check "VC5 (no display) a ticked row the viewer itself refuses: its line is said as before, and the row is among the rows with no curve, so that a cell that read `wave` says it" \
            [list [llength [rw_said {ase: cannot auto-plot 'div': unknown token*}]] [pcall ase::ui::nocurve_rows $key] \
                  [pcall ase::ui::value_cell $key {name div expr div plot 1} {div wave}]] {1 div {no curve}}
        lg_close $key
    }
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
