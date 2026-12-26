# test_log_ends_as_session_2241.tcl -- issues 2241 to 2246: the session log, given again, ends
# where the session ended (doc/claude/issues/2241-*.md .. 2246-*.md; the second reading of item
# RB measured each of these as an older fault: the log given again ended with another selection,
# one thing too many, or a move still waiting for its click, with no word).
#
#   O*  every arm: `xschem move_objects dx dy` and `xschem copy_objects dx dy` end a move or a
#       copy that waits for its click (issue 2245); a log written before it replays unarmed
#   R*  issue 2241: Ctrl + right button and Shift + right button write the line of what they did
#   D*  issue 2243: a drag of an object that was not selected ends with the session's selection:
#       the move's own line carries the word `deselect` (no `xschem unselect_all`), then one
#       `xschem select` line for each object the drag gave back; rows O5 to O8 (every arm)
#       are the word in the one-shot commands
#   S*  issue 2242: a press on a pin writes the line that lets the selection go, at each of
#       the four presses (pin selection on; off; Ctrl held; a read-only sheet); S11, S12: the
#       press on the END of a wire that begins a wire there
#   C*  issue 2242, the user's ruling of 12 December 2026: a plain press on the EMPTY sheet
#       that lets a selection go writes `xschem unselect_all`, once, and only then
#   T*  issue 2244: a text, a symbol or a pin asked in the Command window and put down is in
#       the log once
#   M*  issue 2245: a move from the menu or typed leaves the replay unarmed; the stretch keys
#       and the menu's stretch entry, which wait for their click, write the word `stretch`
#   X*  the user's form (the crosshair stands for the pointer): the lines of gestures that
#       were right are what they were, byte for byte
#   E*  issue 2246: the last click of a session is in the log, once, at each way out (a child)
#
# Rows R to E read the session log: they run with --logdir (run_suites.sh --logdir, and the
# display lane of the full regression). Every such row is read at the END of the log's lines
# given again on the bench as saved: sheet, selection, what is in hand, what waits for a click.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-RD-fix.md.

# ── the child of group E: one click on a device of the bench, then the way out ──────
if {[info exists ::env(T2246_CHILD)]} {
    set ::autosave_backup 0
    xschem load $::env(T2246_BENCH)
    xschem zoom_full
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    set sx [expr {int(round((200 + $xo) / $zm))}] ; set sy [expr {int(round((0 + $yo) / $zm))}]
    xschem callback .drw 6 $sx $sy 0 0 0 0
    xschem callback .drw 4 $sx $sy 0 1 0 0
    xschem callback .drw 5 $sx $sy 0 1 0 256
    puts "CHILD selected [llength [xschem selection]]"
    flush stdout
    if {$::env(T2246_CHILD) eq {quit}} { xschem exit closewindow force }
    exit 0
}

source [file join [file dirname [info script]] scratch.tcl]
set suite_name log_ends_as_session_2241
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
# the WHOLE selection, by what a designer sees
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
# a paste, a text, a symbol or a pin on the pointer (256 1024 8192 16384), a move or a copy
# under way (32 64), a move or a copy that waits for its click (65536)
proc inhand {} { expr {[xschem get ui_state] & (256 | 1024 | 8192 | 16384 | 32 | 64)} }
proc armed {} { expr {([xschem get ui_state] & 65536) != 0} }
proc state {} { list devs [devs] wires [wires] texts [xschem get texts] sel [selstate] inhand [inhand] armed [armed] }
proc clickst {x y st} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 $st ; xschem callback .drw 4 $sx $sy 0 1 0 $st
    xschem callback .drw 5 $sx $sy 0 1 0 [expr {$st | 256}] ; update idletasks
}
proc shiftclick {x y} { clickst $x $y 1 }
# the right button with Shift (1) or Ctrl (4)
proc b3 {x y st} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 3 0 $st
    xschem callback .drw 5 $sx $sy 0 3 0 [expr {$st | 1024}] ; update idletasks
}
proc dragto {x y x2 y2} {
    hover $x $y ; lassign [scr $x $y] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    for {set i 1} {$i <= 6} {incr i} {
        lassign [scr [expr {$x + ($x2 - $x) * $i / 6.0}] [expr {$y + ($y2 - $y) * $i / 6.0}]] px py
        set ::LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
    }
    xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
}
# the pointer on (x,y), a click there, the pointer taken to (x2,y2), a click
proc twoclicks {x y x2 y2} {
    clickat $x $y ; hover [expr {($x + $x2) / 2}] [expr {($y + $y2) / 2}] ; hover $x2 $y2 ; clickat $x2 $y2
}
# a line typed in the Command window: through its own entry and ciw_exec on a display, by
# ciw_exec's own sequence without one (the entry is a widget)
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
# the forms that a text and a symbol ask, answered at once
rename enter_text enter_text_2241
proc enter_text {args} { set ::tctx::retval hello ; set ::props {} ; return }
set nfb_was [expr {[info exists ::new_file_browser] ? $::new_file_browser : 0}]
set ::new_file_browser 0

proc replay_of {lines} {
    set lf [file join $::scratch replay_2241.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    start
    set rc [catch {replay_action_log $lf} err]
    update idletasks
    set rep [state]
    catch {xschem abort_operation} ; esc ; esc
    file delete $lf
    list $rep $rc
}
# The session (the steps, in the user's form), then the lines the log gained given again to the
# bench as saved (replay_action_log, the door of Tools > `Replay action log...`).
# Returns {the lines} {the session's end} {the replay's end} {the replay raised}.
proc session_replay {steps} {
    start
    set n0 [logsize]
    uplevel #0 $steps
    update idletasks
    set sess [state]
    xschem log_action {# end of the steps}   ;# the last click's line waits for the next line
    set lines [loggained $n0]
    catch {xschem abort_operation} ; esc ; esc
    set rep [replay_of $lines]
    list $lines $sess [lindex $rep 0] [lindex $rep 1]
}
proc same {r} { lassign $r lines sess rep rc ; expr {!$rc && $sess eq $rep} }
proc why {r} {
    lassign $r lines sess rep rc
    set o "lines {$lines}"
    foreach {k v} $sess {k2 v2} $rep { if {$v ne $v2} { append o " ; $k: session {$v} replay {$v2}" } }
    if {$rc} { append o " ; the replay raised" }
    return $o
}
proc nlines {lines pat} { llength [lsearch -all -glob $lines $pat] }
# issue 2250: every click's line ends with the pick distance of
# its view, the crosshair's too. A row that reads the rest of the lines takes the word off, and
# says that every click's line had it.
# 1 when a line ends with `-pick <d>`, <d> a number above 0 (a token that is no number is no distance).
# Where a crosshair stood for the pointer and a wire answered from its own distance, that word
# follows it (issue 2385): `-pick <d> -wire <d>`, read and taken off with it.
proc pickword {l} {
    expr {[regexp { -pick (\S+)( -wire (\S+))?$} $l -> d w wd] && [string is double -strict $d] && $d > 0
          && ($w eq {} || ([string is double -strict $wd] && $wd > 0))}
}
proc nopick {lines} { set o {} ; foreach l $lines { if {[pickword $l]} { regsub { -pick \S+( -wire \S+)?$} $l {} l } ; lappend o $l } ; return $o }
proc allpick {lines} { foreach l $lines { if {[string match {xschem select_at *} $l] && ![pickword $l]} { return 0 } } ; return 1 }
proc place {st nm} { lindex [lsearch -inline -index 0 [dict get $st devs] $nm] 1 }
# The wires on V1 went with it 100 to the left: the feed above V1 ends on V1's pin where V1 stands now. Until
# issue 2394 the rows M read that from the label on the feed's far end, which the END carried along; a label on
# a wire that a move only stretches stays now, so its place tells nothing about the wires.
proc took {st} { expr {[lsearch -exact [dict get $st wires] {-100 -100 -100 -30}] >= 0} }
proc at {nm} { lrange [xschem instance_coord [idx $nm]] 2 5 }

# ── the commands (every arm) ─────────────────────────────────────────────────────────
group O {
    start
    xschem select instance [idx V1]
    xschem move_objects ; set a1 [armed]
    xschem move_objects -100 0
    check "RD2245-O1 V1 selected, `xschem move_objects` (the command of Edit > `Move objects`: the move waits for its click), then `xschem move_objects -100 0`: the move was waiting, V1 is 100 to the left, and no move waits any more" \
        [list $a1 [where V1] [armed]] {1 {-100 0} 0}
    start
    xschem select instance [idx V1]
    xschem move_objects ; set a1 [armed] ; xschem abort_operation ; set a2 [armed]
    xschem move_objects ; xschem select instance [idx R1] clear ; set a3 [armed]
    check "RD2245-O2 a control: `xschem move_objects` alone goes on waiting (through another command too) until it is given up" \
        [list $a1 $a2 $a3] {1 0 1}
    xschem abort_operation
    start
    set n [xschem get instances]
    xschem select instance [idx RD]
    xschem copy_objects ; set a1 [armed]
    xschem copy_objects 0 300
    check "RD2245-O3 RD selected, `xschem copy_objects` (Edit > `Duplicate objects`: the copy waits), then `xschem copy_objects 0 300`: one device more, and no copy waits any more" \
        [list $a1 [expr {[xschem get instances] - $n}] [armed]] {1 1 0}
    # issue 2243: the word `deselect` of the one-shot forms
    set got {} ; set want {}
    foreach tail {{} {kissing} {stretch} {kissing stretch} {1 0} {1 0 local} {1 0 -anchor 0 0} {1 0 -anchor 0 0 kissing stretch}} {
        start ; xschem select instance [idx V1]
        xschem move_objects 40 0 {*}$tail
        set plain [list [at V1] [llength [xschem selection]]]
        start ; xschem select instance [idx V1]
        set rc [catch {xschem move_objects 40 0 {*}$tail deselect} err]
        lappend got [list $tail $rc [expr {[at V1] ne {0 0 0 0}}] [expr {[at V1] eq [lindex $plain 0]}] \
                          [expr {[lindex $plain 1] > 0}] [llength [xschem selection]] [expr {[xschem get ui_state] & 8}]]
        lappend want [list $tail 0 1 1 1 0 0]
    }
    check "RD2243-O5 V1 selected, `xschem move_objects 40 0 ... deselect` with the word after the deltas alone, after `kissing`, after `stretch`, after both, after the rot/flip words, after `local`, after `-anchor <x> <y>` and after all of them: each moves (and turns) V1 exactly as the same line without the word, and leaves NOTHING selected where the line without it leaves the selection" \
        $got $want
    start ; xschem select instance [idx V1]
    set r1 [catch {xschem move_objects deselect} e1]
    set r2 [catch {xschem move_objects stretch deselect} e2]
    set n2 [llength [xschem selection]]
    set r3 [catch {xschem copy_objects deselect} e3]
    check "RD2243-O6 the word alone, or with a word that arms a move, is refused (`xschem move_objects deselect`, `xschem move_objects stretch deselect`, `xschem copy_objects deselect`): each raises, the second and third with the sentence `\"deselect\" must follow <dx> <dy>`; nothing is armed, V1 is not moved and stays the one object selected (no wire was taken)" \
        [list $r1 $r2 [string match {*"deselect" must follow <dx> <dy>*} $e2] $n2 $r3 [string match {*"deselect" must follow <dx> <dy>*} $e3] [armed] [at V1]] \
        {1 1 1 1 1 1 0 {0 0 0 0}}
    set got {} ; set want {}
    foreach tail {{1 0} {kissing} {stretch} {1 0 -anchor 0 0 kissing stretch}} {
        start ; xschem select instance [idx V1] ; set nw [xschem get wires]
        set rc [catch {xschem move_objects 40 0 deselect {*}$tail} err]
        lappend got [list $tail $rc [string match {*"deselect" must be the last word of the line*} $err] [at V1] \
                          [llength [xschem selection]] [expr {[xschem get wires] - $nw}] [armed]]
        lappend want [list $tail 1 1 {0 0 0 0} 1 0 0]
    }
    start ; set n [xschem get instances] ; xschem select instance [idx RD]
    set rc [catch {xschem copy_objects 0 300 deselect 1 0} err]
    lappend got [list copy $rc [string match {*"deselect" must be the last word of the line*} $err] [expr {[xschem get instances] - $n}] [llength [xschem selection]]]
    lappend want [list copy 1 1 0 1]
    check "RD2243-O8 the word is the LAST word of the line: `xschem move_objects 40 0 deselect <more words>` (the rot/flip words, `kissing`, `stretch`, all of them after it) is refused with the sentence `\"deselect\" must be the last word of the line`: V1 is not moved, stays the one object selected, no wire is added or taken, nothing is armed; the same for `xschem copy_objects 0 300 deselect 1 0` (no device more)" \
        $got $want
    start
    set n [xschem get instances]
    xschem select instance [idx RD]
    xschem copy_objects 0 300 deselect
    check "RD2243-O7 RD selected, `xschem copy_objects 0 300 deselect`: one device more, and nothing is selected (without the word the copy stays selected)" \
        [list [expr {[xschem get instances] - $n}] [llength [xschem selection]]] {1 0}
    lassign [replay_of {{xschem select_at 0 0} {xschem move_objects} {xschem move_objects -100 0}}] rep rc
    check "RD2245-O4 a log written before this issue (`xschem select_at 0 0`, `xschem move_objects`, `xschem move_objects -100 0`) given again: V1 is 100 to the left and no move waits (it stayed armed before)" \
        [list $rc [place $rep V1] [dict get $rep armed]] {0 {-100 0 0 0} 0}
}

if {[logfile] eq {}} {
    puts "skip: RD2241-R RD2243-D RD2242-S RD2242-C RD2244-T RD2245-M RD-X RD2246-E rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    # ── issue 2241: the right-button selects ─────────────────────────────────────────
    group R {
        set r [session_replay {clickat 0 0 ; b3 200 -60 1}]
        lassign $r lines sess
        check "RD2241-R1 V1 clicked, Shift + right button on the wire above R1: V1, that wire and the nets on them are selected (more than two objects); the lines are the click's with `add` and `xschem connected_nets`; the log's lines given again end with the session's selection" \
            [list [same $r] [expr {[llength [dict get $sess sel]] > 2}] [nlines $lines {xschem select_at * add -pick *}] [lindex $lines end]] \
            {1 1 1 {xschem connected_nets}}   ;# issue 2250: with no crosshair the line of a click goes on with the pick distance of the view, after `add`
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; b3 200 -60 1 ; key 65535}]
        check "RD2241-R2 the same, then the Delete key: the session deleted V1, the labels and the wires on it and the wire above R1; the log's lines given again delete the same" \
            [list [same $r] [place [lindex $r 1] V1] [llength [dict get [lindex $r 1] wires]]] {1 {} 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; b3 200 0 4}]
        lassign $r lines sess
        check "RD2241-R3 V1 clicked, Ctrl + right button on R1: both devices and their nets are selected; the last line is `xschem connected_nets 1`; the log's lines given again end with the session's selection" \
            [list [same $r] [expr {[llength [dict get $sess sel]] > 2}] [nlines $lines {xschem select_at * add -pick *}] [lindex $lines end]] \
            {1 1 1 {xschem connected_nets 1}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {b3 0 -60 1 ; key 65535}]
        check "RD2241-R4 nothing selected, Shift + right button on the wire above V1, the Delete key: the log's lines given again delete what the session deleted (the wire and the label on it)" \
            [list [same $r] [llength [dict get [lindex $r 1] wires]] [place [lindex $r 1] l1]] {1 2 {}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; b3 900 900 1}]
        lassign $r lines sess
        check "RD2241-R5 a control: the chord on the empty sheet takes nothing and writes no line; V1 stays selected" \
            [list [same $r] [dict get $sess sel] [nlines $lines {xschem connected_nets*}] [llength $lines]] {1 {{inst V1}} 0 1}
    }

    # ── issue 2243: a drag of an object that was not selected ────────────────────────
    group D {
        set r [session_replay {dragto 0 0 -100 0}]
        lassign $r lines sess
        check "RD2243-D1 nothing selected, V1 dragged 100 to the left: the session ends with nothing selected; the drag writes the click's line and the move's, which ends in the word `deselect`, and NO other line (no `xschem unselect_all`); the log's lines given again end with nothing selected" \
            [list [same $r] [dict get $sess sel] [place $sess V1] [llength $lines] [lindex $lines end] [nlines $lines {xschem unselect_all*}]] \
            {1 {} {-100 0 0 0} 2 {xschem move_objects -100 0 kissing stretch deselect} 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 200 0 ; dragto 0 0 -100 0 ; key 65535}]
        lassign $r lines sess rep
        check "RD2243-D2 R1 selected, V1 dragged 100 to the left, the Delete key: the session deletes R1 and keeps V1; the log's lines given again delete R1 and keep V1 (they deleted V1); no `xschem unselect_all` is written" \
            [list [same $r] [place $sess R1] [place $sess V1] [place $rep R1] [place $rep V1] [nlines $lines {xschem unselect_all*}]] \
            {1 {} {-100 0 0 0} {} {-100 0 0 0} 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 200 0 ; shiftclick 350 0 ; dragto 0 0 -100 0}]
        lassign $r lines sess
        check "RD2243-D3 R1 and RD selected, V1 dragged: the session ends with R1 and RD selected; the move's line ends in `deselect` and after it stands one `xschem select instance <n>` for each, with no `xschem unselect_all`; the log's lines given again end with the session's selection" \
            [list [same $r] [dict get $sess sel] [lrange $lines end-2 end-2] \
                  [lsort [lrange $lines end-1 end]] [nlines $lines {xschem unselect_all*}]] \
            [list 1 {{inst R1} {inst RD}} {{xschem move_objects -100 0 kissing stretch deselect}} \
                  [lsort [list "xschem select instance [idx R1]" "xschem select instance [idx RD]"]] 0]
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {typed {xschem rect 600 -300 700 -200} ; typed {xschem text 600 -400 0 0 HELLOHELLO {} 1 1}
                               clickat 600 -250 ; shiftclick 640 -385 ; shiftclick 200 -60 ; dragto 0 0 -100 0 ; key 65535}]
        lassign $r lines sess
        check "RD2243-D4 a rectangle, a text and the wire above R1 selected, V1 dragged, the Delete key: the session deletes those three and keeps V1; the log's lines given again do the same (a line each: `select rect`, `select text`, `select wire`)" \
            [list [same $r] [dict get $sess texts] [place $sess V1] [nlines $lines {xschem select rect *}] \
                  [nlines $lines {xschem select text *}] [nlines $lines {xschem select wire *}]] {1 0 {-100 0 0 0} 1 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; shiftclick 200 0 ; dragto 0 0 -100 0}]
        lassign $r lines sess
        check "RD2243-D5 a control: V1 and R1 selected, V1 dragged (a drag of a SELECTED object keeps the selection): no line is added after the move's, the move's line has no word `deselect`, and the replay ends as the session" \
            [list [same $r] [dict get $sess sel] [nlines $lines {xschem unselect_all*}] [nlines $lines {xschem select instance*}] \
                  [string match {xschem move_objects *} [lindex $lines end]] [nlines $lines {*deselect*}]] {1 {{inst R1} {inst V1}} 0 0 1 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 200 0 ; clickat 0 0}]
        lassign $r lines sess
        check "RD2243-D6 a control: R1 selected, then a plain click on V1 (no drag): two lines `xschem select_at`, nothing else; V1 alone is selected in the session and in the replay" \
            [list [same $r] [dict get $sess sel] [llength $lines] [nlines $lines {xschem select_at *}]] {1 {{inst V1}} 2 2}
        set r [session_replay {set ::cadence_compat 0 ; set ::intuitive_interface 1 ; clickat 200 0 ; dragto 0 0 -100 0 ; set ::cadence_compat 1}]
        lassign $r lines sess
        check "RD2243-D7 the other profile with the intuitive interface: R1 selected, V1 dragged: the move's line ends in `deselect`, then `xschem select instance <n of R1>`, and the log's lines given again end with R1 selected" \
            [list [same $r] [dict get $sess sel] [string match {xschem move_objects -100 0* deselect} [lindex $lines end-1]] \
                  [lindex $lines end] [nlines $lines {xschem unselect_all*}]] \
            [list 1 {{inst R1}} 1 "xschem select instance [idx R1]" 0]
        if {![same $r]} { puts "      [why $r]" }
        set ::cadence_compat 1
        set r [session_replay {clickat 0 0 ; typed {xschem move_objects 40 0 deselect} ; key 65535}]
        lassign $r lines sess rep
        check "RD2243-D8 the word typed: V1 clicked, `xschem move_objects 40 0 deselect` typed, the Delete key: V1 is 40 to the right, nothing is selected and nothing is deleted, in the session and in the replay; the typed line is the only line written for it (the command lets the selection go by itself and writes no `xschem unselect_all`)" \
            [list [same $r] [dict get $sess sel] [place $sess V1] [llength $lines] [nlines $lines {xschem move_objects 40 0 deselect}] [nlines $lines {xschem unselect_all*}]] \
            {1 {} {40 0 0 0} 2 1 0}
        if {![same $r]} { puts "      [why $r]" }
        # thirty objects of four kinds selected, one drag (the second reader's case d30)
        set mk {}
        for {set i 0} {$i < 12} {incr i} { append mk "typed {xschem rect [expr {-900 + 50 * $i}] 400 [expr {-870 + 50 * $i}] 430} ; " }
        for {set i 0} {$i < 6} {incr i}  { append mk "typed {xschem line [expr {-900 + 50 * $i}] 480 [expr {-870 + 50 * $i}] 500} ; " }
        for {set i 0} {$i < 6} {incr i}  { append mk "typed {xschem wire [expr {-900 + 50 * $i}] 540 [expr {-870 + 50 * $i}] 540} ; " }
        for {set i 0} {$i < 6} {incr i}  { append mk "typed {xschem text [expr {-900 + 80 * $i}] 580 0 0 T$i {} 0.3 1} ; " }
        set r [session_replay "$mk typed {xschem select_inside -950 350 -250 650} ; set ::n30 \[llength \[xschem selection\]\] ; dragto 0 0 -100 0 ; key 65535"]
        lassign $r lines sess rep
        set mv [lsearch -glob $lines {xschem move_objects -100 0*}]
        check "RD2243-D9 thirty objects of four kinds (rectangles, lines, wires, texts) selected, V1 dragged, the Delete key: the move's line ends in `deselect`, thirty `xschem select <kind> ...` lines follow it and NO `xschem unselect_all`; the session deletes the thirty and keeps V1, and the log's lines given again do the same" \
            [list [same $r] $::n30 [string match {* deselect} [lindex $lines $mv]] \
                  [llength [lsearch -all -glob [lrange $lines [expr {$mv + 1}] end] {xschem select *}]] \
                  [nlines $lines {xschem unselect_all*}] [dict get $sess texts] [place $sess V1] [place $rep V1]] \
            {1 30 1 30 0 0 {-100 0 0 0} {-100 0 0 0}}
        if {![same $r]} { puts "      [why $r]" }
    }

    # ── issue 2242: a press on a pin lets the selection go ───────────────────────────
    group S {
        set pre {set ::en_pin_select 1 ; xschem set en_pin_select 1 ;}
        set r [session_replay "$pre clickat 0 0 ; shiftclick 200 0 ; clickat 200 30 ; key 65535"]
        lassign $r lines sess rep
        check "RD2242-S1 pin selection on, V1 and R1 selected, a plain click on the lower pin of R1, the Delete key: the session deletes nothing (the pin alone is selected); the lines hold `xschem unselect_all` right before `xschem select pin`; the log's lines given again delete nothing (they deleted V1 and R1)" \
            [list [same $r] [dict get $sess sel] [place $rep V1] [place $rep R1] \
                  [lrange $lines [expr {[lsearch -glob $lines {xschem select pin *}] - 1}] [lsearch -glob $lines {xschem select pin *}]]] \
            [list 1 {{pin R1 1}} {0 0 0 0} {200 0 0 0} [list {xschem unselect_all} "xschem select pin [idx R1] 1"]]
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$pre clickat 200 30"]
        lassign $r lines sess
        check "RD2242-S2 a control: nothing selected, a click on the lower pin of R1: one line, the pin's, as before" \
            [list [same $r] $lines] [list 1 [list "xschem select pin [idx R1] 1"]]
        set r [session_replay "$pre clickat 200 30 ; clickat 0 30"]
        lassign $r lines sess
        check "RD2242-S3 the lower pin of R1 selected, a plain click on the lower pin of V1: the second pin alone is selected; the log's lines given again end with that pin alone" \
            [list [same $r] [dict get $sess sel] [nlines $lines {xschem unselect_all}]] {1 {{pin V1 1}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$pre clickat 0 0 ; dragto 200 30 200 130 ; esc ; esc ; key 65535"]
        lassign $r lines sess rep
        check "RD2242-S4 V1 selected, a wire dragged out of the lower pin of R1 and given up, the Delete key: the press let V1 go, the session deletes nothing; the log's lines given again delete nothing" \
            [list [same $r] [dict get $sess sel] [place $rep V1] [nlines $lines {xschem unselect_all}]] {1 {} {0 0 0 0} 1}
        if {![same $r]} { puts "      [why $r]" }
        set off {set ::en_pin_select 0 ; xschem set en_pin_select 0 ;}
        set r [session_replay "$off clickat 0 0 ; clickat 200 30 ; hover 300 30 ; clickat 300 30 ; esc ; esc ; key 65535"]
        lassign $r lines sess rep
        check "RD2242-S5 pin selection OFF (the product's default): V1 clicked, a press on the lower pin of R1 (a wire begins there), a click that ends the piece, Escape, the Delete key: the press let V1 go and the session deletes nothing; the press wrote `xschem unselect_all`, once; the log's lines given again delete nothing (they deleted V1)" \
            [list [same $r] [dict get $sess sel] [place $sess V1] [place $rep V1] [nlines $lines {xschem unselect_all}]] {1 {} {0 0 0 0} {0 0 0 0} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$off clickat 0 0 ; shiftclick 200 0 ; clickat 200 30 ; esc ; esc"]
        lassign $r lines sess rep
        check "RD2242-S6 pin selection off: V1 and R1 selected, a click on the pin, Escape: nothing is selected in the session and in the replay (V1 and R1 stayed selected there)" \
            [list [same $r] [dict get $sess sel] [dict get $rep sel] [nlines $lines {xschem unselect_all}]] {1 {} {} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$off clickat 200 30 ; hover 300 30 ; clickat 300 30 ; esc ; esc"]
        lassign $r lines sess rep
        check "RD2242-S7 a control: pin selection off and NOTHING selected, the same press and wire: no `xschem unselect_all` is written, and the replay ends as the session" \
            [list [same $r] [nlines $lines {xschem unselect_all*}]] {1 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$pre clickat 0 0 ; clickst 200 30 4 ; hover 300 30 ; clickat 300 30 ; esc ; esc ; key 65535"]
        lassign $r lines sess rep
        check "RD2242-S8 pin selection on, V1 clicked, Ctrl + press on the lower pin of R1 (a wire begins there), a click, Escape, the Delete key: the session deletes nothing; the log's lines given again delete nothing (they deleted V1)" \
            [list [same $r] [dict get $sess sel] [place $rep V1] [nlines $lines {xschem unselect_all}]] {1 {} {0 0 0 0} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$pre clickat 0 0 ; clickst 200 30 4 ; esc ; esc"]
        lassign $r lines sess rep
        check "RD2242-S9 the same press with no wire drawn (Ctrl + click on the pin, Escape): nothing is selected in the session and in the replay" \
            [list [same $r] [dict get $sess sel] [dict get $rep sel]] {1 {} {}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "$pre clickat 0 0 ; xschem set readonly 1 ; clickat 200 30 ; xschem set readonly 0"]
        lassign $r lines sess rep
        check "RD2242-S10 a read-only sheet, pin selection on: V1 selected, a click on the lower pin of R1: the pin alone is selected; the lines are the click's, `xschem unselect_all` and `xschem select pin`; the log's lines given again end with the pin alone (they ended with V1)" \
            [list [same $r] [dict get $sess sel] [dict get $rep sel] [lrange $lines end-1 end]] \
            [list 1 {{pin R1 1}} {{pin R1 1}} [list {xschem unselect_all} "xschem select pin [idx R1] 1"]]
        if {![same $r]} { puts "      [why $r]" }
        catch {xschem set readonly 0}
        set ::en_pin_select 0 ; xschem set en_pin_select 0
        # the fifth press of the family: the press on the END of a wire that begins a wire there
        # (add_wire_from_wire()); with `escape_deselects` 0 the Escape hides nothing
        # (two typed wires first make 200 100 an end where two wires meet and no pin is: a free
        # end is another road, the grab of issue 0017)
        set ed [expr {[info exists ::escape_deselects] ? $::escape_deselects : 0}]
        set two {typed {xschem wire 200 30 200 100} ; typed {xschem wire 0 100 200 100} ;}
        set r [session_replay "set ::escape_deselects 0 ; $off $two clickat 0 0 ; clickat 200 100 ; hover 300 100 ; clickat 300 100 ; esc ; esc ; key 65535"]
        lassign $r lines sess rep
        check "RD2242-S11 `escape_deselects` 0: V1 clicked, a press on the end of a wire at 200 100 (a wire begins there), a click at 300 100 that ends the piece, Escape, Escape, the Delete key: the press let V1 go, the session ends with nothing selected and V1 on the sheet; the press wrote `xschem unselect_all`, once, and the piece its line `xschem wire 200 100 300 100`; the log's lines given again end alike and V1 stands (they ended with V1 selected, where a Delete deletes it)" \
            [list [same $r] [dict get $sess sel] [place $sess V1] [place $rep V1] [nlines $lines {xschem unselect_all}] [nlines $lines {xschem wire 200 100 300 100}]] {1 {} {0 0 0 0} {0 0 0 0} 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay "set ::escape_deselects 0 ; $off $two set ::s12 \[llength \[xschem selection\]\] ; clickat 200 100 ; hover 300 100 ; clickat 300 100 ; esc ; esc ; key 65535"]
        lassign $r lines sess rep
        check "RD2242-S12 a control: NOTHING selected before the same press on the wire's end: no `xschem unselect_all` is written, the piece's line is, and the replay ends as the session" \
            [list [same $r] $::s12 [nlines $lines {xschem unselect_all*}] [nlines $lines {xschem wire 200 100 300 100}]] {1 0 0 1}
        if {![same $r]} { puts "      [why $r]" }
        set ::escape_deselects $ed
    }

    # ── issue 2242, the user's ruling: a press on the empty sheet that lets a selection go ──
    group C {
        set r [session_replay {clickat 0 0 ; clickat 900 900 ; key 65535}]
        lassign $r lines sess rep
        check "RD2242-C1 V1 clicked, a click on the empty sheet, the Delete key: the click let V1 go and the session deletes nothing; the click wrote `xschem unselect_all`, the second and last line; the log's lines given again delete nothing (they deleted V1)" \
            [list [same $r] [dict get $sess sel] [place $sess V1] [place $rep V1] [llength $lines] [lindex $lines end]] \
            {1 {} {0 0 0 0} {0 0 0 0} 2 {xschem unselect_all}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 900 900 ; clickat 900 900}]
        lassign $r lines sess rep
        check "RD2242-C2 a control: NOTHING selected, two clicks on the empty sheet: no line at all" \
            [list [same $r] $lines] {1 {}}
        set r [session_replay {clickat 0 0 ; clickst 900 900 1 ; clickst 900 900 4}]
        lassign $r lines sess rep
        check "RD2242-C3 a control: V1 selected, a click on the empty sheet with Shift held and one with Ctrl held: nothing is let go, V1 stays selected, and the only line is the first click's" \
            [list [same $r] [dict get $sess sel] [llength $lines] [nlines $lines {xschem unselect_all*}]] {1 {{inst V1}} 1 0}
        set r [session_replay {clickat 0 0 ; shiftclick 200 0 ; clickat 900 900 ; shiftclick 350 0 ; key 65535}]
        lassign $r lines sess rep
        check "RD2242-C4 V1 and R1 selected, a click on the empty sheet, a Shift click on RD, the Delete key: the session deletes RD alone; the log's lines given again delete RD alone (they deleted all three)" \
            [list [same $r] [place $sess V1] [place $sess R1] [place $sess RD] [place $rep V1] [place $rep R1] [nlines $lines {xschem unselect_all}]] \
            {1 {0 0 0 0} {200 0 0 0} {} {0 0 0 0} {200 0 0 0} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; dragto 800 800 950 950 ; key 65535}]
        lassign $r lines sess rep
        check "RD2242-C5 V1 selected, a selection rectangle dragged over nothing, begun on the empty sheet, the Delete key: the press let V1 go and wrote the one line (the rectangle itself has none); nothing is deleted in the session or in the replay" \
            [list [same $r] [dict get $sess sel] [place $rep V1] [llength $lines] [nlines $lines {xschem unselect_all}]] {1 {} {0 0 0 0} 2 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; clickat 900 900 ; lassign $::LAST px py ; xschem callback .drw -3 $px $py 0 1 0 0 ; xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks}]
        lassign $r lines sess rep
        check "RD2242-C6 V1 selected, a DOUBLE click on the empty sheet: one `xschem unselect_all`, from the first press; the release and the second press write none" \
            [list [same $r] [dict get $sess sel] [nlines $lines {xschem unselect_all*}] [llength $lines]] {1 {} 1 2}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {xschem select wire 0 ; xschem hilight ; xschem unselect_all ; set ::h1 [llength [xschem list_hilights]] ; clickat 900 900}]
        lassign $r lines sess rep
        check "RD2242-C7 a control: a net highlighted and nothing selected (the one `xschem unselect_all` of the log is the command of the steps), a click on the empty sheet: no line more" \
            [list [expr {$::h1 > 0}] [dict get $sess sel] [nlines $lines {xschem unselect_all}]] {1 {} 1}
        set ii $::intuitive_interface
        set r [session_replay {set ::cadence_compat 0 ; set ::intuitive_interface 0 ; clickat 0 0 ; clickat 900 900 ; key 65535 ; set ::cadence_compat 1}]
        set ::intuitive_interface $ii ; set ::cadence_compat 1
        lassign $r lines sess rep
        check "RD2242-C8 the stock settings (the other profile, the intuitive interface off): V1 clicked, a click on the empty sheet, the Delete key: one `xschem unselect_all`; nothing is deleted in the session or in the replay" \
            [list [same $r] [dict get $sess sel] [place $rep V1] [nlines $lines {xschem unselect_all}] [lindex $lines end]] {1 {} {0 0 0 0} 1 {xschem unselect_all}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; set ::intuitive_interface 0 ; clickat 0 0 ; clickat 200 0 ; set ::cadence_compat 1}]
        set ::intuitive_interface $ii ; set ::cadence_compat 1
        lassign $r lines sess rep
        check "RD2242-C9 a control, the stock settings: V1 clicked, then a click on R1 (an object, not the empty sheet): two `xschem select_at` lines and no `xschem unselect_all`; R1 alone is selected in the session and in the replay" \
            [list [same $r] [dict get $sess sel] [llength $lines] [nlines $lines {xschem unselect_all*}]] {1 {{inst R1}} 2 0}
        set ed [expr {[info exists ::escape_deselects] ? $::escape_deselects : 0}]
        set r [session_replay {set ::draw_crosshair 1 ; set ::escape_deselects 0 ; clickat 0 0 ; clickat 900 900 ; esc ; key 65535 ; set ::draw_crosshair 0}]
        set ::draw_crosshair 0 ; set ::escape_deselects $ed
        lassign $r lines sess rep
        check "RD2242-C10 the user's settings (the crosshair stands for the pointer, `escape_deselects` 0): V1 clicked, a click on the empty sheet, Escape, the Delete key: the lines are `xschem select_at 0 0` (with the pick distance of the view behind it, issue 2250) and `xschem unselect_all`, nothing else; nothing is deleted in the session or in the replay" \
            [list [same $r] [nopick $lines] [allpick $lines] [place $rep V1]] {1 {{xschem select_at 0 0} {xschem unselect_all}} 1 {0 0 0 0}}
        if {![same $r]} { puts "      [why $r]" }
        # a second tab on the same file: the boxes it raises are answered at once
        foreach b {tk_messageBox alert_ ask_save} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_2241 } }
        proc ::tk_messageBox {args} { return ok }
        proc ::alert_ {args} { return 1 }
        proc ::ask_save {args} { return yes }
        start ; set n0 [logsize]
        xschem new_schematic create {} $::TB ; update
        set t2 [xschem get current_win_path]
        xschem zoom_full ; update idletasks
        lassign [where V1] a b ; clickat $a $b ; set s1 [selstate]
        clickat 900 900 ; set s2 [selstate]
        clickat 900 900
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        esc ; esc
        catch {xschem new_schematic switch .drw {} 0}
        foreach w [list .x1.drw .x2.drw .x3.drw] { catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 } }
        catch {xschem new_schematic switch .drw {} 0} ; update
        check "RD2242-C11 in a second tab: V1 clicked there, then two clicks on the empty sheet: the first lets V1 go and writes the one `xschem unselect_all`, the log's last line; the second writes nothing" \
            [list [expr {$t2 ne {.drw}}] $s1 $s2 [nlines $lines {xschem unselect_all}] [lindex $lines end]] {1 {{inst V1}} {} 1 {xschem unselect_all}}
        if {[nlines $lines {xschem unselect_all}] != 1} { puts "      lines {$lines}" }
        foreach b {tk_messageBox alert_ ask_save} { rename ::$b {} ; if {[llength [info commands ::${b}_2241]]} { rename ::${b}_2241 ::$b } }
    }

    # ── issue 2244: a thing asked in the Command window and put down ─────────────────
    # The selection is compared too since issue 2303: the line of a put-down ends with the
    # word `selected`, and given again it selects what it made, as the session's put-down
    # does (before it the replay had nothing selected there, for a thing taken by its key
    # too; row T5 pinned that and now holds the other way).
    group T {
        set r [session_replay {typed {xschem place_text} ; hover 620 -280 ; clickat 620 -280}]
        lassign $r lines sess rep
        check "RD2244-T1 `xschem place_text` typed, the text put down with a click: one text in the session; the lines are the start, `xschem abort_operation 1`, the text's; the log's lines given again end with ONE text and nothing on the pointer (two texts, one on the pointer)" \
            [list [same $r] [dict get $sess texts] [dict get $rep texts] [dict get $rep inhand] \
                  [lrange $lines 0 1] [string match {xschem text 620 -280 *} [lindex $lines 2]]] \
            {1 1 1 0 {{xschem place_text} {xschem abort_operation 1}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {typed {xschem place_symbol colib/blk.sym} ; hover 620 -280 ; clickat 620 -280}]
        lassign $r lines sess rep
        check "RD2244-T2 `xschem place_symbol colib/blk.sym` typed and put down: one block more in the session and in the replay (two more, one on the pointer)" \
            [list [same $r] [expr {[llength [dict get $rep devs]] - [llength [dict get $sess devs]]}] \
                  [dict get $rep inhand] [nlines $lines {xschem abort_operation 1}]] {1 0 0 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {typed {xschem add_sch_pin -place} ; hover 620 -280 ; clickat 620 -280}]
        lassign $r lines sess rep
        check "RD2244-T3 `xschem add_sch_pin -place` typed and put down: one pin more in the session and in the replay" \
            [list [same $r] [expr {[llength [dict get $rep devs]] - [llength [dict get $sess devs]]}] \
                  [dict get $rep inhand] [nlines $lines {xschem abort_operation 1}]] {1 0 0 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 350 0 ; key 99 4 ; typed {xschem paste} ; hover 380 60 ; hover 700 300 ; clickat 700 300}]
        lassign $r lines sess rep
        check "RD2244-T4 a control: RD copied, `xschem paste` typed and put down: its lines are what they were (`xschem paste`, `xschem paste <dx> <dy>`, no line between), and given again they end as the session, with one copy" \
            [list [same $r] [nlines $lines {xschem abort_operation*}] [lrange $lines end-1 end-1] \
                  [string match {xschem paste * *} [lindex $lines end]]] {1 0 {{xschem paste}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {xschem place_text ; hover 620 -280 ; clickat 620 -280}]
        lassign $r lines sess rep
        check "RD2244-T5 a control: a text taken with no line for its start (as its key takes it) and put down writes the text's line alone; the replay has the one text and it is selected, as in the session (issue 2303: the line ends with the word `selected`; before it the replay had the text NOT selected, and this row pinned that)" \
            [list [same $r] [llength $lines] [string match {xschem text * selected} [lindex $lines 0]] \
                  [llength [dict get $sess sel]] [llength [dict get $rep sel]]] {1 1 1 1 1}
    }

    # ── issue 2245: a move from the menu or typed; the stretch keys that wait ─────────
    group M {
        set r [session_replay {clickat 0 0 ; typed {xschem move_objects} ; twoclicks 0 0 -100 0}]
        lassign $r lines sess rep
        check "RD2245-M1 V1 clicked, `xschem move_objects` typed (the command of Edit > `Move objects`), a click on V1, a click 100 to the left: the lines are what they were; given again they end on the session's sheet and NO move waits for a click (one waited)" \
            [list [same $r] [dict get $rep armed] [place $rep V1] [lrange $lines end-1 end]] \
            {1 0 {-100 0 0 0} {{xschem move_objects} {xschem move_objects -100 0}}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {clickat 0 0 ; typed {xschem move_objects stretch} ; twoclicks 0 0 -100 0}]
        lassign $r lines sess rep
        check "RD2245-M2 the same with `xschem move_objects stretch` typed: V1 goes with its wires in the session and in the replay (the label on the upper feed's far end stays in both), and no move waits; the start is a line of the log, so the move's line has NO word (the typed line takes the wires in the replay)" \
            [list [same $r] [dict get $rep armed] [took $rep] [place $rep l1] [lrange $lines end-1 end]] \
            {1 0 1 {0 -100 0 0} {{xschem move_objects stretch} {xschem move_objects -100 0}}}
        if {![same $r]} { puts "      [why $r]" }
        if {$GUI} {
            set r [session_replay {clickat 0 0 ; set m [xschem get top_path].menubar.edit ; $m invoke [$m index {Move objects}] ; update idletasks ; twoclicks 0 0 -100 0}]
            lassign $r lines sess rep
            check "RD2245-M3 a control: the same from the menu, Edit > `Move objects` (the menu writes no line for the start, as before): given again, no move waits and V1 is where the session left it" \
                [list [same $r] [dict get $rep armed] [place $rep V1] [nlines $lines {xschem move_objects}]] {1 0 {-100 0 0 0} 0}
            if {![same $r]} { puts "      [why $r]" }
        } else {
            puts "skip: RD2245-M3 -- a menu's entry needs a display"
        }
        set r [session_replay {clickat 350 0 ; typed {xschem copy_objects} ; twoclicks 350 0 350 300}]
        lassign $r lines sess rep
        check "RD2245-M4 RD clicked, `xschem copy_objects` typed (Edit > `Duplicate objects`), a click on RD, a click 300 below: given again, one copy and no copy waits for a click" \
            [list [same $r] [dict get $rep armed] [expr {[llength [dict get $rep devs]] - [llength [dict get $sess devs]]}]] {1 0 0}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; clickat 0 0 ; key 109 4 ; twoclicks 0 0 -100 0 ; set ::cadence_compat 1}]
        lassign $r lines sess rep
        check "RD2245-M5 the other profile: V1 clicked, Ctrl-m (it takes the wires on V1 and waits), a click on V1, a click 100 to the left: the move's line carries `stretch`; given again the wires go with V1 as in the session (they stayed behind), and the labels on their far ends stay" \
            [list [same $r] [lindex $lines end] [took $rep] [place $rep l1] [place $rep l2]] \
            {1 {xschem move_objects -100 0 stretch} 1 {0 -100 0 0} {0 100 0 0}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; clickat 0 0 ; key 77 5 ; twoclicks 0 0 -100 0 ; set ::cadence_compat 1}]
        lassign $r lines sess rep
        check "RD2245-M6 the same with Ctrl-Shift-M: `xschem move_objects -100 0 kissing stretch`, and the replay ends as the session" \
            [list [same $r] [lindex $lines end] [took $rep] [place $rep l1]] {1 {xschem move_objects -100 0 kissing stretch} 1 {0 -100 0 0}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; key 109 4 ; twoclicks 0 0 -100 0 ; set ::cadence_compat 1}]
        lassign $r lines sess rep
        check "RD2245-M7 Ctrl-m with NOTHING selected, a click on V1 (the click picks it up and takes the wires on its pins: issue 2357), a click 100 to the left: the move's line carries `stretch`; the wires go with V1 in the session and in the replay (until issue 2357 the click took no wire and the line had no word)" \
            [list [same $r] [lindex $lines end] [took $sess] [took $rep]] {1 {xschem move_objects -100 0 stretch} 1 1}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; set ::enable_stretch 1 ; clickat 0 0 ; key 109 4 ; twoclicks 0 0 -100 0 ; set ::cadence_compat 1 ; set ::enable_stretch 0}]
        lassign $r lines sess rep
        check "RD2245-M8 a control: `enable_stretch` on, V1 clicked, Ctrl-m (there it is the move WITHOUT the wires): no word `stretch`, the wires stay behind, and the replay ends as the session" \
            [list [same $r] [lindex $lines end] [took $sess] [place $sess l1]] {1 {xschem move_objects -100 0} 0 {0 -100 0 0}}
        if {![same $r]} { puts "      [why $r]" }
        set r [session_replay {set ::cadence_compat 0 ; clickat 0 0 ; key 109 4 ; esc ; set ::cadence_compat 1 ; xschem unselect_all
                               clickat 200 0 ; typed {xschem move_objects start 200 0} ; hover 200 -20 ; hover 200 -40 ; clickat 200 -40}]
        lassign $r lines sess rep
        check "RD2245-M9 a control: a Ctrl-m that waited and was given up, then another move begun by `xschem move_objects start 200 0`: its line has no word `stretch` (the key's note went with the wait), and the replay ends as the session" \
            [list [same $r] [lindex $lines end]] {1 {xschem move_objects 0 -40}}
        if {![same $r]} { puts "      [why $r]" }
        set ::cadence_compat 1 ; set ::enable_stretch 0
        if {$GUI} {
            foreach {row prof} {M10 1 M11 0} {
                set r [session_replay "set ::cadence_compat $prof ; clickat 0 0 ; set m \[xschem get top_path\].menubar.edit ; \$m invoke \[\$m index {Move objects stretching attached wires}\] ; update idletasks ; set ::u2a \[expr {\[xschem get ui_state2\] & 65536}\] ; twoclicks 0 0 -100 0 ; set ::u2b \[expr {\[xschem get ui_state2\] & 65536}\] ; set ::cadence_compat 1"]
                lassign $r lines sess rep
                check "RD2245-$row [expr {$prof ? {the Cadence keys} : {the other profile}}]: V1 clicked, Edit > `Move objects stretching attached wires` (it takes the wires on V1, waits, and writes no line for its start), a click on V1, a click 100 to the left: the move's line carries `stretch`; given again the wires go with V1 as in the session (they stayed behind), the labels on their far ends stay; the bit that told the click is up while the move waits and down after the click" \
                    [list [same $r] [lindex $lines end] [took $sess] [took $rep] [place $rep l1] [place $rep l2] $::u2a $::u2b] \
                    {1 {xschem move_objects -100 0 stretch} 1 1 {0 -100 0 0} {0 100 0 0} 65536 0}
                if {![same $r]} { puts "      [why $r]" }
            }
            set r [session_replay {clickat 0 0 ; set m [xschem get top_path].menubar.edit ; $m invoke [$m index {Move objects adding wires to connected pins}] ; update idletasks ; twoclicks 0 0 -100 0}]
            lassign $r lines sess rep
            check "RD2245-M12 a control: Edit > `Move objects adding wires to connected pins`, a click, a click: the line is what it was (`kissing`, no word `stretch`), and the replay ends as the session" \
                [list [same $r] [lindex $lines end]] {1 {xschem move_objects -100 0 kissing}}
            if {![same $r]} { puts "      [why $r]" }
        } else {
            puts "skip: RD2245-M10 RD2245-M11 RD2245-M12 -- a menu's entry needs a display"
        }
        set r [session_replay {set ::cadence_compat 0 ; key 109 4 ; key 97 4 ; twoclicks 0 0 -100 0 ; set ::cadence_compat 1}]
        lassign $r lines sess rep
        check "RD2245-M13 the other profile: NOTHING selected at Ctrl-m (the key took no wire), then Ctrl-a, a click, a click: the click takes the wires of what is selected when it comes (issue 2357), so the move's line carries `stretch`, and the log's lines given again end as the session (until issue 2357 the line had no word: the word followed what the key took)" \
            [list [string match {xschem move_objects -100 0*} [lindex $lines end]] [string match {*stretch*} [lindex $lines end]] [same $r]] {1 1 1}
        set r [session_replay {set ::cadence_compat 0 ; clickat 0 0 ; key 109 4 ; set ::u2a [expr {[xschem get ui_state2] & 65536}] ; twoclicks 0 0 -100 0 ; set ::u2b [expr {[xschem get ui_state2] & 65536}] ; set ::cadence_compat 1}]
        check "RD2245-M14 the bit of Ctrl-m (`ui_state2` 65536) is up while the move waits for its click and down once the click has read it" \
            [list $::u2a $::u2b] {65536 0}
        set r [session_replay {typed {xschem place_text} ; hover 620 -280 ; clickat 620 -280 ; set ::cadence_compat 0 ; clickat 0 0 ; key 109 4 ; twoclicks 0 0 -100 0 ; set ::cadence_compat 1}]
        lassign $r lines sess rep
        check "RD2245-M15 a text asked in the Command window and put down (its start IS a line of the log), then V1 clicked, Ctrl-m, a click, a click: the key's move still carries `stretch` (the key notes its own start; the text's note is not read for it)" \
            [list [lindex $lines end] [took $sess] [took $rep]] {{xschem move_objects -100 0 stretch} 1 1}
        set ::cadence_compat 1 ; set ::enable_stretch 0
    }

    # ── the user's form: the crosshair stands for the pointer ────────────────────────
    group X {
        set on {set ::draw_crosshair 1 ;}
        set r [session_replay "$on clickat 0 0 ; shiftclick 200 0 ; dragto 0 0 -100 0 ; xschem unselect_all
                               hover 350 0 ; key 109 ; twoclicks 350 0 350 300 ; set ::draw_crosshair 0"]
        lassign $r lines sess
        check "RD-X1 with the crosshair: a click, a Shift click, a drag of the selection, `xschem unselect_all`, a pick-up after `m`: the lines are what they were before these issues, each click's with the pick distance of its view behind it (issue 2250), and the replay ends as the session" \
            [list [same $r] [nopick $lines] [allpick $lines]] \
            {1 {{xschem select_at 0 0} {xschem select_at 200 0 add} {xschem move_objects -100 0 kissing stretch} {xschem unselect_all} {xschem select_at 350 0} {xschem move_objects 0 300 kissing stretch}} 1}
        if {![same $r]} { puts "      [why $r]" }
        set ::draw_crosshair 0
        set r [session_replay "$on clickat 200 0 ; dragto 0 0 -100 0 ; set ::draw_crosshair 0"]
        lassign $r lines sess
        check "RD-X2 with the crosshair: R1 selected, V1 dragged: the three lines that were written before, the third with the word `deselect`, then `xschem select instance <n of R1>`, and no other line; the replay ends with R1 selected" \
            [list [same $r] [nopick $lines] [allpick $lines]] \
            [list 1 [list {xschem select_at 200 0} {xschem select_at 0 0} {xschem move_objects -100 0 kissing stretch deselect} "xschem select instance [idx R1]"] 1]
        if {![same $r]} { puts "      [why $r]" }
        set ::draw_crosshair 0
        set r [session_replay "$on dragto 0 0 -100 0 ; set ::draw_crosshair 0 ; key 65535"]
        lassign $r lines sess rep
        check "RD-X4 with the crosshair: nothing selected, V1 dragged (the commonest drag), the Delete key: the two lines that were written before and the one word, nothing after; nothing is selected, so the Delete key deletes nothing, in the session and in the replay" \
            [list [same $r] [nopick $lines] [allpick $lines] [place $sess V1] [place $rep V1]] \
            {1 {{xschem select_at 0 0} {xschem move_objects -100 0 kissing stretch deselect}} 1 {-100 0 0 0} {-100 0 0 0}}
        if {![same $r]} { puts "      [why $r]" }
        set ::draw_crosshair 0
        set r [session_replay "$on clickat 0 0 ; b3 200 -60 1 ; set ::draw_crosshair 0"]
        lassign $r lines sess
        check "RD-X3 with the crosshair: V1 clicked, Shift + right button on the wire above R1: `xschem select_at 0 0`, `xschem select_at 200 -60 add`, `xschem connected_nets`" \
            [list [same $r] [nopick $lines] [allpick $lines]] {1 {{xschem select_at 0 0} {xschem select_at 200 -60 add} {xschem connected_nets}} 1}
        set ::draw_crosshair 0
    }

    # ── issue 2246: the last click, at each way out (a child xschem on the saved bench) ──
    group E {
        proc child {way} {
            set d [file join $::scratch child_$way]
            file mkdir $d
            set ::env(T2246_CHILD) $way ; set ::env(T2246_BENCH) $::TB
            set rc [catch {exec timeout 120 [info nameofexecutable] --nogui --pipe -q --logdir $d \
                               --script [info script] > [file join $d out.txt] 2>@1} err]
            unset ::env(T2246_CHILD) ; unset ::env(T2246_BENCH)
            set lines {}
            foreach f [glob -nocomplain -directory $d *.log] {
                set fd [open $f] ; foreach l [split [read $fd] \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend lines $l } } ; close $fd
            }
            set out {} ; catch { set fd [open [file join $d out.txt]] ; set out [read $fd] ; close $fd }
            foreach f [glob -nocomplain -directory $d *] { catch {file delete $f} }
            catch {file delete $d}
            list $rc [regexp {CHILD selected 1} $out] $lines
        }
        fresh
        lassign [child exit] rc sel lines
        check "RD2246-E1 a session whose last action is a click on R1 and that ends by Tcl's `exit` (no line of its own): the click was taken, and its `xschem select_at` is the log's last line, once (it was not written)" \
            [list $rc $sel [llength $lines] [string match {xschem select_at *} [lindex $lines end]]] {0 1 1 1}
        lassign [child quit] rc sel lines
        check "RD2246-E2 a control: the same session ended by `xschem exit closewindow force` (the line every Quit writes): the click's line stands once, before the Quit's" \
            [list $rc $sel [nlines $lines {xschem select_at *}] [lindex $lines end]] {0 1 1 {xschem exit closewindow force}}
    }
}

set ::new_file_browser $nfb_was
rename enter_text {} ; rename enter_text_2241 enter_text
finish
