# test_walks_leave_window_1916.tcl -- issue 1916: a hierarchy walk and Netlist and
# Run leave the design window as they found it (items 1, 3, 5, 6 and 7 of issue
# 1915; doc/claude/issues/1916-*.md).
#
# What each band holds, in the user's words where there are any:
#   L   `xschem list_hierarchy` (item 3): the selection, the zoom and origin, the
#       line width and its floor (also a width set by hand), the directory of the
#       sheet, the boxes of the instances and the colours of the Netlist and
#       Simulate buttons are those of before; nothing is drawn, and the user's
#       next redraw gives the picture from before the list; the user's next
#       Delete takes what was selected. Both undo engines.
#   P   the hierarchical print, the same walk (the sweep item 3 asks for): the
#       same words, and the window shows the picture it showed BEFORE the print,
#       as the print left it and after a redraw (every line was drawn thicker
#       after a print: the floor of the line width, xschem get min_lw).
#   C   a hierarchical print given up at the file dialog (display arm): the same.
#   V   the print of ONE sheet (`xschem print`, every verb that hands the window
#       back with a line width: the two whole-sheet prints and the sized pictures
#       in ps, pdf, svg and png): the line width and its floor after the print and
#       at the user's next zoom are those of before. And the same for the view
#       that shows only the probes (`xschem only_probes`), the one other caller
#       that gave the window its width back by its figure.
#   R   the round trip of ase::with_design_current (item 1): asked from a lower
#       sheet, the user is on the same sheet with the same zoom, origin and
#       selection. Driven directly on both arms (one and two levels down, a sheet
#       with an unsaved edit, a script that raises) and through the doors on the
#       display arm (Netlist > Recreate, Netlist and Run with the simulator found
#       on PATH). The end of the trip gives nothing to another sheet, nor to the
#       same block's sheet reached through another instance, nor to another
#       WINDOW on the same sheet when the trip's own window was closed in the
#       middle. The boxes of the instances: kept on a saved sheet, measured again
#       on a sheet with an unsaved edit (a limit, recorded with its size).
#   H   `xschem hier_instances`: it refuses while a selection box is being
#       dragged, naming the way out (item 5), and a sheet reached under two
#       spellings is listed once, whether it is the top or a lower one (item 6);
#       Find in design's lookup (ase::ui::var_find_order) reads such a list whole
#       when the sheet shown was opened by a symbolic link.
#   N   `xschem netlist -internal` with a netlist directory that cannot be written
#       (item 7): the answer, the buttons, and the directory setting. With a
#       directory that cannot be made, `-noalert` raises no modal box and the
#       answer says what failed. And the
#       user's Undo and Redo history on both sides of a netlist (`n_hist`): one
#       that cannot open its file, a current-level one that writes its file
#       (`xschem netlist -nohier`, and Shift-N by its key on the display arm) and
#       a hierarchical one, each of the five formats, both undo engines.
#
# Rows read the window AFTER the walk and after the user's next action, not the
# value the call returned. Every "as it was" row has its fixture row: the thing is
# away from its resting value before the walk (TEST_LESSONS.md, section 1).
#
# REGISTERED IN BOTH LISTS: band C, the doors of band R, the pictures and the
# Shift-N key need a display.
#
# Standalone from the repo ROOT, armed (throwaway HOME, never $DISPLAY):
#   tests/headless/run_suites.sh --nogui test_walks_leave_window_1916
#   tests/headless/run_suites.sh test_walks_leave_window_1916

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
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

set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch walks_leave_window_1916]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# =============================================================================
# THE FIXTURE: a library `colib` in the scratch folder and a second one,
# `colib2`, in a folder of its own, for the block inside the block: the walk ends
# in another directory than the one it started in.
#   tb    V1, R1, x1 and x2 (blk), R9 far from the rest (the whole sheet is much
#         larger than the box the rows zoom to)
#   blk   R1, R3, xs (sub, in colib2), the nets A, MID and B
#   sub   R1
# The design simulates (an operating point), for the Netlist and Run rows.
# =============================================================================
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
proc fx_sym {file} {
    set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
    append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
    append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
    append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
    append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
    wfile [file join $::scratch $file] $t
}
file mkdir [file join $scratch lib2]
fx_sym blk.sym
fx_sym lib2/sub.sym
wfile [file join $scratch lib2 sub.sch] "$head
C {devices/iopin} -100 0 0 0 {name=p1 lab=A}
C {devices/iopin} -100 40 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=4k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}"
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
N 100 100 300 100 {}
N 300 100 300 130 {}
N 300 190 300 260 {}
N 300 100 560 100 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 300 260 0 0 {name=p2 lab=B}
C {devices/lab_pin} 100 100 0 0 {name=l0 lab=MID}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
N 200 -100 200 -30 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/lab_pin} 200 -100 0 0 {name=l3 lab=IN}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}
C {colib/blk.sym} 500 200 0 0 {name=x2}
C {devices/lab_pin} 460 200 0 0 {name=l7 lab=IN}
C {devices/lab_pin} 540 200 2 0 {name=l8 lab=0}
C {devices/res} 2000 1500 0 0 {name=R9 value=9k}
C {devices/lab_pin} 2000 1470 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 2000 1530 0 0 {name=l10 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set SUB [file join $scratch lib2 sub.sch]

# the index of the instance called `nm` on the sheet shown
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
# The selection as the user has it: how many, each object by kind, place in its
# array and layer (not its session id: a sheet read again gives new ones), the
# selected instances by name.
proc sel_state {} {
    return [list [xschem get lastsel] [lsort [lmap r [xschem selection] {lrange $r 0 2}]] [lsort [xschem selected_set]]]
}
proc sel_kinds {s} { return [lsort [lmap r [lindex $s 1] {lindex $r 0}]] }
proc btn_state {} {
    set r {}
    foreach b {Netlist Simulate} v {_netlist _simulate} {
        set c {} ; set t {}
        catch {set c [[xschem get top_path].menubar entrycget $b -background]}
        catch {set t [set ::tctx::[xschem get current_win_path]$v]}
        lappend r $c $t
    }
    return $r
}
proc w_state {} {
    set boxes {}
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} { lappend boxes [xschem instance_bbox $i] }
    set copy [file join $::scratch w_copy.sch]
    file delete -force $copy
    xschem fluid_trace write $copy
    set objs [rfile $copy]
    file delete -force $copy
    # the net name the engine writes on a wire once it has named the nets is
    # no part of the sheet (a sheet read again has none until it is asked)
    regsub -all -line {^(N .*) \{lab=[^\}]*\}$} $objs {\1 {}} objs
    return [dict create \
        sheet [list [file tail [xschem get schname]] [xschem get sch_path] [xschem get currsch]] \
        names [list [xschem get current_name] [xschem get current_dirname]] \
        view [xschem get view] \
        lw [list [xschem get line_width] [xschem get min_lw]] \
        sel [sel_state] \
        boxes $boxes \
        modified [xschem get modified] \
        objects $objs \
        buttons [btn_state]]
}
# is the view `v` the whole sheet, near enough? Two zoom_full do not land on the
# same digits, so within a few percent of a control zoom_full taken now.
proc whole_sheet {v} {
    set keep [xschem get view]
    xschem zoom_full
    set full [xschem get view]
    xschem set view $keep
    set z [lindex $full 2]
    return [expr {abs([lindex $v 2] - $z) < 0.05 * $z}]
}

# what the user has on the top sheet before a walk: a netlist of their own behind
# them (the Netlist button says how it went), an instance, a wire and a pin of
# another instance selected, a view that is not the whole sheet
proc stage_top {eng} {
    xschem load $::TOP
    xschem undo_type $eng
    set unl [file join $::scratch user_$eng.spice]
    xschem netlist -noalert $unl
    file delete -force $unl
    xschem unselect_all
    xschem select instance [idx R1]
    xschem select wire 0
    xschem select pin [idx x1] 0
    xschem zoom_box -150 -150 650 300
    if {$::GUI} { update ; xschem redraw ; update }
}
# one row per word of "the window is as it was": `a` before, `b` after
proc same_rows {band a b} {
    check "$band the sheet shown, its hierarchy path and level" [dict get $b sheet] [dict get $a sheet]
    check "$band the zoom and the origin" [dict get $b view] [dict get $a view]
    check "$band the line width the window draws with, and the floor of it" [dict get $b lw] [dict get $a lw]
    check "$band the selection: how many, each selected object (the instance, the wire, the pin)" \
        [dict get $b sel] [dict get $a sel]
    check "$band the sheet's name and the directory it is in" [dict get $b names] [dict get $a names]
    check "$band the boxes of the instances" [expr {[dict get $b boxes] eq [dict get $a boxes]}] 1
    check "$band the sheet's objects and the modified flag" \
        [list [expr {[dict get $b objects] eq [dict get $a objects]}] [dict get $b modified]] [list 1 [dict get $a modified]]
    if {$::GUI} {
        check "$band the colours of the Netlist and Simulate buttons" [dict get $b buttons] [dict get $a buttons]
    } else {
        puts "skip: $band the colours of the Netlist and Simulate buttons (no display: there are no buttons)"
    }
}
# the user's next action: Delete takes the instance and the wire that were
# selected, and Undo brings them back
proc next_delete {band} {
    set n0 [list [xschem get instances] [xschem get wires]]
    xschem delete
    set n1 [list [xschem get instances] [xschem get wires]]
    xschem undo
    set n2 [list [xschem get instances] [xschem get wires]]
    check "$band the user's next Delete takes the selected instance and the selected wire, and Undo brings them back" \
        [list [expr {[lindex $n0 0] - [lindex $n1 0]}] [expr {[lindex $n0 1] - [lindex $n1 1]}] [expr {$n2 eq $n0}]] {1 1 1}
}

# =============================================================================
# L -- `xschem list_hierarchy` (item 3), both undo engines
# =============================================================================
foreach eng {disk memory} {
    group L-$eng {
        stage_top $eng
        set a [w_state]
        if {$GUI} { xschem window_snapshot take 1 }
        set d0 [xschem get drawcount]
        set ans [xschem list_hierarchy]
        set d1 [xschem get drawcount]
        if {$GUI} { update ; xschem window_snapshot take 2 }
        set b [w_state]
        # the user's next redraw, taken HERE: before any row below zooms (the
        # fixture row's `whole_sheet` does, and a zoom computes the line width
        # again, which would hide a width the list had left behind)
        if {$GUI} { xschem redraw ; update ; xschem window_snapshot take 3 }
        check "L $eng fixture: three objects of three kinds selected, a view that is not the whole sheet, the sheet in the first library's folder" \
            [list [lindex [dict get $a sel] 0] [sel_kinds [dict get $a sel]] [whole_sheet [dict get $a view]] \
                  [expr {[lindex [dict get $a names] 1] eq $scratch}]] {3 {instance pin wire} 0 1}
        if {$GUI} {
            check "L $eng fixture: the Netlist button is coloured by the user's own netlist" \
                [expr {[lindex [dict get $a buttons] 0] in {red Green}}] 1
        } else {
            puts "skip: L $eng fixture: the Netlist button is coloured (no display: there are no buttons)"
        }
        check "L $eng the answer names the three sheets of the design, the last one in another folder" \
            [list [lmap l [split [string trim $ans] \n] {file tail [lindex $l 1]}] \
                  [file dirname [lindex [lindex [split [string trim $ans] \n] end] 1]]] \
            [list {tb.sch blk.sch sub.sch} [file join $scratch lib2]]
        same_rows "L $eng" $a $b
        if {$GUI} {
            check "L $eng nothing was drawn" $d1 $d0
            # and the user's next redraw gave the picture from before the list
            # (the width the X server draws lines with is no part of `w_state`)
            check "L $eng the window shows the picture it showed before the list, and a redraw gives that picture again: pixels that differ" \
                [list [lindex [xschem window_snapshot diff 1 2] 0] [lindex [xschem window_snapshot diff 1 3] 0]] {0 0}
            xschem window_snapshot free
        } else {
            puts "skip: L $eng nothing was drawn (no display: nothing is ever drawn, the count cannot move)"
        }
        # asked twice more: the window does not creep
        xschem list_hierarchy ; xschem list_hierarchy
        if {$GUI} { update }
        set c [w_state]
        check "L $eng asked twice more: the zoom, the origin, the selection and the boxes still" \
            [list [expr {[dict get $c view] eq [dict get $a view]}] [expr {[dict get $c sel] eq [dict get $a sel]}] \
                  [expr {[dict get $c boxes] eq [dict get $a boxes]}]] {1 1 1}
        # a line width the user gave by hand: it does not follow the zoom until
        # the user's next zoom, and the walk is not one
        set lwvar [expr {[info exists ::line_width] ? $::line_width : 0}]
        xschem line_width 7
        set lw0 [list [xschem get line_width] [xschem get min_lw]]
        xschem list_hierarchy
        check "L $eng a line width the user set by hand is the width after the list too, not the width of the zoom" \
            [list [expr {[lindex $lw0 0] == 7}] [list [xschem get line_width] [xschem get min_lw]]] [list 1 $lw0]
        xschem line_width 0
        set ::line_width $lwvar
        xschem set view [dict get $a view]
        check "L $eng fixture: the line width follows the zoom again" [list [xschem get line_width] [xschem get min_lw]] [dict get $a lw]
        if {$GUI} {
            # a view far out, where a line is thinner than one pixel: the width
            # the X server is given for it is its own case (XLINEWIDTH, xschem.h)
            xschem zoom_box -6000 -6000 9000 9000
            update ; xschem redraw ; update
            xschem window_snapshot take 1
            set thin [xschem get line_width]
            xschem list_hierarchy ; update
            xschem window_snapshot take 2
            xschem redraw ; update
            xschem window_snapshot take 3
            check "L $eng a view far out, where a line is thinner than one pixel: the list changes no pixel, and neither does the user's next redraw" \
                [list [expr {$thin < 1}] [lindex [xschem window_snapshot diff 1 2] 0] [lindex [xschem window_snapshot diff 1 3] 0]] {1 0 0}
            xschem window_snapshot free
            xschem set view [dict get $a view] ; xschem redraw ; update
        } else {
            puts "skip: L $eng a view far out, where a line is thinner than one pixel (no display: there are no pixels)"
        }
        next_delete "L $eng"
        xschem unselect_all
    }
}

# =============================================================================
# P -- the hierarchical print: the same walk, the same words
# =============================================================================
group P {
    stage_top disk
    set out [file join $scratch p_out.ps]
    file delete -force $out
    set a [w_state]
    # the picture the user had BEFORE the print (stage_top has just drawn it)
    if {$GUI} { xschem window_snapshot take 1 }
    set d0 [xschem get drawcount]
    xschem hier_psprint $out
    set d1 [xschem get drawcount]
    if {$GUI} { update ; xschem window_snapshot take 2 }
    set b [w_state]
    check "P fixture: the print wrote its file, a page for each of the three sheets" \
        [list [file exists $out] [expr {[file exists $out] ? [regexp -all -line {^%%Page: } [rfile $out]] : -1}]] {1 3}
    same_rows "P" $a $b
    if {$GUI} {
        # the print draws every page's sheet on the window; what it leaves there
        # is the picture from BEFORE the print, pixel for pixel (the sheet, the
        # zoom, the selection, the width of every line), and a redraw gives that
        # picture once more
        xschem redraw ; update
        xschem window_snapshot take 3
        check "P the window shows the picture it showed before the print, and a redraw gives that picture again: pixels that differ" \
            [list [expr {$d1 > $d0}] [lindex [xschem window_snapshot diff 1 2] 0] [lindex [xschem window_snapshot diff 1 3] 0]] {1 0 0}
        xschem window_snapshot free
    } else {
        puts "skip: P the window shows the user's sheet again (no display: there are no pixels)"
    }
    next_delete "P"
    xschem unselect_all
    file delete -force $out
}

# =============================================================================
# C -- a hierarchical print given up at the file dialog
# =============================================================================
if {!$GUI} {
    puts "skip: C a hierarchical print given up at the file dialog (no display: the dialog is asked for only with one)"
} else {
    group C {
        stage_top disk
        rename save_file_dialog save_file_dialog_1916
        set ::c_asked 0
        proc save_file_dialog {args} { incr ::c_asked ; return {} }
        set a [w_state]
        xschem window_snapshot take 1
        set rc [catch {xschem hier_psprint} e]
        rename save_file_dialog {}
        rename save_file_dialog_1916 save_file_dialog
        update
        xschem window_snapshot take 2
        # the repairs after the review pass: what the window's own pixmap holds,
        # which the next Expose copies onto the screen (the dialog going away,
        # another window moved across). The print's first pass draws every
        # lower sheet into it.
        set cw [xschem get current_win_path]
        if {$cw eq {}} { set cw .drw }
        xschem callback $cw 12 0 0 0 [winfo width $cw] [winfo height $cw] 0
        update
        xschem window_snapshot take 4
        set b [w_state]
        check "C fixture: the print asked for a file, was given none, and raised nothing" [list $::c_asked $rc] {1 0}
        check "C after an Expose of the whole canvas the window still shows the picture from before the print was given up, not a lower sheet: pixels that differ" \
            [lindex [xschem window_snapshot diff 1 4] 0] 0
        same_rows "C" $a $b
        xschem redraw ; update
        xschem window_snapshot take 3
        check "C the window shows the picture it showed before the print was given up, and a redraw gives that picture again: pixels that differ" \
            [list [lindex [xschem window_snapshot diff 1 2] 0] [lindex [xschem window_snapshot diff 1 3] 0]] {0 0}
        xschem window_snapshot free
        # the user's next action on the window: a change of view reaches the
        # screen (the view before is a box, so the whole sheet is another picture)
        xschem redraw ; update
        xschem window_snapshot take 1
        xschem zoom_full ; update
        xschem window_snapshot take 2
        check "C the window still repaints after it: a change of view reaches the screen" \
            [expr {[lindex [xschem window_snapshot diff 1 2] 0] > 0}] 1
        xschem window_snapshot free
        xschem set view [dict get $a view] ; xschem redraw ; update
        next_delete "C"
        xschem unselect_all
    }
}

# =============================================================================
# V -- the print of ONE sheet: `xschem print`, every verb that gives the window
# back with a line width (the whole-sheet prints, and the pictures of a given
# size in each format, by size and by box)
# =============================================================================
group V {
    set forms {
        {ps_full v.ps} {pdf_full v.pdf}
        {ps v.ps 800 600} {ps v.ps 400 300 -100 -100 300 200}
        {pdf v.pdf 800 600} {pdf v.pdf 400 300 -100 -100 300 200}
        {svg v.svg 800 600} {svg v.svg 400 300 -100 -100 300 200}
        {png v.png 800 600} {png v.png 400 300 -100 -100 300 200}
    }
    set lwvar [expr {[info exists ::line_width] ? $::line_width : 0}]
    set has_pdf [expr {[auto_execok ps2pdf] ne {}}]
    set fx {} ; set wrote {} ; set wexp {} ; set px {}
    foreach form $forms {
        set kind [lindex $form 0]
        xschem load $TOP
        # the floor at rest, whatever the print before this one left
        xschem line_width 0
        xschem zoom_full
        xschem zoom_box 0 0 60 40
        if {$GUI} { update ; xschem redraw ; update ; xschem window_snapshot take 1 }
        set a [list [xschem get line_width] [xschem get min_lw]]
        lappend fx [expr {[lindex $a 0] >= 2 && [lindex $a 1] == 0}]
        set out [file join $scratch [lindex $form 1]]
        file delete -force $out
        set rc [catch {xschem print {*}[lreplace $form 1 1 $out]} e]
        set b [list [xschem get line_width] [xschem get min_lw]]
        # the user's next zoom, to the same box
        xschem zoom_full
        xschem zoom_box 0 0 60 40
        set c [list [xschem get line_width] [xschem get min_lw]]
        check "V xschem print [lrange $form 0 0] <file> [lrange $form 2 end]: the line width and its floor after the print, and at the user's next zoom to the same box, are those of before" \
            [list $rc $b $c] [list 0 $a $a]
        if {$GUI} {
            update ; xschem redraw ; update ; xschem window_snapshot take 2
            lappend px [lindex [xschem window_snapshot diff 1 2] 0]
            xschem window_snapshot free
        }
        # a png is written with a display only, a pdf with ps2pdf only
        if {($kind eq {png} && !$GUI) || ([string match pdf* $kind] && !$has_pdf)} continue
        lappend wrote [file exists $out] ; lappend wexp 1
        file delete -force $out
    }
    check "V fixture: before every print the view is close in (a line two pixels wide or more, the floor at 0), and every print wrote its file" \
        [list $fx $wrote] [list [lrepeat [llength $forms] 1] $wexp]
    if {!$has_pdf} { puts "skip: V fixture: the two pdf files are written (no ps2pdf on PATH)" }
    if {$GUI} {
        check "V the window at the user's next zoom to the same box shows the picture from before the print: pixels that differ, verb by verb" \
            $px [lrepeat [llength $forms] 0]
    } else {
        puts "skip: V the window at the user's next zoom shows the picture from before the print (no display: there are no pixels)"
        puts "skip: V fixture: the two png files are written (no display: a png is the window's own picture)"
    }
    # The same cause outside the prints: the view that shows only the probes
    # (`xschem only_probes`). draw() draws the highlights 3 wide and then gives
    # the window its own width back; that wrote the floor at every draw.
    if {$GUI} {
        xschem load $TOP
        xschem line_width 0
        xschem zoom_full
        xschem zoom_box 0 0 60 40
        update ; xschem redraw ; update
        set a [list [xschem get line_width] [xschem get min_lw]]
        xschem only_probes ; update ; xschem redraw ; update
        set b [list [xschem get line_width] [xschem get min_lw]]
        xschem only_probes ; update ; xschem redraw ; update
        set off [expr {[info exists ::only_probes] ? $::only_probes : {}}]
        xschem zoom_full ; xschem zoom_box 0 0 60 40
        set c [list [xschem get line_width] [xschem get min_lw]]
        check "V the view that shows only the probes (xschem only_probes), switched on and off again at a view close in: the line width and its floor while it is on, and at the user's next zoom to the same box, are those of before" \
            [list [expr {[lindex $a 0] >= 2 && [lindex $a 1] == 0}] $off $b $c] [list 1 0 $a $a]
    } else {
        puts "skip: V the view that shows only the probes (no display: nothing is drawn, so the width is never touched)"
    }
    xschem line_width 0
    set ::line_width $lwvar
    xschem load $TOP
}

# =============================================================================
# R -- the round trip of ase::with_design_current (item 1)
# =============================================================================
# what the user has on a lower sheet: a view that is not the whole sheet, an
# instance, a wire and a pin of another instance selected
proc stage_low {names} {
    xschem load $::TOP
    foreach n $names { xschem descend -inst $n }
    xschem set readonly 0
    xschem unselect_all
    if {[llength $names] == 1} {
        xschem zoom_box 40 -60 360 220
        xschem select instance [idx R3]
        xschem select wire 1
        xschem select pin [idx R1] 0
    } else {
        xschem zoom_box 60 -50 140 50
        xschem select instance [idx R1]
        xschem select pin [idx l1] 0
    }
    if {$::GUI} { update ; xschem redraw ; update }
}
proc r_where {} { return [list [file tail [xschem get schname]] [xschem get currsch] [xschem get lastsel]] }
proc r_rows {band a b} {
    check "$band the user is on the same sheet, at the same level" [dict get $b sheet] [dict get $a sheet]
    check "$band the zoom and the origin are the user's, not the whole sheet's" \
        [list [expr {[dict get $b view] eq [dict get $a view]}] [whole_sheet [dict get $b view]]] {1 0}
    check "$band the selection: how many, each selected object" [dict get $b sel] [dict get $a sel]
    check "$band the modified flag and the sheet's directory" \
        [list [dict get $b modified] [lindex [dict get $b names] 1]] [list [dict get $a modified] [lindex [dict get $a names] 1]]
}
group R1 {
    stage_low x1
    set a [w_state]
    set got [ase::with_design_current $TOP r_where]
    if {$GUI} { update }
    set b [w_state]
    check "R fixture: one level down on the block's sheet, three objects of three kinds selected, a view that is not the whole sheet" \
        [list [dict get $a sheet] [lindex [dict get $a sel] 0] [sel_kinds [dict get $a sel]] [whole_sheet [dict get $a view]]] \
        {{blk.sch .x1. 1} 3 {instance pin wire} 0}
    check "R the script ran on the design's top sheet, with nothing selected there" $got {tb.sch 0 0}
    r_rows "R one level down:" $a $b
    check "R one level down, a saved sheet: the boxes of the instances are those of before" \
        [expr {[dict get $b boxes] eq [dict get $a boxes]}] 1
    # the script raises: the way back is walked all the same
    set rc [catch {ase::with_design_current $TOP {error r_boom}} e]
    if {$GUI} { update }
    set c [w_state]
    check "R the script raised: the error is the script's" [list $rc $e] {1 r_boom}
    r_rows "R the script raised:" $a $c
    next_delete "R one level down:"
    xschem unselect_all
}
group R2 {
    stage_low {x2 xs}
    set a [w_state]
    set got [ase::with_design_current $TOP r_where]
    if {$GUI} { update }
    set b [w_state]
    check "R fixture: two levels down, on a sheet in another folder, an instance and a pin of another selected" \
        [list [dict get $a sheet] [lindex [dict get $a sel] 0] [expr {[lindex [dict get $a names] 1] eq [file join $scratch lib2]}] \
              [whole_sheet [dict get $a view]]] {{sub.sch .x2.xs. 2} 2 1 0}
    check "R two levels down: the script ran on the design's top sheet" $got {tb.sch 0 0}
    r_rows "R two levels down:" $a $b
    xschem unselect_all
}
group R3 {
    # a sheet with an unsaved edit, autosave backup on: the round trip carries
    # the edit, and the view and the selection with it
    set had [info exists ::autosave_backup]
    if {$had} { set keep $::autosave_backup }
    set ::autosave_backup 1
    stage_low x1
    set ::autosave_backup 1
    xschem wire 400 300 500 300
    xschem unselect_all
    xschem select instance [idx R3]
    xschem select wire [expr {[xschem get wires] - 1}]
    if {$GUI} { update }
    set a [w_state]
    set rc [catch {ase::with_design_current $TOP r_where} got]
    if {$GUI} { update }
    set b [w_state]
    check "R fixture: an unsaved wire on the block's sheet, selected with an instance" \
        [list [dict get $a modified] [lindex [dict get $a sel] 0] [sel_kinds [dict get $a sel]]] {1 2 {instance wire}}
    check "R a sheet with an unsaved edit: the script ran on the design's top sheet" [list $rc $got] {0 {tb.sch 0 0}}
    r_rows "R a sheet with an unsaved edit:" $a $b
    check "R a sheet with an unsaved edit: the edit is still on the sheet" \
        [expr {[dict get $b objects] eq [dict get $a objects]}] 1
    # A LIMIT, recorded: the edits are read back while the zoom of the trip's own
    # descend is in force, and the box of an instance holds its texts, measured at
    # the zoom in force. So on such a sheet the boxes come back measured again:
    # the same count, each corner within a few units of where it was (the boxes
    # of the fixture are some tens of units across). The issue file names it
    # under Limits.
    set far 0
    foreach x [dict get $a boxes] y [dict get $b boxes] {
        foreach p $x q $y {
            if {[string is double -strict $p] && [string is double -strict $q] && abs($p - $q) > $far} { set far [expr {abs($p - $q)}] }
        }
    }
    check "R a sheet with an unsaved edit (a limit): the boxes of the instances are measured again, as many as before and each corner within 3 units of where it was" \
        [list [expr {[llength [dict get $b boxes]] == [llength [dict get $a boxes]]}] [expr {$far < 3.0}]] {1 1}
    xschem unselect_all
    if {$had} { set ::autosave_backup $keep } else { unset ::autosave_backup }
    foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }
    # the end of the trip on its own: a window that is NOT back on the sheet the
    # selection was taken from gets neither the view nor the selection
    xschem load $TOP
    xschem select instance [idx R1]
    set parked [xschem selection_park]
    xschem zoom_box 0 0 100 100
    set v [xschem get view]
    set r0 [ase::design_trip_home $BLK .x1. {1 2 3} $parked]
    set mid [list [xschem get lastsel] [expr {[xschem get view] eq $v}]]
    set r1 [ase::design_trip_home $TOP . {} $parked]
    check "R the end of the trip gives nothing to a window that shows another sheet, and the selection to the one it was taken from" \
        [list $r0 $mid $r1 [xschem get lastsel] [lsort [xschem selected_set]] [expr {[xschem get view] eq $v}]] {0 {0 1} 1 1 R1 1}
    xschem unselect_all
    # one block used twice (x1 and x2 are both blk.sch): the FILE is the same,
    # only the hierarchy path tells the two sheets apart. What was taken on x1's
    # sheet is not given to x2's.
    xschem load $TOP
    xschem descend -inst x1
    xschem unselect_all
    xschem select instance [idx R3]
    set f1 [xschem get schname] ; set p1 [xschem get sch_path]
    set parked [xschem selection_park]
    xschem go_back
    xschem descend -inst x2
    xschem unselect_all
    xschem zoom_box 0 0 100 100
    set v [xschem get view]
    set f2 [xschem get schname] ; set p2 [xschem get sch_path]
    set r0 [ase::design_trip_home $f1 $p1 {1 2 3} $parked]
    set mid [list [xschem get lastsel] [expr {[xschem get view] eq $v}]]
    xschem go_back
    xschem descend -inst x1
    xschem unselect_all
    set r1 [ase::design_trip_home $f1 $p1 {} $parked]
    check "R fixture: the same block's sheet under two instances is one file under two hierarchy paths" \
        [list [expr {$f1 eq $f2}] $p1 $p2] {1 .x1. .x2.}
    check "R the end of the trip gives nothing to the same block's sheet reached through another instance, and the selection to the instance's sheet it was taken from" \
        [list $r0 $mid $r1 [xschem get lastsel] [lsort [xschem selected_set]]] {0 {0 1} 1 1 R3}
    xschem unselect_all
    xschem load $TOP
}

if {!$GUI} {
    puts "skip: R Netlist > Recreate asked from a lower sheet (no display: without one ASE-L loads the design instead of making the round trip)"
    puts "skip: R Netlist and Run asked from a lower sheet (no display)"
} else {
    proc mksession {tag cell} {
        set st [ase::state_default]
        dict set st design [dict create lib colib cell $cell view schematic]
        dict set st rundir [file normalize [file join $::scratch run_$tag]]
        dict set st analyses [list {type op enabled 1}]
        set sp [file join $::scratch $tag.state]
        ase::state_save $sp $st
        set key colib/$cell/$tag
        catch {ase::session_close $key}
        ase::session_open $key $sp
        return $key
    }
    rename ase::echo ase::echo_1916
    proc ase::echo {msg {tag {}}} { lappend ::notices [list $msg $tag] ; return 1 }
    set ::notices {}
    group R4 {
        xschem load $TOP
        set key [mksession m tb]
        set top [ase::ui::open $key colib tb m]
        wm geometry $top 1100x900+20+20
        update
        # Netlist > Recreate
        stage_low x1
        set a [w_state]
        set nl [file join $scratch run_m tb.spice]
        file delete -force $nl
        ase::ui::do_netlist_recreate $key
        update
        set b [w_state]
        check "R Netlist > Recreate asked from a lower sheet: the design's netlist is written, with the block and the block inside it" \
            [list [file exists $nl] [expr {[file exists $nl] ? [regexp -all -nocase -line {^\.subckt } [rfile $nl]] : -1}]] {1 2}
        r_rows "R Netlist > Recreate asked from a lower sheet:" $a $b
        next_delete "R Netlist > Recreate asked from a lower sheet:"
        # Netlist and Run
        if {[auto_execok ngspice] eq {}} {
            puts "skip: R Netlist and Run asked from a lower sheet (no ngspice on PATH)"
        } else {
            stage_low x1
            set a [w_state]
            file delete -force $nl
            set ::r_done 0
            rename ase::ui::run_finished ase::ui::run_finished_1916
            proc ase::ui::run_finished {args} {
                set r [uplevel 1 [linsert $args 0 ase::ui::run_finished_1916]]
                set ::r_done 1
                return $r
            }
            ase::ui::do_run $key
            update
            set b [w_state]
            check "R Netlist and Run asked from a lower sheet: the netlist is written and the run is started" \
                [list [file exists $nl] [expr {[ase::ui::run_busy $key] ne {} || $::r_done == 1}]] {1 1}
            r_rows "R Netlist and Run asked from a lower sheet, the run started:" $a $b
            # a bounded wait for the end of the run, not a sleep
            set t [after 300000 {set ::r_done timeout}]
            if {$::r_done eq 0} { vwait ::r_done }
            after cancel $t
            update
            set c [w_state]
            rename ase::ui::run_finished {}
            rename ase::ui::run_finished_1916 ase::ui::run_finished
            check "R Netlist and Run: the run came to its end" $::r_done 1
            r_rows "R Netlist and Run asked from a lower sheet, the run ended:" $a $c
        }
        xschem unselect_all
        catch {ase::ui::close $key}
        catch {ase::session_close $key}
    }
    rename ase::echo {}
    rename ase::echo_1916 ase::echo
}

# A trip whose WINDOW is closed in the middle (the script closes it), while
# another window of the design is open: what the end of the trip owes, it owes
# to the window it left, and that window is gone. The other window keeps its
# sheet, its view, its selection and its read-only flag: once when it shows the
# very sheet the trip left from (the same file under the same hierarchy path),
# once when the trip left from one level further down.
if {!$GUI} {
    puts "skip: R a trip whose window is closed in the middle (no display: there is one window only)"
    puts "skip: R Find's release after its window was closed, and its control in the window the hold was taken from (no display: there is one window only)"
} else {
    group R5 {
        foreach {tag names} {"the same sheet under the same path" x1  "one level further down" {x1 xs}} {
            xschem load $TOP ; xschem set modified 0
            xschem descend -inst x1
            xschem unselect_all
            xschem zoom_box 0 0 100 100
            xschem select instance [idx R1]
            xschem set readonly 1
            update
            set W1 [xschem get current_win_path]
            set a [w_state]
            xschem new_schematic create 1 $TOP ; update
            set W2 [xschem get current_win_path]
            foreach n $names { xschem descend -inst $n }
            xschem set readonly 0
            xschem unselect_all
            if {[llength $names] == 1} {
                xschem zoom_box 40 -60 360 220
                xschem select instance [idx R3] ; xschem select wire 1
            } else {
                xschem zoom_box 60 -50 140 50
                xschem select instance [idx R1]
            }
            update
            set from [list [file tail [xschem get schname]] [xschem get sch_path]]
            set rc [catch {ase::with_design_current $TOP [list apply {{w} { xschem new_schematic destroy $w force ; update ; return closed }} $W2]} got]
            update
            set now [xschem get current_win_path]
            set b [w_state]
            set rob [xschem get readonly]
            check "R fixture, a second window, $tag: the trip ran in it, its script closed it, and the first window is the one left" \
                [list [expr {$W1 ne $W2}] [dict get $a sheet] $from $rc $got [expr {$now eq $W1}]] \
                [list 1 {blk.sch .x1. 1} [expr {[llength $names] == 1 ? {blk.sch .x1.} : {sub.sch .x1.xs.}}] 0 closed 1]
            check "R a trip whose window was closed in the middle, $tag: the other window keeps its sheet and level, its zoom and origin, its line width, its selection and its read-only flag" \
                [list [dict get $b sheet] [dict get $b view] [dict get $b lw] [dict get $b sel] $rob] \
                [list [dict get $a sheet] [dict get $a view] [dict get $a lw] [dict get $a sel] 1]
            xschem set readonly 0
            xschem unselect_all
        }
        xschem load $TOP
    }
    # The same for ASE-L's Find, which takes the selection, the view and the
    # highlights off the window before its netlist and gives them back after
    # (ase::ui::var_find_hold, ase::ui::var_find_release): a window closed in
    # between is not the window they are given to (the repairs after the
    # review pass).
    group R6 {
        xschem load $TOP ; xschem set modified 0
        xschem descend -inst x1
        xschem unselect_all
        xschem zoom_box 0 0 100 100
        xschem select instance [idx R1]
        update
        set W1 [xschem get current_win_path]
        set a [w_state]
        xschem new_schematic create 1 $TOP ; update
        set W2 [xschem get current_win_path]
        xschem descend -inst x1
        xschem unselect_all
        xschem zoom_box 40 -60 360 220
        xschem select instance [idx R3] ; xschem select wire 1
        update
        set h [ase::ui::var_find_hold]
        xschem new_schematic destroy $W2 force ; update
        set d0 [xschem get drawcount]
        set rc [catch {ase::ui::var_find_release $h} got]
        update
        set d1 [xschem get drawcount]
        set b [w_state]
        check "R fixture, Find's hold taken in a second window on the same sheet under the same path, with another view and another selection, and that window closed before the release: the first window is the one left" \
            [list [expr {$W1 ne $W2}] [dict get $a sheet] [expr {[xschem get current_win_path] eq $W1}] $rc] {1 {blk.sch .x1. 1} 1 0}
        check "R Find's release after its window was closed: the other window keeps its zoom and origin, its line width and its selection, and is not drawn again" \
            [list [dict get $b view] [dict get $b lw] [dict get $b sel] [expr {$d1 - $d0}]] \
            [list [dict get $a view] [dict get $a lw] [dict get $a sel] 0]
        # control: in the window it was taken from, the release gives back
        xschem unselect_all
        xschem zoom_box 0 0 100 100
        xschem select instance [idx R1]
        update
        set a [w_state]
        set h [ase::ui::var_find_hold]
        xschem zoom_full
        set gone [xschem get lastsel]
        ase::ui::var_find_release $h
        update
        set b [w_state]
        check "R control: in the window it was taken from, the release puts the selection and the view back (teeth: the hold took the selection off)" \
            [list $gone [dict get $b view] [dict get $b sel]] [list 0 [dict get $a view] [dict get $a sel]]
        xschem unselect_all
        xschem load $TOP
    }
}

# =============================================================================
# H -- `xschem hier_instances`: a selection box under way (item 5), one sheet
# under two spellings (item 6)
# =============================================================================
proc hfiles {hier} { return [lmap e $hier {file tail [lindex $e 0]}] }
# schematic coordinates -> the pixel of the window that shows them
proc sch2scr {sx sy} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set z [xschem get zoom]
    return [list [expr {int(round(($sx + $xo)/$z))}] [expr {int(round(($sy + $yo)/$z))}]]
}
group H6 {
    xschem load $TOP
    xschem unselect_all
    set alt [file join $scratch lib2 .. blk.sch]
    set lnk [file join $scratch blklink.sch]
    file delete -force $lnk
    set linked [expr {![catch {file link -symbolic $lnk blk.sch}]}]
    check "H fixture: asked plainly, the design is three sheets, each once" [hfiles [xschem hier_instances]] {tb.sch blk.sch sub.sch}
    set h [xschem hier_instances $alt]
    check "H the top given is a LOWER sheet under another spelling (a `..` on the way): listed once, second, as the top" \
        [list [hfiles $h] [lindex [lindex $h 1] 0]] [list {tb.sch blk.sch sub.sch} $alt]
    if {$linked} {
        set h [xschem hier_instances $lnk]
        check "H the top given is a symbolic link to a lower sheet: that sheet is listed once" \
            [hfiles $h] {tb.sch blklink.sch sub.sch}
        # the other way round, and what Find in design makes of the list: the
        # window shows the block's sheet opened BY THE LINK, the design reaches
        # that sheet by its own name. The walk lists it once, as the sheet shown;
        # Find's lookup must still take it for the sheet x1 leads to, and go on
        # to the sheet inside it.
        xschem load $lnk
        set h [xschem hier_instances $TOP]
        set o [ase::ui::var_find_order $h $TOP]
        check "H the window shows a lower sheet opened by a symbolic link, the design reaches it by its own name: listed once, and Find in design's lookup reads all three sheets, each through its instance" \
            [list [hfiles $h] [lmap s $o {list [file tail [lindex $s 0]] [lindex $s 1]}]] \
            [list {blklink.sch tb.sch sub.sch} {{tb.sch {}} {blk.sch x1} {sub.sch {x1 xs}}}]
        xschem load $TOP
    } else {
        puts "skip: H the top given is a symbolic link to a lower sheet (this file system makes no symbolic link)"
        puts "skip: H the window shows a lower sheet opened by a symbolic link (this file system makes no symbolic link)"
    }
    # the other way round: the window stands on the lower sheet, the top is given
    # under another spelling
    xschem descend -inst x1
    set h [xschem hier_instances [file join $scratch lib2 .. tb.sch]]
    check "H the window on a lower sheet, the design's top given under another spelling: each sheet once" \
        [hfiles $h] {blk.sch tb.sch sub.sch}
    # two files that are not the same file are two sheets, whatever their names
    file copy -force $BLK [file join $scratch lib2 blk.sch]
    xschem load $TOP
    set h [xschem hier_instances [file join $scratch lib2 blk.sch]]
    check "H a file of the same name in another folder is another sheet: both are listed" \
        [list [hfiles $h] [file dirname [lindex [lindex $h 1] 0]] [file dirname [lindex [lindex $h 2] 0]]] \
        [list {tb.sch blk.sch blk.sch sub.sch} [file join $scratch lib2] $scratch]
    file delete -force [file join $scratch lib2 blk.sch] $lnk
}
# =============================================================================
# G -- the hierarchy list and the hierarchical print asked while a gesture is
# under way (the repairs after the review pass)
# =============================================================================
# Both read the sheet back, so the object a gesture holds comes back an ordinary
# object of the sheet. With the selection parked around the walk (issue 1916) the
# gesture's bits came back as well, on that sheet: a placement that Esc no
# longer took away. With a gesture under way nothing is parked: the walk ends
# the gesture and leaves nothing selected, as it did before issue 1916. The
# window at rest (rows L and P) keeps everything.
proc g_state {} {
    return [list [expr {[xschem get ui_state] & (32 | 64 | 8192)}] [xschem get lastsel] [lsort [xschem selected_set]]]
}
proc g_stage {how} {
    xschem load $::TOP
    xschem unselect_all
    xschem zoom_box -150 -150 650 300
    set w .drw
    catch { set c [xschem get current_win_path]; if {$c ne {}} { set w $c } }
    # the instances of the sheet before the gesture began
    set ::g_before [xschem get instances]
    if {$how eq {place}} {
        xschem place_symbol [file join $::scratch blk.sym]
    } else {
        xschem select instance [idx R1]
        xschem move_objects
        lassign [sch2scr 0 0] px py
        xschem callback $w 4 $px $py 0 1 0 0
        xschem callback $w 6 [expr {$px + 30}] [expr {$py + 20}] 0 0 0 0
    }
    if {$::GUI} { update }
    return $w
}
set g_out [file join $scratch g_print.pdf]
foreach {how walk what bits} {
    place list  {a placement}  8224
    place print {a placement}  8224
    move  list  {a move}       32
    move  print {a move}       32
} {
    group G-$how-$walk {
        set w [g_stage $how]
        set g0 [g_state]
        set n0 [xschem get instances]
        if {$walk eq {list}} {
            set rc [catch {xschem list_hierarchy} ans]
            set told [lmap l [split [string trim $ans] \n] {file tail [lindex $l 1]}]
        } else {
            file delete -force $g_out
            set rc [catch {xschem hier_psprint $g_out} ans]
            set told [file exists $g_out]
        }
        if {$::GUI} { update }
        set g1 [g_state]
        check "G fixture: $what is under way, with the object it holds selected" [list [lindex $g0 0] [lindex $g0 1]] [list $bits 1]
        # issue 2028: the list and the print give up a placement, a move or a copy before the
        # walk, as Escape does (until then the walk ended the gesture with nothing selected,
        # and what the gesture held came back an ordinary object of the sheet). A move that
        # is given up keeps its selection, and the walk then keeps it too.
        check "G $what under way, the hierarchy $walk: it answers, the gesture is given up before the walk, and no bit of it is handed back on the sheet that was read again; what a move held is still selected" \
            [list $rc $told $g1] [list 0 [expr {$walk eq {list} ? {tb.sch blk.sch sub.sch} : 1}] \
                [expr {$how eq {place} ? {0 0 {}} : [list 0 1 [lindex $g0 2]]}]]
        # the user's next action: Esc finds no gesture, and takes nothing off the sheet.
        # Since issue 2028 the instance that rode the pointer is given up before the walk:
        # the count is the one before the placement (until then it STAYED on the sheet that
        # was read again, the count plus one).
        xschem callback $w 2 0 0 65307 0 0 0
        if {$::GUI} { update }
        if {$how eq {place}} {
            check "G ...and the user's Esc after it finds no gesture; the instance that was being placed is NOT on the sheet: instances, the count before the placement (it was one more while it rode the pointer)" \
                [list [g_state] [xschem get instances] [expr {$n0 == $::g_before + 1}]] [list {0 0 {}} $::g_before 1]
        } else {
            check "G ...and the user's Esc after it finds no gesture and changes nothing on the sheet: instances, the count before the move" \
                [list [lindex [g_state] 0] [xschem get instances]] [list 0 $::g_before]
        }
        xschem set modified 0
        file delete -force $g_out
    }
}

# =============================================================================
# M -- the list and the print asked while a mode is armed that puts nothing on
# the pointer (the second repair pass)
# =============================================================================
# The net highlight mode, the net unhighlight mode and the mode that deselects
# one object at a time wait for clicks until Esc. No object rides the pointer
# and no rubber band is up, so they are no gesture: the walk leaves the window
# as it leaves the window at rest, and the mode still waits for its click.
proc m_bits {} { return [expr {[xschem get ui_state] & (1048576 | 2097152 | 4194304)}] }
proc m_stage {mode} {
    xschem load $::TOP
    xschem unselect_all
    set w .drw
    catch { set c [xschem get current_win_path]; if {$c ne {}} { set w $c } }
    xschem callback $w 2 0 0 65307 0 0 0
    xschem unhilight_all
    xschem zoom_box -150 -150 650 300
    switch -- $mode {
        highlight   { xschem hilight_net_interactive }
        unhighlight { xschem unhilight_net_interactive }
        deselect    { xschem select instance [idx R1] ; xschem select wire 0 ; xschem deselect_mode }
    }
    if {$::GUI} { update ; xschem redraw ; update }
    return $w
}
# the part of "the window is as it was" that a walk with nothing kept loses:
# the view, the line width, the directory, the selection, the mode
proc m_state {} {
    set s [w_state]
    return [list [dict get $s sheet] [dict get $s view] [dict get $s lw] [dict get $s names] [dict get $s sel] [m_bits]]
}
# the user's click on the wire from l1 to V1 (deselect mode: it is selected) or
# on the wire from l3 to R1 (the highlight modes: net IN)
proc m_click {w sx sy} {
    lassign [sch2scr $sx $sy] px py
    xschem callback $w 6 $px $py 0 0 0 0
    xschem callback $w 4 $px $py 0 1 0 0
    xschem callback $w 5 $px $py 0 1 0 256
    if {$::GUI} { update }
}
set m_out [file join $scratch m_print.pdf]
foreach {mode bit nsel} {
    highlight   1048576 0
    unhighlight 2097152 0
    deselect    4194304 2
} {
    foreach walk {list print} {
        group M-$mode-$walk {
            set w [m_stage $mode]
            set a [m_state]
            if {$walk eq {list}} {
                set rc [catch {xschem list_hierarchy} ans]
                set told [lmap l [split [string trim $ans] \n] {file tail [lindex $l 1]}]
            } else {
                file delete -force $m_out
                set rc [catch {xschem hier_psprint $m_out} ans]
                set told [file exists $m_out]
            }
            if {$::GUI} { update }
            set b [m_state]
            check "M fixture: the $mode mode is armed and waits for a click, a view that is not the whole sheet, objects selected: $nsel" \
                [list [lindex $a 5] [lindex [lindex $a 4] 0]] [list $bit $nsel]
            check "M the $mode mode armed, the hierarchy $walk: it answers" \
                [list $rc $told] [list 0 [expr {$walk eq {list} ? {tb.sch blk.sch sub.sch} : 1}]]
            check "M the $mode mode armed, the hierarchy $walk: the sheet shown, the zoom and the origin, the line width and its floor, the sheet's name and directory, the selection and the mode are what they were" \
                [expr {$b eq $a ? {same} : $b}] same
            # the user's next action: the mode still does its work
            switch -- $mode {
                highlight {
                    m_click $w 200 -65
                    check "M ...and the highlight mode still works after it: a click on a wire highlights its net, and the mode waits for the next click" \
                        [list [expr {[lsearch -exact [xschem list_hilights] IN] >= 0}] [m_bits]] [list 1 $bit]
                }
                unhighlight {
                    check "M ...and the unhighlight mode still waits for its click after it" [m_bits] $bit
                }
                deselect {
                    m_click $w 0 -65
                    check "M ...and the deselect mode still works after it: a click on the selected wire deselects it, the resistor stays selected, and the mode waits for the next click" \
                        [list [xschem get lastsel] [lsort [xschem selected_set]] [m_bits]] [list 1 R1 $bit]
                }
            }
            xschem callback $w 2 0 0 65307 0 0 0
            if {$::GUI} { update }
            check "M ...and the user's Esc ends the $mode mode" [m_bits] 0
            xschem unhilight_all
            xschem unselect_all
            xschem set modified 0
            file delete -force $m_out
        }
    }
}
if {!$GUI} {
    puts "skip: M a hierarchical print given up at the file dialog with a mode armed (no display: the dialog is asked for only with one)"
} else {
    foreach {mode bit} {highlight 1048576 unhighlight 2097152 deselect 4194304} {
        group M-$mode-givenup {
            set w [m_stage $mode]
            rename save_file_dialog save_file_dialog_1916
            set ::c_asked 0
            proc save_file_dialog {args} { incr ::c_asked ; return {} }
            set a [m_state]
            xschem window_snapshot take 1
            set rc [catch {xschem hier_psprint} e]
            rename save_file_dialog {}
            rename save_file_dialog_1916 save_file_dialog
            update
            xschem callback $w 12 0 0 0 [winfo width $w] [winfo height $w] 0
            update
            xschem window_snapshot take 4
            set b [m_state]
            check "M the $mode mode armed, a print given up at its file dialog: it asked for a file, was given none, raised nothing, and the window is what it was (the sheet, the view, the line width, the directory, the selection, the mode)" \
                [list $::c_asked $rc [expr {$b eq $a ? {same} : $b}]] {1 0 same}
            check "M the $mode mode armed, a print given up at its file dialog: after an Expose of the whole canvas the window shows the picture from before, not a lower sheet: pixels that differ" \
                [lindex [xschem window_snapshot diff 1 4] 0] 0
            xschem window_snapshot free
            xschem callback $w 2 0 0 65307 0 0 0
            update
            xschem unselect_all
            xschem set modified 0
        }
    }
}

group H5 {
    xschem load $TOP
    xschem unselect_all
    xschem zoom_full
    set WIN .drw
    catch { set w [xschem get current_win_path]; if {$w ne {}} { set WIN $w } }
    # a selection box: button 1 pressed on an empty place of the sheet (between
    # the blocks and R9) and dragged towards R9
    lassign [sch2scr 1000 600] px py
    lassign [sch2scr 2300 1800] qx qy
    xschem callback $WIN 4 $px $py 0 1 0 0
    xschem callback $WIN 6 [expr {$px + 20}] [expr {$py + 20}] 0 0 0 256
    xschem callback $WIN 6 [expr {$px + 40}] [expr {$py + 30}] 0 0 0 256
    set st [xschem get ui_state]
    check "H fixture: a press on an empty place and a drag started a selection box, with nothing selected" \
        [list [expr {($st & 16) != 0}] [xschem get lastsel]] {1 0}
    if {$st & 16} {
        set rc [catch {xschem hier_instances} e]
        check "H a selection box being dragged: refused, and the sentence names the way out" \
            [list $rc [string match "*a selection box is being dragged*let the mouse button go or press Esc*" $e]] {1 1}
        check "H the refusal moved nothing: the box is still being dragged" [expr {([xschem get ui_state] & 16) != 0}] 1
        # the user's next action: the button is let go, the box selects, and the
        # command answers
        xschem callback $WIN 6 $qx $qy 0 0 0 256
        xschem callback $WIN 5 $qx $qy 0 1 0 256
        set n [xschem get lastsel]
        set rc [catch {xschem hier_instances} h]
        check "H the button let go: the box selected what it covered, the command answers, and the selection is still there" \
            [list [expr {([xschem get ui_state] & 16) != 0}] [expr {$n > 0}] $rc [hfiles $h] [expr {[xschem get lastsel] == $n}]] \
            {0 1 0 {tb.sch blk.sch sub.sch} 1}
    } else {
        # whatever the press started instead is ended, so that nothing is left under way
        xschem callback $WIN 5 [expr {$px + 40}] [expr {$py + 30}] 0 1 0 256
    }
    xschem unselect_all
}

# =============================================================================
# N -- `xschem netlist -internal`, a netlist directory that cannot be written
# (item 7)
# =============================================================================
# the dialogs the editor raises for a directory it cannot use are answered here,
# and counted: a suite must not sit on a modal box
proc n_quiet {on} {
    foreach c {alert_ tk_messageBox} {
        if {$on} {
            if {[info commands ::$c] eq {}} continue
            rename ::$c ::${c}_1916
            proc ::$c {args} { incr ::n_boxes ; return ok }
        } elseif {[info commands ::${c}_1916] ne {}} {
            rename ::$c {}
            rename ::${c}_1916 ::$c
        }
    }
}
group N {
    set nofile [file join $scratch nodir_file]
    wfile $nofile x
    set rodir [file join $scratch rodir]
    file mkdir $rodir
    file attributes $rodir -permissions 0555
    set ro_ok [expr {![file writable $rodir]}]
    foreach {what dir} [list "a netlist directory that cannot be made" [file join $nofile nl] \
                             "a netlist directory that is there and cannot be written" $rodir] {
        if {$dir eq $rodir && !$ro_ok} {
            puts "skip: N $what (this user writes into a directory without write permission)"
            continue
        }
        stage_top disk
        set a [w_state]
        set dir0 $::netlist_dir
        set ::n_boxes 0
        n_quiet 1
        set rc [catch {xschem netlist -noalert -internal [file join $dir find.spice]} e]
        n_quiet 0
        if {$GUI} { update }
        set b [w_state]
        check "N $what: the command comes back and no netlist is there" \
            [list $rc [file exists [file join $dir find.spice]]] {0 0}
        if {$GUI} {
            check "N $what: the user's own buttons keep their colours" [dict get $b buttons] [dict get $a buttons]
        } else {
            puts "skip: N $what: the buttons keep their colours (no display: there are no buttons)"
        }
        check "N $what: the netlist directory setting is the user's again" $::netlist_dir $dir0
        check "N $what: the selection and the view were not touched" \
            [list [expr {[dict get $b sel] eq [dict get $a sel]}] [expr {[dict get $b view] eq [dict get $a view]}]] {1 1}
        xschem unselect_all
    }
    # `-noalert` is asked to keep modal boxes away. A netlist directory that
    # cannot be made raised three all the same (two of set_netlist_dir, one of
    # the dispatcher), on each road; and the answer was whatever the last
    # command inside had left. Now: no box, the answer 1 (the netlist failed),
    # and with -messages the sentence, which names the directory.
    set quiet {} ; set answers {}
    set nodir [file join $nofile nl]
    foreach opts {{} -internal -nohier} {
        xschem load $TOP
        set ::n_boxes 0
        n_quiet 1
        set rc1 [catch {xschem netlist -noalert {*}$opts [file join $nodir find.spice]} e1]
        set rc2 [catch {xschem netlist -noalert -messages {*}$opts [file join $nodir find.spice]} e2]
        n_quiet 0
        if {$GUI} { update }
        lappend quiet $::n_boxes
        lappend answers [list $rc1 $e1 $rc2 [expr {[string first $nodir $e2] >= 0}] [string match "*Set netlist Dir*" $e2]]
    }
    if {$GUI} {
        check "N a netlist directory that cannot be made, `xschem netlist -noalert` (plain, -internal, -nohier), asked twice each: modal boxes raised" $quiet {0 0 0}
    } else {
        puts "skip: N a netlist directory that cannot be made, `xschem netlist -noalert`: modal boxes raised (no display: there are no boxes)"
    }
    check "N a netlist directory that cannot be made, `xschem netlist -noalert` (plain, -internal, -nohier): the answer is 1, and with -messages it names the directory and the way out" \
        $answers [lrepeat 3 {0 1 0 1 1}]
    check "N after them the netlist directory setting is the user's still" $::netlist_dir $dir0
    # The undo history after a netlist that could not open its file: the
    # netlister saves the sheet on the undo stack before it opens the file, and
    # that step must not stay there. Read through the user's next Undo, twice,
    # and a Redo.
    if {!$ro_ok} {
        puts "skip: N the undo history after a netlist that could not open its file (this user writes into a directory without write permission)"
    } else {
        foreach eng {disk memory} {
            set seqs {}
            foreach type {spice spectre verilog vhdl tedax} {
                xschem load $TOP
                xschem undo_type $eng
                xschem set netlist_type $type
                set w0 [xschem get wires]
                xschem wire 0 800 100 800
                xschem wire 0 840 100 840
                n_quiet 1
                catch {xschem netlist -noalert [file join $rodir find.$type]}
                n_quiet 0
                set seq [list [expr {[xschem get wires] - $w0}]]
                xschem undo ; lappend seq [expr {[xschem get wires] - $w0}]
                xschem undo ; lappend seq [expr {[xschem get wires] - $w0}]
                xschem redo ; lappend seq [expr {[xschem get wires] - $w0}]
                lappend seqs $seq
            }
            xschem set netlist_type spice
            check "N $eng after a netlist that could not open its file, in each of the five formats: of the user's two wires the first Undo takes the last, the next the one before, and a Redo brings one back" \
                $seqs [lrepeat 5 {2 1 0 1}]
        }
        xschem undo_type disk
        xschem load $TOP
    }
    # The user's history on BOTH sides of a netlist. `n_hist` reads it twice.
    # First with two of four edits undone before the netlist (two Redo are owed):
    # the wires after the netlist, after the user's next Undo, and after each of
    # four Redo. Then with nothing undone: after a Redo (there is none to do),
    # the instances gone from the sheet, and the wires after Undo, Undo, Redo.
    proc n_hist {eng type opts file} {
        set r {}
        foreach undone {2 0} {
            xschem load $::TOP
            xschem undo_type $eng
            xschem set netlist_type $type
            set w0 [xschem get wires] ; set i0 [xschem get instances]
            if {$undone} {
                foreach y {800 840 880 920} { xschem wire 0 $y 100 $y }
                xschem undo ; xschem undo
            } else {
                foreach y {800 840} { xschem wire 0 $y 100 $y }
            }
            n_quiet 1
            catch {xschem netlist -noalert {*}$opts $file}
            n_quiet 0
            set seq [list [expr {[xschem get wires] - $w0}]]
            if {$undone} {
                xschem undo ; lappend seq [expr {[xschem get wires] - $w0}]
                foreach i {1 2 3 4} { xschem redo ; lappend seq [expr {[xschem get wires] - $w0}] }
            } else {
                xschem redo ; lappend seq [expr {$i0 - [xschem get instances]}]
                xschem undo ; lappend seq [expr {[xschem get wires] - $w0}]
                xschem undo ; lappend seq [expr {[xschem get wires] - $w0}]
                xschem redo ; lappend seq [expr {[xschem get wires] - $w0}]
            }
            lappend r $seq
        }
        return $r
    }
    set kept {{2 1 2 3 4 4} {2 0 1 0 1}}
    foreach eng {disk memory} {
        set failed {} ; set failed_cur {} ; set wrote_cur {} ; set wrote_hier {} ; set files 0
        foreach type {spice spectre verilog vhdl tedax} {
            if {$ro_ok} {
                lappend failed [n_hist $eng $type {} [file join $rodir h.$type]]
                lappend failed_cur [n_hist $eng $type -nohier [file join $rodir h.$type]]
            }
            set nf [file join $scratch n_cur.$type]
            file delete -force $nf
            lappend wrote_cur [n_hist $eng $type -nohier $nf]
            incr files [file exists $nf]
            file delete -force $nf
            set h [n_hist $eng $type {} $nf]
            lappend wrote_hier [list [lrange [lindex $h 0] 0 2] [lindex $h 1]]
            incr files [file exists $nf]
            file delete -force $nf
        }
        xschem set netlist_type spice
        if {$ro_ok} {
            check "N $eng a netlist that could not open its file, in each of the five formats: the user's next Undo takes their last edit, the two edits undone before it can still be redone, and with nothing undone a Redo does nothing and the sheet keeps its instances" \
                $failed [lrepeat 5 $kept]
            check "N $eng the same for a current-level netlist that could not open its file" $failed_cur [lrepeat 5 $kept]
        } else {
            puts "skip: N $eng the Undo and Redo history after a netlist that could not open its file (this user writes into a directory without write permission)"
        }
        check "N $eng fixture: the current-level and the hierarchical netlist wrote their file in each of the five formats" $files 10
        check "N $eng a current-level netlist that wrote its file (`xschem netlist -nohier`), in each of the five formats: the user's next Undo takes their last edit, the two edits undone before it can still be redone, and with nothing undone a Redo does nothing" \
            $wrote_cur [lrepeat 5 $kept]
        check "N $eng a hierarchical netlist that wrote its file, in each of the five formats: the user's next Undo takes their last edit and a Redo brings it back" \
            $wrote_hier [lrepeat 5 {{2 1 2} {2 0 1 0 1}}]
    }
    xschem undo_type disk
    xschem load $TOP
    # Shift-N, the key: the same current-level netlist through the door that
    # does not pass the `netlist` verb
    if {!$GUI} {
        puts "skip: N Shift-N, the current-level netlist by its key (no display: a key needs a window)"
    } else {
        set kdir [file join $scratch n_keydir]
        file mkdir $kdir
        set dir0 $::netlist_dir
        set keyed {} ; set kfiles 0
        foreach eng {disk memory} {
            xschem load $TOP
            xschem undo_type $eng
            xschem set netlist_type spice
            set ::netlist_dir $kdir
            foreach f [glob -nocomplain -directory $kdir *] { file delete -force $f }
            set w0 [xschem get wires]
            foreach y {800 840} { xschem wire 0 $y 100 $y }
            set kwin .drw
            catch { set w [xschem get current_win_path]; if {$w ne {}} { set kwin $w } }
            n_quiet 1
            xschem callback $kwin 2 0 0 78 0 0 0
            n_quiet 0
            update
            incr kfiles [llength [glob -nocomplain -directory $kdir *.spice]]
            set seq [list [expr {[xschem get wires] - $w0}]]
            xschem undo ; lappend seq [expr {[xschem get wires] - $w0}]
            xschem redo ; lappend seq [expr {[xschem get wires] - $w0}]
            lappend keyed $seq
        }
        set ::netlist_dir $dir0
        file delete -force $kdir
        check "N fixture: Shift-N wrote a netlist on each undo engine" $kfiles 2
        check "N Shift-N on the disk and on the memory undo engine: of the user's two wires the next Undo takes the last, and a Redo brings it back" \
            $keyed {{2 1 2} {2 1 2}}
        xschem undo_type disk
        xschem load $TOP
    }
    # What the netlister keeps when it cannot open its file, which no row inside
    # this process can see: two child xschems, K netlists of each of the five
    # formats into the directory that cannot be written, an allocation log
    # (`-d 3 -l <log>`) and src/track_memory.awk's total. Equal totals: a
    # netlist that writes nothing keeps nothing.
    if {!$ro_ok} {
        puts "skip: N a netlist that cannot open its file keeps no memory (this user writes into a directory without write permission)"
    } else {
        set child [file join $scratch n_child.tcl]
        wfile $child [string map [list @SCRATCH@ [list $scratch] @DEFS@ [list $::XSCHEM_LIBRARY_DEFS] @RODIR@ [list $rodir]] {
            set no_recent_files 1
            set ::XSCHEM_LIBRARY_DEFS @DEFS@
            set ::library_registry_defs_only 1
            set ::XSCHEM_LIBRARY_PATH {}
            xschem load [file join @SCRATCH@ tb.sch]
            set n 0
            foreach type {spice spectre verilog vhdl tedax} {
                xschem set netlist_type $type
                for {set i 0} {$i < $::env(W1916_K)} {incr i} {
                    catch {xschem netlist -noalert -internal [file join @RODIR@ find.$type]}
                    incr n
                }
            }
            xschem set netlist_type spice
            puts "W1916 child: $n netlists asked, [llength [glob -nocomplain -directory @RODIR@ *]] files written"
            exit 0
        }]
        proc n_leak {k} {
            set log [file join $::scratch n_leak_$k.log]
            file delete -force $log
            set out {}
            catch {exec env W1916_K=$k [info nameofexecutable] --pipe -q --nolog --nogui --norecent -d 3 -l $log --script [file join $::scratch n_child.tcl] 2>@1} out
            set said {}
            regexp -line {^W1916 child: (.*)$} $out -> said
            if {![file exists $log]} { return [list NOLOG $said] }
            if {[catch {exec awk -f [file join $::repo src track_memory.awk] $log nosource} rep]} { return [list ERR $said] }
            file delete -force $log
            if {![regexp {Total leaked memory = ([0-9]+)} $rep -> total]} { return [list NOTOTAL $said] }
            return [list $total $said]
        }
        set k1 [n_leak 1]
        set k4 [n_leak 4]
        check "N fixture: both children asked for their netlists (one and four of each format), and none was written" \
            [list [lindex $k1 1] [lindex $k4 1] [string is integer -strict [lindex $k1 0]]] \
            [list {5 netlists asked, 0 files written} {20 netlists asked, 0 files written} 1]
        check "N a netlist that cannot open its file keeps no memory, in any of the five formats: four tries leave what one leaves" \
            [lindex $k4 0] [lindex $k1 0]
        file delete -force $child
    }
    file attributes $rodir -permissions 0755
    file delete -force $rodir $nofile
}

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
