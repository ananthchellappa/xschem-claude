# test_level_file_of_another_session_1999.tcl -- issue 1999: two xschem on one bench, this one a
# level down: the way back up, Quit's `Yes` and a close look at the autosave file of the level
# above before they take it or remove it.
#
# The user's answers of 8 December 2026: "The way back up and Quit's `Yes` for a level above
# look at the file before they take it, and say so when it is no longer this window's" and "The
# close looks at the file of each level above as it now does at the sheet on screen".
#
# The other xschem is a REAL one, still running (the way of rows J1 of
# tests/headless/test_quit_asks_first_1978.tcl): it loads the bench, deletes one device, which
# puts its sheet into the bench's autosave file, and stays alive.
#
#   U   both arms: THE WAY BACK UP. This window deletes V1 on the bench and goes down; the
#       other xschem deletes R1 on the bench. Up: this window shows its OWN bench (V1 gone,
#       R1 there), flagged; the other session's file is as it was, byte for byte; the sentence
#       names the cell and the file. The next way down is refused (issue 1951's rule for a file
#       that is not this window's), File > Reload gives the saved sheet, and neither touches
#       the other session's file. Also: the cures the sentence names, followed; a save
#       after the other session saved the cell; two levels; ASE-L's trip to the bench.
#   Q   both arms: QUIT'S AND CTRL-W'S Yes FOR THE BENCH from inside the block: the cell on
#       the disk holds THIS window's edit.
#   N   both arms: THE No FACE. Quit and Ctrl-w, No for the block and No for the bench: the
#       other session's file is as it was. On a display: the OK of a close's question
#       (`UNSAVED data: want to exit?`) from inside the block.
#   L   both arms: THE BYTES CANNOT BE READ BACK (the session's temporary folder takes no
#       file; no bytes were kept): the bench is shown as saved, the sentence says so and how
#       to get the bytes this window still holds, the other session's file is as it was, and
#       a Quit or a Ctrl-w answered Yes for the bench STOPS there.
#   G   both arms: THE FILE GONE WITHOUT THIS XSCHEM'S DOING, OR NOT TO BE READ: the bytes
#       are shown with the mark and the sentence says so. With a real second xschem: both
#       sessions a level down and Quit Yes here; the other session's File > Save. One xschem:
#       the file removed behind its back; the file unreadable.
#   J   both arms: THE CLOSE FROM INSIDE THE BLOCK WHEN THE BENCH'S FILE IS GONE (the other
#       session's Quit, Yes, removed it): File > Quit Xschem and Ctrl-w ask about the bench
#       before anything is closed; Cancel, No, Yes, and a Yes whose save is then refused. On a
#       display: the window's close button, the box of a close, a tab's own close, Quit
#       pressed in another tab.
#   K   both arms: A REMOVAL OF AN AUTOSAVE FILE THIS XSCHEM MAKES FROM TCL is told to the
#       engine (a close's later removal; on a display the No of the offer of an earlier
#       session's file, and the two guards in front of them); ASE-L's refusal with the
#       autosave off says where such a bench's edits are.
#   W   both arms: THE PRODUCT'S WALKS from the bench that came back (the traversal, Create
#       device OP .save file, SKY130's Create FET .save file, ASE-L's netlist): refused as the
#       way down is; nothing is written over the other session's file. On a display: the
#       doors into a new tab (Alt-e) likewise.
#   O   ONE XSCHEM ALONE IS AS BEFORE: the way up, the Yes, the No and the OK with nobody else
#       on the bench. On a display, a second TAB of this session that wrote the bench's file
#       or saved the bench: since issue 2040 the first tab shows its OWN bench and says so, as
#       beside another session (tests/headless/test_tab_way_up_shows_own_bench_2040.tcl).
#
# `exit` is a stand-in that counts. Every wait is a poll with a bound. Rows read the sheet, the
# level and the FILES beside the cells from disk.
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

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch level_file_1999]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
# issue 2102: the way up's short forms say `tab` wherever the schematic window shows tabs (the
# main window with its tab strip); `window` in a window of its own and with no display
proc b2102 {s} {
  set w window
  if {$::GUI && [winfo exists .tabs] && ![catch {xschem get top_path} t] && $t eq {}} { set w tab }
  return [string map [list @W@ $w] $s]
}
# issue 2198: the whole sentences say the same word: a pattern written with `this window` is
# read with `this tab` wherever the short form says `tab`
proc b2198 {s} {
  if {[b2102 @W@] ne {tab}} { return $s }
  return [string map [list {This window} {This tab} {this window} {this tab}] $s]
}
# the Command window as the user has it, so that what it shows can be read (U2b, G2b)
if {$GUI && ![winfo exists .ciw.l.t]} { catch {ciw_create} ; catch {update} }

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (R1).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
wfile [file join $scratch leaf.sym] $t
set LEAFTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R9 value=9k}"
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {colib/leaf.sym} 400 0 0 0 {name=x2}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 0
set TB   [file join $scratch tb.sch]
set BLK  [file join $scratch blk.sch]
set LEAF [file join $scratch leaf.sch]
set TBB  [file join $scratch tb~.sch]
set BLKB [file join $scratch blk~.sch]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
  }
  return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc saved_has {file nm} { return [regexp "name=$nm\\M" [rbin $file]] }
proc bak_names {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc parts {} { return [lsort [glob -nocomplain -directory $::scratch -tails .*.part]] }
proc kept {f theirs} { return [expr {$theirs ne {} && [file exists $f] && [rbin $f] eq $theirs}] }
proc one_window {} {
  foreach w [xschem windows] {
    set p [lindex $w 0]
    if {$p eq {.drw}} continue
    catch {xschem new_schematic switch $p {} 0}
    # up to its top sheet first: a tab inside a block holds the marks of the sheets above
    set guard 0
    while {![catch {xschem get currsch} l] && $l > 0 && [incr guard] < 20} { catch {xschem set_modify 0} ; catch {xschem go_back 0} }
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $p {} 0}
  }
  catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {} {
  one_window
  set guard 0
  while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
  xschem set_modify 0
  xschem clear force
  catch {file attributes $::scratch -permissions 0755}
  foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
  foreach f [glob -nocomplain -directory $::scratch .*.part] { file delete -force $f }
  wfile $::TB $::TBTEXT ; wfile $::BLK $::BLKTEXT ; wfile $::LEAF $::LEAFTEXT
  foreach f [list $::TB $::BLK $::LEAF] { file mtime $f [expr {[clock seconds] - 100}] }
  set ::autosave_backup 1
  set ::descend_readonly 0
  set ::way_up_file {} ; set ::way_up_file_msg {} ; set ::way_up_file_brief {}
  xschem load $::TB
  xschem unselect_all
  return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }

# THE OTHER XSCHEM: it loads the sheet, deletes one device (its first edit puts its sheet into
# the autosave file, over this session's), says so in a flag file and stays alive, taking
# commands (other_do); it ends by itself after a minute. Returns its process number.
proc other_xschem {sheet inst {more {}}} {
  set child [file join $::scratch other_1999.tcl]
  set flag  [file join $::scratch other_1999.flag]
  file delete -force $flag $flag.cmd $flag.res
  wfile $child "set ::autosave_backup 1
set no_recent_files 1
set ::XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir {$::netlist_dir}
set ::descend_readonly 0
proc idx {nm} { set n \[xschem get instances\] ; for {set i 0} {\$i < \$n} {incr i} { if {!\[catch {xschem getprop instance \$i name} got\] && \$got eq \$nm} { return \$i } } ; return -1 }
proc has {nm} { expr {\[idx \$nm\] >= 0} }
proc sheet {} { set w {} ; catch {set w \$::way_up_file} ; list \[xschem get currsch\] \[file tail \[xschem get schname\]\] V1=\[has V1\] R1=\[has R1\] mark=\[xschem get modified\] said=\$w }
xschem load {$sheet}
xschem unselect_all
xschem select instance $inst
xschem delete
$more
proc t_poll {} {
  if {\[file exists {$flag.cmd}\]} {
    set f \[open {$flag.cmd}\] ; set c \[read \$f\] ; close \$f ; file delete -force {$flag.cmd}
    catch {uplevel #0 \$c} r
    set f \[open {$flag.res.tmp} w\] ; puts -nonewline \$f \$r ; close \$f ; file rename -force {$flag.res.tmp} {$flag.res}
  }
  after 100 t_poll
}
after 100 t_poll
set f \[open {$flag} w\] ; puts \$f \[xschem get modified\] ; close \$f
after 60000 {exit 0}
vwait ::forever_1999"
  set pid [exec [info nameofexecutable] --nogui -q --nolog --script $child >& [file join $::scratch other_1999.out] < /dev/null &]
  for {set i 0} {$i < 600 && ![file exists $flag]} {incr i} { after 100 }
  after 200
  return $pid
}
# the other xschem runs `script` (a File > Save there, its own way down or up); its answer,
# or NOANSWER after a bound
proc other_do {script} {
  set flag [file join $::scratch other_1999.flag]
  file delete -force $flag.res
  wfile $flag.cmd.tmp $script ; file rename -force $flag.cmd.tmp $flag.cmd
  for {set i 0} {$i < 300 && ![file exists $flag.res]} {incr i} { after 100 }
  if {![file exists $flag.res]} { return NOANSWER }
  after 50
  set r [string trim [rbin $flag.res]]
  file delete -force $flag.res
  return $r
}
# the other xschem is told to save its sheet (File > Save there); 1 when it has
proc other_saves {} { return [expr {[other_do {xschem save ; xschem get modified}] eq {0}}] }
proc stop_other {pid} {
  catch {exec kill $pid}
  foreach e {tcl flag out flag.cmd flag.res flag.cmd.tmp flag.res.tmp} { file delete -force [file join $::scratch other_1999.$e] }
}
# this window deletes V1 on the bench and goes down (the block edited too when `blk` is 1);
# the other xschem deletes R1 on the bench. Leaves ::PID, ::MINE (this window's file as it
# left it) and ::THEIRS (the file as the other xschem wrote it).
proc two_on_the_bench {{blk 0}} {
  fresh ; del V1 ; down x1
  if {$blk} { del R1 }
  set ::MINE [rbin $::TBB]
  set ::PID [other_xschem $::TB R1]
  set ::THEIRS {} ; catch {set ::THEIRS [rbin $::TBB]}
  return [expr {$::THEIRS ne {} && $::THEIRS ne $::MINE}]
}

# THE LEFT DOOR (rows J). This window deletes V1 on the bench and goes down (`prep`); another
# xschem deletes R1 on the bench, goes down too, and its File > Quit Xschem is answered Yes
# there: its sheet is in the cell, its save has removed the bench's autosave file, and that
# process is ended. Ordered by its answer file (other_do), never by a wait. Leaves ::CELL1, the
# cell as that session saved it. Returns what the disk and this window say then.
proc other_quit_yes {{prep {fresh ; del V1 ; down x1}}} {
  uplevel #0 $prep
  set ::PID [other_xschem $::TB R1 "xschem unselect_all\nxschem select instance \[idx x1\]\nxschem descend\nxschem unselect_all"]
  set q [other_do {
    rename ::ask_save ::t_ask ; proc ::ask_save {args} { return yes }
    rename ::exit ::t_exit ; proc ::exit {args} { return }
    catch {quit_xschem}
    rename ::exit {} ; rename ::t_exit ::exit
    rename ::ask_save {} ; rename ::t_ask ::ask_save
    list [xschem get currsch] [xschem get modified]
  }]
  stop_other $::PID
  set ::CELL1 [rbin $::TB]
  return [list $q [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] [at]]
}
set LEFT [list {0 0} 1 0 {} {1 blk.sch}]
# what the disk holds: the cell as the other session saved it (1), and the autosave files
proc disk {} { return [list [expr {[rbin $::TB] eq $::CELL1}] [bak_names]] }

# THE STAND-INS that record: `Ask Save`, the editor's older box, the alert and the end of
# xschem. Each question takes the next of ::ANSWERS; with none left: Cancel.
set ::ASKED {} ; set ::ANSWERS {} ; set ::EXITS 0 ; set ::ALERTS {}
proc t_next {} {
  if {![llength $::ANSWERS]} { return {} }
  set a [lindex $::ANSWERS 0] ; set ::ANSWERS [lrange $::ANSWERS 1 end]
  return $a
}
rename ::ask_save ::t_real_ask_save
proc ::ask_save {{ask {save file?}} {cancel 1}} {
  set cell {} ; regexp {"([^"]*)"} $ask -> cell
  lappend ::ASKED save:$cell
  set a [t_next]
  return [expr {$a eq {cancel} ? {} : $a}]
}
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::t_real_box }
proc ::tk_messageBox {args} {
  set m {} ; catch { set m [dict get $args -message] }
  lappend ::ASKED box:[lindex [split $m :] 0]
  set a [t_next]
  return [expr {$a eq {no} || $a eq {yes} || $a eq {ok} ? {ok} : {cancel}}]
}
# issue 2453: the save of these rows is a hand's; a script's is not asked and writes nothing over a changed file
proc ::save_file_changed_ask {f told} { if {$told} { return yes } ; return [save_changed_file_box [save_file_changed_words $f]] }
rename ::exit ::t_real_exit
proc ::exit {args} { incr ::EXITS ; return }
if {[llength [info commands ::alert_]]} { rename ::alert_ ::t_real_alert }
proc ::alert_ {args} { lappend ::ALERTS [string map [list \n { }] [lindex $args 0]] ; return 1 }
proc press {answers script} {
  set ::ASKED {} ; set ::ANSWERS $answers ; set ::EXITS 0 ; set ::ALERTS {}
  if {[catch {uplevel #0 $script} r]} { return "RAISED:$r" }
  catch {update}
  set ::ANSWERS {}
  return [list $::ASKED $::EXITS]
}
# how often xschem ended; without a display quit_xschem's teardown asks Tk for a window and
# raises, as it always did: the rows then read what the answers did to the sheets and files
proc ended {r} {
  if {!$::GUI} { return no-display }
  return [lindex $r 1]
}
set END1 [expr {$GUI ? 1 : {no-display}}]
set END0 [expr {$GUI ? 0 : {no-display}}]
proc said {} {
  set m {} ; catch {set m $::way_up_file_msg}
  set w {} ; catch {set w $::way_up_file}
  return [list $w [string match [b2198 {Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this window wrote when it went down:*}] $m]]
}

if {[catch {

# ── U: THE WAY BACK UP ──────────────────────────────────────────────────────────
group U {
  set two [two_on_the_bench]
  set ::ALERTS {}
  # the keyboard on the sheet before the way up, read again after it (U2c)
  if {$GUI} {
    for {set i 0} {$i < 40} {incr i} {
      catch {focus -force .drw} ; update ; after 50 ; update
      if {[focus] eq {.drw}} break
    }
  }
  set ::FOCUS0 {} ; catch {set ::FOCUS0 [focus]}
  catch {.ciw.l.t configure -state normal ; .ciw.l.t delete 1.0 end ; .ciw.l.t configure -state disabled}
  xschem go_back 1
  catch {update}
  check "U1 this window deleted V1 on the bench and went down; another xschem, still running, deleted R1 on the bench; the way back up: the window shows its OWN bench (V1 gone, R1 there) with its mark, the other xschem's file is as it was, byte for byte, no part file is left, and one sentence says whose the file is" \
    [list $two [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [bak_names] [parts] [said]] \
    [list 1 {0 tb.sch} 0 1 1 1 tb~.sch {} {kept 1}]
  check "U2 the sentence names the two ways out, and the status line's short form names the cell" \
    [list [string match [b2198 {*This window shows 'tb.sch' with its own unsaved edits, as it left them; they are in no file now.*Either save in the other session and take its sheet here (File > Reload, which gives up this window's edits), or close the other session without saving and then File > Save here.*}] $::way_up_file_msg] \
       $::way_up_file_brief] \
    [list 1 [b2102 {See the Command window: 'tb.sch' shows this @W@'s own edits; its autosave file is not this @W@'s.}]]
  puts "note: U the sentence of the way up, as said: $::way_up_file_msg"
  puts "note: U on the status line: $::way_up_file_brief"
  if {!$GUI} {
    puts "skip: U2b U2c the status line and the Command window are read on a display"
  } else {
    set ciw {} ; catch {set ciw [.ciw.l.t get 1.0 end]}
    check "U2b AS SHOWN: the status line's label holds the short form, and the Command window holds the whole sentence, once" \
      [list [.statusbar.1 cget -text] [expr {[string first $::way_up_file_msg $ciw] >= 0}] [regexp -all {Going up: the autosave file of 'tb.sch'} $ciw]] \
      [list $::way_up_file_brief 1 1]
    check "U2c no box is put up for it and nothing takes the keyboard: no alert was raised, no .alert window is there, and the focus is where it was" \
      [list [llength $::ALERTS] [winfo exists .alert] $::FOCUS0 [focus]] [list 0 0 .drw .drw]
  }
  # THE NEXT ACTION: the way down again. Issue 1951's rule for a file that is not this
  # window's: refused, and nothing written over the other xschem's file
  set a [down x1]
  check "U3 the next way down from that bench is refused (the file beside it is not this window's) and the other xschem's file is as it was" \
    [list $a [xschem get descend_error] [has V1] [xschem get modified] [kept $::TBB $::THEIRS]] \
    [list {0 tb.sch} foreign-autosave-file 0 1 1]
  # THE CURE THE SENTENCE NAMES FIRST: File > Reload gives this window's edits up
  reload_discard_backup
  check "U4 File > Reload (answered Yes) there: the bench as saved (V1 and R1 there), no mark, and the other xschem's file is as it was" \
    [list [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS]] \
    [list {0 tb.sch} 1 1 0 1]
  stop_other $::PID

  # THE CURE THE SENTENCE NAMES FIRST, AS IT IS WRITTEN: save in the other session, then File >
  # Reload here
  set two [two_on_the_bench]
  xschem go_back 1
  set sv [other_saves]
  reload_discard_backup
  check "U4b the other xschem saves its sheet, then File > Reload (answered Yes) here: this window shows the cell as the other session saved it (V1 there, R1 gone), no mark, and no autosave file is left" \
    [list $two $sv [at] [has V1] [has R1] [xschem get modified] [bak_names]] \
    [list 1 1 {0 tb.sch} 1 0 0 {}]
  stop_other $::PID

  # THE CURE THE SENTENCE NAMES SECOND: the other session closed without saving, then File >
  # Save here
  set two [two_on_the_bench]
  xschem go_back 1
  stop_other $::PID
  xschem save
  check "U5 the other xschem closed, then File > Save here: the cell on the disk holds this window's edit (no V1, R1 there), no mark" \
    [list $two [saved_has $::TB V1] [saved_has $::TB R1] [xschem get modified]] [list 1 0 1 0]

  # the block edited too, the way up answered No for the block
  set two [two_on_the_bench 1]
  set r [press {no} {xschem go_back 1}]
  check "U6 the block edited too, the way up answered No for the block: the bench is this window's own, and the other xschem's file is as it was" \
    [list $two $::ASKED [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [said]] \
    [list 1 {save:blk} {0 tb.sch} 0 1 1 1 {kept 1}]
  stop_other $::PID

  # the last clause of the sentence: the next edit here is written over the other session's file
  set two [two_on_the_bench]
  xschem go_back 1
  del l3
  check "U7 (what the sentence says of the next edit) an edit on the bench after that way up: the autosave file is this window's sheet now (no V1, R1 there), as for any two sessions on one sheet on screen" \
    [list $two [kept $::TBB $::THEIRS] [saved_has $::TBB V1] [saved_has $::TBB R1] [xschem get modified]] [list 1 0 0 1 1]
  stop_other $::PID

  # WHAT IS LEFT (not judged): a script's quiet way down from the bench that came back
  set two [two_on_the_bench]
  xschem go_back 1
  catch {update}
  xschem unselect_all ; xschem select instance [idx x1]
  set qd [catch {xschem descend 1 2} qr]
  set qat [at]
  xschem go_back 2
  puts "note: U (what is left) after that way up a script's quiet way down (xschem descend 1 2: rc=$qd answer=$qr at=$qat) and a way up again: at=[at] V1-on-the-sheet=[has V1] R1-on-the-sheet=[has R1] mark=[xschem get modified] the other xschem's file kept=[kept $::TBB $::THEIRS]"
  xschem set_modify 0
  stop_other $::PID

  # the autosave switched off inside the block
  set two [two_on_the_bench]
  set ::autosave_backup 0
  xschem go_back 1
  set got [list $two [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [said]]
  set ::autosave_backup 1
  check "U8 the autosave switched off inside the block: the way up is the same" $got [list 1 {0 tb.sch} 0 1 1 1 {kept 1}]
  stop_other $::PID

  # THE OTHER SESSION HAS SAVED THE CELL MEANWHILE and edited on: a save here asks first
  fresh ; del V1 ; down x1
  set ::PID [other_xschem $::TB R1 "xschem save\nxschem unselect_all\nxschem select instance l3\nxschem delete"]
  set ::THEIRS {} ; catch {set ::THEIRS [rbin $::TBB]}
  set cell0 [rbin $::TB]
  xschem go_back 1
  set r [press {cancel} {xschem save}]
  check "U9 the other xschem saved the cell (R1 gone) and edited on; the way up shows this window's own bench, and File > Save here asks first (`Has been changed since opening. Save anyway?`); not answered Yes: the cell on the disk is as the other session saved it, this window keeps its edit and its mark" \
    [list [saved_has $::TB R1] [has V1] [has R1] [llength $::ASKED] [expr {[rbin $::TB] eq $cell0}] [xschem get modified] [kept $::TBB $::THEIRS]] \
    [list 0 0 1 1 1 1 1]
  stop_other $::PID

  # ASE-L'S TRIP to the bench and back (the road of its netlist from inside a block)
  set two [two_on_the_bench]
  set ::TRIP {}
  set rc [catch {ase::with_design_current $::TB {set ::TRIP [list [at] [has V1] [has R1]]}} e]
  puts "note: U11 the trip said: rc=$rc {[string range $e 0 500]} left-above={[expr {[info exists ::ase::hier_left_above_last] ? [string range $::ase::hier_left_above_last 0 400] : {}}]}"
  check "U11 ASE-L's trip from inside the block up to the bench and back, with another xschem's sheet in the bench's autosave file: what the trip reads at the top is this window's own bench (V1 gone, R1 there); the way home is not made over a sheet that is in no file (issue 1957: the trip ends on the bench, with its edit and its mark), and the other xschem's file is as it was" \
    [list $two $::TRIP [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [lindex [said] 0]] \
    [list 1 {{0 tb.sch} 0 1} {0 tb.sch} 0 1 1 1 kept]
  stop_other $::PID

  # TWO LEVELS: the bench and the block both edited, the window in the leaf; the other xschem
  # writes the autosave files of both
  fresh ; del V1 ; down x1 ; del R1 ; down x2
  set ::PID [other_xschem $::TB R1 "xschem load {$::BLK}\nxschem unselect_all\nxschem select instance p1\nxschem delete"]
  set theirs0 {} ; catch {set theirs0 [rbin $::TBB]}
  set theirs1 {} ; catch {set theirs1 [rbin $::BLKB]}
  xschem go_back 1
  set got1 [list [at] [has R1] [has p1] [xschem get modified] [lindex [said] 0]]
  set ::way_up_file {}
  set r [press {no} {xschem go_back 1}]
  check "U10 two levels down with the bench and the block edited, another xschem's sheets in both autosave files: each way up shows this window's own sheet (the block without R1 and with p1; the bench without V1 and with R1), and both of the other xschem's files are as they were" \
    [list $got1 [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [kept $::TBB $theirs0] [kept $::BLKB $theirs1] [bak_names]] \
    [list {{1 blk.sch} 0 1 1 kept} {0 tb.sch} 0 1 1 kept 1 1 {blk~.sch tb~.sch}]
  stop_other $::PID
}

# ── Q: THE Yes FOR THE BENCH FROM INSIDE THE BLOCK ──────────────────────────────
group Q {
  set two [two_on_the_bench 1]
  set r [press {no yes} {quit_xschem}]
  check "Q1 File > Quit Xschem from inside the edited block, No for the block and Yes for the bench, with another xschem's sheet in the bench's autosave file: the cell on the disk holds THIS window's edit (no V1, R1 there), the block's file is as it was, xschem ends" \
    [list $two $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [saved_has $::BLK R1] [ended $r]] \
    [list 1 {save:blk.sch save:tb.sch} 0 1 1 $END1]
  stop_other $::PID

  set two [two_on_the_bench 1]
  set r [press {no yes} {hierarchy_close close}]
  check "Q2 the same at Ctrl-w's road: the window is on the bench, saved, and the cell on the disk holds this window's edit; the walk of a close puts up no box" \
    [list $two $::ASKED [at] [xschem get modified] [saved_has $::TB V1] [saved_has $::TB R1] [llength $::ALERTS]] \
    [list 1 {save:blk.sch save:tb.sch} {0 tb.sch} 0 0 1 0]
  stop_other $::PID

  set two [two_on_the_bench]
  set r [press {yes} {quit_xschem}]
  check "Q3 the block clean, Quit, Yes for the bench: the cell on the disk holds this window's edit" \
    [list $two $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [ended $r]] \
    [list 1 save:tb.sch 0 1 $END1]
  stop_other $::PID
}

# ── N: THE No FACE ──────────────────────────────────────────────────────────────
group N {
  set two [two_on_the_bench 1]
  set r [press {no no} {quit_xschem}]
  check "N1 File > Quit Xschem from inside the edited block, No for the block and No for the bench, with another xschem's sheet in the bench's autosave file: both saved files are as they were, and the other xschem's file is as it was, byte for byte" \
    [list $two $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [saved_has $::BLK R1] [kept $::TBB $::THEIRS] [bak_names] [ended $r]] \
    [list 1 {save:blk.sch save:tb.sch} 1 1 1 1 tb~.sch $END1]
  stop_other $::PID

  set two [two_on_the_bench 1]
  set r [press {no no} {hierarchy_close close}]
  check "N2 the same at Ctrl-w's road" \
    [list $two $::ASKED [saved_has $::TB V1] [kept $::TBB $::THEIRS] [bak_names]] \
    [list 1 {save:blk.sch save:tb.sch} 1 1 tb~.sch]
  stop_other $::PID

  if {!$GUI} {
    puts "skip: N3 N4 the box of a close (UNSAVED data: want to exit?) is asked only on a display"
  } else {
    set two [two_on_the_bench]
    set r [press {ok} {xschem ask_unsaved}]
    check "N3 inside the block with the bench edited above, the close's question answered OK, with another xschem's sheet in the bench's autosave file: the question names the bench, and the other xschem's file is as it was, byte for byte" \
      [list $two $::ASKED [kept $::TBB $::THEIRS] [bak_names]] \
      [list 1 box:tb.sch 1 tb~.sch]
    stop_other $::PID
    xschem set_modify 0

    set two [two_on_the_bench 1]
    set r [press {ok} {xschem ask_unsaved}]
    check "N4 the same with the block edited too: the block's own file is removed, the other xschem's file of the bench is as it was" \
      [list $two $::ASKED [kept $::TBB $::THEIRS] [bak_names]] \
      [list 1 {{box:blk.sch, tb.sch}} 1 tb~.sch]
    stop_other $::PID
    xschem set_modify 0
  }
}

# ── L: THE BYTES CANNOT BE READ BACK ────────────────────────────────────────────
# The bytes go through a file of the session's temporary folder (never beside the cell). For
# these rows that folder is one that is not there.
group L {
  proc no_tmp {script} {
    set keep $::XSCHEM_TMP_DIR
    set ::XSCHEM_TMP_DIR [file join $::scratch not_there]
    set rc [catch {uplevel 1 $script} r o]
    set ::XSCHEM_TMP_DIR $keep
    return -options $o $r
  }
  set two [two_on_the_bench]
  no_tmp { xschem go_back 1 }
  catch {update}
  check "L1 the temporary folder takes no file at the way up: the bench is shown as saved (V1 and R1 there), no mark, the other xschem's file is as it was, and the sentence says that the edits are not on the sheet and that this window still holds them" \
    [list $two [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [lindex [said] 0] \
       [string match [b2198 {*This window's unsaved edits of 'tb.sch' are in a copy it kept, and that copy could not be read back through the temporary folder (*): the sheet is shown as saved, without them. This window still holds them until it goes down from this sheet again or is closed: type  xschem backup held <file>  in the Command window to write them into a new file of that name, which File > Open then shows.}] $::way_up_file_msg] \
       $::way_up_file_brief] \
    [list 1 {0 tb.sch} 1 1 0 1 lost 1 [b2102 {See the Command window: 'tb.sch' is shown as saved; this @W@'s unsaved edits of it are not on the sheet.}]]
  puts "note: L the sentence when the bytes cannot be read back, as said: $::way_up_file_msg"
  puts "note: L on the status line: $::way_up_file_brief"
  # THE CURE THAT SENTENCE NAMES, followed
  set HELD [file join $scratch held.sch]
  file delete -force $HELD
  set w {} ; catch {set w [xschem backup held $HELD]}
  check "L1b the cure it names: xschem backup held <file> writes this window's bench, byte for byte as it left it, into that file; File > Open of it shows the bench without V1" \
    [list $w [expr {[file exists $HELD] && [rbin $HELD] eq $::MINE}]] [list 1 1]
  # a name that is there already is not written (the cell's own name would replace the cell),
  # and no link is followed
  set tb0 [rbin $::TB] ; set held0 [rbin $HELD]
  set LNK [file join $scratch held_link.sch] ; set NOW [file join $scratch nowhere.sch]
  file delete -force $LNK $NOW ; catch {exec ln -s $NOW $LNK}
  set w1 {} ; catch {set w1 [xschem backup held $HELD]}
  set w2 {} ; catch {set w2 [xschem backup held $::TB]}
  set w3 {} ; catch {set w3 [xschem backup held $LNK]}
  check "L1d xschem backup held with a name that is there already (the file just written, the cell's own file, a link that leads nowhere): a sentence each time, nothing written: both files as they were, the link's target not made" \
    [list [string match "xschem backup held: '*held.sch' is there already and was not touched. Give the name of a file that is not there yet." $w1] \
       [string match "xschem backup held: '*tb.sch' is there already and was not touched.*" $w2] [string match {*is there already and was not touched.*} $w3] \
       [expr {[rbin $::TB] eq $tb0}] [expr {[rbin $HELD] eq $held0}] [file exists $NOW] [expr {![catch {file link $LNK}]}]] \
    [list 1 1 1 1 1 0 1]
  file delete -force $LNK
  set gotheld {} ; catch {xschem load $HELD ; set gotheld [list [has V1] [has R1]]}
  check "L1c and that file opened: V1 gone, R1 there" $gotheld {0 1}
  # another cell is in the window now: the bytes are still the earlier sheet's and are not written
  set HELD2 [file join $scratch held2.sch] ; file delete -force $HELD2
  set w4 {} ; catch {set w4 [xschem backup held $HELD2]}
  check "L1e after File > Open of another cell in the same tab, xschem backup held: a sentence that names the sheet the bytes are of, and no file is made" \
    [list $w4 [file exists $HELD2]] \
    [list "xschem backup held: the bytes this window holds are of 'tb.sch', not of the sheet on screen: nothing was written. Open that sheet in this tab again and type it there." 0]
  set w5 {} ; catch {xschem load $::TB ; set w5 [xschem backup held $HELD2]}
  check "L1f the cure it names: that sheet opened in the tab again, the command typed there: the file is written, byte for byte the bench as this window left it" \
    [list $w5 [expr {[file exists $HELD2] && [rbin $HELD2] eq $::MINE}]] [list 1 1]
  file delete -force $HELD $HELD2
  stop_other $::PID

  set two [two_on_the_bench]
  set tb0 [rbin $::TB]
  set r [no_tmp { press {yes} {quit_xschem} }]
  check "L2 the same at File > Quit Xschem answered Yes for the bench: Quit STOPS on the bench, the sentence is in the alert of a stopped close, the cell on the disk and the other xschem's file are as they were, xschem is not ended" \
    [list $two $::ASKED [at] [expr {[rbin $::TB] eq $tb0}] [kept $::TBB $::THEIRS] [llength $::ALERTS] \
       [string match {Quit stopped.*could not be read back through the temporary folder*} [lindex $::ALERTS 0]] [ended $r]] \
    [list 1 save:tb.sch {0 tb.sch} 1 1 1 1 $END0]
  stop_other $::PID

  set two [two_on_the_bench 1]
  set tb0 [rbin $::TB]
  set r [no_tmp { press {no yes} {hierarchy_close close} }]
  check "L2b the same at Ctrl-w's road, No for the block and Yes for the bench: the close STOPS on the bench, the cell on the disk and the other xschem's file are as they were" \
    [list $two $::ASKED [at] [expr {[rbin $::TB] eq $tb0}] [kept $::TBB $::THEIRS] [llength $::ALERTS] \
       [string match {Close stopped.*could not be read back through the temporary folder*} [lindex $::ALERTS 0]]] \
    [list 1 {save:blk.sch save:tb.sch} {0 tb.sch} 1 1 1 1]
  stop_other $::PID

  # NO BYTES KEPT: the autosave switched off after the edit, and the other xschem replaces
  # the file BEFORE this window goes down (nothing is written at that way down)
  fresh ; del V1
  set ::autosave_backup 0
  set ::PID [other_xschem $::TB R1]
  set ::THEIRS {} ; catch {set ::THEIRS [rbin $::TBB]}
  set a [down x1]
  xschem go_back 1
  catch {update}
  set got [list $a [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [lindex [said] 0] \
    [string match [b2198 {*This window's unsaved edits of 'tb.sch' were in the file it wrote, and it kept no copy of them: the sheet is shown as saved, without them, and they have to be made again.*}] $::way_up_file_msg]]
  set ::autosave_backup 1
  puts "note: L the sentence when no bytes were kept, as said: $::way_up_file_msg"
  puts "note: L on the status line then: $::way_up_file_brief"
  check "L3 the autosave switched off after the edit and the bench's file replaced by another xschem before the way down (no bytes were kept): the way up shows the cell as saved and says that the edits are gone (not the other xschem's sheet as this window's), and the other xschem's file is as it was" \
    $got [list {1 blk.sch} {0 tb.sch} 1 1 0 1 lost 1]
  stop_other $::PID

  # the folder beside the cell takes no new file: the bytes do not go through it
  set two [two_on_the_bench]
  file attributes $scratch -permissions 0555
  xschem go_back 1
  catch {update}
  file attributes $scratch -permissions 0755
  check "L4 the cell's folder takes no new file at the way up: this window's own bench all the same (nothing is made beside the cell), the other xschem's file as it was" \
    [list $two [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [lindex [said] 0] [parts]] \
    [list 1 {0 tb.sch} 0 1 1 1 kept {}]
  stop_other $::PID
}

# ── G: THE FILE GONE, OR NOT TO BE READ ─────────────────────────────────────────
# One rule with the rows U: a file of a level above that this window vouches for, and that is
# gone without this process' doing or cannot be read, is not a reason to lose the bench: the
# bytes kept at the way down are shown, with the mark, and the sentence says so.
group G {
  # BOTH SESSIONS A LEVEL DOWN, Quit Yes here: the other session comes back to its own bench
  fresh ; del V1 ; down x1
  set ::PID [other_xschem $::TB R1 "xschem unselect_all\nxschem select instance \[idx x1\]\nxschem descend\nxschem unselect_all"]
  set below [other_do {sheet}]
  set r [press {yes} {quit_xschem}]
  set mine_saved [list [saved_has $::TB V1] [saved_has $::TB R1] [bak_names]]
  set counted [other_do {list [xschem get hierarchy_modified] [xschem get unsaved_levels]}]
  set up [other_do {xschem go_back 1 ; sheet}]
  set ask [other_do {proc ::ask_save {args} { incr ::ASKS ; return {} } ; proc ::save_file_changed_ask {f told} { return [save_changed_file_box $f] } ; set ::ASKS 0 ; xschem save ; list asked=$::ASKS mark=[xschem get modified]}]
  check "G1 this window and another xschem both edit the bench (V1 gone here, R1 gone there) and both go down; File > Quit Xschem, Yes here: the cell holds this window's edit and the autosave file is removed; THE OTHER SESSION'S way up then shows its OWN bench (V1 there, R1 gone) with its mark, says so, and its File > Save asks first (`Has been changed since opening`)" \
    [list $below $mine_saved $up $ask] \
    [list {1 blk.sch V1=0 R1=1 mark=0 said=} {0 1 {}} {0 tb.sch V1=1 R1=0 mark=1 said=kept} {asked=1 mark=1}]
  check "G1b and BEFORE it went up, still inside its block with the bench's file gone, the other session counted its bench as a sheet with unsaved edits (xschem get hierarchy_modified, xschem get unsaved_levels): a Quit or a close pressed there asks about it (rows J)" \
    $counted {1 0}
  stop_other $::PID

  # THE OTHER SESSION'S File > Save removes the autosave file under this window
  fresh ; del V1 ; down x1
  set ::PID [other_xschem $::TB R1]
  set sv [other_saves]
  set cell0 [rbin $::TB]
  catch {.ciw.l.t configure -state normal ; .ciw.l.t delete 1.0 end ; .ciw.l.t configure -state disabled}
  xschem go_back 1
  catch {update}
  set got [list $sv [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [bak_names] \
    [string match [b2198 {Going up: the autosave file of 'tb.sch' (tb~.sch) is gone, and this xschem did not remove it: most likely another xschem session that has this cell open has saved it or closed it. This window shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell (it asks first when the cell on the disk has changed since this window read it); File > Reload gives them up and shows the cell as it is on the disk.}] $::way_up_file_msg] \
    $::way_up_file_brief]
  check "G2 another xschem deleted R1 on the bench and SAVED it while this window, which had deleted V1, was in the block (its save removes the autosave file): this window's way up shows its OWN bench (V1 gone, R1 there) with its mark, and the sentence says that the file is gone" \
    $got [list 1 {0 tb.sch} 0 1 1 kept {} 1 [b2102 {See the Command window: 'tb.sch' shows this @W@'s own edits; its autosave file is gone.}]]
  puts "note: G the sentence when the file is gone, as said: $::way_up_file_msg"
  puts "note: G on the status line: $::way_up_file_brief"
  if {$GUI} {
    set ciw {} ; catch {set ciw [.ciw.l.t get 1.0 end]}
    check "G2b AS SHOWN: the status line's label holds the short form and the Command window the whole sentence; no alert" \
      [list [.statusbar.1 cget -text] [expr {[string first $::way_up_file_msg $ciw] >= 0}] [llength $::ALERTS] [winfo exists .alert]] \
      [list $::way_up_file_brief 1 0 0]
  }
  set r [press {cancel} {xschem save}]
  check "G2c the cure it names: File > Save there asks first (the cell on the disk is the other session's saved sheet); not answered Yes: the cell is as that session saved it and this window keeps its edit and its mark" \
    [list [llength $::ASKED] [expr {[rbin $::TB] eq $cell0}] [has V1] [xschem get modified]] [list 1 1 0 1]
  # ...and the question is not lost by one more way down and up from there (issue 2040: the way
  # up that reads this window's own file keeps the cell file's time as the window knew it)
  set a [down x1]
  xschem go_back 1
  set r [press {cancel} {xschem save}]
  check "G2c-E2040 after one more way down and up from that bench (this window's own autosave file, written anew, is read), File > Save STILL asks first; not answered Yes: the cell is as the other session saved it and this window keeps its edit and its mark" \
    [list $a [at] [llength $::ASKED] [expr {[rbin $::TB] eq $cell0}] [has V1] [xschem get modified]] [list {1 blk.sch} {0 tb.sch} 1 1 0 1]
  reload_discard_backup
  check "G2d the other cure it names: File > Reload gives the edits up and shows the cell as it is on the disk (V1 there, R1 gone), no mark" \
    [list [at] [has V1] [has R1] [xschem get modified]] [list {0 tb.sch} 1 0 0]
  stop_other $::PID

  # ONE XSCHEM: the file removed by something that is not this xschem
  fresh ; del V1 ; down x1
  file delete -force $::TBB
  xschem go_back 1
  check "G3 one xschem, the bench's autosave file removed behind its back while it is in the block: the way up shows the bench with its edit (V1 gone) and its mark, and says that the file is gone" \
    [list [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [bak_names]] [list {0 tb.sch} 0 1 1 kept {}]
  set a [down x1]
  check "G3b and the next way down is taken (the file is written anew, this window's)" [list $a [bak_names]] [list {1 blk.sch} tb~.sch]

  # ONE XSCHEM: the file cannot be read at the way up
  fresh ; del V1 ; down x1
  set mine [rbin $::TBB]
  file attributes $::TBB -permissions 0000
  set ::ALERTS {}
  xschem go_back 1
  catch {update}
  set got [list [at] [xschem get instances] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [llength $::ALERTS] \
    [string match [b2198 {Going up: the autosave file of 'tb.sch' (tb~.sch) could not be read. This window shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell*}] $::way_up_file_msg] \
    $::way_up_file_brief]
  file attributes $::TBB -permissions 0644
  puts "note: G the sentence when the file cannot be read, as said: $::way_up_file_msg"
  puts "note: G on the status line then: $::way_up_file_brief"
  check "G4 one xschem, the bench's autosave file made unreadable while it is in the block: the way up shows the bench with its edit (not an empty sheet) and its mark, the sentence says that the file could not be read, no alert names a file that cannot be opened, and the status line does not advise a save of an empty sheet" \
    $got [list {0 tb.sch} 8 0 1 1 kept 0 1 [b2102 {See the Command window: 'tb.sch' shows this @W@'s own edits; its autosave file cannot be read.}]]
  check "G4b and that file is as it was, byte for byte" [kept $::TBB $mine] 1
  xschem save
  check "G4c the cure it names: File > Save writes the bench with its edit into the cell (no V1, R1 there), no mark" [list [saved_has $::TB V1] [saved_has $::TB R1] [xschem get modified]] {0 1 0}
}

# ── J: THE CLOSE FROM INSIDE THE BLOCK WHEN THE BENCH'S FILE IS GONE ────────────
# Both sessions a level down; the other session's Quit, Yes: its save removes the bench's
# autosave file. This window, still inside its block, holds its bench's bytes and nothing else
# of it. Every door that closes from there counts that bench as a sheet with unsaved edits
# (level_holds_edits(), save.c) and asks about it before anything is closed.
group J {
  set left [other_quit_yes]
  check "J0 this window deleted V1 on the bench and went down; another xschem deleted R1 there, went down, and its Quit was answered Yes (the cell holds its sheet, the bench's autosave file is gone): this window, still inside its block, counts its bench as a sheet with unsaved edits" \
    [list $left [xschem get hierarchy_modified] [xschem get unsaved_levels]] [list $LEFT 1 0]
  set r [press {cancel} {quit_xschem}]
  set stay [list $::ASKED [ended $r] [at] [xschem get hierarchy_modified] [disk]]
  xschem go_back 1
  check "J1 File > Quit Xschem from inside the block then: asked about the bench; Cancel: xschem does not end, the window is where it was, nothing on the disk changed; and the way up by hand still shows the bench with its edit (V1 gone, R1 there) and its mark" \
    [list $stay [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0]] \
    [list [list save:tb.sch $END0 {1 blk.sch} 1 {1 {}}] {0 tb.sch} 0 1 1 kept]
  xschem set_modify 0

  set left [other_quit_yes]
  set r [press {no} {quit_xschem}]
  check "J2 the same Quit answered No: asked once, xschem ends, the cell is as the other session saved it and no autosave file is left" \
    [list $left $::ASKED [ended $r] [disk]] [list $LEFT save:tb.sch $END1 {1 {}}]

  set left [other_quit_yes]
  set r [press {yes yes} {quit_xschem}]
  check "J3 the same Quit answered Yes: the walk shows this window's bench and the save asks first (`Has been changed since opening. Save anyway?`: the cell on the disk is the other session's); Yes there: the cell holds THIS window's edit (no V1, R1 there), xschem ends" \
    [list $left $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] [ended $r]] \
    [list $LEFT {save:tb.sch save:} 0 1 {} $END1]

  foreach {row second} {J4 no J5 cancel} {
    set left [other_quit_yes]
    set r [press [list yes $second] {quit_xschem}]
    check "$row the same Quit answered Yes and the save's own question [expr {$second eq {no} ? {answered No} : {closed at its corner (that box has Yes and No, no Cancel)}}]: the Quit STOPS, nothing is closed, the cell is as the other session saved it, and the window is on the bench with its edit (V1 gone, R1 there) and its mark" \
      [list $left $::ASKED [lindex $r 1] [at] [has V1] [has R1] [xschem get modified] [lindex [disk] 0]] \
      [list $LEFT {save:tb.sch save:} 0 {0 tb.sch} 0 1 1 1]
    xschem set_modify 0
  }

  set left [other_quit_yes]
  set r [press {cancel} {hierarchy_close close}]
  set stay [list $::ASKED [at] [xschem get hierarchy_modified]]
  set r [press {no} {hierarchy_close close}]
  check "J6 Ctrl-w's road from inside the block: asked about the bench BEFORE the walk, so Cancel leaves the window in the block (it used to ask on the bench, after going up, and Cancel left the window there); again, No: the cell is as the other session saved it" \
    [list $left $stay $::ASKED [disk]] [list $LEFT [list save:tb.sch {1 blk.sch} 1] save:tb.sch {1 {}}]
  xschem set_modify 0

  if {!$GUI} {
    puts "skip: J7 J8 J9 J10 J11 the window's close button and a tab's own close ask only on a display"
  } else {
    set CLOSE {uplevel #0 [wm protocol . WM_DELETE_WINDOW]}
    set left [other_quit_yes]
    set r [press {cancel} $CLOSE]
    set stay [list $::ASKED [lindex $r 1] [at] [disk]]
    set r [press {no} $CLOSE]
    check "J7 the close button of the last window from inside the block: asked about the bench as Quit asks; Cancel: nothing closed, the window where it was; pressed again, No: xschem ends, the cell is as the other session saved it" \
      [list $left $stay $::ASKED [lindex $r 1] [disk]] \
      [list $LEFT [list save:tb.sch 0 {1 blk.sch} {1 {}}] save:tb.sch 1 {1 {}}]

    set left [other_quit_yes]
    set r [press {yes yes} $CLOSE]
    check "J8 the close button, Yes, and Yes at the save's own question: the cell holds this window's edit (no V1, R1 there), xschem ends" \
      [list $left $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] [lindex $r 1]] \
      [list $LEFT {save:tb.sch save:} 0 1 {} 1]

    set left [other_quit_yes]
    set r [press {cancel} {xschem ask_unsaved}]
    set stay [list $::ASKED [at] [xschem get hierarchy_modified]]
    set r [press {ok} {xschem ask_unsaved}]
    check "J9 the box of a close (`UNSAVED data: want to exit?`) from inside the block names the bench; Cancel leaves the bench's edit held; OK drops it, as answered: nothing is counted any more and the cell is as the other session saved it" \
      [list $left $stay $::ASKED [xschem get hierarchy_modified] [disk]] \
      [list $LEFT [list box:tb.sch {1 blk.sch} 1] box:tb.sch 0 {1 {}}]

    # A TAB'S OWN CLOSE: the bench in a second tab, the first tab on another sheet
    set tab0 $::tabbed_interface
    if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
    set prep {fresh ; xschem load $::LEAF ; set ::ANSWERS {ok ok} ; xschem new_schematic create {} $::TB ; update ; set ::ANSWERS {} ; del V1 ; down x1 ; update}
    set left [other_quit_yes $prep]
    set tab [xschem get current_win_path]
    set r [press {cancel} {xschem exit closewindow}]
    set stay [list $::ASKED [xschem get current_win_path] [at] [llength [xschem windows]]]
    set r [press {ok} {xschem exit closewindow}]
    update
    check "J10 a tab's own close (File > Close schematic) from inside the block, the bench in a second tab: asked about the bench; Cancel: the tab stays where it was; OK: the tab is closed, xschem goes on, the cell is as the other session saved it" \
      [list [expr {$tab ne {.drw}}] $left $stay $::ASKED [lindex $r 1] [llength [xschem windows]] [disk]] \
      [list 1 $LEFT [list box:tb.sch $tab {1 blk.sch} 2] box:tb.sch 0 1 {1 {}}]
    one_window

    # QUIT PRESSED IN ANOTHER TAB asks about the bench of the tab that is inside the block
    set left [other_quit_yes $prep]
    xschem new_schematic switch .drw ; update
    set r [press {cancel} {quit_xschem}]
    set stay [list $::ASKED [lindex $r 1] [llength [xschem windows]]]
    set r [press {yes yes} {quit_xschem}]
    check "J11 File > Quit Xschem pressed in the OTHER tab: the bench of the tab inside the block is asked about; Cancel: nothing closed; again, Yes and Yes at the save's question: the cell holds that tab's edit (no V1, R1 there), xschem ends" \
      [list $left $stay $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [lindex $r 1]] \
      [list $LEFT [list save:tb.sch 0 2] {save:tb.sch save:} 0 1 1]
    one_window
    if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
  }
}

# ── K: THE DOORS THAT PUT ANOTHER SHEET IN THE WINDOW, FROM INSIDE THE BLOCK ─────
# The same left state as rows J (the other session's Quit, Yes: the bench's autosave file is
# gone, this window holds its bench's bytes). File > Open and File > Clear Schematic take the
# window to its top level: they ask about that bench first (issue 1994's doors ask through
# the same count), and their answers are carried out by the close's walk. File > Reload reads
# the sheet on screen again and leaves the bench above where it is.
group K {
  if {!$GUI} {
    puts "skip: K1 K2 K3 K4 K5 K6 K7 K8 K9 File > Open and the clear ask about the sheets above only on a display"
  } else {
    set had_dlg [llength [info commands ::load_file_dialog]]
    if {$had_dlg} { rename ::load_file_dialog ::t_real_dlg }
    proc ::load_file_dialog {args} { lappend ::ASKED dialog ; return $::LEAF }
    proc file_door {label} { set m [xschem get top_path].menubar.file ; catch {$m invoke [$m index $label]} ; return }
    proc untitled {} { return [string match untitled* [file tail [xschem get schname]]] }

    set left [other_quit_yes]
    set r [press {cancel} {file_door Open}]
    set stay [list $::ASKED [at] [xschem get hierarchy_modified] [disk]]
    xschem go_back 1
    check "K1 File > Open from inside the block, the bench's autosave file gone by the other session's save: asked about the bench; Cancel: no file dialog, the window is where it was, nothing on the disk changed; and the way up by hand still shows the bench with its edit (V1 gone, R1 there) and its mark" \
      [list $left $stay [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0]] \
      [list $LEFT [list save:tb.sch {1 blk.sch} 1 {1 {}}] {0 tb.sch} 0 1 1 kept]
    xschem set_modify 0

    set left [other_quit_yes]
    set r [press {no} {file_door Open}]
    set after [list $::ASKED [at] [xschem get hierarchy_modified] [disk]]
    set r [press {} {quit_xschem}]
    check "K2 the same answered No: the file dialog comes and the other sheet is in the window at its top level; the cell is as the other session saved it and no autosave file is left; a Quit pressed then asks nothing and xschem ends" \
      [list $left $after $::ASKED [ended $r]] \
      [list $LEFT [list {save:tb.sch dialog} {0 leaf.sch} 0 {1 {}}] {} $END1]

    set left [other_quit_yes]
    set r [press {yes yes} {file_door Open}]
    check "K3 the same answered Yes: the walk shows this window's bench and the save asks first (the cell on the disk is the other session's); Yes there: the cell holds THIS window's edit (no V1, R1 there), then the other sheet is in the window" \
      [list $left $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] [at]] \
      [list $LEFT {save:tb.sch dialog save:} 0 1 {} {0 leaf.sch}]

    foreach {row second} {K4 no K5 cancel} {
      set left [other_quit_yes]
      set r [press [list yes $second] {file_door Open}]
      check "$row the same answered Yes and the save's own question answered [expr {$second eq {no} ? {No} : {Cancel}}]: the Open STOPS, nothing is loaded, the cell is as the other session saved it, and the window is on the bench with its edit (V1 gone, R1 there) and its mark" \
        [list $left $::ASKED [at] [has V1] [has R1] [xschem get modified] [lindex [disk] 0]] \
        [list $LEFT {save:tb.sch dialog save:} {0 tb.sch} 0 1 1 1]
      xschem set_modify 0
    }

    set left [other_quit_yes]
    set r [press {cancel} {file_door {Clear Schematic}}]
    set stay [list $::ASKED [at] [xschem get instances] [xschem get hierarchy_modified] [disk]]
    xschem go_back 1
    check "K6 File > Clear Schematic from inside the block then: asked about the bench; Cancel: nothing is cleared, the window is where it was; the way up by hand shows the bench with its edit and its mark" \
      [list $left $stay [at] [has V1] [has R1] [xschem get modified]] \
      [list $LEFT [list save:tb.sch {1 blk.sch} 4 1 {1 {}}] {0 tb.sch} 0 1 1]
    xschem set_modify 0

    set left [other_quit_yes]
    set r [press {no} {file_door {Clear Schematic}}]
    set after [list $::ASKED untitled=[untitled] [xschem get currsch] [xschem get instances] [xschem get hierarchy_modified] [disk]]
    set r [press {} {quit_xschem}]
    check "K7 the same answered No: an empty untitled sheet at the top level, the cell is as the other session saved it, no autosave file; a Quit pressed then asks nothing and xschem ends" \
      [list $left $after $::ASKED [ended $r]] [list $LEFT [list save:tb.sch untitled=1 0 0 0 {1 {}}] {} $END1]

    set left [other_quit_yes]
    set r [press {yes yes} {file_door {Clear Schematic}}]
    check "K8 the same answered Yes, and Yes at the save's own question: the cell holds this window's edit (no V1, R1 there), then the empty sheet" \
      [list $left $::ASKED [saved_has $::TB V1] [saved_has $::TB R1] [bak_names] untitled=[untitled]] \
      [list $LEFT {save:tb.sch save:} 0 1 {} untitled=1]

    set left [other_quit_yes]
    set r [press {} {file_door Reload}]
    set stay [list $::ASKED [at] [xschem get hierarchy_modified] [disk]]
    xschem go_back 1
    check "K9 File > Reload from inside the block then (`Are you sure you want to reload?`, OK): the block is read again, the bench above stays above and is not asked about; it is still counted, and the way up shows it with its edit (V1 gone, R1 there) and its mark" \
      [list $left $stay [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0]] \
      [list $LEFT [list {} {1 blk.sch} 1 {1 {}}] {0 tb.sch} 0 1 1 kept]
    xschem set_modify 0

    rename ::load_file_dialog {}
    if {$had_dlg} { rename ::t_real_dlg ::load_file_dialog }
  }
}

# ── R: A REMOVAL THIS XSCHEM MAKES FROM TCL IS TOLD TO THE ENGINE ───────────────
# Two removals of an autosave file are made in Tcl: the removal a close makes after its saves
# (hierarchy_drop_later) and the No of the offer of an earlier session's file
# (xschem_recover_backup). Each tells the engine (`xschem backup removed`), so that a level
# above is not counted for an edit that was thrown away. Each stands behind a guard that keeps
# it from a file a tab still relies on: rows R3 and R4 are FENCES of those guards (they hold
# without the telling too); rows R1 and R2 go behind the guards and read the telling.
group R {
  fresh ; del V1 ; down x1
  hierarchy_drop_later [list [list $::TBB [xschem backup stamp $::TBB]]]
  set cnt [list [file exists $::TBB] [xschem get hierarchy_modified] [xschem get unsaved_levels]]
  set ::way_up_file {}
  xschem go_back 1
  check "R1 one xschem inside the block; the removal a close makes after its saves (hierarchy_drop_later) takes the bench's autosave file: the engine is told, the bench is not counted (nothing would be asked about an edit that was thrown away), and the way up reads the saved cell with nothing said" \
    [list $cnt [at] [has V1] [xschem get modified] [lindex [said] 0]] [list {0 0 {}} {0 tb.sch} 1 0 {}]
  xschem set_modify 0

  if {!$GUI} {
    puts "skip: R2 R3 R4 a second tab needs a display"
  } else {
    set tab0 $::tabbed_interface
    if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
    rename ::tk_messageBox ::t_box_k
    proc ::tk_messageBox {args} { incr ::KBOX ; return no }
    fresh ; del V1 ; down x1 ; update
    set ::ANSWERS {ok ok} ; xschem new_schematic create {} $::TB ; update ; set ::ANSWERS {}
    set ::KBOX 0
    set mine {} ; catch {set mine [xschem backup mine]}
    set r [xschem_recover_backup $::TB]
    set else {} ; foreach e [xschem get unsaved_elsewhere] { lappend else [file tail [lindex $e 1]] }
    check "R3 (a fence) the first tab inside its block with the bench edited above, the bench opened in a second tab: the offer of an earlier session's file is not made there (nothing asked, the file stays), and the first tab's bench is still counted" \
      [list $mine $r $::KBOX [bak_names] $else] [list 1 0 0 tb~.sch tb.sch]
    del R1 ; update
    check "R4 after an edit in the second tab the file holds the second tab's sheet and the first tab keeps its own bench (issue 2040): the second tab's close may remove its own file later (xschem backup droppable names it)" \
      [list [file tail [xschem backup droppable]] [bak_names]] [list tb~.sch tb~.sch]
    xschem set_modify 0
    one_window
    # the guard where it matters: a tab that holds the very sheet the first tab left
    fresh ; del V1 ; down x1 ; update
    xschem unselect_all ; xschem select instance [idx x2]
    set ::ANSWERS {ok ok} ; open_sub_schematic ; update ; set ::ANSWERS {}
    xschem go_back 1 ; xschem go_back 1 ; update
    check "R4b-E2040 (a fence) a tab made from inside the block that went up to the bench holds the very sheet the first tab left: its close has no file to remove later while the first tab relies on that file (xschem backup droppable names none)" \
      [list [expr {[xschem get current_win_path] ne {.drw}}] [at] [xschem get modified] [xschem backup droppable] [bak_names]] \
      [list 1 {0 tb.sch} 1 {} tb~.sch]
    xschem set_modify 0
    one_window

    # behind the guard of R3: `xschem backup mine` stood in for, the box answered No
    fresh ; del V1 ; down x1 ; update
    set ::ANSWERS {ok ok} ; xschem new_schematic create {} $::TB ; update ; set ::ANSWERS {}
    set ::KBOX 0
    rename ::xschem ::t_xschem_k
    proc ::xschem {args} { if {$args eq {backup mine}} { return 0 } ; uplevel 1 [linsert $args 0 ::t_xschem_k] }
    catch {xschem_recover_backup $::TB}
    rename ::xschem {} ; rename ::t_xschem_k ::xschem
    xschem new_schematic switch .drw ; update
    set cnt [list $::KBOX [bak_names] [xschem get hierarchy_modified] [xschem get unsaved_levels]]
    set ::way_up_file {}
    xschem go_back 1 ; update
    check "R2 behind the guard of R3 (its answer stood in for), the No of `Recover unsaved changes?` in the second tab removes the bench's autosave file and tells the engine: since issue 2040 the first tab keeps its bench (it is still counted), and its way up shows it (V1 gone, its mark) and says so" \
      [list $cnt [at] [has V1] [xschem get modified] [lindex [said] 0]] [list {1 {} 1 0} {0 tb.sch} 0 1 kept]
    rename ::tk_messageBox {} ; rename ::t_box_k ::tk_messageBox
    xschem set_modify 0
    one_window
    if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
  }

  # ASE-L's trip with the autosave off, the bench's file gone and its edits held by the window
  fresh ; del V1 ; down x1
  file delete -force $::TBB
  set ::autosave_backup 0
  set rc [catch {ase::with_design_current $::TB {at}} m]
  set ::autosave_backup 1
  puts "note: R5 the refusal, as said: [string map [list \n { }] $m]"
  check "R5 ASE-L's trip to the design from inside the block with the autosave off, the bench's autosave file gone and its edits held by this window: refused, and the sentence says where the edits are (not in a file that is not there) and names the cure" \
    [list $rc [string match {*Switch the autosave on again, then press this again*Nothing was changed: that sheet's autosave file is gone (most likely another xschem saved the cell or closed it), its edits are held by this window, and your own way up shows them.} $m] [at] [xschem get hierarchy_modified]] \
    [list 1 1 {1 blk.sch} 1]
  set rc [catch {ase::with_design_current $::TB {list [at] [has V1] [xschem get modified]}} m]
  check "R5b the cure it names, followed (the autosave on, the same again): the trip is made, the design is shown with the bench's edit and its mark, the window comes back into the block and the bench's autosave file is written anew" \
    [list $rc $m [at] [bak_names]] [list 0 {{0 tb.sch} 0 1} {1 blk.sch} tb~.sch]
  xschem go_back 1
  xschem set_modify 0
}

# ── W: THE PRODUCT'S WALKS FROM THE BENCH THAT CAME BACK ────────────────────────
# Each door asks quiet_walk_refusal first; on a bench beside another session's autosave file
# it refuses as the user's own way down does, and nothing is written over that file.
group W {
  set WANT [b2198 {*not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) is not this session's: another xschem session is editing this cell and has unsaved edits of its own.*Either save in the other session and take its sheet here (File > Reload, which gives up this window's edits), or close the other session without saving and then File > Save here.*Nothing was changed.}]
  proc came_back {} {
    set two [two_on_the_bench]
    xschem go_back 1
    catch {update}
    return $two
  }
  proc after_door {} { list [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $::THEIRS] [bak_names] }
  set STAYS [list {0 tb.sch} 0 1 1 1 tb~.sch]

  set two [came_back]
  set why [quiet_walk_refusal]
  check "W0 the guard itself on the bench that came back: it answers the way down's sentence, and the other xschem's file is as it was" \
    [list $two [string match $WANT $why] [after_door]] [list 1 1 $STAYS]
  puts "note: W the walk's refusal, as said: $why"
  stop_other $::PID

  set two [came_back]
  set rc [catch {traversal} e]
  check "W1 the hierarchy traversal from that bench: refused with that sentence, nothing moved, the other xschem's file as it was" \
    [list $two $rc [string match $WANT $e] [after_door]] [list 1 1 1 $STAYS]
  stop_other $::PID

  set two [came_back]
  set rc [catch {::op_annot::save_cards} e]
  check "W2 Simulation > Graphs > Create device OP .save file (op_annot::save_cards) from that bench: refused with that sentence, the other xschem's file as it was" \
    [list $two $rc [string match $WANT $e] [after_door]] [list 1 1 1 $STAYS]
  stop_other $::PID

  set SKY [file join $repo sky130A sky130_procs.tcl]
  if {![file exists $SKY]} {
    puts "skip: W3 no sky130A/sky130_procs.tcl in this tree"
  } else {
    set two [came_back]
    set rc [catch {uplevel #0 [list source $SKY] ; sky130_sch_expand} e]
    check "W3 SKY130 > Create FET .save file (sky130_sch_expand) from that bench: refused with that sentence, the other xschem's file as it was" \
      [list $two $rc [string match $WANT $e] [after_door]] [list 1 1 1 $STAYS]
    stop_other $::PID
  }

  set two [came_back]
  set NET [file join $scratch sim w4.spice]
  wfile $NET "* w4\n.end"
  set ::W_ECHO {}
  rename ::ase::echo ::t_real_ase_echo
  proc ::ase::echo {args} { lappend ::W_ECHO [lindex $args 0] ; return }
  set st [dict create save_op_params 1 analyses [list [dict create type op enabled 1]]]
  set rc [catch {ase::op_cards_capture $st $NET} e]
  rename ::ase::echo {} ; rename ::t_real_ase_echo ::ase::echo
  check "W4 ASE-L's netlist (ase::op_cards_capture: the device OP save cards) from that bench: no cards, the reason said with that sentence, the other xschem's file as it was" \
    [list $two $rc $e [llength $::W_ECHO] [string match "ASE: no device OP save cards were added*$WANT" [lindex $::W_ECHO 0]] [after_door]] \
    [list 1 0 {} 1 1 $STAYS]
  stop_other $::PID

  if {!$GUI} {
    puts "skip: W6 W7 a new tab needs a display"
  } else {
    set tab0 $::tabbed_interface
    if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
    set two [came_back]
    set n0 [llength [xschem windows]]
    xschem unselect_all ; xschem select instance [idx x1]
    set ::ANSWERS {ok ok}
    set r [open_sub_schematic] ; update
    set ::ANSWERS {}
    xschem unselect_all
    check "W6 Alt-e (the selected block in a new tab) from that bench: refused, no tab made, the other xschem's file as it was" \
      [list $two $r [expr {[llength [xschem windows]] - $n0}] [xschem get current_win_path] [after_door]] [list 1 0 0 .drw $STAYS]
    set r [open_sub_schematic] ; update
    check "W7 the same with nothing selected (this sheet in a new tab)" \
      [list $r [expr {[llength [xschem windows]] - $n0}] [after_door]] [list 0 0 $STAYS]
    stop_other $::PID
    xschem set_modify 0
    one_window
    if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
  }

  # NOBODY ELSE: the guard writes the file and lets the walk go, as before
  fresh ; del V1
  set why [quiet_walk_refusal]
  check "W5 nobody else on the bench: the guard refuses nothing (the walk goes, as before)" [list $why [bak_names]] [list {} tb~.sch]
  xschem set_modify 0
}

# ── O: ONE XSCHEM ALONE IS AS BEFORE ────────────────────────────────────────────
group O {
  fresh ; del V1 ; down x1
  set mine [rbin $::TBB]
  xschem go_back 1
  check "O1 nobody else on the bench: the way up gives the bench with its edit and its mark, the autosave file is this window's, nothing is said, no part file" \
    [list [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $mine] [lindex [said] 0] [parts]] \
    [list {0 tb.sch} 0 1 1 1 {} {}]
  set a [down x1]
  check "O2 and the next way down is taken" $a {1 blk.sch}

  fresh ; del V1 ; down x1 ; del R1
  set r [press {no yes} {quit_xschem}]
  check "O3 nobody else: Quit, No for the block and Yes for the bench: the bench is saved with its edit and no autosave file is left" \
    [list $::ASKED [saved_has $::TB V1] [saved_has $::BLK R1] [bak_names] [lindex [said] 0] [ended $r]] \
    [list {save:blk.sch save:tb.sch} 0 1 {} {} $END1]

  fresh ; del V1 ; down x1 ; del R1
  set r [press {no no} {quit_xschem}]
  check "O4 nobody else: Quit, No and No: both files as they were and no autosave file is left" \
    [list $::ASKED [saved_has $::TB V1] [saved_has $::BLK R1] [bak_names] [ended $r]] \
    [list {save:blk.sch save:tb.sch} 1 1 {} $END1]

  if {!$GUI} {
    puts "skip: O6 O7 O8 O9 O10 O10b a close's box and a second tab need a display"
  } else {
    fresh ; del V1 ; down x1
    set r [press {ok} {xschem ask_unsaved}]
    check "O6 nobody else: the close's question answered OK from inside the block removes the bench's autosave file" \
      [list $::ASKED [bak_names]] [list box:tb.sch {}]
    xschem set_modify 0

    # A SECOND TAB OF THIS SESSION on the bench writes the bench's file (issue 2040: the first
    # tab's record says that another tab's sheet is in it)
    set tab0 $::tabbed_interface
    if {!$tab0} { set ::tabbed_interface 1 ; setup_tabbed_interface ; update }
    fresh ; del V1 ; down x1 ; update
    set ::ANSWERS {ok ok}
    xschem new_schematic create {} $::TB ; update
    set ::ANSWERS {}
    set tab2 [xschem get current_win_path]
    set two [expr {$tab2 ne {.drw} && [at] eq {0 tb.sch}}]
    del R1 ; update
    set theirs [rbin $::TBB]
    xschem new_schematic switch .drw ; update
    set ::way_up_file {}
    xschem go_back 1 ; update
    check "O7 a second tab of THIS session deleted R1 on the bench while the first tab was in the block: since issue 2040 the first tab's way up shows its OWN bench (V1 gone, R1 there) with its mark, the file the second tab wrote is as it was, and it says so" \
      [list $two [at] [has V1] [has R1] [xschem get modified] [kept $::TBB $theirs] [lindex [said] 0]] \
      [list 1 {0 tb.sch} 0 1 1 1 kept]
    # and the close from inside the block of the first tab leaves a file the second tab holds
    xschem set_modify 0
    fresh ; del V1 ; down x1 ; update
    set ::ANSWERS {ok ok}
    xschem new_schematic create {} $::TB ; update
    set ::ANSWERS {}
    del R1 ; update
    set theirs [rbin $::TBB]
    xschem new_schematic switch .drw ; update
    set r [press {ok} {xschem ask_unsaved}]
    check "O8 and the close's OK from inside the block of the first tab leaves the file the second tab relies on (as before)" \
      [list $::ASKED [kept $::TBB $theirs]] [list box:tb.sch 1]
    xschem set_modify 0
    one_window

    # A SECOND TAB OF THIS SESSION SAVES the bench while the first tab is in the block: its
    # save removed the file, and since issue 2040 the first tab keeps its own bench
    fresh ; del V1 ; down x1 ; update
    set ::ANSWERS {ok ok}
    xschem new_schematic create {} $::TB ; update
    set ::ANSWERS {}
    del R1 ; update
    xschem save ; update
    xschem new_schematic switch .drw ; update
    set ::way_up_file {}
    set r [press {} {quit_xschem}]
    check "O10b ...and before its way up the first tab, inside the block, COUNTS the bench since issue 2040 (another tab removed the file; this tab's edit is unsaved and held), and File > Quit Xschem there asks about it; Cancel closes nothing" \
      [list [xschem get hierarchy_modified] [xschem get unsaved_levels] [lindex $r 0] [lindex $r 1]] [list 1 0 save:tb.sch 0]
    xschem go_back 1 ; update
    check "O10 a second tab of THIS session deleted R1 on the bench and saved it while the first tab was in the block: since issue 2040 the first tab's way up shows its OWN bench (V1 gone, R1 there) with its mark, and says so" \
      [list [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [bak_names]] \
      [list {0 tb.sch} 0 1 1 kept {}]
    xschem set_modify 0
    one_window

    # A TAB MADE FROM INSIDE THE BLOCK holds the levels above with their records
    fresh ; del V1 ; down x1 ; update
    xschem unselect_all ; xschem select instance [idx x2]
    set ::ANSWERS {ok ok}
    open_sub_schematic ; update
    set ::ANSWERS {}
    set tabB [xschem get current_win_path]
    set atB [at]
    set ::PID [other_xschem $::TB R1]
    set ::THEIRS {} ; catch {set ::THEIRS [rbin $::TBB]}
    xschem go_back 1 ; xschem go_back 1 ; update
    set gotB [list [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0]]
    xschem new_schematic switch .drw ; update
    set ::way_up_file {}
    xschem go_back 1 ; update
    check "O9 a second tab made from inside the block on the leaf below it (Alt-e), then another xschem's sheet in the bench's autosave file: the way up in the new tab and the way up in the first tab both show this session's own bench, and the other xschem's file is as it was" \
      [list [expr {$tabB ne {.drw}}] $atB $gotB [at] [has V1] [has R1] [xschem get modified] [lindex [said] 0] [kept $::TBB $::THEIRS]] \
      [list 1 {2 leaf.sch} {{0 tb.sch} 0 1 1 kept} {0 tb.sch} 0 1 1 kept 1]
    stop_other $::PID
    xschem set_modify 0
    one_window
    if {!$tab0} { set ::tabbed_interface 0 ; setup_tabbed_interface ; update }
  }
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {file attributes $scratch -permissions 0755}
catch {fresh}
catch {xschem set_modify 0}
rename ::exit {} ; rename ::t_real_exit ::exit
t_finish
