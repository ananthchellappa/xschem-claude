# The test case of a refused move (issue 1817). While the FLUID trace is on, move.c records
# the move in hand in the array ::fluid_case_now and calls fluid_case::save when the move is
# refused or a wire is held. Everything in a case is DATA: names, texts and paths may hold
# any character, so they are only ever written with list quoting, never built into code.
# The folder's case.tcl makes the same move again through fluid_case::replay.

namespace eval fluid_case {
  # Every Tcl variable move.c and the code its commit reaches read. Row V1 of
  # tests/headless/test_fluid_capture_1817.tcl fails when one is missing.
  variable vars {
    autotrim_wires cadgrid cadsnap disable_unique_names draw_crosshair fluid_editing
    fluid_enforce_invariants fluid_idempotence_violation fluid_trial_seconds incr_hilight label_ride
    label_splits_wires live_cursor2_backannotate lvs_ignore erc_open_net_is_error
    erc_shorted_output_is_error orthogonal_wiring spiceprefix tabbed_interface tabstop
    wire_exit_stub
    cadence_compat enable_stretch infix_interface intuitive_interface netlist_type
    unselect_partial_sel_wires undo_type
    annot_show annot_voltage_layer cairo_font_name custom_label_prefix nocairo_font_xscale
    nocairo_font_yscale show_hidden_texts show_pin_names sym_pin_name_size use_lab_wire
    use_label_prefix
  }
  # recorded, but a replay leaves them as they are: they do not shape a move
  variable keep {
    draw_crosshair fluid_idempotence_violation fluid_trial_seconds netlist_type tabbed_interface undo_type
  }
  variable last {}      ;# what the last save recorded, for a replay to compare
  variable map          ;# a replay's symbol references -> the copies in the case
  array set map {}
}

proc fluid_case::tmpdir {} {
  foreach v {TMPDIR TEMP TMP} {
    if {[info exists ::env($v)] && $::env($v) ne {}} { return $::env($v) }
  }
  return /tmp
}

proc fluid_case::get {file {off 0}} {
  set f [open $file r]
  fconfigure $f -translation binary
  seek $f $off
  set s [read $f]
  close $f
  return $s
}

# a failed write (a full disk) raises, at the latest in close
proc fluid_case::put {file text {binary 0}} {
  set f [open $file w]
  if {$binary} { fconfigure $f -translation binary }
  puts -nonewline $f $text
  close $f
}

# called from C: "test case saved in <folder>", or why there is none. Never raises.
proc fluid_case::save {} {
  set dir {}
  if {[catch { fluid_case::write_case dir } err]} {
    set err [string map {\n { }} $err]
    if {$dir eq {}} { return "no test case: $err" }
    return "test case not complete: $err; what there is is in $dir"
  }
  return "test case saved in $dir"
}

proc fluid_case::write_case {dirvar} {
  upvar 1 $dirvar dir
  upvar #0 ::fluid_case_now now
  variable vars
  variable last
  set last [array get now]
  array set c $last
  if {$c(before) eq {} || $c(attempted) eq {}} {
    error "cannot write beside $c(log)"
  }
  set base $c(log)
  if {[file extension $base] eq {.log}} { set base [file rootname $base] }
  for {set n 1} {[file exists ${base}_refused_$n]} {incr n} {}
  file mkdir ${base}_refused_$n
  set dir ${base}_refused_$n
  put [file join $dir before.sch] [get $c(before)] 1
  put [file join $dir attempted.sch] [get $c(attempted)] 1
  put [file join $dir trace.log] [get $c(log) $c(log_off)] 1
  set c(symbols) [copy_symbols $dir $c(refs) $c(sheet)]
  set c(settings) {}
  foreach v $vars {
    if {[info exists ::$v]} { lappend c(settings) $v [set ::$v] }
  }
  set c(followers) {}
  foreach o $c(grabbed) {
    if {[lsearch -exact $c(selection) $o] < 0} { lappend c(followers) $o }
  }
  set c(format) 1
  set c(time) [clock format [clock seconds]]
  set c(program) [info nameofexecutable]
  catch { append c(program) " of [clock format [file mtime [info nameofexecutable]]]" }
  set c(commit) [commit]
  foreach k {before attempted log log_off refs} { unset c($k) }
  put [file join $dir why.txt] [why [array get c]]
  set t "# A recorded move (xschem issue 1817): why.txt says what happened. To make it again:\n"
  append t "#   ./src/xschem --nogui --pipe -q --nolog --script <this folder>/case.tcl\n"
  append t "# (with a window, leave out --nogui --pipe -q). All that follows is data.\n"
  foreach k [lsort [array names c]] { append t [list set fluid_case_data($k) $c($k)] \n }
  append t "fluid_case::replay \[file dirname \[file normalize \[info script\]\]\] "
  append t "\[array get fluid_case_data\]\n"
  put [file join $dir case.tcl] $t
}

# the commit of the source tree the program runs from, if it runs from one
proc fluid_case::commit {} {
  set top [file dirname $::XSCHEM_SHAREDIR]
  if {![file exists [file join $top .git]]} { return {} }
  if {[catch { exec git -C $top rev-parse HEAD } h]} { return {} }
  return $h
}

# copy every symbol file the sheet uses, and those the copies use, to symbols/<reference>;
# answer {reference file copy note} for each. A reference that is not a plain relative path
# goes to symbols/_other/<n>/.
proc fluid_case::copy_symbols {dir refs sheet} {
  set todo [lsort -unique $refs]
  array set seen {}
  set out {}
  for {set i 0} {$i < [llength $todo]} {incr i} {
    set ref [lindex $todo $i]
    if {[info exists seen($ref)]} continue
    set seen($ref) 1
    if {[regexp {^[^ \t()]+\([^()]*\)[ \t]*$} $ref]} { lappend out [list $ref {} {} generator]; continue }
    if {[regexp {^https?://} $ref]} { lappend out [list $ref {} {} web]; continue }
    set abs [abs_sym_path $ref]
    if {![file isfile $abs]} {
      set abs [abs_sym_path $ref {} [linsert $::pathlist 0 [file dirname $sheet]]]
    }
    if {![file isfile $abs]} { lappend out [list $ref $abs {} {no such file}]; continue }
    set copy [file join symbols _other $i [string map {~ _} [file tail $abs]]]
    if {[file pathtype $ref] eq {relative} && [lsearch -exact [file split $ref] ..] < 0} {
      set copy [file join symbols $ref]
    }
    if {[catch {
      if {[file exists [file join $dir $copy]]} { set copy [file join symbols _other $i [file tail $abs]] }
      file mkdir [file dirname [file join $dir $copy]]
      set text [get $abs]
      put [file join $dir $copy] $text 1
    } err]} { lappend out [list $ref $abs {} $err]; continue }
    lappend out [list $ref $abs $copy {}]
    foreach {all r} [regexp -all -inline -line {^C \{([^{}\\]+)\}} $text] { lappend todo $r }
  }
  return $out
}

# why.txt, in plain words
proc fluid_case::why {data} {
  array set c $data
  array set head {
    refused    {The move was refused: it would short or merge nets. The sheet is unchanged.}
    held       {The wire was not moved: no place for it was found. The sheet is unchanged.}
    {part held} {The move was made, but a wire in it was not moved.}
  }
  set t "$head($c(kind))\n"
  foreach l [split "$c(why)$c(held)" \n] { if {$l ne {}} { append t "  $l\n" } }
  set steps [llength [lsearch -all -regexp $c(events) {^step }]]
  append t "\nThe move: ($c(dx),$c(dy)) from ($c(anchor_x),$c(anchor_y)), rotation $c(rot), flip $c(flip)"
  append t "[expr {$c(rotatelocal) ? { (each object about itself)} : {}}], $steps live steps, "
  append t "[expr {$c(drag) ? {mouse drag} : {not a mouse drag (a key, a menu or a script)}}]\n"
  append t "Connected ends follow; new wires where pins touch: [expr {$c(kissing) ? {yes} : {no}}]\n"
  foreach {what list} [list "Selected by the user" $c(selection) "Grabbed by the program" $c(followers)] {
    append t "$what:\n"
    foreach o $list {
      foreach {type layer n bits where name} $o break
      append t "  $type $n $where $name"
      if {$type eq {wire} && $bits != 1} {
        append t "  (its [expr {$bits & 2 ? {first} : {second}}] end only)"
      }
      append t "\n"
    }
  }
  append t "\nSheet: $c(sheet) ([expr {$c(modified) ? {with unsaved edits} : {no unsaved edits}}]"
  append t ", level $c(sheet_level) $c(sheet_path), window $c(window))\nTime: $c(time)\n"
  append t "Program: xschem $c(version), $c(program)[expr {$c(has_window) ? {} : {, no window}}]\n"
  if {$c(commit) ne {}} { append t "Source tree at commit $c(commit)\n" }
  foreach s $c(symbols) {
    if {[lindex $s 3] ne {}} { append t "Symbol not copied: [lindex $s 0] ([lindex $s 3])\n" }
  }
  return $t
}

# ---- the replay ------------------------------------------------------------------------

# from here on the references in the case resolve to its own copies
proc fluid_case::use_symbols {dir symbols} {
  variable map
  array unset map
  set i 0
  foreach s $symbols {
    foreach {ref abs copy note} $s break
    incr i
    if {$copy ne {}} { set map($ref) [file join $dir $copy]
    } elseif {$note eq {no such file}} { set map($ref) [file join $dir symbols _missing $i] }
  }
  if {[info procs ::fluid_case_abs_sym_path] eq {}} {
    rename ::abs_sym_path ::fluid_case_abs_sym_path
    proc ::abs_sym_path {fname {ext {}} {paths {}}} {
      set key $fname
      if {$ext ne {}} { set key [file rootname $fname]$ext }
      if {[info exists ::fluid_case::map($key)]} { return $::fluid_case::map($key) }
      return [::fluid_case_abs_sym_path $fname $ext $paths]
    }
  }
}

# a sheet's text without the net names the program stamps on the wires: any move refreshes them
proc fluid_case::unstamped {text} {
  regsub -all -line {^(N [^\{]*)\{lab=[^{}]*\}$} $text {\1{}} text
  return $text
}

# make the recorded move again; 1 = the same verdict, reasons and geometry
proc fluid_case::replay {dir data} {
  variable last
  variable keep
  array set c $data
  if {$c(format) != 1} { error "this test case is of a newer format ($c(format))" }
  if {[xschem get modified]} { error "the open sheet has unsaved edits: replay in a fresh program" }
  set work [file join [tmpdir] fluid_replay_[pid]_[clock clicks]]
  file mkdir $work
  set diff {}

  foreach {v val} $c(settings) { if {[lsearch -exact $keep $v] < 0} { set ::$v $val } }
  use_symbols $dir $c(symbols)
  put [file join $work before.sch] [get [file join $dir before.sch]] 1
  xschem fluid_trace load [file join $work before.sch] $c(manhattan_lines) $c(zoom)
  foreach {v val} $c(settings) { if {$v eq {netlist_type}} { xschem set netlist_type $val } }
  xschem fluid_trace write [file join $work loaded.sch]
  if {[get [file join $work loaded.sch]] ne [get [file join $dir before.sch]]} { lappend diff {the sheet as loaded} }
  set boxes 0
  set n 0
  foreach b $c(boxes) { incr boxes [eval [list xschem fluid_trace box $n] $b]; incr n }
  foreach o $c(selection) {
    foreach {type layer n bits where name} $o break
    xschem fluid_trace select $type $layer $n $bits $name
  }

  xschem fluid_trace start [file join $work replay.log]
  set last {}
  set flags stretch
  if {$c(kissing)} { lappend flags kissing }
  set live [lsearch -inline -regexp $c(events) {^(step|rotate|flip)}]
  if {$live ne {}} {
    foreach e $c(events) {
      foreach {what x y} $e break
      switch -- $what {
        start { eval [list xschem move_objects start $x $y] $flags }
        step  { xschem move_objects step $x $y }
        end   { if {$x != 0 || $y != 0} { xschem move_objects end $x $y } else { xschem move_objects end } }
        default {
          if {[xschem get mousex_snap] != $x || [xschem get mousey_snap] != $y} {
            xschem move_objects step $x $y
          }
          xschem $what
        }
      }
    }
  } else {
    eval [list xschem move_objects $c(dx) $c(dy) $c(rot) $c(flip)] [expr {$c(rotatelocal) ? {local} : {}}] \
      [list -anchor $c(anchor_x) $c(anchor_y)] $flags
  }
  xschem fluid_trace write [file join $work after.sch]
  set case [file join $work replay_refused_1]
  array set r {kind {not refused} why {} held {}}
  array set r $last
  xschem fluid_trace stop

  puts "replay: $dir"
  puts "replay: recorded $c(time) on $c(sheet)"
  if {$r(kind) ne $c(kind)} { lappend diff "the verdict ($c(kind) when recorded, $r(kind) now)" }
  puts "replay: verdict: $r(kind)"
  foreach {k what} {why {the reasons} held {the held wires}} {
    if {$r($k) ne $c($k)} { lappend diff $what }
    foreach l [split $r($k) \n] { if {$l ne {}} { puts "replay: reason: $l" } }
  }
  if {$last ne {}} {
    foreach {k what} {selection {the selection} grabbed {what was grabbed} kissing {the new wires at pins}
        kissed {the new wires at pins} boxes {the symbol boxes} zoom {the zoom}
        manhattan_lines {the way a wire bends} dx {the distance} dy {the distance} rot {the rotation} flip {the flip} rotatelocal {the rotation}
        anchor_x {the anchor} anchor_y {the anchor}} {
      if {$r($k) ne $c($k) && [lsearch -exact $diff $what] < 0} { lappend diff $what }
    }
    if {[catch {
      if {[get [file join $case attempted.sch]] ne [get [file join $dir attempted.sch]]} {
        lappend diff {the geometry the move would make}
      }
    }]} { lappend diff {the geometry the move would make} }
  }
  if {$c(kind) ne {part held} &&
      [unstamped [get [file join $work after.sch]]] ne [unstamped [get [file join $dir before.sch]]]} {
    lappend diff {the sheet after the move}
  }
  foreach s $c(symbols) {
    if {[lindex $s 3] ne {}} { puts "replay: note: symbol not in the case: [lindex $s 0] ([lindex $s 3])" }
  }
  if {$diff ne {} && $boxes} {
    puts "replay: note: $boxes of the recorded symbol boxes came out different here (text is measured by\
 the font and the zoom); the recorded ones were used, but not for what moves"
  }
  if {$diff eq {}} {
    file delete -force $work
    puts "REPLAY: same"
    return 1
  }
  puts "REPLAY: different: [join $diff {, }] (kept: $work)"
  return 0
}
