# test_resize_other_window_2459.tcl -- issue 2459: a window that is resized while ANOTHER
# xschem window is the current one notes its new size, so Zoom Full fits the sheet to it.
#
# Run:  tests/headless/run_suites.sh test_resize_other_window_2459   (--nogui: every row is a `skip:`)
#
#   RSZ-A*  the second window made smaller, then larger, the main window current
#   RSZ-B1  the main window made smaller, the second window current
#   RSZ-C1  the window that was current stays current and keeps its own view and size
#   RSZ-D*  the main window with a second tab in front: that tab and the one behind it
#   RSZ-E1  a wire being drawn in the current window goes on through the other window's resize
source [file join [file dirname [info script]] scratch.tcl]
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set scr [test_scratch resize_other_window]
if {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}} {
if {[catch {
    foreach n {1 2 3} {
        set f [open [file join $scr s$n.sch] w]
        puts $f "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\nN 0 0 2000 0 {}\nN 2000 0 2000 900 {}"
        close $f
    }
    proc settle {} { for {set i 0} {$i < 16} {incr i} { update ; after 25 } }
    # the real pointer on no canvas: an Enter would pick the current window by itself
    proc park {} {
        event generate . <Motion> -warp 1 -x [expr {[winfo screenwidth .] - 3 - [winfo rootx .]}] -y [expr {[winfo screenheight .] - 3 - [winfo rooty .]}]
        update
    }
    proc cur {} { return [xschem get current_win_path] }
    proc view {} { return [list [xschem get zoom] [xschem get xorigin] [xschem get yorigin]] }
    # Of the window of canvas $c, after the designer's Zoom Full in it: its noted width and height are
    # its canvas's, and the far corner of the sheet lies inside the canvas
    proc fits {c} {
        xschem new_schematic switch $c {} 0 ; xschem zoom_full ; update
        set cv [expr {[xschem get top_path] eq {} ? {.drw} : $c}]
        set w ? ; set h ?
        regexp {xrect\[0\]\.width=(\d+)} [xschem globals] -> w ; regexp {xrect\[0\]\.height=(\d+)} [xschem globals] -> h
        set z [xschem get zoom]
        set x [expr {(2000 + [xschem get xorigin]) / $z}] ; set y [expr {(900 + [xschem get yorigin]) / $z}]
        return [list [expr {$w == [winfo width $cv]}] [expr {$h == [winfo height $cv]}] \
                     [expr {$x < [winfo width $cv] && $y < [winfo height $cv]}]]
    }
    xschem load [file join $scr s1.sch]
    wm geometry . 700x500+20+40 ; settle ; park
    xschem new_schematic create_window {} [file join $scr s2.sch] ; settle
    set w [cur] ; set top [xschem get top_path]
    wm geometry $top 900x700+780+40 ; settle ; park
    check "RSZ-A0 the two windows, each fitting its sheet at its first size" \
        [list [expr {$top ne {}}] [fits $w] [fits .drw] [cur]] {1 {1 1 1} {1 1 1} .drw}
    set v0 [view]
    wm geometry $top 500x400 ; settle
    check "RSZ-C1 the second window made smaller while the main window is current: the main window is current still, its view and size as they were" \
        [list [cur] [view] [regexp "xrect\\\[0\\\]\\.width=[winfo width .drw]\\M" [xschem globals]]] [list .drw $v0 1]
    check "RSZ-A1 that smaller window then: it has noted its size and Zoom Full fits the whole sheet in it" [fits $w] {1 1 1}
    xschem new_schematic switch .drw {} 0
    wm geometry $top 1000x720 ; settle
    check "RSZ-A2 the same with the window made larger" [fits $w] {1 1 1}
    wm geometry . 480x380 ; settle
    check "RSZ-B1 the main window made smaller while the second window is current: the second stays current, the main window fits its sheet" \
        [list [cur] [fits .drw]] [list $w {1 1 1}]
    # the main window shows its second tab; the second window is current
    xschem new_schematic switch .drw {} 0
    xschem new_schematic create {} [file join $scr s3.sch] ; settle
    set t [cur]
    xschem new_schematic switch $w {} 0
    wm geometry . 760x560 ; settle
    check "RSZ-D1 the main window, its second tab in front, made larger while the second window is current: that tab fits its sheet" \
        [list [expr {$t ni [list .drw $w]}] [cur] [fits $t]] [list 1 $w {1 1 1}]
    # drawn, as a click on the tab does: a tab takes the canvas's size as it comes to the front
    xschem new_schematic switch .drw ; update
    check "RSZ-D2 and so does the tab behind it once it is in front" [fits .drw] {1 1 1}
    # a wire begun in the main window, its end not yet placed
    xschem new_schematic switch .drw {} 0
    xschem wire gui ; update
    set u [xschem get ui_state]
    wm geometry $top 620x480 ; settle
    check "RSZ-E1 a command that waits in the current window waits still after the other window's resize" \
        [list [expr {$u != 0}] [cur] [expr {[xschem get ui_state] == $u}]] {1 .drw 1}
    xschem abort_operation
    check "RSZ-E2 and the other window has its new size" [fits $w] {1 1 1}
} e]} { puts "FAIL: aborted -> $e : FAIL" ; puts $::errorInfo ; incr fail }
} else { puts "skip: RSZ-A0 RSZ-A1 RSZ-A2 RSZ-B1 RSZ-C1 RSZ-D1 RSZ-D2 RSZ-E1 RSZ-E2 no display" }
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" } \
else { puts "RESULT: $fail FAILED, $npass passed" }
flush stdout
exit [expr {$fail != 0}]
