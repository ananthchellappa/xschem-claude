# test_text_edge_line_2310.tcl -- issue 2310 (doc/claude/issues/2310-*.md): a text with an
# edge on the edge of a selection rectangle is named by itself in the session log.
#
# A rectangle's line (`xschem select_inside ...`, issue 2251) is proved in the session's
# view. A text is held by its box, and the box is measured with the view's font: at another
# zoom its edges lie elsewhere. A rectangle given again at another zoom, or in a window of
# another size, left a text the session had taken, or took a text the session had left.
# Behind the rectangle's line the log's file now names every text the rectangle decided:
# each text its area holds or touches, and each within a part of the text's own box outside
# it, with the mark the session ended with: `xschem select text <n>` or
# `xschem select text <n> clear`.
#
#   N2310-C*  every arm: the command the new line is (`xschem select text <n> [clear]`)
#   N2310-M*  the fixture, measured: the right edge of the bench's text at two zooms, and the
#             area that holds the text at one and not at the other
#   N2310-T*  the rectangle with its edge on the text's edge, the lines, what the Command
#             window is shown, and the log given again AT THE OTHER ZOOM in this xschem, in
#             a fresh xschem on this display and in a fresh xschem without a display, with
#             the Delete key, `u` and the redo after it in each: the text taken (a plain
#             rectangle; a rectangle dragged out past the text and back), the text left
#             out by a hair, the text touched by a hair (dragged to the left), the text
#             taken off the selection (Alt held)
#   N2310-B*  a rectangle that reaches no text writes its one line; one that holds a text
#             well inside names it; where the band of a text's own box ends outside it
#   N2310-S*  the same line from a rectangle with Shift held, one level down, in a second tab
#   N2310-K*  kinds of text (three sizes, a centred one, a turned one), each at the two zooms
#             of this display that move an edge of its box most: a rectangle that HOLDS the
#             text at one zoom with that edge further inside than the band, given again at
#             the other zoom in a window of another size; and the text left out the same way
#   N2310-L*  the limit that stays, pinned: a rectangle that takes what it TOUCHES and a
#             text further from it than the band at the session's view
#
# Rows M, T, B, S, K and L read the session log and start a second xschem on this xschem's
# display: they run with --logdir (run_suites.sh --logdir, and the display lane of the full
# regression). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R15-N-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name text_edge_line_2310
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the drags below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0

# The bench of this suite: the fixture's, with a free wire and a text far to the right of the
# fixture's own objects (a file of the scratch folder; every rectangle below begins right of
# x = 700, where the fixture has nothing). The text is the bench's only one: its number is 0.
set TB_PLAIN $TB0
proc bench_with_text {x0} {
    set f [open $::TB w] ; fconfigure $f -translation binary
    puts -nonewline $f $::TB_PLAIN
    puts $f "N 920 120 980 120 {}"
    puts $f "T {hello edge} $x0 60 0 0 0.4 0.4 {}"
    close $f
    set ::TB0 [rbin $::TB]
}
bench_with_text 900
set BLK [file join $scratch blk.sch]
set BLK_PLAIN [rbin $BLK]
proc block_with_text {x0} {
    set f [open $::BLK w] ; fconfigure $f -translation binary
    puts -nonewline $f $::BLK_PLAIN
    if {$x0 ne {}} { puts $f "N 920 120 980 120 {}" ; puts $f "T {hello edge} $x0 60 0 0 0.4 0.4 {}" }
    close $f
}
# a bench with one text of a kind (its line of the file) and free wires
proc bench_kind {tline wires} {
    set f [open $::TB w] ; fconfigure $f -translation binary
    puts -nonewline $f $::TB_PLAIN
    foreach w $wires { puts $f "N $w {}" }
    puts $f $tline
    close $f
    set ::TB0 [rbin $::TB]
}
# the box of the bench's text at the view in force, and the edge of one of its far sides
# (x: the right one, y: the lower one) as the command's own test gives it (bisection)
proc box_now {} { xschem unselect_all ; xschem select text 0 fast nodraw ; set b [xschem get bbox_selected] ; xschem unselect_all ; return $b }
proc far_edge {k box} {
    lassign $box x1 y1 x2 y2
    if {$k eq {x}} { set lo [expr {($x1 + $x2) / 2.0}] ; set hi [expr {$x2 + 150.0}] } else { set lo [expr {($y1 + $y2) / 2.0}] ; set hi [expr {$y2 + 150.0}] }
    for {set i 0} {$i < 44} {incr i} {
        set mid [expr {($lo + $hi) / 2.0}]
        xschem unselect_all
        if {$k eq {x}} { xschem select_inside [expr {$x1 - 150}] [expr {$y1 - 150}] $mid [expr {$y2 + 150}] } \
        else           { xschem select_inside [expr {$x1 - 150}] [expr {$y1 - 150}] [expr {$x2 + 150}] $mid }
        if {[has_text]} { set hi $mid } else { set lo $mid }
    }
    xschem unselect_all
    return $hi
}
# A kind of text measured at several zooms: for every ordered pair of them (the session's
# view, the replay's view) and both far sides, how far the side's edge lies further out at
# the replay's view, as a part of the box. Returns the pair and side where that part is
# largest, counted in the box of either view (the smaller of the two figures decides):
# {part side zs zr es er dim box-at-zs box-at-zr part-of-the-box-at-zr dim-at-zr}.
proc kind_measure {tline zooms {sides {x y}}} {
    bench_kind $tline {}
    begin $::PL_USER
    xschem log_action -suppress push
    set m {}
    foreach z $zooms {
        xschem origin - - $z ; update idletasks
        set b [box_now]
        lappend m [list $z $b [far_edge x $b] [far_edge y $b]]
    }
    xschem log_action -suppress pop
    set best {}
    foreach a $m { foreach b $m {
        lassign $a za ba eax eay ; lassign $b zb bb ebx eby
        if {$za == $zb} continue
        lassign $ba x1 y1 x2 y2 ; lassign $bb u1 v1 u2 v2
        foreach {k ea eb dim dimb} [list x $eax $ebx [expr {$x2 - $x1}] [expr {$u2 - $u1}] y $eay $eby [expr {$y2 - $y1}] [expr {$v2 - $v1}]] {
            if {$dim <= 0 || $dimb <= 0 || $k ni $sides} continue
            set part [expr {($eb - $ea) / $dim}] ; set partb [expr {($eb - $ea) / $dimb}]
            set least [expr {min($part, $partb)}]
            if {$best eq {} || $least > min([lindex $best 0], [lindex $best 9])} { set best [list $part $k $za $zb $ea $eb $dim $ba $bb $partb $dimb] }
        }
    } }
    return $best
}
# a view at an exact zoom that shows the corner (cx,cy) of the sheet 60 pixels inside the
# window and has a pixel on the edge `e` of the side `k`
proc kind_view {z cx cy k e} {
    set o "xschem origin \[expr {60.0 * $z - ($cx)}\] \[expr {60.0 * $z - ($cy)}\] $z ; update idletasks ; "
    if {$k eq {x}} { append o "xschem origin \[expr {round(($e + \[xschem get xorigin\]) / $z) * $z - ($e)}\] - $z" } \
    else           { append o "xschem origin - \[expr {round(($e + \[xschem get yorigin\]) / $z) * $z - ($e)}\] $z" }
    return "$o ; update idletasks"
}

# is the bench's text selected, is the free wire
proc has_text {} { expr {[lsearch -exact -index 0 [xschem selection] text] >= 0} }
proc has_wire {st} { expr {[lsearch -exact [dict get $st sel] {wire {920 120 980 120}}] >= 0} }
proc texts_sel {st} { set n 0 ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {text}} { incr n } } ; return $n }
# the right edge at which an area takes the text, at the view in force (bisection)
proc text_edge {} {
    set lo 860.0 ; set hi 1400.0
    for {set i 0} {$i < 48} {incr i} {
        set mid [expr {($lo + $hi) / 2.0}]
        xschem unselect_all
        xschem select_inside 860 20 $mid 110
        if {[has_text]} { set hi $mid } else { set lo $mid }
    }
    xschem unselect_all
    return $hi
}
# A view at an exact zoom whose pixel grid has a pixel at the sheet's x = 990: the edge of
# every rectangle below. A script, carried out in the session and in the fresh xschems alike.
set XS 990.0
proc view_at {z} { return "xschem origin \[expr {round((990.0 + \[xschem get xorigin\]) / $z) * $z - 990.0}\] - $z ; update idletasks" }
# one key further on. The Delete key; then what stands in the text's place is asked by an
# area far round it (the text selected: it is there)
set DELQ {pl_hover 275 70 ; pl_key 65535 ; xschem unselect_all ; xschem select_inside 700 -20 1300 200}
set UQ   {pl_key 117 ; xschem unselect_all ; xschem select_inside 700 -20 1300 200}
set RQ   {pl_key 85 1 ; xschem unselect_all ; xschem select_inside 700 -20 1300 200}

# what the Command window is told: every line handed to ciw_echo is noted and handed on
set ::shown {} ; set ::shown_steps {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2310
    proc ciw_echo {line {tag {}}} { lappend ::shown $line ; catch {ciw_echo_2310 $line $tag} ; return }
}
proc told {steps} { set ::shown {} ; uplevel #0 $steps ; update idletasks ; set ::shown_steps $::shown }
proc shown_of {pat} { set n 0 ; foreach l $::shown_steps { if {[string match $pat $l]} { incr n } } ; return $n }
proc lines_of {lines pat} { set n 0 ; foreach l $lines { if {[string match $pat $l]} { incr n } } ; return $n }

# A fresh xschem ON THIS DISPLAY (the helper's pl_fresh starts one without a display): the
# same child, the same answer
set te_fresh_n 0
proc te_fresh_gui {lines pre post} {
    set d [file join $::scratch freshgui_[incr ::te_fresh_n]]
    file mkdir $d
    set lf [file join $d lines.log] ; set of [file join $d out.txt]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    set ::env(T2249_CHILD) $lf ; set ::env(T2249_BENCH) $::TB ; set ::env(T2249_DEFS) $::XSCHEM_LIBRARY_DEFS
    set ::env(T2249_PRE) $pre ; set ::env(T2249_POST) $post
    set rc [catch {exec timeout 150 [info nameofexecutable] --pipe -q --nolog \
                       --script $::PL_SUITE > $of 2>@1} err]
    foreach v {T2249_CHILD T2249_BENCH T2249_DEFS T2249_PRE T2249_POST} { unset ::env($v) }
    set out {} ; catch { set fd [open $of] ; set out [read $fd] ; close $fd }
    set clean -1 ; set end {} ; set steps {} ; set view {}
    foreach l [split $out \n] {
        if {[regexp {^CHILD replay (\d+)$} $l -> clean]} continue
        if {[regexp {^CHILD view (.*)$} $l -> view]} continue
        if {[regexp {^CHILD end (.*)$} $l -> end]} continue
        if {[regexp {^CHILD step \d+ RAISED} $l]} { lappend steps $l ; continue }
        if {[regexp {^CHILD step \d+ (.*)$} $l -> s]} { lappend steps $s }
    }
    catch {file delete $lf} ; catch {file delete $of} ; catch {file delete $d}
    list [expr {!$rc}] $clean $end $steps $view
}
# The session at the view `vs`: the steps, then the further steps. Its lines given again AT
# THE VIEW `vr`, with the further steps after them: in this xschem on the bench as saved, in
# a fresh xschem on this display (not for the rows that only count lines: `gui` 0), in a
# fresh xschem without a display.
# `kidpre`: a script the fresh xschem on this display carries out before `vr` (another window
# size than the session's).
# Returns a dict: lines sess more (the session's states after each further step) raised
# inproc inmore (this xschem's replay) children (the two fresh ones, as pl_fresh answers).
proc te_session {settings vs steps further vr {gui 1} {kidpre {}}} {
    begin $settings ; uplevel #0 $vs ; update idletasks
    xschem log_action {# end of the steps}
    set n0 [logsize]
    uplevel #0 $steps ; update idletasks
    set sess [pl_state]
    xschem log_action {# end of the steps}
    set lines [loggained $n0]
    set fs {}
    foreach st $further { uplevel #0 $st ; update idletasks ; lappend fs [pl_state] }
    catch {xschem abort_operation} ; esc ; esc
    set lf [file join $::scratch replay_2310.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    begin $settings ; uplevel #0 $vr ; update idletasks
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set here [pl_state]
    set hs {}
    foreach st $further { uplevel #0 $st ; update idletasks ; lappend hs [pl_state] }
    catch {xschem abort_operation} ; esc ; esc
    catch {file delete $lf}
    set kids {}
    if {$gui} { lappend kids [te_fresh_gui $lines "$settings ; $kidpre ; $vr" $further] }
    lappend kids [pl_fresh $lines "$settings ; $vr" $further]
    dict create lines $lines sess $sess more $fs raised $rc inproc $here inmore $hs children $kids
}
# 1 when the three replays ended where the session ended and every further step ended in each
# of them where it ended in the session
proc te_same {r} {
    set sess [dict get $r sess] ; set more [dict get $r more]
    if {[dict get $r raised] || $sess ne [dict get $r inproc] || $more ne [dict get $r inmore]} { return 0 }
    foreach c [dict get $r children] {
        lassign $c ran clean end steps
        if {!$ran || $clean != 1 || $sess ne $end || $more ne $steps} { return 0 }
    }
    return 1
}
proc te_why {r} {
    set sess [dict get $r sess] ; set more [dict get $r more]
    set o "lines {[dict get $r lines]}"
    if {[dict get $r raised]} { append o " ; the replay here raised" }
    if {$sess ne [dict get $r inproc]} { append o " ; session sel {[dict get $sess sel]} replay here sel {[dict get [dict get $r inproc] sel]}" }
    if {$more ne [dict get $r inmore]} { append o " ; further here differs" }
    set i 0
    foreach c [dict get $r children] {
        lassign $c ran clean end steps view
        set es {} ; catch { set es [dict get $end sel] }
        append o " ; fresh xschem $i (zoom $view): ran $ran, replay clean $clean, sel {$es}, further same [expr {$more eq $steps}]"
        incr i
    }
    return $o
}

# ── every arm: the command the new line is ──────────────────────────────────────────────
group C {
    begin $PL_USER
    set n [xschem get texts]
    xschem unselect_all ; xschem select text 0 ; set a [has_text]
    xschem zoom_in ; xschem zoom_in
    xschem select text 0 clear ; set b [has_text]
    xschem zoom_out ; xschem zoom_out ; xschem zoom_out
    xschem select text 0 ; set c [has_text]
    xschem unselect_all
    check "N2310-C1 the command the new line is: the bench holds one text; `xschem select text 0` selects it by its number, `xschem select text 0 clear` given two zoom steps further in lets it go, and three steps out it is selected by its number again: no area and no font is asked" \
        [list $n $a $b $c] {1 1 0 1}
}

if {[logfile] eq {} || !$GUI} {
    puts "skip: N2310-M N2310-T N2310-B N2310-S N2310-K N2310-L rows -- they read the session log and start a second xschem on this one's display; they run with --logdir and on the display lane of the full regression"
} else {
    # THE FIXTURE, MEASURED. The text's right edge at several zooms; the two zooms where it
    # lies furthest apart are the views A (the text narrowest) and B (widest), and the text
    # is put so that its edge lies as far left of x = 990 at A as right of it at B.
    set ST0 $::select_touch ; set IS0 $::incremental_select
    begin $PL_USER
    set z0 [xschem get zoom]
    set meas {}
    xschem log_action -suppress push      ;# the areas tried below are no lines of a session
    foreach fz {1.0 1.07 1.15 1.2 1.3 1.44 1.6 1.73 2.0} {
        set z [expr {$z0 * $fz}]
        xschem origin - - $z
        lappend meas [list [text_edge] $z]
    }
    xschem log_action -suppress pop
    set meas [lsort -real -index 0 $meas]
    lassign [lindex $meas 0] eA zA
    lassign [lindex $meas end] eB zB
    set D [expr {$eB - $eA}]
    puts "note: the text's right edge at [llength $meas] zooms from [format %.5g $z0] up: least [format %.4f $eA] at zoom [format %.5g $zA], most [format %.4f $eB] at zoom [format %.5g $zB], apart by [format %.4f $D]; the text is [format %.3f [expr {$eA - 900.0}]] to [format %.3f [expr {$eB - 900.0}]] wide"
    set Wmax [expr {$eB - 900.0}]
    if {$D < 0.02} {
        puts "skip: N2310-M N2310-T N2310-B N2310-S rows -- on this display the text's box does not move with the zoom (its right edge lies within [format %.4f $D] sheet units at every zoom tried): there is no edge for a rectangle to meet"
    } elseif {$Wmax >= 180.0 || $D >= ($eA - 900.0) / 16.0} {
        puts "skip: N2310-M N2310-T N2310-B N2310-S rows -- on this display the text is [format %.2f $Wmax] sheet units wide and its right edge moves by [format %.2f $D] over the zooms tried: the rectangles of these rows are laid out for a text narrower than 180 whose edge moves by less than a sixteenth of its width"
    } else {
        set X0 [format %.6f [expr {900.0 + $XS - $D / 2.0 - $eA}]]
        set W [expr {$eA - 900.0}]
        bench_with_text $X0
        set VA [view_at $zA] ; set VB [view_at $zB]

        group M {
            begin $PL_USER ; uplevel #0 $VA
            xschem unselect_all ; xschem select_inside 760 20 $XS 150 ; set inA [has_text]
            xschem unselect_all ; xschem select_inside $XS 20 1100 150 touch ; set tA [has_text]
            uplevel #0 $VB
            xschem unselect_all ; xschem select_inside 760 20 $XS 150 ; set inB [has_text]
            xschem unselect_all ; xschem select_inside $XS 20 1100 150 touch ; set tB [has_text]
            xschem unselect_all
            check "N2310-M1 the fixture: the text's right edge lies at two different places at two zooms of this display (apart by more than 0.02 sheet units), and with the text put between them an area that ends at x = 990 HOLDS the text at view A and does not at view B, and an area that begins at x = 990 TOUCHES it at view B and does not at view A" \
                [list [expr {$D > 0.02}] $inA $inB $tA $tB] {1 1 0 0 1}
        }

        group T {
            # a plain rectangle whose right edge lies on the text's edge
            set r [te_session $PL_USER $VA "told {pl_drag 760 20 $XS 150}" [list $DELQ $UQ $RQ] $VB]
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-T1 at view A a rectangle dragged from 760,20 to 990,150, its right edge on the text's edge: the session takes the text and the free wire; the file holds the rectangle's ONE line, `xschem select_inside <the four figures> replace nostretch`, and behind it `xschem select text 0`; the Command window is shown the rectangle's line once and not the text's; the log given again AT VIEW B (where the area does not hold the text) in this xschem, in a fresh xschem on this display and in one without a display ends as the session; the Delete key after it takes the text in all four (an area far round its place then selects nothing), `u` brings it back, the redo takes it again" \
                [list [te_same $r] [texts_sel $sess] [has_wire $sess] [lines_of $lines {xschem select_inside * replace nostretch}] [lindex $lines end] [llength $lines] \
                      [shown_of {xschem select_inside *}] [shown_of {xschem select text*}] \
                      [texts_sel [lindex $more 0]] [texts_sel [lindex $more 1]] [texts_sel [lindex $more 2]]] \
                {1 1 1 1 {xschem select text 0} 2 1 0 0 1 0}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }

            # dragged out until the right edge passes the text's edge, and back to a shape that
            # holds nothing: with `incremental_select` on the text stays taken, and the one line
            # is the largest shape of the way, whose edge lies on the text's edge
            set way "told {pl_drag_via {{780 30} {$XS 110} {790 40}}}"
            set r [te_session "$PL_USER ; set ::incremental_select 1" $VA $way [list $DELQ $UQ] $VB]
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-T2 at view A, `incremental_select` on, a rectangle dragged out from 780,30 until its right edge passes the text's edge (990,110) and back to a shape that holds nothing: the session keeps the text taken; the file holds the ONE line of the largest shape of the way and behind it `xschem select text 0`; given again at view B in this xschem and in the two fresh ones the log ends with the text selected, the Delete key takes it in all four and `u` brings it back" \
                [list [te_same $r] [texts_sel $sess] [lines_of $lines {xschem select_inside *}] [lindex $lines end] [llength $lines] \
                      [texts_sel [lindex $more 0]] [texts_sel [lindex $more 1]]] \
                {1 1 1 {xschem select text 0} 2 0 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }

            # the other way round: the session at view B, where the area does not hold the text
            set r [te_session $PL_USER $VB "told {pl_drag 760 20 $XS 150}" [list $DELQ $UQ] $VA]
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-T3 the text LEFT OUT by a hair: at view B the same rectangle takes the free wire and leaves the text (its edge lies just past the rectangle's); the file holds the rectangle's one line and behind it `xschem select text 0 clear`; the Command window is not shown that line; given again AT VIEW A (where the area holds the text) the log ends with the wire alone selected in this xschem and in the two fresh ones; the Delete key takes the wire and the text stays in all four (the area far round its place selects the text), `u` gives the wire back" \
                [list [te_same $r] [texts_sel $sess] [has_wire $sess] [lines_of $lines {xschem select_inside * replace nostretch}] [lindex $lines end] [llength $lines] \
                      [shown_of {xschem select text*}] [texts_sel [lindex $more 0]] [has_wire [lindex $more 0]] [has_wire [lindex $more 1]]] \
                {1 0 1 1 {xschem select text 0 clear} 2 0 1 0 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }

            # touched by a hair: `select_touch` on, a rectangle dragged to the LEFT whose left
            # edge lies on the text's right edge
            set r [te_session "$PL_USER ; set ::select_touch 1" $VB "told {pl_drag 1100 150 $XS 20}" [list $DELQ $UQ] $VA]
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-T4 the text TOUCHED by a hair: at view B, `select_touch` on, a rectangle dragged to the LEFT from 1100,150 to 990,20 touches the text's right edge and takes the text; the file holds the rectangle's one line, which ends with `replace touch`, and behind it `xschem select text 0`; given again AT VIEW A (where that area does not touch the text) the log ends with the text selected in this xschem and in the two fresh ones, and the Delete key takes it in all four" \
                [list [te_same $r] [texts_sel $sess] [lines_of $lines {xschem select_inside * replace touch}] [lindex $lines end] [llength $lines] \
                      [texts_sel [lindex $more 0]] [texts_sel [lindex $more 1]]] \
                {1 1 1 {xschem select text 0} 2 0 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }

            # taken OFF the selection: everything selected, then a rectangle with Alt held
            set alt "pl_drag 700 -40 1300 200 ; told {pl_drag 760 20 $XS 150 8}"
            set r [te_session $PL_USER $VA $alt [list $DELQ $UQ] $VB]
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-T5 the text TAKEN OFF the selection: at view A the text and the wire selected by a wide rectangle, then a rectangle with Alt held whose right edge lies on the text's edge: the session ends with nothing selected; the file's last two lines are the unselecting rectangle's (`xschem select_inside <the four figures> 0`) and `xschem select text 0 clear`; given again at view B (where that area does not hold the text) the log ends with nothing selected in this xschem and in the two fresh ones, and the Delete key after it takes nothing (the text stays)" \
                [list [te_same $r] [llength [dict get $sess sel]] [string match {xschem select_inside * 0} [lindex $lines end-1]] [lindex $lines end] \
                      [shown_of {xschem select text*}] [texts_sel [lindex $more 0]] [has_wire [lindex $more 0]]] \
                {1 0 1 {xschem select text 0 clear} 0 1 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }
        }

        group B {
            # a rectangle that reaches no text writes its line alone, as before; one that holds
            # a text names it, wherever in the area the text lies
            set r [te_session $PL_USER $VA {pl_click 200 0 ; pl_drag -60 -130 60 130} [list $DELQ] $VB 0]
            set l1 [dict get $r lines]
            set r2 [te_session $PL_USER $VA {pl_drag 700 -40 1300 200} [list $DELQ] $VB 0]
            set l2 [dict get $r2 lines]
            check "N2310-B1 a rectangle that reaches no text writes what it wrote: R1 clicked and a rectangle round V1's column (no text in it or near it): the rectangle's ONE line behind the click's and the press's, and no line that names a text; a rectangle far round the text and the wire (700,-40 to 1300,200), which HOLDS the text well inside: its one line and behind it `xschem select text 0`, with the text and the wire selected; both given again at view B (in this xschem and in a fresh one without a display) end as the session" \
                [list [te_same $r] [string match {xschem select_inside * replace nostretch} [lindex $l1 end]] [lines_of $l1 {xschem select_inside *}] [lines_of $l1 {xschem select text*}] \
                      [te_same $r2] [llength $l2] [lines_of $l2 {xschem select_inside * replace nostretch}] [lindex $l2 end] [texts_sel [dict get $r2 sess]]] \
                {1 1 1 0 1 2 1 {xschem select text 0} 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }
            if {![te_same $r2]} { puts "FAIL-why: [te_why $r2]" }

            # where the band ends, outside the rectangle: a part of the text's own width between
            # the rectangle's edge and the text's (a second free wire left of the text is what
            # the rectangle takes)
            bench_kind {T {hello edge} 900 60 0 0 0.4 0.4 {}} {{770 120 820 120}}
            begin $PL_USER ; xschem log_action -suppress push
            uplevel #0 $VA
            lassign [box_now] bx1 by1 bx2 by2
            xschem log_action -suppress pop
            set bw [expr {$bx2 - $bx1}]
            set near [format %.3f [expr {$bx1 - $bw / 16.0}]]
            set far  [format %.3f [expr {$bx1 - $bw / 2.0}]]
            set r [te_session $PL_USER $VA "pl_drag 740 20 $near 150" {} $VB 0]
            set l1 [dict get $r lines]
            set r2 [te_session $PL_USER $VA "pl_drag 740 20 $far 150" {} $VB 0]
            set l2 [dict get $r2 lines]
            bench_with_text $X0
            check "N2310-B2 where the band ends: a rectangle whose right edge lies a sixteenth of the text's own width short of the text's left edge takes the free wire beside the text, leaves the text, and names it behind its line (`xschem select text 0 clear`); one whose edge lies half of that width short of it writes its one line alone; both given again at view B (in this xschem and in a fresh one without a display) end as the session" \
                [list [expr {$bw > 20.0 && $far > 830.0}] [te_same $r] [texts_sel [dict get $r sess]] [llength [dict get [dict get $r sess] sel]] [lindex $l1 end] [llength $l1] \
                      [te_same $r2] [texts_sel [dict get $r2 sess]] [llength [dict get [dict get $r2 sess] sel]] [lines_of $l2 {xschem select text*}] [llength $l2]] \
                {1 1 0 1 {xschem select text 0 clear} 2 1 0 1 0 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }
            if {![te_same $r2]} { puts "FAIL-why: [te_why $r2]" }
        }

        group S {
            # with Shift held the rectangle adds to what is selected
            set r [te_session $PL_USER $VA "pl_click 200 0 ; told {pl_drag 760 20 $XS 150 1}" [list $DELQ $UQ $RQ] $VB]
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-S1 with SHIFT held: R1 clicked, then at view A a rectangle with Shift held whose right edge lies on the text's edge: the session ends with R1, the free wire and the text selected; the file's last two lines are the rectangle's (it ends with `nostretch` and has no `replace`) and `xschem select text 0`; given again at view B the log ends as the session in this xschem and in the two fresh ones, the Delete key takes the text in all four and `u` brings it back" \
                [list [te_same $r] [texts_sel $sess] [has_wire $sess] [expr {[lsearch -exact [dict get $sess sel] {inst R1}] >= 0}] \
                      [string match {xschem select_inside * nostretch} [lindex $lines end-1]] [regexp { replace} [lindex $lines end-1]] [lindex $lines end] \
                      [texts_sel [lindex $more 0]] [texts_sel [lindex $more 1]]] \
                {1 1 1 1 1 0 {xschem select text 0} 0 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }

            # one level down: the block's sheet holds the same wire and text
            block_with_text $X0
            set ::lvl {}
            set r [te_session $PL_USER {} "pl_click 500 0 ; pl_key 101 ; update idletasks ; set ::lvl \[at\] ; $VA ; told {pl_drag 760 20 $XS 150}" [list $DELQ $UQ $RQ] $VB]
            block_with_text {}
            set lines [dict get $r lines] ; set sess [dict get $r sess] ; set more [dict get $r more]
            check "N2310-S2 ONE LEVEL DOWN: the block x1 clicked, the key `e`, and on the block's sheet at view A the rectangle whose right edge lies on the text's edge: the session, one level down, takes the text and the free wire; the file's last two lines are the rectangle's and `xschem select text 0`; the log given again (the click, the way down, the rectangle, the text's line) ends as the session in this xschem and in the two fresh ones, the Delete key takes the text in all four and `u` brings it back" \
                [list [te_same $r] $::lvl [texts_sel $sess] [has_wire $sess] [string match {xschem select_inside * replace nostretch} [lindex $lines end-1]] [lindex $lines end] \
                      [texts_sel [lindex $more 0]] [texts_sel [lindex $more 1]]] \
                {1 {1 blk.sch} 1 1 1 {xschem select text 0} 0 1}
            if {![te_same $r]} { puts "FAIL-why: [te_why $r]" }

            # in a second tab: a sheet of the same content opened there, the rectangle dragged in
            # that tab; its lines given again on the bench (opening a tab by a script has no line)
            set tabs0 $::tabbed_interface
            set TB2 [file join $scratch second.sch]
            set f [open $TB2 w] ; fconfigure $f -translation binary ; puts -nonewline $f $::TB0 ; close $f
            set ::tabbed_interface 1 ; setup_tabbed_interface ; update
            begin $PL_USER
            xschem load_new_window $TB2 ; update ; after 200 ; update
            set w2 [lindex [lindex [xschem windows] end] 0]
            set nwin [llength [xschem windows]]
            uplevel #0 $VA ; update idletasks
            xschem log_action {# end of the steps} ; set n0 [logsize]
            lassign [pl_scr 760 20] sx sy
            xschem callback $w2 6 $sx $sy 0 0 0 0 ; xschem callback $w2 4 $sx $sy 0 1 0 0
            for {set i 1} {$i <= 6} {incr i} {
                lassign [pl_scr [expr {760 + ($XS - 760) * $i / 6.0}] [expr {20 + 130 * $i / 6.0}]] px py
                xschem callback $w2 6 $px $py 0 0 0 256
            }
            xschem callback $w2 5 $px $py 0 1 0 256 ; update idletasks
            set sess [pl_state]
            xschem log_action {# end of the steps}
            set lines [loggained $n0]
            set guard 0
            while {[llength [xschem windows]] > 1 && [incr guard] < 12} {
                foreach e [xschem windows] {
                    set w [lindex $e 0]
                    if {$w eq {.drw}} { continue }
                    catch {xschem new_schematic switch $w} ; catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
                    catch {xschem new_schematic destroy $w {}} ; catch {update}
                }
            }
            catch {xschem new_schematic switch .drw} ; catch {xschem set_modify 0}
            set left [llength [xschem windows]]
            set lf [file join $scratch replay_tab.log] ; set f [open $lf w] ; puts $f [join $lines \n] ; close $f
            begin $PL_USER ; uplevel #0 $VB ; update idletasks
            set rc [catch {replay_action_log $lf} err] ; update idletasks
            set here [pl_state]
            catch {xschem abort_operation} ; esc ; esc
            file delete $lf
            set kid [pl_fresh $lines "$PL_USER ; $VB" {}]
            set ::tabbed_interface $tabs0 ; setup_tabbed_interface ; update
            file delete $TB2
            check "N2310-S3 IN A SECOND TAB: a sheet of the bench's content opened in a second tab, and there at view A the rectangle whose right edge lies on the text's edge: two tabs stand, the session takes the text and the free wire in the second, and the file gains the rectangle's ONE line and `xschem select text 0`, as in the first; the tab closed, the two lines given again on the bench at view B end as the session, here and in a fresh xschem" \
                [list $nwin $left [texts_sel $sess] [has_wire $sess] [llength $lines] [string match {xschem select_inside * replace nostretch} [lindex $lines 0]] [lindex $lines end] \
                      $rc [expr {$sess eq $here}] [expr {[lindex $kid 1] == 1 && [lindex $kid 2] eq $sess}]] \
                {2 1 1 1 2 1 {xschem select text 0} 0 1 1}
        }
    }

    # THE KINDS OF TEXT AT TWO VIEWS. A rectangle that takes what it holds has the end state of
    # every text its area reaches in the file, so its lines end as the session at any view. Each
    # kind of text is measured at several zooms; the two where a far edge of its box moves most
    # are the session's view and the replay's, and the rectangle's edge is put between the two
    # places of that edge, further from the session's than an eighth of the box.
    # (the texts stand far right of the fixture's objects: at a zoom that shows a text a few
    # pixels high a press takes what lies within some hundred sheet units of it, so the
    # rectangle's corner and the free wire in it keep a distance that grows with the zoom)
    set KZ [list $z0 2.0 4.0 6.0 8.0 11.0 16.0 23.0 32.0 46.0]
    set kinds [list \
        K1 {of size 0.2}          {T {hello edge} 4000 0 0 0 0.2 0.2 {}} \
        K2 {of size 0.4}          {T {hello edge} 4000 0 0 0 0.4 0.4 {}} \
        K3 {of size 1}            {T {hello edge} 4000 0 0 0 1 1 {}} \
        K4 {of size 0.4, centred} {T {hello edge} 4000 0 0 0 0.4 0.4 {hcenter=true}} \
        K5 {of size 0.4, turned}  {T {hello edge} 4000 0 1 0 0.4 0.4 {}}]
    set limit_case {}
    set kidpre {catch {wm geometry . 780x580 ; update ; after 100 ; update} ; xschem zoom_full}
    group K {
        foreach {tag what tline} $kinds {
            set best [kind_measure $tline $KZ]
            lassign $best part k zs zr es er dim bs br partr dimr
            lassign $bs sx1 sy1 sx2 sy2 ; lassign $br rx1 ry1 rx2 ry2
            puts "note: a text $what: its [expr {$k eq {x} ? {right} : {lower}}] edge lies at [format %.3f $es] at zoom [format %.5g $zs] and at [format %.3f $er] at zoom [format %.5g $zr]: [format %.3f $part] of the box there ([format %.3f $dim]), [format %.3f $partr] of the box here ([format %.3f $dimr])"
            if {$part < 0.16 || $partr < 0.16} {
                puts "skip: N2310-$tag -- on this display no two of the zooms tried move an edge of a text $what further than an eighth of its box (the most: [format %.3f $part] and [format %.3f $partr]); the band alone covers it here (rows T1 to T5)"
                continue
            }
            set x1 [expr {min($sx1,$rx1)}] ; set y1 [expr {min($sy1,$ry1)}] ; set x2 [expr {max($sx2,$rx2)}] ; set y2 [expr {max($sy2,$ry2)}]
            set anchor [expr {$sx1 - 0.01 <= 4000 && 4000 <= $sx2 + 0.01 && $sy1 - 0.01 <= 0 && 0 <= $sy2 + 0.01 && $rx1 - 0.01 <= 4000 && 4000 <= $rx2 + 0.01 && $ry1 - 0.01 <= 0 && 0 <= $ry2 + 0.01}]
            set far "xschem unselect_all ; xschem select_inside [expr {$x1 - 3000.0}] [expr {$y1 - 3000.0}] [expr {$x2 + 3000.0}] [expr {$y2 + 3000.0}]"
            set DK "pl_hover 275 70 ; pl_key 65535 ; $far" ; set UK "pl_key 117 ; $far" ; set RK "pl_key 85 1 ; $far"
            # one session: the view's zoom z, the rectangle's edge E on the side k, the replay's zoom
            # (it goes on with the Delete key, `u` and the redo, each followed by an area far
            # round the text that asks what stands there)
            set one {{z E zo} {
                global x1 y1 x2 y2 k tline DK UK RK kidpre PL_USER
                set m [expr {40.0 * $z + 80.0}]
                set cx [expr {$x1 - $m}] ; set cy [expr {$y1 - $m}]
                bench_kind $tline [list "[expr {$x1 - $m / 2.0 - 10.0}] [expr {$y1 - $m / 2.0}] [expr {$x1 - $m / 2.0 + 10.0}] [expr {$y1 - $m / 2.0}]"]
                if {$k eq {x}} { set p [list $E [expr {$y2 + $m}]] } else { set p [list [expr {$x2 + $m}] $E] }
                te_session $PL_USER [kind_view $z $cx $cy $k $E] "told {pl_drag $cx $cy $p}" [list $DK $UK $RK] "xschem origin - - $zo ; update idletasks" 1 $kidpre
            }}
            # the text TAKEN at the session's view, its edge inside the rectangle's by more than
            # an eighth of the box; at the replay's view the edge lies past the rectangle's
            set Ea [expr {($es + $dim / 8.0 + $er) / 2.0}]
            set ra [apply $one $zs $Ea $zr]
            set la [dict get $ra lines] ; set sa [dict get $ra sess] ; set ma [dict get $ra more]
            # the text LEFT OUT at the session's view (the other of the two zooms), its edge past
            # the rectangle's by more than an eighth of the box; at the replay's view it is inside
            set Eb [expr {($es + $er - $dimr / 8.0) / 2.0}]
            set rb [apply $one $zr $Eb $zs]
            set lb [dict get $rb lines] ; set sb [dict get $rb sess] ; set mb [dict get $rb more]
            check "N2310-$tag a text $what and a rectangle that takes what it holds, at two views whose zooms move the text's edge by more than an eighth of its box. TAKEN: at the session's view the text lies inside the rectangle, its edge further from the rectangle's than that eighth; the file holds the rectangle's line and `xschem select text 0`; given again at the other view, where the text's box passes the rectangle's edge (in this xschem, in a fresh one on this display in a window of another size, in one without a display), the log ends as the session, the Delete key takes the text in all four and `u` brings it back. LEFT OUT: at the session's view the text's edge lies past the rectangle's by more than that eighth and the session takes the free wire alone; the file holds the rectangle's line and `xschem select text 0 clear`; given again at the other view, where the area holds the text, the log ends as the session in all, the Delete key leaves the text and `u` changes nothing of it. The text's box holds the text's own anchor at both views" \
                [list [te_same $ra] [texts_sel $sa] [lindex $la end] [llength $la] [texts_sel [lindex $ma 0]] [texts_sel [lindex $ma 1]] \
                      [te_same $rb] [texts_sel $sb] [lindex $lb end] [llength $lb] [texts_sel [lindex $mb 0]] [texts_sel [lindex $mb 1]] $anchor] \
                {1 1 {xschem select text 0} 2 0 1 1 0 {xschem select text 0 clear} 2 1 1 1}
            if {![te_same $ra]} { puts "FAIL-why: taken: [te_why $ra]" }
            if {![te_same $rb]} { puts "FAIL-why: left out: [te_why $rb]" }

        }
    }

    # THE LIMIT THAT STAYS, pinned: a rectangle that takes what it TOUCHES and a text that lies
    # further from it than an eighth of the text's box at the session's view
    group L {
        # the right edge of the text of size 0.4, at the two zooms that move it most
        set tline {T {hello edge} 4000 0 0 0 0.4 0.4 {}} ; set what {of size 0.4}
        set best [kind_measure $tline $KZ x]
        if {$best ne {} && [lindex $best 0] >= 0.16} {
            lassign $best part k zs zr es er dim bs br
            lassign $bs sx1 sy1 sx2 sy2 ; lassign $br rx1 ry1 rx2 ry2
            set limit_case [list $tline $what $zs $zr [expr {($es + $dim / 8.0 + $er) / 2.0}] [expr {min($sx1,$rx1)}] [expr {min($sy1,$ry1)}] [expr {max($sx2,$rx2)}] [expr {max($sy2,$ry2)}]]
        }
        if {$limit_case eq {}} {
            puts "skip: N2310-L1 -- on this display no kind of text tried moves its right edge by more than an eighth of its box between two of the zooms tried"
        } else {
            lassign $limit_case tline what zs zr Ea x1 y1 x2 y2
            set m [expr {40.0 * $zs + 80.0}]
            # the free wire right of the text, inside the rectangle; the press at its far corner
            bench_kind $tline [list "[expr {$x2 + $m}] [expr {$y1 - $m / 2.0}] [expr {$x2 + $m + 20.0}] [expr {$y1 - $m / 2.0}]"]
            set r [te_session "$PL_USER ; set ::select_touch 1" [kind_view $zs [expr {$x1 - $m}] [expr {$y1 - $m}] x $Ea] "told {pl_drag [expr {$x2 + 2.0 * $m}] [expr {$y2 + $m}] $Ea [expr {$y1 - $m}]}" {} "xschem origin - - $zr ; update idletasks" 0]
            set lines [dict get $r lines] ; set sess [dict get $r sess]
            check "N2310-L1 THE LIMIT THAT STAYS, pinned: a rectangle that takes what it TOUCHES (dragged to the left) round a free wire, its left edge further right of the edge of a text $what than an eighth of the text's box at the session's view: the text is not touched and not named, the file holds the rectangle's line alone; at the other view the text's box reaches the rectangle, and the log given again there takes the text: that replay does NOT end as the session (issue 2310, Limits)" \
                [list [texts_sel $sess] [llength [dict get $sess sel]] [llength $lines] [string match {xschem select_inside * replace touch} [lindex $lines 0]] [texts_sel [dict get $r inproc]] [te_same $r]] \
                {0 1 1 1 1 0}
        }
    }
    bench_with_text 900
}

if {[info exists ST0]} { set ::select_touch $ST0 ; set ::incremental_select $IS0 }
set ::draw_crosshair 0
set ::escape_deselects 0
set ::enable_stretch 0
uplevel #0 $PL_USER
finish
