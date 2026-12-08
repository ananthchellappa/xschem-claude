# test_other_writes_say_it_1975.tcl -- issue 1975: the writes that are not a Save of the
# sheet say what was not written, why and the way out, and a Save as that fails keeps
# the window under its old name (doc/claude/issues/1975-*.md).
#
#   K*  FILE > SAVE AS into a folder that cannot be written: the alert of issue 1960 came,
#       and the window had already taken the new name, a name with no file. It keeps its
#       old name now, and File > Save after it writes the old file.
#   U*  THE WAY BACK UP ANSWERED Save on a file that cannot be written: a second alert,
#       `file opening for write failed! <cell>`, and the way up was made all the same. Now
#       the level stays, with one line that says so; No drops the edits and goes up.
#   M*  MAKE SCHEMATIC FROM SYMBOL on a schematic file that cannot be written.
#   C*  COPY AND CUT with a clipboard file that cannot be written: said; a cut deletes
#       nothing (it used to delete what it had not copied).
#   S*  MAKE SCHEMATIC AND SYMBOL FROM THE SELECTION into a folder that cannot be written:
#       said; the selection stays on the sheet (it used to be deleted, with a symbol that
#       has no file put in its place).
#
# SECOND PASS (receipt, `## Pass 2`): rows M2 M3 (Make schematic from symbol over a
# schematic that is there takes the road of the save) and C4 (a clipboard file whose write
# failed is removed).
#
# Rows read the sheet, its name, its mark and the FILES after each step. Seen red on the
# code before the cure: doc/claude/left_1915_batch/receipts/R8-S-fix.md.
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
set scratch [test_scratch other_writes_1975]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wr {f s} { set fp [open $f w] ; puts -nonewline $fp $s ; close $fp }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# ---- the fixture: a top sheet with one block and five devices; the block holds three ------
set lib [file join $scratch lib]
set rodir [file join $scratch rodir]
set wdir [file join $scratch wdir]
file mkdir $lib $rodir $wdir
wr [file join $lib up.sym] "v {xschem version=3.4.4 file_version=1.2}
G {type=nmos
format=\"@name @pinlist @model\"
template=\"name=M1 model=nch\"}
V {}
S {}
E {}
B 5 -22.5 -2.5 -17.5 2.5 {name=D dir=inout}
"
wr [file join $lib usmall.sym] "v {xschem version=3.4.4 file_version=1.2}
G {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"}
V {}
S {}
E {}
B 5 -22.5 -2.5 -17.5 2.5 {name=A dir=inout}
"
set hdr "v {xschem version=3.4.4 file_version=1.2}\nG {}\nV {}\nS {}\nE {}\n"
set SUBTEXT $hdr
for {set i 1} {$i <= 3} {incr i} { append SUBTEXT "C {$lib/up.sym} [expr {$i*100}] 0 0 0 {name=MS$i model=nch}\n" }
set TOPTEXT "${hdr}C {$lib/usmall.sym} 0 0 0 0 {name=xsm}\n"
for {set i 1} {$i <= 5} {incr i} { append TOPTEXT "C {$lib/up.sym} [expr {$i*100}] 200 0 0 {name=MT$i model=nch}\n" }
set TOP [file join $lib utop.sch]
set SUB [file join $lib usmall.sch]
set ::netlist_dir [file join $scratch nl]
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
proc fresh {} {
    xschem set_modify 0
    xschem clear force
    catch {file attributes $::rodir -permissions 0755}
    foreach f [glob -nocomplain -directory $::scratch */*~* */.*.part $::rodir/* $::wdir/*] { file delete -force $f }
    catch {file attributes $::SUB -permissions 0644}
    wr $::TOP $::TOPTEXT ; wr $::SUB $::SUBTEXT
    set ::TOP0 [rbin $::TOP] ; set ::SUB0 [rbin $::SUB]
    xschem load $::TOP
    xschem unselect_all
    set ::ALERTS {} ; set ::said {} ; set ::ASKED {}
}
set ::ALERTS {}
if {[llength [info commands ::alert_]]} { rename ::alert_ ::alert_1975 }
proc ::alert_ {txt args} { lappend ::ALERTS $txt ; return }
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1975 }
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1975]]} { catch {::ciw_echo_1975 $line $tag} }
    return
}
set ::ASKED {} ; set ::ASKSAVE yes
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_1975 }
proc ::ask_save {args} { lappend ::ASKED [list ask_save {*}$args] ; return $::ASKSAVE }
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::tk_messageBox_1975 }
proc ::tk_messageBox {args} { lappend ::ASKED $args ; return cancel }
set ::SFD {}
if {[llength [info commands ::save_file_dialog]]} { rename ::save_file_dialog ::save_file_dialog_1975 }
proc ::save_file_dialog {args} { return $::SFD }
proc in {s pat} { return [string match "*$pat*" [string map [list \n { }] $s]] }
proc nsaid {pat} { set n 0 ; foreach m $::said { if {[in $m $pat]} { incr n } } ; return $n }
proc old4 {} { set n 0 ; foreach a $::ALERTS { if {[in $a {file opening for write failed}]} { incr n } } ; return $n }
proc title {} { if {$::GUI} { return [wm title [xschem get topwindow]] } ; return {} }

# =====================================================================================
# K -- Save as that fails keeps the name
# =====================================================================================
group K {
    fresh
    del MT5
    file attributes $rodir -permissions 0555
    set target [file join $rodir other.sch]
    catch {xschem saveas $target}
    check "K1 SAVE AS INTO A FOLDER THAT CANNOT BE WRITTEN: one alert that names the way out; no file is made; the\
           window keeps its old name, its edit, its mark and its autosave file, and is not read-only" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {File > Save as}] [file exists $target] \
              [xschem get schname] [has MT5] [xschem get modified] [file exists [file join $lib utop~.sch]] \
              [xschem get readonly]] \
        [list 1 1 0 $TOP 0 1 1 0]
    if {$GUI} {
        check "K2 and the title of the window names the old file, not the one that was not written" \
            [list [in [title] utop.sch] [in [title] other.sch]] {1 0}
    } else {
        puts "skip: K2 the title of the window (no display on this arm)"
    }
    set ::ALERTS {}
    catch {xschem save}
    check "K3 FILE > SAVE AFTER IT: the old file takes the edit, the mark is gone, no alert" \
        [list [llength $::ALERTS] [xschem get modified] [regexp {name=MT5\M} [rbin $TOP]] [regexp {name=MT4\M} [rbin $TOP]]] \
        {0 0 0 1}
    del MT4
    set good [file join $wdir other.sch]
    catch {xschem saveas $good}
    check "K4 SAVE AS INTO A FOLDER THAT CAN BE WRITTEN: as before, the window is the copy, unmarked" \
        [list [xschem get schname] [xschem get modified] [regexp {name=MT4\M} [rbin $good]] [regexp {name=MT4\M} [rbin $TOP]]] \
        [list $good 0 0 1]
    file attributes $rodir -permissions 0755
}

# =====================================================================================
# U -- the way back up answered Save
# =====================================================================================
group U {
    fresh
    file attributes $SUB -permissions 0444
    xschem select instance [idx xsm]
    xschem descend
    xschem unselect_all
    check "U0.f the fixture: one level down, in the block, whose file is read-only on the disk" \
        [list [xschem get currsch] [xschem get instances] [xschem get readonly]] {1 3 1}
    xschem set readonly 0
    del MS3
    set ::ALERTS {} ; set ::said {} ; set ::ASKSAVE yes
    catch {xschem go_back}
    check "U1 THE WAY BACK UP ANSWERED Save, THE FILE CANNOT BE WRITTEN: the window stays in the block with its edit\
           and its mark; the file is as it was" \
        [list [xschem get currsch] [xschem get instances] [has MS3] [xschem get modified] [expr {[rbin $SUB] eq $::SUB0}]] \
        {1 2 0 1 1}
    check "U2 one alert, the one of the save (the sheet, why, File > Save as), and none with the old four words" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {'usmall.sch' was NOT saved}] \
              [in [lindex $::ALERTS 0] {File > Save as}] [old4]] {1 1 1 0}
    if {$GUI} {
        check "U3 and one line in the Command window says the way up was not made and names both ways on" \
            [list [nsaid {Not going up: 'usmall.sch' was not saved}] [nsaid {Not going up:*File > Save as}] \
                  [nsaid {answer No to drop the edits}]] {1 1 1}
    } else {
        puts "skip: U3 the line in the Command window (it is told only with a display)"
    }
    set ::ALERTS {} ; set ::ASKSAVE no
    catch {xschem go_back}
    check "U4 THE WAY THE LINE NAMES, up again answered No: up, on the top sheet, no alert, the block's file as it was" \
        [list [xschem get currsch] [xschem get instances] [llength $::ALERTS] [expr {[rbin $SUB] eq $::SUB0}]] {0 6 0 1}
    file attributes $SUB -permissions 0644
}

# =====================================================================================
# M -- Make schematic from symbol
# =====================================================================================
group M {
    fresh
    file attributes $SUB -permissions 0444
    xschem select instance [idx xsm]
    set ::ASKSAVE yes
    catch {xschem make_sch}
    check "M1 MAKE SCHEMATIC FROM SYMBOL, THE SCHEMATIC'S FILE CANNOT BE WRITTEN: one alert that names the file, says\
           it was not made and why, and the way out; not the old four words; the file is as it was" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {The schematic 'usmall.sch' was NOT made}] \
              [in [lindex $::ALERTS 0] {read-only on the disk}] [in [lindex $::ALERTS 0] {then make the schematic again}] \
              [old4] [expr {[rbin $SUB] eq $::SUB0}]] {1 1 1 1 0 1}
    puts "note: the alert as the product says it: [string map [list \n { }] [lindex $::ALERTS 0]]"
    file attributes $SUB -permissions 0644
    xschem unselect_all
    # second pass: over a schematic that is there, on the same road as the save. Stand-in
    # for a full disk at the same call (the flush of the new file): the part file is named in
    # ::part_file_full_for_test, and the product turns its descriptor to /dev/full when it
    # makes it (part_open_new(), src/save.c; a link under that name is no longer followed,
    # issue 1990)
    if {![file exists /dev/full] || ![file writable /dev/full]} {
        puts "skip: M2 M3 no /dev/full on this machine to stand in for a full disk"
    } else {
        fresh
        set part [file join $lib .usmall.sch.[pid].part]
        set ::part_file_full_for_test $part
        xschem select instance [idx xsm]
        set ::ASKSAVE yes
        catch {xschem make_sch}
        check "M2 MAKE SCHEMATIC FROM SYMBOL OVER A SCHEMATIC THAT IS THERE, THE NEW FILE CANNOT BE WRITTEN IN FULL: one\
               alert that says it was not made; the schematic that was there is byte for byte as it was; no part\
               file stays" \
            [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {The schematic 'usmall.sch' was NOT made}] \
                  [expr {[rbin $SUB] eq $::SUB0}] [llength [glob -nocomplain -directory $lib .*.part]]] {1 1 1 0}
        set ::ALERTS {}
        xschem unselect_all ; xschem select instance [idx xsm]
        catch {xschem make_sch}
        check "M3 WITH ROOM: made, no alert: the file is the new schematic (the symbol's pin), no part file stays" \
            [list [llength $::ALERTS] [expr {[rbin $SUB] eq $::SUB0}] [regexp {lab=A\M} [rbin $SUB]] \
                  [llength [glob -nocomplain -directory $lib .*.part]]] {0 0 1 0}
        xschem unselect_all
    }
}

# =====================================================================================
# C -- copy and cut with a clipboard file that cannot be written
# =====================================================================================
group C {
    fresh
    set clip [file join $::USER_CONF_DIR .clipboard.sch]
    set had [file exists $clip]
    if {!$had} { wr $clip {} }
    set perm [file attributes $clip -permissions]
    file attributes $clip -permissions 0444
    xschem select instance [idx MT5]
    catch {xschem copy}
    check "C1 COPY, THE CLIPBOARD FILE CANNOT BE WRITTEN: one alert that says nothing was copied, names the file and\
           the way out; not the old four words" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {Nothing was copied}] [in [lindex $::ALERTS 0] $clip] \
              [in [lindex $::ALERTS 0] {then copy again}] [old4]] {1 1 1 1 0}
    puts "note: the alert as the product says it: [string map [list \n { }] [lindex $::ALERTS 0]]"
    set ::ALERTS {}
    xschem unselect_all ; xschem select instance [idx MT5]
    catch {xschem cut}
    check "C2 CUT THERE: the same alert, and the device is still on the sheet, unmarked" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {Nothing was copied}] [has MT5] [xschem get instances] \
              [xschem get modified]] {1 1 1 6 0}
    file attributes $clip -permissions $perm
    set ::ALERTS {}
    xschem unselect_all ; xschem select instance [idx MT5]
    catch {xschem cut}
    check "C3 THE FILE WRITABLE AGAIN, CUT: no alert, the device is cut" [list [llength $::ALERTS] [has MT5]] {0 0}
    # second pass: a clipboard file whose WRITE fails is not left cut for a paste. Stand-in
    # for a full disk at the flush: the clipboard file is a link to /dev/full
    if {![file exists /dev/full] || ![file writable /dev/full]} {
        puts "skip: C4 no /dev/full on this machine to stand in for a full disk"
    } else {
        set keep {}
        if {[file exists $clip]} { set keep [rbin $clip] }
        file delete -force $clip
        file link -symbolic $clip /dev/full
        set ::ALERTS {}
        xschem unselect_all ; xschem select instance [idx MT4]
        catch {xschem copy}
        check "C4 COPY, THE CLIPBOARD FILE'S WRITE FAILS: one alert that says nothing was copied, and no clipboard\
               file is left for a paste to read" \
            [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {Nothing was copied}] \
                  [expr {[catch {file lstat $clip st}] ? {gone} : $st(type)}]] {1 1 gone}
        file delete -force $clip
        if {$had} { wr $clip $keep }
        xschem unselect_all
    }
    if {!$had} { file delete -force $clip }
}

# =====================================================================================
# S -- Make schematic and symbol from the selection
# =====================================================================================
group S {
    fresh
    file attributes $rodir -permissions 0555
    set ::SFD [file join $rodir made.sch]
    xschem select instance [idx MT4] ; xschem select instance [idx MT5]
    catch {xschem make_sch_from_sel}
    check "S1 MAKE SCHEMATIC AND SYMBOL FROM THE SELECTION INTO A FOLDER THAT CANNOT BE WRITTEN: one alert that names\
           the file and says it was not made; the two devices are still on the sheet and nothing was put in their\
           place; the sheet is unmarked" \
        [list [llength $::ALERTS] [in [lindex $::ALERTS 0] {The schematic 'made.sch' was NOT made}] [old4] \
              [has MT4] [has MT5] [xschem get instances] [xschem get modified]] {1 1 0 1 1 6 0}
    file attributes $rodir -permissions 0755
    xschem unselect_all
}

xschem set_modify 0
xschem clear force
catch {file attributes $rodir -permissions 0755}
catch {file attributes $SUB -permissions 0644}
foreach f [glob -nocomplain -directory $scratch */*~* */.*.part] { file delete -force $f }
check "Z1 no autosave file and no part file stands in the scratch folder" \
    [lsort [glob -nocomplain -directory $scratch -tails */*~* */.*.part]] {}
foreach p {alert_ ciw_echo tk_messageBox ask_save save_file_dialog} {
    rename ::$p {}
    if {[llength [info commands ::${p}_1975]]} { rename ::${p}_1975 ::$p }
}
test_scratch_drop $scratch

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
