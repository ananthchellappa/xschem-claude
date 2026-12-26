# test_click_line_pick_distance_2250.tcl -- issue 2250: the line of a click carries the pick
# distance of the session's view, and `xschem select_at x y -pick <d>` looks with it
# (doc/claude/issues/2250-*.md).
#
# A wire (a line, an arc, a polygon, the border of a rectangle) is found within a distance of
# the place asked that is a stretch of the SCREEN, so on the sheet it follows the zoom. With no
# crosshair standing for the pointer the line of a click names the arrow's own place (issue
# 2225); a click 3 beside a wire, given again in a view zoomed in 7 steps or more, found
# nothing, and the Delete after it deleted nothing.
#
#   W*  every arm: the command's word. `-pick <d>` finds what lies within <d> of the place at
#       any zoom and nothing beyond it; a line without the word reads the view's distance, as
#       it did; a word that is no distance is refused and lets nothing go
#   C*  the click's line: with no crosshair a click beside a wire carries the word, and the
#       log's lines given again in a fresh xschem zoomed in 7, 10 and 15 steps and out 5 and
#       10 steps, and in this xschem at another window size, delete the wire the session
#       deleted; with the crosshair standing for the pointer the line names the snap point
#       and ends with the word too (C4, C9 to C11: a snap point one step beside a wire was
#       not found again zoomed in); a click on a device near a wire's end, made in a view zoomed in, takes the
#       device and not the wire in every other view; a highlight click beside a wire; an older
#       log's line replays as it did
#
# Rows C read the session log: they run with --logdir (run_suites.sh --logdir, and the display
# lane of the full regression). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R14-B-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name click_line_pick_distance_2250
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the clicks below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0

proc zin {n} { for {set i 0} {$i < $n} {incr i} { xschem zoom_in } }
proc zout {n} { for {set i 0} {$i < $n} {incr i} { xschem zoom_out } }
# what `xschem select_at` finds: the kind, and for a wire where it lies
proc found {args} {
    xschem unselect_all
    set r [xschem select_at {*}$args]
    if {$r eq {}} { return {} }
    lassign $r t n c
    if {$t eq {wire}} { return [list wire [lrange [xschem wire_coord $n] 0 3]] }
    if {$t eq {instance}} { return [list inst [xschem getprop instance $n name]] }
    return [list $t $c]
}
set W1 {wire {0 -100 0 -30}}   ;# the wire above V1; the place (3,-60) lies 3 beside it

# ── every arm: the command's word ────────────────────────────────────────────────────
group W {
    begin $PL_USER
    set z0 [xschem get zoom]
    set got {} ; set want {}
    foreach {how n} {in 0 in 7 in 10 in 15 out 5 out 10} {
        begin $PL_USER ; if {$how eq {in}} { zin $n } else { zout $n }
        lappend got [list $how $n [found 3 -60 -pick 5]] ; lappend want [list $how $n $W1]
    }
    check "B2250-W1 `xschem select_at 3 -60 -pick 5` (a place 3 beside the wire above V1) finds that wire in the view of the whole sheet and in views zoomed in 7, 10 and 15 steps and out 5 and 10 steps" $got $want
    set got {}
    foreach n {7 10 15} { begin $PL_USER ; zin $n ; lappend got [found 3 -60] }
    begin $PL_USER ; lappend got [found 3 -60]
    check "B2250-W2 a line without the word reads the view's own distance, as it did: `xschem select_at 3 -60` finds nothing in views zoomed in 7, 10 and 15 steps, and the wire in the view of the whole sheet" \
        $got [list {} {} {} $W1]
    begin $PL_USER
    set a [found 3 -60 -pick 2] ; set b [found 3 -60 -pick 3.5]
    zout 10
    set c [found 3 -60 -pick 2] ; set d [found 30 -60 -pick 29] ; set e [found 30 -60 -pick 31]
    check "B2250-W3 the distance given is the one read, in both directions: within 2 of (3,-60) there is nothing and within 3.5 the wire, in the view of the whole sheet (whose own distance finds the wire) and zoomed out 10 steps; there, within 29 of (30,-60) there is nothing and within 31 the wire" \
        [list $a $b $c $d $e] [list {} $W1 {} {} $W1]
    begin $PL_USER ; zin 10
    set a [found 3 -60 -pick 5] ; set b [found 3 -60]
    check "B2250-W4 a distance given to one command is not kept: zoomed in 10 steps, `xschem select_at 3 -60 -pick 5` finds the wire and the plain `xschem select_at 3 -60` after it finds nothing" \
        [list $a $b] [list $W1 {}]
    begin $PL_USER ; zin 10
    xschem unselect_all ; xschem select instance [pl_idx R1]
    set r1 [xschem select_at 3 -60 add -pick 5] ; set s1 [pl_sel]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    set r2 [xschem select_at 3 -60 -pick 5 add] ; set s2 [pl_sel]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_at 3 -60 -pick 5 ; set s3 [pl_sel]
    check "B2250-W5 with `add` before or after the word the wire is taken beside R1; without `add` in its place; the command answers the wire's row as it does without the word" \
        [list [lindex $r1 0] $s1 [lindex $r2 0] $s2 $s3] \
        [list wire [list {inst R1} $W1] wire [list {inst R1} $W1] [list $W1]]
    begin $PL_USER
    set got {} ; set want {}
    foreach bad {{-pick} {-pick abc} {-pick 0} {-pick -3} {-pick 5x} {-pick nan} {add -pick}} {
        xschem unselect_all ; xschem select instance [pl_idx R1]
        set rc [catch {xschem select_at 3 -60 {*}$bad} err]
        lappend got [list $bad $rc $err [pl_sel]]
        lappend want [list $bad 1 {xschem select_at: -pick needs a distance above 0.} {{inst R1}}]
    }
    check "B2250-W6 a word that is no distance above 0 (`-pick` alone, `abc`, `0`, `-3`, `5x`, `nan`) is refused with one sentence and lets nothing go: R1 stays selected" $got $want
    begin $PL_USER ; zin 10
    set a [found 0.3 0.3 -pick 0.001] ; set b [found 0.3 0.3]
    check "B2250-W7 a device is found by its box, whatever distance is given: `xschem select_at 0.3 0.3 -pick 0.001` finds V1, as the plain line does" \
        [list $a $b] {{inst V1} {inst V1}}
    # the other kinds that are found within the distance: a line and the border of a rectangle
    begin $PL_USER
    xschem line 600 200 700 200 ; xschem rect 600 300 700 400
    zin 10
    set a [found 650 203] ; set b [lindex [found 650 203 -pick 5] 0]
    set c [found 650 297] ; set d [lindex [found 650 297 -pick 5] 0]
    check "B2250-W8 a line and the border of a rectangle drawn on the sheet, zoomed in 10 steps: a place 3 beside each finds nothing without the word and the line, the rectangle, with `-pick 5`" \
        [list $a $b $c $d] {{} line {} rect}
    xschem set_modify 0
    # the helpers the rows of the log read a click's line with (press_lines_2249.tcl)
    set good {{xschem select_at 10 -60 -pick 15.61082104} {xschem select_at 0 0 add -pick 2} {xschem unselect_all}}
    check "B2250-W9 the rows' own readers of a click's line: `allpick` says 1 for lines that end with `-pick <a number>` and 0 as soon as one click's line ends with a token that is no number (`-pick abc`, `-pick 0x`, `-pick -3`, `-pick 0`) or has no word; `nopick` takes the word off a number alone and leaves any other token standing" \
        [list [allpick $good] [allpick {{xschem select_at 1 2 -pick abc}}] [allpick {{xschem select_at 1 2 -pick 0x}}] [allpick {{xschem select_at 1 2 -pick -3}}] [allpick {{xschem select_at 1 2 -pick 0}}] [allpick {{xschem select_at 1 2}}] \
              [nopick $good] [nopick {{xschem select_at 1 2 -pick abc}}]] \
        {1 0 0 0 0 0 {{xschem select_at 10 -60} {xschem select_at 0 0 add} {xschem unselect_all}} {{xschem select_at 1 2 -pick abc}}}
}

if {[logfile] eq {}} {
    puts "skip: B2250-C rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group C {
        set views [list {zin 7} {zin 10} {zin 15} {zout 5} {zout 10}]
        set zprocs {proc zin {n} { for {set i 0} {$i < $n} {incr i} { xschem zoom_in } } ; proc zout {n} { for {set i 0} {$i < $n} {incr i} { xschem zoom_out } }}
        foreach {tag prof what} [list C1 $PL_USER {the Cadence keys} C2 $PL_STOCK {the stock keys and mouse}] {
            set r [session "$zprocs ; $prof" {pl_click 3 -60 ; pl_key 65535} [list {pl_key 117}] $views]
            lassign [parts $r] lines sess further
            set l0 [lindex $lines 0]
            set d [expr {[regexp {^xschem select_at (\S+) (\S+) -pick (\S+)( -wire \S+)?$} $l0 -> cx cy pd] ? $pd : -1}]
            check "B2250-$tag no crosshair ($what): a click 3 beside the wire above V1, then the Delete key: the wire is deleted; the click's line names the arrow's place and ends with `-pick <d>`, <d> above the click's own 3 from the wire; the log's two lines given again in this xschem and in five fresh ones (zoomed in 7, 10 and 15 steps, out 5 and 10) delete THAT wire and nothing else, and `u` gives it back in each" \
                [list [same $r] [llength $lines] [expr {$d > 2.9}] [lindex $lines 1] \
                      [expr {[lsearch -exact [dict get $sess wires] {0 -100 0 -30}] < 0}] [llength [dict get $sess wires]] \
                      [expr {[lsearch -exact [dict get [lindex $further 0] wires] {0 -100 0 -30}] >= 0}]] \
                {1 2 1 {xschem delete} 1 2 1}
            if {![same $r]} { puts "FAIL-why: [why $r]" }
            set L_$tag $lines
        }
        uplevel #0 $PL_USER
        if {$GUI} {
            # this xschem at another window size, zoomed in 12 steps from its view of the whole sheet
            begin $PL_USER
            set g0 [wm geometry .]
            wm geometry . 760x560 ; set h0 -1
            for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
            xschem zoom_full ; zin 12
            set lf [file join $::scratch other_size.log]
            set f [open $lf w] ; puts $f [join $L_C1 \n] ; close $f
            set rc [catch {replay_action_log $lf} err]
            set st [pl_state]
            file delete $lf
            check "B2250-C3 the lines of row C1 given again in this xschem with its window made 760x560 and the view zoomed in 12 steps: the wire above V1 is deleted" \
                [list $rc [expr {[lsearch -exact [dict get $st wires] {0 -100 0 -30}] < 0}] [llength [dict get $st wires]]] {0 1 2}
            xschem set_modify 0
            wm geometry . {} ; set h0 -1
            for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
        } else {
            puts "skip: B2250-C3 -- another window size needs a display"
        }
        set r [session "$zprocs ; $PL_USER ; set ::draw_crosshair 1" {pl_click 3 -60 ; pl_key 65535} {} [list {zin 10} {zout 10}]]
        set ::draw_crosshair 0
        lassign [parts $r] lines sess
        check "B2250-C4 with the crosshair standing for the pointer the click reads the snap point, and its line names that point as it always did and ends with the word: `xschem select_at 0 -60 -pick <d>`; given again zoomed in 10 steps and out 10 steps the wire is deleted as in the session" \
            [list [same $r] [nopick $lines] [allpick $lines] [llength [dict get $sess wires]]] {1 {{xschem select_at 0 -60} {xschem delete}} 1 2}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        # THE CROSSHAIR'S LINE HAD THE SAME FAULT: a snap point one step beside a wire takes the
        # wire in a view zoomed out, and the line without the word found nothing zoomed in
        set r [session "$zprocs ; $PL_USER ; set ::draw_crosshair 1" {zout 3 ; pl_click 10 -60 ; pl_key 65535} [list {pl_key 117}] [list {} {zin 3} {zin 5} {zin 10}]]
        set ::draw_crosshair 0
        lassign [parts $r] lines sess further
        check "B2250-C9 with the crosshair, the view zoomed out 3 steps, a click whose snap point (10,-60) lies 10 beside the wire above V1, the Delete key: the wire is deleted; the line is `xschem select_at 10 -60 -pick <d>`; given again in this xschem at its view of the whole sheet and in fresh ones (their own view, zoomed in 3, 5 and 10 steps) THAT wire is deleted and nothing else, and `u` gives it back" \
            [list [same $r] [nopick $lines] [allpick $lines] \
                  [expr {[lsearch -exact [dict get $sess wires] {0 -100 0 -30}] < 0}] [llength [dict get $sess wires]] \
                  [expr {[lsearch -exact [dict get [lindex $further 0] wires] {0 -100 0 -30}] >= 0}]] \
            {1 {{xschem select_at 10 -60} {xschem delete}} 1 1 2 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # Ten kinds of click with the crosshair on, each made at four views and its line given
        # again at six: what the line finds is what the click found. The bench with a free
        # wire, a text and a launcher added (a second file in the scratch folder).
        set TBX [file join $::scratch tbx.sch]
        set f [open $TBX w]
        puts -nonewline $f $::TB0
        puts $f "N 600 -100 700 -100 {}\nT {hello} 600 60 0 0 0.4 0.4 {}\nC {devices/launcher} 620 150 0 0 {name=h1 descr=\"b\" tclcommand=\"incr ::t2250\"}"
        close $f
        set TBsave $::TB ; set ::TB $TBX
        set X "$zprocs ; $PL_USER ; set ::draw_crosshair 1"
        set viewsD {in10 {zin 10} in5 {zin 5} in3 {zin 3} full {} out3 {zout 3} out6 {zout 6}}
        set ptsD {besidewire {7 -60} besideend {708 -101} besidepin {8 -31} ontext {611 69} indev {9 9} devnearend {9 -21} onwire {1 -61} launcher {621 151} besidedev {28 2} devcentre {1 1}}
        set nrep 0 ; set nfound 0 ; set lost {} ; set noword 0
        foreach {rv rvs} {out6 {zout 6} out3 {zout 3} full {} in3 {zin 3}} {
            foreach {pn p} $ptsD {
                lassign [rec $X $rvs "pl_click [lindex $p 0] [lindex $p 1]"] lines st zm
                set ss [dict get $st sel]
                if {[llength $ss]} { incr nfound }
                if {![allpick $lines]} { incr noword }
                foreach {vn vs} $viewsD {
                    lassign [rep $X $vs $lines] rc st2
                    incr nrep
                    if {$rc || [dict get $st2 sel] ne $ss} { lappend lost "$rv/$pn/$vn" }
                }
            }
        }
        set ::draw_crosshair 0
        check "B2250-C10 with the crosshair: ten kinds of click (beside a wire's middle, beside its free end, beside a pin, on a text, in a device, in a device near a wire's end, on a wire, on a launcher, beside a device, a device's centre), each made at the view of the whole sheet, zoomed out 3 and 6 steps and in 3, and its line given again zoomed in 10, 5 and 3 steps, at the whole sheet and zoomed out 3 and 6: 240 replays, none ends with another selection than the click; every click's line ends with the word (clicks that found something: $nfound)" \
            [list $nrep [expr {$nfound > 0}] $noword $lost] {240 1 0 {}}

        # every snap point of the sheet, clicked at three views with the crosshair on; each line
        # given again at eight views finds what its click found
        begin $X ; zout 3
        set ::t2250 0
        proc sweep {} {
            set o {}
            for {set x -40} {$x <= 740} {incr x 10} {
                for {set y -130} {$y <= 190} {incr y 10} {
                    xschem unselect_all
                    xschem log_action {# m0}
                    set n0 [logsize]
                    pl_click $x $y
                    set ss [pl_sel]
                    xschem log_action {# m1}
                    set l {}
                    foreach g [loggained $n0] { if {[string match {xschem select_at *} $g]} { set l $g } }
                    if {$l ne {} && [llength $ss]} { lappend o [list $l $ss] }
                    # a click on a pin or on a wire's end begins a wire with these keys: given up
                    if {[xschem get ui_state] & ~8} { catch {xschem abort_operation} ; esc ; esc }
                }
            }
            return $o
        }
        set recs [sweep]
        begin $X
        set recs [concat $recs [sweep]]
        begin $X ; zout 6
        set recs [concat $recs [sweep]]
        catch {xschem abort_operation} ; esc ; esc
        # A TEXT IS THE ONE KIND WHOSE BOX WAS NOT THE SAME IN EVERY VIEW (measured here: clicks on
        # the right edge of the text's box, made at one view, found nothing at one of the eight
        # views and the text at the other seven; read, not proved: the letters are as wide as the
        # view's font makes them). Such a click can miss the text in another view, with the
        # word or without it. Counted apart: not a fault of the line's word.
        set bad {} ; set tried 0 ; set textedge 0
        foreach {vn vs} {in10 {zin 10} in5 {zin 5} in3 {zin 3} in1 {zin 1} full {} out2 {zout 2} out4 {zout 4} out6 {zout 6}} {
            begin $X ; pl_hover 350 30 ; uplevel #0 $vs
            foreach rcd $recs {
                lassign $rcd l ss
                xschem unselect_all
                if {[catch {uplevel #0 $l}]} { lappend bad "raised $l" ; continue }
                incr tried
                if {[pl_sel] ne $ss} {
                    if {[llength $ss] == 1 && [lindex $ss 0 0] eq {text} && [pl_sel] eq {}} { incr textedge ; continue }
                    if {[llength $bad] < 6} { lappend bad "$vn {$l} click {$ss} line {[pl_sel]}" } else { lappend bad . }
                }
            }
        }
        set ::draw_crosshair 0
        xschem unselect_all
        puts "note: B2250-C11 lines of clicks that found something: [llength $recs]; replays: $tried; of them a click on the edge of a text's box that missed the text in another view: $textedge"
        check "B2250-C11 with the crosshair: every snap point of the sheet clicked at the view of the whole sheet and zoomed out 3 and 6 steps; the line of each click that found something, given again at eight views (zoomed in 10, 5, 3 and 1 steps, the whole sheet, zoomed out 2, 4 and 6), finds what the click found: none finds another object, and none is lost but a click on the edge of a text's box (a text's box is not the same in every view: fewer than one replay in a hundred, counted in the note above); more than 800 lines, each tried at the eight" \
            [list [expr {[llength $recs] > 800}] [expr {$tried == 8 * [llength $recs]}] [llength $bad] [lrange $bad 0 3] [expr {$textedge * 100 < $tried}]] {1 1 0 {} 1}
        set ::TB $TBsave
        file delete $TBX
        uplevel #0 $PL_USER

        set r [session "$zprocs ; $PL_USER" {pl_hover 5 -25 ; zin 5 ; pl_click 5 -25 ; pl_key 65535} [list {pl_key 117}] [list {} {zout 5} {zin 10}]]
        lassign [parts $r] lines sess further
        check "B2250-C5 no crosshair, the view zoomed in 5 steps, a click on V1 at (5,-25) (inside its box, 7 from the end of the wire above it), the Delete key: V1 is deleted and the three wires stay; the click's line ends with `-pick <d>` though a device was found; given again in this xschem at its view of the whole sheet and in fresh ones (their own view, zoomed out 5 steps, zoomed in 10) V1 is deleted and NOT the wire, and `u` gives V1 back" \
            [list [same $r] [llength $lines] [string match {xschem select_at * -pick *} [lindex $lines 0]] \
                  [expr {[lsearch [pl_names $sess] V1] < 0}] [llength [dict get $sess wires]] \
                  [expr {[lsearch [pl_names [lindex $further 0]] V1] >= 0}]] {1 2 1 1 3 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session "$zprocs ; $PL_USER" {xschem hilight_net_interactive ; pl_click 3 -60 ; esc} {} [list {zin 10} {zout 5}]]
        lassign [parts $r] lines sess
        check "B2250-C8 no crosshair, the net highlight mode (the key 9), a click 3 beside the wire above V1, Escape: the net IN is highlighted and nothing is selected; the click's first line ends with `-pick <d>`; given again zoomed in 10 steps and out 5 steps the SAME net is highlighted and nothing is selected" \
            [list [same $r] [dict get $sess hil] [dict get $sess sel] [string match {xschem select_at * -pick *} [lindex $lines 0]] [lindex $lines 1]] \
            {1 IN {} 1 {xschem hilight_net_interactive selection}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        # a log written before this issue: the arrow's place with no word
        set old [list {xschem select_at 2.894538869 -59.85094037} {xschem delete}]
        set a [pl_fresh $old "$zprocs ; $PL_USER" {}]
        set b [pl_fresh $old "$zprocs ; $PL_USER ; zin 10" {}]
        check "B2250-C6 a log's line of before this issue (the arrow's place, no word) replays as it did: in a fresh xschem at its view of the whole sheet the wire is deleted; zoomed in 10 steps nothing is deleted (an older log is read with the view's distance)" \
            [list [lindex $a 1] [llength [dict get [lindex $a 2] wires]] [lindex $b 1] [llength [dict get [lindex $b 2] wires]]] {1 2 1 3}
        # the command's own line: the place and the distance as given
        begin $PL_USER
        xschem log_action {# end of the steps} ; set n0 [logsize]
        xschem select_at 3 -60 -pick 5
        xschem select_at 3 -60 add
        xschem log_action {# end of the steps}
        check "B2250-C7 the command's own line names the place and the distance it was given, so a log given again by a typed `source` writes a log with the same word: `xschem select_at 3 -60 -pick 5`; a command without the word writes its line without it" \
            [loggained $n0] {{xschem select_at 3 -60 -pick 5} {xschem select_at 3 -60 add}}
    }
}

set ::draw_crosshair 0
uplevel #0 $PL_USER
finish
