# test_last_tab_close_empties_undo_2002.tcl -- issue 2002: the close of the last tab
# empties the undo list (doc/claude/issues/2002-*.md). After Ctrl-w and `No` the window is
# an empty new sheet, and `u` does nothing there.
#
#   U  the last tab closed, on both undo engines (the steps kept on disk, in memory):
#        U1 Ctrl-w's road with `No`       U2 Ctrl-w's road with `Yes` (the sheet is saved)
#        U3 the typed `xschem exit`       U4 the tab menu's Close (a display)
#      after each: `u` until nothing changes and `U` until nothing changes leave the empty
#      new sheet as it is; the step files of the closed sheet are gone from the disk
#   G  guards: an edit made in the empty window is taken back and put back by `u` and `U`
#      as ever, and no further `u` reaches the closed sheet; a tab that is NOT the last is
#      closed and the tab that stays keeps its undo list; `Cancel` at the question closes
#      nothing and keeps the list
#
# WHICH ROWS CARRY THE REPAIR: the receipt R9-T-fix.md says how each was seen red.

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
    flush stdout
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}

## the autosave is off: the empty window is an untitled sheet, and an edit of it would leave
## untitled~.sch in the startup folder (test_no_untitled_litter)
set ::autosave_backup 0
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch last_tab_close_empties_undo_2002]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set tbtext "$head
N 0 -100 0 -30 {lab=IN}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set OTH [file join $scratch oth.sch]
wfile $OTH "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}\nC {devices/res} 300 160 0 0 {name=R3 value=2k}"
## the step files of the undo kept on disk go to a folder of this suite, so that they can be counted
set ::XSCHEM_TMP_DIR [file join $scratch tmp]
file mkdir $::XSCHEM_TMP_DIR

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc stepfiles {} { llength [glob -nocomplain -directory $::XSCHEM_TMP_DIR xschem_undo_*/undo*] }
# EVERY BOX THAT ASKS is counted and answered with ::answer (`no`, `yes`; the generic box: ok)
set ::asked {} ; set ::answer no
proc ::ask_save {args} { lappend ::asked $args ; return $::answer }
if {$GUI} { proc ::tk_messageBox {args} { lappend ::asked $args ; return ok } }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
# what the window shows: the sheet's name, devices, wires, the mark of an edit, the title
proc shows {} {
    set t {}
    if {$::GUI} { update ; catch {set t [wm title [xschem get topwindow]]} }
    list [file tail [xschem get schname]] [xschem get instances] [xschem get wires] [xschem get modified] $t
}
# `u` until nothing changes, then `U` until nothing changes: how many presses changed something
proc walk {cmd} {
    set n 0
    for {set i 0} {$i < 40} {incr i} {
        set b [shows]
        catch {xschem $cmd} ; if {$::GUI} { update }
        if {[shows] eq $b} break
        incr n
    }
    return $n
}
# the bench in the only tab, with three edits that are not saved
proc bench {} {
    xschem set_modify 0
    xschem load $::TOP
    xschem unselect_all
    xschem select instance [idx RD] ; xschem delete ; xschem unselect_all
    xschem select instance [idx V1] ; xschem delete ; xschem unselect_all
    xschem wire 200 0 300 0
    if {$::GUI} { update }
    return [list [xschem get instances] [xschem get wires] [xschem get modified]]
}
# the empty new sheet a closed last tab leaves: untitled, no device, no wire, no edit
proc empty_sheet {} {
    lassign [shows] name ni nw mod title
    if {$::GUI && ![info exists ::title_noted]} { set ::title_noted 1 ; puts "note: the window's title after the close, as the product writes it: $title" }
    list [string match untitled*.sch $name] $ni $nw $mod [expr {!$::GUI || ([string match *untitled*.sch* $title] && ![string match {*.sch\**} $title])}]
}

foreach engine {disk memory} {
    group "U $engine" {
        wfile $TOP $tbtext
        xschem set_modify 0
        xschem undo_type [expr {$engine eq {disk} ? {memory} : {disk}}]
        xschem undo_type $engine

        # U1 Ctrl-w's road, `No`
        set b [bench]
        set files1 [stepfiles]
        set ::asked {} ; set ::answer no
        close_schematic_window ; if {$GUI} { update }
        set e [empty_sheet] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        check "U1 ($engine) Ctrl-w AND `No` ON THE LAST TAB: THE WINDOW IS AN EMPTY NEW SHEET AND `u` DOES NOTHING THERE (the bench had 2 devices, 3 wires, an edit; asked once; the empty sheet; presses of `u` that changed something; of `U`; the window after them as right after the close; the file on disk as it was)" \
            [list $b [llength $::asked] $e $nu $nr [expr {[shows] eq $s0}] [expr {[string trim [read [set fh [open $TOP]]][close $fh]] eq [string trim $tbtext]}]] \
            {{2 3 1} 1 {1 0 0 0 1} 0 0 1 1}
        if {$engine eq {disk}} {
            check "U1b (disk) THE STEP FILES OF THE CLOSED SHEET ARE NOT LEFT ON DISK (there were some before the close; after it)" \
                [list [expr {$files1 > 0}] [stepfiles]] {1 0}
        }

        # G1 the empty window takes edits, and its own steps walk as ever
        xschem wire 0 0 100 0 ; if {$GUI} { update }
        xschem wire 0 50 100 50 ; if {$GUI} { update }
        set w2 [xschem get wires]
        set nu [walk undo] ; set wu [xschem get wires] ; set iu [xschem get instances]
        set nr [walk redo] ; set wr [xschem get wires]
        check "G1 ($engine) TWO WIRES DRAWN IN THE EMPTY WINDOW: `u` TAKES BACK THOSE TWO STEPS AND NO MORE, `U` PUTS BOTH BACK (wires drawn; presses of `u`; wires and devices after; presses of `U`; wires after)" \
            [list $w2 $nu $wu $iu $nr $wr] {2 2 0 0 2 2}
        xschem set_modify 0

        # U2 Ctrl-w's road, `Yes`: the sheet is saved, then closed
        set b [bench]
        set ::asked {} ; set ::answer yes
        close_schematic_window ; if {$GUI} { update }
        set e [empty_sheet] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        set fh [open $TOP] ; set saved [read $fh] ; close $fh
        check "U2 ($engine) Ctrl-w AND `Yes` ON THE LAST TAB: SAVED, CLOSED, AND `u` DOES NOTHING (asked once; the file holds the edit: no RD, the new wire; the empty sheet; presses of `u`, of `U`; the window as right after the close)" \
            [list [llength $::asked] [list [regexp {name=RD} $saved] [regexp {N 200 0 300 0} $saved]] $e $nu $nr [expr {[shows] eq $s0}]] \
            {1 {0 1} {1 0 0 0 1} 0 0 1}
        wfile $TOP $tbtext

        # U3 the typed close
        set b [bench]
        set ::asked {} ; set ::answer no
        catch {xschem exit force} ; if {$GUI} { update }
        set e [empty_sheet] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        check "U3 ($engine) `xschem exit force` ON THE LAST TAB: THE EMPTY SHEET, AND `u` DOES NOTHING (the empty sheet; presses of `u`, of `U`; the window as right after the close)" \
            [list $e $nu $nr [expr {[shows] eq $s0}]] {{1 0 0 0 1} 0 0 1}

        # U4 the tab menu's Close
        if {!$GUI || ![winfo exists .tabs.x0]} {
            puts "skip: U4 ($engine) the tab menu's Close (the tab is a widget: no display, or no tab row, on this arm)"
        } else {
            set b [bench]
            set ::asked {} ; set ::answer no
            catch {tab_ctx_cmd .tabs.x0 close} ; update
            set e [empty_sheet] ; set s0 [shows]
            set nu [walk undo] ; set nr [walk redo]
            check "U4 ($engine) THE TAB MENU'S Close ON THE LAST TAB: ASKED ONCE, THE EMPTY SHEET, AND `u` DOES NOTHING (asked; the empty sheet; presses of `u`, of `U`; the window as right after the close)" \
                [list [llength $::asked] $e $nu $nr [expr {[shows] eq $s0}]] {1 {1 0 0 0 1} 0 0 1}
        }

        # G2 a tab that is NOT the last: the tab that stays keeps its undo list
        set b [bench]
        set w0 [xschem get current_win_path]
        set n0 [xschem get ntabs]
        catch {xschem new_schematic create {} $OTH} ; if {$GUI} { update }
        set w1 [xschem get current_win_path]
        if {$w1 eq $w0 || [xschem get ntabs] != $n0 + 1} {
            puts "skip: G2 ($engine) a tab that is not the last (this arm made no second place)"
        } else {
            xschem select instance [idx R3] ; xschem delete ; xschem unselect_all
            set ::asked {} ; set ::answer no
            close_schematic_window ; if {$GUI} { update }
            set back [list [expr {[xschem get current_win_path] eq $w0}] [xschem get ntabs] [file tail [xschem get schname]] [xschem get instances] [xschem get wires]]
            set nu [walk undo]
            set after [list [xschem get instances] [xschem get wires]]
            set nr [walk redo]
            check "G2 ($engine) A TAB THAT IS NOT THE LAST IS CLOSED AS BEFORE AND THE TAB THAT STAYS KEEPS ITS UNDO LIST (back on the bench's tab, places beside the first, its sheet, 2 devices, 3 wires; `u` walks its three steps; then 4 devices, 2 wires; `U` walks them again)" \
                [list $back $nu $after $nr] [list [list 1 $n0 tb.sch 2 3] 3 {4 2} 3]
        }
        # G3 `Cancel` at the question: nothing is closed and the undo list is as it was
        xschem set_modify 0
        catch {xschem exit force} ; if {$GUI} { update }
        set b [bench]
        set ::asked {} ; set ::answer {}
        close_schematic_window ; if {$GUI} { update }
        set kept [list [file tail [xschem get schname]] [xschem get instances] [xschem get wires] [xschem get modified]]
        set nu [walk undo]
        set after [list [xschem get instances] [xschem get wires]]
        check "G3 ($engine) Ctrl-w AND `Cancel`: NOTHING IS CLOSED AND `u` WALKS THE SHEET'S THREE STEPS AS BEFORE (asked once; the bench with its edit; presses of `u`; then 4 devices, 2 wires)" \
            [list [llength $::asked] $kept $nu $after] {1 {tb.sch 2 3 1} 3 {4 2}}
        xschem set_modify 0
        catch {xschem exit force} ; if {$GUI} { update }
    }
}
xschem set_modify 0
catch {xschem undo_type disk}
if {$GUI} { check "H1 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
    [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: $fail FAILED ($npass ok)" }
puts "RESULT: [expr {$fail == 0 ? {ALL PASS} : "$fail FAIL"}]"
exit [expr {$fail != 0}]
