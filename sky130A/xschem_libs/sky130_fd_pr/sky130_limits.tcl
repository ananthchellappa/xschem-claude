# sky130_limits.tcl -- the Tcl reader of sky130_geometry_limits.txt, the table beside this
# file that says what a size property of a sky130_fd_pr instance may hold (issue 1788).
#
# It hands the table to the places that judge a size:
#   sky130_limits::spec   the devlim provider (src/property_form.tcl): a size edited out of
#                         range in the property form or by `xschem setprop` is set back,
#                         with a warning in the CIW; the form shows what a field may hold;
#                         the OP Analyzer takes its bounds from the same rules
#   sky130_drc            the standing check, named by the drc= attribute of the device
#                         symbols that have limits: an instance that is out of range as
#                         it stands is named in the CIW when its sheet is loaded, after an
#                         edit, and when its cell is netlisted. Nothing is changed by it
#   sky130_fet_drc        the name the MOSFET symbols have always called; the same check
# The values already in .sch files are corrected by sky130_geometry_cleanup.py (beside this
# file), which reads the same table.
#
# Proc definitions and one registration at the end; nothing else. Sourced by
# sky130A/sky130_procs.tcl. Fence: tests/headless/test_sky130_geometry_guards.tcl.

namespace eval sky130_limits {
  variable dir [file dirname [file normalize [info script]]]
  variable table {}     ;# one {models token rule values} per line of the table
  variable loaded 0
  variable names_of     ;# a library's top file -> {when read, the names it defines} (library_names)
  array set names_of {}
  variable max_bytes 64000000   ;# a model library larger than this is not read (library_names)
  variable lines_of     ;# {cell model} -> the table's lines for it (lines), kept: the standing
  array set lines_of {} ;# check asks once per instance of a sheet, on load and at netlist time
}

# Read the table. A line is `<models> <token> <rule> <values ...>`, `#` starts a comment.
proc sky130_limits::load {} {
  variable dir
  variable table
  variable loaded
  variable lines_of
  array unset lines_of
  set table {}
  set loaded 1
  set fd [open [file join $dir sky130_geometry_limits.txt] r]
  set txt [read $fd]
  close $fd
  foreach line [split $txt \n] {
    regsub {#.*$} $line {} line
    set w [regexp -all -inline {\S+} $line]
    if {[llength $w] < 3} continue
    lappend table [list [split [lindex $w 0] ,] [lindex $w 1] [lindex $w 2] [lrange $w 3 end]]
  }
}

# A model's name as the table and a model library spell it: lower case, without the
# sky130_fd_pr__ prefix.
proc sky130_limits::model_key {model} {
  set m [string tolower [string trim $model]]
  regsub {^sky130_fd_pr__} $m {} m
  return $m
}

# The table's lines for one instance: {token rule values} each, in table order. The
# instance's model decides; a model the table does not know falls back on the cell's own
# name, as the symbols name their models: nfet_01v8_nf and nfet3_01v8 are both nfet_01v8.
proc sky130_limits::lines {cell model} {
  variable table
  variable loaded
  variable lines_of
  if {!$loaded && [catch {sky130_limits::load} err]} {
    puts stderr "sky130_limits: the limits table was not read: $err"
  }
  set id [list $cell $model]
  if {[info exists lines_of($id)]} { return $lines_of($id) }
  regsub {_nf$} $cell {} c
  regsub {^([np])fet3_} $c {\1fet_} c
  set out {}
  foreach key [list [sky130_limits::model_key $model] $c] {
    if {$key eq {}} continue
    foreach row $table {
      lassign $row models tok rule vals
      foreach m $models {
        if {[string match $m $key]} { lappend out [list $tok $rule $vals] ; break }
      }
    }
    if {[llength $out]} break
  }
  set lines_of($id) $out
  return $out
}

# The devlim provider: the table's lines as devlim rules (the format is described at
# "Device geometry limits" in src/property_form.tcl). Bare numbers in microns, on
# sky130's 5 nm grid.
# A `fingers` width is the whole width on every cell but the *_nf ones, whose W is one
# finger's (their netlist multiplies it by nf).
proc sky130_limits::spec {cell model} {
  set rules {}
  foreach line [sky130_limits::lines $cell $model] {
    lassign $line tok rule v
    set a [lindex $v 0] ; if {$a eq {-}} { set a {} }
    set b [lindex $v 1] ; if {$b eq {-}} { set b {} }
    switch -- $rule {
      range   { lappend rules [list $tok $a $b] }
      pick    { lappend rules [list $tok {} {} {} pick $v] }
      fixed   { lappend rules [list $tok $a $a {} fixed] }
      count   { lappend rules [list $tok $a $b {} count] }
      whole   { lappend rules [list $tok $a {} {} whole] }
      sizes   {
        set pairs {}
        foreach p [lrange $v 1 end] { lappend pairs [split $p /] }
        lappend rules [list $tok {} {} [lindex $v 0] sizes $pairs]
      }
      fingers {
        lappend rules [list $tok $a $b [lindex $v 2] [expr {[string match *_nf $cell] ? {each} : {total}}]]
      }
    }
  }
  if {![llength $rules]} { return {} }
  return [dict create unit {} grid 0.005 rules $rules]
}

# The names the model library in use defines: every .subckt and .model reached from
# $::SKYWATER_MODELS/sky130.lib.spice through its .include and .lib lines (a library
# includes files from outside its own folder), lower case, as a dict. EMPTY when the
# list would not be whole -- no workarea rc was read, there is no such top file, a file
# it includes cannot be read, or the library is too large to read here -- and then
# nothing is said about any model's name: a line that a model is missing has to be true.
# For the same reason a list is not kept for ever: a library that is read again ten
# seconds or more after it was last read is read afresh, so a model added to it is
# found by the next load or netlist (reading the bundled library takes some tens of
# milliseconds; one sheet's check asks once per instance and is served from the list).
proc sky130_limits::library_names {} {
  variable names_of
  variable max_bytes
  if {![info exists ::SKYWATER_MODELS]} { return {} }
  set top [file normalize [file join $::SKYWATER_MODELS sky130.lib.spice]]
  if {[info exists names_of($top)] && [clock seconds] - [lindex $names_of($top) 0] < 10} {
    return [lindex $names_of($top) 1]
  }
  set names [dict create]
  set seen [dict create]
  set todo [list $top]
  set bytes 0
  set whole 1
  while {[llength $todo]} {
    set f [file normalize [lindex $todo 0]]
    set todo [lrange $todo 1 end]
    if {[dict exists $seen $f]} continue
    dict set seen $f 1
    if {![file isfile $f] || [catch {set fd [open $f r]}]} { set whole 0 ; break }
    incr bytes [file size $f]
    if {$bytes > $max_bytes} { close $fd ; set whole 0 ; break }
    set txt [read $fd]
    close $fd
    foreach {- - name} [regexp -all -inline -nocase -line {^\s*\.(subckt|model)\s+(\S+)} $txt] {
      dict set names [string tolower [lindex [split $name .] 0]] 1
    }
    foreach {- kw rest} [regexp -all -inline -nocase -line {^\s*\.(include|inc|lib)\s+(.*)$} $txt] {
      set w [regexp -all -inline {[^\s"']+} $rest]
      # `.lib <name>` alone opens a section of this file; with a file before it, it reads one
      if {![llength $w] || ([string tolower $kw] eq {lib} && [llength $w] < 2)} continue
      lappend todo [file join [file dirname $f] [lindex $w 0]]
    }
  }
  if {!$whole} { set names [dict create] }
  set names_of($top) [list [clock seconds] $names]
  return $names
}

# The standing check. A device symbol names it in drc=, with the sizes it has:
#   drc="sky130_drc {@name} {@symname} {@model} W {@W} L {@L}"
# and it answers one line per finding, or nothing: what devlim::violations says of the
# instance's sizes, and a line for a model the library in use does not define (a
# simulation stops on such an instance). A size that is not a plain number (a parameter,
# an expression) is not judged, nor is a model that is not a plain name.
proc sky130_drc {instance symbol model args} {
  set cell [lindex [split $symbol /] end]
  regsub {\.sym$} $cell {} cell
  set prop {}
  foreach {tok val} $args {
    set val [string trim $val]
    if {[regexp {^[-+]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][-+]?[0-9]+)?$} $val]} { append prop "$tok=$val " }
  }
  set res {}
  if {[info commands ::devlim::violations] ne {}} {
    foreach m [devlim::violations $instance $cell $model $prop] { append res $m \n }
  }
  set key [sky130_limits::model_key $model]
  if {[regexp {^[a-z0-9_]+$} $key]} {
    set names [sky130_limits::library_names]
    if {[dict size $names] && ![dict exists $names sky130_fd_pr__$key]} {
      append res "$instance ($model): the model library in use has no model of this name, so a simulation stops on it" \n
    }
  }
  return $res
}

# The MOSFET symbols' checker, by the name and the arguments they have always used.
proc sky130_fet_drc {instance symbol model w l {nf 1}} {
  return [sky130_drc $instance $symbol $model W $w L $l nf $nf]
}

if {[info procs ::devlim::register] ne {}} { devlim::register sky130_limits::spec }
