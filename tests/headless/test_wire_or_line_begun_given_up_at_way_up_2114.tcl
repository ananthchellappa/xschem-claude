# test_wire_or_line_begun_given_up_at_way_up_2114.tcl -- issue 2114: a wire or a line begun in
# a block is given up by the way up, with one sentence; it no longer stays in hand on the
# sheet above (doc/claude/issues/2114-*.md; the card
# `a-wire-or-a-line-begun-in-a-block-stays-in-hand-across-the-way-up`, option `give-up`).
#
# The user's steps: one level down in a block, `w` (or Shift-L) and a click: the wire hangs on
# the pointer; Ctrl-e. The wire stayed in hand on the sheet above with its start point on the
# sheet that was left, and the next click stored a wire from there. Now go_back()
# (src/actions.c) gives it up when the level is left, by the teardown the other gates use
# (abort_wire_line_command(), src/callback.c), and door_gave_up_say() says one sentence.
#
#   W*  a wire begun: the way up with nothing stored (no box), and with a run of two pieces
#       stored (the box: Yes, No, Cancel); the sheet above after the user's NEXT click; the
#       block's file; the sentence
#   L*  a line begun, the same way
#   E*  Ctrl-e (the key) as the menu's `xschem go_back`
#   S*  the Shift-u road: after the way up nothing is in hand, so Shift-u on the sheet above
#       only makes its step again
#   P*  a device selected before the wire was begun rides along
#   H*  a rectangle, a polygon, an arc begun: given up the same way, with its word
#   B*  a wire begun with a move also under way: both go before the box, one sentence
#   K*  what is as before: a Cancel at the box leaves the wire in hand and says nothing; a
#       script's way up (`xschem go_back 2`); a wire command that only waits for its first
#       click
#   G*  the session log (with --logdir): the way up's own line and no line of a wire; the
#       session's lines given again end on its level, bench and file
#   J*  the join with issue 2097: a line begun at the way up of a tab that only carried the
#       bench: both sentences, `u` afterwards, the tab's lines given again
#       (J1 to J4); a Cancel at the way up's box with a wire begun, then `u`: two comments
#       in the session log and no live line (J5, J6)
#       `u` on the bench after a way up that gave something up, against the same way up
#       with nothing in hand (J7)
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R11-E-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name wire_or_line_begun_given_up_at_way_up_2114
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]
source [file join [file dirname [info script]] door_in_hand_lib_2113.tcl]

set SENT(wire) {Wire given up, as Escape does: it was begun on the sheet below}
set SENT(line) {Line given up, as Escape does: it was begun on the sheet below}
set BIT(wire) 1 ; set BIT(line) 4
set BLK [file join $::scratch blk.sch]
set BLK0 [rbin $BLK]
set LAY [xschem get rectcolor]

proc wkey {} { key 119 }
proc Lkey {} { key 76 1 }
proc point {x y} { hover $x $y ; clickat $x $y }
# the command's key, one click: the wire or the line hangs on the pointer, nothing is stored
proc begun {what} { if {$what eq {wire}} { wkey } else { Lkey } ; hover 300 300 ; clickat 300 300 ; hover 400 300 }
# a run of two pieces stored, the third still in hand
proc run2 {what} { if {$what eq {wire}} { wkey } else { Lkey } ; hover 300 300 ; clickat 300 300 ; point 400 300 ; point 400 400 ; hover 400 450 }
# what the sheet holds of drawn things: wires and lines
proc drawn {} { list [xschem get wires] [xschem get lines $::LAY] }
proc infile_l {f} { regexp -all -line {^L } [rbin $f] }
proc into_block {} { down x1 ; xschem zoom_full ; update idletasks }
proc d_up {} { xschem go_back }
proc d_ctrle {} { key 101 4 }

foreach what {wire line} {
    set T [string toupper [string index $what 0]]
    set b $BIT($what)
    group $T {
        # nothing stored: no box
        begin_case
        set tb0 [drawn]
        into_block
        begun $what
        set was [list [bit $b] [xschem get modified]]
        d_up
        check "$T-1 in the block, a $what begun (nothing stored), the way up: no box; up on the bench, and the $what is no longer in hand" \
            [list $was $::ASKED [at] [bit $b] [xschem get last_command]] {{1 0} 0 {0 tb.sch} 0 0}
        check "$T-2 the status line says it, the Command window was told once" [list [line] [told]] [list $::SENT($what) 1]
        point 500 300 ; hover 600 300
        check "$T-3 the user's next click on the bench: nothing is stored from the point of the sheet below, nothing hangs on the pointer" \
            [list [drawn] [bit $b] [xschem get modified]] [list $tb0 0 0]
        xschem unselect_all

        # a run of two pieces stored, the third in hand: the box
        foreach ans {yes no} {
            begin_case
            set tb0 [drawn]
            into_block
            set d0 [drawn]
            run2 $what
            set was [list [bit $b] [xschem get modified] [expr {[drawn] ne $d0}]]
            set ::ANSWER $ans ; set ::CIW {}
            d_up
            check "$T-$ans-1 a run of two pieces of $what stored, the third in hand, the way up, [string totitle $ans]: one box; up on the bench, nothing in hand" \
                [list $was $::ASKED [at] [bit $b] [xschem get last_command]] {{1 1 1} 1 {0 tb.sch} 0 0}
            if {$ans eq {yes}} {
                check "$T-$ans-2 the block's file holds the two pieces and nothing of the third" \
                    [list [infile_n $::BLK] [infile_l $::BLK]] [expr {$what eq {wire} ? {4 0} : {2 2}}]
            } else {
                check "$T-$ans-2 the block's file is as it was saved" [expr {[rbin $::BLK] eq $::BLK0}] 1
            }
            check "$T-$ans-3 the status line says it, the Command window was told once" [list [line] [told]] [list $::SENT($what) 1]
            point 500 300 ; hover 600 300
            check "$T-$ans-4 the user's next click on the bench: nothing is stored, nothing hangs on the pointer" \
                [list [drawn] [bit $b] [xschem get modified]] [list $tb0 0 0]
            xschem unselect_all
            put_back $::BLK $::BLK0
        }
    }
}

group E {
    begin_case
    set tb0 [drawn]
    into_block
    begun wire
    d_ctrle
    check "E1 the key Ctrl-e with a wire begun: up on the bench, the wire given up, the sentence, once" \
        [list [at] [bit 1] [line] [told]] [list {0 tb.sch} 0 $::SENT(wire) 1]
    point 500 300 ; hover 600 300
    check "E2 the next click stores nothing" [list [drawn] [bit 1]] [list $tb0 0]
    xschem unselect_all
}

group S {
    # the Shift-u road: a step to make again on the bench, a look into the block with a line
    # begun there, the way up, Shift-u
    begin_case
    xschem unselect_all ; xschem select instance [idx V1] ; xschem delete ; xschem unselect_all
    ukey
    set had [has V1]
    into_block
    begun line
    d_up
    Ukey
    check "S1 a Delete taken back on the bench, a line begun in the block, the way up, Shift-u: the Delete is made again and no line is in hand" \
        [list $had [at] [has V1] [bit 4]] {1 {0 tb.sch} 0 0}
    xschem unselect_all ; xschem set_modify 0
}

group P {
    begin_case
    into_block
    xschem select instance [idx R1]
    set sel0 [selnames]
    run2 wire
    set sel1 [selnames]
    set ::ANSWER yes
    d_up
    check "P1 R1 selected before a wire run in the block, the way up, Yes: the block's file holds R1 in its place, its two wires and the two pieces; the wire is given up, its command is off, and the sentence is said once" \
        [list $sel0 [at] [infile_r1 $::BLK] [infile_n $::BLK] [bit 1] [xschem get last_command] [line] [told]] [list R1 {0 tb.sch} {100 0} 4 0 0 $::SENT(wire) 1]
    point 500 300 ; hover 600 300
    check "P2 the next click on the bench stores nothing and begins nothing" [list [xschem get wires] [bit 1]] {3 0}
    xschem unselect_all
    put_back $::BLK $::BLK0
}

group K {
    foreach what {wire line} {
        set b $BIT($what)
        begin_case
        into_block
        set d0 [drawn]
        run2 $what
        set d1 [drawn]
        set ::ANSWER {} ; set ::CIW {}
        d_up
        check "K-$what-cancel (as before) the box answered Cancel: still in the block, the $what still in hand, the pieces as they were, nothing said" \
            [list $::ASKED [at] [bit $b] [expr {[drawn] eq $d1}] [told]] {1 {1 blk.sch} 1 1 0}
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
    begin_case
    into_block
    begun wire
    set ::CIW {}
    xschem go_back 2
    check "K-script (as before) a script's way up (`xschem go_back 2`) with a wire begun: the wire stays in hand, nothing said" \
        [list [at] [bit 1] [told]] {{0 tb.sch} 1 0}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
    begin_case
    into_block
    wkey
    set was [bit 65536]
    set ::CIW {}
    d_up
    check "K-waiting (as before) the wire command only waiting for its first click, the way up: it still waits, nothing said" \
        [list $was [at] [bit 65536] [told]] {1 {0 tb.sch} 1 0}
    esc ; esc
    xschem unselect_all
}

# A RECTANGLE, A POLYGON, AN ARC BEGUN: given up by the way up as the wire is, with its word
proc nshapes {} { list [xschem get rects $::LAY] [xschem get polygons $::LAY] [xschem get arcs $::LAY] }
group H {
    foreach {k keys b word} {rectangle {key 114} 2 Rectangle polygon {key 80 1} 2048 Polygon arc {key 67 1} 4096 Arc} {
        begin_case
        set tb0 [list [drawn] [nshapes]]
        into_block
        eval $keys ; hover 300 300 ; clickat 300 300 ; hover 400 400
        if {$k ne {rectangle}} { clickat 400 400 ; hover 450 350 }
        set was [bit $b]
        set ::ANSWER no ; set ::CIW {}
        d_up
        check "H-$k-1 a $k begun in the block, the way up: up on the bench, it is no longer in hand, no command waits" \
            [list $was [at] [bit $b] [bit 65536]] {1 {0 tb.sch} 0 0}
        check "H-$k-2 the status line says it, the Command window was told once" \
            [list [line] [told]] [list "$word given up[expr {$k eq {polygon} ? {} : {, as Escape does}}]: it was begun on the sheet below" 1]
        point 500 300 ; hover 600 300
        check "H-$k-3 the user's next click on the bench: nothing is stored, nothing hangs on the pointer" \
            [list [list [drawn] [nshapes]] [bit $b] [xschem get modified]] [list $tb0 0 0]
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
    # a Cancel at the box leaves the shape in hand (the block is edited first)
    begin_case
    into_block
    xschem wire 2000 2000 2100 2000
    key 114 ; hover 300 300 ; clickat 300 300 ; hover 400 400
    set ::ANSWER {} ; set ::CIW {}
    d_up
    check "H-cancel (as before) an edit, a rectangle begun, the way up, Cancel: still in the block, the rectangle still in hand, nothing said" \
        [list $::ASKED [at] [bit 2] [told]] {1 {1 blk.sch} 1 0}
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

# A WIRE BEGUN WITH A MOVE ALSO UNDER WAY: both go before the box, as with Escape, the wire
# command goes off, and one sentence names both
group B {
    foreach ans {{} no} {
        begin_case
        set tb0 [drawn]
        into_block
        xschem wire 2000 2000 2100 2000
        set d0 [drawn] ; set r0 [at_of R1]
        # issue 2259: `w` with a move under way gives the move up and `m` with a wire begun
        # gives the wire up, so no key makes this state; a script does: the wire is begun
        # first and the move is begun by `xschem move_objects start` (proc `move_by_script`)
        clickat 100 0
        wkey ; hover 300 300 ; clickat 300 300 ; hover 400 300
        move_by_script ; hover 420 310 ; hover 440 330
        set was [list [bit 32] [bit 1]]
        set ::ANSWER $ans ; set ::CIW {}
        d_up
        set a [expr {$ans eq {} ? {Cancel} : {No}}]
        check "B-$a-1 in the block an edit, R1 clicked, `w` and a click, then the move begun by a script (a move and a wire under way), the way up, $a: one box; neither is in hand, the wire command is off, R1 is where it was" \
            [list $was $::ASKED [bit 32] [bit 1] [xschem get last_command] [expr {$ans eq {} ? [list [at] [at_of R1] [expr {[drawn] eq $d0}]] : [list [at] [expr {[drawn] eq $tb0}]]}]] \
            [list {1 1} 1 0 0 0 [expr {$ans eq {} ? [list {1 blk.sch} $r0 1] : [list {0 tb.sch} 1]}]]
        check "B-$a-2 one sentence names both, once" [list [line] [told]] [list {Move and wire given up, as Escape does} 1]
        point 500 300 ; hover 600 300
        check "B-$a-3 the user's next click: nothing is stored, nothing hangs on the pointer" \
            [list [expr {[drawn] eq [expr {$ans eq {} ? $d0 : $tb0}]}] [bit 1] [bit 32]] {1 0 0}
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
    }
}

group G {
    if {[logfile] eq {}} {
        puts "skip: G rows, the lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        begin_case
        into_block
        begun wire
        set n0 [logsize]
        d_up
        set lines [loggained $n0]
        check "G1 the way up with a wire begun: the session log gains the way up's own line, once, and no line of a wire" \
            [list [llength [lsearch -all -exact $lines {xschem go_back}]] [llength [lsearch -all -glob $lines {xschem wire*}]]] {1 0}
        xschem unselect_all
        # the log given again ends where the session ended: a run of two pieces stored, the
        # third in hand, the way up, Yes; then the session's lines on the bench as saved
        begin_case
        set n0 [logsize]
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem zoom_full ; update idletasks
        run2 wire
        set ::ANSWER yes
        d_up
        point 500 300 ; hover 600 300
        set sess [list [at] [drawn] [bit 1] [infile_n $::BLK]]
        set lines [loggained $n0]
        put_back $::BLK $::BLK0
        begin_case
        set ::ANSWER yes
        foreach l $lines { if {[string match {xschem *} $l] && ![string match {xschem exit*} $l]} { catch {uplevel #0 $l} } }
        set rep [list [at] [drawn] [bit 1] [infile_n $::BLK]]
        check "G2 in the block two pieces of wire and a third in hand, the way up, Yes, a click on the bench: up, nothing in hand, the two pieces in the block's file; the log's lines given again end on the same level, bench and file (the lines: $lines)" \
            [list [lindex $sess 0] [lindex $sess 2] [lindex $sess 3] [expr {$rep eq $sess}]] {{0 tb.sch} 0 4 1}
        xschem unselect_all
        put_back $::BLK $::BLK0
        xschem set_modify 0
    }
}

# THE JOIN OF THE ELEVENTH ROUND (J_HAND; go_back(), src/actions.c): this issue's give-up at
# the way up of A TAB THAT ONLY CARRIED THE BENCH (issue 2097: another tab saved the bench,
# this tab's way down wrote nothing, and its way up shows the bench as saved and says so,
# way_up_carried_say()). Both sentences are said at that one way up: issue 2097's first (the
# Command window has it whole), then this issue's, which is the one that stands in the status
# line (a held line replaces a held line). The keys and the mouse go to the tab's own window.
set SAVED {Going up: 'tb.sch' is shown as it is saved: this tab only carried the unsaved sheet it showed before, made no edit of its own to it, and kept none of it once the autosave file of that sheet was gone (a save of the cell in another tab or window removes it).}
proc j_cur {} { xschem get current_win_path }
proc j_click {x y} {
    set w [j_cur] ; lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback $w 6 $sx $sy 0 0 0 0
    xschem callback $w 4 $sx $sy 0 1 0 0 ; xschem callback $w 5 $sx $sy 0 1 0 256 ; update idletasks
}
proc j_hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback [j_cur] 6 $sx $sy 0 0 0 0 }
proc j_key {k {st 0}} { lassign $::LAST mx my ; xschem callback [j_cur] 2 $mx $my $k 0 0 $st ; update idletasks }
proc j_one_tab {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw} ; update
}
group J {
    if {!$GUI} {
        puts "skip: J1 J2 J3 J4 the door that opens a block in a new tab needs a window: the rows run with a display"
    } else {
        set tabs0 $::tabbed_interface
        set ::tabbed_interface 1
        setup_tabbed_interface ; update
        j_one_tab
        begin_case
        # the first tab: RD deleted, not saved. A door opens the block in a new tab, and that tab
        # goes up: it shows the bench as the first tab has it, marked, and only carries it
        xschem unselect_all ; xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
        xschem select instance [idx x1]
        open_sub_schematic ; update
        set w1 [j_cur]
        xschem go_back 0 ; update
        set carry [list [expr {$w1 ne {.drw}}] [at] [has RD] [xschem get modified]]
        # the first tab saves the bench (its autosave file goes); the block's tab goes down again
        xschem new_schematic switch .drw ; update
        set saved [xschem save] ; update
        xschem new_schematic switch $w1 ; update
        set n0 [logsize]
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem zoom_full ; update idletasks
        set below [list [at] [file exists $::TBB]]
        # a line is begun in the block (Shift-L and a click), then the way up
        j_hover 300 300 ; j_key 76 1 ; j_click 300 300 ; j_hover 400 300
        set was [bit 4]
        set ::CIW {} ; set ::ASKED 0
        xschem statusmsg {idle}
        d_up ; update
        set tb1 [drawn]
        check "J1 a tab that only carried the bench (the other tab saved it; this tab's way down wrote no autosave file), a LINE BEGUN in the block, the way up: no box; up on the bench AS SAVED (RD gone, no mark); the line is no longer in hand and the line command is off; BOTH sentences are in the Command window, each once, and the one of the line stands in the status line ({a second tab, the bench, RD, the mark} when it carried; the save; {below, an autosave file}; a line was begun; boxes; where; RD; the mark; a line in hand; the command; issue 2097's sentence; this issue's; the status line)" \
            [list $carry $saved $below $was $::ASKED [at] [has RD] [xschem get modified] [bit 4] [xschem get last_command] \
                  [llength [lsearch -all -exact $::CIW $SAVED]] [llength [lsearch -all -exact $::CIW $::SENT(line)]] [line]] \
            [list {1 {0 tb.sch} 0 1} 1 {{1 blk.sch} 0} 1 0 {0 tb.sch} 0 0 0 0 1 1 $::SENT(line)]
        j_key 117
        set sess [list [at] [sheet] [xschem get modified] [bit 4]]
        check "J2 then `u`: nothing is in hand to give up and this tab made no edit: the bench stays as it is shown, no mark" \
            [list [expr {[drawn] eq $tb1}] [has RD] [xschem get modified] [bit 4]] {1 0 0 0}
        set lines [expr {[logfile] eq {} ? {} : [loggained $n0]}]
        j_click 500 300 ; j_click 600 300 ; j_hover 620 320
        check "J3 the user's next two clicks on the bench: nothing is stored from the point of the sheet below, nothing hangs on the pointer" \
            [list [expr {[drawn] eq $tb1}] [bit 4] [xschem get modified]] {1 0 0}
        xschem unselect_all ; xschem set_modify 0
        j_one_tab
        if {[logfile] eq {}} {
            puts "skip: J4 the session's lines given again -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
        } else {
            # the lines the block's tab wrote from its way down on, given again in one tab on
            # the bench as the first tab saved it
            begin_case
            foreach l $lines { if {[string match {xschem *} $l] && ![string match {xschem exit*} $l]} { catch {uplevel #0 $l} } }
            set rep [list [at] [sheet] [xschem get modified] [bit 4]]
            check "J4 the lines that tab wrote (the way down, no line of a line begun, the way up's own line, and `u`'s as a LIVE `xschem undo`: the way up had given the line up, so that press was an undo and not issue 2045's give-up, whose line is a comment), given again on the bench as saved, end on the session's level and sheet with nothing in hand (one `xschem go_back`; no `xschem line`; one `xschem undo`; the replay is the session; the lines: $lines)" \
                [list [llength [lsearch -all -exact $lines {xschem go_back}]] [llength [lsearch -all -glob $lines {xschem line*}]] \
                      [llength [lsearch -all -exact $lines {xschem undo}]] [expr {$rep eq $sess}]] {1 0 1 1}
            xschem unselect_all ; xschem set_modify 0
        }
        put_back $::TB $::TB0
        xschem set_modify 0
        set ::tabbed_interface $tabs0
        setup_tabbed_interface ; update
    }
}

# THE JOIN, WHERE THE DOOR DOES NOT GIVE THE WIRE UP: a Cancel at the way up's box leaves the
# wire in hand (rows K) and writes issue 2098's comment in place of the way up's line; `u`
# then gives the wire up and takes nothing back, and its line in the session log is issue
# 2045's comment, not a live `xschem undo`. Two comments, no live line: the session's lines
# given again stay in the block with the edit made before
proc j_logall {n0} {
    set f [logfile] ; if {$f eq {} || ![file exists $f]} { return {} }
    set fd [open $f r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split [string trimright $t \n] \n] { if {$l ne {} && ![string match {#=*} $l]} { lappend o $l } }
    return $o
}
group JK {
    begin_case
    set n0 [logsize]
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
    xschem zoom_full ; update idletasks
    # an edit that is in the log (a wire by its key and two clicks), then a wire begun
    wkey ; point 300 500 ; point 400 500 ; esc ; esc
    set s1 [sheet]
    begun wire
    set was [list [bit 1] [xschem get modified]]
    set ::ANSWER {} ; set ::CIW {}
    d_up
    set kept [list $::ASKED [at] [bit 1] [told] [expr {[sheet] eq $s1}]]
    ukey
    check "J5 in the block a wire drawn, then a wire begun, the way up, Cancel: one box; the level stays, the wire begun is STILL in hand and nothing is said of a give-up; then `u`: the wire begun is given up and nothing is taken back: the wire drawn before stays (a wire was begun, the mark; {boxes, where, in hand, told, the sheet}; after `u`: in hand, the sheet)" \
        [list $was $kept [bit 1] [expr {[sheet] eq $s1}]] {{1 1} {1 {1 blk.sch} 1 0 1} 0 1}
    if {[logfile] eq {}} {
        puts "skip: J6 the two comments of the session log and the lines given again -- the log is off here (--nolog); the row runs with --logdir and on the display lane of the full regression"
    } else {
        set all [j_logall $n0]
        set sess [list [at] [sheet]]
        esc ; esc
        xschem unselect_all ; xschem set_modify 0
        begin_case
        foreach l $all { if {[string match {xschem *} $l] && ![string match {xschem exit*} $l]} { catch {uplevel #0 $l} } }
        set rep [list [at] [sheet]]
        check "J6 the session log of that: the comment of the way up that was not made, the comment of the `u` that only gave the wire up, and NO live line of either; the lines given again on the bench as saved end in the block with the wire drawn before (the way up's comment; `u`'s comment; live `xschem go_back`; live `xschem undo`; the replay is the session; the lines: $all)" \
            [list [llength [lsearch -all -exact $all {# declined: xschem go_back}]] \
                  [llength [lsearch -all -exact $all {# undo: what was begun is given up, no edit is taken back}]] \
                  [llength [lsearch -all -regexp $all {^xschem go_back}]] [llength [lsearch -all -regexp $all {^xschem undo}]] \
                  [expr {$rep eq $sess}]] {1 1 0 0 1}
    }
    esc ; esc
    xschem unselect_all ; xschem set_modify 0
}

# THE JOIN WITH THE UNDO LIST ACROSS A WAY DOWN AND UP (issues 2008, 2047, 2048): `u` on the
# bench right after a way up that gave a move or a line up does what it does after the same
# way up with nothing in hand. The bench has an edit of its own (one step), the block is
# edited and left by No (its edit dropped: the bench's step is still there to take back) or
# by Yes (its file changed: nothing is taken back, and issue 2048's sentence says why).
group JU {
    set why {Undo: nothing to take back on tb.sch after going down and up: a sheet below, or its file, was changed. Edits made from now on can be undone.}
    set got {} ; set same {}
    foreach undo {disk memory} {
        foreach ans {no yes} {
            set per {}
            foreach hand {none move line} {
                begin_case
                catch {xschem undo_type $undo}
                edit
                set w1 [xschem get wires]
                into_block
                edit
                if {$hand eq {move}} { clickat 100 0 ; key 109 ; hover 120 10 ; hover 140 30 } elseif {$hand eq {line}} { begun line }
                set inhand [expr {$hand eq {move} ? [under_way] : $hand eq {line} ? [bit 4] : 1}]
                set ::ANSWER $ans ; set ::CIW {}
                d_up
                set r [list $inhand [at] [expr {[xschem get wires] - $w1}]]
                ukey ; lappend r [expr {[xschem get wires] - $w1}] [under_way] [bit 4]
                ukey ; lappend r [expr {[xschem get wires] - $w1}]
                Ukey ; lappend r [expr {[xschem get wires] - $w1}] [expr {[lsearch -exact $::CIW $why] >= 0}]
                lappend per $r
                xschem unselect_all ; put_back $::BLK $::BLK0 ; xschem set_modify 0
            }
            lappend same [expr {[lindex $per 0] eq [lindex $per 1] && [lindex $per 0] eq [lindex $per 2]}]
            lappend got [lindex $per 1]
        }
    }
    catch {xschem undo_type disk}
    # the Command window is told only with a display
    set said [expr {$GUI ? 1 : 0}]
    check "J7 a wire on the bench, the block edited, then nothing, a move or a line in hand, the way up; `u`, `u`, `U` on the bench: with a move or a line given up by the way up they do what they do with nothing in hand. No: the bench's own wire goes, nothing more, it comes again; Yes (the block saved): nothing is taken back and issue 2048's sentence says why. Disk undo and memory undo, No and Yes (the three the same; with a move: {it was in hand, where, wires against the bench's after the way up, after `u`, in hand, a line in hand, after `u`, after `U`, the sentence in the Command window, which is told with a display})" \
        [list $same $got] \
        [list {1 1 1 1} [list {1 {0 tb.sch} 0 -1 0 0 -1 0 0} [list 1 {0 tb.sch} 0 0 0 0 0 0 $said] {1 {0 tb.sch} 0 -1 0 0 -1 0 0} [list 1 {0 tb.sch} 0 0 0 0 0 0 $said]]]
}

door_lib_end
finish
