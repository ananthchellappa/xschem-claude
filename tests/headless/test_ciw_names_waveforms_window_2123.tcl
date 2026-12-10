# Issue 2123 (item G of the eleventh round, part 2; the card `name-it`): THE COMMAND
# WINDOW'S LINE `window N activated:` NAMES THE WAVEFORMS WINDOW AS ITS TITLE DOES.
#
# What a designer saw: after a run, the last lines of the Command window held
# `window 5 activated: untitled.sch`. That window is the Waveforms window: an editor
# window with a sheet of no name, so the line named a sheet nobody made
# (notify_window_active, src/ciw.tcl, filled the name in from the sheet). Now the line
# asks the viewer's own record of its canvas (wviewer::token_for_canvas) and says the
# window's title (wviewer::title_for), at every door that activates the window.
#
#   N1   both arms: a sheet's window and a named window are said as before
#   V0   the Waveforms window is made: its first line says its title
#   V1   the Waveforms window gets the keyboard: the line says its title
#   V2   back on the sheet: the line names the sheet, as before
#   V3   a run from the run key to its end and its plot: no line of the Command window
#        names `untitled.sch`
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_ciw_names_waveforms_window_2123
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
catch {test_sim_registry_isolate}
set ::T_SCRATCH ciwnames2123
source [file join $here run_doors_fixture_2122.tcl]

if {[catch {

## every line the Command window is told, noted and passed on
set ::T_ECHO {}
rename ::ciw_echo ::t_real_ciw_echo
proc ::ciw_echo {line {tag {}}} { lappend ::T_ECHO $line ; catch {::t_real_ciw_echo $line $tag} ; return }
proc t_acts {} {
  set o {}
  foreach l $::T_ECHO { if {[string match {window * activated: *} $l]} { lappend o $l } }
  return $o
}

## ── N1: what is not a Waveforms window is said as before (both arms) ──────────────
unset -nocomplain ::last_active_window
set ::T_ECHO {}
notify_window_active 77
notify_window_active 78 {Library Manager}
notify_window_active 78 {Library Manager}
check "N1 a window that holds a sheet is named by the sheet, a window that gives its name\
 by that name, and a window that is active already says no second line (as before)" \
  [t_acts] [list "window 77 activated: bench.sch" "window 78 activated: Library Manager"]

if {!$HAVEX} {
  puts "skip: V0 V1 V2 V3 the Waveforms window's line in the Command window (no DISPLAY)"
} else {
t_windows
## ── V0: the Waveforms window is made (Session > Load State, the first plot) ───────
t_sheet_front
t_settle 200
set ::T_ECHO {}
catch {wviewer::open $gkey} ; update
t_until {expr {[t_viewer] ne {} && [winfo ismapped [t_viewer]]}} 15000
t_settle 600
set vtop [t_viewer]
set vcv [t_viewer_cv]
if {$vtop eq {} || $vcv eq {}} { error "fixture: no Waveforms window ($vtop / $vcv)" }
set TITLE [wm title $vtop]
set v0 [t_acts]
puts "say: V0 the lines said while the Waveforms window was made: $v0 (its title is {$TITLE}; the record of its session is there: [info exists ::wviewer::making])"
check "V0 the Waveforms window is made: the Command window says one line for it, with the\
 window's title, and no line names `untitled.sch`; the note of the window being made is\
 gone (lines for the new window that say its title; lines that name untitled.sch; the\
 note still there)" \
  [list [llength [lsearch -all -glob $v0 "window * activated: $TITLE"]] \
        [llength [lsearch -all -glob $v0 {*untitled.sch*}]] [info exists ::wviewer::making]] {1 0 0}

## ── V1: the Waveforms window gets the keyboard ────────────────────────────────────
t_sheet_front
t_settle 200
set ::T_ECHO {}
raise $vtop ; update
catch {event generate $vcv <Motion> -warp 1 -x 80 -y 80} ; update
catch {focus -force $vcv} ; update
t_until {expr {[llength [t_acts]] > 0}} 6000
set v1 [t_acts]
set vn {} ; catch {set vn [xschem get window_number]}
puts "say: V1 the Waveforms window's title is {$TITLE}; the lines said when it got the keyboard: $v1; the editor is on {[xschem get current_win_path]} (the Waveforms window's canvas is $vcv)"
check "V1 the Waveforms window gets the keyboard: the Command window's line of that\
 activation says the window's own title, `$TITLE`, and no line names `untitled.sch`\
 (the line; lines that name untitled.sch)" \
  [list [lindex $v1 end] [llength [lsearch -all -glob $v1 {*untitled.sch*}]]] \
  [list "window $vn activated: $TITLE" 0]

## ── V2: back on the sheet ─────────────────────────────────────────────────────────
set ::T_ECHO {}
t_sheet_front
t_until {expr {[llength [t_acts]] > 0}} 6000
set v2 [t_acts]
check "V2 the sheet gets the keyboard again: its line names the sheet, as before" \
  [string match {window * activated: bench.sch} [lindex $v2 end]] 1

## ── V3: a run to its end and its plot (the card's road) ───────────────────────────
set ::T_ECHO {}
catch {xschem new_schematic switch $cv}
t_hold
t_callkey $cv ; update
set live [t_until {t_running} 30000]
set ended [t_release]
t_until {expr {[info exists ::ase::ui::kbdback] && $::ase::ui::kbdback}} 3000
t_settle 2200
set v3 [t_acts]
puts "say: V3 the activation lines of a run and its plot: $v3"
check "V3 a run from the run key to its end and its plot: the run started and ended, and\
 no line of the Command window names `untitled.sch` (the run started; it ended; lines\
 that name untitled.sch; background errors)" \
  [list $live $ended [llength [lsearch -all -glob $::T_ECHO {*untitled.sch*}]] [llength $::BG]] {1 1 0 0}
}
} err]} {
  puts "FATAL-ERR: $err"
  catch {puts $::errorInfo}
  incr fail
}
catch {file delete $SLOWRUN}
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
  exit 0
}
puts "RESULT: $fail FAILED ($npass passed)"
exit 1
