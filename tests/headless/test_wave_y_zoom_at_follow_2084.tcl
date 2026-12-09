# tests/headless/test_wave_y_zoom_at_follow_2084.tcl -- issue 2084: at a Ctrl-R
# onto another analysis the Y window of a zoom is given up, as its X is.
#
# The user's card
# (`y-zoom-is-kept-at-ctrl-r-onto-another-analysis-and-the-curves-lie-outside-the-strip`,
# answered `fit`): "At a Ctrl-R onto ANOTHER analysis the Y window of a zoom is
# given up, as its X is. The strip shows the curves of the result in view; a
# zoom stays where the result in view is of the same analysis."
#
# Issue    doc/claude/issues/2084-*.md
# Code     src/wave_viewer.tcl wviewer::strips_follow, wviewer::run_follow
# Fixture  tests/headless/wave_xy_lib.tcl (its header)
#
# Bands (both arms)
#   V2084-1  wviewer::strips_follow: the Y of a strip that follows
# Bands (display arm only)
#   V2084-2  the card's steps: a right-button box over an AC result, Ctrl-R
#            onto a transient; Ctrl-R once more
#   V2084-3  the same box, Ctrl-R on the SAME analysis: the zoom stays
#   V2084-4  a Y range TYPED in Graph > Axes... stays over the other analysis
#   V2084-5  a window the strip stores and nobody typed, and a strip whose
#            kind the user set
#   V2084-6  a Y range typed and a box zoom made over it afterwards: the typed
#            range comes back
#
# REGISTERED IN `hcases` AND `dcases`.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_wave_y_zoom_at_follow_2084
#   tests/headless/run_suites.sh test_wave_y_zoom_at_follow_2084

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch wave_y_zoom_2084]
source [file join [file dirname [info script]] wave_xy_lib.tcl]

proc yz_t {vec} { return [dict create expr $vec name $vec vec $vec color 4] }
proc yz_g {vec logx x1 x2 y1 y2 {by {}}} {
    set G [dict create traces [list [yz_t $vec]] logx $logx x1 $x1 x2 $x2 y1 $y1 y2 $y2]
    if {$by ne {}} { dict set G xkindby $by }
    return $G
}
## per strip of a wviewer::strips_follow answer: its Log X, its stored X and Y
proc yz_of {r} {
    if {[string match ERR:* $r]} { return $r }
    return [list [lmap G [lindex $r 0] {list [wviewer::dget $G logx 0] [wviewer::dget $G x1 {}] [wviewer::dget $G x2 {}] [wviewer::dget $G y1 {}] [wviewer::dget $G y2 {}]}] [lindex $r 1]]
}

group V2084-1 {
    set zoomed [yz_g a 1 3.4 6.9 25.2 80.3]
    set typed [wviewer::ytyped_mark [yz_g b 1 3.4 6.9 25.2 80.3]]
    set yonly [yz_g c 1 {} {} 25.2 80.3]
    set mine [yz_g d 1 3.4 6.9 25.2 80.3 user]
    check "V2084-1 the card on the model: a transient comes into view; a logarithmic strip that stores the X and the Y of a zoom follows: linear, X automatic, and its Y AUTOMATIC too (the Y stayed: 25.2 .. 80.3 over curves at 0.9 V)" \
        [yz_of [pcall wviewer::strips_follow [list $zoomed] {} tran]] {{{0 {} {} {} {}}} 0}
    check "V2084-1 ...a Y range the user TYPED stays; a Y stored alone goes; a strip whose kind the user set is left as it is, its Y too" \
        [yz_of [pcall wviewer::strips_follow [list $typed $yonly $mine] {} tran]] {{{0 {} {} 25.2 80.3} {0 {} {} {} {}} {1 3.4 6.9 25.2 80.3}} {0 1}}
    check "V2084-1 THE SAME ANALYSIS: no strip follows, and the zoom is as it was (X and Y)" \
        [yz_of [pcall wviewer::strips_follow [list $zoomed $typed] {} ac]] {{{1 3.4 6.9 25.2 80.3} {1 3.4 6.9 25.2 80.3}} {}}
    set filled [yz_g f 0 2e-9 4e-9 {} {}]
    check "V2084-1 at a run's plot: the strip the plot did not fill takes the X window of the strip it filled and gives up the Y of its zoom; the strip the plot filled is not touched" \
        [yz_of [pcall wviewer::strips_follow [list $filled $zoomed] {0} tran]] {{{0 2e-9 4e-9 {} {}} {0 2e-9 4e-9 {} {}}} 1}
}

if {$GUI} {
    group V2084-2 {
        ## what the transient looks like with no zoom before it
        set key [ms_base v2a ac]
        ms_select $key tran
        ms_key $key <Control-Key-r>
        set plain [ms_seen $key]
        ms_done $key
        set key [ms_base v2 ac]
        set y0 [ms_y $key 0]
        ms_b3box $key 0
        set zx [ms_x $key 0]
        set zy [ms_y $key 0]
        check "V2084-2 fixture: an AC result on three strips and a right-button box on the first: its X and its Y are zoomed" \
            [list [ms_cur $key] [expr {$zx ne {0 6}}] [expr {$zy ne $y0}]] {ac 1 1}
        ms_select $key tran
        set had [ms_key $key <Control-Key-r>]
        check "V2084-2 THE CARD: Ctrl-R onto the transient: every strip shows the whole run on a linear X, and the first strip shows its curve, fitted: the picture of a reload with no zoom before it (the Y of the zoom stayed and the strip was empty)" \
            [list $had [ms_cur $key] [expr {[ms_seen $key] eq $plain}] [ms_y $key 0]] [list 1 tran 1 [lindex $plain 0 3]]
        check "V2084-2 ...and the strip stores no window: its Y is automatic again" [list [ms_stored $key 0] [ms_ystored $key 0]] {{{} {}} {{} {}}}
        ms_key $key <Control-Key-r>
        check "V2084-2 Ctrl-R once more: the same picture" [expr {[ms_seen $key] eq $plain}] 1
        check "V2084-2 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2084-3 {
        set key [ms_base v3 ac]
        ms_b3box $key 0
        set z [ms_seen $key]
        ms_key $key <Control-Key-r>
        check "V2084-3 THE SAME ANALYSIS: Ctrl-R on the AC result itself keeps the zoom, X and Y (a zoom stays where the result in view is of the same analysis)" \
            [list [ms_cur $key] [expr {[ms_seen $key] eq $z}] [expr {[ms_x $key 0] ne {0 6}}]] {ac 1 1}
        check "V2084-3 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2084-4 {
        set key [ms_base v4 ac]
        set t [ms_axes $key 0 {y1 0.2 y2 0.5}]
        ms_select $key tran
        ms_key $key <Control-Key-r>
        check "V2084-4 A Y RANGE TYPED in Graph > Axes... stays over the other analysis (a typed range is the user's: issue 1971's rule); the X follows" \
            [list $t [ms_cur $key] [lindex [ms_strips $key] 0] [ms_y $key 0] [ms_ystored $key 0]] {ok tran {v(a) 0 {0 1e-08} -} {0.2 0.5} {0.2 0.5}}
        check "V2084-4 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2084-5 {
        set key [ms_base v5a ac]
        ms_select $key tran
        ms_key $key <Control-Key-r>
        set plain [ms_seen $key]
        ms_done $key
        set key [ms_base v5 ac]
        set r [pcall wviewer::apply_range $key 0 2 4 0.2 0.5 pan]
        update
        set st [list [ms_stored $key 0] [ms_ystored $key 0]]
        ms_select $key tran
        ms_key $key <Control-Key-r>
        check "V2084-5 a window the strip STORES and nobody typed (the door of the wheel's pan: X 2 .. 4 in decades and Y 0.2 .. 0.5 on the first strip), Ctrl-R onto the transient: the stored Y is given up with the stored X, and the strip shows its curve fitted (the Y stayed)" \
            [list $r $st [ms_cur $key] [ms_stored $key 0] [ms_ystored $key 0] [expr {[ms_seen $key] eq $plain}]] {1 {{2 4} {0.2 0.5}} tran {{} {}} {{} {}} 1}
        ms_done $key
        set key [ms_base v5b ac]
        ms_axis $key 0 {Linear X}
        pcall wviewer::apply_range $key 0 1000 100000 0.2 0.5 pan
        update
        ms_select $key tran
        ms_key $key <Control-Key-r>
        check "V2084-5 A STRIP WHOSE KIND THE USER SET is left as it is by the follow, its windows too (X and Y; it shows nothing over the other analysis until they are changed, as before)" \
            [list [lindex [ms_strips $key] 0] [ms_stored $key 0] [ms_ystored $key 0]] {{v(a) 0 {1000 1e+05} user} {1000 100000} {0.2 0.5}}
        check "V2084-5 no background error" $::ms_bg {}
        ms_done $key
    }
    group V2084-6 {
        set key [ms_base v6 ac]
        set t [ms_axes $key 0 {y1 0.1 y2 0.9}]
        ms_b3box $key 0
        set zy [ms_y $key 0]
        ms_select $key tran
        ms_key $key <Control-Key-r>
        check "V2084-6 A Y RANGE TYPED (0.1 .. 0.9) AND A BOX ZOOM MADE OVER IT: Ctrl-R onto the transient gives the zoom's Y up and the strip shows the typed range again (it kept the Y of the zoom)" \
            [list $t [expr {$zy ne {0.1 0.9}}] [ms_cur $key] [ms_y $key 0] [ms_ystored $key 0] [lindex [ms_strips $key] 0]] \
            {ok 1 tran {0.1 0.9} {0.1 0.9} {v(a) 0 {0 1e-08} -}}
        check "V2084-6 no background error" $::ms_bg {}
        ms_done $key
    }
} else {
    puts "skip: V2084-2 to V2084-6 need a display (the real viewer, a right-button box, a real Ctrl-R)"
}

ms_end
