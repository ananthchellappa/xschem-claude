# test_noconn_key_2410.tcl -- issue 2410 (doc/claude/issues/2410-*.md): in the Cadence key file
# Ctrl-Alt-Shift-N takes the no-connect symbol of the devices library in hand.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_noconn_key_2410
#
# What a designer asked for: one chord that puts `devices/noconn` in hand, as Ctrl-Alt-N puts
# the Library Manager's selection in hand. Before, the key file had no line for the chord, and
# a Tk sequence also matches a key that carries more modifiers than it names: the chord ran
# the Ctrl-Shift-N line (a schematic opened read-only in a new window).
#
# Rows (the suite's letter N and the issue's number):
#   N2410-T*  the key file's own lines (text): the new line, and the three older lines on the
#             letter as they were. Every arm.
#   N2410-H*  the proc of the key, called as the line calls it: the symbol in hand, given up;
#             a read-only sheet; a session with no such symbol; the stock table has no row for
#             the chord. Every arm.
#   N2410-K*  REAL keys, made by the X server (a display that is an Xvfb of this machine, with
#             XTEST), the tree's key file sourced: the chord without the key file; the four
#             chords on the letter and what each runs; the preview follows the real pointer, a
#             real press puts the symbol down there, `u` and Shift-u; Escape; a read-only sheet;
#             a symbol view; Caps Lock on.
#   N2410-W*  the same chord with the real pointer in a second window, in a second tab and
#             in a tab made a window of its own.
#   N2410-L*  the session log (--logdir): the put-down's line, and the log given again.
#
# Seen red on the code before: doc/claude/issues/2410-*.md, "How the rows were seen red".

set here [file normalize [file dirname [info script]]]
# a copy of this suite run from another folder finds the helpers of the tree whose xschem runs it
if {![file exists [file join $here scratch.tcl]]} { set here [file join [file dirname $::XSCHEM_SHAREDIR] tests headless] }
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
# the child of rows M: this file, started by this file (see `kid` below), in a folder of its own
set SELF [file normalize [info script]]
set KID [expr {[info exists ::env(N2410_KID)] ? $::env(N2410_KID) : {}}]
set suite_name noconn_key_2410[expr {$KID eq {} ? {} : {_kid}}]
set scratch [test_scratch $suite_name]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {$::KID ne {}} return   ;# the child does its own part only
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set ::autosave_backup 0
set no_recent_files 1
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TB [file join $scratch tb.sch]
wfile $TB "$head
N 0 -100 0 -30 {}
C {devices/res} 0 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}"
wfile [file join $scratch blk.sch] "$head
C {devices/res} 100 0 0 0 {name=R7 value=1k}"
wfile [file join $scratch pad.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nF {}\nE {}\nL 4 -20 0 20 0 {}"
set RC [file join $repo src cadence_style_rc]
set SEQ <Control-Alt-Shift-Key-N>

proc hand {} { expr {([xschem get ui_state] & 8192) != 0} }
proc devs {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} {
        lappend o [list [xschem getprop instance $i name] [xschem getprop instance $i cell::name]]
    }
    return $o
}
# the cell of what is in hand (the device made last), or {} with nothing in hand
proc in_hand {} { if {![hand]} { return {} } ; return [xschem getprop instance [expr {[xschem get instances] - 1}] cell::name] }
proc last_at {} { lrange [xschem instance_coord [expr {[xschem get instances] - 1}]] 2 3 }
# where the thing in hand is drawn: its own place and the way the gesture has carried it
proc hand_at {} { lassign [last_at] x y ; list [expr {$x + [xschem get deltax]}] [expr {$y + [xschem get deltay]}] }
proc bench {} { catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force ; xschem load $::TB ; xschem unselect_all ; xschem set_modify 0 }

# every modal box of Tk that comes up is counted, its text read, and answered: the poll runs in
# the event loop the box itself runs
set BOXES {}
proc box_poll {} {
    if {[llength [info commands winfo]]} {
        set todo [list .]
        while {[llength $todo]} {
            set w [lindex $todo 0] ; set todo [concat [lrange $todo 1 end] [winfo children $w]]
            if {[string match *__tk__messagebox $w] && [winfo viewable $w]} {
                set txt {} ; catch {set txt [$w.msg cget -text]}
                lappend ::BOXES [lindex [split $txt \n] 0]
                foreach b {ok yes cancel} { if {[winfo exists $w.$b]} { catch {$w.$b invoke} ; break } }
            }
        }
        # Tk's own error dialog (an error raised inside a key's command): counted and answered
        # too, so that a refusal that is gone is a row's red and not a stall (rows K8, K9, K11)
        if {[winfo exists .bgerrorDialog] && [winfo viewable .bgerrorDialog]} {
            set txt {} ; catch {set txt [.bgerrorDialog.msg cget -text]}
            lappend ::BOXES "Tk error dialog: [lindex [split $txt \n] 0]"
            if {[catch {.bgerrorDialog.ok invoke}]} { catch {destroy .bgerrorDialog} }
        }
    }
    set ::box_timer [after 60 box_poll]
}
if {$GUI} { box_poll }

# ── the key file's own lines ─────────────────────────────────────────────────────────────
group T {
    set rc [rfile $RC]
    set mine {} ; set older {}
    foreach l [split $rc \n] {
        if {[regexp {^bind \.drw <Control-Alt-Shift-Key-N>\s+\{(.*)\}\s*$} $l -> body]} { lappend mine [regsub -all {\s+} [string trim $body] { }] }
        foreach s {<Control-Key-n> <Control-Alt-Key-n> <Control-Shift-Key-N>} {
            if {[regexp "^bind \\.drw $s\\s+\\{(.*)\\}\\s*\$" $l -> body]} { lappend older [list $s [regsub -all {\s+} [string trim $body] { }]] }
        }
    }
    check "N2410-T1 THE KEY FILE BINDS THE CHORD ONCE, on the main canvas, to the proc of the no-connect, and the line ends with break (the bodies of the lines that bind it)" \
        $mine [list {cadence::place_noconn; break}]
    check "N2410-T2 THE THREE OLDER LINES ON THE LETTER ARE AS THEY WERE: Ctrl-N a new blank window, Ctrl-Alt-N the Library Manager's selection, Ctrl-Shift-N a schematic read-only in a new window" \
        $older [list {<Control-Alt-Key-n> {place_libmgr_selection; break}} {<Control-Key-n> {cadence::new_blank_window; break}} {<Control-Shift-Key-N> {cadence::open_inst_sch_readonly; break}}]
}

# ── a display: the chord without the key file (real keys) ───────────────────────────────
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
    set RK [file join $here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    set XT [string match {real_keys: ok*} $probe]
    proc settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 30 } }
    proc until {script {ms 3000}} {
        set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < $ms} { catch {update} ; if {[uplevel #0 $script]} { return 1 } ; after 25 }
        return 0
    }
    # real keys and a real pointer, with the event loop running meanwhile (a box can come up)
    proc rk {args} {
        set ::rk_done 0 ; set ::rk_out {}
        set fd [open "|[concat [list python3 $::RK $::env(DISPLAY) run] $args] 2>@1" r]
        fconfigure $fd -blocking 0
        fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
        set t [after 20000 {set ::rk_done 2}]
        vwait ::rk_done ; after cancel $t
        update ; after 120 ; update
        return [expr {$::rk_done == 1 && [string match {real_keys: ran*} [string trim $::rk_out]]}]
    }
    proc centre {w} { list [expr {[winfo rootx $w] + [winfo width $w] / 2}] [expr {[winfo rooty $w] + [winfo height $w] / 2}] }
    # the real pointer into a canvas (from beside the place, so that the canvas is entered), its
    # window in front; the keyboard is waited for in that canvas
    proc into {cv {dx 0} {dy 0}} {
        raise [winfo toplevel $cv] ; settle 3
        lassign [centre $cv] x y ; incr x $dx ; incr y $dy
        rk m:[expr {$x + 9}],[expr {$y + 7}] m:$x,$y w:120 ; settle 4
        until [list expr "\[focus\] eq {$cv}"] 1500
        if {[focus] ne $cv} { focus -force $cv ; settle 4 }
        return [list $x $y]
    }
    # the place of the sheet under a place of the screen, on the snap grid
    proc sheet_at {cv x y} {
        set zm [xschem get zoom] ; set sn $::cadsnap
        set sx [expr {($x - [winfo rootx $cv]) * $zm - [xschem get xorigin]}]
        set sy [expr {($y - [winfo rooty $cv]) * $zm - [xschem get yorigin]}]
        list [expr {round($sx / $sn) * $sn}] [expr {round($sy / $sn) * $sn}]
    }
    proc near {a b} { set sn $::cadsnap ; expr {abs([lindex $a 0] - [lindex $b 0]) <= $sn && abs([lindex $a 1] - [lindex $b 1]) <= $sn} }
    # what a chord ran: the procs of the four lines on the letter, in the order they were entered
    set RAN {}
    proc watch {} {
        foreach p {place_libmgr_selection cadence::new_blank_window cadence::open_inst_sch_readonly cadence::place_noconn} {
            if {[llength [info commands $p]]} { catch {trace add execution $p enter [list apply {{p args} { lappend ::RAN $p }} $p]} }
        }
    }
    proc chord {keys {cv .drw}} { set ::RAN {} ; set ::BOXES {} ; rk k:$keys w:250 ; settle 10 ; return $::RAN }
    # every window and tab but the main one closed, nothing in hand
    proc tidy {} {
        catch {xschem abort_operation}
        foreach e [xschem windows] {
            set p [lindex $e 0]
            if {$p ne {.drw}} { catch { xschem new_schematic switch $p {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $p {} 0 } }
        }
        catch {xschem new_schematic switch .drw {} 0} ; xschem unselect_all ; xschem set_modify 0 ; settle 6
    }
    set ALL Control_L+Alt_L+Shift_L+n

    if {!$XT} {
        if {$KID eq {}} { puts "skip: N2410-K0 -- the chord without the key file needs real keys (no XTEST on this display, or no python3: $probe)" }
    } else {
        group K0 {
            xschem clear force ; settle 4
            into .drw
            set n0 [xschem get instances]
            chord $ALL
            check "N2410-K0 WITHOUT THE KEY FILE THE CHORD DOES NOTHING (real keys; the stock keys): no line of the canvas binds it, nothing is in hand, no device is made, no box" \
                [list [bind .drw $SEQ] [hand] [expr {[xschem get instances] - $n0}] $BOXES] [list {} 0 0 {}]
        }
    }
    # the tree's Cadence key file, whole, as a start with --script reads it
    set rcerr {}
    if {[catch {uplevel #0 [list source $RC]} rcerr]} { puts "FAIL: the key file could not be read -> $rcerr : FAIL" ; incr fail }
    settle 6
} else {
    # no display: the three settings of the key file that say where the libraries are, and the
    # helpers it sources (the key file itself binds keys, which needs a display)
    set ::XSCHEM_LIBRARY_DEFS [file join $repo xschem_libs_newsym library.defs]
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
    foreach f {lib_mgr_helpers cadence_nav} { uplevel #0 [list source [file join $repo utils $f.tcl]] }
}
set HAVE [llength [info commands cadence::place_noconn]]

# ── the proc of the key, called as the line calls it: every arm ─────────────────────────
group H {
    bench
    set d0 [devs]
    set rc [catch {cadence::place_noconn} err]
    set a [list $rc [hand] [in_hand]]
    catch {xschem abort_operation}
    check "N2410-H1 THE PROC OF THE KEY TAKES THE NO-CONNECT OF THE DEVICES LIBRARY IN HAND (nothing raised, something in hand, its cell), and given up it leaves the sheet as it was (in hand, the devices the same, not modified)" \
        [list $a [hand] [expr {[devs] eq $d0}] [xschem get modified]] [list {0 1 devices/noconn} 0 1 0]
    set f {} ; catch {set f [cadence::noconn_symbol]}
    set t {} ; catch {set t [rfile $f]}
    check "N2410-H2 THE SYMBOL IS A FILE OF THIS SESSION'S LIBRARIES AND IS A NO-CONNECT (a symbol file; its text says type=noconn)" \
        [list [string match *.sym $f] [file isfile $f] [regexp {type=noconn} $t]] {1 1 1}
    bench
    xschem set readonly 1
    set ::BOXES {}
    set rc [catch {cadence::place_noconn} err]
    if {$GUI} {
        check "N2410-H3 A READ-ONLY SHEET (a display): the box of the other placing keys says `View is Read Only.`, once; nothing is raised, nothing is in hand, the sheet is as it was" \
            [list $rc $BOXES [hand] [expr {[devs] eq $d0}] [xschem get modified]] [list 0 {{View is Read Only.}} 0 1 0]
    } else {
        check "N2410-H3 A READ-ONLY SHEET (no display): the command raises and its error says read-only; nothing is in hand, the sheet is as it was" \
            [list $rc [string match {*read-only*} $err] [hand] [expr {[devs] eq $d0}] [xschem get modified]] {1 1 0 1 0}
    }
    xschem set readonly 0
    # a session whose libraries hold no such symbol: the REAL lookup is asked. The registry is
    # read anew at every question from these four settings (library_registry, library_defs.tcl),
    # so a session without the devices library is: no search path, the registry from the defs
    # file alone, and a defs file that names no library.
    if {$HAVE} {
        set kept {}
        foreach v {pathlist library_registry_defs_only XSCHEM_LIBRARY_DEFS XSCHEM_LIBRARY_PATH} {
            lappend kept $v [info exists ::$v] [expr {[info exists ::$v] ? [set ::$v] : {}}]
        }
        set found0 [file tail [cadence::noconn_symbol]]
        wfile [file join $scratch empty.defs] "# no library"
        set ::pathlist {} ; set ::library_registry_defs_only 1
        set ::XSCHEM_LIBRARY_DEFS [file join $scratch empty.defs] ; set ::XSCHEM_LIBRARY_PATH {}
        set found1 [cadence::noconn_symbol]
        set said {}
        if {[llength [info commands ciw_echo]]} { rename ciw_echo ciw_echo_kept ; proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return } }
        set rc [catch {cadence::place_noconn} err]
        if {[llength [info commands ciw_echo_kept]]} { rename ciw_echo {} ; rename ciw_echo_kept ciw_echo }
        set h [hand] ; set same [expr {[devs] eq $d0}]
        foreach {v was val} $kept { if {$was} { set ::$v $val } else { catch {unset ::$v} } }
        check "N2410-H4 A SESSION WITH NO SUCH SYMBOL (the real lookup, in a session whose libraries hold no devices: no search path and a registry that names no library): the lookup finds the symbol before, and answers nothing there; the key says one sentence in the Command window that names what is missing; nothing is raised, nothing is in hand, the sheet is as it was; with the libraries back the lookup finds the symbol again" \
            [list $found0 $found1 $rc $said $h $same [file tail [cadence::noconn_symbol]]] \
            [list noconn.sym {} 0 [list {no no-connect symbol: the libraries of this session hold no devices/noconn}] 0 1 noconn.sym]
    } else {
        check "N2410-H4 A SESSION WITH NO SUCH SYMBOL: the proc of the key is there" $HAVE 1
    }
    # the stock table: no row gives the letter with Ctrl and Alt a job, so the line takes nothing away
    set rows {}
    foreach r [xschem bindings dump] {
        lassign $r dev code mods
        if {$dev eq {key} && $code in {78 110} && [string match *ctrl* $mods] && [string match *alt* $mods]} { lappend rows $r }
    }
    check "N2410-H5 THE STOCK TABLE OF KEYS HAS NO ROW FOR THE LETTER WITH Ctrl AND Alt (`xschem bindings dump`): the line of the key file takes no key of the table away" $rows {}
}

# ── rows M: the child (a move or a copy under way, then a door that takes a symbol in hand) ──
# Answers {status facts log}: status 0 where the child ended by itself with exit 0; facts a
# dict of its `KID <key> <value>` lines; log every line it wrote, the terminal's included.
proc kid {mode {secs 240}} {
    set w [file join $::scratch kid_$mode] ; file delete -force $w ; file mkdir $w
    array set ::env [list N2410_KID $mode N2410_DIR $w N2410_XBIN [info nameofexecutable] N2410_SELF $::SELF N2410_SECS $secs]
    set st [catch {exec sh -c {cd "$N2410_DIR" && ulimit -v 2097152 && exec timeout "$N2410_SECS" "$N2410_XBIN" --pipe -q --nolog --script "$N2410_SELF" > "$N2410_DIR/out.log" 2>&1}}]
    unset ::env(N2410_KID)
    set facts [dict create] ; set txt {}
    if {[file exists $w/out.log]} {
        set txt [rfile $w/out.log]
        foreach l [split $txt \n] { if {[string match {KID *} $l]} { catch {dict set facts [lindex $l 1] [lindex $l 2]} } }
    }
    return [list $st $facts $txt]
}
proc fact {facts k} { if {[dict exists $facts $k]} { return [dict get $facts $k] } ; return {(the child did not say)} }

# ── a display, real keys, the key file sourced ──────────────────────────────────────────
if {!$GUI} {
    if {$KID eq {}} { puts "skip: N2410-K0 N2410-B1 N2410-K1 N2410-K2 N2410-K3 N2410-K4 N2410-K5 N2410-K6 N2410-K7 N2410-K8 N2410-K9 N2410-K10 N2410-K11 N2410-K12 N2410-M1 N2410-M2 N2410-M3 N2410-M4 N2410-M5 N2410-M6 N2410-M7 N2410-M8 N2410-M9 N2410-M10 N2410-M11 N2410-M12 N2410-W1 N2410-W2 N2410-W3 N2410-L1 N2410-L2 -- the canvas's bindings, real keys, a second window and tabs need a display" }
} else {
    group B {
        check "N2410-B1 THE CANVAS HAS THE LINE once the key file is read (what the main canvas runs for the chord)" \
            [regsub -all {\s+} [string trim [bind .drw $SEQ]] { }] {cadence::place_noconn; break}
    }
    if {!$XT} {
        if {$KID eq {}} { puts "skip: N2410-K1 N2410-K2 N2410-K3 N2410-K4 N2410-K5 N2410-K6 N2410-K7 N2410-K8 N2410-K9 N2410-K10 N2410-K11 N2410-K12 N2410-M1 N2410-M2 N2410-M3 N2410-M4 N2410-M5 N2410-M6 N2410-M7 N2410-M8 N2410-M9 N2410-M10 N2410-M11 N2410-M12 N2410-W1 N2410-W2 N2410-W3 N2410-L1 N2410-L2 -- real keys need XTEST on an Xvfb of this machine and python3 ($probe)" }
    } else {
        watch
        group K {
            bench ; xschem zoom_full ; settle 4
            into .drw ; set a [chord Control_L+n] ; set wn [llength [xschem windows]] ; tidy
            into .drw ; set b [chord Control_L+Shift_L+n] ; tidy
            into .drw ; set c [chord Control_L+Alt_L+n] ; tidy
            check "N2410-K1 Ctrl-N RUNS WHAT IT RAN (real keys): the line of the new blank window, and a second window is there" \
                [list $a $wn] [list cadence::new_blank_window 2]
            check "N2410-K2 Ctrl-Shift-N RUNS WHAT IT RAN (real keys): the line of the schematic opened read-only" $b cadence::open_inst_sch_readonly
            check "N2410-K3 Ctrl-Alt-N RUNS WHAT IT RAN (real keys): the line of the Library Manager's selection" $c place_libmgr_selection
            bench ; xschem zoom_full ; settle 4
            set d0 [devs]
            lassign [into .drw] px py
            set r [chord $ALL]
            check "N2410-K4 Ctrl-Alt-Shift-N TAKES THE NO-CONNECT IN HAND (real keys): the chord runs the proc of the no-connect and no other line of the letter; a device is in hand and its cell is the no-connect of the devices library; no box" \
                [list $r [hand] [in_hand] $BOXES] [list cadence::place_noconn 1 devices/noconn {}]
            set at0 [hand_at]
            lassign [into .drw 120 80] px py
            set want [sheet_at .drw $px $py]
            set at1 [hand_at]
            rk bd:1 w:60 bu:1 w:250 ; settle 10
            set put [lindex [devs] end]
            check "N2410-K5 THE PREVIEW FOLLOWS THE POINTER AND A PRESS PUTS THE SYMBOL DOWN THERE (a real pointer, a real press): moved 120 by 80 pixels the symbol in hand is at the pointer's place of the sheet and no longer where it was; after the press nothing is in hand, the sheet has one device more, a no-connect, at that place, and is modified" \
                [list [near $at1 $want] [expr {$at1 ne $at0}] [hand] [expr {[llength [devs]] - [llength $d0]}] [lindex $put 1] [near [last_at] $want] [xschem get modified]] {1 1 0 1 devices/noconn 1 1}
            into .drw 120 80
            rk k:u w:250 ; settle 8
            set a [expr {[devs] eq $d0}]
            rk k:Shift_L+u w:250 ; settle 8
            check "N2410-K6 ONE KEY FURTHER ON (real keys): `u` takes the no-connect off the sheet again, Shift-u puts it back (the devices as before the chord; one more, a no-connect)" \
                [list $a [expr {[llength [devs]] - [llength $d0]}] [lindex [devs] end 1]] {1 1 devices/noconn}
            bench ; settle 4
            into .drw
            chord $ALL ; set a [hand]
            rk k:Escape w:250 ; settle 8
            check "N2410-K7 ESCAPE GIVES IT UP (real keys): in hand after the chord; after Escape nothing is in hand, the sheet has its devices as before and is not modified" \
                [list $a [hand] [expr {[devs] eq $d0}] [xschem get modified]] {1 0 1 0}
            xschem set readonly 1
            into .drw
            set r [chord $ALL]
            check "N2410-K8 A READ-ONLY SHEET (real keys): the chord is refused with the box of the other placing keys, once (`View is Read Only.`); nothing is in hand, the sheet is as it was" \
                [list $r $BOXES [hand] [expr {[devs] eq $d0}] [xschem get modified]] [list cadence::place_noconn {{View is Read Only.}} 0 1 0]
            xschem set readonly 0
            xschem load [file join $scratch pad.sym] ; settle 4
            into .drw
            set n0 [xschem get instances]
            set r [chord $ALL]
            check "N2410-K9 A SYMBOL VIEW (real keys): the chord is refused with the box of the key `i` there, once; nothing is in hand, no device is made" \
                [list $r [llength $BOXES] [string match {This is a symbol view*} [lindex $BOXES 0]] [hand] [expr {[xschem get instances] - $n0}]] [list cadence::place_noconn 1 1 0 0]
            bench ; settle 4
            # Caps Lock on: Shift then types the small letter
            into .drw
            rk k:Caps_Lock w:150 ; settle 4
            set a [chord $ALL] ; set ha [hand] ; tidy
            into .drw
            set b [chord Control_L+Alt_L+n] ; set hb [hand] ; tidy
            rk k:Caps_Lock w:150 ; settle 4
            into .drw
            set c [chord $ALL] ; set hc [hand] ; tidy
            check "N2410-K10 CAPS LOCK ON (real keys): the chord runs the Ctrl-Alt-N line, as it did before the new line was there, and Ctrl-Alt-N runs no line of the letter; nothing is in hand after either. Caps Lock off again: the chord takes the no-connect in hand" \
                [list $a $ha $b $hb $c $hc] [list place_libmgr_selection 0 {} 0 cadence::place_noconn 1]
            # Ctrl-Alt-N with a cell chosen in the Library Manager (its selection given by a
            # stand-in: the Library Manager's own window is not opened here)
            catch {namespace eval libmgr {}} ; catch {rename libmgr::selection libmgr::selection_kept}
            proc libmgr::selection {} { return {devices res symbol} }
            bench ; settle 4
            xschem set readonly 1
            into .drw
            set r [chord Control_L+Alt_L+n]
            check "N2410-K11 Ctrl-Alt-N ON A READ-ONLY SHEET, a cell chosen in the Library Manager (real keys): refused with the box of the other placing keys, once (`View is Read Only.`), and with no error dialog of Tk; nothing is in hand, the sheet is as it was" \
                [list $r $BOXES [hand] [expr {[devs] eq $d0}] [xschem get modified]] [list place_libmgr_selection {{View is Read Only.}} 0 1 0]
            xschem set readonly 0
            xschem load [file join $scratch pad.sym] ; settle 4
            into .drw
            set n0 [xschem get instances]
            set r [chord Control_L+Alt_L+n]
            check "N2410-K12 Ctrl-Alt-N IN A SYMBOL VIEW, a cell chosen in the Library Manager (real keys): refused with the box of the key `i` there, once, and with no error dialog of Tk; nothing is in hand, no device is made" \
                [list $r [llength $BOXES] [string match {This is a symbol view*} [lindex $BOXES 0]] [hand] [expr {[xschem get instances] - $n0}]] [list place_libmgr_selection 1 1 0 0]
            rename libmgr::selection {} ; catch {rename libmgr::selection_kept libmgr::selection}
            bench ; settle 4
        }
        # ── the child's part: a move or a copy under way, then each door ──
        if {$KID eq {move}} {
            set NC [cadence::noconn_symbol]
            set SAID {}
            if {[llength [info commands ciw_echo]]} { rename ciw_echo ciw_echo_kept ; proc ciw_echo {args} { lappend ::SAID [lindex $args 0] ; catch {uplevel 1 [linsert $args 0 ciw_echo_kept]} } }
            catch {namespace eval libmgr {}} ; catch {rename libmgr::selection libmgr::selection_kept}
            set ::LMSEL {devices res symbol}
            proc libmgr::selection {} { return $::LMSEL }
            # where the two devices stand, and every wire (a move reroutes the wires of its block)
            proc geom {} {
                set o {} ; foreach n {R1 l1} { lappend o [lrange [xschem instance_coord $n] 2 3] }
                set w {} ; for {set k 0} {$k < [xschem get wires]} {incr k} { lappend w [lrange [xschem wire_coord $k] 0 3] }
                return [list $o [lsort $w]]
            }
            # a block on the pointer: R1 selected, the key of the move or the copy, the pointer moved
            proc under_way {key} {
                foreach w {.ciform} { catch {destroy $w} }
                bench ; xschem zoom_full ; settle 4 ; into .drw
                set ::G0 [geom] ; set ::D0 [devs] ; set ::SAID {}
                xschem select instance R1 ; settle 2
                rk k:$key w:200 ; settle 4
                into .drw 120 80 ; settle 3
                return [list [expr {([xschem get ui_state] & 96) != 0}] [expr {[geom] ne $::G0}]]
            }
            # after the door: what is in hand; a real Escape; a real `u`
            proc after_door {what {word {Insert symbol}}} {
                set h [list [hand] [in_hand]]
                set said [expr {[lsearch -exact $::SAID "$word: $what given up, as Escape does"] >= 0}]
                into .drw 120 80
                rk k:Escape w:250 ; settle 8
                set e [list [hand] [expr {[geom] eq $::G0}] [expr {[devs] eq $::D0}] [xschem get modified]]
                rk k:u w:250 ; settle 8
                set u [list [expr {[geom] eq $::G0}] [expr {[devs] eq $::D0}]]
                return [list $h $said $e $u]
            }
            if {[catch {
                set uw [under_way m] ; catch {xschem place_symbol $NC} ; settle 6
                puts "KID script [list [concat [list $uw] [after_door move]]]"
                set uw [under_way m] ; chord $ALL
                puts "KID key [list [concat [list $uw] [after_door move]]]"
                set uw [under_way m] ; chord Control_L+Alt_L+n
                puts "KID libmgr [list [concat [list $uw] [after_door move]]]"
                # the form opened first (no cell chosen: it holds nothing in hand), the move
                # begun in the sheet, then a cell chosen in the form: its arming
                bench ; xschem zoom_full ; settle 4 ; into .drw
                set ::LMSEL {} ; catch {ciform::set_fields {{} {} {}}}
                rk k:i w:300 ; until {expr {[winfo exists .ciform] && [winfo ismapped .ciform]}} 4000 ; settle 10
                set ::LMSEL {devices res symbol}
                set armed0 [hand]
                into .drw
                set ::G0 [geom] ; set ::D0 [devs] ; set ::SAID {}
                xschem select instance R1 ; settle 2
                rk k:m w:200 ; settle 4
                into .drw 120 80 ; settle 3
                set uw [list [expr {([xschem get ui_state] & 96) != 0}] [expr {[geom] ne $::G0}] $armed0]
                ciform::set_fields {devices res symbol} ; ciform::arm ; settle 8
                puts "KID form [list [concat [list $uw] [after_door move]]]"
                catch {destroy .ciform} ; catch {xschem abort_operation} ; settle 4
                set uw [under_way c] ; catch {xschem place_symbol $NC} ; settle 6
                puts "KID copy [list [concat [list $uw] [after_door copy]]]"
                # the other doors that take a thing in hand (issue 2410, the last pass): the stock
                # Insert symbol door (the Insert key; its file dialog answered by a stand-in), the
                # key of an input pin, the key of a net label, the two forms by their keys
                set nfb $::new_file_browser ; set ::new_file_browser 0
                catch {rename load_file_dialog load_file_dialog_kept}
                proc load_file_dialog {args} { return [abs_sym_path devices/res.sym] }
                set uw [under_way m] ; rk k:Insert w:300 ; settle 8
                puts "KID insert [list [concat [list $uw] [after_door move]]]"
                rename load_file_dialog {} ; catch {rename load_file_dialog_kept load_file_dialog}
                set ::new_file_browser $nfb
                set uw [under_way m] ; rk k:Control_L+p w:300 ; settle 8
                puts "KID ipin [list [concat [list $uw] [after_door move {Pin}]]]"
                set uw [under_way m] ; rk k:Alt_L+Shift_L+l w:300 ; settle 8
                puts "KID netlabel [list [concat [list $uw] [after_door move {Net label}]]]"
                set uw [under_way m] ; catch {xschem net_label 1} ; settle 8
                puts "KID netlabel1 [list [concat [list $uw] [after_door move {Net label}]]]"
                # the two forms issue their `-place` at every key: two letters typed, the sentence once
                set uw [under_way m]
                rk k:l w:400 ; until {expr {[winfo exists .addlabel] && [winfo ismapped .addlabel]}} 3000 ; settle 6 ; rk t:A w:300 ; settle 8 ; rk t:B w:300 ; settle 8
                set nl [llength [lsearch -all -exact $::SAID "Add Wire Label: move given up, as Escape does"]]
                set r [after_door move {Add Wire Label}] ; catch {destroy .addlabel}
                puts "KID addlabel [list [concat [list $uw] $r]]"
                set uw [under_way m]
                rk k:p w:400 ; until {expr {[winfo exists .addpin] && [winfo ismapped .addpin]}} 3000 ; settle 6 ; rk t:A w:300 ; settle 8 ; rk t:B w:300 ; settle 8
                set np [llength [lsearch -all -exact $::SAID "Add Pin: move given up, as Escape does"]]
                set r [after_door move {Add Pin}] ; catch {destroy .addpin}
                puts "KID addpin [list [concat [list $uw] $r]]"
                # no move under way: the same two forms, two letters typed, say nothing of a move
                bench ; xschem zoom_full ; settle 4 ; into .drw ; set ::SAID {}
                rk k:l w:400 ; until {expr {[winfo exists .addlabel] && [winfo ismapped .addlabel]}} 3000 ; settle 6 ; rk t:A w:300 ; settle 8 ; rk t:B w:300 ; settle 8
                set ql [llength [lsearch -all -glob $::SAID "*given up, as Escape does"]]
                into .drw 120 80 ; rk k:Escape w:250 ; settle 8 ; catch {destroy .addlabel} ; catch {xschem abort_operation} ; settle 4
                bench ; xschem zoom_full ; settle 4 ; into .drw ; set ::SAID {}
                rk k:p w:400 ; until {expr {[winfo exists .addpin] && [winfo ismapped .addpin]}} 3000 ; settle 6 ; rk t:A w:300 ; settle 8 ; rk t:B w:300 ; settle 8
                set qp [llength [lsearch -all -glob $::SAID "*given up, as Escape does"]]
                into .drw 120 80 ; rk k:Escape w:250 ; settle 8 ; catch {destroy .addpin} ; catch {xschem abort_operation} ; settle 4
                puts "KID quiet [list [list $nl $np $ql $qp]]"
                set uw [under_way m] ; catch {xschem add_graph} ; settle 8
                puts "KID graph [list [concat [list $uw] [after_door move {Add graph}]]]"
                # kept: a wire under way (its first point down), then the chord
                bench ; xschem zoom_full ; settle 4 ; into .drw 60 140
                set w0 [xschem get wires] ; set d0 [devs]
                rk k:w w:200 ; settle 4 ; rk bd:1 w:60 bu:1 w:200 ; settle 4 ; into .drw 180 140 ; settle 3
                set a [expr {[xschem get ui_state] & 1}]
                chord $ALL
                set b [list [expr {[xschem get ui_state] & 1}] [in_hand] [xschem get wires]]
                into .drw 240 200 ; rk bd:1 w:60 bu:1 w:300 ; settle 8
                puts "KID wire [list [list $a $b [hand] [expr {[llength [devs]] - [llength $d0]}] [lindex [devs] end 1] [expr {[xschem get wires] - $w0}]]]"
                # kept: a symbol in hand, then the chord
                bench ; xschem zoom_full ; settle 4 ; into .drw
                set d0 [devs]
                catch {xschem place_symbol [abs_sym_path devices/capa.sym]} ; settle 6
                set a [in_hand]
                chord $ALL
                set b [list [in_hand] [expr {[xschem get instances] - [llength $d0]}]]
                into .drw 240 200 ; rk bd:1 w:60 bu:1 w:300 ; settle 8
                set new {} ; foreach d [devs] { if {$d ni $d0} { lappend new [lindex $d 1] } }
                puts "KID inhand [list [list $a $b [hand] $new]]"
            } kerr]} { puts "KID error [list $kerr]" }
        }
        group M {
            lassign [kid move] kst kfacts klog
            set good {{1 1} {1 devices/noconn} 1 {0 1 1 0} {1 1}}
            check "N2410-M1 A MOVE UNDER WAY, THEN `xschem place_symbol` BY SCRIPT (the child; a real key `m`, a real pointer): {a move is under way, the block is off its place}; after the door {something is in hand, the no-connect}; the Command window said `Insert symbol: move given up, as Escape does`; after a real Escape {nothing in hand, the block is back where it was, the devices as before, the sheet not modified}; after a real `u` {the block where it was, the devices as before}" \
                [fact $kfacts script] $good
            check "N2410-M2 THE SAME BY THE NEW KEY (Ctrl-Alt-Shift-N in a move under way, real keys)" [fact $kfacts key] $good
            check "N2410-M3 THE SAME BY Ctrl-Alt-N WITH A CELL CHOSEN IN THE LIBRARY MANAGER (real keys; the cell is in hand)" \
                [fact $kfacts libmgr] {{1 1} {1 devices/res} 1 {0 1 1 0} {1 1}}
            check "N2410-M4 THE SAME BY THE CREATE INSTANCE FORM'S ARMING (the form opened first with no cell chosen and nothing in hand, the move begun in the sheet, then a cell chosen in the form)" \
                [fact $kfacts form] {{1 1 0} {1 devices/res} 1 {0 1 1 0} {1 1}}
            check "N2410-M5 A COPY UNDER WAY, THEN `xschem place_symbol` BY SCRIPT: {a copy is under way, nothing is off its place}; the no-connect in hand; the Command window said `Insert symbol: copy given up, as Escape does`; after Escape and after `u` no copy is left and nothing moved" \
                [fact $kfacts copy] {{1 0} {1 devices/noconn} 1 {0 1 1 0} {1 1}}
            check "N2410-M6 THE CHILD ENDS BY ITSELF and says its last word, and the terminal has no line of a gesture armed over another one (lines that hold `re-armed while a prior gesture`; the child's error, if it had one)" \
                [list $kst [fact $kfacts end] [regexp -all {re-armed while a prior gesture} $klog] [expr {[dict exists $kfacts error] ? [dict get $kfacts error] : {}}]] {0 1 0 {}}
            check "N2410-M9 THE STOCK Insert symbol DOOR (the Insert key with the stock file browser, its dialog answered by a stand-in; a move under way, real keys): the symbol is in hand, the Command window said `Insert symbol: move given up, as Escape does`; after Escape the block is back, the devices as before, the sheet not modified; `u` changes nothing" \
                [fact $kfacts insert] {{1 1} {1 devices/res} 1 {0 1 1 0} {1 1}}
            set pin {{1 1} 1 {0 1 1 0} {1 1}}
            set a {} ; foreach d {ipin netlabel netlabel1 addlabel addpin} { set f [fact $kfacts $d] ; lappend a [list [lindex $f 0] [lindex $f 2] [lindex $f 3] [lindex $f 4]] }
            check "N2410-M10 A PIN OR A LABEL TAKEN IN HAND IN THE MIDDLE OF A MOVE GIVES IT UP FIRST, AS THE SYMBOL DOES (real keys; for each of: the key of an input pin Ctrl-P, the key of a net label Alt-Shift-L, `xschem net_label 1` by a script, the Add Wire Label form by its key `l` and a name typed, the Add Pin form by its key `p` and a name typed): {a move is under way, the block is off its place}; the Command window said `<the word of the thing taken in hand>: move given up, as Escape does` (`Pin` at the key of a pin, `Net label` at a net label's key and verb, `Add Wire Label`, `Add Pin`); after a real Escape {nothing in hand, the block is back, the devices as before, the sheet not modified}; after a real `u` {the block where it was, the devices as before}" \
                $a [list $pin $pin $pin $pin $pin]
            check "N2410-M12 A FORM THAT ISSUES ITS `-place` AT EVERY KEY SAYS THE SENTENCE ONCE, AND NOT AT ALL WITH NO MOVE UNDER WAY (real keys, two letters typed into the Add Wire Label form and into the Add Pin form): {the sentence's count in mid-move: the label's form, the pin's form; the count of any `given up, as Escape does` with no move under way: the label's form, the pin's form}" \
                [fact $kfacts quiet] {1 1 0 0}
            set f [fact $kfacts graph]
            check "N2410-M11 A GRAPH TAKEN IN HAND IN THE MIDDLE OF A MOVE (`xschem add_graph`) GIVES IT UP FIRST: {a move is under way, the block is off its place}; the Command window said `Add graph: move given up, as Escape does`; after a real Escape {nothing in hand, the block is back, the devices as before, the sheet not modified}; after a real `u` {the block where it was, the devices as before}" \
                [list [lindex $f 0] [lindex $f 2] [lindex $f 3] [lindex $f 4]] $pin
            check "N2410-M7 KEPT: A WIRE UNDER WAY (its first point down) IS GIVEN UP AT THE KEY AND NOTHING IS LOST (real keys): {the wire is under way} {no wire under way, the no-connect in hand, the wires as before}; after a real press nothing in hand, one device more, a no-connect, no wire more" \
                [fact $kfacts wire] {1 {0 devices/noconn 1} 0 1 devices/noconn 0}
            check "N2410-M8 KEPT: A SYMBOL IN HAND IS GIVEN UP FIRST (a capacitor in hand by script, then the key, real keys): {the no-connect in hand, one device more than the sheet's}; after a real press nothing in hand and the one device put down is the no-connect" \
                [fact $kfacts inhand] {devices/capa {devices/noconn 1} 0 devices/noconn}
        }
        # ── a second window, a second tab, a tab made a window of its own ──
        group W {
            set TAB0 $::tabbed_interface
            set ::tabbed_interface 0 ; setup_tabbed_interface
            bench ; xschem zoom_full ; settle 4
            set d0 [devs]
            xschem new_schematic create {} [file join $scratch blk.sch] ; settle 10
            set w [xschem get current_win_path]
            if {$w eq {.drw} || $w eq {}} {
                puts "skip: N2410-W1 -- no second window was made here ([xschem get current_win_path])"
            } else {
                set has [regsub -all {\s+} [string trim [bind $w $SEQ]] { }]
                into $w
                set r [chord $ALL $w]
                set cur [xschem get current_win_path] ; set a [list [hand] [in_hand]]
                lassign [into $w 100 60] px py
                rk bd:1 w:60 bu:1 w:250 ; settle 10
                set there [devs]
                xschem new_schematic switch .drw {} 0 ; settle 4
                check "N2410-W1 A SECOND WINDOW (real keys, the real pointer in its canvas): its canvas has the line; the chord takes the no-connect in hand in THAT window; a real press puts it down on that window's sheet; the main window's sheet has nothing in hand and its devices as before" \
                    [list $has $r $cur $a $there [hand] [expr {[devs] eq $d0}]] \
                    [list {cadence::place_noconn; break} cadence::place_noconn $w {1 devices/noconn} {{R7 devices/res} {l1 devices/noconn}} 0 1]
            }
            tidy
            set ::tabbed_interface 1 ; setup_tabbed_interface ; settle 6
            bench ; xschem zoom_full ; settle 4
            xschem new_schematic create {} [file join $scratch blk.sch] ; settle 10
            set w [xschem get current_win_path]
            if {$w eq {.drw} || $w eq {}} {
                puts "skip: N2410-W2 N2410-W3 -- no second tab was made here ([xschem get current_win_path])"
            } else {
                into .drw
                set r [chord $ALL]
                set cur [xschem get current_win_path] ; set a [list [hand] [in_hand]]
                lassign [into .drw 100 60] px py
                rk bd:1 w:60 bu:1 w:250 ; settle 10
                set there [devs]
                xschem new_schematic switch .drw {} 0 ; settle 4
                check "N2410-W2 A SECOND TAB (real keys): the chord takes the no-connect in hand in the tab in front; a real press puts it down on that tab's sheet; the first tab's sheet has nothing in hand and its devices as before" \
                    [list $r $cur $a $there [hand] [expr {[devs] eq $d0}]] \
                    [list cadence::place_noconn $w {1 devices/noconn} {{R7 devices/res} {l1 devices/noconn}} 0 1]
                # that tab made a window of its own: it gets a canvas of its own
                xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; settle 4
                catch {xschem new_schematic detach $w} ; settle 30
                set cv {}
                foreach e [xschem windows] { if {[lindex $e 0] ne {.drw}} { set cv [lindex $e 0] } }
                if {$cv eq {} || ![winfo exists $cv] || [winfo toplevel $cv] eq {.}} {
                    puts "skip: N2410-W3 -- the tab was not made a window of its own here (canvas {$cv})"
                } else {
                    set has [regsub -all {\s+} [string trim [bind $cv $SEQ]] { }]
                    into $cv
                    set dw [devs]
                    set r [chord $ALL $cv]
                    set cur [xschem get current_win_path] ; set a [list [hand] [in_hand]]
                    rk k:Escape w:250 ; settle 8
                    set b [list [hand] [expr {[devs] eq $dw}]]
                    xschem new_schematic switch .drw {} 0 ; settle 4
                    check "N2410-W3 A TAB MADE A WINDOW OF ITS OWN (real keys, the real pointer in its canvas): its canvas has the line; the chord takes the no-connect in hand in that window; Escape gives it up there; the main window's sheet has nothing in hand and its devices as before" \
                        [list $has $r $cur $a $b [hand] [expr {[devs] eq $d0}]] \
                        [list {cadence::place_noconn; break} cadence::place_noconn $cv {1 devices/noconn} {0 1} 0 1]
                }
            }
            tidy
            set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; settle 6
        }
        # ── the session log ──
        set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
        if {$LOG eq {} || ![file exists $LOG]} {
            puts "skip: N2410-L1 N2410-L2 -- the session log is off here (run_suites.sh --logdir)"
        } else {
            group L {
                bench ; xschem zoom_full ; settle 4
                set d0 [devs]
                set l0 [string length [rfile $LOG]]
                into .drw
                chord $ALL
                lassign [into .drw 120 80] px py
                rk bd:1 w:60 bu:1 w:250 ; settle 10
                set after [devs]
                set lines {}
                foreach l [split [string range [rfile $LOG] $l0 end] \n] { if {$l ne {} && [string index $l 0] ne {#}} { lappend lines $l } }
                set inst {} ; foreach l $lines { if {[string match {xschem instance *} $l]} { lappend inst $l } }
                check "N2410-L1 THE PUT-DOWN WRITES ITS LINE (the session log): the chord and the press leave one line that makes a device, and it names the no-connect (lines that make a device; it names noconn)" \
                    [list [llength $inst] [regexp {noconn} [lindex $inst 0]]] {1 1}
                # the lines given again on the bench as saved end with the same devices
                bench ; settle 4
                set rc [catch { foreach l $lines { uplevel #0 $l } } err]
                catch {xschem abort_operation}
                check "N2410-L2 THE LOG GIVEN AGAIN ENDS AS THE SESSION ENDED: the lines of the chord and the press, carried out on the bench as saved, raise nothing and leave the devices the session had (the no-connect among them)" \
                    [list $rc [expr {[devs] eq $after}] [lindex [devs] end 1]] {0 1 devices/noconn}
            }
        }
    }
}

catch {after cancel $::box_timer}
catch {xschem abort_operation}
xschem set_modify 0
xschem clear force
if {$KID ne {}} { puts "KID end 1" ; flush stdout ; exit 0 }
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
