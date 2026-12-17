# test_switch_with_no_name_refuses_2314.tcl -- issue 2314: `xschem switch` with no name, or
# with an empty one, refuses with a sentence, as `xschem new_schematic switch` does.
#
# Issue 2232 made `xschem new_schematic switch` with no name (or an empty one) answer an error
# with one sentence; its short form `xschem switch {}` still answered 1 and said nothing, and
# `xschem switch` alone did the same: one rule with two answers. Both now raise, with the
# same sentence (the `switch` branch of the dispatcher, src/scheduler.c).
#
# The rows run in this xschem, on both arms.
#   O2314-1  `xschem switch` alone: raised, the sentence, nothing moved
#   O2314-2  `xschem switch {}`: the same
#   O2314-3  the two forms say the same after their own name
#   O2314-4  what the short form took before it still takes: a name that is no window's, the
#            window in front, a second place and back, `previous`
#   O2314-5  a refusal with an unsaved wire on the sheet leaves the sheet as it was
#   O2314-6  typed in the Command window: the sentence is said there (the display's)
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set scratch [test_scratch switch_with_no_name_refuses_2314]
catch {test_sim_registry_isolate}

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TB [file join $scratch tb.sch]
wfile $TB "$head\nN 0 0 100 0 {lab=A}"
# where this xschem stands: the place in front, its sheet, its wires, its unsaved mark, the
# number of places beside the first
proc stands {} {
  return [list [xschem get current_win_path] [file tail [xschem get schname]] [xschem get wires] [xschem get modified] [xschem get ntabs]]
}
# a command run: raised or not, and what it answered
proc run {args} { set rc [catch {uplevel #0 $args} e] ; return [list $rc $e] }
set SENT {xschem switch: the name of a tab or window is needed after it (xschem tab_list shows the names). Nothing was changed.}

if {[catch {
  xschem load $TB
  set s0 [stands]
  check "O2314-1 `xschem switch` WITH NO NAME RAISES AND SAYS ONE SENTENCE (it answered 1 and said nothing), and nothing moved (raised and the sentence; where this xschem stands, before and after)" \
    [list [run xschem switch] [list $s0 [stands]]] \
    [list [list 1 $SENT] [list {.drw tb.sch 1 0 0} {.drw tb.sch 1 0 0}]]
  check "O2314-2 `xschem switch {}` (what a script's `switch \$w` hands over when \$w is empty) RAISES WITH THE SAME SENTENCE, and nothing moved (raised and the sentence; where this xschem stands)" \
    [list [run xschem switch {}] [stands]] \
    [list [list 1 $SENT] {.drw tb.sch 1 0 0}]
  set long [lindex [run xschem new_schematic switch] 1]
  set longe [lindex [run xschem new_schematic switch {}] 1]
  check "O2314-3 THE TWO FORMS SAY THE SAME: the sentence of `xschem new_schematic switch` with no name and with an empty one, its own name taken off, is the sentence of the short form with its own name taken off" \
    [list [string map {{xschem new_schematic switch: } {}} $long] [string map {{xschem new_schematic switch: } {}} $longe]] \
    [list [string map {{xschem switch: } {}} $SENT] [string map {{xschem switch: } {}} $SENT]]

  # what the short form took before, it still takes
  set r {}
  lappend r [list no-such [run xschem switch .x7.drw] [xschem get current_win_path]]
  lappend r [list in-front [run xschem switch .drw] [xschem get current_win_path]]
  catch {xschem new_schematic create {} {}} ; catch {update}
  lappend r [list made [xschem get ntabs] [xschem get current_win_path]]
  lappend r [list first [run xschem switch .drw] [xschem get current_win_path]]
  lappend r [list second [run xschem switch .x1.drw] [xschem get current_win_path]]
  lappend r [list refused-there [lindex [run xschem switch] 0] [lindex [run xschem switch {}] 0] [xschem get current_win_path]]
  lappend r [list previous [run xschem switch previous] [xschem get current_win_path]]
  lappend r [list back [run xschem switch .drw] [xschem get current_win_path]]
  check "O2314-4 WHAT THE SHORT FORM TOOK BEFORE IT STILL TAKES, and raises nothing there: a name that is no window's answers 1 and moves nothing; the place in front answers 0; with a second place open, each place by its name answers 0 and comes in front; refused in the second place, that place stays in front; `previous` goes back to the place that was in front before (each: the answer; the place in front)" \
    $r [list {no-such {0 1} .drw} {in-front {0 0} .drw} {made 1 .x1.drw} {first {0 0} .drw} {second {0 0} .x1.drw} {refused-there 1 1 .x1.drw} {previous {0 0} .drw} {back {0 0} .drw}]

  # a refusal leaves an unsaved edit as it was
  xschem wire 0 100 100 100
  set s1 [stands]
  set u [run xschem switch {}]
  check "O2314-5 A REFUSAL LEAVES THE SHEET AS IT WAS: with a wire drawn and not saved, `xschem switch {}` raises and the sheet still holds the wire, unsaved, in the same place in front (raised; where this xschem stands, before and after)" \
    [list [lindex $u 0] $s1 [stands]] [list 1 {.drw tb.sch 2 1 1} {.drw tb.sch 2 1 1}]

  # typed in the Command window (the display's)
  if {![info exists ::has_x] || !$::has_x || [info commands winfo] eq {}} {
    puts "skip: O2314-6 the line typed in the Command window (no display)"
  } else {
    set ::said {}
    catch {rename ::ciw_echo ::ciw_echo_2314}
    proc ::ciw_echo {args} { lappend ::said $args ; catch {::ciw_echo_2314 {*}$args} ; return }
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set pipe0 $::cli_opt_pipe ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end {xschem switch}
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
    update
    set ::cli_opt_pipe $pipe0
    catch {rename ::ciw_echo {} ; rename ::ciw_echo_2314 ::ciw_echo}
    set k [lsearch -exact $::said [list {> xschem switch} input]]
    check "O2314-6 TYPED IN THE COMMAND WINDOW, `xschem switch` is answered with the sentence there, as an error (what the Command window was told from the typed line on: each text with its kind)" \
      [expr {$k < 0 ? $::said : [lrange $::said $k end]}] [list [list {> xschem switch} input] [list $SENT error]]
  }
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# this xschem is put away: nothing unsaved, the second place closed, the first in front
foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { catch { xschem new_schematic switch $w ; xschem new_schematic destroy $w } } }
catch { xschem new_schematic switch .drw }
catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
