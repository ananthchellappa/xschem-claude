# tests/headless/test_workarea_launch_sheet_1900.tcl -- a sheet named when a PDK workarea is
# launched opens with its symbols (issue 1900).
#
# xschem reads its sheet before it runs --script, and the workarea launchers register their
# libraries in the --script rc: `./sky130A/run.sh cell.sch` showed the cell with every
# symbol missing. The launchers now hand the sheets to the rc (XSCHEM_WORKAREA_SHEET), and
# the rc reads again a sheet that xschem read itself (cadence::open_launch_sheet in
# src/cadence_style_rc; C tells it which sheet that was, ::cli_opt_filename).
#
# Every row but WL9 starts a second xschem the way a user does and asks it what it holds.
#   WL1  each workarea's run.sh with one of its own sheets: that sheet is in the window, no
#        instance is without a symbol, xschem printed no "Symbol not found" line, and the
#        hand-over variable is gone from the environment
#   WL2  two sheets: the first in the main window, the second in a window of its own, both
#        with their symbols
#   WL3  the rc as --script with the sheet on xschem's own command line: read again, with
#        the one line that says so and names run.sh
#   WL4  run.sh with an option before the sheet (xschem reads that sheet itself): the same,
#        and the line does not send the user to run.sh
#   WL5  one sheet before the options and one after: both open, both with their symbols,
#        the one xschem read itself in the main window
#   WL6  no sheet: the empty start sheet, as before, and nothing is said
#   WL7  a relative name, a ./name and a name with a blank, from another directory
#   WL8  an ungated launch puts the sheet in the recent list, as xschem's command line does
#   WL9  the rc sourced by another script opens nothing and reads nothing again
#   WL10 the command the GUI launcher (pdk_launcher.sh) builds for a PDK and a schematic
#   WL11 a start sheet of the user's (XSCHEM_START_WINDOW) is not taken for a sheet of the
#        launch: with a sheet named it is replaced, with none it stays; WL11b it is read
#        again when this workarea has its symbols
#   WL12 a sheet whose symbols are in no library is read once, and nothing is said;
#        WL12b an rc of the user's own that makes the call: read again, no run.sh named
#   WL13 a name that is no file: the empty sheet of that name, and the terminal says so;
#        WL13b the dialog, in a session that is not driven through stdin; WL13c it does
#        not come up between two sheets
#   WL14 the window takes the place and size kept for the sheet, as with xschem's own
#        command line
#   WL15 the re-read writes no line in the action log
#   WL16 --lastopened through run.sh, alone and with a sheet named
#
# A workarea rc binds keys, so it needs Tk: this suite is in dcases only.
# Run: tests/headless/run_suites.sh test_workarea_launch_sheet_1900

set fail 0 ; set npass 0
proc check {name got want} {
  global fail npass
  if {$got eq $want} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$want}) : FAIL" ; incr fail }
  flush stdout
}
set here [file normalize [file dirname [info script]]]
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set no_recent_files 1 ; set ::update_recent_files 0 ; set ::autosave_backup 0

if {[catch {winfo exists .}]} {
  puts "skip: WL1 to WL16 -- a workarea rc binds keys, and this arm has no Tk"
} else {
  set S [test_scratch wl1900]
  set XS [file join $repo src xschem]
  # What the started xschem says of itself, written to the file named in WL_OUT: a dict.
  set REPORT [file join $S report.tcl]
  set fd [open $REPORT w]
  puts $fd {
    proc wl_missing {} {
      set n 0
      for {set i 0} {$i < [xschem get instances]} {incr i} {
        if {[xschem getprop instance $i cell::type] eq {missing}} { incr n }
      }
      return $n
    }
    set r [dict create]
    dict set r schname [xschem get schname]
    dict set r instances [xschem get instances]
    dict set r missing [wl_missing]
    dict set r env [info exists ::env(XSCHEM_WORKAREA_SHEET)]
    dict set r ntabs [xschem get ntabs]
    set rec {} ; catch {set rec $tctx::recentfile}
    dict set r recent $rec
    # `update` runs what the launch left for the event loop: a dialog it would raise is
    # caught here instead of shown, since nobody is there to close it
    set ::wl_alert {}
    proc alert_ {args} { lappend ::wl_alert [lindex $args 0] }
    set g {} ; catch {update ; set g [wm geometry .]}
    dict set r geometry $g
    dict set r alert $::wl_alert
    # every sheet named in WL_ALSO: the window it is in, and what that window holds
    set cur [xschem get current_win_path]
    set others {}
    foreach s $::env(WL_ALSO) {
      set w [xschem check_loaded $s]
      if {$w eq {}} { lappend others [list $s closed] ; continue }
      xschem new_schematic switch $w
      lappend others [list $w [xschem get schname] [expr {[xschem get instances] > 0}] [wl_missing]]
    }
    xschem new_schematic switch $cur
    dict set r others $others
    set fd [open $::env(WL_OUT) w] ; puts $fd $r ; close $fd
  }
  close $fd

  # Start CMD (a list) in CWD with TAIL after it, quit when started. Answers a dict: the
  # started xschem's report (every key -1 or empty when it wrote none), `err` (what it wrote
  # to stderr), `rc` (0 when it ended well). GATE is what keeps the launch off the user's
  # recent list, LOG what keeps it from writing an action log.
  set ::wl_n 0
  proc launch {cwd cmd tail {also {}} {gate {--pipe}} {log {--nolog}}} {
    set out [file join $::S out.[incr ::wl_n]]
    set ::env(WL_OUT) $out
    set ::env(WL_ALSO) $also
    set all [concat $cmd $tail $gate $log [list -q --command "source $::REPORT"]]
    set rc [catch {
      exec timeout 120 sh -c {cd "$1" && shift && exec "$@"} sh $cwd {*}$all \
        < /dev/null > $out.log 2> $out.err
    } msg]
    unset ::env(WL_OUT) ; unset ::env(WL_ALSO)
    set r [dict create schname {} instances -1 missing -1 env -1 ntabs -1 recent {} geometry {} alert {} others {}]
    if {[file exists $out]} {
      set fd [open $out r] ; set r [dict merge $r [string trim [read $fd]]] ; close $fd
    }
    set err {}
    if {[file exists $out.err]} { set fd [open $out.err r] ; set err [read $fd] ; close $fd }
    dict set r err $err
    dict set r rc $rc
    return $r
  }
  # The four things a row asks of one opened sheet: which sheet, that it has instances,
  # how many are without a symbol, how many "Symbol not found" lines xschem printed.
  proc seen {r} {
    list [dict get $r schname] [expr {[dict get $r instances] > 0}] [dict get $r missing] \
         [regexp -all {Symbol not found} [dict get $r err]]
  }
  proc says {r what} { expr {[string first $what [dict get $r err]] >= 0} }
  set AGAIN {was read again: every symbol is found now}

  set WS {
    sky130A    sky130A/xschem_libs/sky130_tests/LACG/schematic/LACG.sch
    ihp-sg13g2 ihp-sg13g2/xschem_libs/sg13g2_tests/IHP_testcases/schematic/IHP_testcases.sch
    gf180mcuD  gf180mcuD/xschem_libs/gf180mcu_tests/0_top/schematic/0_top.sch
  }
  foreach {ws rel} $WS {
    set sheet [file join $repo $rel]
    set run [list sh [file join $repo $ws run.sh]]
    set rc [file join $repo $ws cadence_style_rc]

    set r [launch $repo $run [list $sheet]]
    check "WL1 $ws: run.sh <sheet> opens the sheet with every symbol, and xschem printed no Symbol not found" \
      [list [seen $r] [dict get $r env] [dict get $r ntabs] [dict get $r rc]] [list [list $sheet 1 0 0] 0 0 0]

    set r [launch $repo [list $XS --script $rc] [list $sheet]]
    check "WL3 $ws: the rc as --script with the sheet on xschem's command line: read again, every symbol, and the line names run.sh" \
      [list [lrange [seen $r] 0 2] [says $r $AGAIN] [says $r "$ws/run.sh <sheet>"] [dict get $r ntabs] [dict get $r rc]] \
      [list [list $sheet 1 0] 1 1 0 0]

    set r [launch $repo $run [list --norecent $sheet]]
    check "WL4 $ws: run.sh with an option before the sheet: read again, every symbol, and the line does not send the user to run.sh" \
      [list [lrange [seen $r] 0 2] [says $r $AGAIN] [says $r {run.sh}] [dict get $r ntabs] [dict get $r rc]] \
      [list [list $sheet 1 0] 1 0 0 0]

    set r [launch $repo $run {}]
    check "WL6 $ws: run.sh without a sheet: the empty start sheet, and nothing is said about reading again" \
      [list [file isfile [dict get $r schname]] [dict get $r instances] [dict get $r missing] \
            [says $r {read again}] [dict get $r ntabs] [dict get $r rc]] {0 0 0 0 0 0}
  }

  # The rest on one workarea: the code is the shared proc.
  set ws sky130A
  set run [list sh [file join $repo $ws run.sh]]
  set rc [file join $repo $ws cadence_style_rc]
  set A [file join $repo sky130A xschem_libs sky130_tests LACG schematic LACG.sch]
  set B [file join $S second.sch]
  file copy -force $A $B

  set r [launch $repo $run [list $A $B] [list $A $B]]
  set o [dict get $r others]
  check {WL2 two sheets: the first is in the main window, the second in a window of its own, both with every symbol} \
    [list [lrange [lindex $o 0] 0 3] [lrange [lindex $o 1] 1 3] \
          [expr {[lindex $o 1 0] ne [lindex $o 0 0]}] [dict get $r ntabs] \
          [regexp -all {Symbol not found} [dict get $r err]] [dict get $r rc]] \
    [list [list .drw $A 1 0] [list $B 1 0] 1 1 0 0]

  set r [launch $repo $run [list $A --norecent $B] [list $A $B]]
  set o [dict get $r others]
  check {WL5 a sheet before the options and one after: the one xschem read itself keeps the main window, the other has a window of its own, both with every symbol} \
    [list [lrange [lindex $o 1] 0 3] [lrange [lindex $o 0] 1 3] \
          [expr {[lindex $o 1 0] ne [lindex $o 0 0]}] [dict get $r ntabs] [dict get $r schname] [dict get $r rc]] \
    [list [list .drw $B 1 0] [list $A 1 0] 1 1 $A 0]

  set sub [file join $S {a dir}]
  file mkdir $sub
  file copy -force $A [file join $sub rel.sch]
  file copy -force $A [file join $sub {my sheet.sch}]
  set got {}
  foreach name [list rel.sch ./rel.sch {my sheet.sch}] {
    set r [launch $sub $run [list $name]]
    lappend got [seen $r]
  }
  check {WL7 a relative name, a ./name and a name with a blank open from the directory the launcher was started in} \
    $got [list [list [file join $sub rel.sch] 1 0 0] [list [file join $sub rel.sch] 1 0 0] \
               [list [file join $sub {my sheet.sch}] 1 0 0]]

  # An ungated launch (no --pipe): this run's HOME is the throwaway, so the list it writes
  # is not the user's. Two sheets, one per launch: a list that already holds the sheet
  # would pass the second launch whatever it does.
  set armed [__scratch_home_armed]
  if {!$armed} {
    puts "skip: WL8 -- this run has the real HOME, and an ungated launch would write its recent list"
  } else {
    set RA [file join $S recent_a.sch] ; file copy -force $A $RA
    set RB [file join $S recent_b.sch] ; file copy -force $A $RB
    set r [launch $repo $run [list $RA] {} {}]
    set c [launch $repo [list $XS --script $rc] [list $RB] {} {}]
    check {WL8 an ungated launch puts the sheet in the recent list, as one named on xschem's own command line is} \
      [list [expr {[lsearch -exact [dict get $r recent] $RA] >= 0}] \
            [expr {[lsearch -exact [dict get $r recent] $RB] >= 0}] \
            [expr {[lsearch -exact [dict get $c recent] $RB] >= 0}] [lindex [seen $r] 2]] {1 0 1 0}
  }

  # --lastopened: xschem takes its sheet from the recent list, which WL8's second launch
  # left with recent_b.sch on top. That sheet is read before the rc like any other.
  if {!$armed} {
    puts "skip: WL16 -- this run has the real HOME, and the row needs the recent list WL8 wrote"
  } else {
    set r [launch $repo $run [list --lastopened]]
    set t [launch $repo $run [list $A --lastopened] [list $A $RB]]
    set o [dict get $t others]
    check {WL16 --lastopened through run.sh: the last sheet is read again and has every symbol; with a sheet named too it keeps the main window and the named sheet is on top} \
      [list [lrange [seen $r] 0 2] [says $r $AGAIN] [says $r {run.sh}] \
            [lrange [lindex $o 1] 0 3] [lrange [lindex $o 0] 1 3] [dict get $t schname] [dict get $r rc] [dict get $t rc]] \
      [list [list $RB 1 0] 1 0 [list .drw $RB 1 0] [list $A 1 0] $A 0 0]
  }

  # The GUI launcher's own command, built by its build_cmd in an interpreter of its own
  # (the file sets globals of its own), then started like the others.
  set li [interp create]
  $li eval [list set ::PDK_LAUNCHER_NO_UI 1]
  $li eval [list set ::argv {}]
  $li eval [list set ::argv0 pdk_launcher.tcl]
  set built {}
  if {[catch {
    $li eval [list source [file join $repo tools launcher pdk_launcher.tcl]]
    $li eval [list array set S [list pdk sky130A logdir {} netdir {} cell $A extra {} norecent 0]]
    set built [$li eval build_cmd]
  } err]} { puts "note: the GUI launcher did not load here: $err" }
  interp delete $li
  set r [launch $repo $built {}]
  check {WL10 the GUI launcher's command for a PDK and a schematic opens it with every symbol, and xschem printed no Symbol not found} \
    [list [seen $r] [dict get $r rc]] [list [list $A 1 0 0] 0]

  # A start sheet of the user's. Named the way src/xschemrc shows it (a library name), it
  # is found before the rc and not after, so the rc cannot tell it by its path.
  set START [file join $repo xschem_library examples 0_examples_top.sch]
  set tcl [list --tcl {set XSCHEM_START_WINDOW {0_examples_top.sch}}]
  set r [launch $repo $run [concat [list $A] $tcl] [list $A $START]]
  set n [launch $repo $run $tcl [list $START]]
  check {WL11 a start sheet is replaced by the sheet the launch names and opens nowhere else; with no sheet named it stays, and one whose symbols this workarea has not is not read again} \
    [list [lrange [seen $r] 0 2] [dict get $r ntabs] [lindex [dict get $r others] 1 1] \
          [dict get $n schname] [dict get $n ntabs] [says $n {read again}] [dict get $r rc] [dict get $n rc]] \
    [list [list $A 1 0] 0 closed $START 0 0 0 0]
  # A start sheet of the workarea's own libraries is read before them like any sheet.
  set SW [file join $S start_ws.sch] ; file copy -force $A $SW
  set w [launch $repo $run [list --tcl "set XSCHEM_START_WINDOW {$SW}"]]
  set d [launch $repo [list $XS --script $rc] [list --tcl "set XSCHEM_START_WINDOW {$SW}"]]
  check {WL11b a start sheet whose symbols this workarea has is read again, through run.sh and with the rc as --script, and the line names no run.sh: no sheet was named} \
    [list [lrange [seen $w] 0 2] [says $w $AGAIN] [says $w {run.sh}] [dict get $w ntabs] [dict get $w rc] \
          [lrange [seen $d] 0 2] [says $d $AGAIN] [says $d {run.sh}] [dict get $d rc]] \
    [list [list $SW 1 0] 1 0 0 0 [list $SW 1 0] 1 0 0]

  # A sheet with a symbol that is in no library, on xschem's own command line.
  set X [file join $S nosym.sch]
  set fd [open $X w]
  puts $fd "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
  puts $fd "C {no_such_lib_1900/no_such_cell.sym} 0 0 0 0 {name=x1}"
  close $fd
  set r [launch $repo [list $XS --script $rc] [list $X]]
  set b [launch $repo [list $XS --script [file join $repo src cadence_style_rc]] [list $A]]
  check {WL12 a sheet whose symbols are in no library of the launch is read once and nothing is said, under a workarea rc and under the base rc} \
    [list [seen $r] [says $r {read again}] [expr {[lindex [seen $b] 2] > 0}] [says $b {read again}] \
          [says $b {run.sh}] [dict get $r rc] [dict get $b rc]] \
    [list [list $X 1 1 1] 0 1 0 0 0 0]

  # An rc of the user's own that sources a workarea rc and makes the call itself: the sheet
  # is read again for it too, and the line names no run.sh, since none stands beside it.
  set OWN [file join $S own_rc.tcl]
  set fd [open $OWN w]
  puts $fd "source [list $rc]\ncadence::open_launch_sheet \[info script\]"
  close $fd
  set r [launch $repo [list $XS --script $OWN] [list $A]]
  check {WL12b an rc of the user's own that sources the workarea rc and makes the call: read again, every symbol, and the line names no run.sh} \
    [list [lrange [seen $r] 0 2] [says $r $AGAIN] [says $r {run.sh}] [dict get $r rc]] [list [list $A 1 0] 1 0 0]

  set NO [file join $S not_there.sch]
  set r [launch $repo $run [list $NO]]
  check {WL13 a name that is no file: the empty sheet of that name is open, the terminal says the file could not be opened, and a session driven through stdin raises no dialog} \
    [list [dict get $r schname] [dict get $r instances] [says $r "Unable to open file: $NO"] [dict get $r alert] [dict get $r rc]] \
    [list $NO 0 1 {} 0]
  if {!$armed} {
    puts "skip: WL13b -- this run has the real HOME, and an ungated launch would write its recent list"
  } else {
    set r [launch $repo $run [list $NO] {} {}]
    check {WL13b the same name in a session of the user's own: the dialog xschem raises for a sheet of its command line} \
      [list [dict get $r schname] [dict get $r alert] [dict get $r rc]] [list $NO [list "Unable to open file: $NO"] 0]
    # With a second sheet after it and separate windows, the window of the second sheet is
    # made with an `update`: the dialog must not come up there, between the two (the report
    # is what catches it, so a dialog raised before the report hangs this launch).
    set r [launch $repo $run [list $NO $B --tcl {set tabbed_interface 0}] [list $B] {}]
    check {WL13c a name that is no file followed by a sheet, in separate windows: the second sheet is open and the dialog is left for after} \
      [list [lrange [lindex [dict get $r others] 0] 1 3] [dict get $r alert] [dict get $r rc]] \
      [list [list $B 1 0] [list "Unable to open file: $NO"] 0]
  }

  if {!$armed} {
    puts "skip: WL14 -- this run has the real HOME, and the row writes the file of kept window geometries"
  } else {
    set GEO [file join $S geo.sch] ; file copy -force $A $GEO
    set gf [file join $::USER_CONF_DIR geometry]
    set got {}
    foreach cmd [list $run [list $XS --script $rc]] {
      file mkdir $::USER_CONF_DIR
      set fd [open $gf w] ; puts $fd [list $GEO 700x500+150+150] ; close $fd
      set r [launch $repo $cmd [list $GEO]]
      lappend got [dict get $r geometry]
    }
    check {WL14 the window takes the place and size kept for the sheet, through run.sh as with the sheet on xschem's own command line} \
      $got {700x500+150+150 700x500+150+150}
  }

  set LD [file join $S actionlog]
  file mkdir $LD
  set r [launch $repo [list $XS --script $rc] [list $A --logdir $LD] {} {--pipe} {}]
  set lines {}
  foreach f [glob -nocomplain -directory $LD *] {
    set fd [open $f r]
    foreach l [split [read $fd] \n] { if {[regexp {^xschem (re)?load} $l]} { lappend lines $l } }
    close $fd
  }
  check {WL15 the re-read happened and wrote no load or reload line in the action log, which is there} \
    [list [says $r $AGAIN] [expr {[llength [glob -nocomplain -directory $LD *]] > 0}] $lines] {1 1 {}}

  # Sourced by another script (this suite is the --script of this xschem), the rc must leave
  # the window alone: a sheet with a symbol that does not exist stays as it is, selection
  # and all (a re-read drops the selection), and the hand-over variable is not used.
  xschem load $X
  xschem select instance 0
  set ::env(XSCHEM_WORKAREA_SHEET) "$A\n"
  set before [list [xschem get schname] [xschem get lastsel]]
  uplevel #0 [list source [file join $repo sky130A cadence_style_rc]]
  check {WL9 the rc sourced by another script opens no sheet, reads none again and leaves the hand-over variable} \
    [list [list [xschem get schname] [xschem get lastsel]] [info exists ::env(XSCHEM_WORKAREA_SHEET)]] \
    [list $before 1]
  unset -nocomplain ::env(XSCHEM_WORKAREA_SHEET)
  xschem unselect_all
  xschem set_modify 0
}

puts "npass=$npass fail=$fail"
if {$fail == 0} { puts "OVERALL: ok ($npass checks)" } else { puts "OVERALL: FAIL ($fail of [expr {$npass + $fail}])" }
puts [expr {$fail == 0 ? "RESULT: ALL PASS" : "RESULT: $fail FAILED"}]
flush stdout
exit [expr {$fail != 0}]
