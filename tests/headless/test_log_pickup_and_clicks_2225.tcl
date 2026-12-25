# test_log_pickup_and_clicks_2225.tcl -- issue 2225: the session log writes a move as what it
# was, and four kinds of click write their line (doc/claude/issues/2225-*.md; the card
# `older-the-session-log-a-pick-up-after-the-key-m-is-written-as-a-connected-move-and-four-
# kinds-of-click-write-no-line`).
#
# The user's steps: nothing selected, the key `m`, a click on a device (it comes up with the
# wires on its pins), a click where it goes. The log gained `xschem select_at ...` and `xschem
# move_objects <dx> <dy> kissing`; Tools > `Replay action log...` on those lines moved the
# device and its wires and left the labels on the wires' far ends behind. And an Alt click, a
# click of the deselect mode, a click of the net highlight mode and a click that takes a pin
# wrote no line of their own: the replay ended with another selection and no highlight.
# Now end_move_copy_logged() (src/callback.c) writes the word `stretch` on the line of a move
# that took the wires on its pins, and the four clicks write the commands a script has for them
# (log_one_deselected(), net_hilight_mode_click(), unselect_at_mouse_pos(),
# deselect_mode_click(), handle_button_release()).
#
#   P*  the pick-up after `m`, the move of a selection made by hand, the drag; the controls
#       (a rigid move and a copy carry no such word); a line written before this issue
#   A*  the Alt click
#   D*  the click of the deselect mode (an object, a pin)
#   H*  the click of the net highlight and unhighlight modes
#   G*  a click that takes a pin
#   M*  forty mixed actions, the log given again on the bench as saved
#   T*  two tabs: a click and a key in a second tab leave the first tab's move its word (a display)
#   C*  the click's line names the place the click read: no crosshair, between two snap points;
#       with the crosshair the line is the snap point's, as it was (the repair pass)
#   L*  the last pass: the COMMAND `xschem select_at x y` names the place it was given, also
#       under the crosshair; a log given again by a typed `source` writes a log that is as
#       fail safe as the first; a typed `xschem select_at` stands once
#
# Every row but P-older and P-word reads the session log: they run with --logdir
# (run_suites.sh --logdir, and the display lane of the full regression).
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R12-RB-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name log_pickup_and_clicks_2225
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the clicks below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}

proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
# the lines the log gained, without the `#=` reports that timers write and the mark of the end
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] {
        if {[string trim $l] ne {} && ![string match {#=*} $l] && $l ne {# end of the steps}} { lappend o $l }
    }
    return $o
}
proc devs {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        lappend o [list [xschem getprop instance $i name] [lrange [xschem instance_coord $i] 2 5]]
    }
    lsort $o
}
proc wires {} {
    set w {}
    for {set i 0} {$i < [xschem get wires]} {incr i} { lappend w [lrange [xschem wire_coord $i] 0 3] }
    lsort $w
}
# the WHOLE selection, by what a designer sees: a device by its name, a wire by its ends, a pin
# by its device and number
proc selstate {} {
    set o {}
    foreach r [xschem selection] {
        lassign $r t n c
        switch -- $t {
            wire     { lappend o [list wire [lrange [xschem wire_coord $n] 0 3]] }
            instance { lappend o [list inst [xschem getprop instance $n name]] }
            pin      { lappend o [list pin [xschem getprop instance $n name] $c] }
            default  { lappend o [list $t $n $c] }
        }
    }
    lsort $o
}
proc hil {} { set h {} ; catch {set h [lsort [xschem list_hilights]]} ; return $h }
# the sheet, the selection, the highlights, and what is in hand or which mode is on
proc state {} {
    set s [selstate]
    list devs [devs] wires [wires] sel $s hil [hil] ui [expr {[xschem get ui_state] & ~8}]
}
proc sheet_of {st} { list [dict get $st devs] [dict get $st wires] }
proc widx {x1 y1 x2 y2} {
    for {set i 0} {$i < [xschem get wires]} {incr i} {
        if {[lrange [xschem wire_coord $i] 0 3] eq [list $x1 $y1 $x2 $y2]} { return $i }
    }
    return -1
}
proc clickst {x y st} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 $st ; xschem callback .drw 4 $sx $sy 0 1 0 $st
    xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] ; update idletasks
}
proc shiftclick {x y} { clickst $x $y 1 }
proc altclick {x y} { clickst $x $y 8 }
proc dragto {x y x2 y2} {
    hover $x $y ; lassign [scr $x $y] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    for {set i 1} {$i <= 6} {incr i} {
        lassign [scr [expr {$x + ($x2 - $x) * $i / 6.0}] [expr {$y + ($y2 - $y) * $i / 6.0}]] px py
        set ::LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
    }
    xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
}
# the key `m` with the pointer on (x,y), a click there, the pointer taken to (x2,y2), a click
proc mpick {x y x2 y2 {k 109} {kst 0}} {
    hover $x $y ; key $k $kst ; clickat $x $y
    hover [expr {($x + $x2) / 2}] [expr {($y + $y2) / 2}] ; hover $x2 $y2 ; clickat $x2 $y2
}

# The session (the steps, in the user's form), then the lines the log gained given again to the
# bench as saved (replay_action_log, the door of Tools > `Replay action log...`).
# Returns {the lines} {the session's end} {the replay's end} {the replay raised}.
proc session_replay {steps {filter {}}} {
    start
    set n0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [state]
    xschem log_action {# end of the steps}   ;# the last click's line waits for the next line
    set lines [loggained $n0]
    if {$filter ne {}} { set lines [uplevel #0 [list $filter $lines]] }
    set rep [replay_of $lines]
    list $lines $sess [lindex $rep 0] [lindex $rep 1]
}
proc replay_of {lines} {
    set lf [file join $::scratch replay_2225.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    start
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set rep [state]
    catch {xschem abort_operation} ; esc ; esc
    file delete -force $lf
    list $rep $rc
}
proc same {r} { lassign $r lines sess rep rc ; expr {!$rc && $sess eq $rep} }
proc why {r} {
    lassign $r lines sess rep rc
    set o "lines {$lines}"
    foreach {k v} $sess {k2 v2} $rep { if {$v ne $v2} { append o " ; $k: session {$v} replay {$v2}" } }
    if {$rc} { append o " ; the replay raised" }
    return $o
}
proc hasline {lines pat} { expr {[lsearch -glob $lines $pat] >= 0} }

# ── a line written before this issue replays as it did (every arm) ───────────────────
group O {
    start
    set r [replay_of {{xschem select_at 0 0} {xschem move_objects -100 0 kissing}}]
    set st [lindex $r 0]
    check "RB2225-P-older a log written before this issue (`xschem select_at 0 0`, `xschem move_objects -100 0 kissing`, no word `stretch`) is run as it was: V1 goes 100 to the left, the labels l1 and l2 stay where they were" \
        [list [lindex $r 1] [lsearch -exact [dict get $st devs] {V1 {-100 0 0 0}}] \
              [expr {[lsearch -exact [dict get $st devs] {l1 {0 -100 0 0}}] >= 0}] \
              [expr {[lsearch -exact [dict get $st devs] {l2 {0 100 0 0}}] >= 0}]] {0 2 1 1}
    set r [replay_of {{xschem select_at 0 0} {xschem move_objects -100 0 kissing stretch}}]
    set st [lindex $r 0]
    # until issue 2394 the two labels were read here at -100,-100 and -100,100: the END carried a label
    # on a feed's far end along the feed that the move had stretched. They stay now; that the wires
    # were taken is read from the wires.
    check "RB2225-P-word the same two lines with the word `stretch`: V1 goes with its wires (each feed is a corner now, from its far end to V1's pin), and the labels l1 and l2 on the far ends are where they stood" \
        [list [lindex $r 1] [lsearch -exact [dict get $st devs] {V1 {-100 0 0 0}}] \
              [lsearch -all -inline -glob [dict get $st wires] {-100 *}] [expr {[lsearch -exact [dict get $st devs] {l1 {0 -100 0 0}}] >= 0}] \
              [expr {[lsearch -exact [dict get $st devs] {l2 {0 100 0 0}}] >= 0}]] {0 2 {{-100 -100 -100 -30} {-100 -100 0 -100} {-100 100 0 100} {-100 30 -100 100}} 1 1}
    # the word `selection` on the line a highlight click writes (the repair pass, F3): with no
    # net selected the line does nothing, on every arm (with no display the plain command
    # printed an error of the status bar); with a net selected it does the key's work
    start
    xschem unselect_all
    set modes {expr {[xschem get ui_state] & (1048576 | 2097152)}}
    xschem hilight_net_interactive selection ; set m1 [eval $modes]
    xschem unhilight_net_interactive selection ; set m2 [eval $modes]
    set h0 [hil]
    xschem select wire [widx 0 -100 0 -30] ; xschem hilight_net_interactive selection
    set h1 [hil] ; set s1 [llength [xschem selection]] ; set m3 [eval $modes]
    xschem unhilight_net_interactive selection ; set h2 [hil]
    xschem unselect_all
    check "RB2225-O-word `xschem hilight_net_interactive selection` and `xschem unhilight_net_interactive selection` with nothing selected: no mode is switched on and nothing is highlighted; with the wire above V1 selected: the net IN is highlighted, the wire stays selected, no mode; the second takes the highlight off again" \
        [list $m1 $m2 $h0 $h1 $s1 $m3 $h2] {0 0 {} IN 1 0 {}}
}

if {[logfile] eq {}} {
    puts "skip: RB2225-P A D H C L G M T rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group P {
        set r [session_replay {mpick 0 0 -100 0}]
        lassign $r lines sess
        check "RB2225-P1 nothing selected, the key `m`, a click on V1, a click 100 to the left: V1 went with its two wires (the feed above it ends on its pin where it stands now; the labels l1, l2 on the feeds' far ends are not carried: issue 2394); the log's line is `xschem move_objects -100 0 kissing stretch`; the log's lines given again end where the session ended (sheet, selection, highlights, nothing in hand)" \
            [list [same $r] [hasline $lines {xschem move_objects -100 0 kissing stretch}] [hasline $lines {xschem select_at *}] \
                  [expr {[lsearch -exact [dict get $sess wires] {-100 -100 -100 -30}] >= 0}]] {1 1 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {mpick 200 0 260 -140}]
        check "RB2225-P2 the same on R1, taken up and to the right (its wire is laid again in pieces, the label l4 on its lower pin stays): the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem move_objects 60 -140 kissing stretch}]] {1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {mpick 500 10 560 90}]
        check "RB2225-P3 the same on the block x1, whose two labels stand on its pins with no wire: the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem move_objects 60 80 kissing stretch}]] {1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {mpick 0 -60 40 -60}]
        check "RB2225-P4 the same on a wire: the log's lines given again end where the session ended" [same $r] 1
        if {![same $r]} { puts "      [why $r]" }
        # a selection made by hand, then `m`: the same move, the same line
        set r [session_replay {clickat 0 0 ; key 109 ; hover -50 0 ; hover -100 0 ; clickat -100 0}]
        check "RB2225-P5 V1 clicked, then the key `m` and a click 100 to the left: the same line with `stretch`; the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem move_objects -100 0 kissing stretch}]] {1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; shiftclick 200 0 ; key 109 ; hover 200 -20 ; hover 200 -40 ; clickat 200 -40}]
        check "RB2225-P6 V1 and R1 selected by hand, `m`, a click 40 up: the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem move_objects 0 -40 kissing stretch}]] {1 1}
        if {![same $r]} { puts "      [why $r]" }
        # the drag: the SHEET is the session's. Its selection is not compared here: a drag of an
        # object that was not selected leaves nothing selected, and since issue 2243 the move's
        # line says so with the word `deselect` (rows D of test_log_ends_as_session_2241)
        set r [session_replay {dragto 0 0 -100 0}]
        lassign $r lines sess rep rc
        check "RB2225-P7 V1 dragged 100 to the left: the line carries `stretch` (and, since issue 2243, the word `deselect` after it), and the log's lines given again leave the session's SHEET (devices and wires)" \
            [list $rc [expr {[sheet_of $sess] eq [sheet_of $rep]}] [hasline $lines {xschem move_objects -100 0 kissing stretch deselect}]] {0 1 1}
        if {[sheet_of $sess] ne [sheet_of $rep]} { puts "      [why $r]" }
        # the controls: a move that leaves the wires where they are, and a copy, carry no such word
        set r [session_replay {mpick 0 0 -100 0 77 1}]
        check "RB2225-P8 Shift-M (the move that leaves the wires), a click on V1, a click 100 to the left: the line is `xschem move_objects -100 0`, no `stretch`; the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem move_objects -100 0}] [hasline [lindex $r 0] {*stretch*}]] {1 1 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {mpick 0 0 -100 0 99}]
        check "RB2225-P9 the key `c`, a click on V1, a click 100 to the left: the line is `xschem copy_objects -100 0`, no `stretch`; the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem copy_objects -100 0}] [hasline [lindex $r 0] {*stretch*}]] {1 1 0}
        if {![same $r]} { puts "      [why $r]" }
        # a move given up with Escape writes no line, and the next move's line is its own
        set r [session_replay {hover 0 0 ; key 109 ; clickat 0 0 ; hover -50 0 ; esc ; esc ; xschem unselect_all ; mpick 200 0 200 -40 77 1}]
        check "RB2225-P10 a pick-up after `m` given up with Escape, then Shift-M and a click on R1, a click 40 up: no `stretch` on the second move's line; the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {*stretch*}]] {1 0}
        if {![same $r]} { puts "      [why $r]" }
        # the other profile's stretch move (no Cadence keys, `enable_stretch` on): the wires go
        # with the selection there too, with no stubs made at the pins: `stretch` without `kissing`
        set r [session_replay {set ::cadence_compat 0 ; set ::enable_stretch 1 ; clickat 0 0 ; key 109 ; hover -50 0 ; hover -100 0 ; clickat -100 0 ; set ::cadence_compat 1 ; set ::enable_stretch 0}]
        check "RB2225-P11 without the Cadence keys and with `enable_stretch` on, V1 clicked, `m`, a click 100 to the left: the line is `xschem move_objects -100 0 stretch`; the log's lines given again leave the session's sheet" \
            [list [lindex $r 3] [expr {[sheet_of [lindex $r 1]] eq [sheet_of [lindex $r 2]]}] [hasline [lindex $r 0] {xschem move_objects -100 0 stretch}]] {0 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set ::cadence_compat 1 ; set ::enable_stretch 0
        set r [session_replay {set ::cadence_compat 0 ; set ::enable_stretch 1 ; dragto 0 0 -100 0 ; set ::cadence_compat 1 ; set ::enable_stretch 0}]
        check "RB2225-P13 the same profile, V1 dragged 100 to the left: the line is `xschem move_objects -100 0 kissing stretch deselect` (the last word since issue 2243); the log's lines given again leave the session's sheet" \
            [list [lindex $r 3] [expr {[sheet_of [lindex $r 1]] eq [sheet_of [lindex $r 2]]}] [hasline [lindex $r 0] {xschem move_objects -100 0 kissing stretch deselect}]] {0 1 1}
        if {[sheet_of [lindex $r 1]] ne [sheet_of [lindex $r 2]]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; set ::infix_interface 1 ; clickat 0 0 ; key 109 4 ; hover -50 0 ; hover -100 0 ; clickat -100 0 ; set ::cadence_compat 1 ; set ::infix_interface 0}]
        check "RB2225-P14 the same profile with `infix_interface` on, V1 clicked, Ctrl-m, a click 100 to the left: the line is `xschem move_objects -100 0 stretch`; the log's lines given again leave the session's sheet" \
            [list [lindex $r 3] [expr {[sheet_of [lindex $r 1]] eq [sheet_of [lindex $r 2]]}] [hasline [lindex $r 0] {xschem move_objects -100 0 stretch}]] {0 1 1}
        if {[sheet_of [lindex $r 1]] ne [sheet_of [lindex $r 2]]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; set ::infix_interface 1 ; clickat 0 0 ; key 77 5 ; hover -50 0 ; hover -100 0 ; clickat -100 0 ; set ::cadence_compat 1 ; set ::infix_interface 0}]
        check "RB2225-P15 the same, Ctrl-Shift-M: the line is `xschem move_objects -100 0 kissing stretch`; the log's lines given again leave the session's sheet" \
            [list [lindex $r 3] [expr {[sheet_of [lindex $r 1]] eq [sheet_of [lindex $r 2]]}] [hasline [lindex $r 0] {xschem move_objects -100 0 kissing stretch}]] {0 1 1}
        if {[sheet_of [lindex $r 1]] ne [sheet_of [lindex $r 2]]} { puts "      [why $r]" }
        set ::cadence_compat 1 ; set ::enable_stretch 0 ; set ::infix_interface 0
        # THE WORD IS NOT WRITTEN WHERE THE WIRES WERE NOT TAKEN FOR THIS MOVE. A stretch move that
        # waits for its click (Ctrl-m, `infix_interface` off) and is given up with Escape left the
        # engine's mark up (until issue 2285, which takes it down at the give-up); the next move,
        # one that leaves the wires, is not written with the word
        set r [session_replay {set ::cadence_compat 0 ; clickat 0 0 ; key 109 4 ; esc ; esc ; set ::cadence_compat 1 ; xschem unselect_all ; mpick 200 0 200 -40 77 1}]
        check "RB2225-P16 Ctrl-m on V1 (the move waits for its click), Escape; then Shift-M, a click on R1, a click 40 up: R1 went without its wire, and its line is `xschem move_objects 0 -40`, no `stretch`" \
            [list [hasline [lindex $r 0] {xschem move_objects 0 -40}] [hasline [lindex $r 0] {*stretch*}]] {1 0}
        # ...and the `m` of the other profile with `enable_stretch` on and NOTHING selected raises
        # the mark, and its click picks the object up with its wires (issue 2357; until then
        # without them)
        set r [session_replay {set ::cadence_compat 0 ; set ::enable_stretch 1 ; mpick 0 0 -100 0 ; set ::cadence_compat 1 ; set ::enable_stretch 0}]
        lassign $r lines sess
        check "RB2225-P17 without the Cadence keys, `enable_stretch` on, nothing selected, `m`, a click on V1, a click 100 to the left: the click took the wires on V1 (issue 2357), so V1 went with them (the feed above it ends on its pin where it stands now; until issue 2394 the row read it from the label on the feed's far end, which is not carried any more), its line is `xschem move_objects -100 0 stretch`, and the log's lines given again leave the session's sheet (until issue 2357 V1 went without its wires and the line had no word)" \
            [list [hasline $lines {xschem move_objects -100 0 stretch}] [expr {[lsearch -exact [dict get $sess wires] {-100 -100 -100 -30}] >= 0}] [lindex $r 3] [expr {[sheet_of [lindex $r 1]] eq [sheet_of [lindex $r 2]]}]] {1 1 0 1}
        set ::cadence_compat 1 ; set ::enable_stretch 0
        # a pick-up turned on the way (Shift-R)
        set r [session_replay {hover 200 0 ; key 109 ; clickat 200 0 ; hover 230 -70 ; key 82 1 ; hover 260 -140 ; clickat 260 -140}]
        check "RB2225-P12 the key `m`, a click on R1, Shift-R on the way, a click up and to the right: the line carries the turn and `stretch`; the log's lines given again end where the session ended" \
            [list [same $r] [hasline [lindex $r 0] {xschem move_objects 60 -140 1 0 * stretch}]] {1 1}
        if {![same $r]} { puts "      [why $r]" }
    }

    group A {
        set r [session_replay {clickat 0 0 ; shiftclick 200 0 ; altclick 0 0}]
        check "RB2225-A1 V1 and R1 selected, an Alt click on V1: R1 alone is selected; the click's line is `xschem select instance [idx V1] clear`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get [lindex $r 1] sel] [hasline [lindex $r 0] "xschem select instance [idx V1] clear"]] {1 {{inst R1}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set w [widx 0 -100 0 -30]
        set r [session_replay {clickat 0 -60 ; shiftclick 200 0 ; altclick 0 -60}]
        check "RB2225-A2 a wire and R1 selected, an Alt click on the wire: the line is `xschem select wire $w clear`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get [lindex $r 1] sel] [hasline [lindex $r 0] "xschem select wire $w clear"]] {1 {{inst R1}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; altclick 200 0 ; altclick 700 -300}]
        check "RB2225-A3 V1 selected, an Alt click on R1 (not selected) and one on the empty sheet: nothing is taken off and no line is written for them" \
            [list [same $r] [dict get [lindex $r 1] sel] [hasline [lindex $r 0] {xschem select * clear}]] {1 {{inst V1}} 0}
    }

    group D {
        set r [session_replay {clickat 0 0 ; shiftclick 200 0 ; xschem deselect_mode ; clickat 0 0 ; clickat 350 0 ; esc}]
        check "RB2225-D1 V1 and R1 selected, the deselect mode, a click on V1 and one on RD (not selected), Escape: R1 alone is selected; one line `xschem select instance [idx V1] clear`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get [lindex $r 1] sel] [llength [lsearch -all -glob [lindex $r 0] {xschem select * clear}]] \
                  [hasline [lindex $r 0] "xschem select instance [idx V1] clear"]] {1 {{inst R1}} 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set ::en_pin_select 1 ; xschem set en_pin_select 1
        set r [session_replay {set ::en_pin_select 1 ; xschem set en_pin_select 1 ; clickat 200 30 ; shiftclick 0 30 ; xschem deselect_mode ; clickat 200 30 ; esc}]
        check "RB2225-D2 two pins selected (a click on the lower pin of R1, a Shift click on the lower pin of V1), the deselect mode, a click on R1's pin, Escape: V1's pin alone is selected; the line is `xschem select pin [idx R1] 1 clear`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get [lindex $r 1] sel] [hasline [lindex $r 0] "xschem select pin [idx R1] 1 clear"]] {1 {{pin V1 1}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set ::en_pin_select 0 ; xschem set en_pin_select 0
    }

    group H {
        set w [widx 0 -100 0 -30]
        set r [session_replay {xschem hilight_net_interactive ; clickat 0 -60 ; esc}]
        lassign $r lines sess
        check "RB2225-H1 nothing selected, the net highlight mode (the key 9), a click on the wire above V1, Escape: the net IN is highlighted and nothing is selected; the click's three lines are `xschem select_at <the click's place>`, `xschem hilight_net_interactive selection`, `xschem select wire $w clear`; the log's lines given again end with the session's highlight and selection, the mode off" \
            [list [same $r] [dict get $sess hil] [dict get $sess sel] \
                  [expr {[string match {xschem select_at *} [lindex $lines 0]] && [lrange $lines 1 2] eq [list {xschem hilight_net_interactive selection} "xschem select wire $w clear"]}]] {1 IN {} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {xschem hilight_net_interactive ; clickat 0 -60 ; clickat 0 60 ; clickat 350 0 ; esc}]
        lassign $r lines sess
        check "RB2225-H2 the mode, a click on the wire above V1, one on the wire below it, one on the body of RD (no net: nothing is done), Escape: two nets are highlighted; two lines `xschem hilight_net_interactive selection`; the log's lines given again end where the session ended" \
            [list [same $r] [llength [dict get $sess hil]] [llength [lsearch -all -exact $lines {xschem hilight_net_interactive selection}]]] {1 2 2}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {xschem hilight_net_interactive ; clickat 0 -60 ; clickat 0 60 ; esc ; xschem unhilight_net_interactive ; clickat 0 -60 ; esc}]
        lassign $r lines sess
        check "RB2225-H3 two nets highlighted in the mode, Escape, the unhighlight mode (the key 8), a click on the wire above V1, Escape: one net is left highlighted; the click's line is `xschem unhilight_net_interactive selection`; the log's lines given again end where the session ended" \
            [list [same $r] [llength [dict get $sess hil]] [hasline $lines {xschem unhilight_net_interactive selection}]] {1 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 -60 ; xschem hilight_net_interactive}]
        check "RB2225-H4 a wire selected and the key 9 (the highlight at once, the wire stays selected, as before): the log's lines given again end where the session ended" \
            [list [same $r] [dict get [lindex $r 1] hil] [llength [dict get [lindex $r 1] sel]]] {1 IN 1}
        if {![same $r]} { puts "      [why $r]" }
        # the sheet differs from the session's (the second reader's c7): the wire is deleted
        # before the lines are given again. The click's first line selects nothing there; its
        # second line does nothing (the plain command switched the highlight mode on)
        set ::w_gone [widx 0 -100 0 -30]
        proc wire_gone {lines} { linsert $lines 0 "xschem unselect_all ; xschem select wire $::w_gone ; xschem delete ; xschem unselect_all" }
        set r [session_replay {xschem hilight_net_interactive ; clickat 0 -60 ; esc} wire_gone]
        lassign $r lines sess rep rc
        check "RB2225-H5 the mode, a click on the wire above V1, Escape: the click wrote its second line, `xschem hilight_net_interactive selection`; then the log's lines given again on the bench with THAT WIRE DELETED first: the second line finds nothing selected and does nothing: the replay ends with no mode on, no net highlighted, nothing selected" \
            [list $rc [dict get $rep ui] [dict get $rep hil] [dict get $rep sel] [dict get $sess hil] [hasline $lines {xschem hilight_net_interactive selection}]] {0 0 {} {} IN 1}
        rename wire_gone {}
    }

    # ── THE CLICK'S LINE NAMES THE PLACE THE CLICK READ (the repair pass, the second reader's F2).
    # With no crosshair standing for the pointer (the stock settings, which these rows run with)
    # a click reads the arrow's own place; its line held the snap point of that place, and
    # given again it found another object, or none. The two places below are on the label l1
    # (net IN, at the far end of the wire above V1), between two snap points: the snap point of
    # the first finds nothing, that of the second finds the wire. A device is found by its
    # box, so the rows do not lean on the zoom.
    proc obj_at {x y} { set r [xschem object_at $x $y] ; expr {[llength $r] == 4 ? [lrange $r 0 1] : $r} }
    group C {
        start
        set l1 "instance [idx l1]"
        check "RB2225-C0 the premise of the rows C on the bench: at (-24,-106) and at (-4,-104) the arrow's place finds the label l1; the snap point of the first, (-20,-110), finds nothing, and that of the second, (0,-100), finds another thing than l1; at (185,24) the arrow's place finds the label l4 and its snap point, (190,20), the body of R1" \
            [list [obj_at -24 -106] [obj_at -20 -110] [obj_at -4 -104] [expr {[obj_at 0 -100] ni [list {} $l1]}] [obj_at 185 24] [obj_at 190 20]] \
            [list $l1 {} $l1 1 "instance [idx l4]" "instance [idx R1]"]
        set r [session_replay {xschem hilight_net_interactive ; clickat -24 -106 ; esc}]
        lassign $r lines sess rep
        check "RB2225-C1 no crosshair, the highlight mode, a click on the label l1 between two snap points (its snap point finds nothing), Escape: the net IN is highlighted and nothing is selected; the log's lines given again highlight the SAME net, select nothing and leave no mode on" \
            [list [same $r] [dict get $sess hil] [dict get $sess sel] [dict get $rep ui]] {1 IN {} 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {xschem hilight_net_interactive ; clickat -4 -104 ; esc}]
        lassign $r lines sess rep
        check "RB2225-C2 the same click at the other place (its snap point finds the wire): the log's lines given again highlight the same net and leave NOTHING selected that the session did not select" \
            [list [same $r] [dict get $sess hil] [dict get $rep sel]] {1 IN {}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat -24 -106 ; key 65535}]
        lassign $r lines sess rep
        check "RB2225-C3 no crosshair, a plain click on the label l1 between two snap points (its snap point finds nothing), then Delete: l1 is deleted in the session, and the log's lines given again delete the SAME device (eleven devices are left, l1 not among them)" \
            [list [same $r] [lsearch -index 0 [dict get $sess devs] l1] [llength [dict get $rep devs]] [lsearch -index 0 [dict get $rep devs] l1]] {1 -1 11 -1}
        if {![same $r]} { puts "      [why $r]" }
        # with the crosshair standing for the pointer (the Cadence settings) a click reads the
        # snap point, and its line is the snap point's, byte for byte what it has always been
        set r [session_replay {set ::draw_crosshair 1 ; clickat 185 24 ; set ::draw_crosshair 0}]
        set ::draw_crosshair 0
        lassign $r lines sess rep
        check "RB2225-C4 with the crosshair standing for the pointer, a click with the arrow on the label l4 takes what the crosshair is on (R1, at the snap point), not the label under the arrow, and its line is the snap point's, `xschem select_at 190 20`, as it has always been, with the pick distance of the view behind it (issue 2250); the log's lines given again end with the session's selection" \
            [list [same $r] [dict get $sess sel] [hasline $lines {xschem select_at 190 20 -pick *}]] {1 {{inst R1}} 1}
        if {![same $r]} { puts "      [why $r]" }
    }
    rename obj_at {}

    # ── THE LAST PASS (the closing reader's F3, F2, F4) ─────────────────────────────────
    # a line typed in the Command window: through its own entry and ciw_exec where the window
    # is up, by ciw_exec's own sequence where it is not
    proc typed {cmd} {
        if {$::GUI && [winfo exists .ciw.c.e]} {
            .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
        } else {
            xschem log_action -reset ; xschem log_action -suppressecho 1
            set ::ciw_out_pending {}
            set code [catch {uplevel #0 $cmd} res]
            xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
        }
        update idletasks
    }
    # the lines given again by a typed `source <file>` on the bench as saved, the session log
    # on: {the command lines THAT session's log gained} {its end}
    proc source_typed {lines {pre {}}} {
        set lf [file join $::scratch given_2225.tcl]
        set f [open $lf w] ; puts $f [join $lines \n] ; close $f
        start
        uplevel #0 $pre
        set n0 [logsize]
        typed [list source $lf]
        set st [state]
        xschem log_action {# end of the steps}
        set out {} ; foreach l [loggained $n0] { if {[string match {xschem *} $l]} { lappend out $l } }
        catch {xschem abort_operation} ; esc ; esc
        file delete -force $lf
        list $out $st
    }
    proc sel_at_lines {lines} { lsearch -all -inline -glob $lines {xschem select_at *} }
    group L {
        start ; set n0 [logsize] ; set ::draw_crosshair 1
        xschem select_at 185.3 24.2 ; set s [selstate]
        xschem log_action {# end of the steps} ; set ::draw_crosshair 0
        check "RB2225-L1 with the crosshair standing for the pointer, the COMMAND `xschem select_at 185.3 24.2` (a place off the grid, on the label l4; its snap point is on R1) takes l4, the thing at the place it was given, and its line names that place, `xschem select_at 185.3 24.2`, not the snap point" \
            [list $s [loggained $n0]] [list {{inst l4}} {{xschem select_at 185.3 24.2}}]

        # the closing reader's case: a log of the stock settings, given again under the
        # crosshair by a typed `source`; then the log THAT session wrote, given again
        set r [session_replay {xschem hilight_net_interactive ; clickat -24 -106 ; esc ; clickat 185 24 ; key 65535}]
        lassign $r A sess
        lassign [source_typed $A {set ::draw_crosshair 1}] B stB ; set ::draw_crosshair 0
        lassign [replay_of $B] repB rcB
        check "RB2225-L2 a session with no crosshair (a highlight click on the label l1, Escape, a click on the label l4, Delete), its log given again under the crosshair by `source` typed in the Command window: that session's log names the two places as they were given (the lines of the first log), and given again it ends where the first session ended: l4 deleted and R1 still there, the net IN highlighted, no mode on, nothing selected" \
            [list [expr {[llength [sel_at_lines $A]] == 2 && [sel_at_lines $B] eq [sel_at_lines $A]}] \
                  [expr {[dict get $stB devs] eq [dict get $sess devs]}] [lsearch -index 0 [dict get $sess devs] l4] \
                  [expr {[lsearch -index 0 [dict get $sess devs] R1] >= 0}] \
                  [expr {!$rcB && [dict get $repB devs] eq [dict get $sess devs]}] [dict get $repB hil] [dict get $repB ui] [dict get $repB sel]] \
            {1 1 -1 1 1 IN 0 {}}
        if {[dict get $repB devs] ne [dict get $sess devs]} { puts "      first log {$A} ; second log {$B}" }

        # the second telling of a highlight click: log A (the session's), log B (the log of the
        # session that was GIVEN log A by a typed `source`)
        set w [widx 0 -100 0 -30]
        set r [session_replay {xschem hilight_net_interactive ; clickat 0 -60 ; esc}]
        lassign $r A sess
        set n0 [logsize] ; replay_of $A ; xschem log_action {# end of the steps}
        set door {} ; foreach l [loggained $n0] { if {[string match {xschem select_at*} $l] || [string match {xschem *hilight*} $l]} { lappend door $l } }
        lassign [source_typed $A] B stB
        lassign [replay_of $B] rep1 rc1
        lassign [replay_of [linsert $B 0 "xschem unselect_all ; xschem select wire $w ; xschem delete ; xschem unselect_all"]] rep2 rc2
        check "RB2225-L3 a highlight click's lines given again: by the door (Tools > Replay action log...) the log gains none of them; by `source` typed in the Command window that session's log holds the click's place as it was given and the second line WITH the word, `xschem hilight_net_interactive selection`; that second log given again on the bench highlights the net IN and leaves no mode on, and on the bench with the wire deleted first it does nothing: no mode on, no net highlighted, nothing selected" \
            [list $door [expr {[lindex $B 0] eq [lindex $A 0]}] [lindex $B 1] [dict get $stB hil] \
                  $rc1 [dict get $rep1 ui] [dict get $rep1 hil] $rc2 [dict get $rep2 ui] [dict get $rep2 hil] [dict get $rep2 sel]] \
            [list {} 1 {xschem hilight_net_interactive selection} IN 0 0 IN 0 0 {} {}]
        check "RB2225-L3b A LIMIT, PINNED AS IT IS (item RD's list; issue 2225, Limits): the click's third line, `xschem select wire $w clear`, is a command that writes no line of its own, so the second log does not hold it, and the second log given again leaves the wire above V1 selected where the session had nothing selected" \
            [list [llength $B] [dict get $sess sel] [dict get $rep1 sel]] [list 2 {} [list [list wire [list 0 -100 0 -30]]]]

        start ; set n0 [logsize]
        typed {xschem select_at 350 0} ; set s [selstate]
        xschem log_action {# end of the steps}
        check "RB2225-L4 `xschem select_at 350 0` typed in the Command window with no click held before it: RD is selected and the line stands ONCE in the log (the command holds its own line; the window's writer drops the held line that is the line it writes)" \
            [list $s [sel_at_lines [loggained $n0]]] [list {{inst RD}} {{xschem select_at 350 0}}]
        start ; set n0 [logsize] ; set ::draw_crosshair 1
        typed {xschem select_at 185 24} ; set s [selstate]
        xschem log_action {# end of the steps} ; set ::draw_crosshair 0
        check "RB2225-L4b the same under the crosshair with a place off the snap grid, `xschem select_at 185 24` typed: the label l4 (the thing at the place given) is selected and the log holds that ONE line, not the snap point's line `xschem select_at 190 20` before it" \
            [list $s [sel_at_lines [loggained $n0]]] [list {{inst l4}} {{xschem select_at 185 24}}]
    }
    rename typed {} ; rename source_typed {} ; rename sel_at_lines {}

    group G {
        set ::en_pin_select 1 ; xschem set en_pin_select 1
        set pre {set ::en_pin_select 1 ; xschem set en_pin_select 1 ; }
        set r [session_replay "$pre clickat 200 30"]
        check "RB2225-G1 pin selection on, nothing selected, a click on the lower pin of R1: the pin is selected; the click's line is `xschem select pin [idx R1] 1`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get [lindex $r 1] sel] [hasline [lindex $r 0] "xschem select pin [idx R1] 1"]] {1 {{pin R1 1}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$pre clickat 0 0 ; shiftclick 200 30 ; shiftclick 0 30"]
        check "RB2225-G2 V1 selected, a Shift click on the lower pin of R1 and one on the lower pin of V1: the device and the two pins are selected; two lines `xschem select pin ...`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get [lindex $r 1] sel] [llength [lsearch -all -glob [lindex $r 0] {xschem select pin *}]]] {1 {{inst V1} {pin R1 1} {pin V1 1}} 2}
        if {![same $r]} { puts "      [why $r]" }
        # the plain click on a pin lets go of what was selected before: its press writes the
        # line of that (issue 2242, `xschem unselect_all` at the gesture's own site; issue 1620's
        # question is not touched), so the replay has the pin alone. This row pinned the limit
        # ("V1 STILL selected there") until issue 2242 cured it.
        set r [session_replay "$pre clickat 0 0 ; clickat 200 30"]
        lassign $r lines sess rep
        check "RB2225-G3 (the limit this row pinned is cured by issue 2242) V1 selected, then a plain click on the lower pin of R1: the pin alone is selected in the session, and the log's lines given again end with the pin alone (V1 was still selected there)" \
            [list [dict get $sess sel] [dict get $rep sel] [expr {[sheet_of $sess] eq [sheet_of $rep]}]] {{{pin R1 1}} {{pin R1 1}} 1}
        set ::en_pin_select 0 ; xschem set en_pin_select 0
    }

    group M {
        # forty mixed actions of the kinds the card names, each at a device or a wire where it
        # stands at that moment; then the lines given again on the bench as saved. Where the
        # steps need nothing selected they say so with the command that has a line (`xschem
        # unselect_all`). (A plain click on the empty sheet that lets a selection go writes that
        # line too since issue 2242's pass A, the user's ruling of 12 December 2026: rows C of
        # test_log_ends_as_session_2241; these steps do not use it.)
        proc act {i} {
            set devs {V1 R1 RD x1 V1 R1}
            set d [lindex $devs [expr {$i % [llength $devs]}]]
            lassign [where $d] x y
            if {$d eq {x1}} { set y [expr {$y + 10}] }
            set moves {{-40 0} {0 -40} {60 20} {20 60} {-20 -60} {40 -20}}
            lassign [lindex $moves [expr {($i / 7) % [llength $moves]}]] dx dy
            switch -- [expr {$i % 7}] {
                0 { clickat $x $y }
                1 { shiftclick $x $y }
                2 { xschem unselect_all ; mpick $x $y [expr {$x + $dx}] [expr {$y + $dy}] }
                3 { clickat $x $y ; lassign [where RD] a b ; shiftclick $a $b ; altclick $x $y }
                4 { clickat $x $y ; lassign [where RD] a b ; shiftclick $a $b ; xschem deselect_mode ; clickat $a $b ; esc }
                5 { xschem unselect_all ; xschem hilight_net_interactive
                    lassign [lrange [xschem wire_coord [expr {$i % [xschem get wires]}]] 0 3] a b c e
                    clickat [expr {round(($a + $c) / 20.0) * 10}] [expr {round(($b + $e) / 20.0) * 10}] ; esc }
                6 { xschem unselect_all ; set ::en_pin_select 1 ; xschem set en_pin_select 1
                    lassign [where R1] a b ; clickat $a [expr {$b + 30}]
                    set ::en_pin_select 0 ; xschem set en_pin_select 0 }
            }
            for {set k 0} {$k < 3 && ([xschem get ui_state] & ~8) != 0} {incr k} { esc }
        }
        set r [session_replay {for {set i 0} {$i < 40} {incr i} { act $i }}]
        lassign $r lines sess rep rc
        check "RB2225-M1 forty mixed actions (clicks, Shift clicks, pick-ups after `m`, Alt clicks, deselect mode clicks, net highlight clicks, clicks that take a pin), then the log's lines given again on the bench as saved: the replay ends where the session ended (devices, wires, selection, highlights); the log holds lines of each kind" \
            [list [same $r] [hasline $lines {xschem move_objects * kissing stretch}] [hasline $lines {xschem select instance * clear}] \
                  [hasline $lines {xschem hilight_net_interactive selection}] [hasline $lines {xschem select pin *}] \
                  [expr {[llength [lsearch -all -glob $lines {xschem move_objects *}]] >= 5}]] {1 1 1 1 1 1}
        if {![same $r]} { puts "      [why $r]" }
        puts "      (RB2225-M1: [llength $lines] lines; [llength [lsearch -all -glob $lines {xschem move_objects *}]] moves; the session ended with [llength [dict get $sess wires]] wires)"
        rename act {}
    }
    if {!$GUI} {
        puts "skip: RB2225-T1 -- a second tab needs a display"
    } else {
    group T {
        # The note of "this move took the wires on its pins" is the window's own
        # (xctx->move_took_wires): a click and a key in a second tab, where no move is under
        # way, do not take down the note of the move that waits in the first. The boxes of a
        # second tab on the same file are answered at once.
        foreach b {tk_messageBox alert_ ask_save} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_2225 } }
        proc ::tk_messageBox {args} { return ok }
        proc ::alert_ {args} { return 1 }
        proc ::ask_save {args} { return yes }
        proc moving {} { expr {([xschem get ui_state] & 32) != 0} }
        start ; set n0 [logsize]
        clickat 0 0 ; key 109 ; hover -50 0
        set m1 [moving]
        xschem new_schematic create {} $::TB ; update
        set t2 [xschem get current_win_path]
        xschem zoom_full ; update idletasks
        set m2 [moving]
        lassign [where R1] a b ; clickat $a $b ; esc
        xschem new_schematic switch .drw ; update
        set m1b [moving]
        hover -50 0 ; hover -100 0 ; clickat -100 0
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        esc ; esc
        catch {xschem new_schematic switch .drw {} 0}
        foreach w [list .x1.drw .x2.drw .x3.drw] { catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 } }
        catch {xschem new_schematic switch .drw {} 0} ; update
        check "RB2225-T1 V1 clicked and the key `m` in tab 1 (the move under way), a second tab, there a click on R1 and Escape, back in tab 1 the click that puts V1 down 100 to the left: the move is still under way there and its line carries `stretch` (the note is the window's own)" \
            [list $m1 $m2 $m1b [hasline $lines {xschem move_objects -100 0 kissing stretch}] [expr {$t2 ne {.drw}}]] {1 0 1 1 1}
        if {![hasline $lines {xschem move_objects -100 0 kissing stretch}]} { puts "      lines {$lines}" }
        foreach b {tk_messageBox alert_ ask_save} { rename ::$b {} ; if {[llength [info commands ::${b}_2225]]} { rename ::${b}_2225 ::$b } }
        rename moving {}
    }
    }
}
finish
