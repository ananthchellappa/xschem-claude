# Integration smoke for CIW puts-capture (src/ciw.tcl ciw_capture_puts + ciw_exec scoping).
# Spec: doc/claude/specs/ciw_puts_capture.md. Needs a display and the session log (the Command
# window is made only in a session that has both):
#   tests/headless/run_suites.sh --logdir test_ciw_puts_capture
# REGISTERED IN `dcases` ALONE (issue 2275). Until then the check was in no list: without a
# display it died at its first Tk command, on a display without the session log it stopped
# at a line that begins with a word the regression counts as a failure, and with both its
# last line was no verdict a launcher or the regression reads. It now says which arm it
# needs (arm_need), counts its checks and ends with the completion line.
source [file join [file dirname [info script]] scratch.tcl]
source [file join [file dirname [info script]] arm_need.tcl]
arm_need test_ciw_puts_capture {display log}
update idletasks

proc check {name ok} {
  puts "[expr {$ok ? {ok:  } : {FAIL:}}] $name"
  if {!$ok} {incr ::fails} else {incr ::npass}
}
set ::fails 0
set ::npass 0

## a display and a log asked for, and still no Command window: a red row, and the end
## (every row below types into it)
check "PC0 the Command window's entry is there (a display and the session log)" [winfo exists .ciw.c.e]
if {![winfo exists .ciw.c.e]} {
  puts "RESULT: $::fails FAILED ($::npass passed)"
  exit 1
}

## what `::puts` is: `c` for a command with no Tcl body, else its body (read before the first line is run)
proc pc_puts_is {} { if {[catch {info body ::puts} b]} { return c } ; return $b }
set pc_puts0 [pc_puts_is]
## ...and whether Tcl's OWN `puts` is the command at the bottom: 1 when the command under the
## watchdog's wrapper (`::__wd_real_puts`, tests/headless/scratch.tcl) has no Tcl body, 0 when
## it is somebody's proc. Without the wrapper the same is asked of `::puts` itself. A capture
## that stood BEFORE this suite's first line is under the wrapper and reads 0 here, where a
## comparison of before and after reads "the same" (issue 2275, the repair pass).
proc pc_puts_bottom_is_tcls {} {
  if {[llength [info commands ::__wd_real_puts]]} { return [catch {info body ::__wd_real_puts}] }
  return [catch {info body ::puts}]
}
set pc_bottom0 [pc_puts_bottom_is_tcls]
## ...and whether `::puts` ITSELF was, at this first read, the watchdog's own wrapper (its body
## calls `::__wd_real_puts`) or, without the wrapper, Tcl's own command. A capture that stood
## OVER the wrapper before this line is "the command of before" for the second leg and leaves
## the bottom Tcl's own for the third: only this reads it (issue 2275, the last pass).
set pc_top0 [expr {[llength [info commands ::__wd_real_puts]] ? [string first ::__wd_real_puts $pc_puts0] >= 0 : $pc_puts0 eq {c}}]

# run a command exactly as if typed + Enter
proc run_cmd {s} {.ciw.c.e delete 1.0 end; .ciw.c.e insert end $s; ciw_exec}
proc clear_log {} {.ciw.l.t configure -state normal; .ciw.l.t delete 1.0 end; .ciw.l.t configure -state disabled}
proc log_lines {} {return [split [string trimright [.ciw.l.t get 1.0 end] \n] \n]}
proc count_line {s} {return [llength [lsearch -all -exact [log_lines] $s]]}
proc log_text {} {return [.ciw.l.t get 1.0 end]}

# PC1 -- puts STRING -> stdout -> log pane, exactly once (no double echo from the result path)
clear_log; run_cmd "puts hello"
check "PC1 'puts hello' shows 'hello'"        [expr {[count_line hello] == 1}]

# PC2 -- explicit stdout channel
clear_log; run_cmd "puts stdout world"
check "PC2 'puts stdout world' shows 'world'" [expr {[count_line world] == 1}]

# PC3 -- stderr -> log pane, carrying the red 'error' tag. NB: the echoed command line
# "> puts stderr oops" also contains 'oops' (tag 'input'); locate the STANDALONE captured line
# (whole line == "oops") and check ITS tag, not the first substring match.
clear_log; run_cmd "puts stderr oops"
set li [lsearch -exact [log_lines] oops]
set idx "[expr {$li + 1}].0"
check "PC3 'puts stderr oops' shows 'oops'"   [expr {$li >= 0}]
check "PC3 'oops' carries the error tag"      [expr {$li >= 0 && [lsearch -exact [.ciw.l.t tag names $idx] error] >= 0}]

# PC4 -- -nonewline accepted + ignored (line still appears)
clear_log; run_cmd "puts -nonewline nonl"
check "PC4 '-nonewline' still shows 'nonl'"   [expr {[count_line nonl] == 1}]

# PC5 -- a real (file) channel is delegated to the real puts, NOT captured
## the file is the suite's own, in its scratch folder (it stood in /tmp, which every session shares)
set pc_dir [test_scratch ciw_puts_capture]
set tmp [file join $pc_dir ciw_pc_[pid].txt]
## the one file is removed only by its own name under the suite's scratch folder (a name that is
## empty or leads elsewhere is refused)
proc pc_rm {f} {
  if {$f eq {} || $::pc_dir eq {} || [file tail $f] ne "ciw_pc_[pid].txt"
      || [file normalize $f] ne [file join [file normalize $::pc_dir] [file tail $f]] || ![file isfile $f]} { return 0 }
  file delete $f
  return 1
}
pc_rm $tmp
clear_log
run_cmd "set ch \[open $tmp w]; puts \$ch filedata; close \$ch"
set ondisk {}
if {![catch {open $tmp r} fh]} {set ondisk [string trim [read $fh]]; close $fh}
check "PC5 file channel write reached the file" [expr {$ondisk eq "filedata"}]
# NB: the echoed command line contains the literal word 'filedata'; the test is that it was NOT
# captured as its OWN log line (which is what a wrongly-hijacked file-channel puts would produce).
check "PC5 file write NOT echoed to the CIW"     [expr {[count_line filedata] == 0}]
pc_rm $tmp

# PC6 -- capture is fully torn down after the command (scoped, not global)
check "PC6 ::ciw_saved_puts gone after exec"  [expr {[llength [info commands ::ciw_saved_puts]] == 0}]
## `::puts` is again the command it was BEFORE the Command window ran a line. In a plain
## session that is Tcl's own command; in this suite it is the watchdog's wrapper
## (tests/headless/scratch.tcl), which the capture must hand back like any other: what the
## row reads is that the capture's own proc is gone and the command of before is back.
check "PC6 ::puts is the command it was before a line was run (the capture's own proc is gone)" \
  [expr {[pc_puts_is] eq $pc_puts0}]
## ...and the command of before is not a capture either: under the suite's own wrapper stands
## Tcl's own `puts`, before the first typed line and after the lines above (the claim the row
## made before issue 2275: "`::puts` is the real (C) command")
check "PC6 under the suite's wrapper `puts` is Tcl's own command, before the first typed line and after,\
       and no capture stood over the wrapper at the suite's first read (no capture stood before, none\
       stands now: {over-the-wrapper-clean before after} = [list $pc_top0 $pc_bottom0 [pc_puts_bottom_is_tcls]])" \
  [expr {$pc_top0 == 1 && $pc_bottom0 == 1 && [pc_puts_bottom_is_tcls] == 1}]

# PC7 -- puts still returns "" so the result-echo path adds nothing extra (covered by PC1 count==1)
clear_log; run_cmd "puts again"
check "PC7 no double echo ('again' once)"     [expr {[count_line again] == 1}]

puts "----"
## this line stays as it was: tests/headless/full_audit.sh passes this suite on it by name
puts "[expr {$::fails ? "FAIL" : "PASS"}]: ciw puts-capture ($::fails failure(s))"
## the completion line the regression reads (`banner_complete`, tests/banner_rule.tcl)
if {$::fails == 0} { puts "OVERALL: ok ($::npass checks)" }
puts [expr {$::fails == 0 ? "RESULT: ALL PASS ($::npass checks)" : "RESULT: $::fails FAILED ($::npass passed)"}]
flush stdout
exit [expr {$::fails ? 1 : 0}]
