# test_typed_reload_and_clear_ask_2029.tcl -- issue 2029: two typed commands that take the
# window asked nothing (doc/claude/issues/2029-*.md).
#
#   R*  `xschem reload` typed by a person over a sheet with unsaved edits: asked File >
#       Reload's question first; No and the box given up reload nothing; Yes reloads and the
#       autosave file of the dropped edits goes; a script's reload, a typed one over a sheet
#       with no edit and one in a session started with --pipe are not asked; R14 to R17
#       (the join with issue 2033): on a sheet made read-only the typed reload keeps the
#       read-only mark, on its Yes too, and the autosave file of the dropped edits still goes
#   C*  `xschem clear schematic` typed inside a block below an edited bench: asked about the
#       bench first, as at File > Clear Schematic; Cancel leaves all as it was
#   K*  the clears that ask nothing (`xschem clear force`, a script's `xschem clear
#       schematic`) inside a block: the autosave file of every sheet above stays beside its
#       cell, and the next open of the bench offers the edits
#   X*  the product's own boxes answered with generated clicks and keys, the commands typed in
#       the Command window
#   M*  File > Reload's own question (the alert with Yes and No): closed by its corner or with
#       Escape it answers No; Return stays Yes; the classic file dialog's `Overwrite <file>?`
#       closed by its corner gives no name; the same when the door is pressed a second time,
#       when another alert is asked for, and when a tab is closed while the question is up
#   A*  the action log (a session started with --logdir): a typed reload, clear or load whose
#       question was answered No or Cancel is a comment there, and a replay of that part of
#       the log leaves the sheet, its edit and its autosave file
#
# Rows read what a user has after the answer and after the NEXT action: the sheet (is the
# device on it), the level, the modified mark, the FILES beside the cells from disk.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R10-B-fix.md.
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

set ::autosave_backup 1
set no_recent_files 1 ; set ::update_recent_files 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch typed_reload_clear_2029]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set ::litter0 [file exists [file join [test_startup_dir] untitled~.sch]]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1); tb2 (V1, R1, xm of
# mid), mid (R2, x1 of blk).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
wfile [file join $scratch mid.sym] $t
wfile [file join $scratch blk.sch] "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch tb.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
wfile [file join $scratch mid.sch] "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R2 value=2k}
C {colib/blk.sym} 300 0 0 0 {name=x1}"
wfile [file join $scratch tb2.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {colib/mid.sym} 500 0 0 0 {name=xm}"

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB    [file join $scratch tb.sch]
set TBB   [file join $scratch tb~.sch]
set BLK   [file join $scratch blk.sch]
set TB2   [file join $scratch tb2.sch]
set TB2B  [file join $scratch tb2~.sch]
set MID   [file join $scratch mid.sch]
set MIDB  [file join $scratch mid~.sch]
set ::FILE0 [rbin $TB] ; set ::BLK0 [rbin $BLK] ; set ::TB20 [rbin $TB2] ; set ::MID0 [rbin $MID]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc one_window {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {{sheet {}}} {
    one_window
    catch {file attributes $::TB -permissions 0644}
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    wbin $::TB $::FILE0 ; wbin $::BLK $::BLK0 ; wbin $::TB2 $::TB20 ; wbin $::MID $::MID0
    # the cells' files are older than anything this run writes beside them, as saved cells are
    foreach c [list $::TB $::BLK $::TB2 $::MID] { file mtime $c [expr {[clock seconds] - 100}] }
    set ::autosave_backup 1
    if {$sheet eq {}} { set sheet $::TB }
    xschem load $sheet
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }
# what the user has: the level and sheet, the device, the mark, the autosave files on disk
proc state {nm} { list [at] has=[has $nm] mod=[xschem get modified] files=[baks] }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
proc untitled {} { return [string match untitled* [file tail [xschem get schname]]] }

# THE STAND-INS FOR THE BOXES. `save file?` and the close's question (ask_save: the answers are
# taken in turn from ::SAVES: yes, no, {} for Cancel; the question's text is noted), alert_, the
# file dialog and tk_messageBox (the typed reload's question, the offer `Recover unsaved
# changes?`: ::ANSWER): each notes that it was asked. ::WHILE_ASKED is run once while the
# typed reload's question waits.
set ::ASKS {} ; set ::QTEXT {} ; set ::SAVES {} ; set ::BOXES {} ; set ::ANSWER no ; set ::PICK {}
set ::ALERTS {} ; set ::WHILE_ASKED {}
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    if {[llength [info commands ::$p]]} { rename ::$p ::d2029_real_$p }
}
proc ask_save {args} {
    lappend ::ASKS save
    lappend ::QTEXT [expr {[llength $args] ? [lindex $args 0] : {save file?}}]
    set a [lindex $::SAVES 0]
    set ::SAVES [lrange $::SAVES 1 end]
    return $a
}
proc alert_ {args} { lappend ::ALERTS [lindex $args 0] ; return 1 }
proc load_file_dialog {args} { lappend ::ASKS dialog ; return $::PICK }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::ASKS box
    lappend ::BOXES $m
    if {$::WHILE_ASKED ne {}} { set s $::WHILE_ASKED ; set ::WHILE_ASKED {} ; uplevel #0 $s }
    return $::ANSWER
}
proc reset {} { set ::ASKS {} ; set ::QTEXT {} ; set ::BOXES {} ; set ::ALERTS {} ; set ::load_refused_said {} }
proc said {} { expr {[info exists ::load_refused_said] ? [string map [list "\n" { }] $::load_refused_said] : {}} }
# a line a person types at a door (the Command window, the Execute TCL dialog: issue 1930's mark,
# typed_mark_on), in a session a person drives (`pipe` 0: the suites are started with --pipe)
proc typed {script saves {pipe 0}} {
    reset ; set ::SAVES $saves
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe $pipe
    set m [typed_mark_on]
    set rc [catch {uplevel #0 $script} r]
    typed_mark_off $m
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return $::ASKS
}
# File > Open as the menu's entry runs it
proc file_open {saves pick} {
    reset ; set ::SAVES $saves ; set ::PICK $pick
    set m [xschem get top_path].menubar.file
    catch {$m invoke [$m index Open]} r
    return $::ASKS
}

# ---------------------------------------------------------------------------
# K -- the clears that ask nothing leave the autosave files of the sheets above (both arms)
# ---------------------------------------------------------------------------
group K {
    fresh ; del R1 ; down x1
    check "K0 the bench edited, then down into the block (the rows below stand on it)" \
        [list [at] mod=[xschem get modified] files=[baks]] [list {1 blk.sch} mod=0 files=tb~.sch]
    reset
    xschem clear force
    check "K1 `xschem clear force` INSIDE THE BLOCK: nothing asked, an empty untitled sheet at the top level, AND THE\
           BENCH'S AUTOSAVE FILE STAYS, with the bench's edit in it (it was removed, and the edit was in no window\
           and in no file); the bench's own file is as it was" \
        [list $::ASKS untitled=[untitled] level=[xschem get currsch] inst=[xschem get instances] files=[baks] \
              edit-in-file=[expr {[file exists $TBB] && ![saved_has $TBB R1] && [saved_has $TBB V1]}] \
              bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list {} untitled=1 level=0 inst=0 files=tb~.sch edit-in-file=1 bench-as-it-was=1]
    xschem clear force
    check "K2 THE NEXT ACTION, another clear: the file is still there (this window gave its claim on it up)" \
        [baks] tb~.sch
    if {$GUI} {
        set ::ANSWER yes
        set asked [file_open {} $TB]
        check "K3 THE NEXT ACTION, File > Open of the bench: the edits are offered (`Recover unsaved changes?`), and\
               Yes gives the bench with its edit and its mark" \
            [list $asked [state R1]] [list {dialog box} [list {0 tb.sch} has=0 mod=1 files=tb~.sch]]
        set ::ANSWER no
    } else {
        puts "skip: K3 File > Open and its offer need a display"
    }
    fresh ; del R1 ; down x1
    reset ; set ::SAVES {{}}
    xschem clear schematic
    check "K4 a SCRIPT's `xschem clear schematic` inside the block: nothing asked, as before, and the bench's\
           autosave file stays too" \
        [list $::ASKS untitled=[untitled] files=[baks] edit-in-file=[expr {[file exists $TBB] && ![saved_has $TBB R1]}]] \
        [list {} untitled=1 files=tb~.sch edit-in-file=1]
    fresh $TB2 ; del R1 ; down xm ; del R2 ; down x1
    check "K5 two levels down, the bench and the block between edited (the row below stands on it)" \
        [list [at] mod=[xschem get modified] files=[baks]] [list {2 blk.sch} mod=0 "files=mid~.sch tb2~.sch"]
    xschem clear force
    check "K6 `xschem clear force` two levels down: both autosave files stay, each with its sheet's edit" \
        [list untitled=[untitled] files=[baks] [expr {[file exists $MIDB] && ![saved_has $MIDB R2]}] [expr {[file exists $TB2B] && ![saved_has $TB2B R1]}]] \
        [list untitled=1 "files=mid~.sch tb2~.sch" 1 1]
    fresh ; del R1 ; down x1 ; del R1
    check "K7 the block edited too (the row below stands on it)" [baks] {blk~.sch tb~.sch}
    xschem clear force
    check "K8 `xschem clear force` with the block edited too: the block's own autosave file goes with the sheet on\
           screen, as before; the bench's stays" \
        [list untitled=[untitled] files=[baks]] [list untitled=1 files=tb~.sch]
    fresh ; del R1
    xschem clear force
    check "K9 (guard) `xschem clear force` at the top level on an edited sheet: its autosave file goes, as before" \
        [list untitled=[untitled] files=[baks]] [list untitled=1 files=]
}

# ---------------------------------------------------------------------------
# R -- `xschem reload` typed by a person
# ---------------------------------------------------------------------------
if {$GUI} {
group R {
    fresh ; del R1
    check "R0 an edit on the bench writes its autosave file (the rows below stand on it)" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set ::ANSWER no
    set asked [typed {xschem reload} {}]
    check "R1 `xschem reload` TYPED over the edited bench IS ASKED, with File > Reload's words; No: nothing is\
           reloaded, the bench, its edit, its mark and its autosave file are as they were (it reloaded with\
           nothing asked, and the edit was gone)" \
        [list $asked $::BOXES {*}[state R1]] [list box [list {Are you sure you want to reload?}] {0 tb.sch} has=0 mod=1 files=tb~.sch]
    xschem undo
    check "R2 THE NEXT ACTION after No, u: the deleted device is back (the undo list is as it was)" [has R1] 1
    fresh ; del R1
    set ::ANSWER {}
    set asked [typed {xschem reload} {}]
    check "R3 the box given up (no answer): nothing is reloaded" \
        [list $asked {*}[state R1]] [list box {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set ::ANSWER yes
    set asked [typed {xschem reload} {}]
    check "R4 answered Yes: the bench as saved, no mark, and the autosave file of the dropped edits is gone, as\
           after File > Reload" \
        [list $asked {*}[state R1]] [list box {0 tb.sch} has=1 mod=0 files=]
    set asked [typed {xschem reload} {}]
    check "R5 typed over a sheet with NO unsaved edit: not asked, reloaded" [list $asked {*}[state R1]] [list {} {0 tb.sch} has=1 mod=0 files=]
    fresh ; del R1
    reset
    xschem reload
    check "R6 a SCRIPT's `xschem reload` over the edited bench: not asked, reloaded, the autosave file left, as before" \
        [list $::ASKS {*}[state R1]] [list {} {0 tb.sch} has=1 mod=0 files=tb~.sch]
    fresh ; del R1
    set asked [typed {xschem reload} {} 1]
    check "R7 typed in a session started with --pipe: not asked, as a script's" \
        [list $asked {*}[state R1]] [list {} {0 tb.sch} has=1 mod=0 files=tb~.sch]
    fresh ; del R1
    set ::ANSWER yes
    set asked [typed {action_reload} {}]
    check "R8 File > Reload's own proc typed by name: its question once (the alert), not a second one; reloaded,\
           the autosave file gone" \
        [list $asked alerts=[llength $::ALERTS] {*}[state R1]] [list {} alerts=1 {0 tb.sch} has=1 mod=0 files=]
    fresh ; del R1
    file delete -force $TB
    set asked [typed {xschem reload} {}]
    check "R9 the bench's file gone: refused with the reload's sentence and NOT asked (there is nothing to reload);\
           the bench and its edit stay" \
        [list $asked [string match {Reload: 'tb.sch' has no file on the disk*} [said]] [at] has=[has R1] mod=[xschem get modified]] \
        [list {} 1 {0 tb.sch} has=0 mod=1]
    fresh ; del R1
    set ::ANSWER yes ; set ::WHILE_ASKED [list file delete -force $TB]
    set asked [typed {xschem reload} {}]
    check "R10 the file goes WHILE the box is up, then Yes: refused, the bench and its edit stay, the autosave file\
           is there" \
        [list $asked [string match {Reload: 'tb.sch' has no file on the disk*} [said]] [at] has=[has R1] mod=[xschem get modified] files=[baks]] \
        [list box 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    # inside a block: the sheet on screen is asked about; the bench above stays above
    fresh ; del R1 ; down x1 ; del R1
    set ::ANSWER no
    set asked [typed {xschem reload} {}]
    check "R11 inside the block, the block and the bench edited; No: ONE question, nothing reloaded" \
        [list $asked {*}[state R1]] [list box {1 blk.sch} has=0 mod=1 "files=blk~.sch tb~.sch"]
    set ::ANSWER yes
    set asked [typed {xschem reload} {}]
    check "R12 Yes: the block as saved; the bench's autosave file is not touched" \
        [list $asked {*}[state R1]] [list box {1 blk.sch} has=1 mod=0 files=tb~.sch]
    xschem go_back 0
    check "R13 THE NEXT ACTION, back up (Ctrl-e): the bench with its edit and its mark" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    # THE JOIN WITH ISSUE 2033 (a reload keeps a read-only sheet read-only): the typed reload
    # reads the mode before the load and puts it back after it, on the Yes path too, and the
    # autosave file of the dropped edits still goes. An edited sheet made read-only (Edit >
    # Make Read Only) holds unsaved edits.
    proc romark {} { list ro=[xschem get readonly] title=[string match {*(read-only)*} [wm title [winfo toplevel [xschem get topwindow]]]] }
    proc roedit {} { set n [xschem get instances] ; xschem unselect_all ; catch {xschem select instance 0} ; catch {xschem delete} ; xschem unselect_all ; expr {$n - [xschem get instances]} }
    fresh ; del R1 ; xschem set readonly 1
    set ::ANSWER yes
    set asked [typed {xschem reload} {}]
    check "R14 `xschem reload` TYPED OVER UNSAVED EDITS ON A SHEET MADE READ-ONLY, Yes: asked once; the bench as saved, no `*`, the autosave file of the dropped edits gone (issue 2029), AND THE SHEET IS READ-ONLY STILL, its title says so, the next edit is refused (issue 2033)" \
        [list $asked {*}[state R1] {*}[romark] edit=[roedit]] [list box {0 tb.sch} has=1 mod=0 files= ro=1 title=1 edit=0]
    fresh ; del R1 ; xschem set readonly 1
    set ::ANSWER no
    set asked [typed {xschem reload} {}]
    check "R15 ...answered No: nothing is reloaded; the edit, the `*` and the autosave file are as they were, and the sheet is read-only still" \
        [list $asked {*}[state R1] {*}[romark]] [list box {0 tb.sch} has=0 mod=1 files=tb~.sch ro=1 title=1]
    fresh ; del R1 ; xschem set readonly 1
    set ::ANSWER yes
    set asked [typed {action_reload} {}]
    check "R16 FILE > RELOAD (its own proc, typed by name) on the same sheet, its question answered Yes: one question (the alert), reloaded, the autosave file gone, read-only still" \
        [list $asked alerts=[llength $::ALERTS] {*}[state R1] {*}[romark]] [list {} alerts=1 {0 tb.sch} has=1 mod=0 files= ro=1 title=1]
    fresh ; del R1 ; xschem set readonly 1
    file delete -force $TB
    set asked [typed {xschem reload} {}]
    check "R17 the read-only bench's file gone: refused before any question; the edit, the `*`, the autosave file and the read-only mark are as they were" \
        [list $asked [string match {Reload: 'tb.sch' has no file on the disk*} [said]] {*}[state R1] {*}[romark]] \
        [list {} 1 {0 tb.sch} has=0 mod=1 files=tb~.sch ro=1 title=1]
    xschem set readonly 0
    set ::ANSWER no
}
} else {
    fresh ; del R1
    set ::BOXES {} ; set ::ASKS {}
    set m [typed_mark_on]
    set rc [catch {xschem reload} r]
    typed_mark_off $m
    check "R1n with no display nothing is asked: a reload under the typed mark reloads, as before" \
        [list $rc $::ASKS [at] has=[has R1] mod=[xschem get modified]] [list 0 {} {0 tb.sch} has=1 mod=0]
    puts "skip: R0-R17 the typed reload's question needs a display"
}

# ---------------------------------------------------------------------------
# C -- `xschem clear schematic` typed by a person inside a block
# ---------------------------------------------------------------------------
if {$GUI} {
group C {
    fresh ; del R1 ; down x1
    set asked [typed {xschem clear schematic} {{}}]
    check "C1 `xschem clear schematic` TYPED inside the block IS ASKED about the bench above, with the clear's\
           words; Cancel: nothing is cleared, the window is still in the block and the bench's autosave file is\
           there (it cleared with nothing asked and removed that file)" \
        [list $asked [string match {Schematic "tb.sch"*unsaved changes*before the window is cleared?*} [lindex $::QTEXT 0]] \
              [at] inst=[xschem get instances] files=[baks]] \
        [list save 1 {1 blk.sch} inst=3 files=tb~.sch]
    xschem go_back 0
    check "C2 THE NEXT ACTION after Cancel, back up (Ctrl-e): the bench with its edit and its mark" \
        [state R1] [list {0 tb.sch} has=0 mod=1 files=tb~.sch]
    down x1
    set asked [typed {xschem clear schematic} no]
    check "C3 answered No: an empty untitled sheet at the top level; the bench's edits were dropped by the answer\
           and their autosave file is gone; the bench's file is as it was" \
        [list $asked untitled=[untitled] level=[xschem get currsch] inst=[xschem get instances] files=[baks] \
              bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list save untitled=1 level=0 inst=0 files= bench-as-it-was=1]
    fresh ; del R1 ; down x1
    set asked [typed {xschem clear schematic} yes]
    check "C4 answered Yes: the bench is saved without R1 (V1 there), then the empty sheet; no autosave file" \
        [list $asked untitled=[untitled] files=[baks] saved-has-R1=[saved_has $TB R1] saved-has-V1=[saved_has $TB V1]] \
        [list save untitled=1 files= saved-has-R1=0 saved-has-V1=1]
    fresh ; del R1 ; down x1 ; del R1
    set asked [typed {xschem clear schematic} {no {}}]
    check "C5 the block edited too: the bench's question (No), then `save file?` for the block (Cancel): nothing is\
           cleared, saved or removed" \
        [list $asked [lindex $::QTEXT 1] {*}[state R1] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
        [list {save save} {save file?} {1 blk.sch} has=0 mod=1 "files=blk~.sch tb~.sch" bench-as-it-was=1]
    fresh ; del R1 ; down x1
    set asked [typed {xschem clear symbol} {{}}]
    check "C6 `xschem clear symbol` typed inside the block, Cancel at the bench's question: all as it was" \
        [list $asked [at] files=[baks]] [list save {1 blk.sch} files=tb~.sch]
    set asked [typed {xschem clear schematic} {{}} 1]
    check "C7 typed in a session started with --pipe: not asked, as a script's; the bench's autosave file stays" \
        [list $asked untitled=[untitled] files=[baks]] [list {} untitled=1 files=tb~.sch]
    fresh ; del R1 ; down x1
    set asked [typed {xschem clear force} {{}}]
    check "C8 `xschem clear force` typed inside the block: nothing asked, as its name says; the bench's autosave\
           file stays" \
        [list $asked untitled=[untitled] files=[baks]] [list {} untitled=1 files=tb~.sch]
    fresh ; del R1
    set asked [typed {xschem clear schematic} {{}}]
    check "C9 (guard) typed at the top level over the edited bench: `save file?`, as before; Cancel: all as it was" \
        [list $asked [lindex $::QTEXT 0] {*}[state R1]] [list save {save file?} {0 tb.sch} has=0 mod=1 files=tb~.sch]
}
} else {
    puts "skip: C1-C9 the questions of a typed clear need a display"
}

# ---------------------------------------------------------------------------
# X -- the product's own boxes, the commands typed in the Command window
# ---------------------------------------------------------------------------
proc real_boxes {script} {
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::standin_$p ; rename ::d2029_real_$p ::$p }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    set rc [catch {uplevel 1 $script} r o]
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    foreach p {ask_save alert_ tk_messageBox} { rename ::$p ::d2029_real_$p ; rename ::standin_$p ::$p }
    return -options $o $r
}
proc buttons_of {w} {
    set o {}
    foreach c [winfo children $w] {
        if {[winfo class $c] in {Button TButton}} { lappend o $c }
        set o [concat $o [buttons_of $c]]
    }
    return $o
}
proc labels_of {w} {
    set o {}
    foreach c [winfo children $w] {
        if {[winfo class $c] in {Label TLabel Message} && ![catch {$c cget -text} t] && [string trim $t] ne {}} {
            lappend o [string trim [string map [list \n { }] $t]]
        }
        set o [concat $o [labels_of $c]]
    }
    return $o
}
proc box_in_view {w} {
    set sw [winfo screenwidth $w] ; set sh [winfo screenheight $w]
    foreach c [concat [list $w] [buttons_of $w]] {
        set x [winfo rootx $c] ; set y [winfo rooty $c]
        if {$x < 0 || $y < 0 || $x + [winfo width $c] > $sw || $y + [winfo height $c] > $sh} { return 0 }
    }
    return 1
}
# `press` answers the boxes that come up, in turn: a button by its text, or `!corner` for the
# box closed by its corner (the window manager's close request). Polled with a bound; what was
# done is noted with the box's title when it STARTS.
set ::PRESSED {} ; set ::BOXSAID {} ; set ::BOXVIEW {} ; set ::press_left {} ; set ::press_n 0
set ::press_gen 0 ; set ::press_miss 0 ; set ::press_while {} ; set ::WHILEDID {}
proc press_poll {gen} {
    if {$gen != $::press_gen || [incr ::press_n] > 600} return
    after 100 [list press_poll $gen]
    foreach w {.dialog .alert .__tk__messagebox} {
        if {![winfo exists $w] || ![winfo viewable $w]} continue
        # a thing done once while the box is up, before it is answered (the next round answers)
        if {$::press_while ne {}} {
            set sw $::press_while ; set ::press_while {}
            lappend ::WHILEDID [catch {uplevel #0 $sw} we] [string range $we 0 60]
            return
        }
        set want [lindex $::press_left 0]
        if {$want eq {!escape} || $want eq {!return}} {
            # a key goes to the box only once the box holds the keyboard (it comes into view a
            # moment before it takes it); after three seconds the key is sent to the box itself
            set fw [focus]
            if {$fw eq {} || [catch {winfo toplevel $fw} tl] || $tl ne $w} {
                if {[incr ::press_miss] <= 30} { return }
                set fw $w
            }
            set ::press_miss 0
            set ::press_left [lrange $::press_left 1 end]
            lappend ::PRESSED "[wm title $w]:[string range $want 1 end]"
            lappend ::BOXSAID [join [labels_of $w] { }]
            lappend ::BOXVIEW [box_in_view $w]
            set k [expr {$want eq {!escape} ? {Escape} : {Return}}]
            event generate $fw <KeyPress> -keysym $k ; catch {event generate $fw <KeyRelease> -keysym $k}
            return
        }
        if {$want eq {!corner}} {
            set ::press_left [lrange $::press_left 1 end]
            lappend ::PRESSED "[wm title $w]:corner"
            lappend ::BOXSAID [join [labels_of $w] { }]
            lappend ::BOXVIEW [box_in_view $w]
            set cmd [wm protocol $w WM_DELETE_WINDOW]
            if {$cmd eq {}} { destroy $w } else { uplevel #0 $cmd }
            return
        }
        foreach b [buttons_of $w] {
            if {[catch {$b cget -text} t] || $t ne $want} continue
            lappend ::PRESSED "[wm title $w]:$want"
            lappend ::BOXSAID [join [labels_of $w] { }]
            lappend ::BOXVIEW [box_in_view $w]
            set ::press_left [lrange $::press_left 1 end]
            set ::press_miss 0
            event generate $b <Enter>
            event generate $b <ButtonPress-1> -x 5 -y 5
            event generate $b <ButtonRelease-1> -x 5 -y 5
            return
        }
        # a box the row did not expect: after 3 seconds it is noted and given up by its corner
        # (Cancel, or No), so that the row fails with a name and the suite goes on
        if {[incr ::press_miss] > 30} {
            set ::press_miss 0
            lappend ::PRESSED "[wm title $w]:unexpected"
            set cmd [wm protocol $w WM_DELETE_WINDOW]
            if {$cmd eq {}} { destroy $w } else { uplevel #0 $cmd }
        }
        return
    }
}
proc press {answers {while {}}} {
    set ::PRESSED {} ; set ::BOXSAID {} ; set ::BOXVIEW {} ; set ::press_left $answers ; set ::press_n 0
    set ::press_miss 0 ; set ::press_while $while ; set ::WHILEDID {}
    after 100 [list press_poll [incr ::press_gen]]
}
proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e
    if {![winfo exists $e]} { return no-command-window }
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end
    $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return
    event generate $e <KeyRelease> -keysym Return
    update
    if {[llength $::ciw_history] == $n} { ciw_exec ; return typed-and-run-by-its-proc }
    return typed
}
if {$GUI} {
group X {
    fresh ; del R1
    press No
    real_boxes { set how [ciw_type "xschem reload"] }
    check "X1 `xschem reload` TYPED IN THE COMMAND WINDOW over the edited bench: the product's own box (`Reload`),\
           with the question, inside the screen; No pressed with a click: the bench, its edit and its autosave\
           file are as they were" \
        [list [string match typed* $how] $::PRESSED [string match {*Are you sure you want to reload?*} [lindex $::BOXSAID 0]] $::BOXVIEW {*}[state R1]] \
        [list 1 {Reload:No} 1 1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    press !corner
    real_boxes { set how [ciw_type "xschem reload"] }
    check "X2 the same, the box closed by its corner: nothing is reloaded" \
        [list [string match typed* $how] $::PRESSED {*}[state R1]] [list 1 {Reload:corner} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    press !escape
    real_boxes { set how [ciw_type "xschem reload"] }
    check "X2b the same, Escape pressed in the box: nothing is reloaded" \
        [list [string match typed* $how] $::PRESSED {*}[state R1]] [list 1 {Reload:escape} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    press !return
    real_boxes { set how [ciw_type "xschem reload"] }
    check "X2c the same, Return pressed in the box (No holds the keyboard): nothing is reloaded" \
        [list [string match typed* $how] $::PRESSED {*}[state R1]] [list 1 {Reload:return} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    catch {raise .} ; focus -force .drw ; update
    xschem callback .drw 2 400 300 117 0 0 0 ; update
    check "X2d THE NEXT ACTION after those answers, the key u on the sheet: the deleted device is back" [has R1] 1
    fresh ; del R1
    press Yes
    real_boxes { set how [ciw_type "xschem reload"] }
    check "X3 the same, Yes pressed with a click: the bench as saved, the autosave file gone" \
        [list [string match typed* $how] $::PRESSED {*}[state R1]] [list 1 {Reload:Yes} {0 tb.sch} has=1 mod=0 files=]
    fresh ; del R1 ; down x1
    press Cancel
    real_boxes { set how [ciw_type "xschem clear schematic"] }
    check "X4 `xschem clear schematic` TYPED IN THE COMMAND WINDOW inside the block: the product's own question about\
           the bench, inside the screen; Cancel pressed with a click: the window is still in the block, the\
           bench's autosave file is there" \
        [list [string match typed* $how] $::PRESSED [string match {*Schematic "tb.sch" has unsaved changes.*before the window is cleared?*} [lindex $::BOXSAID 0]] \
              $::BOXVIEW [at] files=[baks]] \
        [list 1 {{Ask Save:Cancel}} 1 1 {1 blk.sch} files=tb~.sch]
    incr ::press_gen
}
} else {
    puts "skip: X1-X4 the product's own boxes and the Command window need a display"
}

# ---------------------------------------------------------------------------
# M -- File > Reload's own question, and the classic file dialog's `Overwrite <file>?`
# ---------------------------------------------------------------------------
proc menu_reload {answer} {
    fresh ; del R1
    press [list $answer]
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Reload]} }
    return [list $::PRESSED [lindex $::BOXSAID 0] {*}[state R1]]
}
if {$GUI} {
group M {
    set KEPT [list {Are you sure you want to reload?} {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set GONE [list {Are you sure you want to reload?} {0 tb.sch} has=1 mod=0 files=]
    check "M1 File > Reload over the edited bench, ITS BOX CLOSED BY ITS CORNER: nothing is reloaded, the edit, the mark\
           and the autosave file stay (the corner answered Yes: the edit was gone with no Yes given)" \
        [menu_reload !corner] [list Alert:corner {*}$KEPT]
    catch {raise .} ; focus -force .drw ; update
    xschem callback .drw 2 400 300 117 0 0 0 ; update
    check "M2 THE NEXT ACTION, the key u: the deleted device is back (the undo list is as it was)" [has R1] 1
    check "M3 the same box, Escape: nothing is reloaded" [menu_reload !escape] [list Alert:escape {*}$KEPT]
    check "M4 the same box, No: nothing is reloaded, as before" [menu_reload No] [list Alert:No {*}$KEPT]
    check "M5 the same box, Yes: reloaded, the autosave file gone, as before" [menu_reload Yes] [list Alert:Yes {*}$GONE]
    check "M6 the same box, Return (Yes holds the keyboard): reloaded, as before" [menu_reload !return] [list Alert:return {*}$GONE]
    # the classic file dialog in save mode asks through its result proc, called as the dialog calls it
    fresh
    set ::file_dialog_retval $BLK
    press !corner
    real_boxes { set got [file_dialog_getresult 0 1] }
    check "M7 the classic file dialog's `Overwrite <file>?` closed by its corner: no name is given to the save (the\
           corner answered Yes: the file was written over)" \
        [list $::PRESSED [lindex $::BOXSAID 0] name=$got] [list Alert:corner "Overwrite $BLK?" name=]
    set ::file_dialog_retval $BLK
    press Yes
    real_boxes { set got [file_dialog_getresult 0 1] }
    check "M8 (guard) the same question answered Yes gives the name, as before" [list $::PRESSED name=$got] [list Alert:Yes name=$BLK]
    set ::file_dialog_retval {}
    # THE ANSWER IS THE QUESTION'S OWN: nothing that happens while the box is up makes a Yes
    fresh ; del R1
    press !corner {action_reload}
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Reload]} }
    check "M9 File > Reload PRESSED A SECOND TIME while its question is up (the second raises an error: the box is\
           there), then the corner: nothing is reloaded (the second press left the answer at Yes)" \
        [list $::PRESSED second-press-failed=[lindex $::WHILEDID 0] {*}[state R1]] [list Alert:corner second-press-failed=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    fresh ; del R1
    press !escape {alert_ {another sentence} {}}
    real_boxes { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index Reload]} }
    check "M10 ANOTHER ALERT ASKED FOR while the question is up (it fails: the box is there), then Escape: nothing is\
           reloaded" \
        [list $::PRESSED other-failed=[lindex $::WHILEDID 0] {*}[state R1]] [list Alert:escape other-failed=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    # two tabs: the first holds the bench with an edit and has just shown an alert with OK alone;
    # File > Reload is asked in the second, that tab is closed under the question, then the box is answered
    foreach {row answer} {M11 !corner M12 Yes} {
        fresh ; del V1
        press OK
        real_boxes { alert_ {a sentence with OK alone} {} }
        xschem new_schematic create {} $TB2 0
        set second [xschem get current_win_path]
        update
        del R1
        press [list $answer] [list apply {{second} { xschem set_modify 0 ; xschem new_schematic destroy $second {} 0 }} $second]
        real_boxes { catch {action_reload} }
        set got [list $::PRESSED second-tab=[expr {$second ne {.drw}}] closed=[expr {[lindex $::WHILEDID 0] == 0}] \
                      in=[xschem get current_win_path] [at] has-V1=[has V1] mod=[xschem get modified] autosave=[file exists $TBB]]
        set exp [list Alert:[string trimleft $answer !] second-tab=1 closed=1 in=.drw {0 tb.sch} has-V1=0 mod=1 autosave=1]
        if {$row eq {M11}} {
            check "M11 A TAB CLOSED UNDER File > Reload's QUESTION, the other tab having just shown an alert with OK alone,\
                   then the corner: the tab that is left is NOT reloaded: its edit, its mark and its autosave file stay\
                   (the switch of tabs put that tab's last answer, 1, in the place of this question's)" $got $exp
        } else {
            check "M12 the same, and then Yes: the question was about the tab that is gone: the tab that is left is not\
                   reloaded either (it was: a Yes given about a sheet that is no longer there dropped another sheet's edit)" $got $exp
        }
        one_window
    }
    incr ::press_gen
}
} else {
    puts "skip: M1-M12 the product's own alert needs a display"
}

# ---------------------------------------------------------------------------
# A -- the action log: a declined typed line is a comment, and a replay leaves the sheet
# ---------------------------------------------------------------------------
set ::LF {} ; catch {set ::LF [xschem get actionlog_filename]}
# a line typed in the Command window with the stand-ins answering; what the log gained
proc logged {cmd saves answer} {
    set n0 [file size $::LF]
    reset ; set ::SAVES $saves ; set ::ANSWER $answer
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    ciw_type $cmd ; update
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    set ::ANSWER no
    set seg [string range [rbin $::LF] $n0 end]
    wbin [file join $::scratch seg.log] $seg
    return [split [string trim $seg] \n]
}
# is the line there as a comment, and is it there as a live line
proc in_log {lines cmd} { list comment=[expr {[lsearch -exact $lines "# declined: $cmd"] >= 0}] live=[expr {[lsearch -exact $lines $cmd] >= 0}] }
if {$GUI && $::LF ne {}} {
group A {
    fresh ; del R1
    set lines [logged "xschem reload" {} no]
    check "A1 `xschem reload` typed, No: the action log holds the line as a comment, not as a command (it held the\
           command: a replay reloaded and dropped the edit)" \
        [list {*}[in_log $lines "xschem reload"] {*}[state R1]] [list comment=1 live=0 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set ok [replay_action_log_run [file join $scratch seg.log]]
    check "A2 a replay of that part of the log over the edited bench: the edit, the mark and the autosave file stay" \
        [list ok=$ok {*}[state R1]] [list ok=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    fresh ; del R1 ; down x1
    set lines [logged "xschem clear schematic" {{}} no]
    check "A3 `xschem clear schematic` typed inside the block, Cancel at the bench's question: a comment in the log" \
        [list {*}[in_log $lines "xschem clear schematic"] [at] files=[baks]] [list comment=1 live=0 {1 blk.sch} files=tb~.sch]
    set ok [replay_action_log_run [file join $scratch seg.log]]
    check "A4 a replay of that part: the window is still in the block, the bench's autosave file is there" \
        [list ok=$ok [at] files=[baks]] [list ok=1 {1 blk.sch} files=tb~.sch]
    fresh ; del R1
    set cmd "xschem load -inplace {$BLK}"
    set lines [logged $cmd {{}} no]
    check "A5 `xschem load -inplace <file>` typed over the edited bench, Cancel at `save file?`: a comment in the log" \
        [list {*}[in_log $lines $cmd] {*}[state R1]] [list comment=1 live=0 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    set ok [replay_action_log_run [file join $scratch seg.log]]
    check "A6 a replay of that part: the bench, its edit, its mark and its autosave file stay" \
        [list ok=$ok {*}[state R1]] [list ok=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    # what ran is logged as it was: once, as a command
    set ::ANSWER yes
    set lines [logged "xschem reload" {} yes]
    check "A7 (guard) the typed reload answered Yes is in the log once, as a command, and not as a comment" \
        [list comment=[expr {[lsearch -exact $lines {# declined: xschem reload}] >= 0}] live=[llength [lsearch -all -exact $lines {xschem reload}]] {*}[state R1]] \
        [list comment=0 live=1 {0 tb.sch} has=1 mod=0 files=]
    set lines [logged "xschem get currsch" {} no]
    check "A8 (guard) a typed line with no question is logged as before" [in_log $lines "xschem get currsch"] [list comment=0 live=1]
    # a typed load that is REFUSED did not run either
    set LOCK [file join $scratch locked_2029.sch]
    wbin $LOCK $::BLK0 ; file attributes $LOCK -permissions 0000
    if {[file readable $LOCK]} {
        puts "skip: A9-A10 a file made unreadable (this user reads it all the same)"
    } else {
        fresh ; del R1
        set cmd "xschem load -inplace {$LOCK}"
        set lines [logged $cmd {} no]
        check "A9 `xschem load -inplace <file>` typed, the file there and not readable: refused, and a comment in the log\
               (it was a command: a replay, which is a script, loaded an empty sheet under the file's name)" \
            [list {*}[in_log $lines $cmd] alerts=[llength $::ALERTS] {*}[state R1]] [list comment=1 live=0 alerts=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
        set ok [replay_action_log_run [file join $scratch seg.log]]
        check "A10 a replay of that part: the bench, its edit, its mark and its autosave file stay" \
            [list ok=$ok {*}[state R1]] [list ok=1 {0 tb.sch} has=0 mod=1 files=tb~.sch]
    }
    file attributes $LOCK -permissions 0644 ; file delete -force $LOCK
    # a Yes for the bench above that cannot be saved stops the walk up: the line did not run
    foreach {r1 r2 cmd what} [list A11 A12 "xschem clear schematic" clear A13 A14 "xschem load -inplace {$TB2}" load] {
        fresh ; del R1 ; down x1
        file attributes $TB -permissions 0444
        if {[file writable $TB]} {
            puts "skip: $r1-$r2 the bench's file made read-only (this user writes it all the same)"
        } else {
            set lines [logged $cmd yes no]
            check "$r1 a typed $what inside the block, Yes for the bench above, whose file cannot be written: the walk stops,\
                   the window is still in the block, and the line is a comment in the log (it was a command)" \
                [list {*}[in_log $lines $cmd] [at] files=[baks] bench-as-it-was=[expr {[rbin $TB] eq $::FILE0}]] \
                [list comment=1 live=0 {1 blk.sch} files=tb~.sch bench-as-it-was=1]
            set ok [replay_action_log_run [file join $scratch seg.log]]
            check "$r2 a replay of that part: the window is still in the block, the bench's autosave file is there" \
                [list ok=$ok [at] files=[baks]] [list ok=1 {1 blk.sch} files=tb~.sch]
        }
        file attributes $TB -permissions 0644
    }
}
} else {
    puts "skip: A1-A14 the action log rows need a display and a session started with --logdir"
}

fresh
xschem set_modify 0 ; xschem clear force
foreach p {ask_save alert_ load_file_dialog tk_messageBox} {
    catch {rename ::$p {}}
    if {[llength [info commands ::d2029_real_$p]]} { rename ::d2029_real_$p ::$p }
}
foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }
check "Z1 THIS SUITE LEAVES NO AUTOSAVE FILE OF AN UNTITLED SHEET IN ITS STARTUP FOLDER (one that stood there before is not its own)" \
    [expr {$::litter0 || ![file exists [file join [test_startup_dir] untitled~.sch]]}] 1

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
