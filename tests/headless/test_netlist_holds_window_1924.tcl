# test_netlist_holds_window_1924.tcl -- issue 1924: a walk of the hierarchy started
# from the dispatcher holds the window it was started in
# (doc/claude/issues/1924-*.md; window_hold() and window_release(), src/scheduler.c).
#
# What a user did: two xschem windows; Netlist on the menu bar of one, on a sheet
# with a symbol whose schematic is missing; the alert comes up; the pointer passes
# into the other window's canvas; OK. Every xschem window was gone (`free():
# invalid pointer`, exit 134).
#
# What each band holds:
#   S   the count (xschem get semaphore), on both arms: raised by one while the
#       netlister runs (read by the Tcl hook `netlist` the driver calls), as it
#       was found afterwards, also for a call made with the count already up, for
#       every format and option, for a netlist directory that cannot be made, for
#       the hierarchy list, the hierarchical print and hier_instances; the user's
#       netlist_postprocess hook runs with the window free; hier_instances still
#       refuses a busy window and leaves the count alone.
#       Inside the list, the print and hier_instances the count is raised too
#       (read by is_xschem_file, which load_schematic() asks for every sheet).
#   W   display arm, tabbed interface off, two windows. The gestures as a hand
#       makes them: the menu bar's Netlist entry invoked, the pointer warped (the
#       Enter is the X server's own), the alert's button invoked, a key sent with
#       the focus read back first.
#   T   the same with the tabbed interface on, the other window a detached tab.
#       In both bands, since the close pass: the other window covered and uncovered
#       while the alert is up shows afterwards the picture it showed before; the
#       close button of the netlisting window (the first window and a window of
#       its own, from the menu and from the n key) and Quit, pressed while the
#       alert is up, close nothing and say what to do; the same button closes the
#       window when no command is under way. Band S: a window opened from inside
#       the walk (row S11, window_release()'s way back).
#
# ROWS THE TREE BEFORE THE GUARD CANNOT SHOW RED: it does not fail them, it ends
# (the netlister returns into the other window and frees what is no block). Those
# rows say so in their names. On that tree the suite prints the FAIL of the row
# before (the window that is current while the alert is up) and dies at the row
# named, the first of them, so the later ones are never reached there.
# The red itself is kept by the batch: doc/claude/left_1915_batch/receipts/N-fix.md.
#
# REGISTERED IN BOTH LISTS: bands W and T need a display (two windows).
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_netlist_holds_window_1924
#   tests/headless/run_suites.sh test_netlist_holds_window_1924

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
set ::abortnames {}
proc group {name script} {
    if {[catch {uplevel 1 $script} e]} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        lappend ::abortnames $name
        incr ::fail
    }
}

set ::autosave_backup 0
set no_recent_files 1
set scratch [test_scratch netlist_holds_window_1924]
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder: `top` holds x1 (sub, a subcircuit symbol
# with NO schematic: the netlister's alert) and one wire; `other` is the sheet of
# the second window. `out` is the netlist directory.
# =============================================================================
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
file mkdir [file join $scratch lib] [file join $scratch out]
wfile [file join $scratch lib sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}"
wfile [file join $scratch top.sch] "$head\nN -200 100 -100 100 {lab=A}\nC {sub.sym} 0 0 0 0 {name=x1}"
wfile [file join $scratch other.sch] "$head\nN 0 0 100 0 {lab=B}"
lappend ::pathlist [file join $scratch lib]
set ::netlist_dir [file join $scratch out]
set TOP [file join $scratch top.sch]
set OTHER [file join $scratch other.sch]
## the same sheet as top under another name, for a second window that netlists
wfile [file join $scratch topb.sch] "$head\nN -200 100 -100 100 {lab=A}\nC {sub.sym} 0 0 0 0 {name=x1}"
set TOPB [file join $scratch topb.sch]
## an unreadable schematic for sub: the alert of the list and of the print, which
## load only a file that is there. Made for those rows and removed after them.
set SUBSCH [file join $scratch lib sub.sch]
proc sub_unreadable {on} {
    file delete -force $::SUBSCH
    if {$on} { wfile $::SUBSCH "$::head"; file attributes $::SUBSCH -permissions 0000 }
}
proc netfiles {} { lsort [glob -nocomplain -tails -directory $::netlist_dir *] }
proc netclean {} { foreach f [glob -nocomplain -directory $::netlist_dir *] { file delete -force $f } }
proc sem {} { xschem get semaphore }
## what the session window is told: the refusal of a close or of Quit is one line there
## (with a display; without one the engine says it on stderr and nothing is kept here)
set ::C_said {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo __ciw_echo_1924
    proc ciw_echo {line {tag {}}} {
        if {[string match "Close:*" $line] || [string match "Quit:*" $line]} { lappend ::C_said $line }
        __ciw_echo_1924 $line $tag
    }
}
set BUSY_CLOSE "Close: this window is busy, a dialog of the command under way in it is waiting for its answer. Answer the dialog first, then close the window."
set BUSY_CLOSE_WAIT "Close: this window is busy, a netlist, a print or a list of its hierarchy is under way in it. Close the window when that has ended."
set BUSY_QUIT "Quit: a window is busy, a dialog of the command under way in it is waiting for its answer. Answer the dialog first, then quit."
set BUSY_QUIT_WAIT "Quit: a window is busy, a netlist, a print or a list of its hierarchy is under way in it. Quit when that has ended."

# =============================================================================
# S: the count, both arms
# =============================================================================
group S {
    xschem load $TOP
    ## the Tcl hook the driver calls before it returns: what the count is INSIDE
    rename netlist __netlist_1924
    proc netlist {args} { lappend ::S_in [sem]; uplevel 1 [linsert $args 0 __netlist_1924] }
    set ::netlist_postprocess {set ::S_post [list [sem] [catch {xschem hier_instances} ::S_hi] [llength $::S_hi]]}
    set ::S_in {}; set ::S_post {}
    netclean
    if {$GUI} { set d [test_dialog_answer {.alert.b1} { set r [xschem netlist] }] } else { set r [xschem netlist] }
    check "S1 while the netlister runs its window is held: the count read by the Tcl hook `netlist` the driver calls, then the count after the command" \
        [list $::S_in [sem]] {1 0}
    check "S2 the user's netlist_postprocess hook runs with the window free, and `xschem hier_instances` asked from it answers (count, refused, sheets listed)" \
        $::S_post {0 0 1}
    check "S3 the netlist is written" [netfiles] {top.spice}
    unset ::netlist_postprocess

    ## a call made with the count already up (a netlist asked from inside a key's work)
    xschem set semaphore 1
    set ::S_in {}
    if {$GUI} { test_dialog_answer {.alert.b1} { xschem netlist } } else { xschem netlist }
    set after [sem]
    xschem set semaphore 0
    check "S4 a netlist asked with the count already at 1: 2 inside, 1 afterwards (left as it was found)" \
        [list $::S_in $after] {2 1}

    ## every format, and the options of the verb
    set got {}
    foreach {type opts} {spice {} spice -nohier spice -keep_symbols spice -noalert spice -internal
                         spice -messages spice -erc spectre {} vhdl {} verilog {} tedax {} spice {-noalert named.spice}} {
        xschem set netlist_type $type
        set ::S_in {}
        set cmd [concat {xschem netlist} $opts]
        if {$GUI} { test_dialog_answer {.alert.b1} { catch $cmd } } else { catch $cmd }
        lappend got [list $type $opts [lsort -unique $::S_in] [sem]]
    }
    xschem set netlist_type spice
    set exp {}
    foreach {type opts} {spice {} spice -nohier spice -keep_symbols spice -noalert spice -internal
                         spice -messages spice -erc spectre {} vhdl {} verilog {} tedax {} spice {-noalert named.spice}} {
        lappend exp [list $type $opts 1 0]
    }
    check "S5 each format and each option of `xschem netlist`: 1 inside, 0 afterwards" $got $exp

    ## the error return: a netlist directory that cannot be made (it lies under a file)
    set save $::netlist_dir
    set ::netlist_dir [file join $TOP nodir]
    set ::S_in {}
    set r [xschem netlist -noalert]
    set got [list $r $::S_in [sem]]
    set ::netlist_dir $save
    check "S6 a netlist directory that cannot be made: the answer is 1, the driver did not run, the count is 0" $got {1 {} 0}

    rename netlist {}
    rename __netlist_1924 netlist

    ## the hierarchy list and the hierarchical print
    set l [xschem list_hierarchy]
    set a [sem]
    xschem set semaphore 1
    xschem list_hierarchy
    set b [sem]
    xschem set semaphore 0
    check "S7 `xschem list_hierarchy`: it lists the sheet, the count is 0 afterwards, and 1 when it was 1" \
        [list [string match "*top.sch*" $l] $a $b] {1 0 1}
    set ps [file join $scratch out h.ps]
    xschem hier_psprint $ps
    set a [sem]
    xschem set semaphore 1
    xschem hier_psprint $ps
    set b [sem]
    xschem set semaphore 0
    check "S8 `xschem hier_psprint`: the file is written, the count is 0 afterwards, and 1 when it was 1" \
        [list [file exists $ps] $a $b] {1 0 1}

    ## hier_instances: answers on a free window, refuses a busy one as before
    set rc0 [catch {xschem hier_instances} h0]
    set a [sem]
    xschem set semaphore 1
    set rc1 [catch {xschem hier_instances} h1]
    set b [sem]
    xschem set semaphore 0
    check "S9 `xschem hier_instances`: answers on a free window (count 0 after); a busy window is refused with the sentence that names the way out, the count left at 1" \
        [list $rc0 [llength $h0] $a $rc1 [string match "*the window is busy; ask again*" $h1] $b] {0 1 0 1 1 1}

    ## INSIDE the list, the print and hier_instances: load_schematic() asks the Tcl proc
    ## is_xschem_file about every sheet it loads, and these walks load the sheet of a
    ## block that has one (top2 holds x1, a sub2, and sub2 has its schematic)
    wfile [file join $scratch lib sub2.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}"
    wfile [file join $scratch lib sub2.sch] "$head\nN 0 0 100 0 {lab=C}"
    wfile [file join $scratch top2.sch] "$head\nC {sub2.sym} 0 0 0 0 {name=x1}"
    xschem load [file join $scratch top2.sch]
    rename is_xschem_file __ixf_1924
    proc is_xschem_file {args} { lappend ::S_in [sem]; uplevel 1 [linsert $args 0 __ixf_1924] }
    set got {}
    foreach {what cmd} [list list {xschem list_hierarchy} print [list xschem hier_psprint $ps] instances {xschem hier_instances}] {
        set ::S_in {}
        set rc [catch $cmd r]
        lappend got [list $what $rc [lsort -unique $::S_in] [sem]]
    }
    rename is_xschem_file {}
    rename __ixf_1924 is_xschem_file
    check "S10 while the hierarchy list, the hierarchical print and hier_instances load the sheet of a block their window is held: the count read by is_xschem_file, which load_schematic() asks for every sheet (answered, inside, afterwards)" \
        $got {{list 0 1 0} {print 0 1 0} {instances 0 1 0}}
    xschem load $TOP

    ## A WINDOW OPENED FROM INSIDE THE WALK: the Tcl proc `netlist` opens one, so another
    ## window is current when the driver returns. The count is lowered on the window the
    ## netlist was asked in, and that window is the current one again (window_release()).
    set w0 [xschem get current_win_path]
    set ::S_mid {}
    rename netlist __netlist_1924
    proc netlist {args} {
        set r [uplevel 1 [linsert $args 0 __netlist_1924]]
        if {$::S_mid eq {}} {
            xschem load_new_window $::OTHER
            set ::S_mid [list [xschem get current_win_path] [sem] [file tail [xschem get schname]]]
        }
        return $r
    }
    if {$GUI} { test_dialog_answer {.alert.b1} { xschem netlist } } else { xschem netlist }
    set after [list [expr {[xschem get current_win_path] eq $w0}] [file tail [xschem get schname]] [xschem get currsch] [sem]]
    rename netlist {}
    rename __netlist_1924 netlist
    set neww [lindex $::S_mid 0]
    set s2 -
    if {$neww ne {} && $neww ne $w0} {
        xschem new_schematic switch $neww
        set s2 [sem]
        xschem set_modify 0
        xschem new_schematic destroy $neww {}
        if {$GUI} { update }
    }
    check "S11 a window opened from inside the walk is the current one when the driver returns (its sheet, its count 0): afterwards the window the netlist was asked in is the current one again, on its sheet at the top, its count lowered to 0, and the opened window's count is 0" \
        [list [expr {$neww ne {} && $neww ne $w0}] [lrange $::S_mid 1 2] $after $s2] {1 {0 other.sch} {1 top.sch 0 0} 0}
    check "S11 fixture: after the opened window was closed the first one is current again" [xschem get current_win_path] $w0

    ## a verb that refuses a busy window, asked from inside a replacement of that proc:
    ## `xschem descend` answers 0 and says why
    set ::S_desc {}
    rename netlist __netlist_1924
    proc netlist {args} {
        set r [uplevel 1 [linsert $args 0 __netlist_1924]]
        if {$::S_desc eq {}} { set ::S_desc [list [xschem descend -inst x1] [lindex [xschem get descend_error] 0] [xschem get currsch]] }
        return $r
    }
    if {$GUI} { test_dialog_answer {.alert.b1} { xschem netlist } } else { xschem netlist }
    rename netlist {}
    rename __netlist_1924 netlist
    check "S12 `xschem descend` asked from inside a replacement of the proc `netlist` (the window is held): it answers 0, `xschem get descend_error` says busy, and the walk stays on its sheet" \
        [list $::S_desc [xschem get currsch] [sem]] {{0 busy 0} 0 0}

    ## A TAB THAT IS INSIDE A WALK IS NOT CLOSED: the three doors asked from inside the walk
    ## (a replacement of the proc `netlist`; no dialog is up then): the tab's own destroy
    ## (destroy_tab()), `xschem exit closewindow` (the exit arm) and Quit, which asks first.
    ## The mark is xschem get walk_hold, not the count.
    set tabs0 $::tabbed_interface
    set ::tabbed_interface 1
    if {$GUI} { setup_tabbed_interface; update }
    set mark0 [xschem get walk_hold]
    xschem load_new_window $TOPB
    if {$GUI} { update }
    set tabw [xschem get current_win_path]
    set n0 [xschem new_schematic ntabs]
    set ::S_doors {}
    netclean
    rename netlist __netlist_1924
    proc netlist {args} {
        set r [uplevel 1 [linsert $args 0 __netlist_1924]]
        if {$::S_doors eq {}} {
            set ::C_said {}
            set m [xschem get walk_hold]
            xschem new_schematic destroy [xschem get current_win_path] {}
            set a [xschem new_schematic ntabs]
            xschem exit closewindow
            set b [xschem new_schematic ntabs]
            quit_xschem
            set c [xschem new_schematic ntabs]
            set ::S_doors [list $m $a $b $c [xschem get current_win_path] $::C_said]
        }
        return $r
    }
    if {$GUI} { test_dialog_answer {.alert.b1} { xschem netlist } } else { xschem netlist }
    rename netlist {}
    rename __netlist_1924 netlist
    ## without a display the engine's two lines go to stderr; Quit's is the Tcl side's
    set said [expr {$GUI ? [list $BUSY_CLOSE_WAIT $BUSY_CLOSE_WAIT $BUSY_QUIT_WAIT] : [list $BUSY_QUIT_WAIT]}]
    check "S13 fixture: the tabbed interface is on, the second sheet is a tab, no window is inside a walk" \
        [list $::tabbed_interface [expr {$tabw ne {.drw}}] $n0 $mark0] {1 1 1 0}
    check "S13 from inside a netlist in a tab, with no dialog up: the tab's own destroy, `xschem exit closewindow` and Quit close nothing (one window is inside a walk; the tabs after each; the tab is still the current one), and each says so in the session window with the words for a wait" \
        $::S_doors [list 1 $n0 $n0 $n0 $tabw $said]
    check "S13 afterwards no window is inside a walk, the count is 0, the netlist is written, and the same destroy closes the tab" \
        [list [xschem get walk_hold] [sem] [netfiles] \
              [expr {[xschem set_modify 0] eq {} ? {} : {}}] [xschem new_schematic destroy $tabw {}] \
              [xschem new_schematic ntabs] [xschem get current_win_path]] [list 0 0 topb.spice {} [expr {$n0 - 1}] [expr {$n0 - 1}] .drw]
    set ::tabbed_interface $tabs0
    if {$GUI} { setup_tabbed_interface; update }
    xschem load $TOP
    netclean
}

# =============================================================================
# W and T: two windows, the hand goes to the other one while the alert is up
# =============================================================================
if {!$GUI} {
    foreach b {W T} {
        puts "skip: $b the netlist from the menu bar with the pointer entering the other window while the alert is up (no display: there is no second window, no pointer and no alert)"
        puts "skip: $b the same with a click, with the keyboard focus (mouse_follows_focus off), from `xschem netlist`, for the hierarchy list and the hierarchical print (no display)"
        puts "skip: $b the other window is usable afterwards, and shows the picture it showed before when it was covered and uncovered while the alert was up (no display: there are no pixels)"
        puts "skip: $b the close button of the netlisting window, a forced close, and Quit, while the alert is up (no display: there is no close button and no alert)"
        puts "skip: $b the close button of a window under a foreground wait, under ASE-L's wait and with the count up (no display: there is no close button)"
    }
} else {

proc warp {w {x 80} {y 80}} { event generate $w <Motion> -warp 1 -x $x -y $y; update }
proc cur {} { xschem get current_win_path }
## the widget under the pointer: a visit that did not take place must not pass
proc ptr_win {} { winfo containing [winfo pointerx .] [winfo pointery .] }
## the pixels of a canvas, as the screen has them
set HAVE_IMPORT [expr {[auto_execok import] ne {}}]
proc shot {w} { update; lindex [exec sh -c "import -silent -window [winfo id $w] rgb:- | md5sum"] 0 }
## the canvas of the window that netlists (the first window, unless a row says otherwise)
set ::NW .drw
proc nw_menubar {} { expr {$::NW eq {.drw} ? {.menubar} : "[winfo toplevel $::NW].menubar"} }
## bounded wait for a condition (an expression of the caller's globals)
proc wait_for {expr_ {ms 3000}} {
    set t0 [clock milliseconds]
    while {![uplevel #0 [list expr $expr_]]} {
        if {[clock milliseconds] - $t0 > $ms} { return 0 }
        update; after 20
    }
    return 1
}
## the pointer back in the netlisting window, the keyboard there, that window current
proc park {} {
    warp $::NW 60 300
    focus -force $::NW; update
    wait_for {[xschem get current_win_path] eq $::NW && [focus] eq $::NW}
    if {[cur] ne $::NW} { xschem new_schematic switch $::NW; update }
}
## the count of the other window, read there, and back
proc sem_other {} {
    xschem new_schematic switch $::O; set s [sem]
    xschem new_schematic switch .drw
    return $s
}
## what the first window is, for an "as it was" row
proc winstate {} {
    list [cur] [file tail [xschem get schname]] [xschem get currsch] [lsort [xschem selected_set]] \
         [xschem get xorigin] [xschem get yorigin] [xschem get zoom]
}
## The poll that plays the hand while the walk waits in its alert: when the alert's
## button is on the screen the visit is made, the row of "who is current while the
## alert is up" is printed (it is the last line the tree before the guard prints),
## and the button is pressed. Later alerts of the same walk are pressed unvisited.
proc hand {visit row t0} {
    if {[winfo exists .alert.b1] && [winfo viewable .alert.b1]} {
        incr ::H_alerts
        if {$::H_alerts == 1} {
            ## ::H_done: the visit took place (read where the pointer or the focus IS)
            set ::H_done 1
            switch -- $visit {
                none  {}
                enter { warp $::O 80 80; set ::H_done [expr {[ptr_win] eq $::O}] }
                click { warp $::O 80 80
                        event generate $::O <ButtonPress-1> -x 80 -y 80
                        event generate $::O <ButtonRelease-1> -x 80 -y 80; update
                        set ::H_done [expr {[ptr_win] eq $::O}] }
                focus { focus -force $::O; update; set ::H_done [wait_for {[focus] eq $::O}] }
                resize { wm geometry [winfo toplevel $::O] 560x440; update
                         set ::H_done [wait_for {[winfo width [winfo toplevel $::O]] == 560}] }
                cover { ## another window covers the other xschem window and goes away
                        toplevel .cover -bg red; wm overrideredirect .cover 1
                        wm geometry .cover 520x460+790+30; raise .cover; update
                        set covered [wait_for {[shot $::O] ne $::P_ref}]
                        destroy .cover; update
                        ## the cover is gone and the alert is still up: is the window unpainted?
                        set ::P_owed [expr {[shot $::O] ne $::P_ref}]
                        set ::H_done [list $covered $::P_owed] }
                forceclose { ## a script's forced close of the netlisting window, another window open
                        set ::C_said {}
                        catch {xschem exit closewindow force}; update
                        set ::H_done [list [winfo exists $::NW] $::C_said] }
                close { ## the close button of the netlisting window: its window manager protocol
                        set ::C_said {}
                        catch {uplevel #0 [wm protocol [winfo toplevel $::NW] WM_DELETE_WINDOW]}; update
                        set ::H_done [list [winfo exists $::NW] $::C_said] }
                quit  { set ::C_said {}
                        catch {quit_xschem}; update
                        set ::H_done [list [winfo exists $::NW] [winfo exists $::O] $::C_said] }
            }
            update
            set ::H_mid [list [cur] [file tail [xschem get schname]] [sem]]
            if {$row ne {}} {
                switch -- $visit {
                    close   { set what "the close button of the netlisting window is pressed: the window is there, the session window has the one line that says what to do"; set exp [list 1 [list $::BUSY_CLOSE]] }
                    forceclose { set what "`xschem exit closewindow force` is asked with another window open: the window is there, the session window has the one line"; set exp [list 1 [list $::BUSY_CLOSE]] }
                    quit    { set what "Quit is asked: both windows are there and the session window has the one line that says what to do"; set exp [list 1 1 [list $::BUSY_QUIT]] }
                    cover   { set what "another window covered the other xschem window (its picture was not the one from before) and went away, and the window is still unpainted then"; set exp {1 1} }
                    default { set what "the hand is in the other window ($visit: read from where the pointer, the focus or the size is)"; set exp 1 }
                }
                ## a key's work holds the window too (callback()): 2 on that road
                check "$row while the alert is up, $what, and the window the walk was started in is still the current one, its count up" \
                    [list [lindex $::H_mid 0] [lindex $::H_mid 2] $::H_done] [list $::NW [expr {$::H_start eq {key} ? 2 : 1}] $exp]
            }
        }
        .alert.b1 invoke
    } elseif {[clock milliseconds] - $t0 > 30000} { set ::H_state timeout; return }
    set ::H_timer [after 50 [list hand $visit $row $t0]]
}
## one walk with one visit. start: menu | key (n typed on the canvas) | script | list | print
proc walk {start visit row} {
    set ::H_alerts 0; set ::H_mid {}; set ::H_state ok
    set ::H_start $start; set ::H_visit $visit
    netclean
    set ::H_timer [after 50 [list hand $visit $row [clock milliseconds]]]
    switch -- $start {
        menu   { [nw_menubar] invoke Netlist }
        key    { event generate $::NW <Key> -keysym n }
        script { xschem netlist }
        list   { set ::H_list [xschem list_hierarchy] }
        print  { xschem hier_psprint [file join $::scratch out h.ps] }
    }
    after cancel $::H_timer
    update
}
## the rows after one walk. `files`: what the walk writes into the netlist directory
proc after_walk {row what before files {alerts 1}} {
    set old {}
    if {$::H_visit ne {none}} {
        if {$::H_start in {list print}} { set old " (the tree before the guard came back in the OTHER window, its level at -1, and ended at the next read: signal 11)" } \
        else { set old " (THE TREE BEFORE THE GUARD ENDS HERE: free(): invalid pointer, exit 134)" }
    }
    check "$row $what: xschem is alive$old, every alert was answered, and the first window is the current one on its sheet with its selection and its view" \
        [list $::H_state $::H_alerts [winstate]] [list ok $alerts $before]
    check "$row $what: what the walk writes is written" [netfiles] $files
    check "$row $what: the count is 0 in both windows" [list [sem] [sem_other]] {0 0}
    ## the user's next actions: back in the first window, Delete takes what is selected
    ## there and nothing of the other window's sheet; then the other window takes the pointer
    park
    set n0 [xschem get instances]
    event generate .drw <Key> -keysym Delete; update
    set n1 [xschem get instances]
    xschem undo; update
    ## the fixture of the next row: the Delete took the selection with it
    xschem unselect_all; xschem select instance x1
    warp $::O 80 80
    wait_for {[xschem get current_win_path] eq $::O}
    set o [list [cur] [file tail [xschem get schname]] [xschem get wires] [sem]]
    park
    check "$row $what: the user's next Delete in the first window takes its selected instance (1 to 0, undone and selected again after), and the pointer entering the other window makes that one current, its sheet whole" \
        [list $n0 $n1 [xschem get instances] [lsort [xschem selected_set]] $o] [list 1 0 1 x1 [list $::O other.sch 1 0]]
}
## the second window again, on the sheet that netlists, after a row closed it: it is the
## netlisting window (::NW) and the first one is the other (::O)
proc reopen_second {tabs} {
    xschem load_new_window $::TOPB; update
    set w [cur]
    if {$tabs} { tab_ctx_cmd .tabs.[lindex [split $w .] 1] detach; update; set w [cur] }
    wm geometry [winfo toplevel $w] 500x400+800+50; update
    set ::NW $w; set ::O .drw
}
## the two windows of a band: the first on `top` with x1 selected and a view of its own
proc two_windows {tabs} {
    catch {xschem new_schematic switch .drw}; update
    foreach w [xschem windows] {
        set c [lindex $w 0]
        if {$c eq {.drw}} continue
        catch { xschem new_schematic switch $c; xschem set_modify 0; xschem new_schematic destroy $c {} }
    }
    update
    set ::tabbed_interface $tabs; setup_tabbed_interface; update
    xschem load $::TOP; wm geometry . 700x500+50+50; update
    xschem load_new_window $::OTHER; update
    set ::O [cur]
    if {$tabs} {
        ## the tab menu's Detach to window entry, by its own command
        tab_ctx_cmd .tabs.[lindex [split $::O .] 1] detach; update
        set ::O [cur]
    }
    wm geometry [winfo toplevel $::O] 500x400+800+50; update
    park
    xschem zoom_box -300 -200 200 200; update
    xschem unselect_all
    xschem select instance x1
    return [list $::O [winfo exists $::O] [winfo toplevel $::O]]
}

foreach {B tabs} {W 0 T 1} {
    group $B {
        set made [two_windows $tabs]
        check "$B fixture: two windows, the second with a canvas of its own (tabbed interface $tabs), the first current with x1 selected" \
            [list [lindex $made 1] [expr {[lindex $made 2] ne {.}}] [cur] [lsort [xschem selected_set]] $::mouse_follows_focus] {1 1 .drw x1 1}
        set before [winstate]

        ## the control: nothing in between
        walk menu none {}
        after_walk ${B}0 "Netlist from the menu bar, the alert answered, no visit (the control: this ended well before too)" $before {top.spice}

        ## the user's gesture
        walk menu enter ${B}1
        after_walk ${B}2 "Netlist from the menu bar, the pointer ENTERS the other window's canvas while the alert is up, OK" $before {top.spice}

        walk menu click ${B}3
        after_walk ${B}4 "the same with a CLICK in the other window" $before {top.spice}

        walk script enter ${B}5
        after_walk ${B}6 "`xschem netlist` (a toolbar button, a script), the pointer enters the other window" $before {top.spice}

        ## the keyboard focus decides when mouse_follows_focus is off
        set ::mouse_follows_focus 0
        walk menu focus ${B}7
        set ::mouse_follows_focus 1
        after_walk ${B}8 "mouse_follows_focus off, the other window's canvas is given the keyboard focus while the alert is up" $before {top.spice}

        ## THE PICTURE of the other window: covered and uncovered while the alert is up, it
        ## is not repainted then (the first window is held); when the netlist has ended it
        ## shows what it showed before (windows_redraw_owed(), src/xinit.c). Before the
        ## resize rows: a window resized while it is not the current one keeps the engine's
        ## old size (issue 1924, Open), and its picture is then not the one from before
        if {!$::HAVE_IMPORT} {
            puts "skip: $B the other window's picture after a netlist during which it was covered and uncovered (no `import` on PATH to read a window's pixels)"
        } else {
            park
            set ::P_ref [shot $::O]
            set ::P_owed 0
            walk menu cover ${B}P1
            set same [wait_for {[shot $::O] eq $::P_ref}]
            if {!$::P_owed} { puts "note: $B the X server kept the covered window's content: row ${B}P2 holds no repaint" }
            check "${B}P2 Netlist from the menu bar, the other window covered and uncovered while the alert is up: when the netlist has ended the other window shows the picture it showed before, with the pointer where it was" \
                [list $::H_state $::H_alerts [cur] $same] {ok 1 .drw 1}
        }

        ## the other window resized by its border while the alert is up. Its Expose is not
        ## served while the first window is held (as under a key's dialog); the row holds
        ## that the window takes the pointer and draws afterwards. Its picture in between
        ## is not asserted (issue 1924, Open)
        walk menu resize ${B}9
        after_walk ${B}10 "the other window RESIZED by its border while the alert is up" $before {top.spice}
        warp $::O 80 80
        wait_for {[xschem get current_win_path] eq $::O}
        set rc [catch {xschem zoom_full; update; xschem redraw; update} e]
        set got [list [cur] $rc [file tail [xschem get schname]] [xschem get wires] [sem]]
        park
        check "${B}11 after that, the pointer in the resized window and a full zoom and a redraw there: it is current, on its sheet, nothing is raised, its count is 0" \
            $got [list $::O 0 other.sch 1 0]

        ## the siblings: the hierarchy list and the hierarchical print load only a
        ## sheet that is there, so their alert is the one of a sheet that cannot be read
        sub_unreadable 1
        if {[file readable $::SUBSCH]} {
            puts "skip: $B the hierarchy list and the hierarchical print with the pointer entering the other window (a file with no read permission is readable here: the alert cannot be raised)"
        } else {
            walk list enter ${B}12
            after_walk ${B}13 "`xschem list_hierarchy`, the pointer enters the other window while the alert of the unreadable sheet is up" $before {}
            check "${B}14 the list names the top sheet" [string match "*top.sch*" $::H_list] 1
            walk print enter ${B}15
            after_walk ${B}16 "`xschem hier_psprint`, the pointer enters the other window while the first of its two alerts is up" $before {h.ps} 2
        }
        sub_unreadable 0

        ## THE CLOSE BUTTON OF THE NETLISTING WINDOW while its alert is up, and Quit
        walk menu close ${B}19
        check "${B}20 Netlist from the menu bar, the close button of that same window pressed while the alert is up, OK: xschem is alive (THE TREE BEFORE THIS GUARD ENDS HERE: free(): invalid pointer, exit 134), the netlist is written, the window is there and current at its top sheet, the count is 0 in both windows" \
            [list $::H_state $::H_alerts [netfiles] [winfo exists .drw] [cur] [xschem get currsch] [sem] [sem_other]] {ok 1 top.spice 1 .drw 0 0 0}
        park
        walk key close ${B}21
        check "${B}22 the same with the netlist started by the n key" \
            [list $::H_state $::H_alerts [netfiles] [winfo exists .drw] [cur] [xschem get currsch] [sem] [sem_other]] {ok 1 top.spice 1 .drw 0 0 0}
        park
        walk menu quit ${B}23
        check "${B}24 Quit asked while the alert of a netlist from the menu bar is up (row ${B}23 holds the line it says): nothing is closed, xschem is alive, the netlist is written, the count is 0 in both windows" \
            [list $::H_state $::H_alerts [netfiles] [winfo exists .drw] [winfo exists $::O] [cur] [sem] [sem_other]] [list ok 1 top.spice 1 1 .drw 0 0]

        ## the netlisting window is the SECOND one (a window of its own): its close button
        ## runs another door (xschem new_schematic destroy <window>)
        set first .drw
        xschem new_schematic switch $::O; xschem set_modify 0
        xschem load $::TOPB; update
        set ::NW $::O; set ::O $first
        park
        walk menu close ${B}25
        check "${B}26 the second window netlists (from its own menu bar) and its close button is pressed while the alert is up: alive (the tree before this guard ends here too), written, the window is there and current at its top sheet, the count is 0 in both windows" \
            [list $::H_state $::H_alerts [netfiles] [winfo exists $::NW] [cur] [xschem get currsch] [sem] [sem_other]] [list ok 1 topb.spice 1 $::NW 0 0 0]
        park
        walk key close ${B}27
        check "${B}28 the same with the netlist started by the n key in the second window" \
            [list $::H_state $::H_alerts [netfiles] [winfo exists $::NW] [cur] [xschem get currsch] [sem] [sem_other]] [list ok 1 topb.spice 1 $::NW 0 0 0]
        park
        walk menu forceclose ${B}30
        check "${B}31 `xschem exit closewindow force` asked for the netlisting window while its alert is up and another window is open: alive, written, the window is there and current, no window is inside a walk afterwards" \
            [list $::H_state $::H_alerts [netfiles] [winfo exists $::NW] [cur] [sem] [xschem get walk_hold]] [list ok 1 topb.spice 1 $::NW 0 0]

        ## THE COUNT ALONE STOPS NO CLOSE (the repair of the close pass: the refusal asks the
        ## mark of a walk). Under a foreground wait, under ASE-L's wait for a run, and with
        ## the count up as a file dialog or the text dialog holds it, the close button of
        ## the window closes it, as it did before the close pass, and no line is said.
        ## Each row opens the second window again (reopen_second).
        set got {}
        foreach state {fgwait asewait count forced} {
            park
            set ::C_said {}; set ::X_mid {}
            set top2 [winfo toplevel $::NW]
            xschem set_modify 0
            set press {set ::X_mid [list [sem] [xschem get walk_hold]]; catch {uplevel #0 [wm protocol [winfo toplevel $::NW] WM_DELETE_WINDOW]}; update}
            switch -- $state {
                fgwait  { after 300 $press; execute_wait 0 sleep 1 }
                asewait { catch {ase::wait -1}
                          if {[info commands ase::wait] eq {}} { set ::X_mid {1 0}; catch {uplevel #0 [wm protocol $top2 WM_DELETE_WINDOW]}; update } \
                          else { set id [execute 0 sleep 1]; after 300 $press; ase::wait $id } }
                count   { xschem set semaphore 1; uplevel #0 $press }
                forced  { xschem set semaphore 1; set ::X_mid [list [sem] [xschem get walk_hold]]; catch {xschem exit closewindow force}; update }
            }
            update
            lappend got [list $state $::X_mid [expr {![winfo exists $top2]}] $::C_said]
            ## the wait ended in another window than it began in: its count is put right
            catch {xschem new_schematic switch .drw}; xschem set semaphore 0
            set ::NW .drw; park
            reopen_second $tabs
        }
        check "${B}32 the count is up and no walk is under way: under a foreground wait, under ASE-L's wait for a run, with the count raised as a dialog raises it, the close button closes the window, and so does `xschem exit closewindow force` (the count and the mark while it was pressed, the window gone, nothing said about a busy window)" \
            $got {{fgwait {1 0} 1 {}} {asewait {1 0} 1 {}} {count {1 0} 1 {}} {forced {1 0} 1 {}}}

        ## a window that is not busy closes as it always did: the same button, pressed now
        park
        set ::C_said {}
        set top2 [winfo toplevel $::NW]
        xschem set_modify 0
        catch {uplevel #0 [wm protocol $top2 WM_DELETE_WINDOW]}; update
        set gone [expr {![winfo exists $top2]}]
        set ::NW .drw
        park
        check "${B}29 the same close button pressed when no command is under way closes the window, with no line about a busy window, and the first window is the current one" \
            [list $gone $::C_said [cur] [file tail [xschem get schname]]] {1 {} .drw top.sch}
    }
}
set ::tabbed_interface 0
catch {
    xschem new_schematic switch .drw
    foreach w [xschem windows] {
        set c [lindex $w 0]
        if {$c ne {.drw}} { xschem new_schematic switch $c; xschem set_modify 0; xschem new_schematic destroy $c {} }
    }
}
}

sub_unreadable 0
check "EVERY band above this one RAN TO ITS END (names of any abandoned band)" \
    [list [llength $::abortnames] $::abortnames] {0 {}}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
