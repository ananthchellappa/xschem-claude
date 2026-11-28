# test_undo_dir_fail_1725.tcl -- a window whose undo directory could not be created keeps
# working, and the names of temporary directories do not collide between processes.
#
# Issues  doc/claude/issues/1725-a-window-whose-undo-directory-could-not-be-created-crashes-xschem-when-it-is-closed.md
#         doc/claude/issues/1706-tmpdir-name-collision-null-undo-dir-segv.md
#
# WHAT WAS WRONG. init_undo() (src/save.c) marked a context initialised although
# create_tmpdir() had failed, with the directory name left NULL. Every reader of the name
# then crashed: delete_undo() when the window was closed or xschem left, push_undo() once
# no_undo was cleared, `xschem undo_type memory`, and sig_handler() (src/main.c) handed the
# NULL to rename(). And the directory failed for a reason of xschem's own making:
# random_string() drew its names from the first letters of the alphabet with a seed that
# was the wall-clock second, so processes started together walked one list of names.
#
# WHAT IS PROMISED NOW. A context without a directory is never marked initialised; it keeps
# its undo in memory (undo_dir_failed()), the user is told once with what to do, and every
# door is closed. The names use the whole alphabet and the seed carries the process id
# (tmpname_seed()).
#
# ONE PROCESS PER DOOR. The defect is a crash, so every door runs in a process of its own
# (tests/headless/undo_dir_fail_child.tcl) and this file reads what that process printed,
# how it left, and what it left on disk. Each child gets its own XSCHEM_TMP_DIR inside this
# suite's scratch directory through --preinit, so nothing a child leaves behind (an undo
# directory, a crash's emergency directory on a tree without the fix) lands in /tmp.
#
# BOTH ARMS. Without a display the children run with --nogui; with one they open their
# windows on the display this suite runs on. Row E6 (the Options menu's box) needs the
# per-window Tcl variables of a display and prints a skip: line without one.
#
# ROWS
#   C1/C2-<kind>  issue 1725's probe with `create` and with `create_window`: the window
#                 closes, xschem leaves cleanly, and the user was told once with the cure
#   E0            the edit that met the bad directory can itself be undone
#   E1..E8        undo, redo and the next edits in that window; the status bar; the main
#                 window still on disk; the Options box (display); a clean exit; the CIW
#                 is told too, once (display)
#   D1            door `xschem set no_undo 0` and one edit
#   D2a/D2b/D2c   door undo_shield_push(): a Verilog netlist of a context that failed
#                 before, one whose own push meets the bad directory, and a SPICE netlist
#                 likewise. The top sheet carries an unsaved edit and the netlist must hold
#                 the sub-sheet: that is what the memory fall-back is for (with undo merely
#                 disabled the walk cannot save the top sheet, does not descend, and writes
#                 a netlist without the sub-sheet and without a word)
#   D3/D3r        door `xschem undo_type memory`, and disk again once the directory is fine
#   D4a/D4b       door sig_handler(): SIGTERM to a window that never pushed, and to one
#                 whose directory failed
#   D5a/D5b       door pop_undo() called by name: an aborted move that had connected two
#                 pins, in a window on memory undo by choice and by the fall-back
#   D6            the failed window put back on the disk engine with nothing pushed, then
#                 undo, redo and `xschem undo_type memory` (see THE NAME TESTS ARE LAYERS)
#   W1            a window opened from the failed one: with a display it is on memory undo
#                 as well and the message says so; without one it is on disk
#   F1/F2         the temporary FILE of a print cannot be made (open_tmpfile() through
#                 ps_draw()): a hierarchical print stops at its prolog instead of printing
#                 its pages to no file, a one-page print converts nothing, and both print
#                 again once the directory is fine
#   N1            processes started together draw different names
#   N2            the names of one process use letters beyond the first few
#   N3            processes started together all get a directory in one shared place,
#                 where one of them already holds as many names as a process tries
#
# THE NAME TESTS ARE LAYERS. Four places of src/save.c test the same thing, that the context
# has a directory name: init_undo() marks a context initialised only with one, its first line
# asks for the name beside the flag, and delete_undo() and pop_undo() return without one.
# Take any ONE of them out and every row stays green, because another layer still stops the
# NULL. They go red in pairs: the flag with init_undo()'s name test (D3, D3r), the flag with
# pop_undo()'s (D5b), the flag with delete_undo()'s (D6). A row that is green after one
# layer was removed is therefore no proof that the layer was dead.
#
# From the repo ROOT:
#   tests/headless/run_suites.sh --nogui test_undo_dir_fail_1725
#   tests/headless/run_suites.sh test_undo_dir_fail_1725

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc ::bgerror {msg} { puts "BGERROR: $msg"; incr ::fail }

if {[catch {

set tmp   [test_scratch udf1725]
set here  [file dirname [info script]]
set child [file join $here undo_dir_fail_child.tcl]
set xbin  [info nameofexecutable]
set gui   [info exists ::has_x]
set cflags {--pipe -q --nolog}
if {!$gui} { set cflags "--nogui $cflags" }

proc slurp {f} {
    if {[catch {open $f r} fp]} { return {} }
    set s [read $fp] ; close $fp
    return $s
}
proc val {body key} {
    set p "UDF: $key="
    foreach l [split $body \n] {
        if {[string first $p $l] == 0} { return [string range $l [string length $p] end] }
    }
    return {<none>}
}
# the process said it was done, left with status 0 and printed no death line
proc clean {rc body} {
    return [expr {$rc == 0 && [val $body done] eq {1} && [string first FATAL $body] < 0}]
}
# a count that was reported and is not zero (a child that never reported answers 0)
proc atleast1 {v} { return [expr {[string is integer -strict $v] && $v >= 1}] }
proc told {body} {
    return [regexp -all -line {^init_undo\(\): no undo directory could be created in } $body]
}

# The shell command of one child: its own scratch directory and temporary directory, a
# bound on its life (the suite's watchdog cannot fire inside a blocking exec), the mode
# and the rest through the environment.
proc child_cmd {tag envs} {
    set d [file join $::tmp $tag]
    file mkdir [file join $d tmp]
    set e "UDF_DIR=$d"
    foreach {k v} $envs { append e " $k=$v" }
    return "env $e timeout 120 $::xbin $::cflags --preinit 'set XSCHEM_TMP_DIR [file join $d tmp]'\
            --script $::child"
}
proc run_child {tag envs} {
    set d [file join $::tmp $tag]
    set cmd [child_cmd $tag $envs]
    set rc -1
    catch {exec sh -c "$cmd > $d/log 2>&1 < /dev/null ; echo RC=\$?"} out
    regexp {RC=(-?\d+)} $out -> rc
    return [list $rc [slurp [file join $d log]]]
}
# wait for files, with a deadline that is said out loud
proc wait_files {files ms what} {
    set t0 [clock milliseconds]
    while 1 {
        set missing 0
        foreach f $files { if {![file exists $f]} { incr missing } }
        if {!$missing} { return 1 }
        if {[clock milliseconds] - $t0 > $ms} {
            puts "  TIMEOUT after ${ms}ms waiting for $what ($missing of [llength $files] missing)"
            return 0
        }
        after 50
    }
}

# ===========================================================================
# C -- issue 1725's probe: a second context whose undo directory fails, then closed
# ===========================================================================
foreach kind {create create_window} {
    lassign [run_child close_$kind [list UDF_MODE close UDF_KIND $kind]] rc body
    check "C1-$kind the window whose undo directory failed closes and xschem leaves cleanly" \
        [list closed=[val $body closed] clean=[clean $rc $body]] {closed=1 clean=1}
    check "C2-$kind the user is told once, and told what brings undo on disk back" \
        [list told=[told $body] cure=[regexp {Options > Undo buffer on Disk} $body]] {told=1 cure=1}
}

# ===========================================================================
# E -- that window keeps working: undo, redo, the next edits
# ===========================================================================
lassign [run_child firstedit {UDF_MODE firstedit}] rc body
check "E0 the very edit that met the bad directory can be undone" [val $body first_edit] {1 0}

lassign [run_child edit {UDF_MODE edit}] rc body
check "E1 undo and redo work in the window whose directory failed" [val $body undo_redo] {2 1 2}
check "E2 the edits that follow can be undone" [val $body next_edits] {5 4}
check "E3 the status bar says where undo is kept and what tries the disk again" \
    [string match {*kept in memory*Undo buffer on Disk*} [val $body status]] 1
check "E4 told once, however many edits follow" [told $body] 1
check "E5 the main window still gets its undo directory on disk" [val $body main_dirs] 1
if {$gui} {
    check "E6 the Options box of that window says memory, the main window's still says disk" \
        [list [val $body box_failed] [val $body box_main]] {memory disk}
} else {
    puts "skip: E6 the Options box follows the window -- the per-window Tcl variables need a\
          display; it runs on the display arm"
}
check "E7 that process leaves cleanly" [clean $rc $body] 1
if {$gui} {
    check "E8 the CIW is told too, once: the status bar loses its line at the next click, the CIW keeps it" \
        [val $body ciw] 1
} else {
    puts "skip: E8 the CIW gets the sentence -- the CIW needs a display; it runs on the display arm"
}

# ===========================================================================
# D -- the other doors of issue 1706 to the same NULL
# ===========================================================================
lassign [run_child setnoundo {UDF_MODE setnoundo}] rc body
check "D1 `xschem set no_undo 0` and an edit in the failed window: undo and redo answer, clean exit" \
    [list [val $body door1] clean=[clean $rc $body]] {{2 1 2} clean=1}

# a two-level design: the top sheet holds one block and five devices, the block three
set lib [file join $tmp lib]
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
for {set i 1} {$i <= 3} {incr i} { append s "C {up.sym} [expr {$i*100}] 0 0 0 {name=MS$i model=nch}\n" }
wr [file join $lib usmall.sch] $s
set s "${hdr}C {usmall.sym} 0 0 0 0 {name=xsm}\n"
for {set i 1} {$i <= 5} {incr i} { append s "C {up.sym} [expr {$i*100}] 200 0 0 {name=MT$i model=nch}\n" }
wr [file join $lib utop.sch] $s

# The top sheet has six instances on disk and a seventh, unsaved, made with undo switched off
# (which must not make an undo directory: nodir). After the walk the seventh is still there
# and the netlist names a device of the sub-sheet.
foreach {row nl when what} {
    D2a verilog before {a Verilog netlist of a context whose directory failed before}
    D2b verilog during {a Verilog netlist whose own push meets the bad directory}
    D2c spice   during {a SPICE netlist whose own push meets the bad directory}
} {
    lassign [run_child netlist_${nl}_$when \
                 [list UDF_MODE netlist UDF_NL $nl UDF_WHEN $when UDF_LIB $lib]] rc body
    check "$row $what: the unsaved top sheet is still in the window, the netlist holds the sub-sheet, clean exit" \
        [list [val $body door2] files=[atleast1 [val $body door2_file]] \
              sub=[atleast1 [val $body door2_sub]] nodir=[val $body door2_nodir] clean=[clean $rc $body]] \
        {{7 7} files=1 sub=1 nodir=0 clean=1}
}

lassign [run_child undotype {UDF_MODE undotype}] rc body
check "D3 `xschem undo_type memory` in the failed window: alive, undo and redo answer, clean exit" \
    [list alive=[val $body door3_alive] [val $body door3_undo] clean=[clean $rc $body]] \
    {alive=1 {2 1 2} clean=1}
check "D3r `xschem undo_type disk` once the directory is fine gives that window a directory" \
    [val $body door3_retry] 1

lassign [run_child diskmem {UDF_MODE diskmem}] rc body
check "D6 the failed window back on the disk engine with nothing pushed: undo, redo and `xschem undo_type memory` answer, the next edit can be undone, clean exit" \
    [list [val $body diskmem_alive] [val $body diskmem_undo] clean=[clean $rc $body]] \
    {{engine=1 wires=1} {3 2} clean=1}

# With a display the Tcl variable `undo_type` is the window's own and a new context reads it
# (alloc_xschem_data() in src/xinit.c), so a window opened from the failed one starts on
# memory undo and the message has to say so. Without a display the variable is one global
# that undo_dir_failed() leaves alone, and the new window is on disk.
lassign [run_child inherit {UDF_MODE inherit}] rc body
set said [regexp {this window, and every window or tab opened from it, keeps its undo in memory} $body]
if {$gui} {
    check "W1 a window opened from the failed one is on memory undo too, and the user was told so" \
        [list [val $body inherit] [val $body inherit_undo] said=$said told=[told $body] clean=[clean $rc $body]] \
        {{engine=1 box=memory dirs=0} {2 1} said=1 told=1 clean=1}
} else {
    check "W1 without a display a window opened from the failed one is on disk, and the message claims no more than `this window`" \
        [list [val $body inherit] [val $body inherit_undo] said=$said told=[told $body] clean=[clean $rc $body]] \
        {{engine=0 box=disk dirs=1} {2 1} said=0 told=1 clean=1}
}

# ps_draw() in src/psprint.c opens the temporary file of a print with open_tmpfile().
# hier_psprint() calls it once for the prolog, once per page and once for the trailer.
lassign [run_child hierps [list UDF_MODE hierps UDF_LIB $lib]] rc body
check "F1 a hierarchical print whose temporary file cannot be made: said so, nothing printed, the unsaved top sheet kept, and it prints once the directory is fine" \
    [list [val $body hierps] retry=[val $body hierps_retry] \
          said=[atleast1 [regexp -all {can not create tmpfile} $body]] clean=[clean $rc $body]] \
    {{7 7 out=0} {retry=7 out=1} said=1 clean=1}
lassign [run_child printps {UDF_MODE printps}] rc body
check "F2 a one-page print whose temporary file cannot be made: said so, no conversion of a file never made, and it prints once the directory is fine" \
    [list [val $body printps] retry=[val $body printps_retry] \
          said=[atleast1 [regexp -all {can not create tmpfile} $body]] \
          convert=[regexp {convert_to_pdf} $body] clean=[clean $rc $body]] \
    {out=0 retry=out=1 said=1 convert=0 clean=1}

# move_objects() and copy_objects() call the disk pop_undo() by name when a move that
# connected two pins by touching is aborted, whatever engine the window uses. Two resistors
# stacked pin on pin, the lower one picked up with `kissing` and put down again by abort.
foreach {row how what} {
    D5a choice   {a window on memory undo by the user's choice}
    D5b fallback {a window on memory undo because its directory failed}
} {
    lassign [run_child kiss_$how [list UDF_MODE kissabort UDF_HOW $how]] rc body
    check "$row an aborted move that had connected two pins, in $what: the stub wire is gone, clean exit" \
        [list [val $body door5] clean=[clean $rc $body]] {{1 0 2} clean=1}
}

# sig_handler(): the process is told to stop from outside while its window has no directory
foreach {row failed what} {
    D4a 0 {a window that never pushed}
    D4b 1 {a window whose directory failed}
} {
    set tag sig$failed
    set d [file join $tmp $tag]
    set cmd [child_cmd $tag [list UDF_MODE sigterm UDF_FAIL $failed]]
    exec sh -c "$cmd > $d/log 2>&1 < /dev/null ; echo \$? > $d/rc" &
    set got {the child never said it was ready}
    if {[wait_files [list [file join $d ready]] 60000 "$row's child to be ready"]} {
        set cpid [string trim [slurp [file join $d ready]]]
        catch {exec kill -TERM $cpid}
        if {[wait_files [list [file join $d rc]] 30000 "$row's child to leave"]} {
            set body [slurp [file join $d log]]
            set got [list died_by_signal=[regexp {FATAL: signal 15} $body] \
                          null=[regexp {\(null\)} $body] \
                          emergency_dirs=[llength [glob -nocomplain -directory [file join $d tmp] \
                                                       xschem_emergencysave_*]]]
        } else {
            set got {the child did not leave after SIGTERM}
        }
    }
    check "$row SIGTERM to $what: no NULL reaches rename(), no empty emergency directory" \
        $got {died_by_signal=1 null=0 emergency_dirs=0}
}

# ===========================================================================
# N -- the names
# ===========================================================================
# Six processes started together, each with a temporary directory of its own first (so the
# first name each draws for an undo directory sits at the same place of its sequence), then
# all in ONE shared directory: process 0 takes eight names there and keeps them, and only
# then do the others ask for one. With one seed for all of them the others find every name
# they try already taken.
set shared [file join $tmp shared]
file mkdir $shared
set nproc 6
# start just after the clock's second has turned, so the six read the same second
while {[clock milliseconds] % 1000 > 200} { after 5 }
set rcs {}
for {set i 0} {$i < $nproc} {incr i} {
    set d [file join $tmp m$i]
    set role [expr {$i == 0 ? {occupier} : {waiter}}]
    set cmd [child_cmd m$i [list UDF_MODE multi UDF_ROLE $role UDF_SHARED $shared]]
    exec sh -c "$cmd > $d/log 2>&1 < /dev/null ; echo \$? > $d/rc" &
    lappend rcs [file join $d rc]
}
wait_files $rcs 150000 "the $nproc processes started together"
set own {} ; set got_dir {} ; set held {}
for {set i 0} {$i < $nproc} {incr i} {
    set d [file join $tmp m$i]
    set body [slurp [file join $d log]]
    set rc [string trim [slurp [file join $d rc]]]
    lappend own [val $body own]
    if {$i == 0} {
        set held [val $body held]
    } else {
        lappend got_dir [expr {[val $body shared_pushed] eq {1} && $rc eq {0}
                               && ![regexp {create_tmpdir\(\): failed to create} $body]}]
    }
}
check "N1 $nproc processes started together draw $nproc different undo directory names" \
    [list reported=[llength [lsearch -all -glob $own xschem_undo_*]] \
          different=[llength [lsort -unique $own]]] [list reported=$nproc different=$nproc]
set letters {}
foreach n $held { append letters [string range $n [string length xschem_undo_] end] }
check "N2 the names one process draws use letters beyond the first seven of the alphabet" \
    [list names=[llength $held] beyond=[regexp {[^a-g]} $letters]] {names=8 beyond=1}
check "N3 every process started together gets a directory where one already holds eight names" \
    [list held=[llength $held] got=$got_dir] [list held=8 got=[lrepeat [expr {$nproc - 1}] 1]]

} bigerr]} { puts "UNEXPECTED ERROR: $bigerr"; puts $::errorInfo; incr fail }

# Only the success path claims completion, and RESULT: is the last line.
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
