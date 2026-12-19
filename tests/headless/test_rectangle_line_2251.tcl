# test_rectangle_line_2251.tcl -- issue 2251: a selection rectangle writes its line into the
# session log, and `xschem select_inside` has the words that line needs
# (doc/claude/issues/2251-*.md).
#
# A rectangle dragged over the sheet wrote nothing into the log, so the log given again ended
# with other objects selected than the session, and the next key acted on them. The line is
# `xschem select_inside x1 y1 x2 y2 [0] [replace] [touch] [stretch|nostretch]`, written at the
# release when the rectangle took or let go something, and proved against the session's end
# before it is written; Escape that lets the selection go (`escape_deselects` on) writes
# `xschem unselect_all`.
#
#   K*  every arm: the command's words (`replace`, `touch`, `stretch`, `nostretch`, `0`), and
#       the command without them is what it was (it adds)
#   L*  the rectangle's line and the log given again: in this xschem on the bench as saved and
#       in a FRESH xschem (another process), with one key further on in both (the Delete key,
#       the key `m` and a click): the plain rectangle, to the right and to the left, with
#       Shift, with Alt, with Ctrl on the empty sheet (it takes nothing and lets go), dragged
#       out and back, given up by Escape, on a read-only sheet, one level down in a block
#   Lc  two of them under the classic selection look
#   Ls  the settings a rectangle reads (`incremental_select`, `select_touch`, `enable_stretch`)
#       changed in the session alone: the line says what was done, the replay reads none of
#       them; and a rectangle of a few pixels
#   Lx  the limit, pinned as measured: an end taken by a step of a way that is no one shape
#   Lt  the way of the rectangle: Ctrl let go before the button
#       and its mirror with `enable_stretch` on; what the Command window is SHOWN for a
#       rectangle dragged out and back, and for a way that is no one shape
#   Lg  a polygon's points taken on the way
#   Lp  a pin selected before the rectangle
#   F*  a drag begun on an object with Ctrl held, with something selected, in three profiles
#       (the crosshair's, the Cadence keys without it, the stock keys and mouse)
#   E*  Escape with `escape_deselects` on
#
# Rows L, F and E read the session log: they run with --logdir (run_suites.sh --logdir, and the
# display lane of the full regression). Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R14-B-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name rectangle_line_2251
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

# the names of the devices selected, and the wires selected, of a state
proc seldevs {st} { set o {} ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {inst}} { lappend o [lindex $s 1] } } ; lsort $o }
proc selwires {st} { set o {} ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {wire}} { lappend o [lindex $s 1] } } ; lsort $o }
proc gone {st nm} { expr {[lsearch [pl_names $st] $nm] < 0} }
# the rectangle's line among the lines of a case: the last `xschem select_inside` line
proc rectline {lines} { set o {} ; foreach l $lines { if {[string match {xschem select_inside *} $l]} { set o $l } } ; return $o }
set DEL {pl_hover 275 70 ; pl_key 65535}
set MOVE {pl_hover 275 70 ; pl_key 109 ; pl_hover 275 120 ; pl_hover 275 170 ; pl_click 275 170}
set VCOL {V1 l1 l2}                                   ;# what a rectangle round V1's column holds
set VW {{0 -100 0 -30} {0 30 0 100}}                  ;# and its two wires
# The steps after an END of a wire was picked (rows L12 and L19), each carried out in the session and
# in every fresh xschem: the key `m` with the pointer taken 40 up and a click, and what a script
# reads of that move kept; Shift-M (the move that leaves the wires) the same way; then R1 selected
# where the first move was read as refused, so that the state a fresh xschem prints shows it.
set END_STEPS [list \
    {set ::fluid_last_move_net_change -1 ; pl_hover 275 70 ; pl_key 109 ; pl_hover 275 50 ; pl_hover 275 30 ; pl_click 275 30 ; set ::refused_2251 [expr {$::fluid_last_move_net_change == 1}]} \
    {pl_hover 275 70 ; pl_key 77 1 ; pl_hover 275 50 ; pl_hover 275 30 ; pl_click 275 30} \
    {xschem unselect_all ; if {$::refused_2251} { xschem select instance [pl_idx R1] }}]

# what the Command window is told: every line handed to ciw_echo is noted and handed on; `told`
# carries the steps of a case out and keeps apart what was told while they ran
set ::shown {} ; set ::shown_steps {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2251
    proc ciw_echo {line {tag {}}} { lappend ::shown $line ; catch {ciw_echo_2251 $line $tag} ; return }
}
proc told {steps} { set ::shown {} ; uplevel #0 $steps ; update idletasks ; set ::shown_steps $::shown }
proc shown_of {pat} { set n 0 ; foreach l $::shown_steps { if {[string match $pat $l]} { incr n } } ; return $n }
proc lines_of {lines pat} { set n 0 ; foreach l $lines { if {[string match $pat $l]} { incr n } } ; return $n }
# 1 when the replay in this xschem and the ones in the fresh xschems ended where the session
# ended (the helper's `same` without the further steps)
proc same_end {r} {
    set sess [dict get $r sess]
    if {[dict get $r raised] || $sess ne [dict get $r inproc]} { return 0 }
    foreach c [dict get $r children] { lassign $c ran clean end ; if {!$ran || $clean != 1 || $sess ne $end} { return 0 } }
    return 1
}
# a rectangle round R1 and the lower END of the wire above it with Ctrl held, Ctrl let go
# BEFORE the button (the motions with Ctrl, the release without)
proc g_ctrlrel {} {
    pl_hover 150 -60 4 ; lassign [pl_scr 150 -60] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 4
    foreach {x y} {170 -40 210 0 250 60 250 60} { lassign [pl_scr $x $y] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 260 }
    xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
}
# the other way round: Ctrl pressed only for the release
proc g_ctrllate {} {
    pl_hover 150 -60 ; lassign [pl_scr 150 -60] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    foreach {x y} {170 -40 210 0 250 60 250 60} { lassign [pl_scr $x $y] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256 }
    xschem callback .drw 5 $px $py 0 1 0 260 ; update idletasks
}
# Escape in the middle of a plain rectangle, and the button let go at once
proc g_escend {} {
    pl_hover 150 -130 ; lassign [pl_scr 150 -130] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
    foreach {x y} {170 -90 210 -40 250 60} { lassign [pl_scr $x $y] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256 }
    xschem callback .drw 2 $px $py 65307 0 0 256 ; update idletasks
    xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
}

# ── every arm: the command's words ──────────────────────────────────────────────────
group K {
    begin $PL_USER
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside -60 -130 60 130
    set a [pl_state]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside -60 -130 60 130 1
    set b [pl_state]
    check "B2251-K1 a control, the command as it always was: with R1 selected, `xschem select_inside -60 -130 60 130` (the four figures alone, and with a word it does not know behind them) ADDS what the area holds: V1, its two labels and its two wires beside R1" \
        [list [seldevs $a] [selwires $a] [seldevs $b] [selwires $b]] [list {R1 V1 l1 l2} $VW {R1 V1 l1 l2} $VW]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside -60 -130 60 130 replace
    set a [pl_state]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside 250 60 300 110 replace
    set b [pl_state]
    check "B2251-K2 `replace`: with R1 selected, `xschem select_inside -60 -130 60 130 replace` ends with V1's column selected and R1 let go; over an area that holds nothing it lets R1 go and takes nothing" \
        [list [seldevs $a] [selwires $a] [dict get $b sel] [xschem get lastsel]] [list $VCOL $VW {} 0]
    xschem unselect_all ; xschem select_inside -60 -130 260 130
    xschem select_inside -60 -130 60 130 0
    set a [pl_state]
    check "B2251-K3 `0` (as it always was): what the area holds is taken off the selection: V1's and R1's columns selected, `xschem select_inside -60 -130 60 130 0`: R1's column stays, V1's is let go" \
        [list [seldevs $a] [selwires $a]] {{R1 l3 l4} {{200 -100 200 -30}}}
    xschem unselect_all
    xschem select_inside -10 -70 10 -50
    set a [pl_sel]
    xschem select_inside -10 -70 10 -50 touch
    set b [pl_sel]
    xschem select_inside -10 -70 10 -50 0 touch
    set c [pl_sel]
    check "B2251-K4 `touch`: an area laid ACROSS the wire above V1 holds nothing (the plain command selects nothing); with `touch` the wire it crosses is taken, and with `0 touch` it is let go again" \
        [list $a $b $c] {{} {{wire {0 -100 0 -30}}} {}}
    # stretch: the lower end of the wire above V1 lies inside the area, the wire does not
    set got {}
    foreach {setting word} {0 stretch 1 nostretch 0 {} 1 {}} {
        begin $PL_STOCK ; set ::enable_stretch $setting
        xschem unselect_all
        xschem select_inside -30 -50 30 -25 replace {*}$word
        set n [llength [pl_sel]]
        if {$n} { xschem move_objects 40 0 }
        lappend got [list $setting $word $n [lsearch -exact [pl_wires] {0 -100 40 -30}]]
        xschem set_modify 0
    }
    set ::enable_stretch 0
    check "B2251-K5 `stretch` and `nostretch` decide whatever the setting `enable_stretch` says (the stock profile, where a stretched end stays a straight wire): an area that holds only the lower END of the wire above V1 takes that end with `stretch` (a move of 40 to the right then stretches the wire to (40,-30)) and nothing with `nostretch`; without either word the setting decides, as it always did" \
        [list [lindex $got 0 2] [expr {[lindex $got 0 3] >= 0}] [lindex $got 1 2] [lindex $got 2 2] [lindex $got 3 2] [expr {[lindex $got 3 3] >= 0}]] {1 1 0 0 1 1}
    begin $PL_USER
    set rc [catch {xschem select_inside 0 0 10} err]
    check "B2251-K6 the command with too few figures is refused as it was, and its usage sentence names the words it has now" [list $rc $err] {1 {xschem select_inside: usage: select_inside x1 y1 x2 y2 [0] [replace] [touch] [stretch|nostretch]}}
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside -60 -130 60 130 touch 0
    set a [seldevs [pl_state]]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside -60 -130 60 130 REPLACE
    set b [seldevs [pl_state]]
    xschem unselect_all ; xschem select instance [pl_idx R1]
    xschem select_inside -60 -130 60 130 -replace
    set c [seldevs [pl_state]]
    check "B2251-K7 what the command's page says of the words: `0` unselects only as the FIRST word behind the area (`touch 0` selects what the area touches); `REPLACE` and `-replace` are no words of the command: it adds, R1 stays selected" \
        [list $a $b $c] {{R1 V1 l1 l2} {R1 V1 l1 l2} {R1 V1 l1 l2}}
}

if {[logfile] eq {}} {
    puts "skip: B2251-L B2251-F B2251-E rows -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    group L {
        # the card's case: another device selected, a rectangle round V1's column, the Delete key
        foreach {tag prof what} [list L1 $PL_USER {the Cadence keys} L2 $PL_STOCK {the stock keys and mouse} L3 "$PL_USER ; set ::draw_crosshair 1" {the crosshair standing for the pointer}] {
            set r [session $prof {pl_click 200 0 ; pl_drag -60 -130 60 130} [list $DEL {pl_key 117}]]
            set ::draw_crosshair 0
            lassign [parts $r] lines sess further
            check "B2251-$tag ($what) R1 clicked, then a rectangle dragged round V1's column, then the Delete key: the session ends the rectangle with V1, its two labels and its two wires selected (R1 let go) and the Delete key deletes those five and leaves R1; the rectangle's line is `xschem select_inside <the four figures> replace nostretch`; the log given again in this xschem and in a fresh one ends as the session, the Delete key deletes the same five there, and `u` gives them back" \
                [list [same $r] [seldevs $sess] [selwires $sess] [string match {xschem select_inside * replace nostretch} [lindex $lines end]] \
                      [expr {[gone [lindex $further 0] V1] && [gone [lindex $further 0] l1] && [gone [lindex $further 0] l2] && ![gone [lindex $further 0] R1]}] \
                      [dict get [lindex $further 0] wires] [expr {![gone [lindex $further 1] V1]}]] \
                [list 1 $VCOL $VW 1 1 {{200 -100 200 -30}} 1]
            if {![same $r]} { puts "FAIL-why: [why $r]" }
        }
        set zprocs {proc zin {n} { for {set i 0} {$i < $n} {incr i} { xschem zoom_in } } ; proc zout {n} { for {set i 0} {$i < $n} {incr i} { xschem zoom_out } }}
        set r [session "$zprocs ; $PL_USER" {pl_click 200 0 ; pl_drag -60 -130 60 130} [list $MOVE] [list {zin 5} {zout 3}]]
        lassign [parts $r] lines sess further
        check "B2251-L4 the same rectangle given again in fresh xschems zoomed in 5 steps and out 3 (the objects are found by the sheet's coordinates), then the key `m`, the pointer taken 100 down, a click: V1 and its wires go 100 down in the session and in both replays, R1 stays" \
            [list [same $r] [pl_place [lindex $further 0] V1] [pl_place [lindex $further 0] R1]] {1 {0 100} {200 0}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_drag 60 60 -60 -60} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2251-L5 a rectangle dragged to the LEFT across V1 (it holds nothing whole): with `select_touch` on it takes what it touches, V1 and its two wires; the line ends with `replace touch`; the replays end as the session and the Delete key deletes V1 and both wires in both" \
            [list [same $r] [seldevs $sess] [selwires $sess] [string match {xschem select_inside * replace touch} [lindex $lines end]] \
                  [gone [lindex $further 0] V1] [dict get [lindex $further 0] wires]] \
            [list 1 V1 $VW 1 1 {{200 -100 200 -30}}]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        set r [session $PL_USER {pl_click 200 0 ; pl_drag 300 -60 400 60 1} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2251-L6 R1 clicked, then a rectangle round RD with Shift held: it adds; the line has no `replace`; the replays end as the session (R1 and RD's column selected) and the Delete key deletes R1 and RD in both" \
            [list [same $r] [seldevs $sess] [regexp { replace} [lindex $lines end]] [string match {xschem select_inside * nostretch} [lindex $lines end]] \
                  [expr {[gone [lindex $further 0] R1] && [gone [lindex $further 0] RD] && ![gone [lindex $further 0] V1]}]] \
            {1 {R1 RD l10 l9} 0 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        foreach {tag prof} [list L7u $PL_USER L7s $PL_STOCK] {
            set r [session $prof {pl_click 200 0 ; pl_drag 150 -50 250 50 8} [list $DEL]]
            lassign [parts $r] lines sess further
            check "B2251-$tag R1 clicked, then a rectangle round R1 with Alt held: R1 is let go; the line is `xschem select_inside <the four figures> 0`; the replays end with nothing selected and the Delete key deletes nothing in both" \
                [list [same $r] [dict get $sess sel] [regexp {^xschem select_inside \S+ \S+ \S+ \S+ 0$} [lindex $lines end]] [llength [pl_names [lindex $further 0]]]] {1 {} 1 12}
            if {![same $r]} { puts "FAIL-why: [why $r]" }
        }
        foreach {tag prof} [list L8u $PL_USER L8s $PL_STOCK] {
            set r [session $prof {pl_click 200 0 ; pl_drag 250 60 300 110 4} [list $DEL]]
            lassign [parts $r] lines sess further
            check "B2251-$tag A RECTANGLE THAT TAKES NOTHING AND LETS THE SELECTION GO WRITES ITS LINE: R1 clicked, then a rectangle on the empty sheet with Ctrl held: R1 is let go; two lines, the second `xschem select_inside ... replace stretch` (Ctrl turns the stretch setting round); the replays end with nothing selected and the Delete key deletes nothing in both" \
                [list [same $r] [dict get $sess sel] [llength $lines] [string match {xschem select_inside * replace stretch} [lindex $lines end]] [llength [pl_names [lindex $further 0]]]] {1 {} 2 1 12}
            if {![same $r]} { puts "FAIL-why: [why $r]" }
        }
        set r [session $PL_USER {pl_drag 250 60 300 110}]
        lassign [parts $r] lines sess
        set r2 [session $PL_USER {pl_click 200 0 ; pl_drag 250 60 300 110}]
        check "B2251-L9 controls: a rectangle on the empty sheet with nothing selected writes no line at all; with R1 selected the plain press there writes `xschem unselect_all` (as before) and the rectangle, which took nothing more and let nothing more go, adds no line" \
            [list $lines [same $r] [lrange [dict get $r2 lines] 1 end] [same $r2]] {{} 1 {{xschem unselect_all}} 1}

        # dragged out over R1's column and back: with `incremental_select` it keeps what it held
        set r [session $PL_USER {told {pl_drag_via {{-60 -130} {260 130} {60 130}}}} [list $DEL]]
        lassign [parts $r] lines sess further
        set L10lines $lines
        set extra 0 ; foreach l $lines { if {[regexp {^xschem select (instance|wire) \d+} $l]} { incr extra } }
        check "B2251-L10 a rectangle dragged out over V1's and R1's columns and back to V1's alone keeps R1's column selected (`incremental_select`): its last shape does not give that end and the LARGEST shape of its way does, so the log holds ONE line, that shape's (`... replace nostretch`), and no object is named after it; the Command window is shown that one line and no `xschem select <kind> <n>`; the replays end as the session and the Delete key deletes both columns in both" \
            [list [same $r] [seldevs $sess] [string match {xschem select_inside * replace nostretch} [rectline $lines]] [llength $lines] $extra \
                  [shown_of {xschem select_inside *}] [shown_of {xschem select *}] [shown_of {# a selection rectangle*}] \
                  [expr {[gone [lindex $further 0] V1] && [gone [lindex $further 0] R1]}] [dict get [lindex $further 0] wires]] \
            {1 {R1 V1 l1 l2 l3 l4} 1 1 0 1 0 0 1 {}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # the stock profile: a Shift press on V1 takes it, the Shift rectangle begun there takes it off again
        set r [session $PL_STOCK {pl_click 200 0 ; told {pl_drag 0 0 100 60 1}} [list $DEL]]
        lassign [parts $r] lines sess further
        set L11lines $lines
        check "B2251-L11 the stock profile, R1 clicked, then a rectangle begun ON V1 with Shift held and dragged over the empty sheet: the press takes V1 beside R1 and the rectangle takes V1 off again; no one line gives that end, so the FILE holds the rectangle's line and `xschem select instance <n of V1> clear` behind it, and the Command window is shown neither: it is shown ONE line that says how many objects are selected after the rectangle and how many lines of the file say which; the replays end with R1 alone selected and the Delete key deletes R1 alone in both" \
            [list [same $r] [seldevs $sess] [string match {xschem select_inside * nostretch} [lindex $lines end-2]] [lindex $lines end-1] [lindex $lines end] \
                  [shown_of {xschem select_inside *}] [shown_of {xschem select instance * clear}] [shown_of {# a selection rectangle*}] \
                  [expr {[gone [lindex $further 0] R1] && ![gone [lindex $further 0] V1]}]] \
            [list 1 R1 1 "xschem select instance [pl_idx V1] clear" {# a selection rectangle: 1 object(s) selected after it; 2 line(s) in the file of the session log say which} 0 0 1 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # Ctrl held: the END of the wire above V1 lies inside, the wire does not: a stretch.
        # The end stands on V1's pin. The key `m` takes the wires along, and 40 up it would leave the
        # pin with no wire: since issue 2352 that move is refused, the sheet as before it. The move that
        # leaves the wires (Shift-M with these keys, the Edit menu's `Move objects`) takes the end away.
        # A fresh xschem prints no variable, so the third step shows what a script reads there: it
        # selects R1 where `fluid_last_move_net_change` was 1 after the key `m`.
        set r [session $PL_USER {pl_drag -30 -50 30 -25 4} $END_STEPS]
        lassign [parts $r] lines sess further
        check "B2251-L12 a rectangle with Ctrl held round the lower END of the wire above V1: the end is taken for a stretch; the line ends with `replace stretch`; then the key `m`, the pointer taken 40 up, a click: REFUSED (V1's pin would be left with no wire): the wires are what they were and a script reads `fluid_last_move_net_change` 1; then Shift-M, the move that leaves the wires, the pointer taken 40 up, a click: the wires are not what they were (the end was moved to 0,-70) and V1 stays; all of it in the session and after the replays alike" \
            [list [same $r] [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines end]] \
                  [expr {[dict get [lindex $further 0] wires] eq [dict get $sess wires]}] [seldevs [lindex $further 2]] \
                  [expr {[dict get [lindex $further 1] wires] ne [dict get $sess wires]}] [expr {{0 -100 0 -70} in [dict get [lindex $further 1] wires]}] [pl_place [lindex $further 1] V1]] \
            {1 {{0 -100 0 -30}} 1 1 R1 1 1 {0 0}}
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # given up by Escape before the release
        set r [session $PL_USER {
            pl_click 200 0
            pl_hover -60 -130 ; lassign [pl_scr -60 -130] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
            foreach f {0.25 0.5 0.75 1.0} { lassign [pl_scr [expr {-60 + 120 * $f}] [expr {-130 + 260 * $f}]] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256 }
            lassign [pl_scr 62 132] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
            pl_key 65307 256
            xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
        }]
        lassign [parts $r] lines sess
        set named 0 ; foreach l $lines { if {[regexp {^xschem select (instance|wire) \d+} $l]} { incr named } }
        check "B2251-L13 a rectangle round V1's column given up by Escape before the release (`escape_deselects` off): what it had taken until then stays selected in the session (V1, its two labels, its two wires), and the log holds ONE line for it, the shape of its last step (`... replace nostretch`), and names no object; the replays end with the same five selected. (No key further on: Escape with that setting off leaves the selection shown and takes the window's `selection` bit off, an older thing the receipt reports.)" \
            [list [same $r] [seldevs $sess] [selwires $sess] $named [string match {xschem select_inside * replace nostretch} [lindex $lines end]]] \
            [list 1 $VCOL $VW 0 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # the same rectangle given up by Escape with the button still held, and then the Delete key
        # (where issues 2251 and 2285 meet: after Escape what is shown selected is selected for
        # the Delete key too, and the rectangle's one line makes a replay select what the session
        # had selected): the session loses V1's column and the replay of its log loses the same
        set r [session $PL_USER {
            pl_click 200 0
            pl_hover -60 -130 ; lassign [pl_scr -60 -130] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0
            foreach f {0.25 0.5 0.75 1.0} { lassign [pl_scr [expr {-60 + 120 * $f}] [expr {-130 + 260 * $f}]] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256 }
            lassign [pl_scr 62 132] px py ; set ::PL_LAST [list $px $py] ; xschem callback .drw 6 $px $py 0 0 0 256
            pl_key 65307 256
            pl_key 65535 256
            xschem callback .drw 5 $px $py 0 1 0 256 ; update idletasks
        }]
        lassign [parts $r] lines sess
        check "B2251-L13d the same rectangle given up by Escape with the button still held, then the Delete key: the session loses V1 and its two labels, and the replay of its log ends as the session did (issues 2251 and 2285 together)" \
            [list [same $r] [gone $sess V1] [gone $sess l1] [gone $sess l2]] \
            [list 1 1 1 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # a read-only sheet: no drag of an object is armed, a drag is a rectangle
        set r [session "$PL_USER ; xschem set readonly 1" {pl_click 200 0 ; pl_drag -60 -130 60 130}]
        lassign [parts $r] lines sess
        check "B2251-L14 a read-only sheet: R1 clicked, a rectangle round V1's column: the rectangle's line is written there too, and the replays end as the session (V1's column selected, R1 let go)" \
            [list [same $r] [seldevs $sess] [string match {xschem select_inside * replace nostretch} [lindex $lines end]]] [list 1 $VCOL 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }

        # one level down in a block (blk: R1 at (100,0), a wire above and below it, two pins)
        set BLK "xschem unselect_all ; xschem select instance \[pl_idx x1\] ; xschem descend ; xschem unselect_all ; xschem zoom_full"
        set r [session "$PL_USER ; $BLK" {pl_click 100 -60 ; pl_drag 40 -40 160 40} [list {pl_hover 180 0 ; pl_key 65535}]]
        lassign [parts $r] lines sess further
        check "B2251-L15 one level down in a block: the wire above R1 clicked, then a rectangle round R1: R1 is selected and the wire let go; the rectangle's line is written; the replays (one level down too) end as the session, and the Delete key deletes R1 and leaves both wires in both" \
            [list [same $r] [seldevs $sess] [selwires $sess] [string match {xschem select_inside * replace nostretch} [lindex $lines end]] \
                  [gone [lindex $further 0] R1] [llength [dict get [lindex $further 0] wires]]] {1 R1 {} 1 1 2}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # the classic selection look paints each mark as it is set: the proof of the line marks and
    # unmarks on the way, and the sheet is painted anew where a trial differed (rect_line_end())
    group Lc {
        set CL {set ::selection_style classic ; catch {xschem build_colors}}
        set r [session "$PL_USER ; $CL" {pl_drag_via {{-60 -130} {260 130} {60 130}}} [list $DEL]]
        set r2 [session "$PL_STOCK ; $CL" {pl_click 200 0 ; pl_drag 0 0 100 60 1} [list $DEL]]
        set ::selection_style brightbox ; catch {xschem build_colors} ; xschem redraw
        check "B2251-L16 the same two rectangles under the classic selection look (dragged out and back; the stock Shift rectangle begun on V1): the lines are those of rows L10 and L11, word for word, and the replays end as the session with the Delete key after them" \
            [list [same $r] [expr {[dict get $r lines] eq $L10lines}] [same $r2] [expr {[dict get $r2 lines] eq $L11lines}]] {1 1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        if {![same $r2]} { puts "FAIL-why: [why $r2]" }
    }

    # the line says what the rectangle did, so the replay does not read the settings the
    # session's rectangle read: the settings are changed IN THE STEPS (the session alone has
    # them; the fresh xschem replays under the settings as shipped)
    group Ls {
        set r [session $PL_USER {set ::incremental_select 0 ; set ::select_touch 0 ; pl_drag_via {{-60 -130} {260 130} {60 130}} ; set ::incremental_select 1 ; set ::select_touch 1} [list $DEL]]
        set ::incremental_select 1 ; set ::select_touch 1
        lassign [parts $r] lines sess further
        check "B2251-L17 with `incremental_select` off in the session, a rectangle dragged out over two columns and back to V1's keeps V1's column alone: ONE line (`... replace nostretch`), no object named after it; the fresh xschem, which has the setting on, ends as the session, and the Delete key deletes V1's column alone in both" \
            [list [same $r] [seldevs $sess] [expr {[string match {xschem select_inside * replace nostretch} [lindex $lines 0]]}] [llength $lines] [expr {[gone [lindex $further 0] V1] && ![gone [lindex $further 0] R1]}]] \
            [list 1 $VCOL 1 1 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {set ::select_touch 0 ; pl_click 200 0 ; pl_drag 60 130 -60 -130 4 ; set ::select_touch 1} [list $DEL]]
        set ::select_touch 1
        lassign [parts $r] lines sess further
        check "B2251-L18 with `select_touch` off in the session, R1 clicked, a rectangle dragged to the LEFT round V1's column with Ctrl held: it takes what it HOLDS (the line has no `touch`; Ctrl turned the stretch round: `replace stretch`); the fresh xschem, which has the setting on, ends as the session (V1's column, R1 let go), and the Delete key deletes the same in both" \
            [list [same $r] [seldevs $sess] [string match {xschem select_inside * replace stretch} [lindex $lines end]] [expr {[gone [lindex $further 0] V1] && ![gone [lindex $further 0] R1]}]] \
            [list 1 $VCOL 1 1]
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {set ::enable_stretch 1 ; pl_drag -30 -50 30 -25 ; set ::enable_stretch 0} $END_STEPS]
        set ::enable_stretch 0
        lassign [parts $r] lines sess further
        check "B2251-L19 with `enable_stretch` on in the session, a plain rectangle round the lower END of the wire above V1 takes the end for a stretch: the line says `replace stretch`; the fresh xschem, which has the setting off, takes the same end: the key `m` with the pointer taken 40 up is REFUSED alike in both (the wires are what they were, a script reads `fluid_last_move_net_change` 1), and Shift-M, the move that leaves the wires, with the pointer taken 40 up changes the wires alike in both (the end at 0,-70)" \
            [list [same $r] [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines end]] \
                  [expr {[dict get [lindex $further 0] wires] eq [dict get $sess wires]}] [seldevs [lindex $further 2]] \
                  [expr {[dict get [lindex $further 1] wires] ne [dict get $sess wires]}] [expr {{0 -100 0 -70} in [dict get [lindex $further 1] wires]}]] \
            {1 {{0 -100 0 -30}} 1 1 R1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        # a rectangle of a few pixels lets nothing go and takes nothing: no line
        set r [session $PL_USER {
            pl_click 200 0
            lassign [pl_scr 270 80] sx sy ; set ::PL_LAST [list $sx $sy]
            xschem callback .drw 6 $sx $sy 0 0 0 4 ; xschem callback .drw 4 $sx $sy 0 1 0 4
            foreach d {2 4 6} { xschem callback .drw 6 [expr {$sx + $d}] [expr {$sy + $d}] 0 0 0 260 }
            xschem callback .drw 5 [expr {$sx + 6}] [expr {$sy + 6}] 0 1 0 260 ; update idletasks
        } [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2251-L20 R1 clicked, then a rectangle of six pixels on the empty sheet with Ctrl held (too small to let anything go): R1 stays selected, the log holds no `xschem select_inside` line, the replays end as the session, and the Delete key deletes R1 in both" \
            [list [same $r] [seldevs $sess] [rectline $lines] [gone [lindex $further 0] R1]] {1 R1 {} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # AN END TAKEN FOR A STRETCH ON THE WAY, OUTSIDE THE LAST SHAPE: the largest shape of the way
    # takes it. THE LIMIT THAT IS LEFT, MEASURED: a way that is no one shape, where a
    # step took an end that neither the last shape nor the largest takes as an END (the largest
    # holds the whole wire). No command names an end, so the file says it in one comment line
    # and the replay has that wire unselected (doc/claude/issues/2251-*.md, Limits).
    group Lx {
        set r [session $PL_USER {told {pl_drag_via {{-30 -50} {30 -25} {-10 -25}} 4}} [list {xschem move_objects 40 0}]]
        lassign [parts $r] lines sess further
        check "B2251-L22 a rectangle with Ctrl held dragged out over the lower END of the wire above V1 and back so that its last shape no longer holds that end: the session keeps the end taken for a stretch; the log holds ONE line, the largest shape of the way with `replace stretch`, and no comment; the replays end as the session, and a move by 40 takes the end along in both" \
            [list [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines 0]] [llength $lines] [same $r] \
                  [expr {[lsearch -exact [dict get [lindex $further 0] wires] {0 -100 40 -30}] >= 0 || [dict get [lindex $further 0] wires] ne [dict get $sess wires]}]] \
            {{{0 -100 0 -30}} 1 1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {told {pl_drag_via {{-30 -50} {30 -25} {-10 -120}} 4}}]
        lassign [parts $r] lines sess
        check "B2251-L22b the limit that is left, pinned as measured: a rectangle with Ctrl held dragged out over the lower END of the wire above V1 and then UP beside the wire (a way that is no one shape: its largest shape holds the whole wire, no step did): the session keeps the END taken for a stretch; the file holds the rectangle's line and one comment line that says so (`# 1 object(s) of the selection rectangle keep one end or some points ...`); the Command window is shown ONE line, which says it too; the replays end with nothing selected, NOT as the session" \
            [list [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines 0]] \
                  [string match {# 1 object(s) of the selection rectangle keep one end or some points taken for a stretch where the line(s) above take the whole object, another end or nothing: no line of the log names an end or a point} [lindex $lines 1]] \
                  [string match {# a selection rectangle: 1 object(s) selected after it; 2 line(s) in the file of the session log say which, and 1 of them keep an end or points no line names} [lindex $lines end]] \
                  [llength $lines] [shown_of {xschem select_inside *}] [shown_of {# *}] [same $r] [dict get [dict get $r inproc] sel]] \
            {{{0 -100 0 -30}} 1 1 1 3 0 1 0 {}}
    }

    # THE WAY OF THE RECTANGLE: the stretch of the steps, and what the Command window is shown.
    group Lt {
        foreach {tag prof what} [list L23u $PL_USER {the Cadence keys} L23s $PL_STOCK {the stock keys and mouse}] {
            set r [session $prof {told {g_ctrlrel}} [list {xschem move_objects 10 10}]]
            lassign [parts $r] lines sess further
            # the stock profile: the move's own wires are drawn otherwise with a display than
            # without one (a thing of that profile's move, not of the selection), so there the
            # ends are compared and that the wire's end went along in both
            set there [dict get [lindex [lindex [dict get $r child] 3] 0] wires]
            set ok [expr {$tag eq {L23u} ? [same $r] : [same_end $r]}]
            check "B2251-$tag ($what) a rectangle dragged with Ctrl held round R1 and the lower END of the wire above it, Ctrl let go a moment BEFORE the button: the session keeps the END taken for a stretch; the line says `replace stretch` (the word of the steps: with the release's word, `nostretch`, the replay lost the end), ONE line and no comment; the replays end as the session and a move by 10 10 takes the wire's end along in the session and in the fresh xschem" \
                [list $ok [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines end]] [llength $lines] [lines_of $lines {#*}] \
                      [expr {[dict get [lindex $further 0] wires] ne [dict get $sess wires]}] [expr {$there ne [dict get $sess wires]}]] \
                {1 {{200 -100 200 -30}} 1 1 0 1 1}
            if {!$ok} { puts "FAIL-why: [why $r]" }
        }
        set r [session $PL_USER {set ::enable_stretch 1 ; told {g_ctrllate} ; set ::enable_stretch 0} [list {xschem move_objects 10 10}]]
        set ::enable_stretch 0
        lassign [parts $r] lines sess further
        check "B2251-L24 the mirror, with `enable_stretch` on in the session: a plain rectangle round R1 and the wire's END, Ctrl pressed only for the release: the steps took the END, the release's word is `nostretch`; the line says `replace stretch`, ONE line; the replays (the setting off there) end as the session and a move takes the end along in both" \
            [list [same $r] [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines end]] [llength $lines] \
                  [expr {[dict get [lindex $further 0] wires] ne [dict get $sess wires]}]] \
            {1 {{200 -100 200 -30}} 1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {set ::enable_stretch 1 ; told {g_escend} ; set ::enable_stretch 0}]
        set ::enable_stretch 0
        lassign [parts $r] lines sess
        check "B2251-L25 with `enable_stretch` on in the session, a plain rectangle given up by Escape when its steps had taken the upper END of the wire above R1: the log holds ONE line, the shape of the last step with `replace stretch`, and no comment; the replays end as the session (the END taken)" \
            [list [same $r] [selwires $sess] [string match {xschem select_inside * replace stretch} [lindex $lines end]] [llength $lines]] \
            {1 {{200 -100 200 -30}} 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        # a way that is no one shape: out to the right over the two upper wires, then down V1's column
        set r [session $PL_USER {told {pl_drag_via {{-60 -130} {260 -20} {60 130}}}} [list $DEL]]
        lassign [parts $r] lines sess further
        set named [lines_of $lines {xschem select *}]
        check "B2251-L26 a way that is no one shape (out to the right over the wires above V1 and R1, then down round V1's column): no one area gives what the steps took, so the FILE holds the rectangle's line and one `xschem select <kind> <n>` for each object beside it, and the Command window is shown none of them: it is shown ONE line, `# a selection rectangle: <n> object(s) selected after it; <m> line(s) in the file of the session log say which`, with the session's own count; the replays end as the session, with the Delete key after them" \
            [list [same $r] [expr {$named >= 1}] [lines_of $lines {xschem select_inside *}] [shown_of {xschem select *}] [shown_of {xschem select_inside *}] [shown_of {# a selection rectangle*}] \
                  [lindex $lines end]] \
            [list 1 1 1 0 0 1 "# a selection rectangle: [llength [dict get $sess sel]] object(s) selected after it; [expr {$named + 1}] line(s) in the file of the session log say which"]
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        # an UNSELECTING rectangle (Alt held) on a way that is no one shape, the whole sheet
        # selected before it
        set r [session $PL_USER {pl_drag -250 -250 950 400 0 ; told {pl_drag_via {{-60 -130} {260 -20} {60 130}} 8}} [list $DEL]]
        lassign [parts $r] lines sess further
        check "B2251-L29 an UNSELECTING rectangle (Alt held) on a way that is no one shape (out to the right over the wires above V1 and R1, then down round V1's column), the whole sheet selected before it: something stays selected, the Command window is shown ONE line for the rectangle (its own line or the count), and the replays end as the session, with the Delete key after them" \
            [list [same $r] [expr {[shown_of {xschem select_inside *}] + [shown_of {# a selection rectangle*}]}] [expr {[llength [dict get $sess sel]] > 0}]] {1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # a pin selected before the rectangle: a pin is no mark of an object, it rides beside them
    group Lp {
        set P "$PL_USER ; set ::en_pin_select 1"
        set r [session $P {pl_click 200 30 ; pl_drag 300 -60 400 60 1} [list $DEL]]
        set r2 [session $P {pl_click 200 30 ; pl_drag 250 60 300 110 4} [list $DEL]]
        set ::en_pin_select 0
        lassign [parts $r] lines sess further
        lassign [parts $r2] lines2 sess2 further2
        if {[lsearch -inline -index 0 [dict get $sess sel] pin] eq {}} {
            puts "skip: B2251-L21 -- the click at R1's lower pin took no pin here (pin selection): the session's selection is {[dict get $sess sel]}"
        } else {
            check "B2251-L21 with a PIN selected (R1's lower pin clicked, pin selection on): a rectangle round RD with Shift held keeps the pin and adds RD's column (the line has no `replace`); a rectangle on the empty sheet with Ctrl held lets the pin go (the line says `replace stretch`, and the session ends with nothing selected); the replays of both end as the session, with the Delete key after them" \
                [list [same $r] [regexp { replace} [lindex $lines end]] [seldevs $sess] [same $r2] [string match {xschem select_inside * replace stretch} [lindex $lines2 end]] [dict get $sess2 sel]] \
                {1 0 {RD l10 l9} 1 1 {}}
            if {![same $r]} { puts "FAIL-why: [why $r]" }
            if {![same $r2]} { puts "FAIL-why: [why $r2]" }
        }
    }

    # A DRAG BEGUN ON AN OBJECT WITH CTRL HELD AND SOMETHING SELECTED, in three profiles. Where it
    # is a selection rectangle (the stock mouse; a read-only sheet) the press's line ends with
    # `add` and only the rectangle's line says that the selection was let go again.
    group F {
        set BLK "xschem unselect_all ; xschem select instance \[pl_idx x1\] ; xschem descend ; xschem unselect_all ; xschem zoom_full"
        foreach {ptag prof} [list U "$PL_USER ; set ::draw_crosshair 1" C $PL_USER S $PL_STOCK] {
            set got {} ; set want {}
            foreach {tag pre steps del} [list \
                dragobj  {} {pl_click 200 0 ; pl_drag 0 0 -100 0 4} 1 \
                rodrag   {xschem set readonly 1} {pl_click 200 0 ; pl_drag 0 0 -100 0 4} 0 \
                blkdrag  $BLK {pl_click 100 -60 ; pl_drag 100 0 60 0 4} 1 \
                shrectcd {} {pl_click 200 0 ; pl_drag 250 60 300 110 1 ; pl_drag 0 0 -100 0 4} 1 \
                rtakescd {} {pl_click 200 0 ; pl_drag 320 -50 390 50 4 ; pl_drag 0 0 -100 0 4} 1 \
                undocd   {} {pl_click 200 0 ; pl_drag 200 0 240 0 ; pl_hover 270 80 ; pl_key 117 ; pl_drag 0 0 -100 0 4} 1] {
                set r [session "$prof ; $pre" $steps [expr {$del ? [list {pl_hover 270 80 ; pl_key 65535}] : {}}]]
                set ::draw_crosshair 0
                lappend got [list $tag [same $r]] ; lappend want [list $tag 1]
                if {![same $r]} { puts "FAIL-why: $ptag-$tag: [why $r]" }
            }
            check "B2251-F$ptag profile $ptag: with something selected, a drag begun on an object with Ctrl held (R1 selected and V1 dragged; the same on a read-only sheet; one level down in a block; after a Shift rectangle; after a Ctrl rectangle that took a device; after a move and `u`): the log given again in this xschem and in a fresh one ends as the session in each of the six, and the Delete key after it takes the same objects" $got $want
        }
    }

    group E {
        set E1 "$PL_USER ; set ::escape_deselects 1"
        set r [session $E1 {pl_click 200 0 ; pl_hover 270 80 ; pl_key 65307} [list $DEL]]
        set ::escape_deselects 0
        lassign [parts $r] lines sess further
        check "B2251-E1 `escape_deselects` on: R1 clicked, Escape: R1 is let go and the log's second line is `xschem unselect_all`; the replays end with nothing selected, and the Delete key deletes nothing in both" \
            [list [same $r] [dict get $sess sel] [lrange $lines 1 end] [llength [pl_names [lindex $further 0]]]] {1 {} {{xschem unselect_all}} 12}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $PL_USER {pl_click 200 0 ; pl_hover 270 80 ; pl_key 65307}]
        lassign [parts $r] lines sess
        set r2 [session $E1 {pl_hover 270 80 ; pl_key 65307}]
        set ::escape_deselects 0
        check "B2251-E2 controls: with `escape_deselects` off Escape lets nothing go and writes no line (R1 stays selected); with it on and nothing selected Escape writes no line" \
            [list [same $r] [seldevs $sess] [llength $lines] [dict get $r2 lines] [same $r2]] {1 R1 1 {} 1}
        set r [session $E1 {pl_click 200 0 ; pl_hover 270 80 ; pl_key 65307 ; pl_click 0 0 4} [list $DEL]]
        set ::escape_deselects 0
        lassign [parts $r] lines sess further
        check "B2251-E3 `escape_deselects` on: R1 clicked, Escape, then a click on V1 with Ctrl held: nothing is selected at the end in the session and in the replays, and the Delete key deletes nothing in both" \
            [list [same $r] [dict get $sess sel] [llength [pl_names [lindex $further 0]]]] {1 {} 12}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $E1 {pl_click 200 0 ; pl_hover 270 80 ; pl_key 119 ; pl_key 65307 ; pl_key 65307} [list $DEL]]
        set ::escape_deselects 0
        lassign [parts $r] lines sess further
        check "B2251-E4 `escape_deselects` on: R1 clicked, the key `w` (a wire begun), Escape twice: whatever the session ends with selected, the replays end with the same, and the Delete key takes the same objects in both" \
            [list [same $r] [expr {[llength [pl_names [lindex $further 0]]] == 12 - [llength [seldevs $sess]]}]] {1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
    }

    # A POLYGON'S POINTS TAKEN ON THE WAY. The bench gets a
    # polygon for this group alone, the last one (the bench is a file of the scratch folder).
    group Lg {
        set f [open $::TB a] ; puts $f "P 4 5 800 -100 900 -100 900 0 800 0 800 -100 {}" ; close $f
        # one key further on: a move, and then: does the polygon's SECOND corner stand where a
        # move of that corner put it? (an area round that place, the corners in it taken)
        set PROBE {xschem move_objects 10 10 ; xschem unselect_all ; xschem select_inside 905 -95 915 -85 replace stretch}
        set r [session $PL_USER {told {pl_drag_via {{780 -120} {920 -50} {850 -50}} 4}} [list $PROBE]]
        lassign [parts $r] lines sess further
        check "B2251-L28 a rectangle with Ctrl held dragged out over two corners of a polygon and back to one: the session keeps both corners taken; the log holds ONE line, the largest shape of the way with `replace stretch`; the replays end as the session, and after a move by 10 10 the second corner stands at its new place in both" \
            [list [same $r] [llength [dict get $sess sel]] [string match {xschem select_inside * replace stretch} [lindex $lines end]] [llength $lines] [llength [dict get [lindex $further 0] sel]]] \
            {1 1 1 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set f [open $::TB w] ; fconfigure $f -translation binary ; puts -nonewline $f $::TB0 ; close $f
    }
}

set ::draw_crosshair 0
set ::escape_deselects 0
set ::enable_stretch 0
uplevel #0 $PL_USER
finish
