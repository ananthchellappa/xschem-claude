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
    netclean
}

# =============================================================================
# W and T: two windows, the hand goes to the other one while the alert is up
# =============================================================================
if {!$GUI} {
    foreach b {W T} {
        puts "skip: $b the netlist from the menu bar with the pointer entering the other window while the alert is up (no display: there is no second window, no pointer and no alert)"
        puts "skip: $b the same with a click, with the keyboard focus (mouse_follows_focus off), from `xschem netlist`, for the hierarchy list and the hierarchical print (no display)"
        puts "skip: $b the other window is repainted and usable afterwards (no display)"
    }
} else {

proc warp {w {x 80} {y 80}} { event generate $w <Motion> -warp 1 -x $x -y $y; update }
proc cur {} { xschem get current_win_path }
## bounded wait for a condition (an expression of the caller's globals)
proc wait_for {expr_ {ms 3000}} {
    set t0 [clock milliseconds]
    while {![uplevel #0 [list expr $expr_]]} {
        if {[clock milliseconds] - $t0 > $ms} { return 0 }
        update; after 20
    }
    return 1
}
## the pointer back in the first window, the keyboard there, that window current
proc park {} {
    warp .drw 60 300
    focus -force .drw; update
    wait_for {[xschem get current_win_path] eq {.drw} && [focus] eq {.drw}}
    if {[cur] ne {.drw}} { xschem new_schematic switch .drw; update }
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
            switch -- $visit {
                none  {}
                enter { warp $::O 80 80 }
                click { warp $::O 80 80
                        event generate $::O <ButtonPress-1> -x 80 -y 80
                        event generate $::O <ButtonRelease-1> -x 80 -y 80; update }
                focus { focus -force $::O; update; wait_for {[focus] eq $::O} }
                resize { wm geometry [winfo toplevel $::O] 560x440; update
                         wait_for {[winfo width [winfo toplevel $::O]] == 560} }
            }
            update
            set ::H_mid [list [cur] [file tail [xschem get schname]] [sem]]
            if {$row ne {}} {
                check "$row while the alert is up and the hand is in the other window ($visit), the window the walk was started in is still the current one, on the sheet the walk has reached, its count up" \
                    [list [lindex $::H_mid 0] [lindex $::H_mid 2]] {.drw 1}
            }
        }
        .alert.b1 invoke
    } elseif {[clock milliseconds] - $t0 > 30000} { set ::H_state timeout; return }
    set ::H_timer [after 50 [list hand $visit $row $t0]]
}
## one walk with one visit. start: menu | script | list | print
proc walk {start visit row} {
    set ::H_alerts 0; set ::H_mid {}; set ::H_state ok
    set ::H_start $start; set ::H_visit $visit
    netclean
    set ::H_timer [after 50 [list hand $visit $row [clock milliseconds]]]
    switch -- $start {
        menu   { .menubar invoke Netlist }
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
