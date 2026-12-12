# test_replayed_form_line_keeps_cell_2168.tcl -- issue 2168: at a replay of the session log's
# line of an Edit Properties `OK` or `Apply`, the cell is the instance's own unless the line
# names another.
#
# The form writes `xschem apply_properties <scope> <number> <new text> <old text> 1` into the
# session log. The command read the cell from the Tcl variable `symbol` (the Symbol field of
# whatever form was opened last) and the box `No change properties` from its variable: given
# again in a fresh xschem the line left the device with no symbol, or made it the cell of the
# form opened last, and the replay reported success.
#
#   K   both arms: the line as the form writes it, given to the door (replay_action_log_run)
#       in the two states the defect had (no form opened yet; another cell's form opened last):
#       the device keeps its cell, the attribute is set, the netlist holds the device, one `u`
#       gives the step back. A line that names another cell sets it.
#   S   both arms: the box `No change properties` left ticked by an earlier form does not hold
#       a replayed line.
#   I   both arms: a line whose number is no instance of the sheet, or a device of a third
#       name (neither the line's old name nor its new one), changes nothing at the door and
#       the door does not report success; a script is answered as ever. (Issue 2228: the
#       lines of these rows name no cell behind `-of`, as a log written before it; such a
#       line is not looked up by name, and the rows hold as they were. The lines that are
#       found by name: test_replayed_form_line_finds_by_name_2228.) NOT stopped (I5, I6):
#       a device that already has the line's new name (a rename's line met again), and a
#       line whose old text holds no name. I7: the stops that stay. I8: an earlier line
#       of a device met again after its later rename stops, and its sentence states only the
#       two names and that the replay cannot tell. I9: the line's own device stands under
#       another number: stopped, also when the device under the number has the new name.
#   P   both arms: A SECOND XSCHEM. One xschem writes a session's lines with its own numbers,
#       a fresh one (another process) is given them through the door and its sheet is read
#       there; then a fresh one on the sheet as the session saved it. Each under `timeout`.
#   Z   both arms: with the variable unset the command ended xschem (signal 11); it runs.
#   F   on a display: THE FORM. OK and Apply write a line without a cell when the cell was left
#       alone, and one that names the cell when the form changed it; that line given again
#       makes the same device. The form itself does what it did (the ticked box included).
#       With the session log on, the line is read from the log file too.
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
set scratch [test_scratch replayed_form_line_2168]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder: tb with two resistors between labelled nets
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 100 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin} 100 30 0 0 {name=l2 lab=B}
C {devices/res} 300 0 0 0 {name=R2 value=1k}
C {devices/lab_pin} 300 -30 0 0 {name=l3 lab=B}
C {devices/lab_pin} 300 30 0 0 {name=l4 lab=0}"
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

proc fresh {} {
  catch {if {[winfo exists .dialog]} { catch {slickprop::cancel} ; catch {destroy .dialog} }}
  xschem set_modify 0
  xschem clear force
  wfile $::TB $::TBTEXT
  xschem load $::TB
  xschem unselect_all
  set ::no_change_attrs 0
}
# what a device is: its value, its cell, and whether the cell is one xschem has (its type)
proc dev {nm} {
  set t {} ; catch {set t [xschem getprop instance $nm cell::type]}
  return [list [xschem getprop instance $nm value] [xschem getprop instance $nm cell::name] $t]
}
proc id {nm} { return [xschem instance_id $nm] }
# the netlist's line of a device, as the simulator would be given it
proc netline {nm} {
  set out {}
  catch {
    xschem netlist
    foreach l [split [rfile [file join $::netlist_dir tb.spice]] \n] { if {[string match "$nm *" $l]} { set out $l } }
  }
  return $out
}
# a file of lines given to the door: {what the door answered, what it said}
if {$GUI} { catch {ciw_create} }
set ::ERRLINES {}
proc door {lines} {
  wfile $::LINES [join $lines \n]
  if {$::GUI && [winfo exists .ciw.l.t]} { set c0 [.ciw.l.t index end-1c] }
  set r [replay_action_log_run $::LINES]
  set said {}
  if {$::GUI && [winfo exists .ciw.l.t]} {
    foreach l [split [.ciw.l.t get $c0 end-1c] \n] { if {[string match {# replay*} $l]} { lappend said $l } }
  }
  return [list $r $said]
}
proc line {nm new old args} { return [concat [list xschem apply_properties current [id $nm] $new $old 1] $args] }

if {[catch {

# ── K: THE LINE KEEPS THE CELL, both arms ──────────────────────────────────────
group K {
  fresh
  set ::symbol {}
  set r [door [list [line R1 {name=R1 value=2k} {name=R1 value=1k}]]]
  check "K1 no form was opened in this xschem: the line sets the value, the device keeps its cell (a resistor xschem has), the door answers 1, the netlist holds the device with the new value" \
    [list [lindex $r 0] [dev R1] [xschem get modified] [regexp {^R1 A B 2k} [netline R1]]] \
    [list 1 {2k devices/res resistor} 1 1]
  xschem undo
  check "K2 one `u` gives the step back: the value and the cell" [dev R1] {1k devices/res resistor}

  fresh
  set ::symbol devices/capa
  set r [door [list [line R1 {name=R1 value=2k} {name=R1 value=1k}]]]
  check "K3 another cell's form was opened last (its Symbol field is in the variable): the device keeps its own cell" \
    [list [lindex $r 0] [dev R1] [dev R2]] [list 1 {2k devices/res resistor} {1k devices/res resistor}]

  fresh
  set ::symbol {}
  set r [door [list [line R1 {name=R1 value=2p} {name=R1 value=1k} devices/capa]]]
  check "K4 a line that names another cell: the device is that cell, with the line's value" \
    [list [lindex $r 0] [dev R1] [dev R2]] [list 1 {2p devices/capa capacitor} {1k devices/res resistor}]
  xschem undo
  check "K5 one `u` gives the cell back" [dev R1] {1k devices/res resistor}

  # a script's own call: the variable is not read there either
  fresh
  set ::symbol devices/capa
  set a [xschem apply_properties current [id R1] {name=R1 value=2k} {name=R1 value=1k} 1]
  check "K6 the command called by a script with another cell in the variable: answered 1, the device keeps its cell" \
    [list $a [dev R1]] [list 1 {2k devices/res resistor}]
  fresh
  set ::symbol devices/res
  set a [xschem apply_properties current [id R1] {name=R1 value=2k} {name=R1 value=1k} 1]
  check "K7 ...and with the instance's own cell in the variable, as the tree's suites call it: the same" \
    [list $a [dev R1]] [list 1 {2k devices/res resistor}]
  set ::symbol {}
}

# ── S: THE TICKED BOX OF AN EARLIER FORM, both arms ────────────────────────────
group S {
  fresh
  set ::symbol devices/res
  set ::no_change_attrs 1
  set r [door [list [line R1 {name=R1 value=2k} {name=R1 value=1k}]]]
  set ::no_change_attrs 0
  check "S1 the box `No change properties` was left ticked: the replayed line still sets its value" \
    [list [lindex $r 0] [dev R1]] [list 1 {2k devices/res resistor}]
}

# ── I: THE LINE MUST FIND ITS OWN INSTANCE, both arms ──────────────────────────
group I {
  fresh
  set ::symbol {}
  set l [list xschem apply_properties current 999999 {name=R1 value=2k} {name=R1 value=1k} 1]
  set r [door [list $l]]
  check "I1 a line whose number is no instance of this sheet: nothing changes, the door answers 0" \
    [list [lindex $r 0] [dev R1] [dev R2] [xschem get modified]] \
    [list 0 {1k devices/res resistor} {1k devices/res resistor} 0]
  if {$GUI} {
    check "I1b ...and the Command window names the line's instance, says that nothing changed, and names the way out" \
      [lindex [lindex $r 1] 0] \
      "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (R1, number 999999) is not on this sheet under that number; the line changed nothing. The numbers are those of the session that wrote the log: replay it in an xschem started the same way"
  } else {
    puts "skip: I1b the door's sentence in the Command window (no display)"
  }
  # the number of R2 with the old text of R1: a sheet loaded another time gives numbers anew
  set l [list xschem apply_properties current [id R2] {name=R1 value=2k} {name=R1 value=1k} 1]
  set r [door [list $l]]
  check "I2 a line whose number is ANOTHER instance on this sheet: that instance is not edited, the door answers 0" \
    [list [lindex $r 0] [dev R1] [dev R2] [xschem get modified]] \
    [list 0 {1k devices/res resistor} {1k devices/res resistor} 0]
  # a script and the form are answered as ever
  set a [list [catch {xschem apply_properties current 999999 {name=R1 value=2k} {name=R1 value=1k} 1} m] $m]
  check "I3 the command called by a script with a number that is no instance: answered -1, no raise" $a {0 -1}
  # ...also while a replay of the door waits: the form's call is made by a proc, not by a line of the file
  proc t_form_call {} { return [list [catch {xschem apply_properties current 999999 {name=R1 value=2k} {name=R1 value=1k} 1} m] $m] }
  set ::replay_quit(live) 1
  set a [t_form_call]
  set ::replay_quit(live) 0
  check "I4 the same call made by a proc while the door's replay is under way (the form used while a line of the replay waits): answered -1, no raise" $a {0 -1}

  # THE LINE'S OWN DEVICE MET AGAIN IS NOT STOPPED: it has the line's NEW name (the sheet as
  # the session saved it after a rename; the same log given a second time)
  fresh
  set ::symbol {}
  set n2 [id R2]
  set i2 [xschem instance_index $n2]
  set ren [list xschem apply_properties current $n2 {name=R22 value=1k} {name=R2 value=1k} 1]
  set ed  [list xschem apply_properties current $n2 {name=R22 value=5k} {name=R22 value=1k} 1]
  set r1 [door [list $ren]]
  set r2 [door [list $ren $ed]]
  set r3 [door [list $ren $ed]]
  check "I5 a rename's line met again (its device already has the line's NEW name): not stopped; the door answers 1 each time, the lines after the rename are applied, the device keeps its cell, the other device is untouched" \
    [list [lindex $r1 0] [lindex $r2 0] [lindex $r3 0] [xschem getprop instance $i2 name] [xschem getprop instance $i2 value] [xschem getprop instance $i2 cell::name] [dev R1]] \
    [list 1 1 1 R22 5k devices/res {1k devices/res resistor}]
  # AN OLD TEXT THAT NAMES NOTHING (a line written or cut by hand: changed fields only)
  fresh
  set n1 [id R1]
  set i1 [xschem instance_index $n1]
  set r [door [list [list xschem apply_properties current $n1 {value=5k} {value=1k} 1]]]
  check "I6 a line whose old text holds no name: not stopped, it is applied to its number; the door answers 1, the device keeps its cell, the other device is untouched" \
    [list [lindex $r 0] [xschem getprop instance $i1 value] [xschem getprop instance $i1 cell::name] [dev R2]] \
    [list 1 5k devices/res {1k devices/res resistor}]
  # THE STOPS THAT STAY: no instance under the number; a device of a THIRD name there (neither
  # the line's old name nor its new one) while no device of the old name is on the sheet
  fresh
  set r [door [list [list xschem apply_properties current 999999 {value=5k} {value=1k} 1]]]
  set r2 [door [list [list xschem apply_properties current [id R2] {name=R9 value=2k} {name=R7 value=1k} 1]]]
  check "I7 the stops that stay: an old text with no name and a number that is no instance; a device of a THIRD name (R2 under the number, the line's old text says R7 and its new text R9, no R7 on the sheet): the door answers 0 both times, nothing changes" \
    [list [lindex $r 0] [lindex $r2 0] [dev R1] [dev R2] [xschem get modified]] \
    [list 0 0 {1k devices/res resistor} {1k devices/res resistor} 0]
  set TAIL "The numbers are those of the session that wrote the log: replay it in an xschem started the same way"
  if {$GUI} {
    check "I7b ...and each sentence says what is so: the first names no name and says the number is not on the sheet; the second states the two names and that the replay cannot tell whether they are one device" \
      [list [lindex [lindex $r 1] 0] [lindex [lindex $r2 1] 0]] \
      [list "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (no name, number 999999) is not on this sheet under that number; the line changed nothing. $TAIL" \
            "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (R7, number [id R2]): the device this sheet has under that number is named R2, and the replay cannot tell whether it is the same device; the line changed nothing and the replay stopped here. $TAIL"]
  } else {
    puts "skip: I7b the two sentences in the Command window (no display)"
  }

  # AN EARLIER LINE OF A DEVICE MET AGAIN AFTER ITS LATER RENAME: an edit of R1, then its
  # rename to R9, then an edit of R2; the log given twice. The second time the first line
  # meets R9 under its number: the replay cannot tell that it is the line's own device, and
  # stops there. (The code before the round replayed it to the session's end.)
  fresh
  set n1 [id R1]
  set i1 [xschem instance_index $n1]
  set er [list [list xschem apply_properties current $n1 {name=R1 value=2k} {name=R1 value=1k} 1] \
               [list xschem apply_properties current $n1 {name=R9 value=2k} {name=R1 value=2k} 1] \
               [list xschem apply_properties current [id R2] {name=R2 value=8k} {name=R2 value=1k} 1]]
  set r1 [door $er]
  set end1 [list [xschem getprop instance $i1 name] [xschem getprop instance $i1 value] [dev R2]]
  set r2 [door $er]
  check "I8 an edit, then the rename of the same device, the log given a SECOND time: the first time the door answers 1 and the sheet is the session's end; the second time it answers 0 at the first line, and the stopped line changed nothing (the device keeps its later name and its value, the other device its value)" \
    [list [lindex $r1 0] $end1 [lindex $r2 0] [list [xschem getprop instance $i1 name] [xschem getprop instance $i1 value] [dev R2]]] \
    [list 1 {R9 2k {8k devices/res resistor}} 0 {R9 2k {8k devices/res resistor}}]
  if {$GUI} {
    check "I8b ...and the sentence states the name the line was written for, the name the sheet's device under that number has, that the replay cannot tell, that the line changed nothing and that the replay stopped there; no word says the device is another one" \
      [lindex [lindex $r2 1] 0] \
      "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (R1, number $n1): the device this sheet has under that number is named R9, and the replay cannot tell whether it is the same device; the line changed nothing and the replay stopped here. $TAIL"
  } else {
    puts "skip: I8b the sentence in the Command window (no display)"
  }

  # THE LINE'S OWN DEVICE STANDS UNDER ANOTHER NUMBER: the session's line renamed R1 to R2
  # with a new value; on this sheet its number holds a device that is named R2 already, and
  # R1 is another device. It used to pass with no word onto the wrong device.
  fresh
  set r [door [list [list xschem apply_properties current [id R2] {name=R2 value=9k} {name=R1 value=1k} 1]]]
  check "I9 a rename's line whose number holds ANOTHER device that has the line's new name already, while the device of the line's old name stands under another number: stopped before anything is taken for the line's own; the door answers 0, R2 keeps its value, R1 is untouched" \
    [list [lindex $r 0] [dev R2] [dev R1] [xschem get modified]] \
    [list 0 {1k devices/res resistor} {1k devices/res resistor} 0]
  if {$GUI} {
    check "I9b ...and the sentence states the line's name, the number that name stands under in this sheet, and the name under the line's number" \
      [lindex [lindex $r 1] 0] \
      "# replay STOPPED in {$LINES}: xschem apply_properties: the instance of this line (R1, number [id R2]) stands under number [id R1] in this sheet, and the device under number [id R2] is named R2; the line changed nothing and the replay stopped here. $TAIL"
  } else {
    puts "skip: I9b the sentence in the Command window (no display)"
  }
}

# ── P: A SECOND XSCHEM, both arms ──────────────────────────────────────────────
# One xschem (no display) makes a session's edits with its own numbers and writes each line
# as the form writes it; a FRESH xschem, started the same way, is given the file through the
# door, and its sheet is read THERE. Then a third one, on the sheet as the session SAVED it.
# Each child runs under `timeout 60`; a stall is status 124. Returns {status, report lines}.
proc child {tag tbfrom body} {
  set dir [file join $::scratch $tag] ; file delete -force $dir ; file mkdir $dir
  if {$tbfrom eq {}} { wfile [file join $dir tb.sch] $::TBTEXT } else { file copy -force $tbfrom [file join $dir tb.sch] }
  set pre [string map [list @DIR@ $dir @DEFS@ [file join $::scratch library.defs]] {
set d {@DIR@}
set no_recent_files 1 ; set ::autosave_backup 0
set ::XSCHEM_LIBRARY_DEFS {@DEFS@} ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
# every resistor-born device of the sheet: its name, value, cell and the cell's type
proc sheet {} {
  set o {} ; set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    set nm [xschem getprop instance $i name]
    if {![string match R* $nm]} continue
    set t {} ; catch {set t [xschem getprop instance $i cell::type]}
    lappend o [list $nm [xschem getprop instance $i value] [xschem getprop instance $i cell::name] $t]
  }
  return [lsort $o]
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
  set END {{R1 2k devices/res resistor} {R22 4p devices/capa capacitor}}
  set ses [child p_session {} {
set f [open [file join $d session.log] w] ; puts $f "# xschem action log"
proc w {args} { puts $::f $args ; uplevel #0 $args }
w xschem apply_properties current [xschem instance_id R1] {name=R1 value=2k} {name=R1 value=1k} 1
w xschem apply_properties current [xschem instance_id R2] {name=R22 value=1k} {name=R2 value=1k} 1
w xschem apply_properties current [xschem instance_id R22] {name=R22 value=3p} {name=R22 value=1k} 1 devices/capa
w xschem apply_properties current [xschem instance_id R22] {name=R22 value=4p} {name=R22 value=3p} 1
close $f
rep [sheet]
xschem save
}]
  set LOG [file join $scratch p_session session.log]
  set rpl [string map [list @LOG@ $LOG] {
set r [replay_action_log_run {@LOG@}]
rep "door $r modified [xschem get modified]"
rep [sheet]
}]
  set fr [child p_fresh {} $rpl]
  check "P1 A SECOND XSCHEM: the lines one xschem wrote (an edit, a rename, a cell change, an edit by the new name), given through the door to a FRESH xschem started the same way: the door answers 1 and the sheet read there is the session's end (each device its value, its cell, a cell xschem has)" \
    [list [lindex $ses 0] [lindex $ses 1] [lindex $fr 0] [lindex $fr 1]] \
    [list 0 [list $END] 0 [list {door 1 modified 1} $END]]
  set sv [child p_saved [file join $scratch p_session tb.sch] $rpl]
  check "P2 ...and given to a fresh xschem on the sheet AS THE SESSION SAVED IT (the device already has the rename's new name): the rename's line is not stopped, the door answers 1, the sheet is the session's end" \
    [list [lindex $sv 0] [lindex $sv 1]] [list 0 [list {door 1 modified 1} $END]]
}

# ── F: THE FORM, on a display ──────────────────────────────────────────────────
# (a fresh xschem has the variable `symbol`, empty: the rows above and below set it so)
if {!$GUI} {
  puts "skip: F1 F2 F3 F4 F5 F6 F7 the form's OK and Apply (no display)"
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
  proc new_cell {c} { .dialog.f1.e2 delete 0 end ; .dialog.f1.e2 insert 0 $c ; slickprop::on_identity_changed ; settle }
  # the lines the form writes: the seam every OK and Apply goes through
  set ::WROTE {}
  rename ::slickprop::log_apply ::slickprop::t_log_apply
  proc ::slickprop::log_apply {l} { lappend ::WROTE $l ; return [::slickprop::t_log_apply $l] }
  # ...and, with the session log on, the log file's own new lines of the command
  set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
  proc log_mark {} { if {$::LOG ne {} && [file exists $::LOG]} { set ::T_L0 [file size $::LOG] } }
  proc log_lines {} {
    set fd [open $::LOG r] ; seek $fd $::T_L0 ; set t [read $fd] ; close $fd
    set out {} ; set cmd {}
    foreach l [split $t \n] {
      if {$cmd eq {} && [string match {#*} $l]} continue
      append cmd $l \n
      if {[info complete $cmd]} {
        if {[string match {xschem apply_properties *} $cmd]} { lappend out [string trimright $cmd \n] }
        set cmd {}
      }
    }
    return $out
  }
  set LOGGED [expr {$LOG ne {} && [file exists $LOG]}]

  fresh ; set ::WROTE {} ; log_mark
  set up [form_on R1] ; type_into value 3k ; .dialog.fb.ok invoke ; settle
  set w [lindex $::WROTE 0]
  check "F1 OK with a value typed and the cell left alone: the sheet has the value and the cell; one line, without a cell" \
    [list $up [dev R1] [llength $::WROTE] [llength $w] [lrange $w 0 2]] \
    [list 1 {3k devices/res resistor} 1 7 {xschem apply_properties current}]
  if {$LOGGED} {
    # issue 2228: in the file the words the form built stand first; behind them the cell the device is of (the form named none), `-of` with the cell it had and `-at` with its place
    check "F1b the session log holds that line, word for word, and behind it the device's cell, `-of` with that cell and `-at` with the device's place" [log_lines] [list [concat $w [list devices/res -of devices/res -at 100 0]]]
  } else {
    puts "skip: F1b F3b the line read from the session log's file (no session log on this arm)"
  }

  fresh ; set ::WROTE {} ; log_mark
  set up [form_on R1] ; new_cell devices/capa ; .dialog.fb.ok invoke ; settle
  set w [lindex $::WROTE 0]
  set d1 [dev R1]
  check "F2 OK after the form's Symbol field was given another cell: the device is that cell; one line, and its last word names the cell" \
    [list $up [lrange $d1 1 2] [llength $::WROTE] [llength $w] [lindex $w end]] \
    [list 1 {devices/capa capacitor} 1 8 devices/capa]
  if {$LOGGED} { check "F3b the session log holds that line, word for word (the cell the form gave is its eighth word), and behind it `-of` with the cell the device had BEFORE and `-at` with its place" [log_lines] [list [concat $w [list -of devices/res -at 100 0]]] }
  # that line given again: after `u` (the resistor is back) and with a third cell's form opened last
  xschem undo ; xschem unselect_all
  set back [dev R1]
  set ::symbol devices/ind
  set r [door [list $w]]
  check "F3 that line given again after `u`, with a third cell in the variable: the same device as the form made" \
    [list $back [lindex $r 0] [dev R1]] [list {1k devices/res resistor} 1 $d1]

  fresh ; set ::WROTE {}
  set up [form_on R2] ; type_into value 4k ; .dialog.fb.apply invoke ; settle
  set still [winfo exists .dialog]
  catch {slickprop::cancel} ; settle
  set w [lindex $::WROTE 0]
  check "F4 Apply with a value typed: the sheet has it, the form stays up, one line without a cell; given again on a fresh load it sets the value and keeps the cell" \
    [list $up $still [dev R2] [llength $::WROTE] [llength $w]] [list 1 1 {4k devices/res resistor} 1 7]
  fresh ; set ::symbol {}
  set r [door [list [lreplace $w 3 3 [id R2]]]]
  check "F5 ...that line given again on a fresh load (its number set to the device's new one), no form opened: the value is set and the cell kept" \
    [list [lindex $r 0] [dev R2]] [list 1 {4k devices/res resistor}]

  # THE BOX `No change properties`, ticked in the form: the form does what it did
  fresh ; set ::WROTE {}
  set up [form_on R1] ; set ::no_change_attrs 1 ; type_into value 5k ; .dialog.fb.ok invoke ; settle
  check "F6 the box ticked, a value typed, OK: the value is not written and no line is" \
    [list $up [dev R1] [llength $::WROTE] [xschem get modified]] [list 1 {1k devices/res resistor} 0 0]
  fresh ; set ::WROTE {}
  set p0 [xschem getprop instance R1]
  set up [form_on R1] ; set ::no_change_attrs 1 ; new_cell devices/capa ; .dialog.fb.ok invoke ; settle
  set ::no_change_attrs 0
  set w [lindex $::WROTE 0]
  set d1 [list [xschem getprop instance R1] [xschem getprop instance R1 cell::name]]
  xschem undo ; xschem unselect_all ; set ::symbol {}
  set r [door [list $w]]
  check "F7 the box ticked and another cell given, OK: the cell changes and the attributes stay; the line names the cell, and given again after `u` it makes the same device" \
    [list $up $d1 [llength $::WROTE] [lindex $w end] [lindex $r 0] [list [xschem getprop instance R1] [xschem getprop instance R1 cell::name]]] \
    [list 1 [list $p0 devices/capa] 1 devices/capa 1 $d1]

  rename ::slickprop::log_apply {} ; rename ::slickprop::t_log_apply ::slickprop::log_apply
}
}

# ── Z: THE VARIABLE UNSET, both arms; last, because the code before ended xschem here ──
group Z {
  fresh
  unset -nocomplain ::symbol
  set a [xschem apply_properties current [id R1] {name=R1 value=2k} {name=R1 value=1k} 1]
  check "Z1 the command with the variable `symbol` unset (a script that never opened a form and unset it): answered 1, the device keeps its cell, xschem is alive" \
    [list $a [dev R1]] [list 1 {2k devices/res resistor}]
  set ::symbol {}
}

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { set ::no_change_attrs 0 }
catch { fresh }
catch { xschem set_modify 0 }
t_finish
