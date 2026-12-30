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
set suite_name noconn_key_2410
set scratch [test_scratch $suite_name]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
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
        puts "skip: N2410-K0 -- the chord without the key file needs real keys (no XTEST on this display, or no python3: $probe)"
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
    # a session whose libraries hold no such symbol: the lookup answers nothing
    if {$HAVE} {
        rename cadence::noconn_symbol cadence::noconn_symbol_kept
        proc cadence::noconn_symbol {} { return {} }
        set said {}
        if {[llength [info commands ciw_echo]]} { rename ciw_echo ciw_echo_kept ; proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return } }
        set rc [catch {cadence::place_noconn} err]
        if {[llength [info commands ciw_echo_kept]]} { rename ciw_echo {} ; rename ciw_echo_kept ciw_echo }
        rename cadence::noconn_symbol {} ; rename cadence::noconn_symbol_kept cadence::noconn_symbol
        check "N2410-H4 A SESSION WITH NO SUCH SYMBOL: one sentence in the Command window names what is missing; nothing is raised, nothing is in hand, the sheet is as it was" \
            [list $rc $said [hand] [expr {[devs] eq $d0}]] [list 0 [list {no no-connect symbol: the libraries of this session hold no devices/noconn}] 0 1]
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

# ── a display, real keys, the key file sourced ──────────────────────────────────────────
if {!$GUI} {
    puts "skip: N2410-K0 N2410-B1 N2410-K1 N2410-K2 N2410-K3 N2410-K4 N2410-K5 N2410-K6 N2410-K7 N2410-K8 N2410-K9 N2410-K10 N2410-W1 N2410-W2 N2410-W3 N2410-L1 N2410-L2 -- the canvas's bindings, real keys, a second window and tabs need a display"
} else {
    group B {
        check "N2410-B1 THE CANVAS HAS THE LINE once the key file is read (what the main canvas runs for the chord)" \
            [regsub -all {\s+} [string trim [bind .drw $SEQ]] { }] {cadence::place_noconn; break}
    }
    if {!$XT} {
        puts "skip: N2410-K1 N2410-K2 N2410-K3 N2410-K4 N2410-K5 N2410-K6 N2410-K7 N2410-K8 N2410-K9 N2410-K10 N2410-W1 N2410-W2 N2410-W3 N2410-L1 N2410-L2 -- real keys need XTEST on an Xvfb of this machine and python3 ($probe)"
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
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
