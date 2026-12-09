# test_save_unwritable_says_1960.tcl -- issue 1960: a Save where the file cannot be
# written says that and names the way out that works (doc/claude/issues/1960-*.md).
#
#   A*  THE ALERT OF A SAVE THAT COULD NOT OPEN ITS FILE. It read `file opening for
#       write failed!` and nothing else: at File > Save on a sheet made editable whose
#       file is read-only on the disk, and at the Save as form pressed with the library
#       it proposes. It now names the sheet, says the file cannot be written, and names
#       File > Save as with another Library (save_unwritable_alert).
#   S*  THE SENTENCE OF A SAVE ON A READ-ONLY SHEET WITH UNSAVED EDITS (issue 1950)
#       named Edit > Make Editable and File > Save, a cure that ends at that alert when
#       the file cannot be written. There it now says the file cannot be written and
#       names File > Save as; where the file can be written it is as it was.
#   K*  CHECK AND SAVE on a read-only sheet whose file cannot be written names that
#       way out too; on a read-only sheet whose file can be written it is as it was.
#   W*  THE WAY OUT FOLLOWED: Save as into a library that can be written saves.
#
# Rows read what the user has after the Save: the words, the sheet, its mark, and the
# FILES from disk. Seen red on the code before the cure:
# doc/claude/left_1915_batch/receipts/R7-F-fix.md.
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
set scratch [test_scratch save_unwritable_1960]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE: library `rolib` holds ro.sch (R1, R2); library `wlib` is empty and writable.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set ROTEXT "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 0 0 0 {name=R2 value=2k}"
file mkdir [file join $scratch rolib] [file join $scratch wlib]
set RO   [file join $scratch rolib ro.sch]
set COPY [file join $scratch wlib ro.sch]
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE rolib [file join $scratch rolib]"
puts $f "DEFINE wlib [file join $scratch wlib]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails */*~*]] }
# the sheet opened afresh; $disk: ro (the file read-only on the disk) or rw
proc fresh {disk} {
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch */*~*] { file delete -force $f }
    file delete -force $::COPY
    catch {file attributes $::RO -permissions 0644}
    wfile $::RO $::ROTEXT
    if {$disk eq {ro}} { file attributes $::RO -permissions 0444 }
    set ::FILE0 [rbin $::RO]
    xschem load $::RO
    xschem unselect_all
    set ::ALERTS {} ; set ::said {}
    return [xschem get readonly]
}
# the user's edit on a sheet that opened read-only: Edit > Make Editable, Delete
proc edit {nm} { xschem set readonly 0 ; del $nm }

# the alert, recorded and not shown (it waits for its OK)
set ::ALERTS {}
if {[llength [info commands ::alert_]]} { rename ::alert_ ::alert_1960 }
proc ::alert_ {txt args} { lappend ::ALERTS $txt ; return }
# the Command window, recorded; it answers nothing, as the product's own proc does
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1960 }
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1960]]} { catch {::ciw_echo_1960 $line $tag} }
    return
}
proc in {s pat} { return [string match "*$pat*" [string map [list \n { }] $s]] }
proc said {pat} { foreach m $::said { if {[in $m $pat]} { return 1 } } ; return 0 }
# what a text names: {the sheet; that the file cannot be written; File > Save as; another Library;
# Edit > Make Editable; the old words}
proc names {s} {
    return [list [in $s {'ro.sch'}] [in $s {cannot be written}] [in $s {File > Save as}] \
                [in $s {another Library}] [in $s {Make Editable}] [in $s {file opening for write failed}]]
}
set OLD {file opening for write failed!}
# what the sheet and the disk are: {modified; R1 on the sheet; the file as before; autosave files}
proc state {} { return [list [xschem get modified] [has R1] [expr {[rbin $::RO] eq $::FILE0}]] }

# =====================================================================================
# A -- the alert
# =====================================================================================
group A {
    check "A0.f the fixture: a sheet whose file is read-only on the disk opens read-only" [fresh ro] 1
    edit R1
    set rc [catch {xschem save} r]
    check "A1 MADE EDITABLE, R1 DELETED, FILE > SAVE (`xschem save`): one alert; it names the sheet, says the file\
           cannot be written, names File > Save as and another Library, and not Make Editable nor the old words" \
        [list [llength $::ALERTS] [names [lindex $::ALERTS 0]]] [list 1 {1 1 1 1 0 0}]
    check "A2 and the sheet keeps its edit and its mark, the file is as it was" [state] {1 0 1}
    puts "note: the alert as the product says it: [string map [list \n { }] [lindex $::ALERTS 0]]"
    if {$GUI} {
        # the alert is the notice: nothing is parked in the status bar's red field, which would
        # take its width from the status line (the short forms of issue 1952 then did not fit)
        set red {} ; catch {set red [[xschem get top_path].statusbar.12 cget -text]}
        check "A2b and nothing of it stands in the status bar's red field" $red {}
    }
    # the Save as form pressed with the library it proposes: the sheet's own file
    set ::ALERTS {}
    set rc [catch {xschem saveas $RO} r]
    check "A3 SAVE AS WITH THE LIBRARY THE FORM PROPOSES (the sheet's own): the same alert, word for word the same\
           way out" [list $rc [llength $::ALERTS] [names [lindex $::ALERTS 0]]] [list 0 1 {1 1 1 1 0 0}]
    check "A4 and after it the sheet is as it was before the form: editable, with its edit and its mark, the file as it was\
           (issue 2033: a Save as that wrote nothing leaves the mode; it used to come back read-only)" \
        [list [xschem get readonly] [state]] [list 0 {1 0 1}]
    # the sheet made read-only again by the user (Edit > Make Read Only), and the next Save on
    # it: the sentence of a read-only sheet, with the same way out
    xschem set readonly 1
    set rc [catch {xschem save} r]
    check "A5 MADE READ-ONLY AGAIN, THE NEXT `xschem save` THERE: it raises with a sentence that says the file cannot be written and\
           names File > Save as and another Library, not Edit > Make Editable (a cure that ends at the alert)" \
        [list $rc [names $r]] [list 1 {1 1 1 1 0 0}]
    puts "note: the sentence as the product says it: $r"
}

# =====================================================================================
# W -- the way out followed
# =====================================================================================
group W {
    fresh ro ; edit R1
    xschem saveas $RO
    set ::ALERTS {}
    set rc [catch {xschem saveas $COPY} r]
    check "W1 SAVE AS INTO THE LIBRARY THAT CAN BE WRITTEN: no alert, the copy is there with the edit, the sheet is\
           that copy, unmarked and editable, and the first file is as it was" \
        [list $rc [llength $::ALERTS] [file exists $COPY] \
              [expr {[file exists $COPY] && ![regexp {name=R1\M} [rbin $COPY]] && [regexp {name=R2\M} [rbin $COPY]]}] \
              [file tail [file dirname [xschem get schname]]] [xschem get modified] [xschem get readonly] \
              [expr {[rbin $RO] eq $::FILE0}]] \
        [list 0 0 1 1 wlib 0 0 1]
}

# =====================================================================================
# S -- the sentence on a read-only sheet with unsaved edits
# =====================================================================================
group S {
    # the neighbour first: the file CAN be written (issue 1950's case), as it was
    fresh rw ; del R1 ; xschem set readonly 1
    set rc [catch {xschem save} r]
    check "S1 A READ-ONLY SHEET WITH ITS EDIT WHOSE FILE CAN BE WRITTEN: the sentence of issue 1950, with Edit >\
           Make Editable, as before" [list $rc [names $r]] [list 1 {1 0 1 0 1 0}]
    xschem set readonly 0
    set rc [catch {xschem save} r]
    check "S2 and that cure works there: made editable, saved, the file holds the edit" \
        [list $rc [xschem get modified] [regexp {name=R1\M} [rbin $RO]]] [list 0 0 0]
    if {!$GUI} {
        puts "skip: S3 S4 S5 S6 K1 K2 K3 the doors of the window (the File menu's entry, Ctrl-s, the toolbar, the status line: no display on this arm)"
    } else {
        proc door {script} {
            set ::said {} ; set ::ALERTS {}
            set rc [catch {uplevel #0 $script} r]
            update
            set st {}
            catch {set st [xschem get statusmsg]}
            return [list $rc [said {'ro.sch' is read-only and its file cannot be written*File > Save as*another Library}] \
                        [said {Make Editable}] [in $st {NOT saved}] [in $st {File > Save as}] [in $st {'ro.sch'}] \
                        [llength $::ALERTS] [state]]
        }
        set want [list 0 1 0 1 1 1 0 {1 0 1}]
        fresh ro ; edit R1 ; xschem set readonly 1
        set m [xschem get top_path].menubar.file
        check "S3 THE FILE READ-ONLY ON THE DISK, THE SHEET READ-ONLY WITH ITS EDIT, FILE > SAVE (the menu's entry): no\
               raise, no alert; the Command window and the status line say the file cannot be written and name\
               File > Save as, not Make Editable; the edit stays" [door [list $m invoke [$m index Save]]] $want
        check "S4 CTRL-S IN THE DRAWING AREA: the same" [door {xschem callback .drw 2 400 300 115 0 0 4}] $want
        set tb [xschem get top_path].toolbar.bFileSave
        if {[winfo exists $tb]} {
            check "S5 THE TOOLBAR'S Save File BUTTON: the same" [door [list $tb invoke]] $want
        } else {
            puts "skip: S5 the toolbar's Save File button (no toolbar in this window)"
        }
        check "S6 THE TAB MENU'S AND THE TOOLBAR'S DOOR (save_door): the same" [door {save_door}] $want

        # ---------------------------------------------------------------------------------
        # K -- Check and Save
        # ---------------------------------------------------------------------------------
        fresh ro ; edit R1 ; xschem set readonly 1
        set ::said {}
        catch {check_and_save}
        update
        set st [xschem get statusmsg]
        check "K1 CHECK AND SAVE THERE: the status line says NOT saved and names File > Save as and the sheet, and the\
               Command window has the whole sentence; nothing saved" \
            [list [in $st {Check and Save: NOT saved}] [in $st {File > Save as}] [in $st {'ro.sch'}] \
                  [said {Check and Save: 'ro.sch' is read-only and its file cannot be written*File > Save as}] [state]] \
            [list 1 1 1 1 {1 0 1}]
        fresh rw ; del R1 ; xschem set readonly 1
        catch {check_and_save}
        update
        check "K2 CHECK AND SAVE ON A READ-ONLY SHEET WHOSE FILE CAN BE WRITTEN: the line of before, word for word" \
            [xschem get statusmsg] {Check and Save: read-only, NOT saved}
        fresh ro ; edit R1
        set ::ALERTS {}
        catch {check_and_save}
        update
        check "K3 CHECK AND SAVE ON THAT SHEET MADE EDITABLE (the file cannot be written): the alert of File > Save,\
               with the way out; the edit and its mark stay" \
            [list [llength $::ALERTS] [names [lindex $::ALERTS 0]] [state]] [list 1 {1 1 1 1 0 0} {1 0 1}]
        catch {destroy .chksave}
    }
}

xschem set_modify 0
xschem clear force
catch {file attributes $RO -permissions 0644}
foreach f [glob -nocomplain -directory $scratch */*~*] { file delete -force $f }
check "E1 no autosave file stands in the scratch folder" [baks] {}
rename ::alert_ {}
if {[llength [info commands ::alert_1960]]} { rename ::alert_1960 ::alert_ }
rename ::ciw_echo {}
if {[llength [info commands ::ciw_echo_1960]]} { rename ::ciw_echo_1960 ::ciw_echo }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
