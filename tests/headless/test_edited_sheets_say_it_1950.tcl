# test_edited_sheets_say_it_1950.tcl -- issue 1950: three places where a sheet with
# unsaved edits was passed over without a word (doc/claude/issues/1950-*.md).
#
#   N  a netlist asked from ASE-L while a block of the design is edited in ANOTHER
#      tab or window: the netlist is written (it reads that block from its saved
#      file) and the Command window names the sheet (ase::edited_elsewhere_say,
#      asked by ase::netlist_in_place; the engine's `xschem get unsaved_elsewhere`).
#   R  Simulation > Run from inside a block with unsaved edits: the run goes ahead
#      on the netlist as it stands and says so, in the Command window and over the
#      status bar of the session window (ase::run_stale_why,
#      ase::ui::do_run_existing, ase::ui::runstale_why; the line is put up by
#      ase::ui::nocards_show, the notice of issue 1938, and stands beside it).
#   V  File > Save on a read-only sheet: a sentence that names Edit > Make
#      Editable, at every door (the menu entry, the toolbar, Ctrl-s, the command
#      typed), in place of `xschem save: schematic is read-only (use 'saveas' to
#      write a copy)` (save_readonly_sentence, save_readonly_say, save_door).
#
# Every row reads what the user has after their NEXT action: the netlist file,
# the sheet's file on the disk, the sheet, the line over the status bar.
#
# WHICH ROWS CARRY THE REPAIR. Red on the code before the change (binary and Tcl
# of `0104ce013`, the first form of this suite run before any source change):
# V1, V3, V4, V5, V6, N1, N4, N5, R2, R3, R4 (and V0, N0, R0, which only read
# that a proc was there and are dropped since). Guards, green without it: F0,
# V2 (the cure itself always worked), V7, N2, N3, E1.
# SECOND PASS. R6 is red on the first cut of this change, which asked the window
# the editor is on (seen with ase::ui::runstale_ask put back to that form for
# one run of this suite).

# THE REPAIR PASS (after the second reader). New rows, each red on the code of
# the first hand-back (this suite run against that Tcl as the share directory
# and that binary; the receipt says how): H1, H2, H3 (`Run` on a bench edited
# since its netlist), H4 (asked from inside a block), HB and HB2 (the same in the
# session window, and with the editor on another window), V8 (the status line
# after the cure), V9 (a read-only sheet with NO unsaved edit: the three doors
# as before this issue), V10 (the tab menu's Save names the sheet), M1 (the
# line goes at the save, and comes back at the next edit, with the ASE-L window
# not touched). R3 now waits for a run the product itself ends (a child process
# started through `execute`, its end through ase::ui::run_finished). R4 plants
# the sentence of issue 1938 in the product's own words (read out of
# ase::op_cards_capture); its cause (the autosave off) is not driven. Dropped:
# V0, R0 and N0 read only that a proc or a getter is there.
# THE CLOSING PASS. T1 (ASE-L's handler of the editor's event made to fail) and V11
# (the status line with a 40-character file name) are red on the code of the
# repair pass (this suite run before the two changes). M1 now reads the
# product's own sentence standing before the save, so it is red on the code
# before the item too (seen with the Tcl of `0104ce013` as the share directory).

source [file join [file dirname [info script]] scratch.tcl]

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

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch edited_sheets_say_it_1950]
test_sim_registry_isolate
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# =============================================================================
# THE FIXTURE, in the scratch folder
#   tb    V1, RD, x1 (blk)
#   blk   R1, R3 (the device the user deletes in the block)
#   oth   a sheet no design uses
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
fx_sym blk.sym
wfile [file join $scratch blk.sch] "$head
N 100 -100 100 -30 {}
N 100 30 100 100 {}
N 300 100 300 130 {}
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}
C {devices/lab_pin} 300 100 0 0 {name=l3 lab=A}
C {devices/lab_pin} 300 190 0 0 {name=l4 lab=B}"
wfile [file join $scratch oth.sch] "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}"
wfile [file join $scratch tb.sch] "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
puts $f "DEFINE mlib [file join $scratch mlib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set TOP [file join $scratch tb.sch]
set BLK [file join $scratch blk.sch]
set OTH [file join $scratch oth.sch]
set SYM [file join $scratch blk.sym]
set TOP0 [rbin $TOP]
set BLK0 [rbin $BLK]
set OTH0 [rbin $OTH]
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set RUN [file join $scratch run]
file mkdir $RUN
set NL [file join $RUN tb.spice]
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
set STATE [dict create design [dict create lib colib cell tb view schematic] \
               rundir $RUN simulator ngspice save_op_params 0]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] [xschem get readonly] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc down {inst} { xschem unselect_all ; xschem select instance [idx $inst] ; xschem descend ; xschem unselect_all ; return [at] }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc baksig {} {
    set t {}
    foreach f [baks] { set p [file join $::scratch $f] ; lappend t [list $f [file size $p] [exec stat -c %y $p]] }
    return $t
}
proc fresh {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    file delete -force $::NL
    wbin $::TOP $::TOP0 ; wbin $::BLK $::BLK0 ; wbin $::OTH $::OTH0
    set ::autosave_backup 1
    xschem set readonly 0
    xschem load $::TOP
    xschem set netlist_type spice
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# THE USER'S STEPS: into the block, Edit > Make Editable, Delete of R3
proc edit_block {} { down x1 ; xschem set readonly 0 ; del R3 }
# the door of every netlist of ASE-L, on both arms (as the suite of issue 1937 asks it)
if {!$GUI && [llength [info procs ::ase::netlist_in_place]]} {
    rename ::ase::netlist_in_place ::ase::netlist_in_place_1950
    proc ::ase::netlist_in_place {state cell} {
        set had [info exists ::has_x] ; set v {}
        if {$had} { set v $::has_x ; unset ::has_x }
        set rc [catch {::ase::netlist_in_place_1950 $state $cell} r o]
        if {$had} { set ::has_x $v }
        return -options $o $r
    }
}
proc door {} {
    set fake 0 ; set stub 0
    if {![info exists ::has_x]} { set ::has_x 1 ; set fake 1 }
    if {$fake && [llength [info commands ::winfo]] == 0} { proc ::winfo {args} { return 0 } ; set stub 1 }
    set rc [catch {ase::netlist $::STATE} r]
    if {$stub} { rename ::winfo {} }
    if {$fake} { unset -nocomplain ::has_x }
    return [list $rc $r]
}
# the netlist the door wrote: {written; RD at its top; R3 inside the block's subcircuit}
proc nl {} {
    if {![file exists $::NL]} { return {0 - -} }
    set t [rfile $::NL]
    set i [string first "\n.subckt blk" [string tolower $t]]
    set top $t ; set sub {}
    if {$i >= 0} { set top [string range $t 0 $i] ; set sub [string range $t $i end] }
    return [list 1 [regexp -line -nocase {^RD } $top] [regexp -line -nocase {^R3 } $sub]]
}
# WHAT THE COMMAND WINDOW WAS TOLD: every line given to it, on both arms
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1950 }
# ⚠ IT ANSWERS NOTHING, AS THE PRODUCT'S OWN PROC DOES. The engine mirrors every logged
# action into the Command window through this proc (log_action_echo, util.c) and leaves
# the answer of that call as the answer of the command being logged. A stand-in that
# ended in its `catch` answered `0`, so with the action log on (the regression's display
# lane; `run_suites.sh` passes --nolog) `xschem save` answered `0` and the menu's pick
# echoed that as its output: row V8 was red there and green alone.
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1950]]} { catch {::ciw_echo_1950 $line $tag} }
    return
}
proc said {pat} { set n 0 ; foreach m $::said { if {[string match $pat $m]} { incr n } } ; return $n }
proc saidline {pat} { foreach m $::said { if {[string match $pat $m]} { return $m } } ; return {} }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
set ::NOTED {}
proc note_once {s} { if {$s ne {} && [lsearch -exact $::NOTED $s] < 0} { lappend ::NOTED $s ; puts "note: the sentence as the product says it: $s" } }
proc in {s what} { expr {[string first $what $s] >= 0} }

group F {
    check "F0 the fixture: the top opens editable, the user's descend lands read-only in the block (browse mode)" \
        [list [fresh] [down x1]] {{0 tb.sch 0} {1 blk.sch 1}}
}

# =============================================================================
# V  File > Save on a read-only sheet with unsaved edits
# =============================================================================
group V {
    fresh ; edit_block ; xschem set readonly 1
    set b0 [rbin $BLK] ; set sig0 [baksig] ; set ::said {}
    set rc [catch {xschem save} r]
    note_once $r
    check "V1 THE BLOCK EDITED (R3 deleted), THEN MADE READ-ONLY, `xschem save` TYPED: it answers a sentence that names the sheet, Edit > Make Editable and File > Save, and not the word of the command; nothing was written or changed ({raised; names 'blk.sch'; names Edit > Make Editable; names File > Save; says `saveas`; modified; R3 on the sheet; the file as before; the autosave files as before})" \
        [list $rc [in $r {'blk.sch'}] [in $r {Edit > Make Editable}] [in $r {File > Save}] [in $r saveas] \
              [xschem get modified] [has R3] [expr {[rbin $BLK] eq $b0}] [expr {[baksig] eq $sig0}]] \
        {1 1 1 1 0 1 0 1 1}
    # THE CURE THE SENTENCE NAMES: Edit > Make Editable (the entry's own command), then File > Save
    toggle_readonly
    set rc2 [catch {xschem save} r2]
    check "V2 THE CURE FOLLOWED (Edit > Make Editable, File > Save): the edit is on the disk ({raised; read-only; modified; R3 in the file})" \
        [list $rc2 [xschem get readonly] [xschem get modified] [regexp {name=R3} [rfile $BLK]]] {0 0 0 0}
    fresh ; edit_block ; xschem set readonly 1
    set copy [file join $scratch blkcopy.sch]
    file delete -force $copy
    set b0 [rbin $BLK]
    set rc3 [catch {xschem saveas $copy schematic} r3]
    check "V7 FILE > SAVE AS FROM THE SAME SHEET still writes a copy with the edit, and the first file is as it was ({raised; the copy is there; R3 in the copy; the first file as before})" \
        [list $rc3 [file exists $copy] [expr {[file exists $copy] && [regexp {name=R3} [rfile $copy]]}] [expr {[rbin $BLK] eq $b0}]] {0 1 0 1}
    file delete -force $copy
    xschem set_modify 0
    # A READ-ONLY SHEET WITH NO UNSAVED EDIT (every block the user descends into in browse
    # mode): what it always answered (measured on the tree before this issue)
    set RAW {xschem save: schematic is read-only (use 'saveas' to write a copy)}
    fresh ; down x1
    set rc [catch {xschem save} r]
    check "V9 A READ-ONLY BLOCK WITH NO UNSAVED EDIT, `xschem save` TYPED: the answer of before this issue, word for word ({raised; the words are the old ones; read-only; modified})" \
        [list $rc [expr {$r eq $RAW}] [xschem get readonly] [xschem get modified]] {1 1 1 0}
    if {!$GUI} {
        puts "skip: V3 V4 V5 V6 V8 V9 V10 V11 the doors of the window (the File menu's entry, the toolbar, Ctrl-s, the tab menu: no display on this arm)"
    } else {
        # what a door did: {it raised (the user gets Tk's error box); the Command window names
        # Edit > Make Editable; modified; R3 on the sheet; the file as before}
        proc door_row {script} {
            set ::said {}
            set b0 [rbin $::BLK]
            set rc [catch {uplevel #0 $script} r]
            update
            note_once [saidline {*Edit > Make Editable*}]
            return [list $rc [expr {[said {*'blk.sch'*Edit > Make Editable*File > Save*}] > 0}] \
                        [xschem get modified] [has R3] [expr {[rbin $::BLK] eq $b0}]]
        }
        fresh ; edit_block ; xschem set readonly 1
        set m [xschem get top_path].menubar.file
        check "V3 FILE > SAVE (the menu's entry, invoked): no raise, the sentence is in the Command window, the edit stays ({raised; said; modified; R3 on the sheet; the file as before})" \
            [door_row [list $m invoke [$m index Save]]] {0 1 1 0 1}
        check "V4 CTRL-S IN THE DRAWING AREA: the same ({raised; said; modified; R3 on the sheet; the file as before})" \
            [door_row {xschem callback .drw 2 400 300 115 0 0 4}] {0 1 1 0 1}
        set tb [xschem get top_path].toolbar.bFileSave
        if {[winfo exists $tb]} {
            check "V5 THE TOOLBAR'S Save File BUTTON: the same ({raised; said; modified; R3 on the sheet; the file as before})" \
                [door_row [list $tb invoke]] {0 1 1 0 1}
        } else {
            puts "skip: V5 the toolbar's Save File button (no toolbar in this window)"
        }
        set st {}
        catch {set st [xschem get statusmsg]}
        check "V6 the window's own status line says it too, where the user pressed, and names the sheet it is about (names 'blk.sch'; says NOT saved; names Edit > Make Editable)" \
            [list [in $st {'blk.sch'}] [in $st {NOT saved}] [in $st {Edit > Make Editable}]] {1 1 1}
        # THE CURE, and the status line after each step (the pointer is not moved)
        toggle_readonly ; update
        set s1 [xschem get statusmsg]
        set m [xschem get top_path].menubar.file
        set ::said {}
        set rc [catch {$m invoke [$m index Save]} r] ; update
        set s2 [xschem get statusmsg]
        # WHAT THE PICK ANSWERED: every line but the action log's own mirror of the command
        # (`xschem save`, there when the log is on and absent under --nolog; it is the
        # logged action, not an answer). Printed when there is any, so a red says what.
        set ans8 [lsearch -all -inline -not -exact $::said {xschem save}]
        if {[llength $ans8]} { puts "note: V8 the Command window was told: [join $ans8 { || }]" }
        check "V8 THE CURE FOLLOWED AT THE DOORS (Edit > Make Editable, then the File menu's Save): the save works and the status line no longer says NOT saved, after either step, with the pointer still; the save that worked answers nothing, as it always did (the line after Make Editable says NOT saved; after the save; {raised; the answer}; lines the Command window got from the pick's answer; modified; R3 in the file)" \
            [list [in $s1 {NOT saved}] [in $s2 {NOT saved}] [list $rc $r] [llength $ans8] [xschem get modified] [regexp {name=R3} [rfile $BLK]]] {0 0 {0 {}} 0 0 0}
        # the no-edit case at the three doors: {raised; the old words; lines in the Command
        # window about read-only; the status line is the one that stood}
        proc quiet_row {script} {
            set ::said {}
            xschem statusmsg {THE-LINE-THAT-STOOD}
            set rc [catch {uplevel #0 $script} r]
            update
            set st [xschem get statusmsg]
            return [list $rc [expr {$r eq $::RAW}] [said {*read-only*}] [in $st {NOT saved}] [in $st {Make Editable}]]
        }
        fresh ; down x1
        set m [xschem get top_path].menubar.file
        set q1 [quiet_row [list $m invoke [$m index Save]]]
        set q2 [quiet_row {xschem callback .drw 2 400 300 115 0 0 4}]
        set tb [xschem get top_path].toolbar.bFileSave
        set q3 {1 1 0 0 0}
        if {[winfo exists $tb]} { set q3 [quiet_row [list $tb invoke]] } else { puts "skip: V9 the toolbar's leg (no toolbar in this window)" }
        check "V9 A READ-ONLY BLOCK WITH NO UNSAVED EDIT AT THE THREE DOORS: each does what it did before this issue: the File menu's Save and the toolbar raise the old words, Ctrl-s says nothing, and no door writes the status line ({raised; the old words; lines about read-only in the Command window; the status line says NOT saved; names Make Editable} for the menu; Ctrl-s; the toolbar; then read-only, modified)" \
            [list $q1 $q2 $q3 [xschem get readonly] [xschem get modified]] {{1 1 0 0 0} {0 0 0 0 0} {1 1 0 0 0} 1 0}
        # the tab menu's Save of ANOTHER tab, read-only with its edit, the bench's tab in front
        fresh
        set W1 [xschem get current_win_path]
        xschem new_schematic create {} $BLK ; update
        set W2 [xschem get current_win_path]
        del R3 ; xschem set readonly 1
        set b0 [rbin $BLK]
        xschem new_schematic switch $W1 ; update
        set but {}
        if {[winfo exists .tabs]} {
            foreach b [winfo children .tabs] { if {![catch {$b cget -command} c] && [lindex $c 3] eq $W2} { set but $b } }
        }
        if {$but eq {}} {
            puts "skip: V10 the tab menu's Save of another tab (this session has no tab for the second sheet)"
        } else {
            set ::said {} ; xschem statusmsg {THE-LINE-THAT-STOOD}
            set rc [catch {tab_ctx_cmd $but save} r] ; update
            # the status line the tabs share, as the window shows it
            set st {}
            catch {set st [[xschem get top_path].statusbar.1 cget -text]}
            check "V10 THE TAB MENU'S SAVE OF ANOTHER TAB, READ-ONLY WITH ITS EDIT, THE EDITABLE BENCH IN FRONT: no raise, the editor is back on the bench, and the status line and the Command window both name the sheet that was not saved ({raised}; the editor's window is the bench's; the bench is editable; the status line names 'blk.sch'; the Command window names it; the block's file as before)" \
                [list $rc [expr {[xschem get current_win_path] eq $W1}] [xschem get readonly] [in $st {'blk.sch'}] \
                      [expr {[said {*'blk.sch'*Edit > Make Editable*}] > 0}] [expr {[rbin $BLK] eq $b0}]] {0 1 0 1 1 1}
        }
        xschem new_schematic switch $W2 ; update
        xschem set readonly 0 ; xschem set_modify 0
        catch {xschem new_schematic destroy $W2 {}}
        catch {xschem new_schematic switch $W1} ; update
        xschem statusmsg { }
        # THE STATUS LINE WITH A FILE NAME OF 40 CHARACTERS: the way out comes first and is whole,
        # by the pixels of the label at the screen size this arm runs on
        fresh
        set nm "blk_[string repeat x 32].sch"
        set LONG [file join $scratch $nm]
        file copy -force $BLK $LONG
        xschem load $LONG ; del R3 ; xschem set readonly 1
        xschem callback .drw 2 400 300 115 0 0 4 ; update
        set lbl [xschem get top_path].statusbar.1
        set st [$lbl cget -text]
        set cure {Edit > Make Editable first, then File > Save}
        set ic [string first $cure $st]
        set need [font measure [$lbl cget -font] [string range $st 0 [expr {$ic + [string length $cure] - 1}]]]
        set have [winfo width $lbl]
        puts "note: the status line with a 40-character name, screen [winfo screenwidth .]x[winfo screenheight .]: the words up to the end of the way out need $need px of the label's $have px; the whole line [font measure [$lbl cget -font] $st] px: $st"
        check "V11 THE STATUS LINE OF A REFUSED SAVE, THE SHEET'S FILE NAME 40 CHARACTERS LONG: the way out stands before the name and fits the label whole, so a long name is what is cut, never the cure (the name's length; the line has the way out; it stands before the name; says NOT saved; its pixels fit the label)" \
            [list [string length $nm] [expr {$ic >= 0}] [expr {$ic >= 0 && $ic < [string first $nm $st]}] [in $st {NOT saved}] [expr {$ic >= 0 && $need <= $have}]] {40 1 1 1 1}
        xschem set_modify 0 ; xschem set readonly 0
        fresh
        file delete -force $LONG
        xschem statusmsg { }
    }
}

# =============================================================================
# N  a block of the design edited in ANOTHER tab or window
# =============================================================================
group N {
    fresh
    if {!$GUI} {
        puts "skip: N1 N2 N3 N4 N5 a second tab (a tab needs a display: none on this arm)"
        return
    }
    set W1 [xschem get current_win_path]
    xschem new_schematic create {} $BLK ; update
    set W2 [xschem get current_win_path]
    if {$W2 eq $W1} { error "the second tab did not open" }
    del R3
    set sig0 [baksig]
    xschem new_schematic switch $W1 ; update
    set ::said {}
    set r [door]
    set line [saidline {*'blk.sch'*another tab or window*}]
    note_once $line
    xschem new_schematic switch $W2 ; update
    set there [list [file tail [xschem get schname]] [has R3] [xschem get modified] [expr {[baksig] eq $sig0}]]
    xschem new_schematic switch $W1 ; update
    check "N1 THE BLOCK EDITED IN A SECOND TAB (R3 deleted, not saved), THE NETLIST ASKED ON THE DESIGN'S TAB: it is written and holds the saved block, and the Command window names the sheet, once; the other tab keeps its edit ({raised; {netlist: written, RD, R3 in the block}; lines that name 'blk.sch' and the other tab; the line says the netlist is without the edits; names File > Save; the other tab: sheet, R3 on it, modified, the autosave files as before})" \
        [list [lindex $r 0] [nl] [said {*'blk.sch'*another tab or window*}] [in $line {without those edits}] [in $line {File > Save}] $there] \
        {0 {1 1 1} 1 1 1 {blk.sch 0 1 1}}
    # from inside the block on the design's tab (that copy of the block holds no edit)
    down x1
    set ::said {}
    set r [door]
    check "N4 THE SAME ASKED FROM INSIDE THE BLOCK ON THE DESIGN'S TAB, where that sheet holds no edit: written, and the line is said ({raised; {netlist}; lines; where the window is after})" \
        [list [lindex $r 0] [nl] [said {*'blk.sch'*another tab or window*}] [at]] {0 {1 1 1} 1 {1 blk.sch 1}}
    xschem go_back 0
    # controls: the other tab's edit saved away (flag off); a sheet no design uses, edited
    xschem new_schematic switch $W2 ; update
    xschem set_modify 0
    xschem new_schematic switch $W1 ; update
    set ::said {}
    set r [door]
    check "N2 control: the other tab holds no unsaved edit: nothing is said ({raised; lines about another tab})" \
        [list [lindex $r 0] [said {*another tab or window*}]] {0 0}
    xschem new_schematic switch $W2 ; update
    xschem load $OTH ; del R3
    xschem new_schematic switch $W1 ; update
    set ::said {}
    set r [door]
    check "N3 control: the other tab holds an edited sheet the design does not use: nothing is said ({raised; lines about another tab})" \
        [list [lindex $r 0] [said {*another tab or window*}]] {0 0}
    # a symbol of the design with unsaved edits in the other tab
    xschem new_schematic switch $W2 ; update
    xschem set_modify 0
    xschem load $SYM ; xschem set_modify 1
    xschem new_schematic switch $W1 ; update
    set ::said {}
    set r [door]
    note_once [saidline {*'blk.sym'*another tab or window*}]
    check "N5 A SYMBOL OF THE DESIGN FLAGGED AS EDITED IN THE OTHER TAB: the netlist is written and the line names the symbol ({raised; lines that name 'blk.sym'})" \
        [list [lindex $r 0] [said {*'blk.sym'*another tab or window*}]] {0 1}
    xschem new_schematic switch $W2 ; update
    xschem set_modify 0
    catch {xschem new_schematic destroy $W2 {}}
    catch {xschem new_schematic switch $W1}
    update
}

# =============================================================================
# R  Simulation > Run from inside a block with unsaved edits
# =============================================================================
# what `Run` would say, asked as the door asks it; a word when the product has no such proc
proc rsw {} { if {[catch {ase::run_stale_why $::TOP} r]} { return NO-ANSWER } ; return $r }
proc bw {} { if {[catch {ase::run_stale_bench_why $::TOP $::NL} r]} { return NO-ANSWER } ; return $r }
group R {
    fresh
    set a [rsw]
    edit_block
    set c [rsw]
    note_once $c
    check "R1 WHAT RUN SAYS: nothing at the design with no edit; inside the block with R3 deleted and not saved, a sentence that names the sheet, says the netlist does not hold the edits, and names the cure ({at the design; names 'blk.sch'; `the netlist does not hold`; names File > Save; names Netlist and Run})" \
        [list $a [in $c {'blk.sch'}] [in $c {the netlist does not hold}] [in $c {(File > Save)}] [in $c {Netlist and Run}]] \
        {{} 1 1 1 1}
    xschem save
    check "R1 the cure's first step followed (File > Save in the block): nothing to say any more" [rsw] {}
}
# =============================================================================
# H  `Run` on a BENCH edited since its netlist was written
# =============================================================================
group H {
    fresh
    set r0 [door]
    set a [bw]                                    ;# the netlist, then Run with nothing between
    xschem zoom_full ; xschem select instance [idx RD] ; xschem unselect_all ; xschem zoom_in
    set b [bw]                                    ;# a zoom, a selection
    del RD
    set c [bw]                                    ;# THE CARD'S CASE: an edit on the bench, not saved
    note_once $c
    xschem undo
    set u [list [has RD] [xschem get modified] [bw]]   ;# `u` back to what was netlisted
    xschem redo
    xschem save
    set sv [list [xschem get modified] [bw]]      ;# a save between
    fresh ; del RD
    set r1 [door]
    set e [list [nl] [bw]]                        ;# the netlist written WITH the edit on the sheet
    del V1
    set e2 [bw]                                   ;# ... and the bench edited again after it
    fresh
    door
    del RD
    xschem netlist -noalert $NL                   ;# the netlist file written again by another hand
    set o [list [nl] [bw]]
    # the window standing INSIDE A BLOCK while the bench above holds the unsaved edit (it is in
    # the bench's autosave file): Run from there is asked the same
    fresh
    door
    del RD
    down x1
    set inblk [list [at] [bw]]
    fresh
    door
    down x1
    set inblk0 [list [at] [bw]]
    check "H4 RUN ASKED FROM INSIDE A BLOCK (no edit in it) WHILE THE BENCH ABOVE WAS EDITED SINCE ITS NETLIST: the bench is named; with no edit on the bench, nothing ({where; the sentence is the card's}; the control: {where; the answer})" \
        [list [list [lindex $inblk 0] [expr {[lindex $inblk 1] eq $c && $c ni {{} NO-ANSWER}}]] $inblk0] {{{1 blk.sch 1} 1} {{1 blk.sch 1} {}}}
    check "H1 THE PLAIN CASES, WHERE THE NETLIST HOLDS THE SHEET: `Run` has nothing to say (the netlist was written: {raised}; then what Run would say: with nothing between; after a zoom and a selection; after an edit and a save: {modified; the answer}; after a netlist written with the edit on the sheet: {{netlist: written, RD, R3}; the answer})" \
        [list [lindex $r0 0] $a $b $sv [lindex $r1 0] $e] {0 {} {} {0 {}} 0 {{1 0 1} {}}}
    check "H2 THE CARD'S CASE: RD DELETED ON THE BENCH AFTER THE NETLIST, NOT SAVED: a sentence that names the bench, says it was edited after the netlist was written and is not saved, and names the cure (names 'tb.sch'; `was edited after the netlist was written`; `is not saved`; names Netlist and Run; says `does not hold`)" \
        [list [in $c {'tb.sch'}] [in $c {was edited after the netlist was written}] [in $c {is not saved}] [in $c {Netlist and Run}] [in $c {does not hold}]] {1 1 1 1 0}
    check "H3 WHAT THE RECORD CANNOT TELL, AND WHAT IS SAID THERE: after `u` back to the netlisted sheet the editor keeps the sheet marked and the same sentence stands, in words that are still true ({RD on the sheet; modified; the sentence is the card's}); a bench already edited when its netlist was written and edited again: nothing; a netlist file written again by another hand: nothing ({{netlist}; the answer})" \
        [list [list [lindex $u 0] [lindex $u 1] [expr {[lindex $u 2] eq $c && $c ne {} && $c ne {NO-ANSWER}}]] $e2 $o] {{1 1 1} {} {{1 0 1} {}}}
}
proc t_until {script {ms 20000}} {
    set t0 [clock milliseconds]
    while {[clock milliseconds] - $t0 < $ms} {
        if {![catch {uplevel #0 $script} r] && $r} { return 1 }
        after 20 ; catch {update}
    }
    return 0
}
proc seen {w} {
    update idletasks
    if {![winfo exists $w] || ![winfo ismapped $w]} { return NOT-SHOWN }
    set top [winfo toplevel $w]
    set y0 [expr {[winfo rooty $w] - [winfo rooty $top]}]
    if {$y0 < 0 || $y0 + [winfo height $w] > [winfo height $top]} { return OUT-OF-ITS-WINDOW }
    if {[winfo rooty $w] < 0 || [winfo rooty $w] + [winfo height $w] > [winfo screenheight $w]} { return OFF-SCREEN }
    if {[winfo rootx $w] < 0 || [winfo rootx $w] + [winfo width $w] > [winfo screenwidth $w]} { return OFF-SCREEN }
    return [$w cget -text]
}
if {!$GUI} {
    puts "skip: HB HB2 R2 R3 R4 R6 M1 T1 the session window's status bar at Run (no display on this arm)"
} else {
    group RW {
        fresh
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        file copy -force $BLK [file join $mlib mblk schematic mblk.sch]
        file copy -force $SYM [file join $mlib mblk symbol mblk.sym]
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $gkey]
        dict set st rundir [file join $scratch mrun]
        dict set st analyses {{type op enabled 1}}
        dict set st save_op_params 0
        ase::session_update $gkey $st
        ase::open_state mlib bench ngspice_state1
        update
        set gtop [ase::ui::window_for $gkey]
        ase::ui::design_window $gkey
        update
        # the netlist written last, by the product, before any edit
        file mkdir [file join $scratch mrun]
        set MNL [file join $scratch mrun bench.spice]
        set nrc [catch {ase::netlist [ase::session_state $gkey]} nr]
        if {$nrc || ![file exists $MNL]} { error "the bench's netlist was not written: $nr" }
        set nl0 [rbin $MNL]
        # THE SIMULATOR IS NOT STARTED. The step after the door's own checks is replaced: it
        # answers a run id, and for the one run of rows R2/R3 it starts a child process
        # through the product's own `execute`, which lives until the suite lets it go, and
        # whose end the product itself handles (the door's callback, ase::ui::run_finished).
        set ::REALRUN 0
        set ::GO [file join $scratch go.flag]
        file delete -force $::GO
        rename ::ase::run_deck ::ase::run_deck_1950
        proc ::ase::run_deck {state nl {cb {}}} {
            set ::RAN $nl
            if {!$::REALRUN} { return 0 }
            set ::execute(callback) $cb
            return [execute 0 sh -c "while \[ ! -e '$::GO' \]; do sleep 0.1; done"]
        }
        proc run_over {} { catch {ase::ui::drop_trace $::gkey} ; ase::session_setattr $::gkey run_id {} }
        set m $gtop.mb.sim
        # control first: Run at the design with no edit says nothing
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set c0 [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [seen $gtop.why] [said {*the netlist*}]]
        run_over ; ase::ui::set_status $gkey ok ; update
        # THE BENCH EDITED SINCE ITS NETLIST: Edit > Make Editable (the design's window opens
        # read-only), V1 deleted on the bench, not saved, then Run
        xschem set readonly 0
        del V1
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set bl [seen $gtop.why]
        note_once $bl
        set hb [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [in $bl {'bench.sch'}] [in $bl {was edited after the netlist was written}] \
                    [said {*'bench.sch'*was edited after the netlist was written*}] [expr {[rbin $MNL] eq $nl0}] [has V1] [xschem get modified]]
        run_over ; ase::ui::set_status $gkey ok ; update
        set bl2 [seen $gtop.why]
        # the editor on ANOTHER window (as after a run, when its plots have it): the bench's
        # line is asked of the window that holds the bench
        set WD [xschem get current_win_path]
        xschem new_schematic create {} $OTH ; update
        set WO [xschem get current_win_path]
        ase::ui::set_status $gkey ok ; update
        set bl3 [seen $gtop.why]
        check "HB2 THE EDITOR ON ANOTHER WINDOW, THE BENCH STILL EDITED: the bench's line stands through a change of the status (another window is current; the line is the same)" \
            [list [expr {$WO ne $WD}] [expr {$bl3 eq $bl && $bl ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}]] {1 1}
        catch {xschem new_schematic destroy $WO {}}
        catch {xschem new_schematic switch $WD} ; update
        # the user's File > Save on the bench; the ASE-L window is not touched
        xschem save ; update
        check "HB SIMULATION > RUN ON THE BENCH WITH V1 DELETED SINCE THE NETLIST, NOT SAVED (the menu's entry): the run goes ahead, the status word is the run's, and the bench is named over the status bar, on screen, and in the Command window; it stands after the run and goes at File > Save with the ASE-L window not touched (control with no edit: {ran; status; line; lines}; then {ran; the status; the line names 'bench.sch'; says it was edited after the netlist was written; the Command window has it; the netlist file as before; V1 on the sheet; modified}; the line after the run is the same; after the save: the line; the status; modified)" \
            [list $c0 $hb [expr {$bl2 eq $bl}] [seen $gtop.why] [$gtop.status.stat cget -text] [xschem get modified]] \
            [list {1 {Status: Running} NOT-SHOWN 0} {1 {Status: Running} 1 1 1 1 0 1} 1 NOT-SHOWN {Status: Ready} 0]
        # the user's steps: into the block, Make Editable, Delete of R3, then Simulation > Run
        xschem unselect_all ; xschem select instance [idx x1] ; xschem descend ; xschem unselect_all
        xschem set readonly 0 ; del R3
        set here [at]
        set ::RAN {} ; set ::said {} ; set ::REALRUN 1
        catch {$m invoke [$m index Run]} ; update
        set ::REALRUN 0
        set line [seen $gtop.why]
        note_once $line
        check "R2 SIMULATION > RUN FROM INSIDE THE EDITED BLOCK (the menu's entry), A RUN THAT IS UNDER WAY: the status word is the run's, and the sheet is named over the status bar, on screen, and in the Command window; nothing moved (ran; the status; the line names the sheet; says the netlist does not hold the edits; the Command window has it; the netlist file as before; where before; after; R3 on the sheet; modified)" \
            [list [expr {$::RAN ne {}}] [$gtop.status.stat cget -text] [in $line {'mblk.sch'}] [in $line {the netlist does not hold}] \
                  [said {*'mblk.sch'*the netlist does not hold*}] [expr {[rbin $MNL] eq $nl0}] $here [at] [has R3] [xschem get modified]] \
            [list 1 {Status: Running} 1 1 1 1 {1 mblk.sch 0} {1 mblk.sch 0} 0 1]
        # THE RUN ENDS BY ITSELF (the child is let go): the product writes the status
        wfile $::GO go
        set ended [t_until {expr {[$::gtop.status.stat cget -text] ne {Status: Running}}} 30000]
        update
        file delete -force $::GO
        set l2 [seen $gtop.why]
        check "R3 THE RUN'S OWN END (the product's ase::ui::run_finished, after the child process ended): the status word is the run's green Ready and the line still stands (the run ended within the bound; status; its colour; the line as it was; background errors)" \
            [list $ended [$gtop.status.stat cget -text] [$gtop.status.stat cget -background] [expr {$l2 eq $line && $line ni {NOT-SHOWN OUT-OF-ITS-WINDOW OFF-SCREEN}}] [llength $::BG]] {1 {Status: Ready} Green 1 0}
        run_over
        # with the notice of issue 1938 standing too, in the product's own words (read out
        # of the proc that says them; its cause, the autosave off, is not driven here)
        set dsheet [file normalize [ase::ui::design_path $gkey]]
        set cell [file tail $dsheet]
        set real {}
        if {[regexp {set msg "(ASE: no device OP save cards were added[^"]*)"} [info body ::ase::op_cards_capture] -> raw]} { set real [subst -nocommands $raw] }
        dict set ::ase::op_cards_whyd $dsheet $real
        ase::ui::set_status $gkey ok ; update
        set l3 [seen $gtop.why]
        dict unset ::ase::op_cards_whyd $dsheet
        ase::ui::set_status $gkey ok ; update
        set l4 [seen $gtop.why]
        check "R4 WITH THE NO-CARDS NOTICE OF ISSUE 1938 STANDING TOO, IN THE PRODUCT'S OWN WORDS, at the screen size this arm runs on: both sentences are over the status bar, whole, inside the window and on screen, each on lines of its own; when that notice's cause ends this one stands alone (screen; the product's sentence was read, its length over 300; the line holds it whole; holds this one whole; a line break between them; afterwards this one alone)" \
            [list "[winfo screenwidth .]x[winfo screenheight .]" [expr {[string length $real] > 300}] [in $l3 $real] [in $l3 $line] [expr {$l3 eq "$real\n$line"}] [expr {$l4 eq $line}]] \
            [list "[winfo screenwidth .]x[winfo screenheight .]" 1 1 1 1 1]
        # the editor on ANOTHER window (as after a run, when the plots of the run have it):
        # the notice asks the window that holds the design, not the one the editor is on
        set WD [xschem get current_win_path]
        xschem new_schematic create {} $OTH ; update
        set WO [xschem get current_win_path]
        ase::ui::set_status $gkey ok ; update
        set l5 [seen $gtop.why]
        event generate $gtop <FocusIn> ; update
        set l6 [seen $gtop.why]
        set ::RAN {} ; set ::said {}
        catch {$m invoke [$m index Run]} ; update
        set l7 [seen $gtop.why]
        check "R6 THE EDITOR ON ANOTHER WINDOW (as after a run, when its plots have it), THE BLOCK STILL EDITED: the line stands through a change of the status and a click into the ASE-L window, and Run pressed from there says it again (another window is current; the line after a status change; after the click; Run ran; the line; the Command window has it)" \
            [list [expr {$WO ne $WD}] [expr {$l5 eq $line}] [expr {$l6 eq $line}] [expr {$::RAN ne {}}] [expr {$l7 eq $line}] [said {*'mblk.sch'*the netlist does not hold*}]] {1 1 1 1 1 1}
        run_over
        ase::ui::set_status $gkey ok ; update
        catch {xschem new_schematic destroy $WO {}}
        catch {xschem new_schematic switch $WD} ; update
        # THE USER SAVES THE BLOCK (File > Save) AND TOUCHES NOTHING IN THE ASE-L WINDOW
        set before [seen $gtop.why]
        xschem save ; update
        set after1 [list [seen $gtop.why] [$gtop.status.stat cget -text] [$gtop.status.stat cget -background] [xschem get modified]]
        # ... then edits the block again (R1 deleted): the netlist Run simulated is without it
        del R1 ; update
        set again [seen $gtop.why]
        xschem save ; update
        set ours {has unsaved edits that the netlist does not hold}
        check "M1 THE BLOCK SAVED (File > Save), THE ASE-L WINDOW NOT TOUCHED: the product's sentence about the block stood over the bar; it goes at the save and the status word stays the run's; the block edited again, the sentence is back by itself; saved again, it goes ({the line before the save names 'mblk.sch'; says the netlist does not hold its unsaved edits}; after the save: {the line; the status; its colour; modified}; after the next edit: {names the sheet; says it}; after the next save)" \
            [list [list [in $before {'mblk.sch'}] [in $before $ours]] $after1 [list [in $again {'mblk.sch'}] [in $again $ours]] [seen $gtop.why]] {{1 1} {NOT-SHOWN {Status: Ready} Green 0} {1 1} NOT-SHOWN}
        # THE EDITOR'S TITLE AND TAB NAMES NEVER DEPEND ON ASE-L'S HANDLER OF THE MARK'S EVENT: the
        # handler is made to fail for this row, and put back
        set tr [llength [trace info execution ::set_tab_names]]
        rename ::ase::ui::runstale_event ::ase::ui::runstale_event_1950
        proc ::ase::ui::runstale_event {args} { error {the handler fails (row T1)} }
        set rc [catch {set_tab_names} r]
        set t0 [wm title [xschem get topwindow]]
        del l3 ; update
        set t1 [wm title [xschem get topwindow]]
        rename ::ase::ui::runstale_event {}
        rename ::ase::ui::runstale_event_1950 ::ase::ui::runstale_event
        check "T1 WITH ASE-L'S HANDLER OF THE EDITOR'S EVENT MADE TO FAIL: the editor's own `set_tab_names` still answers, and the title still follows an edit (the event is watched; {raised}; the title before the edit ends with the sheet's name; after a Delete it has the mark of unsaved edits; background errors)" \
            [list [expr {$tr > 0}] $rc [string match {*mblk.sch} $t0] [string match {*mblk.sch\*} $t1] [llength $::BG]] {1 0 1 1 0}
        rename ::ase::run_deck {}
        rename ::ase::run_deck_1950 ::ase::run_deck
        xschem set_modify 0
        xschem go_back 0
        catch {ase::ui::set_status $gkey idle}
    }
}

fresh
check "E1 no autosave file stands in the scratch folder" [baks] {}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
