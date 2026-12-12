# test_u_gives_up_a_line_or_a_shape_2045.tcl -- issue 2045: `u` with a line or a shape begun
# gives it up and takes back nothing else; in a run of line pieces it steps the run back one
# point (doc/claude/issues/2045-*.md; the card
# `u-with-a-line-or-a-shape-begun-still-takes-back-the-edit-before`). The wire's rule of issue
# 2007, for a line (Shift-L in the user's form) and for a rectangle (`r`), a polygon (Shift-P),
# an arc (Shift-C), a circle (Ctrl-Shift-C) and a zoom box (`z`).
#
# The user's steps: an edit; Shift-L and a click: the line hangs on the pointer; `u`: the EDIT
# made before was taken back and the line stayed in hand. In a run of three line points `u`
# took the last piece back and the line in hand still started at the end of the piece that was
# gone. An edit; `r` and a click; `u`: the rectangle was given up AND the edit before was
# taken back by that one press.
# Now new_line() (src/actions.c) notes the points of its run as new_wire() does
# (line_run_note()), wire_run_step() steps a run of line pieces too,
# undo_gives_up_wire_or_waiting() (src/scheduler.c) gives a line up as a wire, and the `undo`
# arm of run_core() stops after the shape gate (leave_shape_draw_for(), src/callback.c) gave a
# shape up.
#
#   L*  per undo kind (disk, memory), fluid editing on and off: `u` with no piece of the line
#       down; a run of three points walked back with `u` and forward with `U`, read at the NEXT
#       click; the walk of `u` and `U` against a hand list
#   S*  per shape (rectangle, polygon, arc, circle, zoom box) and undo kind: `u` gives the shape
#       up and the edit stays; the next `u`, `U`; clicks afterwards draw nothing
#   A*  the command that waits for its first click (Shift-L, `r`, Shift-P, Shift-C): `u` gives
#       it up
#   X*  devices selected before; something else moved the undo list in mid-run; Escape as
#       before; `U` with a shape begun as before; a wire as before; a wire run with a line
#       left hanging, a line run with a wire left hanging
#   T*  the word on the status line when `u` gives a line up
#   G*  the session log (with --logdir): a `u` that only gave something up is a comment line
#       there, and the log's lines given again leave the session's sheet; a gesture begun
#       from a menu leaves no line of its start (rows G-menu, display)
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R10-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name u_gives_up_a_line_or_a_shape_2045
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

proc Lkey {} { key 76 1 }                      ;# Shift-L: a line
proc rkey {} { key 114 }                       ;# a rectangle
proc Pkey {} { key 80 1 }                      ;# Shift-P: a polygon
proc Ckey {} { key 67 1 }                      ;# Shift-C: an arc
proc CCkey {} { key 67 5 }                     ;# Ctrl-Shift-C: a circle
proc zkey {} { key 122 }                       ;# a zoom box
proc wkey {} { key 119 }
proc lining {} { bit 4 }                       ;# a line hangs on the pointer
proc waiting {} { bit 65536 }                  ;# a command waits for its click
proc shaping {} { expr {([xschem get ui_state] & (2 | 128 | 2048 | 4096)) != 0} }
set LAY [xschem get rectcolor]
proc nlines {} { xschem get lines $::LAY }
proc nshapes {} { list [xschem get rects $::LAY] [xschem get polygons $::LAY] [xschem get arcs $::LAY] }
# the line pieces as the autosave file of the bench holds them (the sheet as it stands)
proc pieces {} {
    if {![file exists $::TBB] || [file isdirectory $::TBB]} { return nofile }
    set o {}
    foreach ln [split [rbin $::TBB] \n] {
        if {[regexp {^L [0-9]+ (\S+) (\S+) (\S+) (\S+) } $ln -> a b c d]} { lappend o [list $a $b $c $d] }
    }
    return [lsort $o]
}
proc begin {x y} { Lkey ; hover $x $y ; clickat $x $y }
proc point {x y} { hover $x $y ; clickat $x $y }
proc cfg {undo fluid} {
    start
    catch {xschem undo_type $undo}
    set ::fluid_editing $fluid ; set ::fluid_enforce_invariants $fluid
}
# a shape begun: its key, then the clicks that leave it hanging on the pointer
proc shape {k} {
    switch $k {
        rect    { rkey ; hover 600 -300 ; clickat 600 -300 ; hover 700 -200 }
        polygon { Pkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -200 }
        arc     { Ckey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 650 -250 }
        circle  { CCkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 650 -250 }
        zoom    { hover 600 -300 ; zkey ; hover 700 -200 }
    }
}
set WHAT {rect {a rectangle} polygon {a polygon} arc {an arc} circle {a circle} zoom {a zoom box}}

foreach undo {disk memory} { foreach fluid {1 0} {
    set c "$undo/fluid$fluid"
    group L-$c {
        cfg $undo $fluid
        edit
        begin 600 -300 ; hover 650 -300
        check "L-$c-0 an edit, then Shift-L and a click: the line hangs on the pointer, nothing put down" \
            [list [lining] [nlines] [xschem get wires]] {1 0 4}
        ukey
        check "L-$c-1 `u`: the line is given up, the EDIT made before stays" \
            [list [lining] [waiting] [nlines] [xschem get wires] [xschem get modified]] {0 0 0 4 1}
        ukey
        check "L-$c-2 the next `u` takes the edit back" [list [xschem get wires] [lining]] {3 0}
        Ukey
        check "L-$c-3 `U` makes the edit again" [xschem get wires] 4

        cfg $undo $fluid
        edit
        begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
        check "L-$c-4 a run of three points: two pieces down, the line still in hand" \
            [list [pieces] [lining]] {{{600 -300 700 -300} {700 -300 700 -200}} 1}
        ukey
        check "L-$c-5 `u`: the last piece goes, the line is still in hand, the edit stays" \
            [list [pieces] [lining] [xschem get wires]] {{{600 -300 700 -300}} 1 4}
        point 700 -100
        check "L-$c-6 the next click puts a piece down FROM THE END OF THE FIRST PIECE (700,-300)" \
            [pieces] {{600 -300 700 -300} {700 -300 700 -100}}
        ukey ; ukey ; hover 600 -250
        check "L-$c-7 `u`, `u`: both pieces of the run are gone, the line is still in hand, the edit stays" \
            [list [nlines] [lining] [xschem get wires]] {0 1 4}
        point 600 -200
        check "L-$c-8 the next click puts a piece down from the FIRST point of the run (600,-300)" \
            [pieces] {{600 -300 600 -200}}
        esc ; esc
        check "L-$c-9 Escape gives the line up; the piece stays" [list [lining] [pieces]] {0 {{600 -300 600 -200}}}

        # the walk against a hand list: edit, piece a, piece b; u u u u u | U U U U
        cfg $undo $fluid
        edit
        begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
        set walk {}
        foreach k {ukey ukey ukey ukey ukey} { $k ; lappend walk [list [nlines] [xschem get wires] [lining]] }
        check "L-$c-10 `u` five times: piece b, piece a, the line, the edit, nothing" \
            $walk {{1 4 1} {0 4 1} {0 4 0} {0 3 0} {0 3 0}}
        set walk {}
        foreach k {Ukey Ukey Ukey Ukey} { $k ; lappend walk [list [nlines] [xschem get wires]] }
        check "L-$c-11 `U` four times: the edit, piece a, piece b, nothing" $walk {{0 4} {1 4} {2 4} {2 4}}
        check "L-$c-12 ...and the pieces are the ones that were drawn" \
            [pieces] {{600 -300 700 -300} {700 -300 700 -200}}
        esc ; esc

        # `U` inside the run: the piece is made again and the line starts at its end
        cfg $undo $fluid
        edit
        begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
        ukey ; Ukey
        check "L-$c-13 `u` then `U` inside the run: both pieces are down again, the line in hand" \
            [list [pieces] [lining]] {{{600 -300 700 -300} {700 -300 700 -200}} 1}
        point 800 -200
        check "L-$c-14 the next click continues from the end of the second piece (700,-200)" \
            [pieces] {{600 -300 700 -300} {700 -200 800 -200} {700 -300 700 -200}}
        esc ; esc
    }
}}

foreach undo {disk memory} {
    foreach k {rect polygon arc circle zoom} {
        set w [dict get $WHAT $k]
        group S-$k-$undo {
            cfg $undo 1
            edit
            set n0 [nshapes]
            shape $k
            check "S-$k-$undo-0 an edit, then $w begun: it hangs on the pointer, nothing put down" \
                [list [shaping] [nshapes] [xschem get wires]] [list 1 $n0 4]
            ukey
            check "S-$k-$undo-1 `u`: $w is given up, the EDIT made before stays" \
                [list [shaping] [waiting] [nshapes] [xschem get wires] [xschem get modified]] [list 0 0 $n0 4 1]
            point 620 -280 ; point 760 -160 ; hover 800 -100
            check "S-$k-$undo-2 ...clicks on the sheet then draw nothing" \
                [list [shaping] [nshapes] [nlines] [xschem get wires]] [list 0 $n0 0 4]
            xschem unselect_all
            ukey
            check "S-$k-$undo-3 the next `u` takes the edit back" [list [xschem get wires] [nshapes]] [list 3 $n0]
            Ukey
            check "S-$k-$undo-4 `U` makes the edit again, and no shape comes" [list [xschem get wires] [nshapes]] [list 4 $n0]
            ukey ; ukey
            check "S-$k-$undo-5 `u` to the end: the bench as it was saved" [list [xschem get wires] [nshapes] [nlines]] [list 3 $n0 0]
        }
    }
}

group A {
    foreach {k key what} {line Lkey {the line command} rect rkey {the rectangle command}
                          polygon Pkey {the polygon command} arc Ckey {the arc command}} {
        cfg disk 1
        edit
        $key
        check "A-$k-0 an edit, then the key with no click yet: $what waits for its first click" \
            [list [waiting] [lining] [shaping] [xschem get wires]] {1 0 0 4}
        ukey
        check "A-$k-1 `u`: $what is given up, the edit stays" \
            [list [waiting] [lining] [shaping] [xschem get wires]] {0 0 0 4}
        set n0 [nshapes]
        point 600 -300 ; point 700 -200 ; hover 760 -160
        check "A-$k-2 ...clicks on the sheet then draw nothing" \
            [list [nlines] [nshapes] [lining] [shaping]] [list 0 $n0 0 0]
        xschem unselect_all
        ukey
        check "A-$k-3 the next `u` takes the edit back" [xschem get wires] 3
    }
}

group X {
    # devices selected before the gesture: where they were, and still selected, after the walk
    cfg disk 1
    edit
    xschem select instance [idx R1] ; xschem select instance [idx RD]
    set r1 [where R1] ; set rd [where RD]
    begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
    ukey ; ukey ; ukey
    check "X0 R1 and RD selected before a line run that is walked back and given up: 12 devices where they were, the edit, no line" \
        [list [xschem get instances] [where R1] [where RD] [xschem get wires] [nlines] [lining]] [list 12 $r1 $rd 4 0 0]
    cfg disk 1
    edit
    xschem select instance [idx R1] ; xschem select instance [idx RD]
    shape rect
    set sel1 [selnames]
    ukey
    check "X1 R1 and RD selected, a rectangle begun, `u`: they are selected before the `u` and after it, the edit stays" \
        [list $sel1 [selnames] [shaping] [xschem get instances] [xschem get wires]] {{R1 RD} {R1 RD} 0 12 4}
    # something else put a line down in mid-run: `u` does not step, it gives the line up
    cfg disk 1
    edit
    begin 600 -300 ; point 700 -300 ; hover 700 -250
    xschem line 2000 2200 2100 2200
    ukey
    check "X2 a line typed in mid-run, then `u`: the line in hand is given up, nothing is taken back" \
        [list [lining] [nlines] [xschem get wires]] {0 2 4}
    ukey
    check "X3 the next `u` takes back the typed line, the last thing made" [nlines] 1
    esc ; esc
    # Escape is what it was: the first Escape gives the line up, the piece and the edit stay
    cfg disk 1
    edit
    begin 600 -300 ; point 700 -300 ; hover 700 -250
    esc
    check "X4 Escape in mid-run: the line is given up, the piece and the edit stay" \
        [list [lining] [nlines] [xschem get wires]] {0 1 4}
    esc
    # `U` with a shape begun is as it was: the shape goes and the step is made again
    cfg disk 1
    edit ; ukey
    shape rect
    Ukey
    check "X5 an edit, `u`, a rectangle begun, `U`: the rectangle is given up and the edit is made again (as before)" \
        [list [shaping] [xschem get wires]] {0 4}
    # a wire is as issue 2007 left it
    cfg disk 1
    edit
    wkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
    ukey
    check "X6 a wire run of three points, `u`: the last piece goes, the wire is in hand (issue 2007)" \
        [list [xschem get wires] [bit 1]] {5 1}
    ukey ; ukey
    check "X7 ...`u`, `u`: the first piece goes, then the wire is given up; the edit stays" \
        [list [xschem get wires] [bit 1]] {4 0}
    # issue 2115: `w` pressed with a line begun gives the line up, and Shift-L with a wire begun
    # gives the wire up (before it both hung on the pointer, and the run that `u` stepped was the
    # one that clicked last): the run that `u` steps is the one command's that is on
    cfg disk 1
    edit
    begin 600 -300 ; point 700 -300 ; hover 700 -250
    wkey ; hover 800 -300 ; clickat 800 -300 ; point 900 -300 ; point 900 -200 ; hover 900 -150
    set w0 [xschem get wires]
    ukey
    check "X9 a line begun, then `w` (the line is given up, issue 2115) and a wire run of two pieces, `u`: the wire's last piece goes, the wire is in hand and no line is (issue 2007 holds)" \
        [list $w0 [xschem get wires] [bit 1] [nlines] [lining]] {6 5 1 1 0}
    esc ; esc
    cfg disk 1
    edit
    wkey ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -250
    Lkey ; hover 800 -300 ; clickat 800 -300 ; point 900 -300 ; point 900 -200 ; hover 900 -150
    set l0 [nlines]
    ukey
    check "X10 a wire begun, then Shift-L (the wire is given up, issue 2115) and a line run of two pieces, `u`: the line's last piece goes, the line is in hand and no wire is" \
        [list $l0 [nlines] [lining] [xschem get wires] [bit 1]] {2 1 1 5 0}
    esc ; esc
    # the line command that stays on after the give-up, as after the first Escape
    cfg disk 1
    edit
    begin 600 -300 ; hover 650 -300
    ukey
    set lc [xschem get last_command]
    esc
    check "X8 after `u` gave a line up the line command is as the first Escape leaves it; a second Escape lets it go" \
        [list $lc [xschem get last_command] [lining]] {4 0 0}
}
# the word on the status line: a line given up says it as a shape does
proc word {} { xschem get statusmsg }
set LINEWORD {Undo: in-progress line abandoned}
group T {
    cfg disk 1
    edit
    begin 600 -300 ; hover 650 -300
    xschem statusmsg "-"
    ukey
    check "T0 `u` gives a line begun up: the status line says `$LINEWORD`" [list [lining] [word]] [list 0 $LINEWORD]
    cfg disk 1
    edit
    begin 600 -300 ; point 700 -300 ; point 700 -200 ; hover 700 -150
    xschem statusmsg "-"
    ukey
    check "T1 `u` steps a run of line pieces back one piece: the line is in hand and that word is not said" \
        [list [lining] [expr {[word] eq $LINEWORD}]] {1 0}
    esc ; esc
    cfg disk 1
    edit
    Lkey
    xschem statusmsg "-"
    ukey
    # issue 2206 (its last pass): a command that only waits has nothing begun, so it is not
    # named; this row held `$LINEWORD` for it
    check "T2 `u` gives the line command that waits for its first click up, and says no word of an in-progress line (issue 2206: nothing was begun)" \
        [list [waiting] [string match {*abandoned*} [word]]] {0 0}
    cfg disk 1
    edit
    wkey ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300
    xschem statusmsg "-"
    ukey
    check "T3 `u` gives a wire begun up: no such word (a wire is as issue 2007 has it)" \
        [list [bit 1] [expr {[word] eq $LINEWORD}]] {0 0}
    cfg disk 1
    edit
    shape rect
    xschem statusmsg "-"
    ukey
    check "T4 `u` gives a rectangle begun up: the shape's word, as before" [word] {Undo: in-progress shape abandoned}
}

# THE SESSION LOG. A `u` that only gave up what was begun is no `xschem undo` in the log: the
# start of the thing is not in it, so the line given again took back the edit the session kept.
# Each row: an edit that IS in the log (a wire drawn with `w`, two clicks, Escape), the thing
# begun, `u`; the lines the log gained, given again to the bench as it was saved; the two sheets.
proc logfile {} { xschem get actionlog_filename }
proc logsize {} { set f [logfile] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
proc loggained {n} {
    set fd [open [logfile]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {} ; foreach l [split $t \n] { if {[string trim $l] ne {}} { lappend o $l } } ; return $o
}
proc sheet {} {
    set w {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend w [lrange [xschem wire_coord $i] 0 3] }
    list [xschem get instances] [lsort $w] [nlines] [nshapes] [where RD]
}
proc logged_edit {} { wkey ; hover 1000 -300 ; clickat 1000 -300 ; hover 1100 -300 ; clickat 1100 -300 ; esc ; esc }
# the session, then its log's lines given again: {the sheets are the same} {an `xschem undo` among the lines} {a comment among them}
proc replayed {begin} {
    start
    set s0 [sheet] ; set n0 [logsize]
    logged_edit
    set s1 [sheet]
    eval $begin
    ukey
    set sess [sheet]
    esc ; esc
    set lines [loggained $n0]
    start
    foreach l $lines { if {[string match {xschem *} $l]} { catch {uplevel #0 $l} } }
    set rep [sheet]
    esc ; esc
    list [expr {$s1 ne $s0 && $sess eq $s1}] [expr {$rep eq $sess}] [expr {[lsearch -exact $lines {xschem undo}] >= 0}] \
        [expr {[lsearch -glob $lines {# undo:*}] >= 0}]
}
group G {
    if {[logfile] eq {}} {
        puts "skip: G rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        foreach {k what begin} {
            line    {a line}       {begin 600 -300 ; hover 650 -300}
            run0    {the line command waiting} {Lkey}
            rect    {a rectangle}  {shape rect}
            polygon {a polygon}    {shape polygon}
            arc     {an arc}       {shape arc}
            circle  {a circle}     {shape circle}
            zoom    {a zoom box}   {shape zoom}
            wire    {a wire}       {wkey ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300}
            move    {a move of RD on the pointer} {clickat 350 0 ; key 109 ; hover 450 100}
        } {
            check "G-$k an edit, $what begun, `u`: the edit is kept; the log's lines given again leave the same sheet; no `xschem undo` among them, a comment line in its place" \
                [replayed $begin] {1 1 0 1}
        }
        # a paste by its keys: the paste's start is NOT in the log, so its give-up is the comment
        # too (issue 2117, which turned this row: it pinned `xschem undo` and did not compare
        # the sheets). A paste whose start IS a line of the log keeps `xschem undo`: the rows of
        # test_thing_in_hand_given_up_by_u_2117.tcl.
        check "G-paste an edit, RD copied and pasted by the keys (the copy on the pointer), `u`: the edit is kept; the log's lines given again leave the same sheet; no `xschem undo` among them, a comment line in its place" \
            [replayed {copy_paste}] {1 1 0 1}
        # A GESTURE BEGUN FROM A MENU. The menu's pick wrote its command (`xschem line gui`) to
        # the log; given again it left a command waiting for ever (its clicks and its Escape are
        # not in the log), and the next `xschem undo` of the log only let that command go. Now a
        # pick that only begins a gesture writes no line (menu_pick_begins_gesture,
        # src/action_registry.tcl), as the key, the context menu and the toolbar write none.
        if {!$GUI} {
            puts "skip: G-menu rows -- a menu's pick needs a display"
        } else {
            proc pick {menu label} { set m [xschem get top_path].menubar.$menu ; $m invoke [$m index $label] ; update idletasks }
            # the session, then its log's lines given again: {the sheets are the same} {a line that begins a gesture among them}
            proc replayed_menu {begin after} {
                start
                set n0 [logsize]
                logged_edit
                eval $begin
                eval $after
                set sess [sheet]
                esc ; esc
                set lines [loggained $n0]
                start
                foreach l $lines { if {[string match {xschem *} $l]} { catch {uplevel #0 $l} } }
                set rep [sheet]
                esc ; esc
                list [expr {$rep eq $sess}] [llength [lsearch -all -regexp $lines {^xschem (wire|line gui|rect|move_objects)$}]]
            }
            foreach {k what begin} {
                wire  {Tools > Insert wire and a click}  {pick tools {Insert wire} ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300}
                line  {Tools > Insert line and a click}  {pick tools {Insert line} ; hover 600 -300 ; clickat 600 -300 ; hover 650 -300}
                line0 {Tools > Insert line and no click} {pick tools {Insert line}}
                rect  {Tools > Insert rect and a click}  {pick tools {Insert rect} ; hover 600 -300 ; clickat 600 -300 ; hover 700 -200}
                move  {RD clicked, Edit > Move objects}  {clickat 350 0 ; pick edit {Move objects} ; hover 450 100}
            } {
                check "G-menu-$k an edit, $what, `u` (it is given up), `u` (the edit is taken back): the log's lines given again leave the session's sheet; no line of the pick among them" \
                    [replayed_menu $begin {ukey ; ukey}] {1 0}
            }
            check "G-menu-line-drawn an edit, Tools > Insert line, two clicks (a piece), Escape, Escape, `u` (the piece goes): the replay leaves the session's sheet" \
                [replayed_menu {pick tools {Insert line} ; hover 600 -300 ; clickat 600 -300 ; point 700 -300 ; hover 700 -250 ; esc ; esc} {ukey}] {1 0}
            check "G-menu-rect-drawn an edit, Tools > Insert rect, two clicks (a rectangle), Escape, Escape, `u` (the rectangle goes): the replay leaves the session's sheet" \
                [replayed_menu {pick tools {Insert rect} ; hover 600 -300 ; clickat 600 -300 ; point 700 -200 ; hover 760 -160 ; esc ; esc} {ukey}] {1 0}
            check "G-key-line-drawn the control by the key: Shift-L, two clicks, Escape, Escape, `u`: the replay leaves the session's sheet" \
                [replayed_menu {begin 600 -300 ; point 700 -300 ; hover 700 -250 ; esc ; esc} {ukey}] {1 0}
        }
        # a real undo is still written as one
        start
        set n0 [logsize]
        logged_edit
        ukey
        check "G-real an edit, `u` with nothing in hand: the log says `xschem undo`" \
            [list [xschem get wires] [expr {[lsearch -exact [loggained $n0] {xschem undo}] >= 0}]] {3 1}
    }
}

# THE JOIN WITH THE UNDO LIST ACROSS A LOOK INTO A BLOCK (issues 2047, 2048; rows J).
# The `undo` arm of run_core() (src/scheduler.c) first gives up what is begun (this issue) and
# only then asks whether the list in the window is this sheet's (undo_park_other_level()) and
# says why an empty list is empty (undo_park_say(), issue 2048): a press that gives a line or a
# shape up says this issue's word and no sentence of issue 2048, its line in the session log is
# this issue's comment; the NEXT press says the sentence and is written `xschem undo`.
# WHICH ARM HOLDS THE ORDER: with the two calls of issues 2047 and 2048 placed before this
# issue's returns, the press that gives the line up also tells the Command window the sentence
# (rows J-1 to J-3 red, with a display and with --logdir). Without a display nothing is told
# to the Command window and this issue's word is written to the status line after the
# sentence, so the rows pass there either way: there they hold only what stands in the status
# line after each press.
#   J-1  a Delete, a look with a change saved below, Shift-L and a click, `u`, `u`
#   J-2  the same with the line command of the menu waiting for its first click (`xschem line gui`)
#   J-3  the same with a rectangle begun
#   J-4  a look that changed nothing (the list came back): `u` gives the line up, the next `u`
#        takes the Delete back
#   J-5  the run's note against a list that came back (seen red on the merged code of the two
#        items): two Deletes on the bench; in the block a run of two line pieces, the line
#        still in hand; the way up answered No: the bench's list comes back (issue 2047) with
#        the same two numbers the run noted below, and `u` took a Delete of the bench back as
#        if it were a piece of the run, the line still in hand. undo_park_back() (src/save.c)
#        starts the run's note anew when it gives a list back. SINCE ISSUE 2114 the way up
#        gives the line up when the level is left (it stayed in hand across it): on the bench
#        nothing is in hand, so the first `u` takes the last Delete back, the second the
#        first, and neither is taken for a piece of the run below.
#   J-6  the same with a wire (issue 2007's run)
set JSENT {Undo: nothing to take back after going down and up: a sheet below, or its file, was changed.}
set JBLK [file join $scratch blk.sch]
set JBLK0 [rbin $JBLK]
set JTOLD [expr {$GUI ? 1 : 0}]
set JLOG [expr {[logfile] ne {}}]
proc jdel {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc jup {} { xschem go_back ; xschem unselect_all }
proc jsaved_below {} { down x1 ; xschem wire 2000 2000 2100 2000 ; xschem save ; jup }
proc jrestore {} { set f [open $::JBLK w] ; fconfigure $f -translation binary ; puts -nonewline $f $::JBLK0 ; close $f }
# one press of `u`: {the status line} {how often the Command window was told the sentence of
# issue 2048} {with a session log: a comment line among the lines gained, an `xschem undo` among them}
proc jpress {} {
    xschem statusmsg {-}
    set ::jsaid {}
    set n0 [logsize]
    ukey
    set lg -
    if {$::JLOG} {
        set lines [loggained $n0]
        set lg [list [expr {[lsearch -glob $lines {# undo:*}] >= 0}] [expr {[lsearch -exact $lines {xschem undo}] >= 0}]]
    }
    list [word] [llength [lsearch -all -glob $::jsaid {Undo: nothing to take back*}]] $lg
}
proc jlog {comment undo} { expr {$::JLOG ? [list $comment $undo] : {-}} }
rename ciw_echo ciw_echo_join
proc ciw_echo {args} { lappend ::jsaid [lindex $args 0] ; return }
rename ask_save ask_save_join
proc ask_save {args} { incr ::jasks ; return no }
set ::jsaid {} ; set ::jasks 0
if {!$JLOG} { puts "skip: J rows, the two lines of the session log -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression" }
foreach undo {disk memory} {
    group J-$undo {
        foreach {k what begun given} [list \
            1 {Shift-L and a click}                        {begin 600 -300 ; hover 650 -300}  $LINEWORD \
            2 {the menu's line command waiting (`xschem line gui`)} {xschem line gui}          {(no word)} \
            3 {a rectangle begun}                          {shape rect}                       {Undo: in-progress shape abandoned}] {
            cfg $undo 1
            jdel V1
            jsaved_below
            eval $begun
            set held [expr {[lining] || [waiting] || [shaping]}]
            set p1 [jpress]
            # issue 2206 (its last pass): a command that only waits is given up with no word
            # (row 2 held the line's word): any status line that is no `Undo:` sentence
            if {$given eq {(no word)} && ![string match {Undo:*} [lindex $p1 0]]} { set p1 [lreplace $p1 0 0 {(no word)}] }
            set s1 [list [expr {[lining] || [waiting] || [shaping]}] [has V1]]
            set p2 [jpress]
            check "J-$undo-$k a Delete, a look with a change saved below, $what, `u`: it is given up (a thing begun with its own word, a command that only waits with none), nothing of issue 2048 is said, the log has the comment; `u` again: the sentence of issue 2048, the log has `xschem undo`; the Delete stays" \
                [list $held $p1 $s1 $p2 [has V1]] \
                [list 1 [list $given 0 [jlog 1 0]] {0 0} [list $JSENT $JTOLD [jlog 0 1]] 0]
            esc ; esc
            jrestore
        }
        cfg $undo 1
        jdel V1
        down x1 ; jup
        begin 600 -300 ; hover 650 -300
        set p1 [jpress]
        set s1 [list [lining] [has V1]]
        set p2 [jpress]
        check "J-$undo-4 a Delete, a look that changed nothing (the list came back), Shift-L and a click, `u`: the line is given up, the Delete stays; `u` again takes the Delete back and says nothing of issue 2048" \
            [list [lindex $p1 0] [lindex $p1 1] $s1 [expr {[lindex $p2 0] eq $JSENT}] [lindex $p2 1] [has V1]] [list $LINEWORD 0 {0 0} 0 0 1]
        esc ; esc

        foreach {k what run inhand} {
            5 {a run of two line pieces, the line still in hand} {begin 300 300 ; point 400 300 ; point 400 400 ; hover 400 450} 4
            6 {a run of two wire pieces, the wire still in hand} {wkey ; hover 300 300 ; clickat 300 300 ; point 400 300 ; point 400 400 ; hover 400 450} 1
        } {
            cfg $undo 1
            jdel V1 ; jdel RD
            down x1
            xschem zoom_full ; update idletasks
            eval $run
            set below [list [at] [bit $inhand] [xschem get modified]]
            set ::jasks 0
            jup
            set back [list [at] $::jasks [bit $inhand] [has V1] [has RD]]
            ukey
            set u1 [list [bit $inhand] [has V1] [has RD]]
            ukey
            set u2 [list [bit $inhand] [has V1] [has RD]]
            check "J-$undo-$k two Deletes on the bench; in the block $what; the way up answered No (the bench's list comes back, issue 2047) gives what is in hand up (issue 2114); `u` takes the last Delete of the bench back, `u` again the first: the list is the bench's own, read as it is" \
                [list $below $back $u1 $u2] [list [list {1 blk.sch} 1 1] [list {0 tb.sch} 1 0 0 0] {0 0 1} {0 1 1}]
            esc ; esc
        }
    }
}
rename ask_save {} ; rename ask_save_join ask_save
rename ciw_echo {} ; rename ciw_echo_join ciw_echo
catch {xschem undo_type disk}
xschem set_modify 0
finish
