# test_ctrl_press_line_2249.tcl -- issue 2249: the session log writes a press with Ctrl held as
# what it did (doc/claude/issues/2249-*.md).
#
# A press with Ctrl held lets nothing go and takes the object beside the selection; its line was
# the plain click's, so the log given again let the selection go: R1 clicked, then V1 dragged
# with Ctrl held moved R1 AND V1 in the session and V1 alone in the replay. A click with Ctrl
# held and no drag ends with nothing selected (the launcher's road takes the object off the
# selection again) and had no line for that: the replay ended with the object selected, and
# the next key acted on it.
#
#   K*  every arm: what the two gestures do in the session (controls: the press is not changed)
#   P*  the lines of the press and of the click, and the log given again: in this xschem on
#       the bench as saved, and in a FRESH xschem (another process, another view), with one key
#       further on in both: the Delete key, `u`, the redo, the key `m` and a click
#   L*  a launcher that has a command; the other profile (the stock mouse); L4: there a drag
#       begun on an object is a selection rectangle, which writes its own line (issue 2251)
#   X*  the crosshair standing for the pointer (the user's form)
#   R*  THE WORD `add` ONLY WHERE SOMETHING WAS SELECTED AT THE PRESS, for Ctrl and for Shift:
#       after a gesture that let the selection go, a press with either key takes its object
#       alone in the session, and its line is the plain one (with the word the log given again
#       kept what the session had let go, and the drag and the Delete key took it too)
#
# Rows P, L and X read the session log: they run with --logdir (run_suites.sh --logdir, and the
# display lane of the full regression). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R14-B-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ctrl_press_line_2249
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

# 1 when a line is a click's and carries the word `add` (with no crosshair standing for the
# pointer the pick distance of the view follows it, issue 2250: `... add -pick <d>`)
proc hasadd {line} { expr {[string match {xschem select_at *} $line] && [regexp { add( -pick \S+( -wire \S+)?)?$} $line]} }
# the further steps: the Delete key; `u`; the redo; the key `m` with the pointer on the empty
# sheet (between R1 and RD), the pointer taken 100 down, a click
set DEL {pl_hover 275 70 ; pl_key 65535}
set UNDO {pl_key 117}
set REDO {pl_key 85 1}
set MOVE {pl_hover 275 70 ; pl_key 109 ; pl_hover 275 120 ; pl_hover 275 170 ; pl_click 275 170}

# ── every arm: what the gestures do (controls; the press itself is not changed) ─────────
group K {
    begin $PL_USER
    pl_click 200 0
    pl_drag 0 0 -100 0 4
    set st [pl_state]
    check "B2249-K1 a control: R1 clicked, then V1 (not selected) dragged 100 to the left with Ctrl held: V1 is 100 to the left, R1 too (the press took V1 beside R1 and the drag moved both), and both are selected" \
        [list [pl_place $st V1] [pl_place $st R1] [selof $st]] {{-100 0} {100 0} {{inst R1} {inst V1}}}
    begin $PL_USER
    pl_click 200 0
    pl_click 0 0 4
    check "B2249-K2 a control: R1 clicked, then a click on V1 with Ctrl held and no drag: nothing is selected" \
        [selof [pl_state]] {}
    begin $PL_USER
    pl_click 200 0 ; pl_click 0 0 1
    set two [selof [pl_state]]
    pl_click 0 0 4
    check "B2249-K3 a control, pinned as it is (whether it is a fault is another card): R1 and V1 selected, a click on V1 with Ctrl held: nothing is selected" \
        [list $two [selof [pl_state]]] {{{inst R1} {inst V1}} {}}
}

if {[logfile] eq {}} {
    puts "skip: B2249-P B2249-L B2249-X rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group P {
        set r [session $PL_USER {pl_click 200 0 ; pl_drag 0 0 -100 0 4} [list $DEL $UNDO $REDO]]
        lassign [parts $r] lines sess further
        check "B2249-P1 R1 clicked, then V1 dragged 100 to the left with Ctrl held: three lines, the second ends with the word `add`, the third is `xschem move_objects -100 0`; given again in this xschem and in a fresh one, V1 AND R1 are 100 to the left and both selected, as in the session; the Delete key then deletes R1 and V1 in both, `u` gives both back and the redo takes both again" \
            [list [same $r] [llength $lines] [hasadd [lindex $lines 1]] [lindex $lines 2] \
                  [pl_place $sess V1] [pl_place $sess R1] [selof $sess] \
                  [expr {[lsearch [pl_names [lindex $further 0]] R1] < 0 && [lsearch [pl_names [lindex $further 0]] V1] < 0}] \
                  [expr {[lsearch [pl_names [lindex $further 1]] R1] >= 0 && [lsearch [pl_names [lindex $further 1]] V1] >= 0}] \
                  [expr {[lsearch [pl_names [lindex $further 2]] R1] < 0 && [lsearch [pl_names [lindex $further 2]] V1] < 0}]] \
            {1 3 1 {xschem move_objects -100 0} {-100 0} {100 0} {{inst R1} {inst V1}} 1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_drag 0 0 -100 0 4} [list $MOVE]]
        lassign [parts $r] lines sess further
        check "B2249-P2 the same gesture, then the key `m`, the pointer taken 100 down, a click: R1 and V1 both go 100 down, in the session and after the log's lines in a fresh xschem" \
            [list [same $r] [pl_place [lindex $further 0] V1] [pl_place [lindex $further 0] R1]] {1 {-100 100} {100 100}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_click 0 0 4} [list $DEL $UNDO]]
        lassign [parts $r] lines sess further
        check "B2249-P3 R1 clicked, then a click on V1 with Ctrl held and no drag: the session ends with nothing selected; the press's line ends with `add`, the click's own line follows, and the last line takes V1 off the selection again (`xschem select instance <n of V1> clear`); given again in this xschem and in a fresh one nothing is selected, and the Delete key then deletes nothing in both (twelve devices stay)" \
            [list [same $r] [selof $sess] [hasadd [lindex $lines 1]] \
                  [string match {xschem select_at *} [lindex $lines 2]] [hasadd [lindex $lines 2]] \
                  [lindex $lines end] [llength [pl_names [lindex $further 0]]]] \
            [list 1 {} 1 1 0 "xschem select instance [pl_idx V1] clear" 12]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 0 0 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-P4 nothing selected, a click on V1 with Ctrl held: nothing is selected in the session; the press's line is the plain one, WITHOUT the word `add` (nothing was selected at the press); the last line is `xschem select instance <n of V1> clear`, and the replays end with nothing selected; the Delete key deletes nothing" \
            [list [same $r] [selof $sess] [string match {xschem select_at *} [lindex $lines 0]] [hasadd [lindex $lines 0]] [lindex $lines end] [llength [pl_names [lindex $further 0]]]] \
            [list 1 {} 1 0 "xschem select instance [pl_idx V1] clear" 12]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_click 0 0 1 ; pl_click 0 0 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-P5 R1 and V1 selected (a click, a Shift click), then a click on V1 with Ctrl held: the session ends with nothing selected (what the press DID, pinned as it is) and so do the replays; the Delete key deletes nothing in both" \
            [list [same $r] [selof $sess] [lindex $lines end] [llength [pl_names [lindex $further 0]]]] \
            [list 1 {} "xschem select instance [pl_idx V1] clear" 12]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_drag 0 0 -100 0 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-P6 nothing selected, V1 dragged 100 to the left with Ctrl held: V1 went without its wires and stays selected; the press's line is the plain one, without the word `add`; the replays end as the session, and the Delete key deletes V1 and nothing else in both" \
            [list [same $r] [hasadd [lindex $lines 0]] [pl_place $sess V1] [selof $sess] [dict get $sess wires] \
                  [expr {[lsearch [pl_names [lindex $further 0]] V1] < 0}] [llength [pl_names [lindex $further 0]]]] \
            {1 0 {-100 0} {{inst V1}} {{0 -100 0 -30} {0 30 0 100} {200 -100 200 -30}} 1 11}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_click 0 -60 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-P8 R1 clicked, then a click ON the wire above V1 with Ctrl held: nothing is selected in the session; the last line takes the WIRE off the selection (`xschem select wire <n> clear`); the replays end with nothing selected and the Delete key deletes nothing (three wires stay)" \
            [list [same $r] [selof $sess] [string match {xschem select wire * clear} [lindex $lines end]] [llength [dict get [lindex $further 0] wires]]] {1 {} 1 3}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {pl_click 200 0 ; pl_drag 0 -60 -40 -60 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-P9 R1 clicked, then the wire above V1 dragged 40 to the left with Ctrl held: the wire went and R1 and the wire are selected; the replays end as the session, and the Delete key deletes R1 and that wire in both" \
            [list [same $r] [selof $sess] [hasadd [lindex $lines 1]] [lindex $lines 2] \
                  [expr {[lsearch [pl_names [lindex $further 0]] R1] < 0}] [dict get [lindex $further 0] wires]] \
            {1 {{inst R1} {wire {-40 -100 -40 -30}}} 1 {xschem move_objects -40 0} 1 {{0 30 0 100} {200 -100 200 -30}}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_click 0 0 1 ; pl_drag 350 0 350 100 1} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-P7 a control, Shift is what it was: R1 clicked, a Shift click on V1, RD dragged with Shift held (a copy): the lines of the Shift presses end with `add` as before, and the replays end as the session" \
            [list [same $r] [hasadd [lindex $lines 1]] [hasadd [lindex $lines 2]] \
                  [string match {xschem copy_objects 0 100*} [lindex $lines 3]]] {1 1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    group L {
        # a launcher with a command: its command runs in the session; the lines of the click are
        # the same three, and the command itself has no line of its own (Limits of the issue)
        set ::t2249 0
        set prep {xschem setprop instance [pl_idx RD] tclcommand {incr ::t2249}}
        begin $PL_USER ; uplevel #0 $prep
        set n0 [logsize]
        pl_click 350 0 4
        set ran $::t2249 ; set sel1 [selof [pl_state]]
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        check "B2249-L1 RD made a launcher (`tclcommand`), nothing selected, a click on it with Ctrl held: its command ran once, nothing is selected, and the click's lines are the press's (the plain line: nothing was selected at the press), the click's own and `xschem select instance <n of RD> clear`" \
            [list $ran $sel1 [llength $lines] [hasadd [lindex $lines 0]] [lindex $lines end]] \
            [list 1 {} 3 0 "xschem select instance [pl_idx RD] clear"]
        xschem set_modify 0

        # the other profile (the stock mouse: no drag of an object, Ctrl and a click is the launcher's key)
        set r [session $PL_STOCK {pl_click 200 0 ; pl_click 0 0 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-L2 the other profile (`cadence_compat` and `intuitive_interface` off): R1 clicked, a click on V1 with Ctrl held: both are selected in the session (two objects: no launcher runs), the press's line ends with `add`, and the replays end with both selected; the Delete key deletes R1 and V1 in both" \
            [list [same $r] [selof $sess] [hasadd [lindex $lines end]] \
                  [expr {[lsearch [pl_names [lindex $further 0]] V1] < 0 && [lsearch [pl_names [lindex $further 0]] R1] < 0}]] \
            {1 {{inst R1} {inst V1}} 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_STOCK {pl_click 0 0 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-L3 the other profile, nothing selected, a click on V1 with Ctrl held: nothing is selected in the session; the press's line is the plain one, WITHOUT the word `add`; the last line is `xschem select instance <n of V1> clear`; the replays end with nothing selected and the Delete key deletes nothing" \
            [list [same $r] [selof $sess] [string match {xschem select_at *} [lindex $lines 0]] [hasadd [lindex $lines 0]] [lindex $lines end] [llength [pl_names [lindex $further 0]]]] \
            [list 1 {} 1 0 "xschem select instance [pl_idx V1] clear" 12]
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        # The same profile, the press followed by a DRAG: there a drag is a selection rectangle,
        # whatever it begins on. The press's line is right for the press (R1 was selected: the
        # word `add`); the rectangle then lets R1 and V1 go and takes V1, and writes its own
        # line (issue 2251: in place of the selection).
        set r [session $PL_STOCK {pl_click 200 0 ; pl_drag 0 0 -100 0 4} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2249-L4 the other profile, R1 clicked, then a drag begun on V1 with Ctrl held: the drag is a selection rectangle there, which lets R1 and V1 go and takes V1; the press's line ends with `add`, the rectangle's line follows (`xschem select_inside ... replace ...`), and the replays end as the session, with V1 alone selected; the Delete key deletes V1 alone in both (R1 stays)" \
            [list [same $r] [selof $sess] [llength $lines] [hasadd [lindex $lines 1]] [string match {xschem select_inside * replace *} [lindex $lines end]] \
                  [selof [dict get $r inproc]] [selof [lindex [dict get $r child] 2]] \
                  [expr {[lsearch [pl_names [lindex $further 0]] V1] < 0}] [expr {[lsearch [pl_names [lindex $further 0]] R1] >= 0}]] \
            {1 {{inst V1}} 3 1 1 {{inst V1}} {{inst V1}} 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        uplevel #0 $PL_USER
    }

    group X {
        set on "$PL_USER ; set ::draw_crosshair 1"
        set r [session $on {pl_click 200 0 ; pl_drag 0 0 -100 0 4} [list $DEL]]
        set ::draw_crosshair 0
        lassign [parts $r] lines sess further
        check "B2249-X1 with the crosshair standing for the pointer: R1 clicked, V1 dragged 100 to the left with Ctrl held: the lines are `xschem select_at 200 0`, `xschem select_at 0 0 add` (each with the pick distance behind it, issue 2250), `xschem move_objects -100 0`, and the replays end as the session (both moved, both selected; the Delete key deletes both)" \
            [list [same $r] [nopick $lines] [allpick $lines] [selof $sess]] \
            {1 {{xschem select_at 200 0} {xschem select_at 0 0 add} {xschem move_objects -100 0}} 1 {{inst R1} {inst V1}}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $on {pl_click 200 0 ; pl_click 0 0 4} [list $DEL]]
        set ::draw_crosshair 0
        lassign [parts $r] lines sess further
        check "B2249-X2 with the crosshair: R1 clicked, a click on V1 with Ctrl held: the lines are `xschem select_at 200 0`, `xschem select_at 0 0 add`, `xschem select_at 0 0` (each with the pick distance behind it), `xschem select instance <n of V1> clear`; nothing is selected in the session and in the replays" \
            [list [same $r] [nopick $lines] [allpick $lines] [selof $sess]] \
            [list 1 [list {xschem select_at 200 0} {xschem select_at 0 0 add} {xschem select_at 0 0} "xschem select instance [pl_idx V1] clear"] 1 {}]
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $on {pl_click 0 0 ; pl_click 200 0 1 ; pl_drag 0 0 -100 0}]
        set ::draw_crosshair 0
        lassign [parts $r] lines sess further
        check "B2249-X3 with the crosshair, the gestures without Ctrl are what they were, with the pick distance behind each click's line: a click, a Shift click, a drag of the selection" \
            [list [same $r] [nopick $lines] [allpick $lines]] \
            {1 {{xschem select_at 0 0} {xschem select_at 200 0 add} {xschem move_objects -100 0 kissing stretch}} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # THE WORD `add` ONLY WHERE SOMETHING WAS SELECTED AT THE PRESS. The bench with a free wire, a
    # text and a launcher added (a second file in the scratch folder, loaded by the session
    # and by the fresh xschem alike).
    group R {
        set TBX [file join $::scratch tbx.sch]
        set f [open $TBX w]
        puts -nonewline $f $::TB0
        puts $f "N 600 -100 700 -100 {}\nT {hello} 600 60 0 0 0.4 0.4 {}\nC {devices/launcher} 620 150 0 0 {name=h1 descr=\"b\" tclcommand=\"incr ::t2249\"}"
        close $f
        set TBsave $::TB ; set ::TB $TBX
        set U "$PL_USER ; set ::draw_crosshair 1"
        set E "$U ; set ::escape_deselects 1"
        set DELX {pl_hover 270 80 ; pl_key 65535}
        # the line of the Ctrl (or Shift) press that met nothing selected: the number of the
        # line in the log's lines of the case, and that it is a click's line without the word
        proc plainpress {lines n} {
            set l [lindex $lines $n]
            expr {[string match {xschem select_at *} $l] && ![hasadd $l]}
        }
        # the number of the first click's line after the first line of a case (the press that
        # follows the gesture which let R1 go)
        proc nextpress {lines} {
            set i 0
            foreach l $lines { if {$i > 0 && [string match {xschem select_at *} $l]} { return $i } ; incr i }
            return -1
        }
        # Seven cases where a gesture let R1 go before the press (a Ctrl rectangle on the empty
        # sheet, an Alt rectangle over R1, Escape with `escape_deselects` on)
        set got {} ; set want {}
        foreach {tag settings steps} [list \
            U-rectcdrag $U {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_drag 0 0 -100 0 4} \
            U-rectctext $U {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_drag 610 70 610 120 4} \
            U-rectcwire $U {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_drag 0 -60 -40 -60 4} \
            U-altrcdrag $U {pl_click 200 0 ; pl_drag 150 -50 250 50 8 ; pl_drag 0 0 -100 0 4} \
            U-escctrl   $E {pl_click 200 0 ; pl_hover 270 80 ; pl_key 65307 ; pl_drag 0 0 -100 0 4} \
            S-rectctrl  $PL_STOCK {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_click 0 0 4} \
            S-rectcdrag $PL_STOCK {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_drag 0 0 -100 0 4}] {
            set r [session $settings $steps [list $DELX]]
            set ::draw_crosshair 0 ; set ::escape_deselects 0
            lassign [parts $r] lines sess further
            lappend got [list $tag [same $r] [plainpress $lines [nextpress $lines]] [expr {[lsearch -exact [selof $sess] {inst R1}] < 0}] \
                              [expr {[lsearch [pl_names [lindex $further 0]] R1] >= 0}]]
            lappend want [list $tag 1 1 1 1]
            if {![same $r]} { puts "FAIL-why: $tag: [why $r]" }
        }
        check "B2249-R1 R1 clicked and let go again by a gesture (a Ctrl rectangle on the empty sheet; an Alt rectangle over R1; Escape with `escape_deselects` on), then a press with Ctrl held on another object and a drag (a device, a text, a wire) or a click: seven cases, the crosshair's profile and the stock one. In each the session's press met nothing selected and its line is the plain one, without `add`; R1 is not selected at the end; the replays in this xschem and in a fresh one end as the session, and the Delete key after them leaves R1 on the sheet in both" $got $want

        # eight cases that were right with the word on every Ctrl press, and stay right
        set got {} ; set want {}
        foreach {tag settings steps} [list \
            U-none      $U {pl_click 0 0 4} \
            U-launch0   $U {pl_click 620 150 4} \
            U-rectctrl  $U {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_click 0 0 4} \
            U-unsel     $U {pl_click 200 0 ; pl_click 0 0 4} \
            U-dragobj   $U {pl_click 200 0 ; pl_drag 0 0 -100 0 4} \
            U-cdragcd   $U {pl_drag 0 0 -100 0 4 ; pl_drag 200 0 240 0 4} \
            S-none      $PL_STOCK {pl_click 0 0 4} \
            S-unsel     $PL_STOCK {pl_click 200 0 ; pl_click 0 0 4}] {
            set r [session $settings $steps [list $DELX]]
            set ::draw_crosshair 0
            lappend got [list $tag [same $r]] ; lappend want [list $tag 1]
            if {![same $r]} { puts "FAIL-why: $tag: [why $r]" }
        }
        check "B2249-R2 controls, eight cases: a Ctrl click with nothing selected (on a device, on a launcher), a Ctrl click after a Ctrl rectangle that let R1 go, a Ctrl click and a Ctrl drag with R1 selected (the card's two cases), two Ctrl drags one after the other, and the stock profile's Ctrl click with nothing and with R1 selected: the replays end as the session in each, and the Delete key takes the same objects" $got $want

        # the card's two cases keep the word: something WAS selected at the press
        set r [session $U {pl_click 200 0 ; pl_drag 0 0 -100 0 4}]
        set ::draw_crosshair 0
        lassign [parts $r] lines
        check "B2249-R3 where something was selected at the press the word stands: R1 clicked, V1 dragged with Ctrl held: the press's line ends with `add` (and the pick distance)" \
            [list [same $r] [hasadd [lindex $lines 1]]] {1 1}

        # SHIFT, the older twin: its press always wrote `add`
        set got {} ; set want {}
        foreach {ptag settings} [list U $U S $PL_STOCK] {
            foreach {tag steps} {
                rectshcl {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_click 0 0 1}
                rectcsh  {pl_click 200 0 ; pl_drag 250 60 300 110 4 ; pl_drag 0 0 -100 0 5}
            } {
                set r [session $settings $steps [list $DELX]]
                set ::draw_crosshair 0
                lassign [parts $r] lines sess further
                lappend got [list $ptag-$tag [same $r] [plainpress $lines [nextpress $lines]] [expr {[lsearch -exact [selof $sess] {inst R1}] < 0}] \
                                  [expr {[lsearch [pl_names [lindex $further 0]] R1] >= 0}]]
                lappend want [list $ptag-$tag 1 1 1 1]
                if {![same $r]} { puts "FAIL-why: $ptag-$tag: [why $r]" }
            }
        }
        check "B2249-R4 the same rule for Shift: R1 clicked and let go by a Ctrl rectangle on the empty sheet, then a click on V1 with Shift held, or a drag begun on V1 with Ctrl and Shift held, in the crosshair's profile and in the stock one: the press met nothing selected and its line is the plain one; the replays end as the session (R1 not selected), and the Delete key leaves R1 on the sheet in both" $got $want

        set r [session $U {pl_click 200 0 ; pl_click 0 0 1} [list $DELX]]
        set ::draw_crosshair 0
        lassign [parts $r] lines sess further
        check "B2249-R5 Shift with something selected is what it was: R1 clicked, a click on V1 with Shift held: the press's line ends with `add`, both are selected, and the Delete key deletes both in the session and after the replay" \
            [list [same $r] [hasadd [lindex $lines 1]] [selof $sess] \
                  [expr {[lsearch [pl_names [lindex $further 0]] R1] < 0 && [lsearch [pl_names [lindex $further 0]] V1] < 0}]] \
            {1 1 {{inst R1} {inst V1}} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # a pin selected at the press counts as something selected (the word keeps it)
        set P "$PL_USER ; set ::en_pin_select 1"
        set r [session $P {pl_click 200 30 ; pl_drag 0 0 -100 0 4} [list $DELX]]
        set ::en_pin_select 0
        lassign [parts $r] lines sess further
        set pinsel [lsearch -inline -index 0 [selof $sess] pin]
        if {$pinsel eq {}} {
            puts "skip: B2249-R6 -- the click at R1's lower pin took no pin here (pin selection): the session's selection is {[selof $sess]}"
        } else {
            check "B2249-R6 a PIN selected at the press is something selected: R1's lower pin clicked (pin selection on), then V1 dragged with Ctrl held: the press's line ends with `add`, and the replays end as the session, V1 moved and the pin still selected beside it" \
                [list [same $r] [hasadd [lindex $lines end-1]] [pl_place $sess V1]] {1 1 {-100 0}}
            if {![same $r]} { puts "FAIL-why: [why $r]" }
        }

        # an older log: `add` on the line of a press that met nothing selected replays as it did
        set old [list {xschem select_at 0 0 add} {xschem delete}]
        set a [pl_fresh $old $PL_USER {}]
        check "B2249-R7 a log of before this rule, with `add` on the line of a press that met nothing selected, replays as it did: in a fresh xschem `xschem select_at 0 0 add`, `xschem delete` deletes V1 and nothing else" \
            [list [lindex $a 1] [expr {[lsearch [pl_names [lindex $a 2]] V1] < 0}] [llength [pl_names [lindex $a 2]]]] {1 1 12}
        set ::TB $TBsave
        file delete $TBX
        uplevel #0 $PL_USER
    }
}

set ::draw_crosshair 0
finish
