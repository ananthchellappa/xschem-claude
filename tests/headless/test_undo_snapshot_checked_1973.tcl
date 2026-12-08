# test_undo_snapshot_checked_1973.tcl -- issue 1973: an undo snapshot that did not reach
# the disk is noticed, and is never read back (doc/claude/issues/1973-*.md).
#
# With the undo kept on disk (the default) every step is a file written through gzip
# under XSCHEM_TMP_DIR. On a full disk the file stayed empty, the step counted as taken,
# and the next reader cleared the sheet and read the empty file: a click on a device, the
# netlister, u or U left a sheet with no device and no wire, and nothing was said.
#
#   A*  the disk is full before the window wrote any step: a click on a device, a move
#       given up, more clicks, an edit, u, U
#   B*  the disk fills after a step was written: an edit, a click, u, u
#   C*  a step that is on the list and empty on the disk (what a full disk left before the
#       cure, or a cleaner of /tmp): u refuses before it clears the sheet
#   D*  u on a full disk with good steps behind: the undo is made, there is no redo for it
#   N*  the netlister on a full disk, in a window that wrote no step yet
#   M*  the undo kept in memory from the start: as it was
#
# THE FULL DISK IS A STAND-IN (the suite cannot mount a file system): a `gzip` first on
# PATH that, while a mark file is there, takes its input, writes nothing and answers 1.
# The shell's redirect has made the file by then, so what is left is the 0-byte file the
# look measured on a full tmpfs (/home/analog/gbs15/driver/look7_L2.md, part 1). Rows
# C* cut the files themselves. The real full file system was driven by hand: the receipt
# doc/claude/left_1915_batch/receipts/R8-S-fix.md says how.
#
# Rows read the sheet's objects after each step. Seen red on the code before the cure:
# the receipt.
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

set ::autosave_backup 0
set no_recent_files 1
set scratch [test_scratch undo_snapshot_1973]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

# ---- the stand-in for a full disk ---------------------------------------------------------
set realgzip [lindex [auto_execok gzip] 0]
set bindir [file join $scratch bin]
set MARK [file join $scratch disk_is_full]
file mkdir $bindir
set fp [open [file join $bindir gzip] w]
puts $fp "#!/bin/sh"
puts $fp "if \[ -e '$MARK' \]; then case \" \$* \" in *' --fast '*) cat >/dev/null; exit 1;; esac; fi"
puts $fp "exec '$realgzip' \"\$@\""
close $fp
file attributes [file join $bindir gzip] -permissions 0755
set ::env(PATH) "$bindir:$::env(PATH)"
proc full {on} { if {$on} { close [open $::MARK w] } else { file delete -force $::MARK } }

# ---- the fixture: a top sheet with one block, five devices and a wire on MT1's pin --------
set lib [file join $scratch lib]
file mkdir $lib
proc wr {f s} { set fp [open $f w] ; puts -nonewline $fp $s ; close $fp }
wr [file join $lib up.sym] "v {xschem version=3.4.4 file_version=1.2}
G {type=nmos
format=\"@name @pinlist @model\"
verilog_format=\"nmos @name ( @@D );\"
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
set s $hdr
# the symbols by their full path: the suite changes no library path
for {set i 1} {$i <= 3} {incr i} { append s "C {$lib/up.sym} [expr {$i*100}] 0 0 0 {name=MS$i model=nch}\n" }
wr [file join $lib usmall.sch] $s
set s "${hdr}N 80 200 80 300 {lab=a}\nC {$lib/usmall.sym} 0 0 0 0 {name=xsm}\n"
for {set i 1} {$i <= 5} {incr i} { append s "C {$lib/up.sym} [expr {$i*100}] 200 0 0 {name=MT$i model=nch}\n" }
wr [file join $lib utop.sch] $s
set TOP [file join $lib utop.sch]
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
# what the sheet holds: devices and wires
proc sheet {} { return [list [xschem get instances] [xschem get wires]] }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
# a click on a device: the press starts a move with the pins' stubs armed, the release
# without a move gives it up (the seam `xschem move_objects start|abort`)
proc click {nm} {
    xschem unselect_all
    xschem select instance [idx $nm]
    xschem move_objects start 100 200 kissing
    xschem move_objects abort
    xschem unselect_all
}
# a move given up after the pointer went somewhere
proc move_given_up {nm} {
    xschem unselect_all
    xschem select instance [idx $nm]
    xschem move_objects start 100 200 kissing
    xschem move_objects step 140 240
    xschem move_objects abort
    xschem unselect_all
}
proc undo_dirs {} { return [glob -nocomplain -directory $::XSCHEM_TMP_DIR xschem_undo_*] }
proc undo_files {} { return [glob -nocomplain -directory $::XSCHEM_TMP_DIR xschem_undo_*/undo*] }
# a window afresh, its undo on the disk ($kind disk) or in memory
set ::tmpn 0
proc fresh {{kind disk}} {
    full 0
    xschem set_modify 0
    xschem clear force
    set ::XSCHEM_TMP_DIR [file join $::scratch tmp[incr ::tmpn]]
    file mkdir $::XSCHEM_TMP_DIR
    xschem undo_type memory
    xschem undo_type $kind
    set ::undo_type $kind
    xschem load $::TOP
    xschem unselect_all
    set ::said {}
}
# the Command window, recorded; it answers nothing, as the product's own proc does
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_1973 }
proc ::ciw_echo {line {tag {}}} {
    lappend ::said $line
    if {[llength [info commands ::ciw_echo_1973]]} { catch {::ciw_echo_1973 $line $tag} }
    return
}
proc nsaid {pat} { set n 0 ; foreach m $::said { if {[string match "*$pat*" $m]} { incr n } } ; return $n }
# the sentence as the product says it, for the papers
proc note_said {pat} {
    foreach m $::said { if {[string match "*$pat*" $m]} { puts "note: the sentence as the product says it: $m" ; return } }
}
# rows about the words: the Command window is told only with a display
proc words {row what got exp} {
    if {$::GUI} { check "$row $what" $got $exp } \
    else { puts "skip: $row $what -- the Command window is told only with a display" }
}

set S0 {6 1}

# ---- A: the disk is full before the window wrote any step ---------------------------------
group A {
    fresh
    check "A0 the sheet as loaded: six devices, one wire" [sheet] $S0
    full 1
    click MT1
    check "A1 full disk, the first click on a device: the sheet is as it was" [sheet] $S0
    words A2 "one sentence says the undo is kept in memory now, and the way back to the disk" \
        [list [nsaid {From now on undo is kept in memory in this window}] [nsaid {Options > Undo buffer on Disk}]] {1 1}
    note_said {From now on undo is kept in memory}
    check "A3 no file of 0 bytes is left for a later reader" \
        [llength [undo_files]] 0
    move_given_up MT1
    check "A4 a move given up: the sheet is as it was" [sheet] $S0
    click MT2 ; click MT1 ; click MT3
    check "A5 three more clicks: the sheet is as it was" [sheet] $S0
    words A6 "the sentence was said once, not at every click" \
        [nsaid {From now on undo is kept in memory in this window}] 1
    del MT5
    check "A7 an edit after it is made" [list [sheet] [has MT5]] {{5 1} 0}
    set n 0
    while {![has MT5] && $n < 20} { xschem undo ; incr n }
    check "A8 u brings the device back" [list [sheet] [has MT5]] [list $S0 1]
    for {set i 0} {$i < 20} {incr i} { xschem undo }
    check "A9 u pressed until nothing changes: the sheet as loaded, never an empty one" [sheet] $S0
    for {set i 0} {$i < 25} {incr i} { xschem redo }
    check "A10 U pressed until nothing changes: the edit again, never an empty sheet" \
        [list [sheet] [has MT5]] {{5 1} 0}
    full 0
}

# ---- B: the disk fills after a step was written -------------------------------------------
group B {
    fresh
    del MT5
    check "B0 an edit with room: one step on the disk" [list [sheet] [llength [undo_files]]] {{5 1} 1}
    full 1
    del MT4
    check "B1 full disk, the next edit is made" [list [sheet] [has MT4]] {{4 1} 0}
    words B2 "one sentence, which says that steps before this one cannot be undone" \
        [list [nsaid {From now on undo is kept in memory in this window}] [nsaid {Steps before this one cannot be undone}]] {1 1}
    click MT1
    check "B3 a click on a device: the sheet is as it was" [sheet] {4 1}
    set n 0
    while {![has MT4] && $n < 20} { xschem undo ; incr n }
    check "B4 u brings back the device of the edit made on the full disk" [list [sheet] [has MT4]] {{5 1} 1}
    for {set i 0} {$i < 20} {incr i} { xschem undo }
    check "B5 u again: the step before the failure is not undone, and the sheet is not emptied" \
        [list [sheet] [has MT5]] {{5 1} 0}
    full 0
}

# ---- C: a step that is on the list and empty on the disk ----------------------------------
group C {
    fresh
    del MT5
    foreach f [undo_files] { close [open $f w] }
    xschem undo
    check "C1 u on a step whose file is empty: refused, the sheet is as it was" \
        [list [sheet] [has MT5]] {{5 1} 0}
    words C2 "a sentence says the undo was not done and why" \
        [list [nsaid {Undo: not done, the sheet is as it was}] [nsaid {missing or empty on the disk}]] {1 1}
    note_said {Undo: not done}
    del MT4
    xschem undo
    check "C3 an edit made after it can be undone" [list [sheet] [has MT4]] {{5 1} 1}
    fresh
    del MT5
    foreach f [undo_files] { file delete -force $f }
    click MT1
    xschem undo
    check "C4 u on a step whose file is gone: refused, the sheet is as it was" \
        [list [sheet] [has MT5]] {{5 1} 0}
}

# ---- D: u on a full disk with good steps behind -------------------------------------------
group D {
    fresh
    del MT5
    full 1
    xschem undo
    check "D1 full disk, u: the undo is made from the step that is on the disk" \
        [list [sheet] [has MT5]] [list $S0 1]
    words D2 "a sentence says there is no redo for it" [nsaid {It cannot be redone (U)}] 1
    note_said {It cannot be redone}
    xschem redo
    check "D3 U after it: nothing, and never an empty sheet" [list [sheet] [has MT5]] [list $S0 1]
    full 0
}

# ---- N: the netlister on a full disk, no step written yet ---------------------------------
group N {
    fresh
    full 1
    xschem set netlist_type spice
    xschem netlist
    check "N1 full disk, a netlist of a design with a block: the sheet is as it was" [sheet] $S0
    set sub 0
    foreach f [glob -nocomplain -directory $::netlist_dir *] {
        set fp [open $f r] ; set t [read $fp] ; close $fp
        incr sub [regexp -all -line {^.*\mMS1\M.*$} $t]
    }
    check "N2 and the netlist holds the block's own devices" [expr {$sub > 0}] 1
    full 0
}

# ---- M: the undo kept in memory from the start: as it was ---------------------------------
group M {
    fresh memory
    full 1
    click MT1
    del MT5
    check "M1 memory undo on a full disk: a click and an edit" [list [sheet] [has MT5]] {{5 1} 0}
    set n 0
    while {![has MT5] && $n < 20} { xschem undo ; incr n }
    check "M2 u brings the device back" [list [sheet] [has MT5]] [list $S0 1]
    check "M3 nothing is said and no undo folder is made" \
        [list [nsaid {kept in memory}] [llength [undo_dirs]]] {0 0}
    full 0
}

# leave the window clean and on the disk engine, as the next suite expects
full 0
xschem set_modify 0
xschem clear force
xschem undo_type memory
xschem undo_type disk
set ::undo_type disk
test_scratch_drop $scratch

if {$fail} { puts "RESULT: $fail FAILED ($npass passed)" } \
else { puts "OVERALL: ok ($npass checks)" ; puts "RESULT: ALL PASS ($npass checks)" }
exit [expr {$fail ? 1 : 0}]
