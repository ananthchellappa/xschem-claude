# test_replayed_form_line_finds_by_name_2228.tcl -- issue 2228 (item RC): at a replay of the
# session log, the line of an Edit Properties `OK` or `Apply` is applied only to the device it
# means, found by its number or, where the number fails, by the name in its old text.
#
# The form's line is `xschem apply_properties <scope> <number> <new text> <old text> 1 <cell>
# -of <the cell its device had> -at <x> <y>` (the place its device stood at). The number holds
# for one session. THE DEVICE THE LINE MEANS has the name of the old text, is of the cell of
# `-of`, has the old text word for word and stands at `-at`. Under the line's number the name
# and the place are asked (not the cell, not the text: the line is applied as the command
# always applied it); a line whose old text holds no name is asked the cell and the place
# there; then (scope `current` only, a line with both words) all four are asked of the device
# of that name where EXACTLY ONE device of the sheet has it. Where no device is proven the
# line changes nothing and the replay stops with one sentence. A line that says neither `-of`
# nor `-at` (a log written before) is read as before the issue (issue 2168's stops, no lookup
# by name).
#
#   N   every arm: the door (replay_action_log_run) with lines whose number fails: found by
#       name (N1 to N3, N9); the stops (N4 a name on no device, N5 a name on two, N6 one device
#       of that name with another text, or of another cell with the same text, N6c a line that
#       says neither word, N7 the device under the number has the line's NEW name while
#       another has the old); a script's call and the form's are answered as ever (N8); the
#       usage sentence (N10); the words read in any order (N11, N12); the lookup by name
#       needs both `-of` and `-at` (N13).
#   B   every arm: THE NUMBER FITS A DEVICE OF THE LINE'S NAME. UNDER THE LINE'S NUMBER THE
#       NAME AND THE PLACE DECIDE; the cell and the text are not asked: a capacitor of that
#       name at the line's place takes the value and keeps its cell (B1, ruled); the same
#       line a second time (B4), a rename's line met again (B5), two lines on one device
#       given again (B7), the session's log on the sheet the session saved (B8, two xschem),
#       a value changed by hand since (B9), a log whose later line gave the device another
#       cell, given again (B10), are applied and the replay goes on. A twin at another place
#       under the number is not written (B2, B6, T2); with two of the name the one under the
#       number that is proven is the line's (B3).
#   G   every arm: a line whose old text holds NO NAME is asked the cell and the place of the
#       device under its number and is never looked up by name (G1; its sentence G1b).
#   H   every arm: a line cut short behind `-of` or `-at` changes nothing and says one
#       sentence, at the door and typed (H1).
#   M   every arm: the place: a device moved by a line of the same replay is found where the
#       replay put it (M1), not without that line (M2); a place that is no whole number is
#       found by its sixteen digits (M3), a rounded one is another place (M4); the place is
#       compared as numbers with an allowance, and a grid step off is another place (M5).
#   J   on a display: every sentence of this stop has at most 300 characters (J1).
#   S   every arm: lines of scope `selected` and `all` are not looked up by name (S1 to S5);
#       where their number fits they are applied as before (S6).
#   T   every arm: THE SESSION COPIES A DEVICE AND VALUES THE COPY; a second xschem replays
#       the log on the sheet as it was (T1: the session's end), on a sheet that gained a
#       device of the copy's name under the copy's number (T2) and under another number (T3):
#       the designer's own device is not written, the replay stops. Each child under `timeout 60`.
#   P   every arm: A SECOND XSCHEM that was not started the same way: the session gave its
#       devices other numbers (it loaded the sheet twice); a fresh xschem replays its lines
#       and its sheet, read there, is the session's end. Each child under `timeout 60`.
#   F   on a display with the session log on: THE FORM. The line `OK` writes, read from the
#       log's file, names the cell at its eighth word, then `-of` and `-at`; given to the door
#       after the sheet was loaded anew (every number is new), it sets the value.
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
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set ::autosave_backup 0
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch replayed_form_line_by_name_2228]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder: tb with two resistors and a capacitor
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}
C {devices/res} 300 0 0 0 {name=R2 value=1k}
C {devices/lab_pin} 300 -30 0 0 {name=l3 lab=B}
C {devices/lab_pin} 300 30 0 0 {name=l4 lab=0}
C {devices/capa} 500 0 0 0 {name=C1 value=1p}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set TB [file join $scratch tb.sch]
set LINES [file join $scratch lines.log]

proc fresh {{text {}}} {
  catch {if {[winfo exists .dialog]} { catch {slickprop::cancel} ; catch {destroy .dialog} }}
  xschem set_modify 0
  xschem clear force
  wfile $::TB [expr {$text eq {} ? $::TBTEXT : $text}]
  xschem load $::TB
  xschem unselect_all
  set ::no_change_attrs 0
  set ::symbol {}
}
# every device of the sheet whose name starts with R or C: name, value, cell; in the file's order
proc sheet {} {
  set o {} ; set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    set nm [xschem getprop instance $i name]
    if {![string match {[RC]*} $nm]} continue
    lappend o [list $nm [xschem getprop instance $i value] [xschem getprop instance $i cell::name]]
  }
  return $o
}
set SHEET0 {{R1 1k devices/res} {R2 1k devices/res} {C1 1p devices/capa}}
proc id {nm} { return [xschem instance_id $nm] }
if {$GUI} { catch {ciw_create} }
# a file of lines given to the door: {what the door answered, what it said}
proc door {lines} {
  wfile $::LINES [join $lines \n]
  if {$::GUI && [winfo exists .ciw.l.t]} { set c0 [.ciw.l.t index end-1c] }
  set r [replay_action_log_run $::LINES]
  set said {}
  if {$::GUI && [winfo exists .ciw.l.t]} {
    foreach l [split [.ciw.l.t get $c0 end-1c] \n] { if {[string match {# replay*} $l]} { lappend said $l ; if {[string match {# replay STOPPED*} $l]} { lappend ::SENT $l } } }
  }
  return [list $r $said]
}
set TAIL "The numbers are those of the session that wrote the log: replay it in an xschem started the same way"
set TAIL2 "; the line changed nothing and the replay stopped: start from the sheet the session began with, or make this edit by hand"
set ::SENT {}   ;# every sentence the door said at a stop (row J1: none is longer than 300 characters)
set NO 999999   ;# a number that is no instance of the sheet
# the form's line: scope, number, new text, old text, the cell after, the cell before, the place
proc fl {scope num new old cell of x y} {
  return [list xschem apply_properties $scope $num $new $old 1 $cell -of $of -at $x $y]
}
proc stopped {what} { return "# replay STOPPED in {$::LINES}: xschem apply_properties: $what$::TAIL2" }

if {[catch {

# ── N: THE NUMBER FAILS, every arm ─────────────────────────────────────────────
group N {
  fresh
  set r [door [list [fl current $NO {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N1 the line's number is no instance of the sheet; ONE device has the name of the line's old text, is of the line's cell, has that text and stands at the line's place: it is found by its name; the value is set, the door answers 1, the other devices are untouched" \
    [list [lindex $r 0] [sheet] [xschem get modified]] \
    [list 1 {{R1 2k devices/res} {R2 1k devices/res} {C1 1p devices/capa}} 1]
  xschem undo
  check "RC2228-N1b one `u` gives the step back" [sheet] $SHEET0

  fresh
  set r [door [list [fl current [id R2] {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N2 the line's number is ANOTHER device (R2 stands under it; a sheet loaded another time): the line's own device R1 is found by its name and edited, R2 is not" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 2k devices/res} {R2 1k devices/res} {C1 1p devices/capa}}]

  # a session's lines, every number one this sheet does not have: an edit, a rename, an edit
  # by the new name, a cell given by the form, an edit of the new cell's device
  fresh
  set r [door [list \
    [fl current 700001 {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0] \
    [fl current 700002 {name=R22 value=1k} {name=R2 value=1k} devices/res devices/res 300 0] \
    [fl current 700002 {name=R22 value=3p} {name=R22 value=1k} devices/capa devices/res 300 0] \
    [fl current 700002 {name=R22 value=4p} {name=R22 value=3p} devices/capa devices/capa 300 0]]]
  check "RC2228-N3 a session's four lines (an edit, a rename, a cell given in the form, an edit after it), none of whose numbers this sheet has: each finds its device by name; the sheet is the session's end" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 2k devices/res} {R22 4p devices/capa} {C1 1p devices/capa}}]

  # THE STOPS
  fresh
  set r [door [list [fl current $NO {name=R7 value=2k} {name=R7 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N4 a stop: the name of the line's old text is on NO device: the door answers 0, nothing changes" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  if {$GUI} {
    check "RC2228-N4b ...and the sentence says that no device has the name, and what to do" [lindex [lindex $r 1] 0] \
      [stopped "no device of this sheet is named R7 (the line's number is $NO)"]
  } else {
    puts "skip: RC2228-N4b N5b N6b N7b N13b B2b M2b S1b the door's sentences in the Command window (no display)"
  }
  # two devices of the name (the sheet's file has it twice)
  fresh [string map {{name=R2 value=1k} {name=R1 value=1k}} $TBTEXT]
  set two {{R1 1k devices/res} {R1 1k devices/res} {C1 1p devices/capa}}
  set r  [door [list [fl current $NO {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  set r2 [door [list [fl current [id C1] {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N5 a stop: TWO devices have the name (the line's number is no instance; and it is the capacitor's): neither is taken, though one stands at the line's place; the door answers 0 both times, nothing changes" \
    [list [sheet] [lindex $r 0] [lindex $r2 0] [xschem get modified]] [list $two 0 0 0]
  if {$GUI} {
    check "RC2228-N5b ...the sentence says how many devices have the name" [lindex [lindex $r2 1] 0] \
      [stopped "2 devices are named R1 and the one under the line's number [id C1] is not proven the line's"]
  }
  # one device of the name, but it is not the device the session's form read: of the line's
  # cell with another text; of ANOTHER cell with the very text of the line
  fresh [string map {{name=R1 value=1k} {name=R1 value=7k}} $TBTEXT]
  set r [door [list [fl current $NO {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  set s1 [sheet] ; set n1 [id R1]
  fresh [string map {{C {devices/res} 100 0 0 0 {name=R1 value=1k}} {C {devices/capa} 100 0 0 0 {name=R1 value=1k}}} $TBTEXT]
  set r2 [door [list [fl current $NO {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N6 a stop: ONE device has the name but is not the session's device (the line's cell with another value; a capacitor with the line's very text and place, where the line's device was a resistor): it is not taken; the door answers 0, nothing is written" \
    [list [lindex $r 0] $s1 [lindex $r2 0] [sheet] [xschem get modified]] \
    [list 0 {{R1 7k devices/res} {R2 1k devices/res} {C1 1p devices/capa}} 0 {{R1 1k devices/capa} {R2 1k devices/res} {C1 1p devices/capa}} 0]
  if {$GUI} {
    check "RC2228-N6b ...each sentence says that the device of that name was found and which proof it failed (another text; another cell, both cells named)" \
      [list [lindex [lindex $r 1] 0] [lindex [lindex $r2 1] 0]] \
      [list [stopped "the device named R1, found by its name under number $n1, has another text than the form read"] \
            [stopped "the device named R1, found by its name under number [id R1], is of another cell (devices/capa)"]]
  }
  # a line that says neither word (a log written before this issue; a line written by hand)
  fresh
  set r [door [list [list xschem apply_properties current $NO {name=R1 value=2k} {name=R1 value=1k} 1]]]
  set r2 [door [list [list xschem apply_properties current [id R2] {name=R1 value=2k} {name=R1 value=1k} 1 devices/res]]]
  check "RC2228-N6c a line that says neither `-of` nor `-at` (a log written before; with and without a cell) is not looked up by name: the door answers 0, nothing changes" \
    [list [lindex $r 0] [lindex $r2 0] [sheet] [xschem get modified]] [list 0 0 $SHEET0 0]
  if {$GUI} {
    check "RC2228-N6d ...with issue 2168's sentences, word for word" [list [lindex [lindex $r 1] 0] [lindex [lindex $r2 1] 0]] \
      [list "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (R1, number $NO) is not on this sheet under that number; the line changed nothing. $TAIL" \
            "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (R1, number [id R2]) stands under number [id R1] in this sheet, and the device under number [id R2] is named R2; the line changed nothing and the replay stopped here. $TAIL"]
  }
  # the device under the number has the line's NEW name already, another has the old one:
  # two candidates for the line's own device
  fresh
  set r [door [list [fl current [id R2] {name=R2 value=9k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N7 a stop: the device under the line's number has the line's NEW name and another device has the old one (a rename's line; which of the two is the line's own cannot be told): the door answers 0, nothing changes" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  if {$GUI} {
    check "RC2228-N7b ...and the sentence says so" [lindex [lindex $r 1] 0] \
      [stopped "a device named R1 stands under number [id R1], but the device under the line's number already has the line's new name"]
  }
  # a script and the form are answered as ever: the proofs are asked at the door's replay only
  fresh
  set a [list [catch {xschem apply_properties current $NO {name=R1 value=2k} {name=R1 value=1k} 1 devices/res -of devices/res -at 100 0} m] $m]
  proc t_form_call {} { return [list [catch {xschem apply_properties current $::NO {name=R1 value=2k} {name=R1 value=1k} 1 devices/res -of devices/res -at 100 0} m] $m] }
  set ::replay_quit(live) 1
  set b [t_form_call]
  set ::replay_quit(live) 0
  set c [xschem apply_properties current [id R2] {name=R2 value=2k} {name=R2 value=1k} 1 devices/res -of devices/capa -at 9 9]
  check "RC2228-N8 the command called by a script, and by a proc while a replay of the door is under way (the form): with a number that is no instance it answers -1 and nothing is looked up by name; with a number that fits it is applied, no proof asked" \
    [list $a $b $c [sheet]] [list {0 -1} {0 -1} 1 {{R1 1k devices/res} {R2 2k devices/res} {C1 1p devices/capa}}]
  # something else selected when the line comes: the device found by name is the one edited
  fresh
  xschem select instance C1 ; xschem select instance R2
  set r [door [list [fl current $NO {name=R1 value=2k} {name=R1 value=1k} devices/res devices/res 100 0]]]
  check "RC2228-N9 with two OTHER devices selected when the line comes: the line's device is found by name and edited, the selected ones are not" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 2k devices/res} {R2 1k devices/res} {C1 1p devices/capa}}]
  set c [catch {xschem apply_properties current} m]
  check "RC2228-N10 the command with too few words: its sentence names every word it takes, `\[cell\]`, `\[-of cell_before\]` and `\[-at x y\]` too" \
    [list $c $m] [list 1 {xschem apply_properties needs: scope displayed_id new_prop old_prop [keep_name] [cell] [-of cell_before] [-at x y]}]
  # a line that names another cell and the cell the device had, its number holding: as before
  fresh
  set r [door [list [fl current [id R1] {name=R1 value=2p} {name=R1 value=1k} devices/capa devices/res 100 0]]]
  check "RC2228-N11 a line whose number holds, with another cell to give the device than the one of `-of`: the device is that cell with the line's value; a line whose cell is the cell of `-of` gives none (N1 to N3: the devices keep theirs)" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 2p devices/capa} {R2 1k devices/res} {C1 1p devices/capa}}]
  fresh
  set a [xschem apply_properties current [id R1] {name=R1 value=2k} {name=R1 value=1k} -of devices/capa -at 1 2]
  set b [xschem apply_properties current [id R2] {name=R2 value=2k} {name=R2 value=1k} 1 -at 1 2 -of devices/capa]
  set r [door [list [list xschem apply_properties current $NO {name=C1 value=2p} {name=C1 value=1p} 1 -at 500 0 -of devices/capa devices/capa]]]
  check "RC2228-N12 the words are read wherever they stand behind the old text: `-of` and `-at` right behind it (no keep_name word), `-at` before `-of`, the cell behind both: the word behind `-of` and the two behind `-at` are never the cell to give; the devices take the value and keep their cell" \
    [list $a $b [lindex $r 0] [sheet]] [list 1 1 1 {{R1 2k devices/res} {R2 2k devices/res} {C1 2p devices/capa}}]
  fresh
  set n1 [id R1]
  set r  [door [list [list xschem apply_properties current $NO {name=R1 value=2k} {name=R1 value=1k} 1 devices/res -of devices/res]]]
  set r2 [door [list [list xschem apply_properties current $NO {name=R2 value=2k} {name=R2 value=1k} 1 devices/res -at 300 0]]]
  set s1 [sheet]
  set r3 [door [list [list xschem apply_properties current [id R1] {name=R1 value=2k} {name=R1 value=1k} 1 devices/res -of devices/res] \
                     [list xschem apply_properties current [id R2] {name=R2 value=2k} {name=R2 value=1k} 1 devices/res -at 300 0]]]
  check "RC2228-N13 THE LOOKUP BY NAME NEEDS BOTH WORDS: a line with `-of` and no `-at`, and one with `-at` and no `-of`, whose number is no instance, are not looked up by name (door 0, nothing changes); where their number fits, the proof whose word the line has is asked of that device and the line is applied" \
    [list [lindex $r 0] [lindex $r2 0] $s1 [lindex $r3 0] [sheet]] [list 0 0 $SHEET0 1 {{R1 2k devices/res} {R2 2k devices/res} {C1 1p devices/capa}}]
  if {$GUI} {
    check "RC2228-N13b ...and the sentence says the device of that name was found and why the line is not applied to it" [lindex [lindex $r 1] 0] \
      [stopped "a device named R1 stands under number $n1, but a line without both -of and -at is not looked up by name"]
  }
}

# ── B: THE NUMBER FITS ANOTHER DEVICE OF THE LINE'S NAME, every arm ───────────
group B {
  # the resistor R2 is gone; a capacitor named R2 stands under the line's number
  set T [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/capa} 300 0 0 0 {name=R2 value=1k}}} $TBTEXT]
  fresh $T
  set r [door [list [fl current [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-B1 (ruled: under the line's number the name and the place decide, the cell is not asked) the line's number FITS a capacitor that bears the line's name and stands at the line's place: it takes the line's value and KEEPS ITS OWN CELL; the door answers 1" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 1k devices/res} {R2 5k devices/capa} {C1 1p devices/capa}}]
  # a twin: the same cell and text at another place (the designer's own device of that name)
  fresh [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/res} 900 300 0 0 {name=R2 value=1k}}} $TBTEXT]
  set r [door [list [fl current [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-B2 the line's number FITS a twin (the line's name, cell and text, at ANOTHER place): it is not written; the door answers 0" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  if {$GUI} {
    check "RC2228-B2b ...and the sentence says the device under the line's number stands at another place" [lindex [lindex $r 1] 0] \
      [stopped "the device named R2 under the line's number [id R2] stands at another place than the line's"]
  }
  # two of the name; the one under the number is proven: it is the line's
  fresh "$TBTEXT\nC {devices/res} 900 300 0 0 {name=R2 value=1k}"
  set r [door [list [fl current [xschem instance_id 3] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-B3 two devices of the line's name, cell and text; the one under the line's number stands at the line's place: it takes the value, the other does not" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa} {R2 1k devices/res}}]
  # UNDER THE LINE'S NUMBER THE TEXT IS NOT ASKED: the line is applied as the command always
  # applied a line, whatever the device reads now
  fresh
  set ln [fl current [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]
  set r [door [list $ln]]
  xschem saveas [file join $scratch b4_1.sch] schematic
  set r2 [door [list $ln]]
  xschem saveas [file join $scratch b4_2.sch] schematic
  check "RC2228-B4 an edit met again: a line given a SECOND time on the sheet it already changed (its number fitting; the device has the line's name, cell and place): the line writes what it wrote and the replay goes on (door 1 both times); the sheet saved after the second time is byte for byte the one saved after the first" \
    [list [lindex $r 0] [lindex $r2 0] [sheet] [expr {[rfile [file join $scratch b4_1.sch]] eq [rfile [file join $scratch b4_2.sch]]}]] \
    [list 1 1 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}} 1]
  fresh
  set ln [fl current [id R2] {name=R9 value=1k} {name=R2 value=1k} devices/res devices/res 300 0]
  set r [door [list $ln]] ; set s1 [sheet]
  set r2 [door [list $ln]]
  check "RC2228-B5 a rename's line met again (the first time R2 became R9; no device has the old name any more): the device under the number has the line's NEW name, its cell and its place: the replay goes on and the sheet is as the first time left it" \
    [list [lindex $r 0] $s1 [lindex $r2 0] [sheet]] \
    [list 1 {{R1 1k devices/res} {R9 1k devices/res} {C1 1p devices/capa}} 1 {{R1 1k devices/res} {R9 1k devices/res} {C1 1p devices/capa}}]
  # the stops that stay: the device under the number at another place; of another cell
  fresh [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/res} 900 300 0 0 {name=R2 value=5k}}} $TBTEXT]
  set r [door [list [fl current [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  set s1 [sheet]
  fresh [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/capa} 300 0 0 0 {name=R2 value=5k}}} $TBTEXT]
  set r2 [door [list [fl current [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-B6 a stop that stays: a device under the line's number that has the line's name (and even the line's new text) but stands at ANOTHER place: the replay stops (door 0), nothing changes; the same at the line's place but of another cell is the line's device by its name and place (door 1, it keeps its cell)" \
    [list [lindex $r 0] $s1 [lindex $r2 0] [sheet]] \
    [list 0 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}} 1 {{R1 1k devices/res} {R2 5k devices/capa} {C1 1p devices/capa}}]
  # TWO lines on one device (a value tuned twice), the log given a second time
  fresh
  set n2 [id R2]
  set lg [list [fl current $n2 {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0] \
               [fl current $n2 {name=R2 value=7k} {name=R2 value=5k} devices/res devices/res 300 0]]
  set r [door $lg]
  xschem saveas [file join $scratch b7_1.sch] schematic
  set r2 [door $lg]
  xschem saveas [file join $scratch b7_2.sch] schematic
  check "RC2228-B7 a log with TWO form lines on one device (a value tuned twice) given a second time: the first line writes over what the second left, the second writes over it again: door 1 both times, and the sheet saved after the second time is byte for byte the one saved after the first" \
    [list [lindex $r 0] [lindex $r2 0] [sheet] [expr {[rfile [file join $scratch b7_1.sch]] eq [rfile [file join $scratch b7_2.sch]]}]] \
    [list 1 1 {{R1 1k devices/res} {R2 7k devices/res} {C1 1p devices/capa}} 1]
  # a value changed by hand since the session
  fresh [string map {{name=R2 value=1k} {name=R2 value=4k}} $TBTEXT]
  set r [door [list [fl current [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-B9 the device under the line's number has the line's name, cell and place, and its value was changed by hand since (4k, where the form read 1k): the line is applied as the command always applied it; the sheet then reads the line's value, 5k" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}}]
  # a LATER line of the same log gave the device another cell; the log given again on the session's end
  fresh
  set n2 [id R2]
  set lg [list [fl current $n2 {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0] \
               [fl current $n2 {name=R2 value=5k} {name=R2 value=5k} devices/capa devices/res 300 0] \
               [fl current $n2 {name=R2 value=7p} {name=R2 value=5k} devices/capa devices/capa 300 0]]
  set r [door $lg]
  xschem saveas [file join $scratch b10_1.sch] schematic
  set r2 [door $lg]
  xschem saveas [file join $scratch b10_2.sch] schematic
  check "RC2228-B10 three form lines on one device, the second gives it ANOTHER CELL; the log given again on the session's end: the first line meets its device as a capacitor (the cell a later line gave it) and is applied all the same, the replay goes on to its end (door 1 both times), the sheet saved after the second time byte for byte the first" \
    [list [lindex $r 0] [lindex $r2 0] [sheet] [expr {[rfile [file join $scratch b10_1.sch]] eq [rfile [file join $scratch b10_2.sch]]}]] \
    [list 1 1 {{R1 1k devices/res} {R2 7p devices/capa} {C1 1p devices/capa}} 1]
  # a form line whose old text holds NO name: the cell and the place are asked under the number
  fresh "$TBTEXT\nC {devices/res} 700 300 0 0 {value=1k}"
  set nn [xschem instance_id 7]
  set r [door [list [fl current [id C1] {value=5k} {value=1k} devices/res devices/res 700 300]]]
  set s1 [list [sheet] [xschem getprop instance 7 value] [xschem get modified]]
  set r2 [door [list [fl current $nn {value=5k} {value=1k} devices/res devices/res 700 300]]]
  check "RC2228-G1 a form line whose old text holds NO NAME (a resistor that bears none, at 700 300): its number fitting a capacitor elsewhere, the capacitor is not written and the replay stops (door 0, nothing modified); its number fitting the nameless resistor itself, it takes the value" \
    [list [lindex $r 0] $s1 [lindex $r2 0] [sheet] [xschem getprop instance 7 value]] \
    [list 0 [list $SHEET0 1k 0] 1 $SHEET0 5k]
  if {$GUI} {
    check "RC2228-G1b ...and the sentence names the cell of the device under the number" [lindex [lindex $r 1] 0] \
      [stopped "the device under the line's number [id C1] has no name and is of another cell than the line's (devices/capa)"]
  }
  # a word that announces a proof and does not give it: the line cut short behind -of, -at <x>, -at
  fresh
  set cut {}
  foreach tail {{devices/res -of} {devices/res -of devices/res -at 300} {devices/res -of devices/res -at}} {
    set ln [concat [list xschem apply_properties current [id R2] {name=R2 value=5k} {name=R2 value=1k} 1] $tail]
    lappend cut [lindex [door [list $ln]] 0] [list [catch {uplevel #0 $ln} m] $m]
  }
  check "RC2228-H1 a line cut short behind `-of`, behind `-at <x>` and behind `-at` (its number fitting): the line changes nothing, at the door (door 0) and typed alike (it raises one sentence that names the word and what it needs)" \
    [list $cut [sheet] [xschem get modified]] \
    [list [list 0 {1 {xschem apply_properties: -of needs the cell the device had; the line changed nothing}} \
                0 {1 {xschem apply_properties: -at needs the place of the device, x and y; the line changed nothing}} \
                0 {1 {xschem apply_properties: -at needs the place of the device, x and y; the line changed nothing}}] $SHEET0 0]
}

# ── M: THE PLACE, every arm ────────────────────────────────────────────────────
group M {
  set mv [list {xschem unselect_all} {xschem select instance R2} {xschem move_objects 50 20} {xschem unselect_all}]
  fresh
  set r [door [concat $mv [list [fl current $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 350 20]]]]
  check "RC2228-M1 a device moved by a line of the same replay before its form line: the line's place is the one the replay gave it; it is found by name there and takes the value" \
    [list [lindex $r 0] [sheet] [lrange [xschem instance_coord R2] 2 3]] [list 1 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}} {350 20}]
  fresh
  set r [door [list [fl current $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 350 20]]]
  check "RC2228-M2 the same form line without the line that moved the device: R2 does not stand at the line's place; it is not written, the door answers 0" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  if {$GUI} {
    check "RC2228-M2b ...and the sentence says the device was found at another place" [lindex [lindex $r 1] 0] \
      [stopped "the device named R2, found by its name under number [id R2], stands at another place than the line's"]
  }
  # a place that is no whole number, of more digits than `xschem instance_coord` gives
  set T [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/res} 300.123456789 -0.1 0 0 {name=R2 value=1k}}} $TBTEXT]
  fresh $T
  set at {the command `xschem instance_origin` is not in this build}
  catch {set at [xschem instance_origin R2]}
  set r [door [list [fl current $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300.123456789 -0.1]]]
  check "RC2228-M3 a place that is no whole number: `xschem instance_origin` gives the numbers of the sheet's file (`xschem instance_coord` rounds them), and a line that carries them finds its device" \
    [list $at [lrange [xschem instance_coord R2] 2 3] [lindex $r 0] [sheet]] \
    [list {300.123456789 -0.1} {300.123 -0.1} 1 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}}]
  fresh $T
  set r [door [list [fl current $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300.123 -0.1]]]
  check "RC2228-M4 ...and the rounded numbers are another place: not written, the door answers 0" \
    [list [lindex $r 0] [sheet]] [list 0 $SHEET0]
  # a place that sixteen digits do not give back (a snap of 0.1): the same place by the allowance
  set T [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/res} 0.2999999999999999 0 0 0 {name=R2 value=1k}}} $TBTEXT]
  fresh $T
  set r [door [list [fl current $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 0.3 0]]]
  set s1 [sheet]
  fresh $T
  set r2 [door [list [fl current $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 0.4 0]]]
  check "RC2228-M5 the place is compared as numbers with an allowance: a device at 0.2999999999999999 (a step of 0.1 that sixteen digits do not give back) stands at the line's 0.3 and takes the value; a line that says 0.4, one grid step off, is another place: not written, door 0" \
    [list [lindex $r 0] $s1 [lindex $r2 0] [sheet]] [list 1 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}} 0 $SHEET0]
}

# ── S: `selected` AND `all` ARE NOT LOOKED UP BY NAME, every arm ───────────────
group S {
  set o {}
  fresh ; xschem select instance R1 ; xschem select instance C1
  set r [door [list [fl selected $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  set r1 $r ; lappend o [lindex $r 0] [sheet]
  check "RC2228-S1 scope `selected`, the number no instance, two other devices selected: the line is not looked up by name; nothing is written, the door answers 0" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  if {$GUI} {
    check "RC2228-S1b ...and the sentence says the device of that name was found and why the line is not applied to it" [lindex [lindex $r1 1] 0] \
      [stopped "a device named R2 stands under number [id R2], but a line for more than one device is not looked up by name"]
  }
  fresh ; xschem select instance R1 ; xschem select instance R2
  set r [door [list [fl selected [id l3] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-S2 scope `selected`, the number another device's, R1 and R2 selected: nothing is written, the door answers 0" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  fresh
  set r [door [list [fl all $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-S3 scope `all`, the number no instance: nothing is written, the door answers 0" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  fresh
  set r [door [list {xschem select instance R1} {xschem select instance R2} [fl selected $NO {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-S4 the log's own lines select R1 and R2, then scope `selected` with a number that is no instance: nothing is written, the door answers 0" \
    [list [lindex $r 0] [sheet]] [list 0 $SHEET0]
  fresh
  set r [door [list [fl all [id l3] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-S5 scope `all`, the number another device's: nothing is written, the door answers 0" \
    [list [lindex $r 0] [sheet] [xschem get modified]] [list 0 $SHEET0 0]
  fresh
  set r [door [list [fl all [id R2] {name=R2 value=5k} {name=R2 value=1k} devices/res devices/res 300 0]]]
  check "RC2228-S6 scope `all`, the number fitting the line's device (an xschem started the same way): applied as before, to every device that has the field; the cells stay" \
    [list [lindex $r 0] [sheet]] [list 1 {{R1 5k devices/res} {R2 5k devices/res} {C1 1p devices/capa}}]
}

if {$GUI} {
  set long {} ; set n 0
  foreach l $::SENT { if {![string match "*$::TAIL2" $l]} continue ; incr n ; set t [regsub {^# replay STOPPED in \{[^\}]*\}: } $l {}] ; if {[string length $t] > 300} { lappend long "[string length $t]: [string range $t 0 150]" } }
  check "RC2228-J1 every sentence of this item's stop that the door said in the rows above (the three sentences of issue 2168, for a line with neither word, are as they were and not counted), without the door's own beginning, has at most 300 characters (and there were more than ten of them)" \
    [list $long [expr {$n > 10}]] {{} 1}
} else {
  puts "skip: RC2228-J1 G1b the length and the words of the door's sentences (no display)"
}

# ── P: A SECOND XSCHEM, NOT STARTED THE SAME WAY, every arm ────────────────────
proc child {tag tbfrom body} {
  set dir [file join $::scratch $tag] ; file delete -force $dir ; file mkdir $dir
  if {$tbfrom eq {}} { wfile [file join $dir tb.sch] $::TBTEXT } else { file copy -force $tbfrom [file join $dir tb.sch] }
  set pre [string map [list @DIR@ $dir @DEFS@ [file join $::scratch library.defs]] {
set d {@DIR@}
set no_recent_files 1 ; set ::autosave_backup 0
set ::XSCHEM_LIBRARY_DEFS {@DEFS@} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc sheet {} {
  set o {} ; set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    set nm [xschem getprop instance $i name]
    if {![string match {[RC]*} $nm]} continue
    lappend o [list $nm [xschem getprop instance $i value] [xschem getprop instance $i cell::name]]
  }
  return $o
}
xschem load [file join $d tb.sch]
}]
  wfile [file join $dir child.tcl] "$pre
$body
exit 0"
  set st 0
  if {[catch {exec timeout 60 [info nameofexecutable] --nogui --pipe -q --nolog --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
    set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
  }
  set rep {} ; catch {set rep [split [string trim [rfile [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
group P {
  set END {{R1 2k devices/res} {R22 4p devices/capa} {C1 1p devices/capa}}
  # the session loads its sheet a second time before it edits: every device has another
  # number than in an xschem that loaded it once
  set ses [child p_session {} {
xschem clear force ; xschem load [file join $d tb.sch]
set f [open [file join $d session.log] w] ; puts $f "# xschem action log"
proc w {args} { puts $::f $args ; uplevel #0 $args }
rep "numbers [xschem instance_id R1] [xschem instance_id R2]"
w xschem apply_properties current [xschem instance_id R1] {name=R1 value=2k} {name=R1 value=1k} 1 devices/res -of devices/res -at 100 0
w xschem apply_properties current [xschem instance_id R2] {name=R22 value=1k} {name=R2 value=1k} 1 devices/res -of devices/res -at 300 0
w xschem apply_properties current [xschem instance_id R22] {name=R22 value=3p} {name=R22 value=1k} 1 devices/capa -of devices/res -at 300 0
w xschem apply_properties current [xschem instance_id R22] {name=R22 value=4p} {name=R22 value=3p} 1 devices/capa -of devices/capa -at 300 0
close $f
rep [sheet]
}]
  set LOG [file join $scratch p_session session.log]
  set fr [child p_fresh {} [string map [list @LOG@ $LOG] {
rep "numbers [xschem instance_id R1] [xschem instance_id R2]"
set r [replay_action_log_run {@LOG@}]
rep "door $r modified [xschem get modified]"
rep [sheet]
}]]
  check "RC2228-P1 A SECOND XSCHEM NOT STARTED THE SAME WAY: the session gave its devices other numbers than the fresh xschem has (read in both)" \
    [list [lindex $ses 0] [lindex $fr 0] [expr {[lindex [lindex $ses 1] 0] ne [lindex [lindex $fr 1] 0]}]] {0 0 1}
  check "RC2228-P2 ...and its lines, given through the door to the fresh xschem: the door answers 1 and the sheet read there is the session's end" \
    [list [lindex [lindex $ses 1] 1] [lrange [lindex $fr 1] 1 2]] [list $END [list {door 1 modified 1} $END]]
}

# ── B8: TWO FORM LINES ON ONE DEVICE, THE SHEET SAVED, A FRESH XSCHEM; every arm ──
group B8 {
  # the same in two xschem: the session tunes R2 twice and SAVES; a fresh xschem on the saved sheet replays its log
  set ses [child b8_session {} {
set f [open [file join $d session.log] w] ; puts $f "# xschem action log"
proc w {args} { puts $::f $args ; uplevel #0 $args }
set n [xschem instance_id R2]
w xschem apply_properties current $n {name=R2 value=5k} {name=R2 value=1k} 1 devices/res -of devices/res -at 300 0
w xschem apply_properties current $n {name=R2 value=7k} {name=R2 value=5k} 1 devices/res -of devices/res -at 300 0
close $f
xschem save
rep [sheet]
}]
  set fr [child b8_fresh [file join $scratch b8_session tb.sch] [string map [list @LOG@ [file join $scratch b8_session session.log]] {
rep "before [sheet]"
set r [replay_action_log_run {@LOG@}]
rep "door $r"
rep [sheet]
}]]
  set END7 {{R1 1k devices/res} {R2 7k devices/res} {C1 1p devices/capa}}
  check "RC2228-B8 a session tunes R2 twice by the form and SAVES; a fresh xschem on the sheet as the session saved it is given the session's log: both lines are applied again and the replay goes on to its end (door 1), the sheet as the session left it" \
    [list [lindex $ses 0] [lindex [lindex $ses 1] 0] [lindex $fr 0] [lindex $fr 1]] [list 0 $END7 0 [list "before $END7" {door 1} $END7]]
}

# ── T: THE SESSION COPIES A DEVICE AND VALUES THE COPY, every arm ─────────────
group T {
  set ses [child t_session {} {
set f [open [file join $d session.log] w] ; puts $f "# xschem action log"
proc w {args} { puts $::f $args ; uplevel #0 $args }
w xschem unselect_all ; w xschem select instance R2 ; w xschem copy_objects 400 0 ; w xschem unselect_all
set n [expr {[xschem get instances] - 1}] ; set nm [xschem getprop instance $n name]
w xschem apply_properties current [xschem instance_id $nm] "name=$nm value=5k" "name=$nm value=1k" 1 devices/res -of devices/res -at 700 0
close $f
rep "copy $nm [xschem instance_id $nm] at [lrange [xschem instance_coord $n] 2 3]"
rep [sheet]
}]
  set LOG [file join $scratch t_session session.log]
  set body [string map [list @LOG@ $LOG] {
rep "R3 [xschem instance_id R3]"
set r [replay_action_log_run {@LOG@}]
rep "door $r"
rep [sheet]
}]
  # the sheet as the session found it; the sheet with a device of the copy's name as its LAST
  # (it takes the number the session's copy had); the same with the numbers moved besides
  wfile [file join $scratch tA.sch] "$TBTEXT\nC {devices/res} 900 300 0 0 {name=R3 value=1k}"
  wfile [file join $scratch tB.sch] "[string map [list "C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}\n" {}] $TBTEXT]\nC {devices/res} 900 300 0 0 {name=R3 value=1k}\nC {devices/lab_pin} 900 270 0 0 {name=l9 lab=X}"
  set c [child t_same {} $body]
  set a [child t_gained [file join $scratch tA.sch] $body]
  set b [child t_moved [file join $scratch tB.sch] $body]
  set END {{R1 1k devices/res} {R2 1k devices/res} {C1 1p devices/capa} {R3 5k devices/res}}
  set KEPT {{R1 1k devices/res} {R2 1k devices/res} {C1 1p devices/capa} {R3 1k devices/res} {R4 1k devices/res}}
  set copyno [lindex [lindex [lindex $ses 1] 0] 2]
  check "RC2228-T1 the session copies R2 and gives the copy (R3, at 700 0) a value by the form's line; a second xschem replays the log on the sheet as the session found it: the door answers 1 and the sheet is the session's end" \
    [list [lindex $ses 0] [lindex [lindex $ses 1] 0] [lindex [lindex $ses 1] 1] [lindex $c 0] [lrange [lindex $c 1] 1 2]] \
    [list 0 "copy R3 $copyno at 700 0" $END 0 [list {door 1} $END]]
  check "RC2228-T2 the same log on a sheet that GAINED a device named R3 (the designer's own, at 900 300, a copy of R2's text) as its last: it stands under the very number the session's copy had; it is not the copy and is NOT written: the replay stops, the designer's R3 and the replay's copy (R4) keep 1k" \
    [list [lindex $a 0] [expr {[lindex [lindex $a 1] 0] eq "R3 $copyno"}] [lrange [lindex $a 1] 1 2]] [list 0 1 [list {door 0} $KEPT]]
  check "RC2228-T3 the same where the sheet's numbers moved besides (a label gone, one added after R3: the copy's number is another device's): the one device named R3 is the designer's, at another place: NOT written; the replay stops" \
    [list [lindex $b 0] [expr {[lindex [lindex $b 1] 0] ne "R3 $copyno"}] [lrange [lindex $b 1] 1 2]] [list 0 1 [list {door 0} $KEPT]]
}

# ── F: THE FORM, on a display with the session log on ─────────────────────────
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
set LOGGED [expr {$LOG ne {} && [file exists $LOG]}]
if {!$GUI || !$LOGGED} {
  puts "skip: RC2228-F1 F2 F3 F4 the form's OK, its line read from the session log's file and given again on a sheet loaded anew (needs a display and the session log: run with --logdir)"
} else {
group F {
  proc settle {{n 6}} { for {set i 0} {$i < $n} {incr i} { update idletasks ; update } }
  proc form_on {nm} {
    catch {if {[winfo exists .dialog]} { catch {slickprop::cancel} ; catch {destroy .dialog} }}
    xschem unselect_all ; xschem select instance $nm ; xschem edit_prop ; settle
    return [winfo exists .dialog]
  }
  proc type_into {tok v} {
    set e $::slickprop::cur(entry,$tok)
    focus -force $e ; settle ; $e delete 0 end ; $e insert 0 $v ; event generate $e <KeyRelease> -keysym 0 ; settle
  }
  # the form's line as the session log's FILE holds it
  proc log_line {from} {
    set fd [open $::LOG r] ; seek $fd $from ; set t [read $fd] ; close $fd
    set got {}
    foreach l [split $t \n] { if {[string match {xschem apply_properties *} $l]} { set got $l } }
    return $got
  }
  fresh
  set L0 [file size $LOG]
  set up [form_on R2] ; type_into value 3k ; .dialog.fb.ok invoke ; settle
  set raw [log_line $L0]
  set w {} ; catch {set w [lrange $raw 0 end]}
  set n_was [lindex $w 3]
  check "RC2228-F1 the form's OK on R2 with a value typed: its line in the session log's file is the form's seven words (the old text is R2's text) and, behind them, the cell R2 is of, `-of` with the cell it had and `-at` with its place" \
    [list $up [llength $w] [lrange $w 0 2] [lrange $w 5 end]] \
    [list 1 13 {xschem apply_properties current} [list {name=R2 value=1k} 1 devices/res -of devices/res -at 300 0]]
  fresh
  set stale [expr {[catch {xschem instance_index $n_was} ix] || $ix < 0 || [xschem getprop instance $ix name] ne {R2}}]
  set r [door [list $raw]]
  check "RC2228-F2 that line, as the file holds it, given to the door after the sheet was loaded anew (its number is not R2's any more): R2 is found by name and takes the value; the device keeps its cell" \
    [list $stale [lindex $r 0] [sheet]] \
    [list 1 1 {{R1 1k devices/res} {R2 3k devices/res} {C1 1p devices/capa}}]
  # the same where the sheet's R2 is not as the form read it
  fresh
  xschem setprop instance R2 value 5k fast
  set r [door [list $raw]]
  check "RC2228-F3 ...and where the sheet's R2 is not as the form read it (its value was changed before the replay): the line is stopped, R2 keeps what it has" \
    [list [lindex $r 0] [sheet]] [list 0 {{R1 1k devices/res} {R2 5k devices/res} {C1 1p devices/capa}}]
  # the form gives another cell: both cells in the line; a place that is no whole number
  set T [string map {{C {devices/res} 300 0 0 0 {name=R2 value=1k}} {C {devices/res} 300.123456789 -0.1 0 0 {name=R2 value=1k}}} $TBTEXT]
  fresh $T
  set L0 [file size $LOG]
  set up [form_on R2]
  .dialog.f1.e2 delete 0 end ; .dialog.f1.e2 insert 0 devices/capa ; slickprop::on_identity_changed ; settle
  .dialog.fb.ok invoke ; settle
  set raw [log_line $L0]
  set w {} ; catch {set w [lrange $raw 0 end]}
  set cellnow [xschem getprop instance R2 cell::name]
  set made [sheet]
  fresh $T
  set r [door [list $raw]]
  check "RC2228-F4 the form's OK that gives R2 another cell, R2 standing at a place that is no whole number: the line names the cell given, `-of` the cell R2 had and `-at` the place as the sheet's file holds it; given to the door after the sheet was loaded anew, R2 is found there and is the new cell" \
    [list $up $cellnow [lrange $w 6 end] [lindex $r 0] [expr {[sheet] eq $made}] [lindex [sheet] 1 2]] \
    [list 1 devices/capa {1 devices/capa -of devices/res -at 300.123456789 -0.1} 1 1 devices/capa]
}
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { set ::no_change_attrs 0 }
catch { fresh }
catch { xschem set_modify 0 }
t_finish
