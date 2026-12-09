# test_clear_empties_undo_2031.tcl -- issue 2031: File > Clear Schematic and File > Clear
# Symbol empty the undo list, as the close of the last tab does
# (doc/claude/issues/2031-*.md). After them the window is an empty new sheet, and `u` and
# Shift-u do nothing there.
#
#   U  the sheet cleared, on both undo engines (the steps kept on disk, in memory):
#        U1 `xschem clear schematic` (the verb of File > Clear Schematic and Ctrl-n), `No`
#        U2 `xschem clear symbol` (File > Clear Symbol)     U3 `xschem clear force`
#        U4 the File menu's entry and the key Ctrl-n (a display)
#        U5 `xschem clear force` inside a block, after a look that put the bench's list aside
#      after each: `u` until nothing changes and `U` until nothing changes leave the empty
#      new sheet as it is; the step files of the cleared sheet are gone from the disk
#   G  guards: an edit made on the new sheet is taken back and put back by `u` and `U` as
#      ever, and no further `u` reaches the cleared sheet; `Cancel` at `save file?` clears
#      nothing and keeps the list; a sheet loaded after a clear has its own list
#
# WHICH ROWS CARRY THE REPAIR: the receipt R10-B-fix.md says how each was seen red.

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

## the autosave is off: the new sheet is an untitled one, and an edit of it would leave
## untitled~.sch in the startup folder (test_no_untitled_litter). Group U5 switches it on for
## the bench's edit and off again before the new sheet is edited.
set ::autosave_backup 0
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch clear_empties_undo_2031]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { file mkdir [file dirname $p] ; set f [open $p w]; puts $f $body; close $f }

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
wfile [file join $scratch blk.sch] "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
set tbtext "$head
N 0 -100 0 -30 {lab=IN}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {colib/blk.sym} 700 0 0 0 {name=x1}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::descend_readonly 0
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
proc stepdirs {} { llength [glob -nocomplain -types d -directory $::XSCHEM_TMP_DIR xschem_undo_*] }
# EVERY BOX THAT ASKS is counted and answered with ::answer (`no`, `yes`, {} for Cancel)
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
# the bench in the window, with three edits that are not saved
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
# the empty new sheet a clear leaves: untitled, no device, no wire, no edit, the title unmarked
proc empty_sheet {{ext sch}} {
    lassign [shows] name ni nw mod title
    list [string match untitled*.$ext $name] $ni $nw $mod [expr {!$::GUI || ([string match *untitled*.$ext* $title] && ![string match "*.$ext\\**" $title])}]
}
proc file_is {p text} { set fh [open $p] ; set s [read $fh] ; close $fh ; expr {[string trim $s] eq [string trim $text]} }

foreach engine {disk memory} {
    group "U $engine" {
        wfile $TOP $tbtext
        xschem set_modify 0
        xschem undo_type [expr {$engine eq {disk} ? {memory} : {disk}}]
        xschem undo_type $engine

        # U1 the verb of File > Clear Schematic and of Ctrl-n, `No` at `save file?`
        set b [bench]
        set files1 [stepfiles]
        set ::asked {} ; set ::answer no
        xschem clear schematic ; if {$GUI} { update }
        set e [empty_sheet] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        check "U1 ($engine) `xschem clear schematic` (File > Clear Schematic, Ctrl-n) AND `No`: THE WINDOW IS AN EMPTY NEW SHEET AND `u` DOES NOTHING THERE (the bench had 3 devices, 3 wires, an edit; asked once; the empty sheet; presses of `u` that changed something; of `U`; the window after them as right after the clear; the file on disk as it was)" \
            [list $b [llength $::asked] $e $nu $nr [expr {[shows] eq $s0}] [file_is $TOP $tbtext]] \
            {{3 3 1} 1 {1 0 0 0 1} 0 0 1 1}
        if {$engine eq {disk}} {
            check "U1b (disk) THE STEP FILES OF THE CLEARED SHEET ARE NOT LEFT ON DISK (there were some before the clear; files and folders after it)" \
                [list [expr {$files1 > 0}] [stepfiles] [stepdirs]] {1 0 0}
        }

        # G1 the new sheet takes edits, and its own steps walk as ever
        xschem wire 0 0 100 0 ; if {$GUI} { update }
        xschem wire 0 50 100 50 ; if {$GUI} { update }
        set w2 [xschem get wires]
        set nu [walk undo] ; set wu [xschem get wires] ; set iu [xschem get instances]
        set nr [walk redo] ; set wr [xschem get wires]
        check "G1 ($engine) TWO WIRES DRAWN ON THE NEW SHEET: `u` TAKES BACK THOSE TWO STEPS AND NO MORE, `U` PUTS BOTH BACK (wires drawn; presses of `u`; wires and devices after; presses of `U`; wires after)" \
            [list $w2 $nu $wu $iu $nr $wr] {2 2 0 0 2 2}
        xschem set_modify 0

        # U2 File > Clear Symbol's verb
        set b [bench]
        set ::asked {} ; set ::answer no
        xschem clear symbol ; if {$GUI} { update }
        set e [empty_sheet sym] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        check "U2 ($engine) `xschem clear symbol` (File > Clear Symbol) AND `No`: THE EMPTY NEW SYMBOL, AND `u` DOES NOTHING (asked once; the empty sheet; presses of `u`, of `U`; the window as right after the clear)" \
            [list [llength $::asked] $e $nu $nr [expr {[shows] eq $s0}]] {1 {1 0 0 0 1} 0 0 1}

        # U3 the clear that asks nothing
        set b [bench]
        set ::asked {}
        xschem clear force ; if {$GUI} { update }
        set e [empty_sheet] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        check "U3 ($engine) `xschem clear force`: NOTHING ASKED, THE EMPTY SHEET, AND `u` DOES NOTHING (asked; the empty sheet; presses of `u`, of `U`; the window as right after the clear)" \
            [list [llength $::asked] $e $nu $nr [expr {[shows] eq $s0}]] {0 {1 0 0 0 1} 0 0 1}

        # U4 the menu's entry and the key
        if {!$GUI} {
            puts "skip: U4 ($engine) the File menu's entry and the key Ctrl-n (no display on this arm)"
        } else {
            set b [bench]
            set ::asked {} ; set ::answer no
            set m [xschem get top_path].menubar.file
            catch {$m invoke [$m index {Clear Schematic}]} ; update
            set e [empty_sheet] ; set s0 [shows]
            set nu [walk undo] ; set nr [walk redo]
            check "U4 ($engine) File > Clear Schematic, THE MENU'S ENTRY, AND `No`: ASKED ONCE, THE EMPTY SHEET, AND `u` DOES NOTHING (asked; the empty sheet; presses of `u`, of `U`; the window as right after the clear)" \
                [list [llength $::asked] $e $nu $nr [expr {[shows] eq $s0}]] {1 {1 0 0 0 1} 0 0 1}
            set b [bench]
            set ::asked {} ; set ::answer no
            catch {xschem callback .drw 2 400 300 110 0 0 4} ; update
            set e [empty_sheet] ; set s0 [shows]
            # the keys themselves: u, then Shift-u
            set before [shows]
            catch {xschem callback .drw 2 400 300 117 0 0 0} ; update
            set after_u [expr {[shows] eq $before}]
            catch {xschem callback .drw 2 400 300 85 0 0 1} ; update
            check "U4b ($engine) THE KEY Ctrl-n AND `No`, THEN THE KEYS u AND Shift-u: THE EMPTY SHEET STAYS AS IT IS (asked; the empty sheet; unchanged after u; after Shift-u)" \
                [list [llength $::asked] $e $after_u [expr {[shows] eq $s0}]] {1 {1 0 0 0 1} 1 1}
        }

        # U5 inside a block, after a look that put the bench's list aside (issue 2008)
        set ::autosave_backup 1
        set b [bench]
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        set where [list [xschem get currsch] [file tail [xschem get schname]]]
        set ::asked {}
        xschem clear force ; if {$GUI} { update }
        set ::autosave_backup 0
        set e [empty_sheet] ; set s0 [shows]
        set nu [walk undo] ; set nr [walk redo]
        check "U5 ($engine) `xschem clear force` INSIDE A BLOCK, THE BENCH'S LIST PUT ASIDE BY THE WAY DOWN: THE EMPTY SHEET AT THE TOP LEVEL, `u` DOES NOTHING, AND NO STEP FILE OF THE BENCH IS LEFT (in the block; the level after; the empty sheet; presses of `u`, of `U`; the window as right after the clear; step files and folders on disk)" \
            [list $where [xschem get currsch] $e $nu $nr [expr {[shows] eq $s0}] [stepfiles] [stepdirs]] \
            {{1 blk.sch} 0 {1 0 0 0 1} 0 0 1 0 0}
        foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }

        # G2 `Cancel` at `save file?`: nothing is cleared and the undo list is as it was
        set b [bench]
        set ::asked {} ; set ::answer {}
        xschem clear schematic ; if {$GUI} { update }
        set kept [list [file tail [xschem get schname]] [xschem get instances] [xschem get wires] [xschem get modified]]
        set nu [walk undo]
        set after [list [xschem get instances] [xschem get wires]]
        check "G2 ($engine) `xschem clear schematic` AND `Cancel`: NOTHING IS CLEARED AND `u` WALKS THE SHEET'S THREE STEPS AS BEFORE (asked once; the bench with its edit; presses of `u`; then 5 devices, 2 wires)" \
            [list [llength $::asked] $kept $nu $after] {1 {tb.sch 3 3 1} 3 {5 2}}
        xschem set_modify 0

        # G3 a sheet loaded after a clear has its own list
        xschem clear force
        xschem load $OTH ; xschem unselect_all
        xschem select instance [idx R3] ; xschem delete ; xschem unselect_all
        set nu [walk undo]
        check "G3 ($engine) A SHEET LOADED AFTER A CLEAR: ITS OWN STEP IS TAKEN BACK BY `u`, AND NO MORE (presses of `u`; the sheet, its 2 devices)" \
            [list $nu [file tail [xschem get schname]] [xschem get instances]] {1 oth.sch 2}
        xschem set_modify 0
        xschem clear force ; if {$GUI} { update }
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
