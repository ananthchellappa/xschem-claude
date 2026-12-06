# test_op_save_walk_keeps_mode_1926.tcl -- issue 1926: a walk that goes down into
# the blocks and back without a redraw gives the window back as editable as it
# found it, under the title of the sheet it shows (doc/claude/issues/1926-*.md).
#
# The user's report, in the Cadence-style workarea (src/cadence_style_rc sets
# `descend_readonly 1`: a descend opens a block read-only): the bench is open and
# editable; after a netlist from ASE-L (Simulation > Netlist > Recreate) the
# design window is read-only under the title of another sheet, and Delete answers
# "View is Read Only". Behind that netlist, with "Save device OP parameters" on
# (the default), op_annot::save_cards goes down into every block and back
# (`xschem descend <n> 2`, `xschem go_back 2`); the quiet way back keeps the mode
# and the title of the block it left. The user's ruling of 2026-12-06: the walk
# puts back the mode and the title it found (quiet_walk_keep, quiet_walk_back in
# src/xschem.tcl); descend, go back and the load of a sheet stay as they are.
#
# What each band holds:
#   F   the fixture: three levels (tb > blk > sub), browse mode on; the user's
#       own descend lands read-only and the user's own way back gives the top
#       back editable; the walk under test goes down to the lowest level.
#   W   the walk behind the OP saving, from a window that is editable: after it
#       the window is editable, its title is the one it had, and the user's NEXT
#       action (Delete, then Undo) works. The same on every way out of the walk:
#       an error raised inside a block, a block whose schematic is missing, a
#       block the descend refuses, and a walk that cannot climb back (the window
#       stays on a lower sheet: the title then names THAT sheet).
#   R   a window that was read-only before the walk is read-only after it, and
#       Delete is refused as before; a walk started on a lower sheet, read-only
#       by the descend or made editable by hand, gives that sheet back as found,
#       and the user's way back up gives the top back as it was left.
#   H   the guards of the pair itself: another window is current, and the window
#       is not on the sheet the walk left from.
#   M   a sheet with unsaved edits and one block under it (autosave on, as in
#       the workarea): after the walk the window is editable and the edits are on
#       the sheet. The window no longer says it is modified: that is the older
#       behaviour, held here so that this issue does not change it, not a cure.
#   A   ASE-L's own door, Netlist > Recreate at the design's level, with "Save
#       device OP parameters" on and off; and the sentence of the tip of the day
#       `ase-design-window-readonly` ("A design that was already open is raised
#       as it is, editable if you were editing it") read on this road: Session >
#       Design Window on a design that is open and editable, then the netlist.
#   S   the other walks cured with the same pair: the save-card file of the
#       Simulation menu (op_annot::write_save_file, the same walk) and the
#       hierarchy list (traversal).
#   L   the limit the user chose to leave: on a sheet whose wires an ordinary
#       load joins, the quiet way back reads the wires of the file. The mode and
#       the title are right there too; the wire counts are printed, not asserted.
#   P   the walks of the two PDK workareas, cured with the same pair:
#       sky130_sch_expand (SKY130 > Create FET .save file) and sg13g2_sch_expand;
#       and band B's rows for these two walks.
#
#   B   an unsaved edit and the autosave file (close pass), read from the disk.
#       The pair gives back the mode and the title and nothing else: for a sheet
#       with unsaved edits the modified flag and the autosave file are what the
#       walk leaves them, as before this batch. (The pair gave the flag back at
#       first. With two blocks under the sheet the walk comes back with the sheet
#       as it was saved; the flag over that sheet first wrote the saved sheet
#       into the autosave file, and, once that was stopped, let the user's next
#       Save remove the file.) After each of the four bracketed walks:
#       two blocks: the autosave file is byte for byte the file before the walk
#       and holds the edit, and the user's next Save does not remove it;
#       one block: the edit is on the sheet, the mark of a modified sheet is
#       gone from the title, the autosave file holds the edit: older behaviour.
#       The two PDK walks have these rows in band P.
#
# Rows read the window AFTER the walk and after the user's next action. A title
# is read with `wm title`, so the title legs need a display.
#
# WHICH ROWS CARRY THE REPAIR AND WHICH ARE GUARDS. A guard is green with the
# whole change absent: it holds what the repair must not change, and it says
# nothing about the repair being there.
#   fixture legs   F0 F1 F2 F3, M0, A1: the fixture is what the rows assume.
#   guards         R1 and R3: a window that was read-only stays read-only and
#                  refuses Delete (against a repair that would force the window
#                  editable; the title leg R2 is what carries the repair there).
#                  R4 and R6: a block read-only by the descend stays so, and the
#                  way back gives the top back as it was left. R10: browse mode
#                  off, nothing changes. W12 and W14: a window left on a block
#                  keeps the block's mode (the title leg W13 carries the repair).
#                  A2, A3, A4 with the option off: no walk runs behind the netlist.
#                  The Save rows B1s, B3s, P5s, P7s: red when the pair gives the
#                  modified flag back (the Save then removes the autosave file).
#   the repair     every other row of W, R, A, S, L and P: red with the whole
#                  change absent. H1 and H2: red with their own test taken out
#                  of quiet_walk_back.
#   both           B1, B3, P5, P7 (two blocks) and M1, M2, B2, B4, P6, P8 (one
#                  block): their mode and title legs are red with the whole
#                  change absent; their legs on the modified flag and on the
#                  autosave file hold the OLDER behaviour, which this issue must
#                  not change, and are red when the pair gives the flag back
#                  (B1, B3, P5, P7: when that give-back writes the autosave file).

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
# a band; `return` inside it leaves the band (a skip line was printed)
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

# no autosave file of this suite's edits, band M apart (it removes its own)
set ::autosave_backup 0
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch op_save_walk_keeps_mode_1926]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# =============================================================================
# THE FIXTURE, in the scratch folder: three levels, every file writable
#   tb    V1, R1, x1 (blk) and their labels, three wires
#   blk   R1, R3, xs (sub, in a second library), then two labels
#   sub   R1
#   tbw   tb with two more wires that meet end to end in one line
#   tb2   tb with a second instance of blk, x2: two blocks under the top sheet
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
N 300 100 300 130 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 100 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}
C {colib2/sub.sym} 600 100 0 0 {name=xs}
C {devices/lab_pin} 560 100 0 0 {name=l0 lab=A}
C {devices/lab_pin} 640 100 2 0 {name=l1 lab=B}"
set tb_text "$head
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
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
wfile [file join $scratch tb.sch] $tb_text
wfile [file join $scratch tbw.sch] "$tb_text
N 800 -100 800 -60 {}
N 800 -60 800 -20 {}"
wfile [file join $scratch tb2.sch] "$tb_text
C {colib/blk.sym} 500 300 0 0 {name=x2}
C {devices/lab_pin} 460 300 0 0 {name=l7 lab=IN}
C {devices/lab_pin} 540 300 2 0 {name=l8 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE colib2 [file join $scratch lib2]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set TOPW [file join $scratch tbw.sch]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

# where the window is: {level, the sheet's file, read-only}
proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
# what its title bar says ({} without a display)
proc title {} {
    if {!$::GUI} { return {} }
    update idletasks
    return [wm title [xschem get topwindow]]
}
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
proc up {} { xschem set_modify 0 ; xschem go_back ; return [at] }
# the top sheet afresh: `how` is -readonly or nothing
proc open_top {{how {}} {file {}}} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back }
    xschem set_modify 0
    xschem load {*}$how [expr {$file eq {} ? $::TOP : $file}]
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
# the sheet's objects as text, without the net names the engine writes on a wire
proc objects {} {
    set copy [file join $::scratch w_copy.sch]
    file delete -force $copy
    xschem fluid_trace write $copy
    set objs [rfile $copy]
    file delete -force $copy
    regsub -all -line {^(N .*) \{lab=[^\}]*\}$} $objs {\1 {}} objs
    return $objs
}
# THE USER'S NEXT ACTION: R1 selected, Delete, then Undo. Answers {how many
# instances the Delete took, whether Undo brought the sheet back to its count}.
proc next_delete {} {
    set n0 [xschem get instances]
    xschem unselect_all
    xschem select instance [idx R1]
    catch {xschem delete}
    set n1 [xschem get instances]
    if {$n1 != $n0} { xschem undo }
    set n2 [xschem get instances]
    xschem unselect_all
    return [list [expr {$n0 - $n1}] [expr {$n2 == $n0}]]
}
# The autosave file beside a sheet of the fixture, READ FROM THE DISK: its bytes ({} when
# there is none) and the value of R1 it holds.
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc bakfile {top} { return [lindex [lsort [glob -nocomplain -directory $::scratch ${top}~*]] 0] }
proc bakbytes {top} { set b [bakfile $top] ; if {$b eq {}} { return {} } ; return [rbin $b] }
proc bakval {top} {
    set b [bakfile $top]
    if {$b eq {}} { return nofile }
    if {[regexp {name=R1 value=(\S+)\}} [rbin $b] -> v]} { return $v }
    return novalue
}
# the value of R1 on the sheet in the window
proc val {} { set i [idx R1] ; if {$i < 0} { return none } ; return [xschem getprop instance $i value] }
# AN UNSAVED EDIT ACROSS A WALK (close pass of issue 1926). On the sheet <top> the value of
# R1 is changed from 1k to 7k and not saved, with autosave on, so the edit is on the sheet
# and in the autosave file. Then the walk <script> runs. Answers what a reader of the
# window and of the DISK finds:
#   {before: R1 on the sheet, R1 in the autosave file, the modified flag}
#   the walk raised
#   the autosave file after the walk is byte for byte the file before it
#   R1 in the autosave file after the walk
#   the edit is somewhere: on the sheet or in the autosave file
#   where the window is
# and leaves in ::ew what the window says after the walk: {R1 on the sheet, the modified
# flag, the title}. Then THE USER'S NEXT SAVE, and in ::ew_save what the disk holds after
# it: {the autosave file is still byte for byte the file before the walk, R1 in the
# autosave file, R1 in the cell's file}. It leaves no edit and no autosave file behind,
# and writes the fixture's sheet afresh.
proc edit_walk {top script} {
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    set cell [file join $::scratch $top.sch]
    set cell0 [rbin $cell]
    set ::autosave_backup 1
    open_top {} $cell
    xschem setprop instance [idx R1] value 7k
    xschem unselect_all
    set before [list [val] [bakval $top] [xschem get modified]]
    set bytes0 [bakbytes $top]
    set rc [catch {uplevel #0 $script} r]
    if {$::GUI} { catch {destroy .trav} }
    set ::ew [list [val] [xschem get modified] [title]]
    set res [list $before $rc [expr {$bytes0 ne {} && [bakbytes $top] eq $bytes0}] [bakval $top] \
                  [expr {[val] eq {7k} || [bakval $top] eq {7k}}] [at]]
    catch {xschem save}
    set cv novalue
    regexp {name=R1 value=(\S+)\}} [rbin $cell] -> cv
    set ::ew_save [list [expr {$bytes0 ne {} && [bakbytes $top] eq $bytes0}] [bakval $top] $cv]
    xschem set_modify 0
    set ::autosave_backup 0
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    set fd [open $cell w] ; fconfigure $fd -translation binary ; puts -nonewline $fd $cell0 ; close $fd
    return $res
}
# The rows of one walk: two blocks under the sheet (the walk, then the user's next Save),
# then one block. <first> is the number of the first row in the band <band>.
proc edit_rows {band first what script} {
    set r [edit_walk tb2 $script]
    lassign $::ew v m t
    puts "note: $band$first $what, two blocks, what the window says after the walk: R1 $v, modified $m (the walk reads the saved sheet there: older than issue 1926, not changed by it)"
    check "$band$first AN UNSAVED EDIT, TWO BLOCKS UNDER THE SHEET, $what: the autosave file is not written by the walk and still holds the edit; the edit is not lost from both the sheet and the file; the window is editable ({R1 on the sheet, R1 in the autosave file, modified, before}; the walk raised; the file is byte for byte the one before; R1 in the file; the edit is somewhere; the window)" \
        $r {{7k 7k 1} 0 1 7k 1 {0 tb2.sch 0}}
    check "$band${first}s THE USER'S NEXT SAVE after that walk does not remove the autosave file: it is still the file before the walk, with the edit, and the cell's file is as it was saved (the autosave file is byte for byte the one before the walk; R1 in it; R1 in the cell's file)" \
        $::ew_save {1 7k 1k}
    set r [edit_walk tb $script]
    lassign $::ew v m t
    incr first
    puts "note: $band$first $what, one block, the user's next Save after the walk (the window does not say it is modified): the autosave file is the one before the walk [lindex $::ew_save 0], R1 in it [lindex $::ew_save 1], R1 in the cell's file [lindex $::ew_save 2]"
    check "$band$first OLDER BEHAVIOUR, NOT A CURE, held so that this issue does not change it: an unsaved edit, one block under the sheet, $what: the edit stays on the sheet, the window no longer says it is modified, as before this batch, and the autosave file is the one before, with the edit; what this issue gives is the editable window ({before}; the walk raised; the file is byte for byte the one before; R1 in the file; the edit is somewhere; the window; R1 on the sheet after; modified after)" \
        [concat $r [list $v $m]] {{7k 7k 1} 0 1 7k 1 {0 tb.sch 0} 7k 0}
    title_leg "$band$first title" "older behaviour, not a cure: $what, one block: the title names the sheet, without the mark of a modified sheet, as before this batch; what this issue gives is that it does not say read-only (names tb.sch; has the mark; says read-only)" \
        [list [string match {*tb.sch*} $t] [string match {*tb.sch\**} $t] [string match {*(read-only)*} $t]] {1 0 0}
}
# a title leg: on a display the title, else a skip line and the expected value
proc title_leg {row what got exp} {
    if {$::GUI} { check "$row $what" $got $exp } \
    else { puts "skip: $row $what (a title is read with `wm title`: no display on this arm)" }
}

# -----------------------------------------------------------------------------
# Spies and stand-ins, each inside its own namespace. ::w_fault names the way out
# of the walk a row stages:
#   raise    an error raised while the walk stands inside a block (before it
#            goes further down)
#   missing  the block `xs` is asked for by a sheet that is not there
#   refuse   the descend into `xs` does not move
#   strand   an error raised one level down, after the walk has been to the
#            lowest level and back, and a climb that does not move
# -----------------------------------------------------------------------------
set ::w_fault {} ; set ::w_trips 0 ; set ::w_deep 0 ; set ::w_class {}
proc w_reset {{fault {}}} { set ::w_fault $fault ; set ::w_trips 0 ; set ::w_deep 0 ; set ::w_class {} }
set HAVE [expr {[llength [info procs ::op_annot::save_cards]] && [llength [info procs ::op_annot::_descend_to]]
                && [llength [info procs ::op_annot::_claims]] && [llength [info procs ::op_annot::_unwind]]}]
if {$HAVE} {
    rename ::op_annot::_descend_to ::op_annot::_descend_to_1926
    proc ::op_annot::_descend_to {i n view} {
        set nm {} ; catch {set nm [xschem getprop instance $i name]}
        set c0 [xschem get currsch]
        if {$nm eq {xs}} {
            switch -- $::w_fault {
                raise   { error "stand-in of issue 1926: the walk raised inside a block" }
                refuse  { catch {xschem unselect_all} ; return 0 }
                missing { set view [file join $::scratch no_such_sheet.sch] }
            }
        }
        incr ::w_trips
        set rc [catch {::op_annot::_descend_to_1926 $i $n $view} r o]
        set c1 [xschem get currsch]
        if {$c1 > $::w_deep} { set ::w_deep $c1 }
        if {$nm eq {xs} && $::w_fault eq {missing}} {
            set de {} ; catch {set de [xschem get descend_error]}
            set ::w_class [list [expr {$c1 - $c0}] [expr {$de ne {}}]]
        }
        return -options $o $r
    }
    rename ::op_annot::_claims ::op_annot::_claims_1926
    proc ::op_annot::_claims {instname} {
        if {$::w_fault eq {strand} && $instname eq {l0} && $::w_deep >= 2 && [xschem get currsch] == 1} {
            error "stand-in of issue 1926: the walk raised on the way back up"
        }
        return [::op_annot::_claims_1926 $instname]
    }
    rename ::op_annot::_unwind ::op_annot::_unwind_1926
    proc ::op_annot::_unwind {entry} {
        if {$::w_fault eq {strand}} { return }
        return [::op_annot::_unwind_1926 $entry]
    }
}
# the walk behind the OP saving, called as ASE-L calls it: {it raised, what it said}
proc walk {} {
    set rc [catch {op_annot::save_cards} r]
    return [list $rc [string range $r 0 60]]
}

set ::descend_readonly 1
set ::autotrim_wires 1

# =============================================================================
# F -- the fixture
# =============================================================================
group F {
    check "F0 the Cadence-style workarea opens a block read-only on a descend: its rc sets descend_readonly" \
        [regexp -line {^set descend_readonly 1$} [rfile [file join $repo src cadence_style_rc]]] 1
    set f0 [open_top]
    set t0 [title]
    set f1 [down x1]
    set t1 [title]
    set f2 [down xs]
    set f3 [up]
    set f4 [up]
    check "F1 the user's own descend and way back: the top is editable, each block comes up read-only, and back at the top the sheet is editable again (the top; one level down; two levels down; up; up)" \
        [list $f0 $f1 $f2 $f3 $f4] {{0 tb.sch 0} {1 blk.sch 1} {2 sub.sch 1} {1 blk.sch 1} {0 tb.sch 0}}
    title_leg F2 "the title names the sheet shown and its mode: the top, then the block (whether each names the file; whether each says read-only)" \
        [list [string match {*tb.sch*} $t0] [string match {*(read-only)*} $t0] [string match {*blk.sch*} $t1] [string match {*(read-only)*} $t1]] {1 0 1 1}
    if {!$HAVE} {
        puts "skip: F3 and the bands W, R, M, S, L (the OP annotation is not loaded here)"
    } else {
        open_top
        w_reset
        set r [walk]
        check "F3 the walk behind the OP saving ran to its end from the top and went down to the lowest level (it raised; the deepest level it stood on; it entered more than one block)" \
            [list [lindex $r 0] $::w_deep [expr {$::w_trips > 1}]] {0 2 1}
    }
}

# =============================================================================
# W -- the walk from a window that is editable
# =============================================================================
group W {
    if {!$HAVE} return
    set a [open_top]
    set ta [title]
    w_reset
    set r [walk]
    set b [at]
    set tb [title]
    check "W1 THE REPORT: after the walk behind the OP saving the window is as editable as before (before; the walk raised; after)" \
        [list $a [lindex $r 0] $b] {{0 tb.sch 0} 0 {0 tb.sch 0}}
    title_leg W2 "THE REPORT: the title after the walk is the title before it, the name of the sheet shown, and does not say read-only (the same; names tb.sch; says read-only)" \
        [list [expr {$tb eq $ta}] [string match {*tb.sch*} $tb] [string match {*(read-only)*} $tb]] {1 1 0}
    check "W3 the user's NEXT action after the walk: Delete takes the selected instance and Undo brings it back" \
        [next_delete] {1 1}
    # a second walk from the same window (the mode came back at every walk, not at the first only)
    open_top
    walk
    walk
    check "W4 after two walks in a row the window is editable and Delete works" \
        [list [at] [next_delete]] {{0 tb.sch 0} {1 1}}

    # --- every way out of the walk ---
    open_top
    set ta [title]
    w_reset raise
    set r [walk]
    check "W5 AN ERROR INSIDE A BLOCK: the walk raises one level down; the window is back on the top, editable (it raised; the deepest level; after)" \
        [list [lindex $r 0] $::w_deep [at]] {1 1 {0 tb.sch 0}}
    title_leg W6 "an error inside a block: the title is the one before the walk" [expr {[title] eq $ta}] 1
    check "W7 an error inside a block: the user's next Delete works" [next_delete] {1 1}

    open_top
    set ta [title]
    w_reset missing
    set r [walk]
    check "W8 A MISSING SCHEMATIC: the sheet of the lowest block is not there, the descend moved a level and reported it, the walk went on to its end; the window is back on the top, editable (it raised; {levels moved, an error was reported}; a warning names the block; after)" \
        [list [lindex $r 0] $::w_class [expr {[lsearch -glob [op_annot::last_warnings] {*could not descend*}] >= 0}] [at]] {0 {1 1} 1 {0 tb.sch 0}}
    title_leg W9 "a missing schematic: the title is the one before the walk" [expr {[title] eq $ta}] 1

    open_top
    set ta [title]
    w_reset refuse
    set r [walk]
    check "W10 A BLOCK THAT CANNOT BE DESCENDED: the descend into the lowest block does not move, the walk goes on; the window is back on the top, editable (it raised; the deepest level; after)" \
        [list [lindex $r 0] $::w_deep [at]] {0 1 {0 tb.sch 0}}
    title_leg W11 "a block that cannot be descended: the title is the one before the walk" [expr {[title] eq $ta}] 1

    open_top
    w_reset strand
    set r [walk]
    set b [at]
    set tb [title]
    w_reset
    check "W12 GUARD, A WALK THAT CANNOT CLIMB BACK: it raises one level down after it has been to the lowest level, and the climb does not move; the window stays on the block, in the mode the descend gave it (it raised; where the window is)" \
        [list [lindex $r 0] $b] {1 {1 blk.sch 1}}
    title_leg W13 "a walk that cannot climb back: the title names the sheet the window shows, not the last block walked (names blk.sch; names sub.sch; says read-only)" \
        [list [string match {*blk.sch*} $tb] [string match {*sub.sch*} $tb] [string match {*(read-only)*} $tb]] {1 0 1}
    check "W14 GUARD ...and the user's own way back from there gives the top back editable" [up] {0 tb.sch 0}
}

# =============================================================================
# R -- a window that was read-only before, and a walk from a lower sheet
# =============================================================================
group R {
    if {!$HAVE} return
    set a [open_top -readonly]
    set ta [title]
    w_reset
    set r [walk]
    check "R1 GUARD, A WINDOW THAT WAS READ-ONLY STAYS READ-ONLY: the top opened read-only, the walk, the top is read-only (before; the walk raised; it went down; after)" \
        [list $a [lindex $r 0] $::w_deep [at]] {{0 tb.sch 1} 0 2 {0 tb.sch 1}}
    title_leg R2 "a window that was read-only: the title after the walk is the title before it, names the sheet shown and says read-only" \
        [list [expr {[title] eq $ta}] [string match {*tb.sch*} [title]] [string match {*(read-only)*} [title]]] {1 1 1}
    check "R3 GUARD, a window that was read-only: the user's next Delete is refused, as before the walk" [next_delete] {0 1}

    open_top
    set a [down x1]
    set ta [title]
    w_reset
    set r [walk]
    check "R4 GUARD, A WALK FROM A LOWER SHEET, read-only by the descend: the block is read-only after the walk (before; the walk raised; the deepest level; after)" \
        [list $a [lindex $r 0] $::w_deep [at]] {{1 blk.sch 1} 0 2 {1 blk.sch 1}}
    title_leg R5 "a walk from a lower sheet: the title is the one before the walk, the block's" \
        [list [expr {[title] eq $ta}] [string match {*blk.sch*} [title]]] {1 1}
    check "R6 GUARD ...and the user's way back gives the top back editable, as it was left" [up] {0 tb.sch 0}

    open_top
    down x1
    xschem set readonly 0
    set a [at]
    set ta [title]
    w_reset
    set r [walk]
    check "R7 A LOWER SHEET MADE EDITABLE BY HAND (Edit > Make Editable): editable after the walk (before; the walk raised; after)" \
        [list $a [lindex $r 0] [at]] {{1 blk.sch 0} 0 {1 blk.sch 0}}
    title_leg R8 "a lower sheet made editable by hand: the title is the one before the walk and does not say read-only" \
        [list [expr {[title] eq $ta}] [string match {*(read-only)*} [title]]] {1 0}
    check "R9 ...the user's next Delete works there, and the way back gives the top back editable" \
        [list [next_delete] [up]] {{1 1} {0 tb.sch 0}}

    # browse mode off: nothing to put back, and nothing is changed
    set ::descend_readonly 0
    set a [open_top]
    walk
    set b [at]
    open_top -readonly
    walk
    check "R10 GUARD, WITH BROWSE MODE OFF the walk leaves the mode alone, as it did: an editable top, and a top opened read-only (before; after; the read-only one after)" \
        [list $a $b [at]] {{0 tb.sch 0} {0 tb.sch 0} {0 tb.sch 1}}
    set ::descend_readonly 1
}

# =============================================================================
# H -- the guards of the pair, one row each
# =============================================================================
group H {
    if {[llength [info procs ::quiet_walk_keep]] == 0} {
        puts "skip: H the guards of quiet_walk_keep and quiet_walk_back (the pair is not in this build)"
        return
    }
    # what a walk does to the window, by hand: one quiet round trip into the block
    proc trip {} { xschem unselect_all ; xschem select instance [idx x1] ; xschem descend 1 2 ; xschem go_back 2 ; xschem unselect_all }
    set a [open_top]
    set k [quiet_walk_keep]
    trip
    set b [at]
    set r [quiet_walk_back [lreplace $k 0 0 .no_such_window]]
    set c [at]
    set r2 [quiet_walk_back $k]
    check "H1 ANOTHER WINDOW IS CURRENT: what was kept for a window that is not the current one changes nothing (0); kept for this one, the mode goes back (1) (before; after one quiet round trip; given back to another window; the window; given back; the window)" \
        [list $a $b $r $c $r2 [at]] {{0 tb.sch 0} {0 tb.sch 1} 0 {0 tb.sch 1} 1 {0 tb.sch 0}}
    open_top
    set k [quiet_walk_keep]
    xschem unselect_all ; xschem select instance [idx x1] ; xschem descend 1 2 ; xschem unselect_all
    set r [quiet_walk_back $k]
    check "H2 THE WINDOW IS NOT ON ITS SHEET: what was kept on the top is not given to the block the window stands on (the answer; the window)" \
        [list $r [at]] {0 {1 blk.sch 1}}
    up
}

# =============================================================================
# M -- a sheet with unsaved edits
# =============================================================================
group M {
    if {!$HAVE} return
    set ::autosave_backup 1
    open_top
    set orig [objects]
    xschem unselect_all
    xschem select instance [idx R1]
    xschem move_objects 40 20
    xschem unselect_all
    set moved [objects]
    set a [list [at] [xschem get modified]]
    set ta [title]
    w_reset
    set r [walk]
    set b [list [at] [xschem get modified]]
    set same [expr {[objects] eq $moved}]
    set tb [title]
    check "M0 fixture: the move changed the sheet, and the window says it is modified" \
        [list [expr {$moved ne $orig}] [lindex $a 1]] {1 1}
    check "M1 UNSAVED EDITS, autosave on as in the workarea, one block under the sheet: after the walk the window is editable (what this issue gives) and the sheet holds the edit; OLDER BEHAVIOUR, NOT A CURE: the window no longer says it is modified, as before this batch (before; the walk raised; it went down; after; the same objects)" \
        [list $a [lindex $r 0] $::w_deep $b $same] {{{0 tb.sch 0} 1} 0 2 {{0 tb.sch 0} 0} 1}
    title_leg M2 "unsaved edits: the title after the walk names the sheet and does not say read-only (what this issue gives); older behaviour, not a cure: it has lost the mark of a modified sheet, as before this batch (names tb.sch; has the mark; says read-only)" \
        [list [string match {*tb.sch*} $tb] [string match {*tb.sch\**} $tb] [string match {*(read-only)*} $tb]] {1 0 0}
    xschem undo
    xschem set_modify 0
    set ::autosave_backup 0
    foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }
    open_top
}

# =============================================================================
# B -- an unsaved edit and the autosave file, across each bracketed walk (the two
# PDK walks are in band P). The file is read from the disk.
# =============================================================================
group B {
    if {!$HAVE} return
    edit_rows B 1 "the walk behind the OP saving" {op_annot::save_cards}
    if {!$GUI || [llength [info procs ::traversal]] == 0} {
        puts "skip: B3 B4 an unsaved edit across the hierarchy list (traversal builds a window: no display on this arm)"
    } else {
        edit_rows B 3 "the hierarchy list" {traversal 1 1}
    }
    open_top
}

# =============================================================================
# A -- ASE-L's own door, and the sentence of the tip of the day
# =============================================================================
group A {
    if {!$HAVE || [llength [info procs ::ase::ui::do_netlist_recreate]] == 0} {
        puts "skip: A ASE-L's own door at the design's level (ASE-L or the OP annotation is not loaded here)"
        return
    }
    proc a_session {tag {opp {}}} {
        set st [ase::state_default]
        dict set st design [dict create lib colib cell tb view schematic]
        dict set st rundir [file normalize [file join $::scratch run_$tag]]
        dict set st analyses [list {type op enabled 1}]
        if {$opp ne {}} { dict set st save_op_params $opp }
        set sp [file join $::scratch $tag.state]
        ase::state_save $sp $st
        set key colib/tb/$tag
        catch {ase::session_close $key}
        ase::session_open $key $sp
        return $key
    }
    rename ase::echo ase::echo_1926
    proc ase::echo {msg {tag {}}} { return 1 }
    foreach {tag opp on} {on {} 1 off 0 0} {
        set key [a_session a$tag $opp]
        set nl [file join $scratch run_a$tag tb.spice]
        set a [open_top]
        set ta [title]
        w_reset
        ase::ui::do_netlist_recreate $key
        set b [at]
        check "A1 option $tag, fixture: Netlist > Recreate at the design's level wrote the netlist, and the walk behind the OP saving went down into the blocks (option on) or did not run (off)" \
            [list [file exists $nl] [expr {$::w_trips > 0}] $::w_deep] [list 1 $on [expr {$on ? 2 : 0}]]
        check "A2 option $tag: after Netlist > Recreate the design window is as editable as before (before; after)" \
            [list $a $b] {{0 tb.sch 0} {0 tb.sch 0}}
        title_leg "A3 option $tag" "after Netlist > Recreate the title is the title before it and does not say read-only" \
            [list [expr {[title] eq $ta}] [string match {*(read-only)*} [title]]] {1 0}
        check "A4 option $tag: the user's next Delete after Netlist > Recreate works" [next_delete] {1 1}
    }
    # the tip of the day: its sentence, and the road it speaks of
    set bank [regsub -all {\s+} [rfile [file join $repo src startup_quiz_bank.tcl]] { }]
    set s0 [string first {startup_quiz::add ase-design-window-readonly } $bank]
    set s1 [string first {startup_quiz::add } $bank [expr {$s0 + 10}]]
    set tip [string range $bank $s0 $s1]
    check "A5 the tip of the day `ase-design-window-readonly` says: A design that was already open is raised as it is, editable if you were editing it; and: A netlist from ASE-L leaves it as it was" \
        [list [expr {$s0 >= 0}] [expr {[string first {A design that was already open is raised as it is, editable if you were editing it.} $tip] > 0}] \
              [expr {[string first {A netlist from ASE-L leaves it as it was.} $tip] > 0}]] {1 1 1}
    set key [a_session atip]
    set a [open_top]
    set dw {}
    if {[catch {ase::ui::design_window $key} dw]} {
        puts "skip: A6 Session > Design Window on a design that is open and editable, then the netlist (ase::ui::design_window raised here: [string range $dw 0 80])"
    } else {
        set b [at]
        w_reset
        ase::ui::do_netlist_recreate $key
        check "A6 THE TIP'S SENTENCE ON THIS ROAD: the design is open and editable, Session > Design Window raises it as it is, Netlist > Recreate walks the blocks behind it, and the design is still editable; Delete works (open; Design Window answered; after it; the walk went down; after the netlist; Delete)" \
            [list $a $dw $b $::w_deep [at] [next_delete]] {{0 tb.sch 0} 1 {0 tb.sch 0} 2 {0 tb.sch 0} {1 1}}
    }
    rename ase::echo {}
    rename ase::echo_1926 ase::echo
    open_top
}

# =============================================================================
# S -- the other walks, cured with the same pair
# =============================================================================
group S {
    if {!$HAVE} return
    set a [open_top]
    set ta [title]
    w_reset
    set rc [catch {op_annot::write_save_file} r]
    set tb [title]
    check "S1 the save-card file of the Simulation menu (op_annot::write_save_file, the same walk): after it the window is editable, and Delete works (it raised; the walk went down; after; Delete)" \
        [list $rc $::w_deep [at] [next_delete]] {0 2 {0 tb.sch 0} {1 1}}
    title_leg S2 "the save-card file: the title is the one before the walk" [expr {$tb eq $ta}] 1

    if {!$GUI || [llength [info procs ::traversal]] == 0} {
        puts "skip: S3 S4 the hierarchy list (traversal builds a window: no display on this arm)"
    } else {
        set a [open_top]
        set ta [title]
        catch {destroy .trav}
        set rc [catch {traversal 1 1} r]
        set rows [expr {[winfo exists .trav] ? [llength [winfo children .trav.center.f.scrl]] : 0}]
        catch {destroy .trav}
        set tb [title]
        check "S3 the hierarchy list (traversal, which goes down with `xschem descend 1 6`): it listed the blocks of both lower levels, and after it the window is editable; Delete works (it raised; it listed more than one block; after; Delete)" \
            [list $rc [expr {$rows > 1}] [at] [next_delete]] {0 1 {0 tb.sch 0} {1 1}}
        title_leg S4 "the hierarchy list: the title is the one before the walk" [expr {$tb eq $ta}] 1
    }

    open_top
}

# =============================================================================
# L -- the limit the user chose to leave
# =============================================================================
group L {
    if {!$HAVE} return
    set a [open_top {} $TOPW]
    set ta [title]
    set w0 [xschem get wires]
    w_reset
    set r [walk]
    set w1 [xschem get wires]
    set tb [title]
    puts "note: L the limit of issue 1926 (the user's choice of 2026-12-06): the file of this sheet holds two wires end to end, an ordinary load joined them ($w0 wires), and after the walk the window holds $w1 wires"
    check "L1 on a sheet whose wires an ordinary load joins, the window is editable after the walk and Delete works (before; the walk raised; after; Delete)" \
        [list $a [lindex $r 0] [at] [next_delete]] {{0 tbw.sch 0} 0 {0 tbw.sch 0} {1 1}}
    title_leg L2 "on such a sheet the title is the one before the walk" [expr {$tb eq $ta}] 1
    open_top
}

# =============================================================================
# P -- the walks of the two PDK workareas, cured with the same pair. Last band:
# reading a workarea's procs registers its devices with the OP annotation.
# =============================================================================
group P {
    foreach {row dir file walkproc menu} {
        P1 sky130A    sky130_procs.tcl sky130_sch_expand {SKY130 > Create FET .save file}
        P3 ihp-sg13g2 sg13g2_procs.tcl sg13g2_sch_expand {the IHP workarea's .save file commands}
    } {
        set pf [file join $repo $dir $file]
        if {![file exists $pf] || [catch {uplevel #0 [list source $pf]} e] || [llength [info procs ::$walkproc]] == 0} {
            puts "skip: $row the walk of the $dir workarea ($walkproc: its procs could not be read here)"
            continue
        }
        set a [open_top]
        set ta [title]
        trace add execution xschem leave p_deep
        proc p_deep {cmd code result op} { catch { if {[lindex $cmd 1] eq {descend}} { set l [xschem get currsch] ; if {$l > $::p_deepest} { set ::p_deepest $l } } } }
        set ::p_deepest 0
        set rc [catch {$walkproc 1 1 {.*}} r]
        trace remove execution xschem leave p_deep
        set tb [title]
        check "$row the walk of the $dir workarea ($walkproc, behind $menu): it went down to the lowest level, and after it the window is editable; Delete works (it raised; the deepest level; after; Delete)" \
            [list $rc $::p_deepest [at] [next_delete]] {0 2 {0 tb.sch 0} {1 1}}
        title_leg "$row title" "the walk of the $dir workarea: the title is the one before the walk" [expr {$tb eq $ta}] 1
        edit_rows P [expr {[string range $row 1 end] + 4}] "the walk of the $dir workarea" [list $walkproc 1 1 {.*}]
    }
    open_top
}

# nothing of the suite is left beside the fixture
check "E1 no autosave file stands in the scratch folder" [glob -nocomplain -directory $scratch *~*] {}

if {$HAVE} {
    foreach p {_descend_to _claims _unwind} {
        rename ::op_annot::$p {}
        rename ::op_annot::${p}_1926 ::op_annot::$p
    }
}

# The completion sentinel tests/banner_rule.tcl's banner_complete requires of a
# registered case, printed only when every check passed. The verdict line stays
# last: the regression driver carries a case's last verdict line into its block.
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
