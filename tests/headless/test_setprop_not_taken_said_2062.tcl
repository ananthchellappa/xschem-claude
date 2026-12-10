# test_setprop_not_taken_said_2062.tcl -- issue 2062 (doc/claude/issues/2062-*.md):
#
#   A TYPED `xschem setprop instance` WHOSE VALUE IS NOT TAKEN SAYS SO. A sky130 resistor's
#   count `ns` is kept a whole number by the resistors' rule (devlim, loaded with the
#   resistors' procedures at the first netlist of the session). Once the rule is loaded, a
#   value that is no number (`3}`, a word) was put back to what the token held: the command
#   answered the instance's name, pushed an undo step that changed nothing, and a script
#   could not tell. It now raises one sentence and leaves the sheet, its modified mark and
#   the undo list as they were. A value that is taken, or corrected to another value, is
#   answered as before.
#
#   B*  before the rule is loaded: the value is taken, as before
#   N*  after the first netlist: the refusal, its sentence, what is left untouched
#   K*  the neighbours, as before: a good count, a count that is corrected, another token,
#       a device with no rule
#   C*  typed in the Command window (a display): the line under the typed one, and the
#       session log
#   S*  a script, and a session log given again: each stops at the line
#
# Rows read the instance's attribute after the command, the answer, and what `u` takes back.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R10-M-fix.md.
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
proc pcall {args} { if {[catch {uplevel #0 $args} r]} { return "raised: $r" } ; return $r }

set no_recent_files 1
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set scratch [test_scratch setprop_2062]
set repo [file normalize [file join [file dirname [info script]] .. ..]]

# THE FIXTURE: a library of its own with one bench of two sky130 resistors and a plain one.
# Nothing of it is ever saved by a row.
set fp [open [file join $scratch library.defs] w]
puts $fp "DEFINE alib [file join $scratch alib]"
puts $fp "DEFINE sky130_fd_pr [file join $repo sky130A xschem_libs sky130_fd_pr]"
puts $fp "DEFINE devices [file join $repo xschem_library devices]"
close $fp
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set RES "C {sky130_fd_pr/res_high_po_0p35} %d 0 0 0 {name=%s\nL=0.35\nmodel=res_high_po_0p35\nspiceprefix=X\nmult=1 ns=%s}"
file mkdir [file join $scratch alib bench schematic]
set bench [file join $scratch alib bench schematic bench.sch]
set fp [open $bench w]
puts $fp "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}\n[format $RES 0 RS1 2]\n[format $RES 300 RD2 2]\nC {devices/res.sym} 600 0 0 0 {name=R9 value=1k}"
close $fp
set have_res [file exists [file join $repo sky130A xschem_libs sky130_fd_pr res_high_po_0p35 symbol res_high_po_0p35.sym]]

# what the Command window is told (a display) and what the rule says
set ::told {}
if {[llength [info commands ::ciw_echo]]} {
    rename ::ciw_echo ::s2062_real_echo
    proc ::ciw_echo {line {tag {}}} { lappend ::told [list $tag $line] ; catch {::s2062_real_echo $line $tag} ; return }
}
proc ns {inst} { return [pcall xschem getprop instance $inst ns] }
# a typed command: {raised-or-not answer}
proc typed {args} { set rc [catch {uplevel #0 $args} r] ; return [list $rc $r] }
# what a command that did its work answers: the instance's name; with the session log on
# (--logdir) it answers nothing, before this issue and after it (older, not this issue's)
set LOGON 0 ; catch {set LOGON [expr {[xschem get actionlog_filename] ne {}}]}
proc done {name} { return [list 0 [expr {$::LOGON ? {} : $name}]] }

set SAY_BRACE "xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=3\} must be a whole number from 1 to 1000. ns is still 2 and nothing was changed"
set SAY_WORD  "xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=abc must be a whole number from 1 to 1000. ns is still 2 and nothing was changed"

if {!$have_res} {
    puts "skip: B1-S1 the sky130 resistor symbols are not in this tree"
} else {
pcall xschem load $bench

# ---- B: before the first netlist the rule is not loaded ------------------------------------
group B {
    check "B0 the fixture: two sky130 resistors with ns=2, and the resistors' rule is not loaded yet" \
        [list [ns RS1] [ns RD2] [lsearch -exact $::devlim::providers sky130_res_limits]] {2 2 -1}
    set r [typed xschem setprop instance RD2 ns "3\}"]
    check "B1 before the first netlist a value with a stray brace is taken, and the command answers the instance's name (as before)" \
        [list $r [ns RD2]] [list [done RD2] "3\}"]
    pcall xschem undo
    check "B1b and one `u` takes it back" [ns RD2] 2
}

# ---- N: after the first netlist -------------------------------------------------------------
group N {
    set ::netlist_dir [file join $scratch nl] ; file mkdir $::netlist_dir
    pcall xschem set netlist_name b.spice
    pcall xschem netlist
    check "N0 the first netlist loads the resistors' rule" \
        [expr {[lsearch -exact $::devlim::providers sky130_res_limits] >= 0 || [llength [info commands ::sky130_limits::spec]] > 0}] 1
    # an edit that is taken first: the step `u` must take back after the refusal
    set r4 [typed xschem setprop instance RD2 ns 4]
    set m0 [pcall xschem get modified]
    set ::told {} ; set ::devlim::last {}
    set r [typed xschem setprop instance RD2 ns "3\}"]
    check "N1 after it, `xschem setprop instance RD2 ns 3\}` raises one sentence that names the instance, the value, the rule and what the attribute still holds" \
        [list $r4 $r] [list [done RD2] [list 1 [string map {{still 2} {still 4}} $SAY_BRACE]]]
    check "N1b the attribute is as it was, the sheet's modified mark too, and nothing else is said (no warning line)" \
        [list [ns RD2] [pcall xschem get modified] $::told $::devlim::last] [list 4 $m0 {} {}]
    pcall xschem undo
    check "N2 no undo step was made for it: one `u` takes back the edit before (ns 4 -> 2)" [ns RD2] 2
    set r [typed xschem setprop instance RD2 ns abc]
    check "N3 a word is not taken either, with the same sentence" [list $r [ns RD2]] [list [list 1 $SAY_WORD] 2]
    set r [typed xschem setprop -fast instance RD2 ns "3\}"]
    set r2 [typed xschem setprop -fastundo instance RD2 ns "3\}"]
    check "N4 the -fast and -fastundo forms say the same" [list $r $r2 [ns RD2]] [list [list 1 $SAY_BRACE] [list 1 $SAY_BRACE] 2]
    # what Tcl reads as a number and the rule cannot round is no number either
    set m0 [pcall xschem get modified]
    set got {}
    foreach v {inf nan 1e400} { lappend got [typed xschem setprop instance RD2 ns $v] }
    set want {}
    foreach v {inf nan 1e400} { lappend want [list 1 [string map [list "3\}" $v] $SAY_BRACE]] }
    check "N6 inf, nan and a number too large to hold are not taken: the sentence, the attribute and the modified mark as they were" \
        [list $got [ns RD2] [expr {[pcall xschem get modified] eq $m0}]] [list $want 2 1]
    set ::told {}
    set r [typed xschem setprop instance RD2 ns "3\}"]
    set r2 [typed xschem setprop instance RD2 ns "3\}"]
    check "N5 typed twice: said twice, once per command, the same sentence" [list $r $r2] [list [list 1 $SAY_BRACE] [list 1 $SAY_BRACE]]
}

# ---- K: the neighbours, as before -----------------------------------------------------------
group K {
    set ::told {} ; set ::devlim::last {}
    set r [typed xschem setprop instance RD2 ns 5]
    check "K1 a whole number is taken: the answer is the instance's name and nothing is said" \
        [list $r [ns RD2] $::devlim::last] [list [done RD2] 5 {}]
    set r [typed xschem setprop instance RD2 ns 2.5]
    check "K2 a number that is not whole is corrected to another value, with the rule's own sentence and the instance's name as the answer" \
        [list $r [ns RD2] $::devlim::last] \
        [list [done RD2] 3 [list {RD2 (res_high_po_0p35): ns=2.5 must be a whole number from 1 to 1000; ns set to 3}]]
    set r [typed xschem setprop instance RD2 ns 0]
    check "K3 a number below the rule's minimum is corrected to the minimum" [list $r [ns RD2]] [list [done RD2] 1]
    set r [typed xschem setprop instance RD2 ns 1]
    set r2 [typed xschem setprop instance RD2 ns 1]
    check "K4 the value the attribute already holds: taken, the instance's name" [list $r $r2 [ns RD2]] [list [done RD2] [done RD2] 1]
    set r [typed xschem setprop instance RD2 mult "2\}"]
    check "K5 an attribute the rule does not name takes a value with a stray brace" \
        [list $r [pcall xschem getprop instance RD2 mult]] [list [done RD2] "2\}"]
    set r [typed xschem setprop instance R9 value "3\}"]
    check "K6 a device with no rule takes it too" [list $r [pcall xschem getprop instance R9 value]] [list [done R9] "3\}"]
    set r [typed xschem setprop instance RD2 ns]
    check "K7 the attribute taken away (no value given): done, the instance's name" [list $r [ns RD2]] [list [done RD2] {}]
    set m0 [pcall xschem get modified]
    set r [typed xschem setprop instance RD2 ns "3\}"]
    check "K7b an attribute that is not set: a value that is no number is not taken either, and the attribute stays unset (it was given the rule's minimum, 1)" \
        [list $r [ns RD2] [expr {[pcall xschem get modified] eq $m0}]] \
        [list [list 1 "xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=3\} must be a whole number from 1 to 1000. ns is still not set and nothing was changed"] {} 1]
    set r [typed xschem setprop instance RD2 ns inf]
    check "K7c nor is inf there: the attribute stays unset (it was given 1)" \
        [list $r [ns RD2]] \
        [list [list 1 "xschem setprop: the value was not taken. RD2 (res_high_po_0p35): ns=inf must be a whole number from 1 to 1000. ns is still not set and nothing was changed"] {}]
    # a size the limits correct is a number, with or without a unit: corrected as before
    proc ::s2062_sizes {cell model} {
        if {$cell ne {res}} { return {} }
        return [dict create unit u rules [list [list value 1 {} {} {}]]]
    }
    devlim::register ::s2062_sizes
    set ::devlim::last {}
    set r [typed xschem setprop instance R9 value 0.5u]
    check "K9 a size below a rule's minimum, written with its unit: corrected to the minimum with the rule's sentence and answered as before, not refused" \
        [list $r [pcall xschem getprop instance R9 value] [llength $::devlim::last]] [list [done R9] 1u 1]
    set r [typed xschem setprop instance R9 value "abc\}"]
    check "K9b and what is no number there is taken as typed, as before (a size is not a count)" \
        [list $r [pcall xschem getprop instance R9 value]] [list [done R9] "abc\}"]
    set ::devlim::providers [lsearch -all -inline -not -exact $::devlim::providers ::s2062_sizes]
    set r [typed xschem setprop instance NOSUCH ns 3]
    check "K8 an instance that is not there: the command's own error, as before" $r {1 {xschem setprop: instance not found}}
}

# ---- C: typed in the Command window ---------------------------------------------------------
if {$GUI && ![winfo exists .ciw.l.t]} { catch {ciw_create} }
if {$GUI && [winfo exists .ciw.c.e] && [winfo exists .ciw.l.t]} {
    group C {
        pcall xschem setprop instance RD2 ns 2
        set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
        set n0 [expr {$LOG ne {} && [file exists $LOG] ? [file size $LOG] : -1}]
        .ciw.c.e delete 1.0 end
        .ciw.c.e insert end "xschem setprop instance RD2 ns \"3\}\""
        ciw_exec
        update
        if {$n0 >= 0} {
            set fd [open $LOG r] ; seek $fd $n0 ; set added [split [string trimright [read $fd]] \n] ; close $fd
            set live {} ; foreach l $added { if {![string match {#*} $l]} { lappend live $l } }
            check "C2 the session log holds the typed line as a comment (`# failed:`), and no line that a replay would run" \
                [list [lindex $added 0] $live] [list "# failed: xschem setprop instance RD2 ns \"3\}\"" {}]
        } else {
            puts "skip: C2 the session log is read with --logdir"
        }
        set at [.ciw.l.t search -exact -- $SAY_BRACE 1.0]
        set n 0 ; set i 1.0
        while {[set i [.ciw.l.t search -exact -- $SAY_BRACE $i end]] ne {}} { incr n ; set i "$i +1c" }
        # the line under the typed one, and whether a line says the instance's name as an answer
        set typed_at [.ciw.l.t search -exact -- "> xschem setprop instance RD2 ns \"3\}\"" 1.0]
        set under {} ; set answers 0
        if {$typed_at ne {}} {
            set under [.ciw.l.t get "$typed_at +1 lines linestart" "$typed_at +1 lines lineend"]
            foreach l [split [.ciw.l.t get "$typed_at +1 lines linestart" end] \n] { if {[string trim $l] eq {RD2}} { incr answers } }
        }
        check "C1 typed in the Command window: the sentence stands under the typed line, once, in the error colour, and no line says the instance's name as the answer" \
            [list $n [expr {$at ne {} && [lsearch -exact [.ciw.l.t tag names $at] error] >= 0}] $under $answers [ns RD2]] \
            [list 1 1 $SAY_BRACE 0 2]
    }
} else {
    puts "skip: C1 C2 the Command window exists only with a display"
}

# ---- S: a script ----------------------------------------------------------------------------
group S {
    pcall xschem setprop instance RD2 ns 2
    set f [file join $scratch s.tcl]
    set fp [open $f w]
    puts $fp "xschem setprop instance RS1 ns 7\nxschem setprop instance RD2 ns \"3\\\}\"\nxschem setprop instance RS1 ns 9"
    close $fp
    set r [typed source $f]
    check "S1 a script that sets such a value stops at that line with the sentence: the line before is done, the line after is not" \
        [list $r [ns RS1] [ns RD2]] [list [list 1 $SAY_BRACE] 7 2]
    # a session log written before this issue holds such a line as a command (it was answered
    # as done): Tools > `Replay action log...` stops at it and says why
    pcall xschem setprop instance RS1 ns 2
    set ::told {}
    set r [pcall replay_action_log_run $f]
    set stopped {} ; foreach t $::told { if {[string match {# replay STOPPED*} [lindex $t 1]]} { lappend stopped [lindex $t 1] } }
    check "S2 a session log that holds such a line as a command: the replay stops at it and says the sentence; the line before is done, the line after is not" \
        [list $r $stopped [ns RS1] [ns RD2]] [list 0 [list "# replay STOPPED in {$f}: $SAY_BRACE"] 7 2]
}
}

if {[llength [info commands ::s2062_real_echo]]} { rename ::ciw_echo {} ; rename ::s2062_real_echo ::ciw_echo }
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
