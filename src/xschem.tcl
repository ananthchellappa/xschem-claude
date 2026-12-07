#
#  File: xschem.tcl
#
#  This file is part of XSCHEM,
#  a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
#  simulation.
#  Copyright (C) 1998-2024 Stefan Frederik Schippers
#
#  This program is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 2 of the License, or
#  (at your option) any later version.
#
#  This program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program; if not, write to the Free Software
#  Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA

### INUTILE integration (spice stimuli generator from a higher level description language)
proc inutile_line {txtlabel} {
   toplevel .inutile_line -class Dialog
   set X [expr {[winfo pointerx .inutile_line] - 60}]
   set Y [expr {[winfo pointery .inutile_line] - 35}]
   wm geometry .inutile_line "+$X+$Y"
   wm transient .inutile_line [xschem get topwindow]
   label .inutile_line.l1  -text $txtlabel
   entry .inutile_line.e1   -width 60
   entry_replace_selection .inutile_line.e1
   .inutile_line.e1 delete 0 end
   .inutile_line.e1 insert 0 $tctx::retval
   button .inutile_line.b1 -text "OK" -takefocus 0 -command \
   {
     set tctx::retval [.inutile_line.e1 get ]
     destroy .inutile_line
   }
   bind .inutile_line <Return> {
     set tctx::retval [.inutile_line.e1 get ]
     destroy .inutile_line
   }
   pack .inutile_line.l1 -side top -fill x
   pack .inutile_line.e1  -side top -fill both -expand yes
   pack .inutile_line.b1 -side top -fill x
   grab set .inutile_line
   focus .inutile_line.e1
   tkwait window .inutile_line
   return $tctx::retval
}

proc inutile_write_data {w f} {
 set fid [open $f w]
 set t [$w get  0.0 {end - 1 chars}]
 puts  -nonewline $fid $t
 close $fid
}

proc inutile_read_data {w f} {
 set fid [open $f r]
 set t [read $fid]
 $w delete 0.0 end
 $w insert 0.0 $t
 close $fid
}

proc inutile_template {w f} {
 set fid [open $f r]
 set t [read $fid]
 $w insert 0.0 $t
 close $fid
}

proc inutile_get_time {} {
 global netlist_dir
 regsub {/$} $netlist_dir {} netlist_dir
 set fileid [open "$netlist_dir/inutile.simulationtime"  "RDONLY"]
 .inutile.buttons.time delete 0 end
 .inutile.buttons.time insert 0 [read -nonewline $fileid]
 close $fileid
 file delete "$netlist_dir/inutile.simulationtime"
}

proc inutile_alias_window {w filename} {
 catch {destroy $w}
 toplevel $w -class Dialog
 wm title $w "(IN)UTILE ALIAS FILE: $filename"
 wm iconname $w "ALIAS"
 # wm transient $w [xschem get topwindow]

 set fileid [open $filename "RDONLY CREAT"]
 set testo [read $fileid]
 close $fileid
 frame $w.buttons -takefocus 0
 pack $w.buttons -side bottom -fill x -pady 2m
 text $w.text -undo 1 -relief sunken -bd 2 -yscrollcommand "$w.scroll set" -setgrid 1 \
	 -height 30
 scrollbar $w.scroll -command "$w.text yview"
 button $w.buttons.dismiss -text Dismiss -command "destroy $w" -takefocus 0
 button $w.buttons.save -text Save -command "inutile_write_data $w.text \"$filename\"" -takefocus 0
 button $w.buttons.load -text Reload -command "inutile_read_data $w.text \"$filename\"" -takefocus 0
 pack $w.buttons.dismiss $w.buttons.save $w.buttons.load -side left -expand 1

 pack $w.scroll -side right -fill y
 pack $w.text -expand yes -fill both
 $w.text insert 0.0 $testo
}

proc inutile_help_window {w filename} {
 catch {destroy $w}
 toplevel $w -class Dialog
 wm title $w "(IN)UTILE ALIAS FILE"
 wm iconname $w "ALIAS"
 # wm transient $w [xschem get topwindow]

 frame $w.buttons -takefocus 0
 pack $w.buttons -side bottom -fill x -pady 2m
 button $w.buttons.dismiss -text Dismiss -command "destroy $w" -takefocus 0
 button $w.buttons.save -text Save -command "inutile_write_data $w.text \"$filename\"" -takefocus 0
 pack $w.buttons.dismiss  $w.buttons.save -side left -expand 1

 text $w.text -undo 1 -relief sunken -bd 2 -yscrollcommand "$w.scroll set" -setgrid 1 \
	 -height 30 -width 90
 scrollbar $w.scroll -command "$w.text yview" -takefocus 0
 pack $w.scroll -side right -fill y
 pack $w.text -expand yes -fill both
 set fileid [open $filename "RDONLY CREAT"]
 $w.text insert 0.0 [read $fileid]
 close $fileid
}

proc inutile_translate {f} {
  global XSCHEM_SHAREDIR netlist_dir
  regsub {/$} $netlist_dir {} netlist_dir
  set p $XSCHEM_SHAREDIR/utile
  set savedir [pwd]
  cd $netlist_dir
  eval exec awk -f $p/preprocess.awk \"$f\" | awk -f $p/expand_alias.awk | awk -f $p/param.awk | awk -f $p/clock.awk | awk -f $p/stimuli.awk
  cd $savedir
}

proc inutile { {filename {}} {wait {}} } {
  global XSCHEM_SHAREDIR netlist_dir

  if {$wait ne {}} {
    xschem set semaphore [expr {[xschem get semaphore] +1}]
  }
  if { ![string compare $filename  ""]  } then {
   tk_messageBox -type ok -message "Please give a file name as argument"
   return
  }
  toplevel .inutile -class Dialog
  wm title .inutile "(IN)UTILE (Stefan Schippers, sschippe)"
  wm iconname .inutile "(IN)UTILE"
  # wm transient .inutile [xschem get topwindow]
  set utile_path $XSCHEM_SHAREDIR/utile
  set tctx::retval {}
  frame .inutile.buttons -takefocus 0
  pack .inutile.buttons -side bottom -fill x -pady 2m
  button .inutile.buttons.translate -takefocus 0 -text Translate -command "
    inutile_write_data .inutile.text \"$filename\"
    inutile_translate \"$filename\"
    inutile_get_time"
  button .inutile.buttons.dismiss -takefocus 0 -text Dismiss -command "destroy .inutile"
  button .inutile.buttons.code -takefocus 0 -text "Help" \
     -command "inutile_help_window .inutile.help $utile_path/utile.txt"
  text .inutile.text -undo 1 -relief sunken -bd 2 -yscrollcommand ".inutile.scroll set" -setgrid 1 -height 30
  scrollbar .inutile.scroll -command {.inutile.text yview}
  button .inutile.buttons.save -takefocus 0 -text Save -command "
    set tctx::retval \"$filename\"
    set filename \[inutile_line {Filename}\]
    inutile_write_data .inutile.text \"$filename\""
  button .inutile.buttons.load -takefocus 0 -text Reload -command "
    set tctx::retval \"$filename\"
    set filename \[inutile_line {Filename}\]
    inutile_read_data .inutile.text \"$filename\""
  button .inutile.buttons.send -takefocus 0 -text "Template" -command "
    if { !\[string compare \[.inutile.text get 0.0 {end - 1 chars}\]  {}\]} {
      inutile_template  .inutile.text  $utile_path/template.stimuli}"
  label .inutile.buttons.timelab -text "time:"
  entry .inutile.buttons.time  -width  11
  entry_replace_selection .inutile.buttons.time
  pack .inutile.buttons.dismiss .inutile.buttons.code \
       .inutile.buttons.load .inutile.buttons.save .inutile.buttons.translate \
       .inutile.buttons.send .inutile.buttons.timelab \
       .inutile.buttons.time  -side left -expand 1
  pack .inutile.scroll -side right -fill y
  pack .inutile.text -expand yes -fill both
  if { [file exists $filename] }  {
    set fileid [open $filename "RDONLY"]
    .inutile.text insert 0.0 [read $fileid]
    close $fileid
  }
  set tmp [.inutile.text index end]
  regsub {\..*$} $tmp {} lines
  for {set i 1} {$i <= $lines} {incr i} {
   set tmp [.inutile.text get $i.0 "$i.0 lineend"]
   if [regexp {^(include)|(\.include)} $tmp  ] {
    inutile_alias_window .inutile.tw$i [lindex $tmp 1]
   }
  }
  if {$wait ne {}} {
    tkwait window .inutile
    xschem set semaphore [expr {[xschem get semaphore] -1}]
  }
}

### End INUTILE integration

### for tclreadline: disable customcompleters
proc completer { text start end line } { return {}}

# set 'var' with '$val' if 'var' not existing
proc set_ne { var val } {
    upvar #0 $var v
    if { ![info exists v ] } {
      set v $val
    }
}


# $execute(id) is an integer identifying the last running pipeline
#       set id $execute(id) to get the current subprocess id in variable 'id'
# $execute(status,$id) contains the status argument as given in proc execute
# $execute(pipe,$id) contains the channel descriptor to read or write as specified in status
# $execute(data,$id) contains the stdout of the pipeline (output data)
# $execute(cmd,$id) contains the pipeline command
# $execute(win_path,$id) contains the xctx->current_win_path that started the command
# $execute(exitcode,id) contains the exit code. This variable will not be deleted at the end
# when subprocess ends all execute(...,$id) data is cleared (except execute(exitcode,id)
#
# The following post-mortem data is available for last finished process:
#   execute(cmd,last)     : the command
#   execute(win_path,last): the xctx->current_win_path that started the last command
#   execute(data,last)    : the data
#   execute(error,last)   : the errors (stderr)
#   execute(status,last)  : the status argument as was given when calling proc execute
#   execute(exitcode,last): exit code of last finished process
#
# execute service function
proc execute_fileevent {id} {
  global execute OS has_x errorCode

  append execute(data,$id) [read $execute(pipe,$id) 1024]
  if { ![regexp -nocase {windows} $OS] && ![regexp -nocase {cygwin} $OS]} {
    set eof [eof $execute(pipe,$id)]
    # handle processes that close stdout. Read pipe will go into eof condition
    # but process is still running. Doing a close operation in blocking mode
    # will block execution until process exits.
    # In this situation we avoid setting pipe to blocking mode and do an
    # asynchronous close. We lose exit status and stderr though, but
    # avoid the program to freeze waiting for process to exit.
    set lastproc [lindex [pid $execute(pipe,$id)] end]
    set ps_status [exec ps -o state= -p $lastproc]
    set finished [regexp Z $ps_status] ;# if zombie consider process to be finished.
    if { $eof && !$finished} {
      after 2000 "execute_fileevent $id"
      fileevent $execute(pipe,$id) readable ""
      # puts "rescheduling $id"
      return
    }
  } else {
    set eof [eof $execute(pipe,$id)]
    set finished 1
  }
  if {$eof} {
      set report [regexp {1} $execute(status,$id)]
      fileevent $execute(pipe,$id) readable ""
      # setting pipe to blocking before closing allows to get pipeline exit status
      # do not ask status for processes that close stdout/stderr, as eof might
      # occur before process ends and following close blocks until process terminates.
      if {$finished} {fconfigure $execute(pipe,$id) -blocking 1}
      set exit_status 0
      set catch_return [eval catch [list {close $execute(pipe,$id)} err] ]
      # puts "catch_return=$catch_return"
      if {$catch_return} {
        # puts "errorCode=$errorCode"
        if {"NONE" == [lindex $errorCode 0]} {
          set exit_status 0
        } elseif {"CHILDSTATUS" == [lindex $errorCode 0]} {
          set exit_status [lindex $errorCode 2]
          # puts "exit_status=$exit_status"
        } else {
          set exit_status  $catch_return
        }
        if {$exit_status != 0} {
          if {$report} {viewdata "Failed: $execute(cmd,$id)\nstderr:\n$err\ndata:\n$execute(data,$id)"}
        } else {
          if {$report} {viewdata "Completed: $execute(cmd,$id)\nstderr:\n$err\ndata:\n$execute(data,$id)"}
        }
      } else {
        if {$report} {viewdata "Completed: $execute(cmd,$id)\ndata:\n$execute(data,$id)"}
      }
      set execute(exitcode,last) $exit_status
      set execute(exitcode,$id) $exit_status
      set execute(cmd,last) $execute(cmd,$id)
      set execute(win_path,last) $execute(win_path,$id)
      set execute(data,last) $execute(data,$id)
      if { ![info exists err] } { set err {} }
      set execute(error,last) $err
      set execute(status,last) $execute(status,$id)

      if { [info exists tctx::$execute(win_path,$id)_simulate_id] } {
        if { [set tctx::$execute(win_path,$id)_simulate_id] eq $id } {
          unset tctx::$execute(win_path,$id)_simulate_id
        }
      }

      if {[info exists execute(callback,$id)] && $execute(callback,$id) ne {}} {
        # puts  $execute(callback,$id)
        # puts $execute(win_path,$id)
        eval uplevel #0 [list $execute(callback,$id)]
      }
      catch {unset execute(callback,$id)}

      if { ![info exists exit_status] } { set exit_status 0 }
      unset execute(pipe,$id)
      unset execute(data,$id)
      unset execute(status,$id)
      unset execute(cmd,$id)
      unset execute(win_path,$id)
      # apply a delay, process does not disappear immediately.
      if {[info exists has_x] && [winfo exists .processlist]} { after 250 {insert_running_cmds .processlist.f2.lb}}
  }
}

proc execute_wait {status args} {
  global execute
  set id [eval execute $status $args]
  if {$id == -1} {
    return -1
  }
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  vwait execute(pipe,$id)
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return $id
}

# equivalent to the 'exec' tcl function but keeps the event loop
# responding, so widgets get updated properly
# while waiting for process to end.
# status:
#   rw     open pipe in 'r+' (read write) mode instead of 'r'
#   line   set line buffering mode of channel
#   none   set no channel buffering.
#   1      get status report at process end
#   0      no status report
#
# These options can be combined as in '1rwline' of '1rnone'
#
proc execute {status args} {
  global execute has_x
  if {![info exists execute(id)]} {
      set execute(id) 0
  } else {
      incr execute(id)
  }
  set id $execute(id)
  if { [info exists execute(callback)] } {
    set execute(callback,$id) $execute(callback)
    unset execute(callback)
  }
  set mode r
  if {[regexp {rw} $status]} {
    set mode r+
  }
  if { [catch {open "|$args" $mode} err] } {
    puts stderr "Proc execute error: $err"
    if { [info exists has_x]} {
        tk_messageBox -message  \
          "Can not execute '$args': ensure it is available on the system. Error: $err" \
           -icon error -parent [xschem get topwindow] -type ok
    }
    return -1
  } else {
    set pipe $err
  }
  set execute(status,$id) $status
  set execute(pipe,$id) $pipe
  set execute(cmd,$id) $args
  set execute(win_path,$id) [xschem get current_win_path]
  set execute(data,$id) ""

  # Apply a delay to catch the new process.
  if {[info exists has_x] && [winfo exists .processlist]} { after 250 {insert_running_cmds .processlist.f2.lb}}
  fconfigure $pipe -blocking 0
  if {[regexp {line} $status]} {
    fconfigure $pipe -buffering line
  }
  if {[regexp {none} $status]} {
    fconfigure $pipe -buffering none
  }
  fileevent $pipe readable "execute_fileevent $id"
  return $id
}

# kill selected sub-processes by looking up their command strings
# into all running sub-processes, killing the matching ones
# with the supplied 'sig'.
proc kill_running_cmds {{lb {}} sig} {
  global execute
  if { [regexp {^[0-9]+$} $lb] && $lb >= 0 } {
    set id $lb
    if { [info exists execute(pipe,$id)] } {
      set pid [pid $execute(pipe,$id)]
      exec kill $sig $pid
    } else {
      return 0
    }
  } else {
    set selected [$lb curselection]
    foreach idx $selected {
      set cmd1 [$lb get $idx]
      foreach  {id pid cmd2} [get_running_cmds] {
        # puts "$cmd1\n$cmd2 \n$pid"
        if { $cmd1 eq $cmd2 } {
          exec kill $sig $pid
          break
        }
      }
    }
    after 250 insert_running_cmds $lb
  }
  # apply a delay, after a kill command process does not disappear
  # immediately.
  return 1
}

# refresh list of running commands in dialog box
proc insert_running_cmds {lb} {
  $lb delete 0 end
  foreach {id pid cmd} [get_running_cmds] {
    # puts "inserting $cmd"
    $lb insert end $cmd
  }
}

# periodically update status
# ---- Pass 2a: net-highlight animation (blink) -------------------------------------------
# A per-window self-rescheduling timer (precedent: update_process_status below) that triggers
# a regional redraw at blink edges. Only a VISIBLE window with >=1 highlighted net whose style
# blinks runs a timer; everything else is cancelled. The C side does the actual on/off gating
# (draw_hilight_net) and the change-detected regional redraw (redraw_hilight_region); these
# procs just own the after-ids. net_hilight_animate is the global kill-switch.
# net_hilight_anim_update {win} is called from C after any highlight/style change to (re)start
# or cancel the loop; the C 'xschem get net_hilight_animated' query decides if it should run
# (animation enabled, on-screen, idle, and a blinking highlight present).
array set net_hilight_after {}

# initial tick delay (ms). After the first tick the C core returns an ADAPTIVE delay (the time
# to the next blink edge), so a slow blink does not wake at a fixed fast rate.
set net_hilight_tick_ms 50

proc net_hilight_anim_tick {win} {
  global net_hilight_after net_hilight_animate net_hilight_tick_ms has_x
  catch {unset net_hilight_after($win)}
  if { ![info exists has_x] || !$has_x } return
  if { !$net_hilight_animate } return
  if { ![winfo exists $win] } return
  # Visibility gate (multi-window anim, Phase D2): only a viewable canvas animates. A withdrawn/
  # iconified detached window -- or a background TAB, whose shared canvas is unmapped (C3) -- is
  # not `winfo viewable`, so its tick stops (don't reschedule) until it is shown again.
  if { ![winfo viewable $win] } return
  # One C call advances + decides; returns "tristate next_ms": 0 = nothing animates / not the
  # front window -> stop; 1 = redrew; 2 = keep ticking (busy or no blink edge). It pauses itself
  # mid-gesture (returns 2), so we just stop on 0. next_ms = how long to sleep before the next
  # tick (time to the next blink edge), so we don't poll at a fixed rate. Pass $win so a non-front
  # window's tick stops cleanly.
  if { [catch {xschem redraw_hilight_region $win} res] } return
  set r [lindex $res 0]
  if { $r == 0 } return
  set delay [lindex $res 1]
  if { ![string is integer -strict $delay] || $delay < 10 } { set delay $net_hilight_tick_ms }
  set net_hilight_after($win) [after $delay [list net_hilight_anim_tick $win]]
}

proc net_hilight_anim_update {win} {
  global net_hilight_after net_hilight_animate net_hilight_tick_ms has_x
  if { [info exists net_hilight_after($win)] } {
    after cancel $net_hilight_after($win)
    unset net_hilight_after($win)
  }
  if { ![info exists has_x] || !$has_x } return
  if { !$net_hilight_animate } return
  if { ![winfo exists $win] } return
  # Visibility gate (multi-window anim, Phase D2): don't arm a non-viewable window. A withdrawn/
  # iconified detached window -- or a background TAB, whose shared canvas is unmapped (C3) -- is
  # not `winfo viewable`; its tick is left cancelled (above) until the window is shown again.
  if { ![winfo viewable $win] } return
  # Ask about THIS window's context (multi-window anim): pass $win so a non-front window's start
  # gate consults its OWN animation state, not the front's. The C net_hilight_anim_update() fans
  # this proc out to every open window (Phase D), so $win is frequently a background window.
  if { [catch {xschem get net_hilight_animated $win} need] || !$need } return
  set net_hilight_after($win) [after $net_hilight_tick_ms [list net_hilight_anim_tick $win]]
}

# Make the net_hilight_animate kill-switch take effect immediately: a full redraw restores
# highlights to their steady (always-on) look, and (re)start or cancel the per-window tick.
# The kill-switch is GLOBAL, so refresh EVERY window's tick (Phase D), not just the front --
# else background windows stay frozen after a toggle until their next highlight edit. Route
# through the C fan-out (xschem net_hilight_anim_update_all), which skips background tabs.
proc net_hilight_animate_changed {args} {
  global has_x
  if { ![info exists has_x] || !$has_x } return
  catch {xschem redraw}
  catch {xschem net_hilight_anim_update_all}
}
# NB: the write-trace is registered next to `set_ne net_hilight_animate` (far below), AFTER the
# variable is initialized, so the initial set does not fire a redraw before the GUI is ready.

# ---- net_hilight_style table editors (fault tolerant) -----------------------------------
# The net_hilight_style table is a Tcl list of rows; each row has 8 columns:
#   {index  color  width  dash-pattern  stripe-angle-deg  blink_ms  anim  rate_persec}
# color = a layer index (0..cadlayers-1) or an X color name / #rrggbb ; dash = a list of on/off
# run lengths ({} = solid) ; anim = none | march_fwd | march_rev. These helpers NORMALIZE every
# row (filling defaults for any missing field, coercing out-of-range ones) and keep the invariant
# that a row's index column equals its position, then recompile the C table via
# 'xschem update_net_hilight_style'. See doc/claude/specs/net_hilight_styles.md.

# canonical per-column defaults (the index column is supplied per call)
proc net_hilight_style_default_row {idx} { return [list $idx 4 1 {} 0 0 none 0] }

# Normalize one (possibly short or sloppy) row into a clean 8-column row at position $idx:
# missing trailing fields take the default; garbage/out-of-range numeric fields are coerced.
proc net_hilight_style_norm {row idx} {
  set d [net_hilight_style_default_row $idx]
  set out {}
  for {set i 0} {$i < 8} {incr i} {
    if {$i < [llength $row]} { lappend out [lindex $row $i] } else { lappend out [lindex $d $i] }
  }
  lset out 0 $idx                                            ;# index column == position
  if {![string is integer -strict [lindex $out 2]] || [lindex $out 2] < 1} { lset out 2 1 }
  set a [lindex $out 4]
  if {![string is integer -strict $a]} { set a 0 } elseif {$a < -45} { set a -45 } elseif {$a > 45} { set a 45 }
  lset out 4 $a
  if {![string is integer -strict [lindex $out 5]] || [lindex $out 5] < 0} { lset out 5 0 }
  if {[lsearch -exact {none march_fwd march_rev} [lindex $out 6]] < 0} { lset out 6 none }
  if {![string is integer -strict [lindex $out 7]] || [lindex $out 7] < 0} { lset out 7 0 }
  return $out
}

# Current table, materializing the layer-derived default first if it is empty (so merge/append
# build on the real default rather than an empty list).
proc net_hilight_style_current {} {
  global net_hilight_style
  if {[llength $net_hilight_style] == 0} { xschem update_net_hilight_style }
  return $net_hilight_style
}

# MODE 1 -- replace: the table becomes EXACTLY the given rows (positions 0..n-1; given index
# columns are ignored and renumbered to position). $apply=0 stages the table (set the var only,
# no C recompile/redraw) -- the editor uses this to defer the live update until Apply/OK.
proc net_hilight_style_replace {rows {apply 1}} {
  global net_hilight_style
  set t {} ; set i 0
  foreach row $rows { lappend t [net_hilight_style_norm $row $i] ; incr i }
  set net_hilight_style $t
  if {$apply} { xschem update_net_hilight_style }
  return $t
}

# MODE 2 -- merge: each row's index column selects the position to overwrite; every other row is
# kept. An index past the current end extends the table, padding gaps with default rows.
proc net_hilight_style_merge {rows {apply 1}} {
  global net_hilight_style
  set t [net_hilight_style_current]
  foreach row $rows {
    set idx [lindex $row 0]
    if {![string is integer -strict $idx] || $idx < 0} continue   ;# need a valid target index
    while {[llength $t] <= $idx} { lappend t [net_hilight_style_default_row [llength $t]] }
    lset t $idx [net_hilight_style_norm $row $idx]
  }
  set net_hilight_style $t
  if {$apply} { xschem update_net_hilight_style }
  return $t
}

# MODE 3 -- append: ignore each row's index column; add the styles as new rows at the end.
proc net_hilight_style_append {rows {apply 1}} {
  global net_hilight_style
  set t [net_hilight_style_current]
  foreach row $rows { lappend t [net_hilight_style_norm $row [llength $t]] }
  set net_hilight_style $t
  if {$apply} { xschem update_net_hilight_style }
  return $t
}

# MODE 4 -- reset: discard customizations and re-derive the default table (one solid width-1
# style per active layer -- reproduces the legacy highlight look).
proc net_hilight_style_reset {} {
  global net_hilight_style
  set net_hilight_style {}
  xschem update_net_hilight_style       ;# empty var -> C re-derives + republishes the default
  return $net_hilight_style
}

# Set the table VERBATIM and push it live -- the action-log replay form (issue 0065).
# Unlike net_hilight_style_replace this does NOT normalize: the C compiler parses the
# raw rows exactly as it did in the recorded session (norm and C coerce sloppy fields
# differently -- e.g. a hand-set width 2.5 is atoi'd to 2 by C but coerced to 1 by
# net_hilight_style_norm -- so a normalizing replay would diverge from the session).
proc net_hilight_style_set_live {rows} {
  global net_hilight_style
  set net_hilight_style $rows
  catch { xschem update_net_hilight_style }
  return $net_hilight_style
}

# Bonus -- remove rows by position; the survivors are renumbered to keep index == position.
proc net_hilight_style_remove {indices {apply 1}} {
  global net_hilight_style
  set t [net_hilight_style_current]
  foreach idx [lsort -integer -decreasing -unique $indices] {
    if {$idx >= 0 && $idx < [llength $t]} { set t [lreplace $t $idx $idx] }
  }
  set re {} ; set i 0
  foreach row $t { lappend re [net_hilight_style_norm $row $i] ; incr i }
  set net_hilight_style $re
  if {$apply} { xschem update_net_hilight_style }
  return $re
}

# Bonus -- print the current table, one row per line, for inspection at the Tcl console.
proc net_hilight_style_show {} {
  set i 0
  foreach row [net_hilight_style_current] { puts [format "%3d: %s" $i $row] ; incr i }
  return
}

# Apply a LITERAL style row to named nets, or to the current selection, without hand-editing the
# table first: the style is installed once (an identical existing style is reused, so repeated
# calls do not grow the table) and then applied by its index. Returns the style index used.
#   net_hilight_apply {6 orange 3 {20 20} 30 0 march_fwd 2}            ;# -> current selection
#   net_hilight_apply {6 orange 3 {20 20} 30 0 march_fwd 2} VOUT CLK   ;# -> nets VOUT and CLK
# NOTE: the named-net form works for any table size; the current-selection form relies on
# 'xschem set hilight_color', which clamps the index to < cadlayers, so it is reliable only while
# the table has fewer than cadlayers (~20) rows -- pass net names explicitly for larger tables.
# THE DEDUP-OR-APPEND HALF, on its own: install a literal style row into the table (reusing an
# identical existing row, so repeated calls do not grow it) and return its INDEX, applying it to
# nothing. Factored out of net_hilight_apply below, which is unchanged in behaviour and still the
# entry point for nets -- the split exists because a consumer that applies the style ITSELF must
# not be forced through either of net_hilight_apply's two application arms. The waveform viewer's
# ad-hoc trace-highlight form (wviewer::apply_style_traces) is the first such consumer: its
# selection is trace nodes, not nets, and the current-selection arm below would additionally push
# the index through `xschem set hilight_color`, which CLAMPS anything >= cadlayers to 4 -- and an
# ad-hoc style is always past cadlayers, because the default table already holds one row per active
# layer. See doc/claude/specs/wave_trace_hilight.md §7.2.
proc net_hilight_style_index_for {styledef} {
  global net_hilight_style
  set want [net_hilight_style_norm $styledef 0]
  set t [net_hilight_style_current]
  set idx -1
  for {set i 0} {$i < [llength $t]} {incr i} {
    if {[lrange [net_hilight_style_norm [lindex $t $i] 0] 1 end] eq [lrange $want 1 end]} { set idx $i ; break }
  }
  if {$idx < 0} {
    set idx [llength $t]
    lappend t [net_hilight_style_norm $styledef $idx]
    set net_hilight_style $t
    xschem update_net_hilight_style
  }
  return $idx
}

proc net_hilight_apply {styledef args} {
  global incr_hilight
  set idx [net_hilight_style_index_for $styledef]
  if {[llength $args]} {
    # Batch the cross-window descend-child sync: without this each net would rebuild+repaint every
    # linked descend window (M nets -> M child repaints, a visible stall). Suspend the per-net sync,
    # run one sync at resume. catch so a bad net name still resumes (else the counter stays >0 and
    # suppresses all later syncs). issue 0073 §9d / code-review perf.
    xschem net_hilight_sync_suspend
    set _bshe [catch { foreach net $args { xschem hilight_netname -style $idx $net } } _bsmsg _bsopts]
    xschem net_hilight_sync_resume
    if {$_bshe} { return -options $_bsopts $_bsmsg }
  } else {
    set save $incr_hilight
    set incr_hilight 0
    xschem set hilight_color $idx
    xschem hilight
    set incr_hilight $save
  }
  return $idx
}

# ---- net_hilight_style persistence (plan slice 1) ---------------------------------------
# Two SEPARATE files under USER_CONF_DIR, both Tcl-sourceable and loaded at startup
# (load_net_hilight_conf), reflecting the rule that the gate is about POTENTIAL DAMAGE, not the
# location:
#   net_hilight_editor_seen  - a harmless UI breadcrumb (no style data); auto-written on first
#                              open of the editor so "ever launched" persists across sessions.
#   net_hilight_style        - the style table itself; could change highlight appearance in the
#                              user's OTHER projects, so it is written ONLY by the editor's
#                              explicit Save (write_net_hilight_style_conf), never automatically.

# Auto-write the harmless "user has opened the net highlight style editor" breadcrumb.
proc write_net_hilight_editor_seen {} {
  global USER_CONF_DIR net_hilight_editor_seen
  if {[catch {open $USER_CONF_DIR/net_hilight_editor_seen w} fd]} {
    puts "write_net_hilight_editor_seen: $fd"
    return
  }
  puts $fd "# xschem: user has opened the net highlight style editor (harmless UI breadcrumb)"
  puts $fd "set net_hilight_editor_seen 1"
  close $fd
  # Mark seen only AFTER the breadcrumb is persisted: a failed write (read-only ~/.xschem) then
  # leaves the flag 0 so the next open retries, instead of de-emphasizing without ever recording it.
  set net_hilight_editor_seen 1
}

# Write the current style table to a Tcl-sourceable file at $path (the editor's explicit Save).
# Sourcing it restores the table and recompiles it; also stamps the harmless seen flag. Returns
# 1 on success, 0 on an I/O error. Row format = 8 cols {index color width dash angle blink_ms
# anim rate_persec}. The table line is emitted via [list ...] so it is always a balanced,
# source-able Tcl command even if a field ever carried an unbalanced brace/backslash.
proc write_net_hilight_style_conf {path} {
  global net_hilight_style
  if {[catch {open $path w} fd]} {
    puts "write_net_hilight_style_conf: $fd"
    return 0
  }
  puts $fd "# xschem net highlight styles -- generated by the net highlight style editor."
  puts $fd "# 8 columns per row: index color width dash angle blink_ms anim rate_persec"
  puts $fd "# (color = layer index | X color name | #rrggbb ; anim = none|march_fwd|march_rev)."
  puts $fd "set net_hilight_editor_seen 1"
  puts $fd [list set net_hilight_style $net_hilight_style]
  puts $fd "catch {xschem update_net_hilight_style}"
  close $fd
  return 1
}

# Startup: restore the persisted net-highlight state. The breadcrumb (if present) flips the seen
# flag; the style table (only present when the user saved it to the auto-load location) is sourced
# and recompiled by the file itself. A non-auto-load Save is loaded by the user via --script.
#
# issue 0925: source each conf at GLOBAL scope, the same repair load_recent_file took for 0924.
# Both files persist UNQUALIFIED names (write_net_hilight_editor_seen and
# write_net_hilight_style_conf emit `set net_hilight_editor_seen 1` / `set net_hilight_style
# {...}`), and `source` runs in its CALLER's frame -- so inside this proc, which declares only
# USER_CONF_DIR global, both names became proc-locals and died on return. The style conf's own
# trailing `catch {xschem update_net_hilight_style}` could not rescue it and made the symptom
# worse than silence: it recompiles from the GLOBAL, which the source never touched, so the C
# side re-derived and REPUBLISHED the built-in default table over the user's saved one.
# `uplevel #0` is Tcl 8.4-safe; the names are unqualified by design here, so unlike 0924 there
# is no second spelling to reconcile -- only the scope.
#
# Fenced by every row of tests/headless/test_nh_editor_persist.tcl that CALLS THIS PROC; the
# rows there that source the same files by hand at global scope cannot see this defect at all,
# which is why it survived a month under a green suite. Two spellings of the repair pass all
# of the behavioural rows and are pinned separately, each by a row built against it: `uplevel 1`
# (relative) is the global frame only because the one call site is at top level, and the
# `[list ...]` quoting only matters for a conf path containing a space.
proc load_net_hilight_conf {} {
  global USER_CONF_DIR
  foreach f {net_hilight_editor_seen net_hilight_style} {
    if {[file exists $USER_CONF_DIR/$f]} {
      if {[catch {uplevel #0 [list source $USER_CONF_DIR/$f]} err]} {
        puts "load_net_hilight_conf: problem sourcing $f: $err"
      }
    }
  }
}

# Net highlight style editor (Tools > Net highlight styles..., the command palette, or this proc).
# Single-instance, non-modal dialog editing the global net_hilight_style table. Opening it records
# that the user has seen the editor (clearing the palette's first-launch emphasis). SLICE 3: a
# read-only, scrollable view of the current table -- one row per style, one column per field.
# Editing widgets, the free-to-edit row, the live preview and Save/Cancel land in later slices.

# Column layout for the fixed header row. Each entry: {header-text width-in-chars field-index}.
# Body cells (slice 4) are heterogeneous editing widgets, so these widths only approximate the
# body columns; the header is a guide, not pixel-aligned.
proc nhse_columns {} {
  return {
    {Idx 4 0} {Color 14 1} {Width 6 2} {Pattern 13 3}
    {Angle 9 4} {Blink(ms) 9 5} {March 9 6} {Speed 7 7}
  }
}

# ---- per-cell value helpers (used by the widgets, all unit-testable) ---------------------
# The single-token X11 color names from the same source the engine resolves names through
# (/usr/share/X11/rgb.txt -> XAllocNamedColor). Multi-word names are skipped: they would split a
# Tcl-list style row. Cached; a bundled fallback covers platforms without the file.
proc nhse_rgb_names {} {
  global nhse_rgb_names_cache
  if {[info exists nhse_rgb_names_cache]} { return $nhse_rgb_names_cache }
  set names {}
  if {[file exists /usr/share/X11/rgb.txt] && ![catch {open /usr/share/X11/rgb.txt r} fp]} {
    while {[gets $fp line] >= 0} {
      if {[regexp {^[ \t]*[0-9]+[ \t]+[0-9]+[ \t]+[0-9]+[ \t]+(\S+)[ \t]*$} $line -> name]} {
        lappend names $name
      }
    }
    close $fp
  }
  if {![llength $names]} {
    set names {black white red green blue yellow orange cyan magenta gray grey pink purple brown
               gold violet navy teal maroon olive coral salmon turquoise khaki orchid tan}
  }
  set nhse_rgb_names_cache [lsort -unique $names]
  return $nhse_rgb_names_cache
}

# Color combobox value list: Layer 0..N (the engine's own layer colors), then names, then Custom.
proc nhse_color_values {} {
  set vals {}
  if {[info exists ::tctx::colors]} {
    for {set i 0} {$i < [llength $::tctx::colors]} {incr i} { lappend vals "Layer $i" }
  }
  set vals [concat $vals [nhse_rgb_names]]
  lappend vals "Custom..."
  return $vals
}

# Resolve a stored color value (layer index | name | #rrggbb) to a Tk color for the swatch, or {}.
proc nhse_color_to_tk {val} {
  if {[string is integer -strict $val] && [info exists ::tctx::colors] \
      && $val >= 0 && $val < [llength $::tctx::colors]} {
    return [lindex $::tctx::colors $val]
  }
  if {![catch {winfo rgb . $val}]} { return $val }
  return {}
}

# Friendly marching label <-> stored anim token.
proc nhse_march_to_disp {raw}  { switch -- $raw  {march_fwd {return Forward} march_rev {return Reverse} default {return Off}} }
proc nhse_march_to_raw  {disp} { switch -- $disp {Forward {return march_fwd} Reverse {return march_rev} default {return none}} }

# Dash-pattern quick-pick values: the literal on/off run-length lists that fill the Pattern entry
# (shown verbatim so the dropdown self-documents the "6 4" = 6 on / 4 off format), plus "Solid" (no
# dash). Picking one fills the Pattern entry to its left -- see nhse_dash_apply_example.
proc nhse_dash_examples {} { return {Solid {6 4} {2 3} {6 3 2 3} {12 4}} }

# ---- the editing model: per-cell vars (::nhse_v(row,field)) <-> the table -----------------
# Assemble the live edit table from the bound cell vars. Field 6 holds a FRIENDLY march label and
# is converted back to its token; the angle (a slider) is coerced to an int so net_hilight_style_norm
# does not clamp a "30.0" to 0.
proc nhse_assemble_table {} {
  set rows {}
  set i 0
  while {[info exists ::nhse_v($i,0)]} {
    set angle $::nhse_v($i,4)
    if {[string is double -strict $angle]} { set angle [expr {int(round($angle))}] }
    lappend rows [list $i $::nhse_v($i,1) $::nhse_v($i,2) $::nhse_v($i,3) $angle \
                       $::nhse_v($i,5) [nhse_march_to_raw $::nhse_v($i,6)] $::nhse_v($i,7)]
    incr i
  }
  return $rows
}

# Stage the current cell vars into the table (net_hilight_style_replace with apply=0 -- updates the
# staged var only, no live redraw; Apply/OK push it to the schematic), then re-sync the vars/swatch/
# enable-state to the NORMALIZED result without rebuilding widgets.
proc nhse_commit {} {
  if {[info exists ::nhse_building] && $::nhse_building} return
  if {![info exists ::nhse_v(0,0)]} return
  set newtab [net_hilight_style_replace [nhse_assemble_table] 0]   ;# stage only; Apply/OK push to live
  set i 0
  foreach r $newtab {
    set ::nhse_v($i,0) $i
    set ::nhse_v($i,1) [lindex $r 1]
    set ::nhse_v($i,2) [lindex $r 2]
    set ::nhse_v($i,3) [lindex $r 3]
    set ::nhse_v($i,4) [lindex $r 4]
    set ::nhse_v($i,5) [lindex $r 5]
    set ::nhse_v($i,6) [nhse_march_to_disp [lindex $r 6]]
    set ::nhse_v($i,7) [lindex $r 7]
    catch {nhse_update_swatch $i}
    catch {nhse_row_enable_state $i}
    incr i
  }
}

# Commit a CELL edit to the live table -- but only for a real TABLE row (integer key). The free row
# (key "new", slice 6) is composed-only: its edits never touch the table until Update is pressed.
proc nhse_cell_commit {i} { if {[string is integer -strict $i]} { nhse_commit } }

# The widget frame that holds row $i's cells. Set per row by nhse_build_row, so the same builder/
# helpers serve both the scrollable table rows AND the pinned free row (which lives elsewhere).
proc nhse_row_frame {i} {
  if {[info exists ::nhse_rowpath($i)]} { return $::nhse_rowpath($i) }
  return {}
}

# Angle/March/Speed only matter with a dash pattern: grey them out for a solid (empty-dash) row.
proc nhse_row_enable_state {i} {
  set rf [nhse_row_frame $i]
  if {$rf eq {} || ![winfo exists $rf]} return
  set on [expr {[string trim $::nhse_v($i,3)] ne {}}]
  set st [expr {$on ? {normal} : {disabled}}]
  catch { $rf.c4 configure -state $st }
  catch { $rf.c6 configure -state [expr {$on ? {readonly} : {disabled}}] }
  catch { $rf.c7 configure -state $st }
}

proc nhse_update_swatch {i} {
  set rf [nhse_row_frame $i]
  if {$rf eq {} || ![winfo exists $rf.c1.sw]} return
  set sw $rf.c1.sw
  set tk [nhse_color_to_tk $::nhse_v($i,1)]
  if {$tk ne {}} { catch { $sw configure -background $tk } } else { catch { $sw configure -background [.nhse cget -background] } }
}

# Custom... -> a #rrggbb picker with the current color as the starting point.
proc nhse_color_pick {i} {
  set init [nhse_color_to_tk $::nhse_v($i,1)]
  set opt {}
  if {$init ne {}} { set opt [list -initialcolor $init] }
  set c [eval tk_chooseColor -parent .nhse $opt]
  if {$c ne {}} { set ::nhse_v($i,1) $c }
  nhse_update_swatch $i
}

proc nhse_color_selected {i} {
  set v $::nhse_v($i,1)
  if {$v eq "Custom..."} {
    nhse_color_pick $i
  } elseif {[regexp {^Layer ([0-9]+)$} $v -> n]} {
    set ::nhse_v($i,1) $n
  }
  nhse_update_swatch $i
  nhse_cell_commit $i
}

proc nhse_dash_apply_example {i} {
  if {![info exists ::nhse_ex($i)]} return
  set v $::nhse_ex($i)
  if {$v eq {Solid}} { set v {} }   ;# "Solid" is the no-dash sentinel; all others are literal patterns
  set ::nhse_v($i,3) $v
  nhse_row_enable_state $i
  nhse_cell_commit $i
}

proc nhse_dash_changed {i} { nhse_row_enable_state $i ; nhse_cell_commit $i }

# Build the editing widgets for one style row, each bound to ::nhse_v(row,field). $i is the row key
# (an integer for a table row, the string "new" for the pinned free row); $idxlabel overrides the
# read-only index cell text (the free row shows "NEW"). Edits commit only for table rows (the free
# row composes a style that is applied only on Update) -- see nhse_cell_commit.
proc nhse_build_row {body i row {idxlabel {}}} {
  set rf $body.r$i
  frame $rf
  set ::nhse_rowpath($i) $rf
  for {set f 0} {$f < 8} {incr f} { set ::nhse_v($i,$f) [lindex $row $f] }
  set ::nhse_v($i,0) $i
  set ::nhse_v($i,6) [nhse_march_to_disp [lindex $row 6]]
  if {$idxlabel eq {}} { set idxlabel $i }

  # cells are GRIDDED into columns 0..7 (sticky w); nhse_align_columns then sizes each column to the
  # widest cell across the header + all rows, so the header labels sit exactly over their columns.
  label $rf.c0 -width 4 -anchor w -relief flat -text $idxlabel
  grid $rf.c0 -row 0 -column 0 -sticky w -padx 1

  frame $rf.c1                                              ;# color: swatch + editable combobox
  label $rf.c1.sw -width 2 -relief solid -borderwidth 1
  ttk::combobox $rf.c1.cb -width 10 -textvariable ::nhse_v($i,1) -values [nhse_color_values]
  pack $rf.c1.sw $rf.c1.cb -side left -padx 1
  bind $rf.c1.cb <<ComboboxSelected>> [list nhse_color_selected $i]
  bind $rf.c1.cb <Return> [list nhse_cell_commit $i] ; bind $rf.c1.cb <FocusOut> [list nhse_cell_commit $i]
  grid $rf.c1 -row 0 -column 1 -sticky w -padx 1

  spinbox $rf.c2 -width 5 -from 1 -to 100 -textvariable ::nhse_v($i,2) -command [list nhse_cell_commit $i]
  bind $rf.c2 <Return> [list nhse_cell_commit $i] ; bind $rf.c2 <FocusOut> [list nhse_cell_commit $i]
  grid $rf.c2 -row 0 -column 2 -sticky w -padx 1

  frame $rf.c3                                              ;# dash: entry + examples dropdown
  entry $rf.c3.e -width 7 -textvariable ::nhse_v($i,3)
  ttk::combobox $rf.c3.ex -width 8 -state readonly -textvariable ::nhse_ex($i) -values [nhse_dash_examples]
  pack $rf.c3.e $rf.c3.ex -side left -padx 1
  bind $rf.c3.e <Return> [list nhse_dash_changed $i] ; bind $rf.c3.e <FocusOut> [list nhse_dash_changed $i]
  bind $rf.c3.ex <<ComboboxSelected>> [list nhse_dash_apply_example $i]
  grid $rf.c3 -row 0 -column 3 -sticky w -padx 1

  scale $rf.c4 -from -45 -to 45 -orient horizontal -length 90 -showvalue 1 -resolution 1 \
      -variable ::nhse_v($i,4) -command [list nhse_scale_changed $i]
  bind $rf.c4 <ButtonRelease-1> [list nhse_cell_commit $i]
  grid $rf.c4 -row 0 -column 4 -sticky w -padx 1

  entry $rf.c5 -width 8 -textvariable ::nhse_v($i,5)
  bind $rf.c5 <Return> [list nhse_cell_commit $i] ; bind $rf.c5 <FocusOut> [list nhse_cell_commit $i]
  grid $rf.c5 -row 0 -column 5 -sticky w -padx 1

  ttk::combobox $rf.c6 -width 8 -state readonly -textvariable ::nhse_v($i,6) -values {Off Forward Reverse}
  bind $rf.c6 <<ComboboxSelected>> [list nhse_cell_commit $i]
  grid $rf.c6 -row 0 -column 6 -sticky w -padx 1

  entry $rf.c7 -width 6 -textvariable ::nhse_v($i,7)
  bind $rf.c7 <Return> [list nhse_cell_commit $i] ; bind $rf.c7 <FocusOut> [list nhse_cell_commit $i]
  grid $rf.c7 -row 0 -column 7 -sticky w -padx 1

  pack $rf -side top -fill x -anchor w
  nhse_update_swatch $i
  nhse_row_enable_state $i
  # field focus on any cell makes the shared preview (slice 5) mirror this row, live edits included
  foreach cell [list $rf.c1.cb $rf.c2 $rf.c3.e $rf.c3.ex $rf.c4 $rf.c5 $rf.c6 $rf.c7] {
    bind $cell <FocusIn> [list nhse_focus_set $i]
  }
}

# Align the header, the pinned free row and every table row into one set of columns: size each grid
# column to the widest cell across all of them (its reqwidth) and apply that as a fixed minsize on
# every row's grid, so a header label always sits exactly over its column whatever heterogeneous
# widget the body cell holds. Re-run after each rebuild (the table rows are recreated).
proc nhse_align_columns {} {
  set masters {}
  foreach m {.nhse.tbl.head .nhse.tbl.free.rnew} { if {[winfo exists $m]} { lappend masters $m } }
  if {[winfo exists .nhse.tbl.sf.body]} {
    foreach r [winfo children .nhse.tbl.sf.body] { lappend masters $r }
  }
  if {![llength $masters]} return
  # +2 for the cells' -padx 1 (each side): a column with the widest cell ends up reqwidth+2*padx wide,
  # so the minsize must include that padx or the header column (whose label is narrower) falls short
  # and the columns drift right by 2px each.
  for {set c 0} {$c < 8} {incr c} {
    set mx 1
    foreach m $masters {
      if {[winfo exists $m.c$c]} {
        set rw [winfo reqwidth $m.c$c]
        if {$rw > $mx} { set mx $rw }
      }
    }
    incr mx 2
    foreach m $masters { catch { grid columnconfigure $m $c -minsize $mx } }
  }
}

# Forget every TABLE-row (integer-keyed) bound var/path, leaving the pinned free row ("new") intact.
# Stale higher-index entries must go: nhse_assemble_table walks 0,1,2,... while ::nhse_v($i,0) exists,
# so a leftover row N from a since-shrunk table would extend the assembled list past its real end.
proc nhse_clear_table_rows {} {
  foreach k [array names ::nhse_v]       { if {[string is integer -strict [lindex [split $k ,] 0]]} { unset ::nhse_v($k) } }
  foreach k [array names ::nhse_ex]      { if {[string is integer -strict $k]} { unset ::nhse_ex($k) } }
  foreach k [array names ::nhse_rowpath] { if {[string is integer -strict $k]} { unset ::nhse_rowpath($k) } }
}

# (Re)render the table body from the live table as EDITING rows. Destroys prior table rows + their
# bound vars first (the free row is preserved), so this is also the refresh path when the dialog is
# re-opened or an Update/external change alters the table.
proc nhse_rebuild {} {
  set body .nhse.tbl.sf.body
  if {![winfo exists $body]} return
  set ::nhse_focus_row 0    ;# rows are recreated below -> the preview follows row 0 by default
  set ::nhse_building 1
  foreach c [winfo children $body] { destroy $c }
  nhse_clear_table_rows
  set i 0
  foreach row [net_hilight_style_current] {
    nhse_build_row $body $i $row
    incr i
  }
  set ::nhse_building 0
  catch { nhse_refresh_over_range }
  catch { nhse_ops_enable_state }
  catch { nhse_bind_wheel_tree .nhse.tbl.sf }   ;# (re)bind wheel scroll on the recreated row widgets
  update idletasks
  catch { nhse_align_columns }                  ;# header labels over their columns (needs reqwidths)
  update idletasks
  catch { .nhse.tbl.sf configure -scrollregion [.nhse.tbl.sf bbox all] }
  catch { nhse_preview_paint }
}

# ---- slice 5: one shared animated preview canvas, mirroring the focused row ----------------
# Pure-Tcl reimplementations of the C timing (hilight.c) so the preview animates exactly like a
# real highlighted net, but on the focused row's UNCOMMITTED widget values (a row that may not be
# in the compiled C table yet). Display-only: NONE of these ever call nhse_commit.

# Dash repeat period in dash-length units: sum of the run lengths, DOUBLED for an odd run count
# (XSetDashes flips on/off roles each pass, so an odd pattern only truly repeats after two passes).
# 0 for an empty / all-zero pattern. Mirrors net_hilight_compute_dash_period in hilight.c.
proc nhse_dash_period {dash} {
  set sum 0 ; set n 0
  foreach run $dash { if {[string is integer -strict $run]} { incr sum $run ; incr n } }
  if {$sum <= 0} { return 0.0 }
  return [expr {($n & 1) ? 2.0 * $sum : double($sum)}]
}

# Blink + marching state for a raw 8-col style row {index color width dash angle blink_ms anim
# rate_persec} (anim = none|march_fwd|march_rev) at wall-clock time now_ms. Returns {visible offset}:
#   visible -- blink gate: 1 always, unless blink_ms>0 and now is in the second half of the 50% duty
#              period (mirrors net_hilight_style_on_now).
#   offset  -- marching dash shift in dash-length (pixel) units, in [0,P); 0 unless the style has a
#              direction, a dash to scroll, and a positive rate (mirrors net_hilight_march_offset).
proc nhse_preview_state {fields now_ms} {
  set dash     [lindex $fields 3]
  set blink_ms [lindex $fields 5]
  set anim     [lindex $fields 6]
  set rate     [lindex $fields 7]
  set visible 1
  if {[string is double -strict $blink_ms] && $blink_ms > 0} {
    set half [expr {$blink_ms / 2.0}]
    set visible [expr {fmod(floor($now_ms / $half), 2.0) < 0.5 ? 1 : 0}]
  }
  set offset 0.0
  set P [nhse_dash_period $dash]
  if {($anim eq {march_fwd} || $anim eq {march_rev}) && $P > 0 \
      && [string is double -strict $rate] && $rate > 0} {
    set turns [expr {double($rate) * ($now_ms / 1000.0)}]
    set frac  [expr {$turns - floor($turns)}]
    if {$anim eq {march_rev} && $frac > 0.0} { set frac [expr {1.0 - $frac}] }
    set offset [expr {$P * $frac}]
  }
  return [list $visible $offset]
}

# The focused row's CURRENT widget values as a raw 8-col row (friendly march label -> token; the
# float angle coerced to int -- same boundary conversion as nhse_assemble_table, for one row).
# Falls back to row 0; {} if the table is empty.
proc nhse_focus_fields {} {
  set i 0
  if {[info exists ::nhse_focus_row]} { set i $::nhse_focus_row }
  if {![info exists ::nhse_v($i,0)]} { set i 0 }
  if {![info exists ::nhse_v($i,0)]} { return {} }
  set angle $::nhse_v($i,4)
  if {[string is double -strict $angle]} { set angle [expr {int(round($angle))}] }
  return [list $i $::nhse_v($i,1) $::nhse_v($i,2) $::nhse_v($i,3) $angle \
               $::nhse_v($i,5) [nhse_march_to_raw $::nhse_v($i,6)] $::nhse_v($i,7)]
}

# Walk a dash pattern across x in [xs,xe], returning the clipped "on" bands {a b}. The pattern starts
# "on" and alternates; an odd run count is doubled so on/off roles flip on the second pass (2*sum
# period, matching nhse_dash_period). A positive march offset scrolls the bands toward +x.
proc nhse_dash_bands {dash offset xs xe} {
  set runs {}
  foreach r $dash { if {[string is integer -strict $r] && $r > 0} { lappend runs $r } }
  if {![llength $runs]} { return {} }
  if {[llength $runs] & 1} { set runs [concat $runs $runs] }
  set P 0 ; foreach r $runs { incr P $r }
  if {$P <= 0} { return {} }
  set x [expr {$xs - $P - fmod($offset, $P)}]
  set bands {} ; set guard 0
  while {$x < $xe && $guard < 10000} {
    set on 1
    foreach r $runs {
      set a $x ; set b [expr {$x + $r}]
      if {$on && $b > $xs && $a < $xe} {
        set ca [expr {$a < $xs ? $xs : $a}] ; set cb [expr {$b > $xe ? $xe : $b}]
        if {$cb > $ca} { lappend bands [list $ca $cb] }
      }
      set x $b ; set on [expr {!$on}] ; incr guard
    }
  }
  return $bands
}

# Repaint the preview from the focused row's current values. A faint baseline shows "a wire is here"
# even when the blink gate is OFF; the styled highlight (color/width/dash/angle, marching offset) is
# overlaid only while visible. Honours angle by shearing the dash bands like the cairo stripe path.
proc nhse_preview_paint {} {
  set c .nhse.preview
  if {![winfo exists $c]} return
  $c delete all
  set row [nhse_focus_fields]
  if {$row eq {}} return
  set color [nhse_color_to_tk [lindex $row 1]]
  if {$color eq {}} { set color gray70 }
  set w [lindex $row 2] ; if {![string is integer -strict $w] || $w < 1} { set w 1 }
  set dash [lindex $row 3]
  set angle [lindex $row 4] ; if {![string is integer -strict $angle]} { set angle 0 }
  lassign [nhse_preview_state $row [clock milliseconds]] visible offset

  set cw [winfo width $c]  ; if {$cw <= 1} { set cw 220 }
  set ch [winfo height $c] ; if {$ch <= 1} { set ch 40 }
  set cy [expr {$ch / 2}]
  set xs 10 ; set xe [expr {$cw - 10}]
  if {$xe <= $xs} return
  $c create line $xs $cy $xe $cy -fill gray40 -width 1                 ;# bare-wire baseline
  if {!$visible} return                                               ;# blink OFF -> baseline only
  if {![llength $dash]} {
    $c create line $xs $cy $xe $cy -fill $color -width $w -capstyle round
    return
  }
  set half [expr {$w / 2.0}]
  set shear [expr {$angle != 0 ? $half * tan($angle * 3.141592653589793 / 180.0) : 0}]
  foreach band [nhse_dash_bands $dash $offset $xs $xe] {
    lassign $band a b
    if {$shear == 0} {
      $c create line $a $cy $b $cy -fill $color -width $w
    } else {
      $c create polygon \
        [expr {$a + $shear}] [expr {$cy - $half}] [expr {$b + $shear}] [expr {$cy - $half}] \
        [expr {$b - $shear}] [expr {$cy + $half}] [expr {$a - $shear}] [expr {$cy + $half}] \
        -fill $color -outline $color
    }
  }
}

# A table cell gained field focus: the preview now mirrors this row (incl. its uncommitted edits),
# and the per-row ops (slice 7) enable/disable for this row.
proc nhse_focus_set {i} { set ::nhse_focus_row $i ; catch { nhse_preview_paint } ; catch { nhse_ops_enable_state } }

# A row's Angle slider moved (issue 0059). A Tk scale does not take keyboard focus on
# click, so dragging it never fires <FocusIn> and the preview would keep mirroring the
# previously focused row. The scale's -command fires on every value change (only on real
# user interaction -- not at creation or on a programmatic var-set), AFTER the linked
# ::nhse_v var is updated, so make this row the focused row and repaint the preview live
# with no lag. Works for both table rows ($i integer) and the free/new row ($i "new").
# Commit to the C styles still happens only on ButtonRelease (one rebuild per drag, not
# per pixel).
proc nhse_scale_changed {i val} {
  set ::nhse_focus_row $i
  catch { nhse_preview_paint }
}

# One self-rescheduling animation tick. Repaints (which re-samples clock milliseconds, so blink and
# marching advance) then re-arms. Self-terminates if the canvas is gone (belt-and-suspenders; the
# <Destroy> bind on .nhse is the primary cancel) so no orphan after loop survives the dialog.
proc nhse_preview_tick {} {
  if {![winfo exists .nhse.preview]} { catch { unset ::nhse_preview_after } ; return }
  catch { nhse_preview_paint }
  set ::nhse_preview_after [after 40 nhse_preview_tick]
}

proc nhse_preview_start {} {
  if {[info exists ::nhse_preview_after]} { after cancel $::nhse_preview_after }
  if {![winfo exists .nhse.preview]} return
  set ::nhse_preview_after [after 40 nhse_preview_tick]
}

# Cancel the tick when the dialog toplevel (not a child widget) is destroyed.
proc nhse_preview_stop {win} {
  if {$win ne {.nhse}} return
  if {[info exists ::nhse_preview_after]} { after cancel $::nhse_preview_after ; unset ::nhse_preview_after }
}

# ---- slice 6: the free-to-edit row (compose a style, then Add / Overwrite via Update) ----------

# The free row's CURRENT widget values as a raw 8-col row, index column a placeholder 0 (Add ignores
# it; Overwrite replaces it with the chosen row #). Friendly march label -> token; float angle -> int.
proc nhse_free_row {} {
  set angle $::nhse_v(new,4)
  if {[string is double -strict $angle]} { set angle [expr {int(round($angle))}] }
  return [list 0 $::nhse_v(new,1) $::nhse_v(new,2) $::nhse_v(new,3) $angle \
               $::nhse_v(new,5) [nhse_march_to_raw $::nhse_v(new,6)] $::nhse_v(new,7)]
}

# Keep the Overwrite row-# spinbox range in sync with the table size (0..N-1), clamping a stale value.
proc nhse_refresh_over_range {} {
  set sp .nhse.tbl.free.act.over
  if {![winfo exists $sp]} return
  set n [llength [net_hilight_style_current]]
  set max [expr {$n > 0 ? $n - 1 : 0}]
  $sp configure -from 0 -to $max
  if {![string is integer -strict $::nhse_over_idx] || $::nhse_over_idx < 0 || $::nhse_over_idx > $max} {
    set ::nhse_over_idx 0
  }
}

# The row-# spinbox (which existing row Overwrite replaces) is always visible so the target field is
# discoverable, but enabled only for Overwrite -- greyed for Add, where it has no meaning.
proc nhse_action_changed {} {
  set sp .nhse.tbl.free.act.over
  if {![winfo exists $sp]} return
  nhse_refresh_over_range
  $sp configure -state [expr {$::nhse_action eq {Overwrite} ? {normal} : {disabled}}]
}

# Commit the free row: Add appends it as a new last row; Overwrite replaces the row whose number is in
# the spinbox. Both route through the fault-tolerant procs (live apply + redraw), then the table view
# is rebuilt; the free row keeps its values so several similar styles can be added quickly (spec §6).
proc nhse_free_update {} {
  if {![info exists ::nhse_v(new,0)]} return
  set row [nhse_free_row]
  if {$::nhse_action eq {Overwrite}} {
    set n $::nhse_over_idx
    if {![string is integer -strict $n] || $n < 0} { set n 0 }
    net_hilight_style_merge [list [lreplace $row 0 0 $n]] 0
  } else {
    net_hilight_style_append [list $row] 0
  }
  nhse_rebuild
}

# A self-contained help window: the no-docs explanation of every column + the NEW-row workflow, so
# the editor is usable without reading the spec (a read-only Text in its own toplevel).
proc nhse_show_help {} {
  set h .nhse_help
  if {[winfo exists $h]} { raise $h ; focus $h ; return $h }
  toplevel $h
  wm title $h {Net highlight styles — Help}
  text $h.t -wrap word -width 78 -height 28 -padx 8 -pady 8 -takefocus 0
  scrollbar $h.sb -orient vertical -command "$h.t yview"
  $h.t configure -yscrollcommand "$h.sb set"
  button $h.close -text Close -command [list destroy $h]
  pack $h.close -side bottom -pady 4
  pack $h.sb -side right -fill y
  pack $h.t -side top -fill both -expand 1
  $h.t insert end \
"Each row in the table is one highlight STYLE. Apply a style to a net with the 9 / 8 / 0\
 keys (or net_hilight_apply). Your edits are STAGED here and only reach the open schematic when\
 you press Apply or OK -- Cancel (or the window's close button) discards them.

PREVIEW (top): an animated sample of the row your cursor is in -- including edits you have not\
 applied yet, so you can see a style before committing it to the schematic.

COLUMNS
  Color    A layer color (Layer N), a named color (e.g. red), or Custom... for a custom RGB.
  Width    Line thickness; 1 = thinnest.
  Pattern  Dash pattern as on/off run lengths, e.g. \"6 4\" = 6 on then 4 off. Empty = solid.
           The dropdown to its right fills this with a ready-made pattern (or Solid).
  Angle    Tilt of the dash stripes, 0-45 degrees.
  Blink    Blink period in milliseconds; 0 = steady (no blink).
  March    Marching ants: Off / Forward / Reverse.
  Speed    Marching speed in dash-periods per second.
  (Angle, March and Speed only matter with a dash pattern, so they grey out for a solid row.)

THE 'NEW' ROW (top, above the separator)
  Compose a style in the NEW row, then choose an Action and press Update:
    Add        -- append the composed style as a new row at the end of the table.
    Overwrite  -- replace the existing row whose number you set in 'Row #'.
  The NEW row keeps its values after Update, so you can add several similar styles quickly.

ROW OPS (bottom): Move Up/Down, Delete and Duplicate act on the row your cursor is in
  (greyed until a table row -- not the NEW row -- has focus). Scroll the table with the mouse
  wheel anywhere over it.

BUTTONS
  Apply  -- push your staged edits to the schematic now; the dialog stays open.
  OK     -- push your staged edits and close.
  Save...-- write the table to a file (the only thing that touches disk). Saving to the
            offered ~/.xschem/net_hilight_style makes it load automatically next session.
  Cancel -- discard every change since you opened the dialog and close.
  Reset to defaults -- replace the table with one style per layer (the legacy look)."
  $h.t configure -state disabled
  return $h
}

# ---- slice 7: per-row ops (Move Up/Down, Delete, Duplicate), gated on table-row focus ----------

# The focused TABLE row index, or {} when focus is on the free row ("new") / nothing / out of range.
proc nhse_op_target {} {
  if {![info exists ::nhse_focus_row]} { return {} }
  set i $::nhse_focus_row
  if {![string is integer -strict $i]} { return {} }
  if {$i < 0 || $i >= [llength [net_hilight_style_current]]} { return {} }
  return $i
}

# Grey the ops unless a table row has field focus; also grey Move Up on the first row and Move Down
# on the last (a boundary move is a no-op).
proc nhse_ops_enable_state {} {
  if {![winfo exists .nhse.ops]} return
  set t [nhse_op_target]
  set n [llength [net_hilight_style_current]]
  set base [expr {$t ne {} ? {normal} : {disabled}}]
  catch { .nhse.ops.up   configure -state [expr {$t ne {} && $t > 0       ? {normal} : {disabled}}] }
  catch { .nhse.ops.down configure -state [expr {$t ne {} && $t < $n - 1  ? {normal} : {disabled}}] }
  catch { .nhse.ops.del  configure -state $base }
  catch { .nhse.ops.dup  configure -state $base }
}

# After an op, the table is rebuilt: move field focus to row $i (clamped) so the preview follows the
# moved/duplicated row and repeated ops chain; refresh the ops enable-state.
proc nhse_focus_after_op {i} {
  set n [llength [net_hilight_style_current]]
  if {$n <= 0} { set ::nhse_focus_row 0 ; catch { nhse_ops_enable_state } ; return }
  if {$i < 0} { set i 0 } elseif {$i >= $n} { set i [expr {$n - 1}] }
  set ::nhse_focus_row $i
  set cell [nhse_row_frame $i].c1.cb
  if {[winfo exists $cell]} { catch { focus $cell } }
  catch { nhse_preview_paint }
  catch { nhse_ops_enable_state }
}

# Swap the focused row with its neighbour ($dir = -1 up / +1 down); a boundary move is a no-op.
proc nhse_op_move {dir} {
  set i [nhse_op_target]
  if {$i eq {}} return
  nhse_flush
  set rows [net_hilight_style_current]
  set j [expr {$i + $dir}]
  if {$j < 0 || $j >= [llength $rows]} return
  set ri [lindex $rows $i] ; set rj [lindex $rows $j]
  set rows [lreplace $rows $i $i $rj]
  set rows [lreplace $rows $j $j $ri]
  net_hilight_style_replace $rows 0
  nhse_rebuild
  nhse_focus_after_op $j
}

proc nhse_op_delete {} {
  set i [nhse_op_target]
  if {$i eq {}} return
  nhse_flush
  net_hilight_style_remove [list $i] 0
  # Deleting the LAST row empties the staged var, and nhse_rebuild's
  # net_hilight_style_current then re-materializes the layer default LIVE (a C
  # recompile + redraw outside the nhse_apply_live seam) -- a real live-state
  # change, so record it (atom-8 review); the var below holds the materialized
  # default after the rebuild. Non-empty deletes stay staged-only and silent.
  # The non-empty gate also covers a window-less call: there nhse_rebuild
  # early-returns, nothing went live, the var is still {} -> no line.
  set emptied [expr {[llength $::net_hilight_style] == 0}]
  nhse_rebuild
  if {$emptied && [llength $::net_hilight_style] > 0} {
    xschem log_action [list net_hilight_style_set_live $::net_hilight_style]
  }
  nhse_focus_after_op $i   ;# clamps to the new last row if we removed it
}

# Insert a copy of the focused row immediately below it; replace renumbers everything after.
proc nhse_op_duplicate {} {
  set i [nhse_op_target]
  if {$i eq {}} return
  nhse_flush
  set rows [net_hilight_style_current]
  set rows [linsert $rows [expr {$i + 1}] [lindex $rows $i]]
  net_hilight_style_replace $rows 0
  nhse_rebuild
  nhse_focus_after_op [expr {$i + 1}]
}

# ---- slice 8: OK / Apply / Save... / Cancel, snapshot-revert, located save + warning + CIW echo --

# Is $path the file sourced automatically at startup ($USER_CONF_DIR/net_hilight_style)? Pure, so the
# located-save warn/echo branch is unit-testable.
proc nhse_is_autoload_path {path} {
  global USER_CONF_DIR
  return [expr {[file normalize $path] eq [file normalize [file join $USER_CONF_DIR net_hilight_style]]}]
}

# After a Save to $path, announce via the CIW (see [[ciw-feedback-channels]] -- use ciw_echo). The
# auto-load file loads next session (quiet confirm, returns 0); any other path will NOT, so echo the
# exact load command and return 1 (the caller then pops the warning dialog). Factored out so the
# branch + the exact echoed line are testable without driving tk_getSaveFile/tk_messageBox.
proc nhse_save_announce {path} {
  if {[nhse_is_autoload_path $path]} {
    catch { ciw_echo "# net highlight styles saved to {$path} -- loads automatically next session" }
    return 0
  }
  catch { ciw_echo "# to load these highlight styles next session: xschem --script {$path}" }
  return 1
}

# Flush a field edit that is typed-but-not-yet-committed (no <FocusOut>/<Return> has fired) into the
# live table, so Apply/OK/Save and the row ops act on what the user currently sees -- not the value as
# of the last focus change. Each entry's -textvariable keeps ::nhse_v live, so nhse_commit captures
# the in-progress edit. (A clicked button does not reliably fire the entry's <FocusOut> first.)
proc nhse_flush {} { catch { nhse_commit } }

# Save... -- the ONLY path that writes the style table to disk (everything else is live-only).
proc nhse_save {} {
  global USER_CONF_DIR
  nhse_flush
  set path [tk_getSaveFile -parent .nhse -initialdir $USER_CONF_DIR -initialfile net_hilight_style \
              -title {Save net highlight styles}]
  if {$path eq {}} return
  if {![write_net_hilight_style_conf $path]} {
    catch { tk_messageBox -parent .nhse -type ok -icon error -title {Save failed} \
              -message "Could not write {$path}." }
    return
  }
  # action log (issue 0065): record the RESOLVED save (the file-menu
  # dialog-resolution pattern) -- replay rewrites the same path with no dialog.
  # The staged-table line comes FIRST (atom-8 review: Save writes the STAGED var,
  # which is unlogged unless Apply happened to precede -- without it a replay
  # writes whatever table the log last applied, not what the session saved). A
  # plain `set` matches Save's semantics exactly: var staged, NO live push.
  # Dialog-Cancel and write-fail arms above log nothing. The ciw_echo below
  # stays (status comment, not the record).
  xschem log_action [list set ::net_hilight_style $::net_hilight_style]
  xschem log_action [list write_net_hilight_style_conf $path]
  if {[nhse_save_announce $path]} {
    catch { tk_messageBox -parent .nhse -type ok -icon info -title {Saved} \
      -message "Saved to:\n$path\n\nThis file will NOT be loaded automatically next session. To use\
 it, start xschem with:\n    xschem --script {$path}\nor add  source {$path}  to your\
 ~/.xschem/xschemrc. (The load command was also printed to the CIW log.)" }
  }
}

# Push the STAGED table (the net_hilight_style global, kept current by the editor's apply=0 edits) to
# the running session: recompile the C table + redraw. The single point where edits become live, so
# the dialog follows a staged model -- typing/moving/deleting only restage; nothing reaches the
# schematic until Apply/OK (or a Cancel revert).
#
# ACTION LOG (issue 0065 / 0071 atom 8): this single staged->live point records the
# editor's commit as a SELF-CONTAINED replayable line -- the full table value, not a
# bare `xschem update_net_hilight_style` (whose replay would depend on the ambient
# net_hilight_style var, the atom-3 self-contained-line rule). The logged form is
# net_hilight_style_set_live, which replays the RAW value verbatim -- a normalizing
# form (net_hilight_style_replace) would coerce sloppy hand-set fields differently
# than the C parser did in-session (atom-8 review: width 2.5 -> C 2 vs norm 1) and
# diverge. Logged AFTER the C recompile, so an empty staged var has been
# re-materialized to the real default first. Covers Apply, OK and Cancel (the
# snapshot revert is a live-state change worth replaying; with nothing applied it
# degrades to an idempotent no-op line, the slice-1 no-op norm). Machinery stays
# silent: the startup conf-file source and the scripting helpers
# (net_hilight_style_replace/merge/append/reset apply=1, net_hilight_apply) call
# `xschem update_net_hilight_style` directly, never this proc -- typed/scripted
# calls are recorded by their own channel (CIW/stdin/TCP). Known residual: the
# apply_hilight CLICK-to-apply arm (utils/apply_hilight.tcl, cadence rc mouse bind)
# appends a style row unlogged -- 0067 SS5 deferred gesture class, noted in 0065.
# Locked by test_selflog_grep_guard S1 rows; test: test_nhse_mutation_log.tcl.
proc nhse_apply_live {} {
  catch { xschem update_net_hilight_style }
  xschem log_action [list net_hilight_style_set_live $::net_hilight_style]
}

# Apply -- flush any in-progress field edit into the staged table, then push it live; stay open.
proc nhse_apply {} { nhse_flush ; nhse_apply_live }

# OK -- flush + push live, then close.
proc nhse_ok {} { nhse_flush ; nhse_apply_live ; catch { destroy .nhse } }

# Cancel / WM-close -- discard every staged edit by restoring the open-time snapshot, push that live
# (so any earlier Apply is also undone), then close. (A Save... already written to disk is untouched.)
proc nhse_cancel {} {
  global net_hilight_style
  if {[info exists ::nhse_snapshot]} { set net_hilight_style $::nhse_snapshot }
  nhse_apply_live
  catch { destroy .nhse }
}

# Reset to defaults -- discard customization, re-derive the layer default (itself a savable state).
# Reset commits LIVE immediately (net_hilight_style_reset applies, no staging), bypassing
# nhse_apply_live -- so it records its own replayable line here (atom-2 entry-site pattern; the
# scripting proc itself stays silent, its typed/scripted calls are channel-recorded).
proc nhse_reset {} {
  net_hilight_style_reset
  xschem log_action net_hilight_style_reset
  nhse_rebuild
}

# ---- slice 9: Load... -- read a saved/similar styles file INTO the editor (Replace / Add) ----------
# Companion to Save... Save... writes a stand-alone, *sourceable* file; Load... brings such a file (the
# same one, or a similar saved/shared/hand-edited one) back into the editor for review. It must NOT
# source the file: sourcing would run the file's `catch {xschem update_net_hilight_style}` (a LIVE
# apply, bypassing the staged review) and any other -- possibly dangerous -- lines. So Load PARSES the
# file for just the style table value and STAGES it (apply=0); nothing reaches the schematic until
# Apply/OK (and Cancel/x discards it, since Load is a staged edit like any other). See spec §8.5.

# Master no-op aliased to `xschem` inside the safe child interp, so the Save file's
# `catch {xschem update_net_hilight_style}` (or a bare `xschem ...`) does nothing.
proc nhse_load_noop {args} {}

# Extract ONLY the net_hilight_style table value from $path, with ZERO side effects on the live tool.
# Mechanism: evaluate the file in a safe child interp (interp create -safe) -- which has no
# open/exec/source/socket/file/glob/cd/load/exit (those commands are hidden, so any dangerous line is
# INERT: it errors instead of acting) while the harmless builtins a Save file needs (set/catch/list/
# lappend/lset/expr) remain -- with `xschem` aliased to a no-op. Then read back the child's
# net_hilight_style and delete the child. Returns the RAW list of rows (the staged mutators normalize
# on stage), or {} if the file had no net_hilight_style assignment / could not be read.
proc nhse_parse_style_file {path} {
  if {[catch {open $path r} fd]} { return {} }
  set contents [read $fd]
  close $fd
  set ip [interp create -safe]
  $ip alias xschem nhse_load_noop          ;# the file's `xschem ...` calls become no-ops in the child
  catch { $ip eval $contents }             ;# dangerous lines error harmlessly; the table `set` survives
  set rows {}
  catch { set rows [$ip eval {set net_hilight_style}] }
  interp delete $ip
  return $rows
}

# Stage the loaded rows into the editor, factored out so a test can pass the mode directly (rather than
# driving a modal). mode = replace (the table BECOMES the rows) | add (rows appended at the end,
# renumbered). Both go through the SAME staged (apply=0) mutators every other edit uses; nothing reaches
# the schematic until Apply/OK. Reports the loaded count on the CIW.
proc nhse_load_apply {rows mode} {
  if {$mode eq {replace}} {
    net_hilight_style_replace $rows 0
  } else {
    net_hilight_style_append $rows 0
  }
  nhse_rebuild
  catch { ciw_echo "# net highlight styles loaded ([string totitle $mode]): [llength $rows] row(s)" }
}

# Ask Replace vs Add (a small 3-button chooser). Returns replace | add | {} (Cancel). Factored out so
# tests can stub it and pass the mode deterministically (nhse_load drives only the file pick + chooser).
proc nhse_load_chooser {} {
  set r [tk_dialog .nhse_loadmode {Load net highlight styles} \
           "Replace the current table with the loaded styles, or add them to the end of it?" \
           question 0 Replace Add Cancel]
  switch -- $r { 0 { return replace } 1 { return add } default { return {} } }
}

# Load... button: pick a file, parse the table out (never source it), choose Replace/Add, stage it.
proc nhse_load {} {
  global USER_CONF_DIR
  set path [tk_getOpenFile -parent .nhse -initialdir $USER_CONF_DIR -title {Load net highlight styles}]
  if {$path eq {}} return
  set rows [nhse_parse_style_file $path]
  if {[llength $rows] == 0} {
    catch { ciw_echo "# no net highlight styles found in {$path}" }
    catch { tk_messageBox -parent .nhse -type ok -icon warning -title {No styles} \
              -message "No net highlight styles found in:\n$path\n\n(The file was parsed, not sourced,\
 so nothing was applied.)" }
    return
  }
  set mode [nhse_load_chooser]
  if {$mode eq {}} return       ;# Cancel
  nhse_load_apply $rows $mode
}

# ---- mouse-wheel scrolling: the table scrolls on a wheel ANYWHERE over it, not only on the scrollbar
# (user feedback), except over a combobox so an open dropdown keeps its own wheel scroll.
proc nhse_wheel {n} { if {[winfo exists .nhse.tbl.sf]} { .nhse.tbl.sf yview scroll $n units } }

proc nhse_bind_wheel {w} {
  bind $w <MouseWheel> { nhse_wheel [expr {%D > 0 ? -1 : 1}] ; break }   ;# Windows / macOS
  bind $w <Button-4>   { nhse_wheel -1 ; break }                          ;# X11 wheel up
  bind $w <Button-5>   { nhse_wheel  1 ; break }                          ;# X11 wheel down
}

# Bind the wheel on $w and all its descendants, skipping comboboxes (TCombobox) so their dropdown
# scroll is preserved. Re-run after each rebuild since the row widgets are recreated.
proc nhse_bind_wheel_tree {w} {
  if {![winfo exists $w]} return
  if {[winfo class $w] ne {TCombobox}} { nhse_bind_wheel $w }
  foreach c [winfo children $w] { nhse_bind_wheel_tree $c }
}

proc net_hilight_style_editor { {topwin {}} } {
  global net_hilight_editor_seen net_hilight_style
  # record "seen" once, on the first open only (no redundant rewrite every open)
  if {!$net_hilight_editor_seen} { write_net_hilight_editor_seen }
  set w .nhse
  if {[winfo exists $w]} { raise $w ; focus $w ; nhse_rebuild ; return $w }
  toplevel $w
  wm title $w {Net highlight styles}
  # snapshot the table as it is now, so Cancel / WM-close can revert the live session (slice 8)
  set ::nhse_snapshot $net_hilight_style
  wm protocol $w WM_DELETE_WINDOW nhse_cancel

  # top bar: a Help button (top-right) explaining every column without leaving the dialog.
  frame $w.topbar
  pack $w.topbar -side top -fill x -padx 4 -pady {4 0}
  button $w.topbar.help -text {Help} -command nhse_show_help
  pack $w.topbar.help -side right

  # one shared animated preview (slice 5), pinned ABOVE the table; mirrors the focused row, live.
  set ::nhse_focus_row 0
  canvas $w.preview -height 40 -highlightthickness 1 -background black
  pack $w.preview -side top -fill x -padx 4 -pady {6 0}
  bind $w.preview <Configure> { catch { nhse_preview_paint } }

  # per-row ops bar (slice 7), pinned at the bottom; enabled only when a TABLE row has field focus.
  frame $w.ops
  pack $w.ops -side bottom -fill x -padx 4 -pady {2 2}
  label  $w.ops.lbl  -text {Row ops:}
  button $w.ops.up   -text {Move Up}   -command {nhse_op_move -1}
  button $w.ops.down -text {Move Down} -command {nhse_op_move 1}
  button $w.ops.del  -text {Delete}    -command nhse_op_delete
  button $w.ops.dup  -text {Duplicate} -command nhse_op_duplicate
  pack $w.ops.lbl $w.ops.up $w.ops.down $w.ops.del $w.ops.dup -side left -padx 2

  # commit/persist bar (slice 8), pinned BELOW the ops bar: Reset (left); OK/Apply/Save.../Cancel
  # (right). Live-apply means edits already show; Save... is the only path that writes to disk.
  frame $w.btns
  pack $w.btns -side bottom -fill x -padx 4 -pady {2 4} -before $w.ops
  button $w.btns.reset  -text {Reset to defaults} -command nhse_reset
  button $w.btns.ok     -text {OK}       -command nhse_ok
  button $w.btns.apply  -text {Apply}    -command nhse_apply
  button $w.btns.load   -text {Load...}  -command nhse_load
  button $w.btns.save   -text {Save...}  -command nhse_save
  button $w.btns.cancel -text {Cancel}   -command nhse_cancel
  pack $w.btns.reset -side left -padx 4
  # right side packs in reverse, so the visible L->R order is: OK Apply Load... Save... Cancel
  pack $w.btns.cancel $w.btns.save $w.btns.load $w.btns.apply $w.btns.ok -side right -padx 4

  set t $w.tbl
  frame $t
  pack $t -side top -fill both -expand 1 -padx 4 -pady 4

  # fixed header row, gridded into the same columns as the body rows; nhse_align_columns sizes each
  # column to its widest cell so every header label sits directly over its column.
  frame $t.head
  pack $t.head -side top -fill x -anchor w
  foreach col [nhse_columns] {
    lassign $col hdr wdt fld
    label $t.head.c$fld -anchor w -relief flat -text $hdr
    grid $t.head.c$fld -row 0 -column $fld -sticky w -padx 1
  }

  # free-to-edit row (NEW): compose a style with the same widgets, then Add/Overwrite it via Update.
  set ::nhse_action Add
  set ::nhse_over_idx 0
  frame $t.free
  pack $t.free -side top -fill x -anchor w
  nhse_build_row $t.free new [net_hilight_style_default_row 0] NEW
  frame $t.free.act
  pack $t.free.act -side top -fill x -anchor w -pady {2 0}
  label $t.free.act.lbl -text {Action:}
  ttk::combobox $t.free.act.action -width 10 -state readonly -textvariable ::nhse_action -values {Add Overwrite}
  bind $t.free.act.action <<ComboboxSelected>> nhse_action_changed
  label $t.free.act.overlbl -text {Row #:}
  spinbox $t.free.act.over -width 4 -from 0 -to 0 -textvariable ::nhse_over_idx
  button $t.free.act.update -text {Update} -command nhse_free_update
  # the Row # field is always visible (so the Overwrite target is discoverable) but greyed for Add
  pack $t.free.act.lbl $t.free.act.action $t.free.act.overlbl $t.free.act.over -side left -padx 2
  pack $t.free.act.update -side left -padx 6
  nhse_action_changed   ;# set the initial Row # enabled state (Add -> disabled)

  # separator between the free row and the table (spec §5.1 divider)
  ttk::separator $t.sep -orient horizontal
  pack $t.sep -side top -fill x -pady 3

  # scrollable body: a canvas hosting an inner frame, plus a vertical scrollbar. A fixed
  # -yscrollincrement makes each mouse-wheel notch scroll a consistent ~one-row step.
  canvas $t.sf -highlightthickness 0 -height 240 -yscrollincrement 24
  scrollbar $t.vsb -orient vertical -command "$t.sf yview"
  $t.sf configure -yscrollcommand "$t.vsb set"
  pack $t.vsb -side right -fill y
  pack $t.sf -side left -fill both -expand 1
  frame $t.sf.body
  $t.sf create window 0 0 -anchor nw -window $t.sf.body -tags body
  bind $t.sf.body <Configure> "$t.sf configure -scrollregion \[$t.sf bbox all\]"

  nhse_rebuild
  # animate the preview; cancel the tick when the dialog is destroyed (no orphan after loop).
  bind $w <Destroy> [list nhse_preview_stop %W]
  nhse_preview_start
  # Stop the resizable dialog from being narrowed past the fixed-width columns (which has only a
  # vertical scrollbar): clamp the minimum width to the natural content width. Height stays free.
  update idletasks
  catch { wm minsize $w [winfo reqwidth $w] 200 }
  return $w
}

proc update_process_status {lb} {
  global execute has_x
  set exists 0
  if { ![info exists has_x]} {return}
  if {[winfo exists .processlist] && [winfo exists .pstat] } {
    set selected [$lb curselection]
    set pos [lindex [.pstat.text yview] 1]
    if {$pos == 1} {
      if { $selected ne {} && [llength $selected] == 1} {
        .pstat.text delete 1.0 end
        set idx $selected
        set cmd1 [$lb get $idx]
        foreach  {id pid cmd2} [get_running_cmds] {
          if { $cmd1 eq $cmd2 } {
            if {[catch { set t $execute(data,$id) } err]} {
              set t $err
            }
            .pstat.text insert 1.0 $t
            .pstat.text yview moveto 1
            break
          }
        }
      }
    }
    after 1000 "update_process_status $lb"
  } else {
   after cancel "update_process_status $lb"
  }
}


# display stdout of selected sub-process
proc view_process_status {lb} {
  global execute has_x
  set exists 0
  if {![info exists has_x]} {return}
  if {[winfo exists .pstat] } {
    .pstat.text delete 1.0 end
    set exists 1
  }
  set selected [$lb curselection]
  if {$selected ne {} && [llength $selected] == 1} {
    set idx $selected
    set cmd1 [$lb get $idx]
    foreach  {id pid cmd2} [get_running_cmds] {
      if { $cmd1 eq $cmd2 } {
        if {[catch { set t $execute(data,$id) } err]} {
          set t $err
        }
        if {$exists == 0} {
          viewdata $t ro .pstat
        } else {
         .pstat.text insert 1.0 $t
        }
        .pstat.text yview moveto 1
        break
      }
    }
  }
  after 1000 "update_process_status $lb"
}

proc list_running_cmds_title {} {
  if {[winfo exists .processlist]} {
    wm title .processlist "List of running commands - [xschem get current_name]"
    after 1000 "list_running_cmds_title"
  }
}

# top level dialog displaying running sub-processes
proc list_running_cmds {} {
  global has_x
  set top .processlist
  if {![info exists has_x]} {return}
  if {[winfo exists $top]} {raise $top; return}
  toplevel $top -class Dialog
  list_running_cmds_title
  # wm transient $top [xschem get topwindow]
  set frame1 $top.f1
  set frame2 $top.f2
  set frame3 $top.f3
  frame $frame1 -takefocus 0
  frame $frame2 -takefocus 0
  frame $frame3 -takefocus 0
  set lb $frame2.lb
  listbox $lb -width 70 -height 8 -selectmode extended \
     -yscrollcommand "$frame2.yscroll set" \
     -xscrollcommand "$frame2.xscroll set"
  scrollbar $frame2.yscroll -command "$lb yview"
  scrollbar $frame2.xscroll -orient horiz -command "$lb xview"
  pack  $frame2.yscroll -side right -fill y
  pack  $frame2.xscroll -side bottom -fill x
  pack  $lb -side bottom  -fill both -expand true

  bind $lb <Double-Button-1> [list $frame3.b3 invoke]
  button $frame3.b1 -width 16 -takefocus 0 -text {Terminate selected} -command "kill_running_cmds $lb -15" \
    -fg black -background yellow
  button $frame3.b2 -width 16 -takefocus 0 -text {Kill selected} -command "kill_running_cmds $lb -9" \
    -fg black -background red
  button $frame3.b3 -width 16 -takefocus 0 -text {View status} -command "view_process_status $lb" \
    -fg black -background PaleGreen
  button $frame3.b4 -width 16 -takefocus 0 -text {Dismiss} \
    -fg black -background PaleGreen -command "
    if {\[winfo exists .pstat\]} {
      after cancel [list update_process_status $lb]
      destroy .pstat
    }
    destroy $top

  "
  wm protocol $top WM_DELETE_WINDOW " $frame3.b4 invoke "
  pack $frame3.b1 $frame3.b2 $frame3.b3 $frame3.b4 -side left -fill x -expand 1
  pack $frame1 -fill x -expand 0
  pack $frame2 -fill both -expand 1
  pack $frame3 -fill x -expand 0

  insert_running_cmds $lb
}

# for each running sub-process return a list of three elements per process:
# the integer id, the process PID, the command string.
proc get_running_cmds {} {
  global execute
  set ret {}
  foreach i [array names execute *pipe*] {
    set id [lindex [split $i ,] 1]
    lappend ret $id  [pid $execute($i)] $execute(cmd,$id)
  }
  return $ret
}

# pause for $del_ms milliseconds, keep event loop responsive
proc delay {del_ms} {
  after $del_ms {set tctx::delay_flag 1}
  vwait tctx::delay_flag
  unset tctx::delay_flag
}

#### Scrollable frame
proc sframeyview {container args} {
  global ${container}_vpos ;# global to remember scrollbar position
  set_ne ${container}_vpos 0
  if {[lindex $args 0] eq {place}} {
    place ${container}.f.scrl -in $container.f -x 0 -y 0 -relwidth 1
    update ;# without this vpos of scrollbar will not be remembered when reopening toplevel
  }
  set ht [winfo height $container.f]
  set hs [winfo height $container.f.scrl]
  set frac [expr {double($ht)/$hs}]
  if { [lindex $args 0] eq {scroll}} { ;# mouse wheel
    set ${container}_vpos [expr {[set ${container}_vpos] + [lindex $args 1] *(1.0/$frac)/5}]
  } elseif { [lindex $args 0] eq {moveto}} { ;# scrollbar slider
    set ${container}_vpos [lindex $args 1]
  }
  if { [set ${container}_vpos] < 0.0 } {set ${container}_vpos 0.0}
  if { [set ${container}_vpos] > 1.0 - $frac } {set ${container}_vpos [expr {1.0 - $frac}]}
  $container.vs set [set ${container}_vpos] [expr {[set ${container}_vpos] + $frac}]
  place $container.f.scrl -in $container.f -x 0 -y [expr {-$hs * [set ${container}_vpos]}] -relwidth 1.0
}

# scrollable frame constructor
proc sframe {container} {
  frame $container.f -takefocus 0
  scrollbar $container.vs -command "sframeyview $container" ;# sframeyview moveto commands
  frame $container.f.scrl -takefocus 0
  pack $container.f -expand yes -fill both -side left
  pack $container.vs -expand yes -fill y
  return $container.f.scrl
}
#### /Scrollable frame

## convert engineering form to number
proc from_eng {i} {
  set str {}
  scan $i "%g%s" n str
  set str [string tolower $str]
  if { [regexp {^meg} $str] } { set suffix {meg} } else {
    set suffix [string index $str 0]
  }
  set mult [switch $suffix {
    a         { expr {1e-18}}
    f         { expr {1e-15}}
    p         { expr {1e-12}}
    n         { expr { 1e-9}}
    u         { expr {1e-6}}
    m         { expr {1e-3}}
    k         { expr {1e3}}
    x         { expr {1e6}}
    meg       { expr {1e6}}
    g         { expr {1e9}}
    t         { expr {1e12}}
    default   { expr {1.0}}
  }]
  return [expr {$n * $mult}]
}

## ⚠ THE ONE GATE ON ev_precision, AND IT IS THE PRECISION BOX'S OWN -- ISSUE 1602.
##
## `Simulation > Set netlist / graph / annotation precision` used to hand
## `input_line` the literal command `set ev_precision`, so whatever was typed
## became the precision. MEASURED through the shipped menu entry on the current
## code (c3ec73a3), every one of these landed VERBATIM in ev_precision:
##
##   -1  2.5  abc  4x  +4  0x4  6.  6.0  and -- new since 2a22bfb7, which lets a
##   value with a space survive -- " ", "4 5" and "7 ; set ::ILINJ yes"
##
## and each of them then broke `format %.${pr}g` in to_eng below. Since issue
## 1345 the Results Display Window no longer calls that a non-convergence: it
## falls back to the raw text, so the visible damage is now that every correctly
## measured value prints UNFORMATTED. That is the mild half.
##
## ⚠ THE HALF THAT IS NOT MILD: A PRECISION CAN HIJACK THE CONVERSION AND PRINT
## A DIFFERENT NUMBER, SILENTLY. `format %.${pr}g` pastes the value into a
## format string, so a trailing conversion character ENDS the specifier and the
## `g` becomes literal text. MEASURED, for a true 1.11e-05:
##
##   ev_precision=4f  -> 11.1000gu       ev_precision=4s  -> 11.1gu
##   ev_precision=4e0 -> 1.1100e+010gu
##
## None of those raises, so 1345's fallback never engages, and the window and the
## annotation sheet both print a wrong number that reads like a measurement.
##
## ⚠ AND THE C SIDE IS NOT IMMUNE EITHER, THOUGH IT FAILS DIFFERENTLY.
## `tclgetintvar` (scheduler.c) is atoi(), which never raises: it silently uses a
## DIFFERENT precision from the one typed -- atoi("2.5") is 2, atoi("abc") is 0,
## atoi("4x") is 4. But `dtoa_eng` (editprop.c) sprintf()s into a `static char
## s[80]` with an indirect precision and no bound; its own comment says
## my_snprintf cannot be used there. MEASURED on this binary: with ev_precision
## at 73 or more, `xschem eval_expr "expr_eng(1e300*1.0)"` dies with
##   *** buffer overflow detected ***: terminated
## (SIGABRT, rc 134). 72 survives at exactly 80 bytes for a positive value, and
## the arithmetic worst case -- a negative value in the same 1e12 branch -- needs
## one byte more. So 71 is the largest precision PROVEN safe and that is this
## gate's ceiling. The unbounded sprintf is a separate defect: an xschemrc line
## reaches ev_precision without passing here.
##
## ⚠ THE FLOOR IS 1, ALSO MEASURED. At 0 the two surfaces disagree: eval_expr.y
## uses `engineering = xctx->ev_precision` as its own on/off flag, so 0 turns
## engineering notation OFF in C while Tcl's to_eng still formats. For 1.11e-05,
## C answers 1.11e-05 and Tcl answers 1e+01u. Ruling DD-7 (issue 1341) exists to
## stop exactly that disagreement, so 0 is refused with the rest.
##
## ⚠ WHY THIS IS NOT INSIDE input_line. That proc is shared by the snap value,
## grid spacing, line width, grid point size, symbol width, crosshair size, the
## bus replacement characters and the top level netlist name -- and since
## 2a22bfb7 the netlist name's legal value is very nearly ANY string, spaces
## included. A generic validator there would have to be either useless or wrong
## for most of its callers, so the rule lives with the ONE caller whose legal
## value this is. A second box wanting a rule gets its own proc, not a flag here.
##
## ⚠ IT REFUSES, IT DOES NOT QUIETLY KEEP THE LAST GOOD VALUE. Driver decision,
## issue 1602: the defect's whole nature is SILENCE -- a keystroke that looks
## like it worked and poisons every number printed afterwards -- and keeping the
## last good value without saying so swaps one silence for another. This box is
## reached deliberately from a menu, never in passing, so an explicit refusal
## cannot be a surprise.
##
## An EMPTY value is a silent no-op, not a refusal: that is Cancel, Escape and an
## emptied entry, and input_line's own emptiness guard (issue 1352) already means
## pressing OK on an emptied field does nothing. A field holding only a SPACE is
## not empty and is refused like anything else -- see the guard below.
## Section P of tests/headless/test_input_line_inject_1352.tcl fences all of it.
proc set_ev_precision {v} {
  global ev_precision
  ## ⚠ ONLY THE EXACT EMPTY STRING IS THE SILENT ARM, and it is tested BEFORE
  ## the trim: Cancel and Escape return {} and must say nothing, but a field
  ## holding a single space is something the user typed and gets the refusal
  ## like any other value the formatter cannot use. Trimming after this test is
  ## what keeps a stray space around a good number from being refused for a
  ## reason the user cannot see.
  if {$v eq {}} { return 0 }
  set t [string trim $v]
  ## ⚠ LEADING ZEROS ARE STRIPPED BEFORE THE RANGE TEST ON PURPOSE.
  ## `format %.077g` and atoi("077") both mean SEVENTY-SEVEN, but Tcl's expr
  ## reads a leading-zero literal as OCTAL, so comparing "077" numerically would
  ## test 63 against the ceiling and let 77 through to the sprintf above. The
  ## 1-to-3 digit bound also keeps a long digit string out of expr as a bignum.
  set n 0
  if {[regexp {^0*([0-9]{1,3})$} $t -> d]} { set n [scan $d %d] }
  if {$n < 1 || $n > 71} {
    alert_ "\"$v\" is not a precision -- enter a whole number from 1 to 71.\nPrecision is still $ev_precision."
    return 0
  }
  set ev_precision $n
  return 1
}

## convert number to engineering form
proc to_eng {args} {
  global ev_precision
  if {[info exists ev_precision]} {set pr $ev_precision} else {set pr 4}

  set suffix {}

  if {[ catch {uplevel #0 expr [join $args]} i]} {
    return [join $args]
  }
  set i [uplevel #0 expr [join $args]]
  set absi [expr {abs($i)}]

  if       {$absi == 0.0}  { set mult 1    ; set suffix {}
  } elseif {$absi >=1e12}  { set mult 1e-12; set suffix T
  } elseif {$absi >=1e9}   { set mult 1e-9 ; set suffix G
  } elseif {$absi >=1e6}   { set mult 1e-6 ; set suffix M
  } elseif {$absi >=1e3}   { set mult 1e-3 ; set suffix k
  } elseif {$absi >=0.1}   { set mult 1    ; set suffix {}
  } elseif {$absi >=1e-3}  { set mult 1e3  ; set suffix m
  } elseif {$absi >=1e-6}  { set mult 1e6  ; set suffix u
  } elseif {$absi >=1e-9}  { set mult 1e9  ; set suffix n
  } elseif {$absi >=1e-12} { set mult 1e12 ; set suffix p
  } elseif {$absi >=1e-15} { set mult 1e15 ; set suffix f
  } else                   { set mult 1e18 ; set suffix a}
  if {$suffix ne {}} {
    set i [expr {$i * $mult}]
    set s [format %.${pr}g%s $i $suffix]
  } else {
    set s [format %.${pr}g $i]
  }
  return $s
}

proc = {args} {
  set r [ev $args]
  puts $r
}

## evaluate expression with 7 significant digits.
## if expression has errors or does not evaluate return expression as is
proc ev7 {args} {
  set i [join $args]
  if {![catch {uplevel #0 expr $i} res]} {
    return [format %.7g $res]
  } else {
    # puts stderr "proc ev: $res"
    return $args
  }
}

## evaluate expression. if expression has errors or does not evaluate return expression as is
proc ev {args} {
  global ev_precision
  if {[info exists ev_precision]} {set pr $ev_precision} else {set pr 4}
  set i [join $args]
  if {![catch {uplevel #0 expr $i} res]} {
    return [format %.${pr}g $res]
  } else {
    # puts stderr "proc ev: $res"
    return $args
  }
}

## evaluate expression. if expression has errors or does not evaluate return 0
proc ev0 {args} {
  global ev_precision
  if {[info exists ev_precision]} {set pr $ev_precision} else {set pr 4}
  set i [join $args]
  if {![catch {uplevel #0 expr $i} res]} {
    return [format %.${pr}g $res]
  } else {
    # puts stderr "proc ev0: $res"
    return 0
  }
}

# create the 'lassign' command if tcl does not have it (pre 8.5)
if {[info commands lassign] eq {}} {
  proc lassign { list args } {
    set n 0
    foreach i $args {
      upvar $i v
      set v [lindex $list $n]
      incr n
    }
    return [lrange $list $n end]
  }
}

# return "$n * $indent" spaces
proc spaces {n {indent 4} {char { }}} {
  set n [expr {$n * $indent}]
  # return [format %${n}s {}]
  return [string repeat $char $n]
}

# complex number operators
# a + b
proc cadd {a b} {
  lassign $a ra ia
  lassign $b rb ib
  set c [list [expr {$ra + $rb}] [expr {$ia + $ib}]]
  return $c
}

# a - b
proc csub {a b} {
  lassign $a ra ia
  lassign $b rb ib
  set c [list [expr {$ra - $rb}] [expr {$ia - $ib}]]
  return $c
}

# a * b
proc cmul {a b} {
  lassign $a ra ia
  lassign $b rb ib
  set c [list [expr {$ra * $rb - $ia * $ib}] [expr {$ra * $ib + $rb * $ia}]]
  return $c
}

# a / b
proc cdiv {a b} {
  lassign $a ra ia
  lassign $b rb ib
  set ra [expr {double($ra)}]
  set ia [expr {double($ia)}]
  set rb [expr {double($rb)}]
  set ib [expr {double($ib)}]
  set m [expr {$rb * $rb + $ib * $ib}]
  set c [list [expr {($ra * $rb + $ia * $ib) / $m}] [expr {($rb * $ia - $ra * $ib) / $m}]]
  return $c
}

# 1/b
proc cinv {b} {

  lassign $b rb ib
  set rb [expr {double($rb)}]
  set ib [expr {double($ib)}]
  set m [expr {$rb * $rb + $ib * $ib}]
  set c [list [expr {$rb / $m}] [expr {-$ib / $m}]]
  return $c
}

# return real component
proc creal {a} {
  lassign $a ra ia
  return $ra
}

# return imaginary component
proc cimag {a} {
  lassign $a ra ia
  return $ia
}

# return resulting impedance of parallel connected impedances a and b
proc cparallel {a b} {
  return [cdiv [cmul $a $b] [cadd $a $b]]
}

# wraps provided table formatted text into a nice looking bordered table
# sep is the list of characters used as separators, default are { }, {,}, {\t}
# if you want to tabulate data with spaces use only {,} as separator or any other character.
proc tabulate {text {sep ",\t "}} {
  # define table characters
  set top  {┌  ─  ┬ ┐}
  set row  {│ { } │ │}
  set mid  {├  ─  ┼ ┤}
  set head {╞  ═  ╪ ╡}
  set bot  {└  ─  ┴ ┘}

  # used_sep (first character of sep) will be used as separator after text cleanup
  set used_sep [string range $sep 0 0]
  set sep "\[$sep\]"
  set maxcols 0 ;# max number of columns
  set nlines 0  ;# number of data lines
  set chopped_text {}
  set found_data 0
  foreach line [split $text \n] {

    # skip completely empty lines
    if {[regexp {^$} $line]} { continue}
    # skip leading lines with no data (only separators)
    if {!$found_data && [regexp ^${sep}*\$ $line]} {
      continue
    }
    set found_data 1

    # change separators to { }
    regsub -all $sep $line $used_sep line

    # transform resulting line into a proper list
    set line [split $line $used_sep]
    incr nlines
    set ncols 0
    # calculate max field width and number of columns
    foreach field $line {
      incr ncols
      if {![info exists maxlen($ncols)]} {set maxlen($ncols) 0}
      if {$ncols > $maxcols} {set maxcols $ncols}
      set len [string length $field]
      if {$len > $maxlen($ncols)} { set maxlen($ncols) $len}
    }
    if { $chopped_text ne {}} {append chopped_text \n}
    append chopped_text $line
  }

  set table {}
  set l 0
  foreach line [split $chopped_text \n] {
    incr l

    # top table border
    set rowsep {}
    if {$l == 1} {
      append rowsep [lindex $top 0]
      set c 0
      for {set i 0} {$i < $maxcols} { incr i} {
        set field [lindex $line $i]
        incr c
        append rowsep [string repeat [lindex $top 1] $maxlen($c)]
        if { $c == $ncols} {
          append rowsep [lindex $top 3]
        } else {
          append rowsep [lindex $top 2]
        }
      }
      append table $rowsep \n
    } else {
      append table \n
    }
    set rowsep {}
    append table [lindex $row 0]
    if { $l == $nlines} {
      append rowsep [lindex $bot 0]
    } elseif {$l == 1} {
      append rowsep [lindex $head 0]
    } else {
      append rowsep [lindex $mid 0]
    }
    set c 0
    for {set i 0} {$i < $maxcols} { incr i} {
      set field [lindex $line $i]
      incr c
      set pad [expr {$maxlen($c) - [string length $field]}]
      append table $field [string repeat { } $pad]
      if { $l == $nlines} {
        append rowsep [string repeat [lindex $bot 1] $maxlen($c)]
      } elseif {$l == 1}  {
        append rowsep [string repeat [lindex $head 1] $maxlen($c)]
      } else {
        append rowsep [string repeat [lindex $mid 1] $maxlen($c)]
      }
      if { $c == $ncols} {
        append table [lindex $row 3]
        if { $l == $nlines} {
          append rowsep [lindex $bot 3]
        } elseif {$l == 1} {
          append rowsep [lindex $head 3]
        } else {
          append rowsep [lindex $mid 3]
        }
      } else {
        append table [lindex $row 2]
        if { $l == $nlines} {
          append rowsep [lindex $bot 2]
        } elseif { $l == 1}  {
          append rowsep [lindex $head 2]
        } else {
          append rowsep [lindex $mid 2]
        }
      }
    }
    append table \n $rowsep
  }
  return $table
}

# get pin ordering from included subcircuit
# return empty string if not found.
proc has_included_subcircuit {symname spice_sym_def no_of_pins} {
  global has_x
  set include_found 0
  regsub -all {\n\+} $spice_sym_def { } spice_sym_def
  # puts "has_included_subcircuit: spice_sym_def=$spice_sym_def"
  set pinlist {}
  # .include? get the file ...
  if {[regexp -nocase {^[ \t\n]*\.include +} $spice_sym_def]} {
    regsub -nocase {^[ \t\n]*\.include +} $spice_sym_def {} filename
    regsub -all {^"|"$} $filename {} filename ;# remove double quotes at beginning and end
    regsub -all {^\n*|\n*$} $filename {} filename ;# remove newlines at beginning and end
    set filename [abs_sym_path $filename]
    # puts "filename=$filename"
    set res [catch {open $filename r} fd]
    if { $res } {
      puts "has_included_subcircuit: error opening file $filename: $fd"
      if { [info exists has_x] } {alert_ "has_included_subcircuit: error opening file $filename: $fd"}
      return $pinlist
    }
    set spice_sym_def [read -nonewline $fd]
    close $fd
    regsub -all {\n\+} $spice_sym_def { } spice_sym_def
  }
  # ... or use the attribute value as *the* subcircuit

  # split lines
  set spice_sym_def [split $spice_sym_def \n]
  foreach line $spice_sym_def {
    # get 1st line with a matching .subckt. This is our subcircuit definition, get the pin order
    if {[string tolower [lindex $line 0]] eq {.subckt}  &&
        [string tolower [lindex $line 1]] eq $symname} {
     set include_found 1
     regsub -all { *= *} $line {=} line
     # pin list ends where parameter assignment begins (param=value)
     set last [lsearch -regexp [string tolower $line] {=|param:}]
     if {$last == -1} {
       set last [expr {[llength $line] -1}]
     } else {
       set last [expr {$last -1}]
     }
     # if spice_sym_def has more ports than symbol (no_of_pins) assume these are extra ports
     # assigned via attributes ('extra' symbol attribute, usually power rails), these extra
     # ports are not returned as @pinlist and correspondence with symbol format string
     # is not checked. user must ensure these additional ports are in the right order.
     if { $last >= $no_of_pins + 1 } {
       set last [expr {$no_of_pins + 1}]
     }
     set pinlist [lrange $line 2 $last]
     break
    }
  }
  # return pinlist as found in the .subckt line or empty string if not found
  if {!$include_found} {
    puts "has_included_subcircuit: $symname: no matching .subckt found in spice_sym_def. Ignore"
    if { [info exists has_x] } {
      alert_ "has_included_subcircuit: $symname: no matching .subckt found in spice_sym_def. Ignore"
    }
  }
  # puts $pinlist
  return [string tolower [join $pinlist]]
}

# should not be called directly by user
# does netlist post processing, called from global_(spice|vhdl|verilog)_netlist()
proc netlist {source_file show netlist_file} {
 global XSCHEM_SHAREDIR flat_netlist netlist_dir simulate_bg
 global verilog_2001 debug_var OS has_x verilog_bitblast

 regsub {/$} $netlist_dir {} netlist_dir
 # if waves are loaded turn Waves button to orange to indicate old waves are shown
 set win_path [xschem get current_win_path]
 set top_path [xschem get top_path]
 set waves_var tctx::${win_path}_waves
 if {[info exists has_x] && $waves_var ne $simulate_bg} {
   set $waves_var orange
   catch {$top_path.menubar entryconfigure Waves -background orange}
 }

 set netlist_type [xschem get netlist_type]
 if {$debug_var <= -1} { puts "netlist: source_file=$source_file, netlist_type=$netlist_type" }
 set dest $netlist_dir/$netlist_file
 if {$netlist_type eq {spice}} {
   if { [sim_is_xyce] } {
     set xyce  {-xyce}
   } else {
     set xyce  {}
   }
   set cmd  ${XSCHEM_SHAREDIR}/spice.awk
   set brk ${XSCHEM_SHAREDIR}/break.awk
   set flatten ${XSCHEM_SHAREDIR}/flatten.awk
   if {$flat_netlist==0} {
     eval exec {awk -f $cmd -- $xyce $source_file | awk -f $brk > $dest}
   } else {
     eval exec {awk -f $cmd -- $xyce $source_file | awk -f $flatten | awk -f $brk > $dest}
   }
   if ![string compare $show "show"] {
      textwindow $dest
   }
 }

 if {$netlist_type eq {spectre}} {
   set cmd  ${XSCHEM_SHAREDIR}/spectre.awk
     eval exec {awk -f $cmd -- $source_file > $dest}
   if ![string compare $show "show"] {
      textwindow $dest
   }
 }

 if {$netlist_type eq {vhdl}} {
   set cmd $XSCHEM_SHAREDIR/vhdl.awk
   eval exec {awk -f $cmd $source_file > $dest}
   if ![string compare $show "show"] {
     textwindow $dest
   }
 }
 if {$netlist_type eq {tedax}} {
    set cmd1  $XSCHEM_SHAREDIR/tedax.awk
    set cmd2 $XSCHEM_SHAREDIR/flatten_tedax.awk
    if {[catch {eval exec {awk -f $cmd1 $source_file | awk -f $cmd2 > $dest} } err] } {
     puts stderr "tEDAx errors: $err"
   }
   if ![string compare $show "show"] {
     textwindow $dest
   }
 }
 if {$netlist_type eq {verilog}} {
   set cmd  ${XSCHEM_SHAREDIR}/verilog.awk
   if { $verilog_bitblast == 1 } {
     eval exec {awk -f $cmd -- -bitblast $source_file > $dest}
   } else {
     eval exec {awk -f $cmd $source_file > $dest}
   }
   if { $verilog_2001==1 } {
     set cmd ${XSCHEM_SHAREDIR}/convert_to_verilog2001.awk
     set interm ${dest}[pid]
     eval exec {awk -f $cmd $dest > $interm}
     file rename -force $interm $dest
   }
   if ![string compare $show "show"] {
     textwindow "$dest"
   }
 }
 return {}
}

# 20161121
proc convert_to_pdf {filename dest} {
  global to_pdf OS execute
  if { [regexp -nocase {\.pdf$} $dest] } {
    set pdffile [file rootname $filename].pdf
    # puts "--->  cmd=$to_pdf  filename=$filename  pdffile=$pdffile  dest=$dest"
    if {$OS == "Windows"} {
      set cmd "exec $to_pdf \$pdffile \$filename"
      if { ![catch {eval $cmd} msg] } {
        file rename -force $pdffile $dest
        # ps2pdf succeeded, so remove original .ps file
        if { ![xschem get debug_var] } {
          file delete $filename
        }
      } else {
        puts stderr "problems converting postscript to pdf: $msg"
      }
    } else { ;# OS == unix
      eval execute_wait 0 $to_pdf [list $filename $pdffile]
      if {$execute(status,last) == 0} {
        file rename -force $pdffile $dest
        if { ![xschem get debug_var] } {
          file delete $filename
        }
      } else {
        ## ISSUE 1356 -- SAY SO. This arm did not exist: when $to_pdf failed, the unix path
        ## fell out of the `if` in silence, so the user asked for a PDF, got no PDF, got no
        ## message, and was left with a .ps they did not ask for and no reason for it. The
        ## Windows arm above has always printed to stderr; only unix was mute. That silence
        ## is why issue 1343 -- ps2pdf dying with /limitcheck on five SHIPPED examples and
        ## truncating a 99-page export to 10 -- went unreported for as long as it did: the
        ## failure was real, reproducible and completely invisible. Keep the PostScript,
        ## which IS correct and which the user can distil by hand or read directly.
        puts stderr "problems converting postscript to pdf: $to_pdf exited\
                     $execute(status,last)"
        if {[info exists execute(data,last)] && $execute(data,last) ne {}} {
          puts stderr $execute(data,last)
        }
        puts stderr "the PostScript is correct and has been kept: $filename"
        ## `alert_` returns immediately when there is no display (it guards on `has_x`), so
        ## this is safe from --nogui and from a --script batch run; nowait so a scripted
        ## export is never blocked on a dialog nobody is there to dismiss. catch anyway:
        ## a failed export must not become a failed Tcl command on top.
        catch {alert_ "Could not convert the PostScript to PDF.\n\n$to_pdf exited\
                $execute(status,last). The PostScript has been kept and is correct:\
                \n\n$filename" {} 1}
      }
    }
  } else {
    # puts "rename  $filename $dest"
    file rename -force $filename $dest
  }
}

# 20161121
proc convert_to_png {filename dest} {
  global to_png debug_var OS
  # puts "---> $to_png $filename $dest"
  set cmd "exec $to_png \$filename png:\$dest"
    if {$OS == "Windows"} {
      set cmd "exec $to_png \$dest \$filename"
    }
  if { ![catch {eval $cmd} msg] } {
    # conversion succeeded, so remove original .xpm file
    if { ![xschem get debug_var] } {
      file delete $filename
    }
  } else {
    puts stderr "problems converting xpm to png: $msg"
  }
}

# always specify Shift- modifier for capital letters
# see tk 'man keysyms' for key names
# example format for s, d: Control-Alt-Key-asterisk
#                          Control-Shift-Key-A
#                          Alt-Key-c
#                          ButtonPress-4
#
proc key_binding {  s  d { win_path {.drw} } } {
  regsub {.*-} $d {} key


  switch $key {
     Insert { set keysym 65379 }
     Escape { set keysym 65307 }
     Return { set keysym 65293 }
     Delete { set keysym 65535 }
     F1 { set keysym  65470 }
     F2 { set keysym  65471 }
     F3 { set keysym  65472 }
     F4 { set keysym  65473 }
     F5 { set keysym  65474 }
     F6 { set keysym  65475 }
     F7 { set keysym  65476 }
     F8 { set keysym  65477 }
     F9 { set keysym  65478 }
     F10 { set keysym  65479 }
     F11 { set keysym  65480 }
     F12 { set keysym  65481 }
     BackSpace { set keysym 65288 }
     default { set keysym [scan "$key" %c] }
  }
  set state 0
  # not found any portable way to get modifier constants ...
  if { [regexp {(Mod1|Alt)-} $d] } { set state [expr {$state +8}] }
  if { [regexp Control- $d] } { set state [expr {$state +4}] }
  if { [regexp Shift- $d] } { set state [expr {$state +1}] }
  if { [regexp ButtonPress-1 $d] } { set state [expr {$state +0x100}] }
  if { [regexp ButtonPress-2 $d] } { set state [expr {$state +0x200}] }
  if { [regexp ButtonPress-3 $d] } { set state [expr {$state +0x400}] }
  if { [regexp ButtonPress-4 $d] } { set state [expr {$state +0x800}] }
  if { [regexp ButtonPress-5 $d] } { set state [expr {$state +0x1000}] }
  # puts "$state $key <${s}>"
  if {[regexp ButtonPress- $d]} {
    # puts "bind $win_path <${s}> xschem callback %W %T %x %y 0 $key 0 $state"
    bind $win_path "<${s}>" "xschem callback %W %T %x %y 0 $key 0 $state"
  } else {
    if {![string compare $d {} ] } {
      # puts  "bind $win_path  <${s}> {}"
      bind $win_path "<${s}>" {}
    } else {
      # puts  "bind $win_path  <${s}> xschem callback %W %T %x %y $keysym 0 0 $state"
      bind $win_path  "<${s}>" "xschem callback %W %T %x %y $keysym 0 0 $state"
    }
  }

}

# true if the external text editor configured in $editor (e.g. {gvim -f}) is
# actually executable on this system. Callers fall back to the internal text
# widgets when it is not, instead of popping a modal 'Can not execute' error.
proc editor_exists {} {
  global editor
  return [expr {[auto_execok [lindex $editor 0]] ne {}}]
}

proc edit_file {filename} {

 global editor
 if {![editor_exists]} {
   # no external editor available: internal text window with a Save button
   textwindow $filename
   return {}
 }
 # since $editor can be an executable with options (gvim -f) I *need* to use eval
 eval execute 0  $editor  $filename
 return {}
}

# ============================================================
#      SIMULATION CONTROL
# ============================================================

# ============================================================
#      SIMCONF
# ============================================================

## $N : netlist file full path (/home/schippes/simulations/opamp.spice)
## $n : netlist file full path with extension chopped (/home/schippes/simulations/opamp)
## $s : schematic name (opamp)
## $d : netlist directory
##
## Other global vars:
## netlist_dir
## terminal
## netlist_type can be obtained with [xschem get netlist_type]
proc save_sim_defaults {f} {
  global sim netlist_dir terminal

  regsub {/$} $netlist_dir {} netlist_dir
  set a [catch {open $f w} fd]
  if { $a } {
    puts "save_sim_defaults: error opening file $f: $fd"
    return
  }
  puts $fd {# set the list of tools known to xschem}
  puts $fd {# Note that no spaces are allowed around commas in array keys}
  puts $fd "set sim(tool_list) {$sim(tool_list)}"
  puts $fd {}
  foreach tool $sim(tool_list) {
    puts $fd "#Specify the number of configured $tool tools."
    puts $fd "set sim($tool,n) $sim($tool,n) ;# number of configured $tool tools"
    puts $fd "# Specify the default $tool tool to use (first=0)"
    puts $fd "set sim($tool,default) $sim($tool,default) ;# default $tool tool to launch"
    puts $fd {}
    for {set i 0} {$i < $sim($tool,n)} { incr i} {
      puts $fd "# specify tool command (cmd), name (name), if tool must run\
                in foreground and if exit status must be reported"
      puts $fd "set sim($tool,$i,cmd) {$sim($tool,$i,cmd)}"
      puts $fd "set sim($tool,$i,name) {$sim($tool,$i,name)}"
      puts $fd "set sim($tool,$i,fg) $sim($tool,$i,fg)"
      puts $fd "set sim($tool,$i,st) $sim($tool,$i,st)"
      # The per-profile simulator-profile fields (casemode batch item 6,
      # doc/claude/specs/simulator_profiles.md). Written ONLY when they differ
      # from their default, for two reasons that are requirements, not tidiness:
      #  * a simrc written before these fields existed must round-trip
      #    BYTE-IDENTICALLY (tests/headless/fixtures/simrc_pre_casemode +
      #    check CS150 pin that), so nothing may be appended to a row nobody
      #    configured -- 15 rows x 6 fields of noise would also bury the two
      #    lines that carry information;
      #  * an OLDER xschem sourcing this file must see nothing new. It cannot:
      #    every reader of `sim` names its suffix explicitly (`cmd`, `name`,
      #    `fg`, `st`, `n`, `default` -- and `sim(spicewave,%d,name)` from C at
      #    hilight.c:941 / scheduler.c:11948 / callback.c:5598), and nothing in
      #    the tree does `array names sim` / `array get sim`. Extra elements are
      #    unreachable rather than merely harmless.
      # ⚠ THE PROFILE FIELDS THIS BLOCK USED TO APPEND ARE GONE (the annotate
      # merge): `exe`, `args`, `casemode`, `nospiceinit` and the probe memo now
      # live on the ASE-L registry entry and are written by
      # ase::sim_write_conf, not here. A simrc written by `fluid-editing` still
      # SOURCES cleanly -- the extra `set sim(...)` lines land in unreachable
      # array elements, exactly as the note above says an older xschem sees
      # them -- so nobody's configuration file breaks; it simply stops being
      # read, and stops being rewritten.
      puts $fd {}
    }
    puts $fd {}
  }
  close $fd
}

# ============================================================
#      SIMULATOR PROFILES (casemode batch item 6)
#      spec: doc/claude/specs/simulator_profiles.md
# ============================================================
#
# DECISIONS.md B1 (option a + option i): the requested case mode is a property
# of a specific simulator BINARY, not a user preference, so it rides on the
# simulator profile -- and the profile is the `sim()` row xschem already has,
# extended, NOT a second registry beside it (B1 killed the plan's
# `$USER_CONF_DIR/ase_simulators`).
#
# A row keeps `cmd`/`name`/`fg`/`st` untouched and gains:
#
#   exe          the executable, as a path or a bare name. EMPTY means "no
#                profile executable", i.e. today's behaviour (`cmd` for the
#                Simulation menu, a bare `ngspice` off PATH for ASE-L). No
#                built-in row gets one -- see the spec's ruling.
#   args         extra arguments, a Tcl list, composed after `exe`.
#   casemode     the REQUESTED mode: fold | preserve | distinguish, or empty
#                for "this profile does not name one" -- then the global floor
#                `sim_case_mode` answers (B1's "per profile, with a global
#                floor"). Empty is NOT `fold`; the floor happens to default to
#                `fold` (A1) and it is the only place a mode is asserted
#                without evidence (specs/raw_case_mode.md section 10).
#   detected     what the binary was MEASURED to deliver: a subset of
#                {fold preserve distinguish}, empty = never probed = unknown
#                (B2b). Deliberately a SEPARATE field from `casemode`: A1 bars
#                selecting a mode the simulator will silently ignore, which is
#                a comparison between a request and a measurement, so
#                collapsing the two would make item 13's dropdown unbuildable.
#   probed       provenance of that measurement: a dict {time <epoch> mtime
#                <epoch>}, empty = never probed. `mtime` is the exe's mtime when
#                probed, because the case-capable ngspice build moved THREE
#                times in four days during this batch -- a stale measurement is
#                the normal case, not an edge case.
#   nospiceinit  DECISIONS.md A2's per-profile `-n` (--no-spiceinit) boolean,
#                default 0: do NOT pass it by default (a `.spiceinit`, including
#                `~/.spiceinit`, overrides `-D casemode=` and the answer must
#                describe the real run), but a user who knows their
#                `.spiceinit` is the problem can turn it on. The CHECKBOX is
#                item 13's; the stored field is this item's.
#
# This item is the MODEL ONLY: no probe runs here (item 7), no run path changes
# (item 8), no widget exists (item 13). Nothing below touches Tk.

# field -> default, in canonical order. The single source of truth: the
# normalizer, the reader, the writer, the persister and the tests all walk this
# list, so adding a field is one edit here.
# --- THE SIMULATOR-PROFILE LAYER WAS HERE AND IS GONE ------------------------
#
# `fluid-editing`'s casemode batch item 6 hung a PROFILE off every `sim()` row --
# `exe`, `args`, `casemode`, `nospiceinit`, plus the probe's `detected`/`probed`
# memo -- and twenty-three procs read, wrote, validated, normalised and composed
# commands out of it: sim_profile_field_defaults / _fields / _field_default /
# _valid / _normalize / _shape_stamp / _normalize_if_changed / _get / _set /
# _casemode / _detected / _supports / _selectable / _exe_path / _probe_stale /
# _probe_record / _default_index / _row / _run_flags / _cmd_exe_plan /
# _compose_cmd / _cmd_takes_flags / _compose_report.
#
# ALL RETIRED AT THE `annotate` MERGE. `annotate` shipped a simulator REGISTRY
# (ase::sim_register and friends: CRUD, validation, a capability probe, and a
# saved list that survives a restart), and two stores describing one machine is
# not a richer configuration, it is a configuration that can disagree with
# itself: nothing kept the case mode on a `sim()` row and the program in the
# registry talking about the same binary, and nothing invalidated either when
# the other changed. The case mode is now a FIELD of the registry entry -- see
# ase::sim_casemode_requested, ase::sim_casemode_selectable and
# ase::sim_nospiceinit in src/ase.tcl.
#
# ⚠ ONE USER-VISIBLE CAPABILITY GOES WITH IT, AND IT IS NOT A TIDY-UP. Issue
# 0506 had taught STOCK xschem's `proc simulate` -- the Simulation menu's own
# run, not ASE-L's -- to compose its command from the profile row, so what item
# 13's Test button measured about a binary reached the button the user actually
# presses. That bridge is gone with the store it read: `proc simulate` runs the
# row's `cmd` verbatim again, exactly as it does on `main`. ASE-L's own run path
# keeps every bit of it (ase::run_cmd), so nothing is lost for a session driven
# from ASE-L. Re-teaching stock `simulate` to read the registry is a real piece
# of work and is deliberately NOT smuggled into a merge; it is on the ledger.
#
# THREE PROCS SURVIVE, because none of them is about the store:

# The three case modes, and the one place their spelling is decided.
proc sim_casemode_valid {mode} {
  return [expr {[lsearch -exact {fold preserve distinguish} $mode] >= 0}]
}

# A VARIABLE EXPANDER THAT IS NOT AN EVALUATOR, kept from `fluid-editing`
# under a name that no longer claims a profile. It expands `$name`, `${name}`
# and `$name(index)` at global level and REFUSES anything else.
#
# ⚠ IT EXISTS BECAUSE `subst -nocommands` IS NOT A SANDBOX, and that is measured,
# not argued: on Tcl 8.6.14, `set ::RAN 0; subst -nocommands -nobackslashes
# {$A([set ::RAN 1])/x}` leaves `$::RAN` at 1 -- Tcl still evaluates a `[...]`
# sitting inside the ARRAY INDEX of a variable substitution, because the index is
# parsed as a script word before the (suppressed) command-substitution pass ever
# applies. Driven end to end on this tree: an `exe` of
# `$env([exec touch /tmp/.../PWNED])/ngspice` created the file during a pure
# STALENESS query.
#
# ⚠ IT SPENT ONE COMMIT CALLERLESS, ON PURPOSE, AND `ase::expand_path` IS THE
# CALLER IT WAS KEPT FOR (issue 1239, closed). Its last caller went with the
# profile layer; deleting the tree's one hardened expander at the same commit
# that made the registry the only path to a simulator would have been moving the
# hole somewhere more reachable and throwing away the fix. `ase::expand_path`
# (src/ase.tcl) — model paths, `.include` paths, `pre_` command text and the
# SIMULATOR location out of ase::sim_register — now routes through here, so this
# is the ONE expander those strings meet. It is on a startup path
# (ase::sim_load_conf), so keep it a parser and never an evaluator.
proc sim_expand_vars {s} {
  set out {}
  set i 0
  set n [string length $s]
  while {$i < $n} {
    set d [string first "\$" $s $i]
    if {$d < 0} { append out [string range $s $i end] ; break }
    append out [string range $s $i [expr {$d - 1}]]
    set hasidx 0
    set idx {}
    set matched 0
    set braced 0
    # NOTE, and it cost a defect in this proc's first draft: `regexp -start` does
    # NOT move the `^` anchor -- with `-start 5`, `^` still means "beginning of the
    # string", so an anchored pattern silently fails for every reference that is
    # not at offset 0 and `/opt/$env(HOME)/ngspice` came back UNEXPANDED (measured
    # in tclsh). So the patterns are unanchored and the match is required to start
    # exactly at this `$`; a match further along means this one is a literal `$`.
    if {[regexp -start $d -indices -- {\$\{([^{}]+)\}} $s whole nmi]
        && [lindex $whole 0] == $d} {
      set name [string range $s [lindex $nmi 0] [lindex $nmi 1]]
      set matched 1
      set braced 1
    } elseif {[regexp -start $d -indices -- \
                {\$([A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*|::[A-Za-z0-9_]+(?:::[A-Za-z0-9_]+)*)(\(([^()]*)\))?} \
                $s whole nmi pari idxi]
               && [lindex $whole 0] == $d} {
      set name [string range $s [lindex $nmi 0] [lindex $nmi 1]]
      set matched 1
      if {[lindex $pari 0] >= 0} {
        set hasidx 1
        if {[lindex $idxi 0] >= 0} {
          set idx [string range $s [lindex $idxi 0] [lindex $idxi 1]]
        }
      }
    }
    if {!$matched} {
      # A `$` that starts no variable reference is a literal `$` to Tcl too:
      # `$/x`, `$$V`, `$V-2` and a trailing `$` all pass straight through, and
      # must keep doing so -- both expanders always accepted them.
      #
      # ⚠ BUT NOT EVERY `$` THIS PARSER DECLINES IS ONE TCL DECLINES, and that
      # was the second half of issue 1239, found by a differential fuzz after
      # the first pass landed. Tcl reads `$(idx)` (a variable whose NAME is
      # empty), `${}`, an unterminated brace form and a bare `$::` as
      # references and RAISES on every one of them, so leaving them a literal
      # turned a path that failed loudly at load into a filename with a `$` in
      # it -- which fails later, somewhere else, with a worse message. Refuse
      # at the seam instead. Rows: test_sim_casemode_registry CS157w/CS157aa.
      set c1 [string index $s [expr {$d + 1}]]
      set frag {}
      if {[string range $s [expr {$d + 1}] [expr {$d + 2}]] eq {::}} {
        # a colon RUN. `$::name` matched above; a bare `$::`, or three or more
        # colons (`$:::V` is `::V` to Tcl's namespace lookup) reaches here. ONE
        # colon ends a name for Tcl too, so `$V:x` is not this case.
        set frag "\$::"
      } elseif {$c1 eq "\{" || $c1 eq "("} {
        set frag "\$$c1"
      }
      if {$frag ne {}} {
        return -code error "sim_expand_vars: refusing a variable reference this\
                            expander would read differently from Tcl: $frag"
      }
      append out "\$"
      set i [expr {$d + 1}]
      continue
    }
    # ...AND THE SAME HOLE FROM THE OTHER END: a match SHORTER than Tcl's. The
    # bare-name pattern stops at `V` in `$V::` and in `$V(`, where Tcl reads the
    # name `V::` and an unterminated index and raises on both; the remainder
    # became literal text, so `$V::/x` came back as `<value>::/x`. A completed
    # `(idx)` and the braced form are whole references to Tcl as well -- `${V}::`
    # and `$A(k)(j)` mean the same to both expanders -- so the check is scoped to
    # the bare name with no index. Row: CS157x.
    if {!$braced && !$hasidx} {
      set e [expr {[lindex $whole 1] + 1}]
      if {[string range $s $e [expr {$e + 1}]] eq {::}} {
        return -code error "sim_expand_vars: refusing a variable reference this\
                            expander would read differently from Tcl:\
                            [string range $s $d [expr {$e + 1}]]"
      }
      if {[string index $s $e] eq "("} {
        return -code error "sim_expand_vars: refusing a variable reference this\
                            expander would read differently from Tcl:\
                            [string range $s $d $e]"
      }
    }
    if {$hasidx} {
      if {[regexp {[\[\]\$\\]} $idx]} {
        return -code error "sim_expand_vars: refusing a substitution\
                            inside an array index: $idx"
      }
      set ref ${name}($idx)
    } else {
      set ref $name
    }
    append out [uplevel #0 [list set $ref]]
    set i [expr {[lindex $whole 1] + 1}]
  }
  return $out
}

# THE C NETLISTER'S ONE QUESTION, and the only C->Tcl call the case-mode work
# makes: netlist_case_mode() (src/save.c) asks it so the deck it is about to
# write describes the run that is about to happen. `tool` is a netlist type, and
# only `spice` has a meaning here -- every other type keeps the floor, which
# save.c does by never asking about them.
#
# ⚠ IT ANSWERS OUT OF THE ASE-L REGISTRY AS OF THE `annotate` MERGE, and it
# still CANNOT RAISE. `fluid-editing` resolved a `sim()` profile row here; the
# registry replaced that store. The catch is load-bearing in a way it was not
# before: stock xschem netlists with `ase.tcl` sourced but nothing registered
# and no ASE-L session anywhere, and a netlister that raised out of a Tcl
# helper would take the netlist with it. `{}` means "no answer", which save.c
# reads as sim_case_mode_floor() -- the pre-merge behaviour, byte for byte, for
# every user who has registered nothing.
proc sim_netlist_casemode {tool} {
  if {$tool ne {spice}} { return {} }
  if {[catch {ase::sim_casemode_requested ngspice} m]} { return {} }
  return $m
}

# =========================================================================
# THE PLAIN Simulate PATH, COMPOSED FROM THE REGISTRY (issue 1238)
# =========================================================================
#
# `proc simulate` -- stock xschem's own Simulation menu, the button most users
# press -- ran `sim($tool,$def,cmd)` VERBATIM. So a user could register a
# case-capable ngspice, set its Case field, press Test, read "delivers fold
# preserve distinguish", press Simulate, and get a different binary at `fold`.
# Issue 0506 closed that against the old per-row simulator PROFILE; the
# `annotate` merge retired that store for the ASE-L registry and the bridge went
# with it (issue 1238). These procs are 0506's composer re-pointed at the
# registry, on the user's ruling -- option 1 of the three 1238 offered.
#
# THE SHAPE MISMATCH, AND HOW IT IS ANSWERED. `sim()` is per-TOOL with N rows and
# a default radio; the registry is ONE IN-FORCE ENTRY for one backend. So the
# registry is asked about exactly the rows it can be speaking about, and every
# other row runs byte-for-byte as it does on stock xschem:
#   * `spice` only -- a `vhdl`, `verilog` or `tedax` row is none of ngspice's
#     business, and neither is a `spicewave` viewer row;
#   * NOT a Xyce row. `-D casemode=` is an ngspice spelling that means nothing to
#     Xyce, and -- new here, because the store is no longer per-row -- an
#     `ngspice` registry entry has nothing to say about `Xyce "$N"` at all. Under
#     0506 an `exe` typed onto the Xyce row meant "this row's simulator is this
#     program", so DECLINING it and saying so was the right answer. Today the
#     same decline would put a sentence about a program the user never pointed at
#     that row on every press of Simulate. Xyce rows compose untouched and
#     unremarked.
#   The gate is NEGATIVE (not-Xyce), never a positive "is this ngspice?": a
#   positive test would silently drop the flag for a case-capable binary someone
#   installed as `spice-dev`, which is the defect class this is about.
#
# STOCK XSCHEM MUST STILL RUN, and that is most of the contract. With `ase.tcl`
# sourced, NOTHING registered and no session anywhere, every proc below answers
# "no answer" and the command line is BYTE-IDENTICAL. Two things make that hold
# rather than merely be intended: the exe is taken only from a `source registry`
# resolution (a PATH resolution is what a user with nothing registered gets, and
# rewriting `ngspice` to `/usr/bin/ngspice` would move a command line nobody
# configured), and every call into `ase::` is catch'd, so a tree without ASE-L
# composes verbatim instead of failing to simulate.

# The words of a command template that can name a PROGRAM: the first word, and
# the words a wrapper hands on (`mpirun /path/to/Xyce ...`, `nice Xyce ...`), up
# to the FIRST OPTION. A `cmd` is free text a user may hand-edit in a simrc and
# is not required to be a valid Tcl list, so the split is by whitespace, not
# `lindex`.
#
# ⚠ THIS SCAN IS DELIBERATELY NOT sim_cmd_run_words. That proc models Tcl's
# quoting because its subject is where a stage SEPARATOR falls in the string
# `open` receives; this one reads the RAW template (a `$terminal` row, a
# half-written simrc line) and its subject is the leading program words, which
# quoting does not group. Not measured: whether any real row needs quoting here.
proc sim_cmd_program_words {cmd} {
  set out {}
  foreach w [regexp -all -inline {[^ \t\n]+} $cmd] {
    if {[string index $w 0] eq {-}} { break }
    lappend out $w
  }
  return $out
}

# Is this word the Xyce program? `file tail`, so a directory called `xyce` on
# the way to something else does not count, and the `.exe` a Windows row may
# carry is stripped.
#
# ⚠ `file tail` RAISES, and this is reached from `proc simulate` with no catch.
# MEASURED 2026-09-07, Tcl 8.6: `file tail ~nosuchuser` -> `user "nosuchuser"
# doesn't exist`. A tilde followed by a PATH is fine (`file tail ~nosuch/bin/Xyce`
# is `Xyce`); only a BARE `~name` raises. A word whose tail cannot be taken is
# not Xyce -- CS226f.
proc sim_cmd_is_xyce_word {w} {
  if {[catch {file tail $w} t]} { return 0 }
  set t [string trim $t {"'}]
  if {[catch {string equal -nocase [file extension $t] .exe} isexe]} { return 0 }
  if {$isexe} { catch {set t [file rootname $t]} }
  return [string equal -nocase $t xyce]
}

# Can the ngspice registry be speaking about this command line at all?
#
# ⚠ THE Xyce GATE READS PROGRAM WORDS, NOT THE STRING. It used to be
# `regexp {[xX]yce} $rawcmd` over the WHOLE raw template, and that is a defect,
# not a shorthand: MEASURED 2026-09-07, an ngspice row whose output path merely
# CONTAINS the word -- `ngspice -b -r "/home/u/xyce/out.raw" "$N"`, or a log
# under a directory called `xyce` -- composed `exe_status none flag_status none
# mode {}`, i.e. the user's registered case-capable ngspice was silently not
# applied. That IS issue 1238's own defect, reached through its own gate.
#
# WHAT THE RULE REALLY IS, and its limit, stated because the headline
# justification for the gate is narrower than it reads. The gate recognises a row
# that SPELLS xyce in a program word: word 0, or a word a wrapper hands on before
# the first option. So `Xyce "$N"` and `mpirun /path/to/parallel/Xyce "$N"` --
# both shipped -- are none of the ngspice registry's business, and are left
# untouched and unremarked. But a Xyce row spelled through a VARIABLE that does
# not end in the name (`$XYCE_HOME/bin/simulator "$N"`) is NOT recognised: it is
# DECLINED, and its user does get an error line on every press of Simulate. The
# gate therefore buys silence for a literally-spelled xyce only -- row CS226d
# pins that limit so it cannot be quoted as more than it is.
#
# The gate errs toward ASKING on purpose. A row wrongly gated OFF loses the
# user's registered simulator silently (the defect above); a row wrongly gated ON
# earns a truthful, actionable error line. `mpirun -np 4 /opt/Xyce "$N"` -- an
# option before the program -- is the known case of the second kind.
proc sim_registry_row_asks {tool rawcmd} {
  if {$tool ne {spice}} { return 0 }
  # On the row's OWN `cmd`, not through a global `netlist_type`: this proc is
  # called from `proc simulate`, which works from a LOCAL of that name.
  foreach w [sim_cmd_program_words $rawcmd] {
    if {[sim_cmd_is_xyce_word $w]} { return 0 }
  }
  return 1
}

# The in-force registry resolution for this row, or {} when there is none.
#
# ⚠ `source registry` IS THE WHOLE TEST. `ase::sim_status` ALWAYS answers: with
# nothing registered it answers about the program on the PATH -- `ok 1`, `entry`
# empty, `exe` the bare backend name. MEASURED by deleting this line: the command
# line stays byte-identical (the bare name is already the row's first word), but
# every CLAIM the composer makes about it becomes false. `exe_status` reads
# `applied` -- "the user's registered simulator is what starts" -- for a user who
# registered nothing, and any row whose first word is not `ngspice` then earns a
# `declined` report naming a registered program that does not exist. Rows CS204,
# CS212 and CS215 all move on that one line.
#
# `ok 0` is refused for the same reason it is in ase::sim_casemode_requested: it
# still carries the `entry` the user chose, whose program has since gone, and a
# command line composed from a program that is not there is worse than the one
# the user typed.
proc sim_registry_answer {tool rawcmd} {
  if {![sim_registry_row_asks $tool $rawcmd]} { return {} }
  if {[catch {ase::sim_status ngspice} s]} { return {} }
  if {[catch {dict get $s ok} ok] || !$ok} { return {} }
  if {[catch {dict get $s source} src] || $src ne {registry}} { return {} }
  return $s
}

proc sim_registry_exe {tool rawcmd} {
  set s [sim_registry_answer $tool $rawcmd]
  if {$s eq {}} { return {} }
  return [dict get $s exe]
}

# The extra arguments the registry entry carries. This path does NOT place them
# (see sim_compose_report); it reads them so it can say so.
proc sim_registry_args {tool rawcmd} {
  set s [sim_registry_answer $tool $rawcmd]
  if {$s eq {}} { return {} }
  return [dict get $s args]
}

# The case mode this row's run is being asked for. Unlike the exe, this one
# honours the GLOBAL FLOOR with nothing registered -- because the C netlister
# already does (sim_netlist_casemode, and save.c's sim_case_mode_floor()), so the
# deck is already being WRITTEN in that mode and the run must ask for the same
# one. `fold` -- the shipped floor -- emits nothing at all.
proc sim_registry_casemode {tool rawcmd} {
  if {![sim_registry_row_asks $tool $rawcmd]} { return {} }
  if {[catch {ase::sim_casemode_requested ngspice} m]} { return {} }
  if {![sim_casemode_valid $m]} { return {} }
  return $m
}

# The extra argv words this path appends. {} -- the byte-identical answer -- for
# every configuration that has not explicitly asked for something.
#
# `casemodewrite` RIDES ALONG WITH THE MODE, never alone and never for `fold`.
# ngspice stamps the self-describing `Option: casemode=<mode>` raw header only
# when that variable is set (outitf.c:994), so the header parser -- mode SOURCE
# 2, the second-strongest of four -- could never fire on a file this tool caused
# to be written if nothing here ever set it.
#
# MEASURED 2026-08-18, and it is what makes appending safe at all: the flags MAY
# FOLLOW THE DECK FILENAME (`ngspice -b -r q1.raw deck.cir -D casemode=preserve
# -D casemodewrite` gives rc 0, the header and `v(EN)`), so nothing here parses a
# template looking for an insertion point; and a released ngspice ignores both IN
# SILENCE.
proc sim_run_flags {tool rawcmd} {
  set m [sim_registry_casemode $tool $rawcmd]
  if {$m eq {} || $m eq {fold}} { return {} }
  return [list -D casemode=$m -D casemodewrite]
}

# Can the registered executable be applied to this command template, and to which
# word? Returns a dict: `status` none|applied|declined, `exe` the resolved path,
# `word` the template's first word (recorded even when nothing was registered,
# because the report needs to name it).
#
# RULING -- the FIRST WORD, a bare LITERAL, and a matching `file tail`. Three
# conditions, each load-bearing against a SHIPPED row:
#   * first word -- the only position in a shell-ish template whose meaning is
#     fixed. Anywhere else needs a parser, and there is none.
#   * bare literal (no `$`, no `[`) -- row 0 is `$terminal -e {ngspice ...}`: a
#     VARIABLE first word, with the simulator nested two levels in.
#   * matching tail -- a wrapper (`mpirun`, `nice`, `time`, `flatpak-spawn`) is a
#     literal first word that is NOT the simulator.
#
# The DECISION is taken on the RAW template, before `subst`, because that is the
# only place a `$terminal` is still distinguishable from what it expands to. The
# SUBSTITUTION is performed on the substituted string -- safe precisely BECAUSE
# the word passed these tests: a literal carrying no `$` and no `[` is what
# `subst` leaves alone, so it is still the first word afterwards.
#
# A first word is taken by regexp, not `lindex`: a `cmd` template is free text a
# user may hand-edit in a simrc and is not required to be a valid Tcl list.
proc sim_cmd_exe_plan {tool cmd} {
  set word {}
  regexp {^[ \t]*([^ \t\n]+)} $cmd -> word
  set exe [sim_registry_exe $tool $cmd]
  if {$exe eq {}} { return [dict create status none exe {} word $word] }
  if {$word eq {}} { return [dict create status declined exe $exe word {}] }
  if {[string first {$} $word] >= 0 || [string first {[} $word] >= 0} {
    return [dict create status declined exe $exe word $word]
  }
  # `file tail` on a bare `~nosuchuser` RAISES (see sim_cmd_is_xyce_word), and
  # `proc simulate` does not catch this proc. A word we cannot take the tail of
  # is not the registered executable -- CS226f.
  if {[catch {expr {[file tail $word] eq [file tail $exe]}} same] || !$same} {
    return [dict create status declined exe $exe word $word]
  }
  return [dict create status applied exe $exe word $word]
}

# Do words APPENDED to this template reach the simulator's argv unchanged, or
# does the template's own shape take them somewhere else? Returns the reason it
# cannot, or {} when nothing is in the way.
#
# ⚠ THIS IS THE HALF `sim_cmd_takes_flags` CANNOT SEE. That proc answers about
# the FIRST word; a template whose first word is the simulator can still hand
# trailing words to something else, and `proc execute` opens the whole string as
# a Tcl PIPELINE (`open "|$args"`).
#
# MEASURED 2026-09-07, Tcl 8.6, through `open "|..."` exactly as `proc execute`
# does it, with two argv-echoing shell scripts A and B:
#   `A one | B two -D casemode=preserve`   -> B_ARGV[3]: two -D casemode=preserve
#   `A one |& B two -D casemode=preserve`  -> B_ARGV[3]: two -D casemode=preserve
#   `A one -D casemode=preserve`           -> A_ARGV[3]: one -D casemode=preserve
#   `A one & -D casemode=preserve`         -> A_ARGV[4]: one & -D casemode=preserve
#   `A one|B two -D casemode=preserve`     -> A_ARGV[4]: one|B two -D casemode=...
#   `A one > f -D casemode=preserve`       -> A_ARGV[3]: one -D casemode=preserve
# and, added in the close-out round because the rule below claimed them without
# ever having driven them:
#   `A one "a | b" -D casemode=preserve -D casemodewrite`
#                                          -> A_N=6, A_ARGV[2]: <a | b>,
#                                             A_ARGV[3..6]: -D casemode=preserve
#                                             -D casemodewrite
#   `A one {a | b} -D casemode=preserve -D casemodewrite`  -> identical
#   `A -b deck -c "run | wrdata out v(a)" -D casemode=preserve`
#                                          -> A_N=6, A_ARGV[4]: <run | wrdata
#                                             out v(a)>, A_ARGV[5..6]: the flags
# So:
#   * a `|` or `|&` WORD is a stage separator and trailing words go to the LAST
#     stage -- `tee`, `grep`, whatever the user piped into. Appending there does
#     not merely fail; it puts ngspice's flags on another program's command line
#     and reports "appending -D casemode=preserve" while doing it;
#   * a GLUED `a|b` is ONE literal argument to Tcl, so the flags DO reach the
#     simulator. A row like that is broken by its own author, and declining it
#     would be a second defect wearing the first one's clothes;
#   * a QUOTED or BRACED `|` is likewise not a separator -- the last three
#     measurements above -- and `-c "run | wrdata out"` is not a hypothetical
#     shape, it is how an ngspice control line is spelled. Answering `pipeline`
#     there loses the registered case mode on a WELL-FORMED row and tells the
#     user their one-stage command is a pipeline. That was live until the
#     close-out round;
#   * a `&` that is not the LAST word stops backgrounding the run AND is handed
#     to the simulator as a stray argv word, so appending after one changes the
#     run in two ways at once;
#   * a redirection is fine: `>` eats its filename and the rest still lands on
#     the program.

# The words `open "|..."` will actually see. THIS IS Tcl's OWN SPLIT, not a
# whitespace scan: `proc execute` collects its `args` as a LIST, `open "|$args"`
# re-parses that list's string form with LIST rules, so braces and double quotes
# group -- which is why the three quoted measurements above land on the
# simulator. An earlier revision scanned whitespace and claimed to be "Tcl's
# rule, word for word"; it was not, and the claim cost a well-formed row its
# case mode.
#
# THE FALLBACK IS NOT A SECOND OPINION. A `cmd` is free text a user may hand-edit
# in a simrc and is not required to be a well-formed list (an unbalanced quote or
# brace). Such a string cannot reach `open` at all -- `eval execute $st $cmd`
# raises on it first -- so the whitespace scan here is only about answering
# SOMETHING rather than raising inside `proc simulate`, which does not catch this.
proc sim_cmd_run_words {cmd} {
  if {[catch {lrange $cmd 0 end} words]} {
    return [regexp -all -inline {[^ \t\n]+} $cmd]
  }
  return $words
}

proc sim_cmd_trailing_reason {cmd} {
  set words [sim_cmd_run_words $cmd]
  foreach w $words {
    if {$w eq {|} || $w eq {|&}} { return pipeline }
  }
  if {[lindex $words end] eq {&}} { return background }
  return {}
}

# Is this template's first word the simulator itself, so that appended words land
# on ITS argv? See sim_compose_cmd's placement ruling. NOTE this is only the
# FIRST-word half of the placement question; sim_cmd_trailing_reason is the other.
proc sim_cmd_takes_flags {plan} {
  if {[dict get $plan status] eq {applied}} { return 1 }
  if {[dict get $plan status] ne {none}} { return 0 }
  set word [dict get $plan word]
  if {$word eq {}} { return 0 }
  if {[string first {$} $word] >= 0 || [string first {[} $word] >= 0} { return 0 }
  # `file tail` can raise -- see sim_cmd_is_xyce_word.
  if {[catch {file tail $word} t]} { return 0 }
  return [string match -nocase {ngspice*} $t]
}

# Compose the command the plain Simulate path will actually run. A PURE FUNCTION
# of the two strings and the registry, so the whole wiring is driveable without
# launching a simulator.
#
# `rawcmd` is the template as stored; `subcmd` is that template after
# `proc simulate`'s own `subst`. They are separate arguments because the exe
# decision may only be taken on the first and the edit may only be applied to the
# second (see sim_cmd_exe_plan).
#
# Returns a dict: `cmd` the composed string, `exe_status`/`exe`/`word` from the
# plan, `mode` the requested case mode, `args`/`args_status` the registry's extra
# arguments, `flags` the words appended ({} when none) and `flag_status`:
#   none         nothing was requested (the `fold` default -- the usual answer)
#   appended     the flags are on the command line
#   template     the template names `casemode` itself, so it was left alone
#   unplaceable  a mode WAS requested and there is nowhere safe to put it
# and `flag_reason`, which is {} unless the status is `unplaceable`:
#   word         the first word is not the simulator (a terminal, a wrapper, a
#                shell, a variable)
#   pipeline     the first word IS the simulator, but the template is a Tcl
#                pipeline and trailing words go to its LAST stage
#   background   the template ends in `&`
#
# RULING -- the flags are appended ONLY where the first word is known to be the
# simulator, and this was a DEFECT in 0506's first revision, caught by driving
# row 0. `$terminal -e {ngspice -i "$N" -a || sh}` had the exe correctly declined
# and the flags appended anyway, producing `xterm -e {ngspice ...} -D
# casemode=preserve` -- flags for the TERMINAL EMULATOR, two levels out from the
# simulator they were meant for. The measurement that licenses appending is about
# a DIRECT ngspice invocation and says nothing about a wrapped one.
#
# Two routes to that confidence, and no third:
#   * `exe_status` is `applied` -- the first word's tail matched the registered
#     executable, so the first word IS the simulator, definitively;
#   * nothing is registered and the first word's tail matches `ngspice*` -- the
#     convenience route for a user who moved only the global floor.
# Everything else -- a shell (`sh -c "..."`), a terminal, a launcher, an `mpirun`
# -- is `unplaceable`, because trailing words on those do not reach the
# simulator's argv and appending anyway is how a configuration starts lying.
#
# ⚠ AND THE FIRST WORD IS NOT ENOUGH, which is what the first revision of this
# proc got wrong a second time. A template can BEGIN with the simulator and still
# send trailing words elsewhere: `ngspice -b "$N" | tee sim.log` starts with
# ngspice, and `proc execute`'s `open "|$args"` gives `-D casemode=preserve` to
# `tee`. Measured, with the rest of the pipeline evidence, above
# sim_cmd_trailing_reason. So a pipeline (and a trailing `&`) is `unplaceable`
# too, and the report says WHICH of the two reasons it was -- `flag_reason`
# `word` or `pipeline`/`background`.
#
# ⚠ THE TWO DECISIONS READ DIFFERENT STRINGS, ON PURPOSE, AND THE PLACEMENT ONE
# READS THE SUBSTITUTED FORM. This is not symmetry that was overlooked; each
# question has exactly one string that can answer it.
#   * THE EXE decision (sim_cmd_exe_plan, and the first-word half of the
#     placement question, through the plan it returns) reads `rawcmd`, because
#     the RAW template is the only place `$terminal` is still distinguishable
#     from what it expands to. Taken on the substituted string, row 0 would be
#     `xterm -e {ngspice ...}` -- declined for a different reason -- and
#     CS202b's `$SIMDIR/ngspice`, whose SUBSTITUTED first word does have a
#     matching tail, would be applied to a string in which one word may have
#     become several.
#   * THE TRAILING decision reads the COMPOSED, SUBSTITUTED `cmd`, because
#     `proc simulate` runs `eval execute $st $cmd` on exactly that string and
#     `open "|$args"` is what decides where a trailing word lands. Taking it on
#     `rawcmd` was a live hole until the close-out round: MEASURED 2026-09-07,
#     registry ngspice at `-casemode preserve`, raw
#     `ngspice -b -r "$n.raw" "$N" $env(NGPOST)` with substituted form
#     `ngspice -b -r /tmp/x.raw /tmp/x.spice | tee sim.log` composed
#     `flag_status appended` and the note "Case mode: appending -D
#     casemode=preserve -D casemodewrite" -- with the flags on `tee`'s argv.
#     `$env(...)`, `$terminal` and a `$::name` from the user's simrc all resolve
#     in `proc simulate`'s scope, so this is a user-reachable route and not a
#     contrivance. Rows CS228/CS228b.
#     ⚠ AND IT IS NOT MERELY A SUPERSET, which is what a first draft of this
#     comment claimed. A `$var` cannot delete a `|` that is already in the
#     template, but a COMMAND SUBSTITUTION can -- MEASURED 2026-09-07, Tcl 8.6:
#     `subst -nobackslashes {ngspice -b [lindex {a | b} 0]}` is `ngspice -b a`.
#     A raw-string test calls that a pipeline; the string that runs has one
#     stage, so the raw answer was a false positive and losing it is the point.
#     Not measured: whether any shipped or user row spells a `[...]` that way.
#
# THE TWO REASONS ARE ORDERED, first word first, and the order is a live
# user-visible choice rather than a tie-break: on `cat "$N" | ngspice -b` the
# LAST stage of the pipeline IS the simulator, so the `pipeline` sentence
# ("trailing words go to its LAST stage, not to the simulator") would be FALSE
# there.
#
# ⚠ AND THE `word` SENTENCE WAS NOT TRUE THERE EITHER, WHICH THIS COMMENT
# CLAIMED UNTIL THE CLOSE-OUT ROUND. It said "there is nowhere to put -D
# casemode= where the simulator would see it"; on that shape the end of the
# command is exactly such a place, measured through the real
# `open "|$args"` path. Both sentences were false and the arm order merely
# chose which falsehood shipped. The `word` sentence now says what is really
# so -- the command does not START with the simulator, so xschem will not guess
# -- which is true on every shape that reaches it, including this one. That a
# last-stage simulator COULD take the flags is a real opening and is left
# unfixed on purpose: it is a behaviour change, not a wording one. Row 0 --
# `$terminal -e {ngspice ... || sh}` -- is NOT what pins this: `||` is not a Tcl
# stage separator, and since sim_cmd_run_words models Tcl's quoting the braced
# `||` is not even a candidate, so row 0 answers `word` whichever way the arms
# are ordered (MEASURED 2026-09-07: swapping only the two elseif arms left the
# whole suite ALL PASS at 47). CS225b is the row that moves on the order alone;
# CS225 pins row 0's answer.
#
# THE EXE IS NOT AFFECTED BY ANY OF THIS. Word 0 of a pipeline is still the first
# stage's program (measured: the leading words reach A), so a registered exe is
# still applied to a piped row -- only the trailing FLAGS are unplaceable. Row
# CS223d pins that, because it is the half that already worked.
#
# RULING -- `unplaceable` is REPORTED, never silent, and so is a DECLINED exe and
# a dropped `-args`. The user configured something and is not getting it;
# swallowing that would be this issue's own defect one layer along.
#
# RULING -- an already-hand-written `casemode` in the template WINS, and nothing
# is appended. A user who typed `-D casemode=distinguish` into their `cmd` has
# stated a preference at the same level of explicitness as the Case field, and
# two contradictory `-D casemode=` words on one command line is a coin toss
# dressed as a configuration.
#
# ⚠ THE REGISTRY'S `-args` IS NOT PLACED, ONLY REPORTED, and `-nospiceinit` is
# not read at all. `-n` is already ruled ASE-L-only in
# doc/claude/specs/simulator_profiles.md 18.5 (ASE-L probes the binary
# immediately beforehand; the plain path runs no probe, so suppressing a user's
# init file here would happen with nothing watching the result). `-args` has no
# such ruling: carrying it would make stock Simulate a second implementation of
# ase::run_cmd, so it is reported at tag `error` rather than carried or
# swallowed, and the placement question is on the owed ledger as rule
# `1238_args_placement`.
proc sim_compose_cmd {tool rawcmd subcmd} {
  set plan [sim_cmd_exe_plan $tool $rawcmd]
  set cmd $subcmd
  if {[dict get $plan status] eq {applied}} {
    # `[list $exe]` and not a bare interpolation: `proc simulate` runs this
    # string through `eval execute $st $cmd`, which re-parses it as a Tcl
    # command line, and a registered path with a space in it would otherwise
    # split into two words and run neither.
    if {[regexp {^([ \t]*)([^ \t\n]+)(.*)$} $cmd -> lead word rest]} {
      set cmd $lead[list [dict get $plan exe]]$rest
    }
  }
  set flags [sim_run_flags $tool $rawcmd]
  set fstatus none
  set freason {}
  if {[llength $flags]} {
    if {[regexp {casemode} $rawcmd]} {
      set fstatus template
      set flags {}
    } elseif {![sim_cmd_takes_flags $plan]} {
      set fstatus unplaceable
      set freason word
    } elseif {[set tr [sim_cmd_trailing_reason $cmd]] ne {}} {
      set fstatus unplaceable
      set freason $tr
    } else {
      set fstatus appended
      append cmd { } [join $flags { }]
    }
  }
  set eargs {}
  set astatus none
  # Only worth saying when the registered program IS what is about to run: a
  # declined exe already carries its own sentence, and repeating it about the
  # arguments of a program that is not starting is noise.
  if {[dict get $plan status] eq {applied}} {
    set eargs [sim_registry_args $tool $rawcmd]
    if {[llength $eargs]} { set astatus dropped }
  }
  return [dict create tool $tool cmd $cmd \
              mode [sim_registry_casemode $tool $rawcmd] \
              exe_status [dict get $plan status] \
              exe [dict get $plan exe] word [dict get $plan word] \
              args $eargs args_status $astatus \
              flags $flags flag_status $fstatus flag_reason $freason]
}

# Say what the composition did, once, at run time. Returns the lines so the
# behaviour is testable without a CIW (`ciw_echo` is silent with no window).
#
# RULING -- a DECLINED exe, a DROPPED `-args` and an UNPLACEABLE mode are all
# reported at tag `error`, not `note`. In each case the user configured
# something, the dialog measured it, and the run is not honouring it. A quiet
# note would leave them with a measurement of one binary and the results of
# another -- the defect this whole issue is about. Only a successful append is a
# `note`, and only because a user who asked for a mode and got it is entitled to
# see that on the record without it reading as a problem.
proc sim_compose_report {c} {
  set out {}
  if {[dict get $c exe_status] eq {declined}} {
    lappend out [list error "Registered simulator '[dict get $c exe]' NOT used:\
      this command starts with '[dict get $c word]'. Edit it in Simulation >\
      Configure simulators and tools, or run from ASE-L. The Test button\
      measured the registered program, not this one."]
  }
  if {[dict get $c args_status] eq {dropped}} {
    lappend out [list error "Registered simulator arguments\
      '[join [dict get $c args] { }]' NOT used: plain Simulate composes the\
      program and the case mode only. Put them in the command, or run from\
      ASE-L."]
  }
  switch -- [dict get $c flag_status] {
    appended {
      lappend out [list note "Case mode: appending\
        [join [dict get $c flags] { }]"]
    }
    unplaceable {
      switch -- [dict get $c flag_reason] {
        pipeline {
          lappend out [list error "Case mode '[dict get $c mode]' requested, but\
            this command is a pipeline, so trailing words go to its LAST stage,\
            not to the simulator. The run uses whatever mode that command\
            produces. Put -D casemode= on the first stage yourself, or run from\
            ASE-L."]
        }
        background {
          lappend out [list error "Case mode '[dict get $c mode]' requested, but\
            this command ends in '&', so appending would stop it running in the\
            background and hand the simulator a stray '&'. The run uses whatever\
            mode that command produces. Put -D casemode= before the '&'\
            yourself, or run from ASE-L."]
        }
        default {
          ## ⚠ THIS SENTENCE USED TO CLAIM "there is nowhere to put -D
          ## casemode= where the simulator would see it", AND THAT IS FALSE ON
          ## THE COMMONEST SHAPE THAT REACHES IT. On `cat "$N" | ngspice -b`
          ## the simulator is the pipeline's LAST stage, so trailing words DO
          ## reach it -- measured through the real `open "|$args"` path with an
          ## argv-echoing stub: `cat deck | A -b -D casemode=preserve` gives A
          ## four extra argv words. What is actually true is narrower and is
          ## what the code does: the command does not START with the simulator,
          ## so xschem will not GUESS where the flags belong.
          lappend out [list error "Case mode '[dict get $c mode]' requested, but\
            this command starts with '[dict get $c word]', not the simulator, so\
            xschem cannot tell where -D casemode= belongs. The run uses whatever\
            mode that command produces. Put -D casemode= in the command\
            yourself, or run from ASE-L."]
        }
      }
    }
  }
  foreach l $out { catch {ciw_echo [lindex $l 1] [lindex $l 0]} }
  return $out
}


# =========================================================================
# THE PROBE (casemode batch item 7; doc/claude/specs/simulator_profiles.md 11)
# =========================================================================
#
# One mechanism, PARAMETERISED BY CWD, answering two different questions. The
# plan's item-7 row blurs them into one line ("the capability probe ... cwd = the
# deck's directory"); DECISIONS.md B3 draws the distinction and says so:
#
#   THE CAPABILITY PROBE  -- at registration (item 13's Add / Test button).
#     "Can this binary do casemode at all, and WHICH modes can it deliver?"
#     THERE IS NO DECK YET, so "cwd = the deck's directory" is meaningless for
#     it; it runs in a freshly created EMPTY directory so no deck-local
#     `.spiceinit` joins in. Its answer is RECORDED on the profile
#     (`detected`/`probed`), because item 13's dropdown is built from it (A1).
#     B3: "B3 is only about the first."
#
#   THE RUN PROBE -- immediately before each simulation (item 8's caller).
#     "What mode will THIS run get?", asked with the run's own argv from the
#     DECK'S OWN DIRECTORY, because that is where ngspice looks for a
#     `.spiceinit` (A2). It RECORDS NOTHING: an answer skewed by a `.spiceinit`
#     is a fact about one run, not a capability of the binary, and storing it
#     would corrupt the dropdown A1 asked for. `ase::sim_probe_run` (ase.tcl) is
#     the ASE-L entry point; the mismatch POLICY (B4 -- `preserve` reports,
#     `distinguish` refuses) is item 8's, not this code's.
#
# THE HARD TIMEOUT IS MANDATORY (B3) AND THERE IS NO IDIOM HERE TO COPY.
# MEASURED on this tree, 2026-08-17, with today's build-ver_50:
#
#   printf 'echo CCM=$curcasemode\n' | ngspice -p     ->  never returns
#
# i.e. EOF on stdin does NOT end an interactive ngspice -- it sat there for the
# full 8 s of a `timeout 8` while burning 2.4 s user + 5.6 s system, so a hung
# probe is not even idle, it SPINS. (The first attempt at this probe during the
# decision session hung for two minutes.) So: closing our write end is NOT a
# belt, `quit` is the only clean exit, and a binary that ignores `quit` must be
# KILLED. In a GUI dialog the alternative is a permanently frozen window.
#
# ROUTE CHOSEN: Tcl-native pipe + deadline poll + kill. Rejected alternatives,
# deliberately:
#   * `timeout(1)` (coreutils) -- simple, but Linux/GNU only, and this codebase
#     ships on Windows (XSchemWin/). A Tcl-only probe needs no external tool.
#   * `fileevent` + `vwait` -- the portable-looking answer, but `vwait` runs the
#     event loop, and the capability probe's caller is item 13's MODAL dialog
#     (and item 8's is a run about to start): re-entering the event loop there
#     means arbitrary callbacks, another Test click, or a window teardown
#     running inside the probe. `after ms` with no script does NOT process
#     events, so the poll below blocks this interpreter and nothing else, for at
#     most the timeout.
# The poll is therefore a bounded busy-wait: read what is there, sleep 5 ms,
# check the deadline. Cost measured below.
#
# `close` ON A COMMAND PIPELINE WAITS FOR THE CHILD -- so the kill must come
# FIRST or `close` inherits the hang. MEASURED: kill then close returns in 0 ms
# with no surviving process; that ordering is not cosmetic.

# The hard timeout in ms: an explicit argument, else the global, else 5000.
# 5000 is ~240x the measured cost of a good probe (21 ms per invocation on
# build-ver_50, 52 ms on stock-46; PLAN F5 recorded ~12 ms), so it can only be
# reached by a binary that is not answering.
proc sim_probe_timeout_ms {{tmo {}}} {
  if {[string is integer -strict $tmo] && $tmo > 0} { return $tmo }
  if {[info exists ::sim_probe_timeout] && [string is integer -strict $::sim_probe_timeout] &&
      $::sim_probe_timeout > 0} {
    return $::sim_probe_timeout
  }
  return 5000
}

# Kill the probe's child. Tcl has no portable kill, so this is the one platform
# branch in the probe. The unix arm is driven by every timeout check in
# tests/headless/test_sim_probe.tcl (which also asserts the process is gone);
# the windows arm is written from the documented `taskkill` interface and is
# UNVERIFIED -- there is no Windows here (declared in the spec).
proc sim_probe_kill {pids} {
  foreach p $pids {
    if {$::tcl_platform(platform) eq {windows}} {
      catch {exec taskkill /F /PID $p}
    } else {
      catch {exec kill -9 $p}
    }
  }
}

# A fresh empty directory for a CAPABILITY probe, so that no `.spiceinit` next to
# whatever the process's cwd happens to be can answer for the binary. Returns {}
# if it cannot make one (the caller then probes in place and says so).
#
# NOTE, and the spec repeats it: this cannot exclude `~/.spiceinit`. MEASURED
# 2026-08-17 -- a `.spiceinit` in the HOME directory beats `-D casemode=preserve`
# exactly as one beside the deck does, so NO capability probe is entirely clean.
# That is why the run probe exists at all, and why A2 says report what came back.
proc sim_probe_tmpdir {} {
  set base {}
  foreach v {TMPDIR TEMP TMP} {
    if {[info exists ::env($v)] && [file isdirectory $::env($v)]} { set base $::env($v) ; break }
  }
  if {$base eq {}} {
    set base [expr {$::tcl_platform(platform) eq {windows} ? {C:/Windows/Temp} : {/tmp}}]
  }
  if {![file isdirectory $base]} { return {} }
  # THE BASE MUST BE ABSOLUTE. `$TMPDIR` is whatever the environment says, and a
  # RELATIVE one (`TMPDIR=reltmp`) hands out a relative deck path -- which the
  # probe then writes correctly (it writes before the `cd`) and the SIMULATOR
  # cannot open, because the child runs in `cwd`. Measured with a stand-in that
  # answers one mode when its deck is readable and another when it is not:
  # absolute TMPDIR -> preserve, relative TMPDIR -> fold, with no error anywhere.
  # A real ngspice would say "can't open file" and the probe would report
  # `unknown` for a perfectly good binary. `file normalize` is against `[pwd]`,
  # which is this process's cwd at the moment the deck is written -- the right
  # anchor, since that is where a relative name would have landed.
  set base [file normalize $base]
  # THE NAME MUST BE UNIQUE PER CALL, and a timestamp is not: `file mkdir`
  # SUCCEEDS SILENTLY on a directory that already exists, so two calls inside the
  # same millisecond hand out the SAME directory -- and the second caller's
  # cleanup then deletes the first caller's. MEASURED: the capability probe takes
  # one for its cwd and each leg takes one for its deck, so leg 1's cleanup
  # removed the cwd and legs 2 and 3 failed to `cd` into it; the probe reported
  # `error` for a binary that had just answered. Hence a per-process counter, and
  # a loop that refuses a name that exists.
  if {![info exists ::sim_probe_seq]} { set ::sim_probe_seq 0 }
  for {set try 0} {$try < 100} {incr try} {
    incr ::sim_probe_seq
    set d [file join $base \
               xschem_probe_[pid]_[clock clicks -milliseconds]_$::sim_probe_seq]
    if {[file exists $d]} { continue }
    if {[catch {file mkdir $d}]} { return {} }
    return $d
  }
  return {}
}

# The probe deck. Three lines of `.control` in a BATCH deck, and the first line
# is a TITLE on purpose: a SPICE deck whose first line is a card loses that card
# silently, which killed a whole round of this batch's measurements.
#
# RULING -- THE TRANSPORT IS A BATCH DECK, NOT THE INTERACTIVE PIPE, AND THE
# REASON IS AN X SERVER. The shape this item started from was
#     printf 'echo CCM=$curcasemode\nquit\n' | $exe -p …
# which works and is what PLAN F5 records. It also needs a **working X display**,
# and that turns a perfectly good binary into "unknown" for reasons that have
# nothing to do with casemode. MEASURED on this machine, 2026-08-17, all three
# with the identical command:
#
#   DISPLAY=:0 with the server out of client slots
#       -> `Maximum number of clients reached` / `Error: Can't open display: :0`,
#          ngspice exits WITHOUT running our commands: no answer at all
#   DISPLAY unset (a headless server, a CI box, a remote sim host)
#       -> `ERROR: (external) no graphics interface;` and the process DUMPS CORE
#   DISPLAY=:99 (a live Xvfb)
#       -> answers normally
#
# This was not theory: it is how the capability probe failed live during this
# item, when a WSLg `:0` filled up and every real-binary check went "unknown"
# while the binary was perfectly fine. A capability probe whose answer depends on
# whether an X server has a free slot is exactly the silent-wrong-answer class
# this batch keeps finding -- it would have narrowed item 13's dropdown to `fold`
# on a machine that supports all three.
#
# A batch deck needs no X at all (measured: `-b` answers identically with DISPLAY
# unset, with DISPLAY exhausted, and with a good one), and it is also nearer the
# real run, which is `ngspice -b <deck>` (A2 asks for the real argv). `quit` is
# kept even though `.endc` would end the run anyway.
proc sim_probe_deck {} {
  return "* xschem casemode capability probe\n.control\necho CCM=\$curcasemode\nquit\n.endc\n.end\n"
}

# WORDS FROM THE PROFILE'S `args` THAT A PROBE MUST NOT PASS ON. Two classes,
# both measured, and both worse for the RUN probe -- whose cwd is the user's own
# run directory -- than for the capability probe:
#
#  (1) TCL EXEC REDIRECTION. The argv is spliced into
#      `open [list | $exe {*}$argv < $devnull 2>@1]`, which is exec SYNTAX, so a
#      word that is `>`, `>file`, `>>`, `>&`, `<`, `<@`, `2>…`, `|`, `|&` or `&`
#      is eaten as a redirection instead of reaching the simulator, and
#      `sim_profile_valid` cannot refuse it (any well-formed Tcl list is a valid
#      `args`). MEASURED: `args {> zap.txt}` CREATED `zap.txt` in the probe's cwd
#      and returned `status error`; `args {| cat}` swallowed the answer and the
#      probe recorded "measured, delivers nothing", which is item 13's dropdown
#      offering NO mode at all.
#  (2) OUTPUT-DIRECTING SIMULATOR OPTIONS. `-o <log>` / `-r <raw>` and their long
#      forms are exactly what a batch profile carries (xschem's own shipped
#      `Ngspice batch` row is `-r <raw>`-shaped), and the run probe runs in the
#      deck's directory. MEASURED: the probe OVERWROTE the previous run's
#      `tb.log` with its own two-line probe log, and -- stdout now being in that
#      file -- answered `mode {}` for a binary that delivers all three modes.
#
# So the probe asks with the profile's args MINUS anything that redirects output.
# It is a PROBE: it needs the binary's identity and its `.spiceinit`/`-D`
# behaviour, never the run's artifacts. Item 8's `run_cmd` inherits neither the
# exposure nor this filter -- it is a real run and its output files are the point.
# DECLARED: the list of output-directing options is ngspice's, enumerated, not
# derived; another simulator's equivalent (or `--soa-log`'s neighbours) would
# need adding here.
proc sim_probe_safe_args {arglist} {
  set out {}
  set skip 0
  foreach w $arglist {
    if {$skip} { set skip 0 ; continue }
    # a pipeline separator ends the words that belong to THIS command: whatever
    # follows was written for another program, not for the simulator
    if {$w eq {|} || $w eq {|&}} { break }
    if {$w eq {&}} { continue }
    # a BARE redirection operator takes the next word as its file, so both go
    # (`> zap.txt`); an ATTACHED one is a single word (`2>/dev/null`, `>zap.txt`)
    if {[regexp {^(<|<<|<@|>|>>|>&|>>&|>@|>&@|2>|2>>|2>@)$} $w]} { set skip 1 ; continue }
    if {[string index $w 0] eq {<} || [string index $w 0] eq {>}} { continue }
    if {[string range $w 0 1] eq {2>}} { continue }
    # output-directing options, with their operand
    if {[lsearch -exact {-o --output -r --rawfile --soa-log} $w] >= 0} { set skip 1 ; continue }
    if {[regexp {^--(output|rawfile|soa-log)=} $w]} { continue }
    if {[regexp {^-(o|r).+$} $w]} { continue }
    lappend out $w
  }
  return $out
}

# The words after the executable, EXCEPT the deck path, which sim_probe_once
# appends because it owns the temp deck. `-b` is batch mode; the profile's own
# `args` come next (filtered -- see sim_probe_safe_args) so a configured argument
# can still be overridden by what follows; then A2's `-n`, then the mode request.
# `mode` empty means "ask for nothing" -- which is how you find out what the
# binary does by DEFAULT (no `-D casemode=` at all).
proc sim_probe_argv {arglist mode nospiceinit} {
  set a [list -b]
  foreach w [sim_probe_safe_args $arglist] { lappend a $w }
  if {[string is boolean -strict $nospiceinit] && $nospiceinit} { lappend a -n }
  if {$mode ne {}} { lappend a -D casemode=$mode }
  return $a
}

# Read the probe's answer out of its output.
#
# THE ONE PARSING TRAP, measured: in `-p` mode ngspice ECHOES the command before
# answering it, so the output carries the literal line
#     echo CCM=$curcasemode
# and a parser that takes "the first line containing CCM=" reads back
# `$curcasemode` instead of the value. Two independent defences: the answer must
# be a line that STARTS with `CCM=` (the echo line starts with `echo`, or with a
# prompt), and the value must be letters only, which `$curcasemode` is not.
# The batch transport this item settled on does not echo -- the defences stay,
# because the pipe shape is what every earlier note in this batch records and
# because a future ngspice may print an echo, a banner or a prompt anywhere.
#
# Returns a dict:
#   answered     1 when a `CCM=<letters>` line was seen at all
#   value        that line's raw value ({} is a REAL answer -- see below)
#   mode         the value when it is one of the three modes, else {}
#   nocasemode   1 when the binary answered that it has no such variable
#
# `CCM=` with an EMPTY value plus an `Error: curcasemode: no such variable.`
# line is what a released ngspice replies (MEASURED on /usr/local/bin/ngspice
# 46, both with and without `-D casemode=preserve`). That is an ANSWER, not an
# absence: the binary read our command and told us the feature is not there.
# Both halves are required -- an empty value on its own (something that is not
# ngspice, a truncated pipe) leaves `nocasemode` 0 and the caller records
# nothing (B2b).
proc sim_probe_parse {out} {
  set r [dict create answered 0 value {} mode {} nocasemode 0]
  foreach line [split $out "\n"] {
    # a prompt can precede a line ("ngspice 10002 -> "); strip only that shape
    regsub -all {^(ngspice[ \t]+[0-9]+[ \t]*->[ \t]*)+} $line {} line
    set line [string trimright $line "\r \t"]
    if {[regexp {^CCM=([A-Za-z]*)$} $line -> v]} {
      dict set r answered 1
      dict set r value $v
      if {[sim_casemode_valid $v]} { dict set r mode $v }
      break
    }
  }
  if {[dict get $r answered] && [dict get $r value] eq {} &&
      [regexp -nocase {curcasemode[^\n]*no such variable} $out]} {
    dict set r nocasemode 1
  }
  return $r
}

# ONE probe invocation. `exe` is an executable path, `arglist` the words after
# it (from sim_probe_argv), `cwd` the directory to run in -- which IS the
# question being asked: an empty scratch dir asks about the binary, the deck's
# own directory asks about the run.
#
# Returns a dict: the sim_probe_parse fields plus
#   status   ok       the child exited on its own; `mode`/`answered` describe it
#            timeout  the hard deadline fired and the child was killed
#            error    could not run it at all (no such exe, bad cwd, ...)
#   ms       wall time, argv, cwd, out (capped), err, truncated
#
# A `timeout` answer is DELIBERATELY still parsed, because it can carry a real
# `CCM=` line (measured: the no-`quit` hang answers first and hangs afterwards) --
# but no caller may RECORD a mode from it; see sim_profile_probe_capability.
proc sim_probe_once {exe arglist cwd {tmo {}}} {
  set tmo [sim_probe_timeout_ms $tmo]
  # `pids` is the child's pid list -- carried out so a caller (and the timeout's
  # own test) can assert that a killed probe really is gone.
  set r [dict create status error answered 0 value {} mode {} nocasemode 0 \
             ms 0 argv [linsert $arglist 0 $exe] cwd $cwd out {} err {} truncated 0 pids {}]
  set t0 [clock milliseconds]
  if {$exe eq {}} { dict set r err {no executable} ; return $r }
  # THE DECK LIVES IN ITS OWN TEMP DIRECTORY, NEVER IN `cwd`. `cwd` is the
  # question being asked -- the deck's own directory for a run probe -- and that
  # is a directory belonging to the user's project; a probe may not drop a file
  # in it, nor risk colliding with a name there. MEASURED: ngspice reads
  # `.spiceinit` from the CWD (and from $HOME), not from the deck's directory, so
  # an absolute deck path elsewhere loses nothing.
  set deckdir [sim_probe_tmpdir]
  if {$deckdir eq {}} {
    dict set r err {cannot create a probe deck directory}
    return $r
  }
  set deck [file join $deckdir casemode_probe.cir]
  if {[catch {
        set f [open $deck w]
        puts -nonewline $f [sim_probe_deck]
        close $f
      } e]} {
    catch {file delete -force -- $deckdir}
    dict set r err $e
    return $r
  }
  set argv [linsert $arglist end $deck]
  dict set r argv [linsert $argv 0 $exe]
  set old [pwd]
  if {$cwd ne {}} {
    if {[catch {cd $cwd} e]} {
      catch {file delete -force -- $deckdir}
      dict set r err $e
      return $r
    }
  }
  # `2>@1` folds the Error: line into the same channel -- that line is half of
  # the no-casemode answer, so losing stderr would lose the answer. STDIN COMES
  # FROM THE NULL DEVICE: without that the child inherits ours, and in `--pipe`
  # mode xschem's own stdin is the command channel -- a simulator reading from it
  # would eat the commands driving xschem.
  set devnull [expr {$::tcl_platform(platform) eq {windows} ? {NUL} : {/dev/null}}]
  if {[catch {open [list | $exe {*}$argv < $devnull 2>@1] r} ch]} {
    catch {cd $old}
    catch {file delete -force -- $deckdir}
    dict set r err $ch
    dict set r ms [expr {[clock milliseconds] - $t0}]
    return $r
  }
  catch {cd $old}
  set pids [pid $ch]
  dict set r pids $pids
  fconfigure $ch -blocking 0
  set out {}
  set trunc 0
  set st ok
  set deadline [expr {[clock milliseconds] + $tmo}]
  while {1} {
    if {[catch {read $ch} chunk]} { break }
    if {$chunk ne {}} {
      if {!$trunc && [string length $out] < 65536} {
        append out $chunk
        if {[string length $out] >= 65536} { set trunc 1 }
      } else {
        set trunc 1
      }
    }
    if {[eof $ch]} { break }
    if {[clock milliseconds] >= $deadline} { set st timeout ; break }
    after 5
  }
  # KILL BEFORE CLOSE, and here is what each half actually buys, MEASURED
  # 2026-08-17 on a `#!/bin/sh exec sleep 40` child (an earlier note in this file
  # gave the wrong reason for the right ordering):
  #   close on a NON-BLOCKING pipeline  -> returns in 0 ms and DETACHES; the
  #                                        child is still alive afterwards
  #   close on a BLOCKING pipeline      -> waits for the child: 39702 ms
  # So `fconfigure -blocking 0` above is load-bearing and must not be dropped or
  # reordered -- without it `close` inherits the hang and the timeout is a lie --
  # and the kill is what stops the child, not what unblocks `close`. Without the
  # kill the deadline still fires on time and a spinning simulator is left
  # running (the ~260-orphan incident in the spec); CS169b's `child=dead` term is
  # the one that reddens.
  if {$st eq {timeout}} { sim_probe_kill $pids }
  catch {close $ch} cerr
  catch {file delete -force -- $deckdir}
  dict set r status $st
  dict set r out $out
  dict set r truncated $trunc
  dict set r err $cerr
  dict set r ms [expr {[clock milliseconds] - $t0}]
  set p [sim_probe_parse $out]
  foreach k {answered value mode nocasemode} { dict set r $k [dict get $p $k] }
  return $r
}

# One probe leg for a configured row: the row's exe, args and `-n`, asking for
# `mode` ({} = ask for nothing), in `cwd`.
# ONE LEG of the capability probe: ask `exe` for `mode` and report what came
# back. PURE -- it reads no configuration of any kind.
#
# ⚠ IT USED TO TAKE (tool, idx) AND RESOLVE A `sim()` PROFILE ROW. That layer
# was retired at the `annotate` merge: the executable, its args and its `-n`
# flag now come from the ASE-L simulator registry entry, and the caller has
# them in hand before it gets here. Keeping the resolution inside meant this
# proc could only ever measure a program the `sim()` array knew about, which
# after the merge is not the program that runs.
proc sim_probe_leg {exe arglist mode nospiceinit cwd {tmo {}}} {
  set argv [sim_probe_argv $arglist $mode $nospiceinit]
  if {$exe eq {}} {
    return [dict create status error answered 0 value {} mode {} nocasemode 0 ms 0 \
                argv $argv cwd $cwd out {} err {no executable} truncated 0 pids {}]
  }
  return [sim_probe_once $exe $argv $cwd $tmo]
}

# `sim_profile_probe_autoprobe_ok` WAS HERE AND IS GONE, at the `annotate` merge.
#
# B3's auto-probe gate: probe on Add only when the executable's filename contains
# `ngspice`, so xschem never auto-launched a licensed simulator (Spectre, a
# commercial Xyce) that might check out a license or take seconds to start,
# merely because somebody typed a path. Everything else waited for item 13's Test
# button, which is a deliberate click.
#
# THE CONCERN IS REAL AND THE GATE IS NOW MOOT, which is why it is deleted rather
# than re-pointed. The case-mode measurement no longer has a launch of its own:
# it rides ase::backend::ngspice::capabilities, which ALREADY runs the registered
# program twice -- decks A and B, issue 0948 -- before it gets anywhere near the
# casemode legs, out of one shared budget. A gate on the third launch of a
# program that has already been launched twice guards nothing. If the concern is
# to be honoured, it belongs on `capabilities` as a whole and on `annotate`'s
# terms, not as a survivor of a store that no longer exists.


# THE CAPABILITY PROBE. Which of the three modes can this binary be measured to
# deliver? Records the answer on the profile (item 6's `detected`/`probed`) so
# item 13's dropdown offers only what A1 allows.
#
# Options: -cwd <dir> (default: a fresh empty temp dir), -timeout <ms>.
#
# `-timeout` IS A BUDGET FOR THE WHOLE PROBE, NOT PER LEG. It used to be per leg,
# and three sequential legs against a non-answering binary then blocked this
# interpreter for 3 x 5000 = 15 s at the shipped default -- measured, 15016 ms --
# while B3's whole reason for a mandatory timeout is that item 13's dialog must
# not freeze. So the clock starts here, each leg gets what is LEFT of it, and the
# loop stops when the budget is gone. Worst case is one timeout, not three.
#
# Returns {status <s> detected <modes> recorded 0|1 timedout 0|1
#          legs <dict mode->leg> ms <n> cwd <dir>}, status being:
#   nocasemode  the binary replied that `$curcasemode` does not exist
#   ok          every leg that ran completed, and at least one answered
#   partial     some leg ANSWERED and some leg had to be killed -- an INCOMPLETE
#               measurement; `detected` reports what did answer and NOTHING is
#               recorded (see the third ruling below)
#   timeout     no leg answered and at least one had to be killed
#   unknown     it ran and never answered (not ngspice? too old to echo?)
#   error       it could not be run at all
#
# RULING -- WHY EACH MODE IS PROBED SEPARATELY, and not inferred from one
# invocation. `$curcasemode` reports the CURRENT mode, never the supported SET,
# so "the variable exists, therefore all three modes work" is an inference, and
# A1's requirement ("nobody can select a mode their simulator will silently
# ignore") is a statement about what a REQUEST yields. Item 3 measured the exact
# shape that inference misses: `-D CaseMode=` / `-D CASEMODE=` -- a wrong-case
# KEY -- leave `$curcasemode` at `fold` SILENTLY, because it is a different
# variable, while a wrong-case VALUE (`=PRESERVE`) works. A request-versus-
# measurement comparison catches that class; presence cannot. It also catches
# the case that made A2 a decision: with a `.spiceinit` forcing `fold`, asking
# for `preserve` yields `fold`, so `preserve` is NOT deliverable in this
# configuration and must not be offered. Cost: three invocations, ~65 ms
# measured on build-ver_50 (one for a binary with no casemode at all).
#
# RULING -- `nocasemode` RECORDS `detected {fold}`, and it is the one place this
# code records a mode it did not watch a run deliver. A1's consequence clause is
# explicit: "No case support => pre-fill `fold` and offer nothing else", and item
# 6's model expresses "offer exactly fold" as `detected {fold}` (spec 4, row 1);
# recording {} instead would land on spec 4 row 3 ("measured, delivers nothing")
# and offer the user NOTHING, which contradicts A1 for the ordinary
# `apt install` binary. This is not B2b's "absence": B2b is about having no
# ANSWER, and here the binary answered -- it named `curcasemode` as a variable it
# does not have. The `fold` half is measured, twice: PLAN F1/F5 recorded
# ngspice-46 folding for all four flag values, and this batch re-measured
# /usr/local/bin/ngspice accepting and ignoring `-D casemode=preserve`
# (2026-08-17). Both halves of the answer are required before this fires.
#
# RULING -- a `timeout` leg NEVER contributes a mode, AND A TIMED-OUT LEG
# INVALIDATES THE WHOLE MEASUREMENT. A process we had to kill did not complete a
# measurement, and the conservative outcome (nothing recorded, `probed` stays
# empty, the row keeps item 6's unprobed `selectable` of `fold` alone) is
# byte-identical to today's behaviour.
# The second half is the one that was wrong at first and is the sharper case: if
# ONE leg stalls (a loaded box, an NFS mount, a licence wait) and the other two
# answer, recording the survivors PERMANENTLY NARROWS the row -- and when the
# stalled leg is `fold`, the row ends up claiming it cannot deliver `fold`, the
# global default and the one request no binary can silently fail. That is worse
# than never having probed, because an unprobed row still answers `fold` and a
# recorded one is not stale, so nothing ever re-probes it. So a partial
# measurement is `partial`, is NOT recorded, and `detected` in the returned dict
# is a display value only. A probe that times out is a DEFECT SIGNAL item 13 must
# show, not something to paper over: `status`, `timedout` and `legs` carry it.
# The one exception is `nocasemode`, which is a definitive answer about the
# binary's own variable namespace rather than a per-mode measurement: it settles
# the question by itself and is recorded even if an earlier leg had to be killed.
# ⚠ SIGNATURE AND STORAGE CHANGED AT THE `annotate` MERGE, THE RULINGS ABOVE
# DID NOT. It was `sim_profile_probe_capability {tool idx args}` and it RECORDED
# its answer on a `sim()` profile row, whose staleness nothing invalidated. It
# is now pure -- given a program, its args and its `-n` flag, it measures and
# REPORTS -- and the ASE-L registry's own capability cache holds the answer:
# keyed on the resolved path plus its mtime stamp, and cleared by
# ase::sim_caps_clear on EVERY registry edit (issue 0950). That is a strictly
# better home for it than the field this proc used to write, which went stale
# the moment somebody pointed the row at a different binary.
#
# `recorded` is therefore gone from the returned dict and `complete` replaces
# it: 1 when the measurement finished and its `detected` may be published, 0
# when it did not and the caller must publish NOTHING. Same rule, moved to the
# caller, because storing is no longer this proc's business.
proc sim_probe_capability {exe arglist nospiceinit args} {
  set cwd {}
  set tmo {}
  set madetmp 0
  foreach {o v} $args {
    switch -exact -- $o {
      -cwd     { set cwd $v }
      -timeout { set tmo $v }
      default  { return -code error "sim_probe_capability: unknown option '$o'" }
    }
  }
  set t0 [clock milliseconds]
  if {$cwd eq {}} {
    set cwd [sim_probe_tmpdir]
    if {$cwd ne {}} { set madetmp 1 }
  }
  set legs [dict create]
  set detected {}
  set status unknown
  set answered 0
  set timedout 0
  set ran 0
  # ONE budget for all three legs (see the header): each leg gets what is left.
  set deadline [expr {$t0 + [sim_probe_timeout_ms $tmo]}]
  foreach m {fold preserve distinguish} {
    set left [expr {$deadline - [clock milliseconds]}]
    if {$left <= 0} {
      # the budget is spent; the remaining legs are UNMEASURED, which is the same
      # incompleteness as a kill and is reported the same way
      set timedout 1
      break
    }
    set leg [sim_probe_leg $exe $arglist $m $nospiceinit $cwd $left]
    dict set legs $m $leg
    switch -exact -- [dict get $leg status] {
      error   { set status error ; break }
      timeout { set timedout 1 ; continue }
      ok      {
        incr ran
        if {[dict get $leg nocasemode]} {
          # no casemode feature at all: one leg settles it, the other two would
          # only re-measure the same absence
          set status nocasemode
          set detected fold
          break
        }
        if {[dict get $leg answered]} {
          set answered 1
          if {[dict get $leg mode] eq $m} { lappend detected $m }
        }
      }
    }
  }
  if {$status eq {unknown}} {
    # A KILLED OR UNMEASURED LEG DOMINATES: the measurement is incomplete, and
    # `ok` would say the opposite.
    if {$timedout} {
      set status [expr {$answered ? {partial} : {timeout}}]
    } elseif {$answered} {
      set status ok
    } elseif {$ran} {
      set status unknown
    }
  }
  # RECORD only a COMPLETE measurement. `ok` with an empty `detected` is a real
  # and useful outcome -- spec 4's third row, "measured, delivers nothing we
  # recognise" -- so it is recorded; `partial`, `timeout`, `unknown` and `error`
  # are not, and the row stays "never probed" (B2b), which item 6 answers with
  # `fold` alone. `nocasemode` is recorded even alongside a killed leg: see the
  # ruling above.
  set complete [expr {($status eq {ok} || $status eq {nocasemode}) ? 1 : 0}]
  if {$madetmp} { catch {file delete -force -- $cwd} }
  return [dict create status $status detected $detected complete $complete legs $legs \
              timedout $timedout cwd $cwd ms [expr {[clock milliseconds] - $t0}]]
}

proc load_recent_file {} {
  global USER_CONF_DIR has_x
  # recent files
  set tctx::recentfile {}
  # directories visited through the file dialog File: entry / Recent drop-down;
  # an older recent_files conf without this variable leaves the empty default
  set tctx::recentdirs {}
  if { [file exists $USER_CONF_DIR/recent_files] } {
    # issue 0924: source the conf at GLOBAL scope, not in this proc's frame.
    # Stock xschem -- and every build of ours before 6be62c26 -- writes the list
    # as an unnamespaced `set recentfile {...}`. Sourced inside a proc that name
    # is a throwaway LOCAL: the list was read, dropped on the floor and never
    # seen again, so File > Open Recent came up empty with no error anywhere.
    # At #0 the same line lands in ::recentfile, where the legacy arm below
    # picks it up. The qualified names (tctx::*, ::c_toolbar::c_t_*) are
    # unaffected by the scope change.
    # Clear the legacy global FIRST, so the adoption arm below can only ever
    # pick up something THIS conf just set -- never a leftover from an earlier
    # load or from an unrelated rc.
    unset -nocomplain ::recentfile
    if {[catch { uplevel #0 [list source $USER_CONF_DIR/recent_files] } err] } {
      puts "Problems opening recent_files: $err"
      if {[info exists has_x]} {
        tk_messageBox -message  "Problems opening recent_files: $err" \
            -icon warning -parent . -type ok
      }
    }
    # issue 0924: a conf last written by a stock/older xschem that shares this
    # ~/.xschem (an installed /usr/local/bin/xschem is the measured case) carries
    # only the legacy name. Adopt it, then drop the global so nothing else can
    # read a stale copy of it. tctx::recentdirs has no legacy counterpart and is
    # simply absent from such a file.
    # `llength` is the list-validity test: a hand-edited or truncated conf can
    # leave an unbalanced brace here, and the 0839 filter below is an unguarded
    # `lsearch` that would raise on one.
    if {$tctx::recentfile eq {} && [info exists ::recentfile] &&
        ![catch {llength $::recentfile}]} {
      set tctx::recentfile $::recentfile
    }
    unset -nocomplain ::recentfile
    # issue 0839: an already-poisoned conf file is on disk in the wild -- the
    # empty-filename guard in update_recent_file stops NEW ones but cannot
    # remove one already written. Filter on the way in, so the bad entry
    # disappears at the next write instead of needing the user to hand-edit
    # ~/.xschem/recent_files.
    set tctx::recentfile [lsearch -all -inline -not -exact $tctx::recentfile {}]
    if {[info exists tctx::recentdirs]} {
      set tctx::recentdirs [lsearch -all -inline -not -exact $tctx::recentdirs {}]
    }
    foreach i [info vars c_toolbar::c_t_*] {
      if {[set ${i}(w)] != $c_toolbar::c_t(w) ||
          [set ${i}(n)] != $c_toolbar::c_t(n)} {
         array unset $i
      }
    }
    set hash $c_toolbar::c_t(hash)
    if { [info exists c_toolbar::c_t_$hash]} {
        array set c_toolbar::c_t [array get c_toolbar::c_t_$hash]
    }
  }
}

proc update_recent_file {f {topwin {} } } {
  global has_x update_recent_files
  # the recent-views list belongs to the user: no-op in gated (test/automation) sessions
  if {[info exists update_recent_files] && !$update_recent_files} return
  # issue 0839: NEVER record an empty filename. Every caller in scheduler.c and
  # actions.c hands us whatever `f` it ended up with, and the load path guards
  # `f[0]` for the open-probe and the already-open check but NOT for this write.
  # So one `xschem load {}` (which is what a poisoned recent list makes
  # Ctrl+Shift+O do) used to append {} here and write_recent_file PERSISTED it --
  # the bug installed itself into $USER_CONF_DIR/recent_files and survived every
  # relaunch. This is the guard that breaks the loop; get_lastopened's is the one
  # that makes an already-poisoned file inert.
  if {$f eq {}} return
  # puts "update recent file, f=$f, topwin=$topwin"
  set old $tctx::recentfile
  set tctx::recentfile {}
  lappend tctx::recentfile $f
  foreach i $old {
    if {[abs_sym_path $i] ne [abs_sym_path $f]} {
      lappend tctx::recentfile [abs_sym_path $i]
    }
  }
  # tcl8.4 errors if using lreplace past the last element
  if { [llength $tctx::recentfile] > 10  } {
    set tctx::recentfile [lreplace $tctx::recentfile 10 end]
  }
  write_recent_file
  if { [info exists has_x] } {setup_recent_menu $topwin}
}

# remember a directory visited through the file dialog File: entry or its
# Recent drop-down (most recent first, deduped, capped like tctx::recentfile,
# persisted in the same recent_files conf file)
proc update_recent_dir {d} {
  global update_recent_files
  # the recent-views list belongs to the user: no-op in gated (test/automation) sessions
  if {[info exists update_recent_files] && !$update_recent_files} return
  set d [file normalize $d]
  if { ![info exists tctx::recentdirs] } { set tctx::recentdirs {} }
  set old $tctx::recentdirs
  set tctx::recentdirs [list $d]
  foreach i $old {
    if {$i ne $d} { lappend tctx::recentdirs $i }
  }
  # tcl8.4 errors if using lreplace past the last element
  if { [llength $tctx::recentdirs] > 10 } {
    set tctx::recentdirs [lreplace $tctx::recentdirs 10 end]
  }
  write_recent_file
}

proc write_recent_file {} {
  global USER_CONF_DIR update_recent_files

  # final safety: never rewrite the USER's recent_files from a gated (test/automation)
  # session -- this also covers the c_toolbar recent-components writer (c_t arrays)
  if {[info exists update_recent_files] && !$update_recent_files} return
  # puts "write recent file tctx::recentfile=$tctx::recentfile"
  set a [catch {open $USER_CONF_DIR/recent_files w} fd]
  if { $a } {
    puts "write_recent_file: error opening $USER_CONF_DIR/recent_files: $fd"
    return
  }
  # issue 0924: write the pre-6be62c26 unnamespaced name FIRST, then the
  # namespaced one. A stock xschem sharing this ~/.xschem cannot read the tctx::
  # line, so without the legacy line it starts from an empty list and rewrites
  # the whole file with just the one schematic it opened -- the user's ten
  # entries are gone from disk, and load_recent_file above then reads back an
  # empty menu. Order matters because the conf is SOURCED: a reader whose Tcl
  # has no tctx namespace raises on the namespaced line and abandons the rest of
  # the file, so the line it CAN read has to come before the one it cannot.
  # (The 3.4.6 build measured here does have the namespace and reads either
  # order; the ordering is for the builds that do not.)
  puts $fd "set recentfile {$tctx::recentfile}"
  puts $fd "set tctx::recentfile {$tctx::recentfile}"
  if { [info exists tctx::recentdirs] } {
    puts $fd "set tctx::recentdirs {$tctx::recentdirs}"
  }

  if {[info exists c_toolbar::c_t]} {
    set hash $c_toolbar::c_t(hash)
    set c_toolbar::c_t(time) [clock seconds]
    array set c_toolbar::c_t_$hash [array get c_toolbar::c_t]
    foreach i [info vars c_toolbar::c_t_*] {
      ## old (~3 months) recent components will expire
      if { [info exists [subst $i](time)]} {
        if { [clock seconds] -  [set [subst $i](time)] < 7500000} {
          puts $fd "array set $i {[array get $i]}"
        }
        # puts "Age: [expr {[clock seconds] -  [set [subst $i](time)]}]"
      }
    }
  }
  close $fd
}

proc setup_recent_menu { { topwin {} } } {
  $topwin.menubar.file.recent delete 0 9
  set i 0
  if { [info exists tctx::recentfile] } {
    foreach i $tctx::recentfile {
      $topwin.menubar.file.recent add command \
        -command "by_hand {xschem load -gui -readonly {$i}}" \
        -label [file tail $i]
    }
  }
}



## ngspice:: raw file access functions
namespace eval ngspice {
  # Create a variable inside the namespace
  variable ngspice_data
  variable op_point_read
}

# ONE LOOKUP AUTHORITY -- casemode item 5b, DECISIONS.md D3,
# doc/claude/specs/raw_case_mode.md section 13.
#
# Every proc below used to run its own private copy of get_raw_index()'s ladder:
# its own `string tolower` on the query, and (in get_voltage / get_diff_voltage)
# its own hand-rolled `v(...)` fallback rung. Two authorities, in two languages,
# in two files -- so every case rule this batch decided would have applied to one
# of them and not the other, forever. They are DELETED, not ported.
#
# What replaces them is nothing at all: `ngspice::ngspice_data` is now a
# read-traced lazy view whose trace calls get_raw_index_in() (src/save.c), so a
# plain indexed read of the array IS the authority call, with all four rungs --
# exact, case-folded alias, `v()` wrap, the `i(v.x` rewrite -- and with D2's
# no-alias-on-collision rule and `distinguish`'s suppression of the folded rung
# already applied.
#
# THE QUERY THEREFORE CARRIES THE SCHEMATIC'S OWN SPELLING. A net drawn `EN`
# asks for `EN`; under `distinguish` that exact-matches `v(EN)` and under
# `fold` it falls through to `v(en)`. The mode does not appear in this code, and
# must not be reintroduced here: if you find yourself writing `if {$casemode ...`
# in a backannotation proc, the design has gone wrong.
#
# Returns the value, or `?` -- which is what the schematic overlay prints for
# "no measurement", and cannot collide with a real value (always a `%.*g` of a
# double). The array is UNSET, not empty, when no database has published, and it
# has no element for a name the ladder cannot resolve; both arrive here as the
# same `catch` failure and the same `?`.
#
# ONE FALLBACK, FOR THE ONE ROAD WHERE THERE IS NO AUTHORITY TO REACH.
# `ngspice::read_raw_dataset` (src/ngspice_backannotate.tcl) is a THIRD publisher of
# this array, pure Tcl, reached through `upvar ::ngspice::ngspice_data arr`. It never
# builds a `Raw`, so it cannot be an authority and is not made one; its
# `unset -nocomplain` disarms the C view and it then owns the array outright, with
# keys folded by its own `string tolower` (`v(midnode)`). On THAT road the deletions
# above left the overlay unable to read anything at all -- every node, lowercase
# included, answered `?` where HEAD answered a number. Found in review, fixed here.
#
# THE GATE IS WHAT KEEPS THIS FROM BEING A SECOND AUTHORITY: it runs only when
# `xschem raw view_armed` says no C view owns the array, so while the authority IS
# reachable not one of these probes happens and every rule the batch decided still
# comes from `get_raw_index_in()` alone. Without the gate the folded probe would
# resolve `En` to `v(en)`'s value under `distinguish`, which is exactly what D2 and
# `CS106i` forbid. The rungs mirror the C ladder's 1-3 deliberately: an authority
# that does not exist for this publisher cannot be shared with it.
proc ngspice::lookup {name} {
  if { ![catch {set ::ngspice::ngspice_data($name)} res] } { return $res }
  if { [catch {xschem raw view_armed} armed] || $armed } { return {?} }
  set lc [string tolower $name]
  foreach k [list v($name) $lc v($lc)] {
    if { ![catch {set ::ngspice::ngspice_data($k)} res] } { return $res }
  }
  return {?}
}

proc ngspice::get_current {n} {
  set raw_level [xschem get raw_level]
  set path [string range [xschem get sch_path] 1 end]
  # skip hierarchy components above the level where raw file has been loaded.
  # node path names to look up in raw file begin from there.
  if { [xschem get currsch] < $raw_level} { return {}}
  set skip 0
  while { $skip < $raw_level } {
    regsub {^[^.]*\.} $path {} path
    incr skip
  }
  # NO `string tolower $n` any more (casemode item 5b): the device name keeps
  # the spelling the schematic gave it and the one authority resolves it.
  set prefix $n
  # if xm1.rd is given get prefix (r) by removing path components (xm1.)
  regsub {.*\.} $prefix {} prefix
  set prefix [string range $prefix 0 0]
  # puts "ngspice::get_current: path=$path n=$n prefix=$prefix"
  set n $path$n
  set currname i
  # THE THREE CLASSIFICATIONS BELOW ARE NOW CASE-BLIND, and that is not a new
  # rule -- it is the same one item 4 applied to the Ctrl-K senders. They are
  # asking "is this device a voltage source / a diode / a BJT terminal", which
  # is a question about the device, not about its capitalisation. They only ever
  # worked because the deleted fold had lowercased the token first, so leaving
  # them alone would make a schematic device named `Vs` build `i(@V.x1.Vs)`
  # instead of `i(V.x1.Vs)` -- a name no simulator writes in any mode.
  if { ![sim_is_xyce] } { ;# ngspice
    if {$path ne {} } {
      set n $prefix.$n
    }
    if { ![regexp -nocase {^[ve]$} $prefix] } {
      set n @$n
    }
    set n i($n)
  } else { ;# xyce
    if { [regexp -nocase {\[i[bcedgsb]\]$} $n] } {
      regexp -nocase {\[(i[bcesdgb])\]$} $n curr1 currname
      if { [string equal -nocase $prefix {d}] } {set currname i}
      regsub -nocase {\[(i[bcesdgb])\]$} $n {} n
    }
    regsub -nocase {\[i\]} $n {} n
    set n $currname\($n\)
  }
  # puts "ngspice::get_current --> $n"
  return [ngspice::lookup $n]
}

proc ngspice::get_diff_voltage {n m} {
  set raw_level [xschem get raw_level]
  set path [string range [xschem get sch_path] 1 end]
  if { [xschem get currsch] < $raw_level} { return {}}
  # skip hierarchy components above the level where raw file has been loaded.
  # node path names to look up in raw file begin from there.
  set skip 0
  while { $skip < $raw_level } {
    regsub {^[^.]*\.} $path {} path
    incr skip
  }
  # The `string tolower` AND the hand-rolled `v(...)` rung are both deleted
  # (casemode item 5b): rung 3 of the one ladder is that same `v()` wrap, so
  # nothing is lost, and the query now carries the schematic's own spelling.
  #
  # AND THIS PROC NEVER RETURNED A DIFFERENCE. `res` was assigned in exactly one
  # place -- the failure branch -- so on the SUCCESS path it was read unset and
  # the proc raised `can't read "res": no such variable`, aborting whatever was
  # evaluating it. Nothing in the tree calls it (the shipped
  # `@spice_get_diff_voltage` floater is token.c's own C implementation, which
  # does subtract), which is why a proc that could never work shipped. Fixed
  # here rather than left standing, because the two dead rungs being deleted are
  # the same four lines the bug lives in.
  set resn [ngspice::lookup $path$n]
  set resm [ngspice::lookup $path$m]
  if { $resn eq {?} || $resm eq {?} } { return {?} }
  return [expr {$resn - $resm}]
}


proc ngspice::get_voltage {n} {
  set raw_level [xschem get raw_level]
  set path [string range [xschem get sch_path] 1 end]
  if { [xschem get currsch] < $raw_level} { return {}}
  # skip hierarchy components above the level where raw file has been loaded.
  # node path names to look up in raw file begin from there.
  set skip 0
  while { $skip < $raw_level } {
    regsub {^[^.]*\.} $path {} path
    incr skip
  }
  # casemode item 5b: no fold, and no second `v(...)` probe -- that IS rung 3 of
  # the one ladder, reached through the array's read trace.
  # puts "ngspice::get_voltage: path=$path n=$n"
  return [ngspice::lookup $path$n]
}

proc update_schematic_header {} {
  set tctx::retval [xschem get header_text]
  text_line {Header/License text:} 0 header
  if { $tctx::rcode ne {}} {
    xschem set header_text $tctx::retval
  }
}

proc ngspice::get_node {n} {
  set raw_level [xschem get raw_level]
  set path [string range [xschem get sch_path] 1 end]
  if { [xschem get currsch] < $raw_level} { return {}}
  # skip hierarchy components above the level where raw file has been loaded.
  # node path names to look up in raw file begin from there.
  set skip 0
  while { $skip < $raw_level } {
    regsub {^[^.]*\.} $path {} path
    incr skip
  }
  # casemode item 5b: the fold is deleted here too. This is the FOURTH proc --
  # D3 names three; `get_node` is the one the shipped ngspice_get_value.sym and
  # device_param_probe.sym symbols actually call, so leaving it folded would
  # have left the most-used road on the old authority.
  # n may contain $path, so substitute its value
  set n [ subst -nocommand $n ]
  return [ngspice::lookup $n]
}

## end ngspice:: functions

# test if currently set simulator is ngspice
proc sim_is_ngspice {} {
  global sim netlist_type

  set_sim_defaults

  if {$netlist_type eq {spice} && [info exists sim(spice,default)] } {
    set idx $sim(spice,default)
    if { [regexp {ngspice} $sim(spice,$idx,cmd)] } {
      return 1
    }
  }
  return 0
}

# test if currently set simulator is Xyce
proc sim_is_Xyce {} {
  return [sim_is_xyce]
}

proc sim_is_xyce {} {
  global sim netlist_type

  set_sim_defaults

  if {$netlist_type eq {spice} && [info exists sim(spice,default)] } {
    set idx $sim(spice,default)
    if { [regexp {[xX]yce} $sim(spice,$idx,cmd)] } {
      return 1
    }
  }
  return 0
}

proc sim_is_vacask {} {
  global sim netlist_type

  set_sim_defaults

  if {$netlist_type eq {spectre} && [info exists sim(spectre,default)] } {
    set idx $sim(spectre,default)
    if { [regexp {vacask} $sim(spectre,$idx,cmd)] } {
      return 1
    }
  }
  return 0
}

# tests if file f exists. One level of global scope 'subst' is done on f
# to expand global variables / commands catching errors.
# example:
#    % set b {$env(HOME)/.bashrc}
#    $env(HOME)/.bashrc
#    % file_exists $b
#    1
#    %
#    %
#    % set b {$env(HOMExx)/.bashrc}
#    $env(HOMExx)/.bashrc
#    % file_exists $b
#    0
#    %
proc file_exists {f} {
  set ret 0
  set r [catch "uplevel #0 {subst $f}" res]
  if {$r == 0} {
    if {[file exists $res]} { set ret 1}
  }
  return $ret
}

# wrapper to "xschem list_tokens" comand to handle non list results
# usually as a result of malformed input strings
proc list_tokens {s} {
  set res [xschem list_tokens $s 0]


  if { [info tclversion] > 8.4 } {
    if { [string is list $res]} {
      return $res
    } else {
      return [split $res]
    }
  } else {
    if {![catch {llength $res}]} {
      return $res
    } else {
      return [split $res]
    }
  }
}

# generates a proper list, trimming multiple separators
proc tolist {s} {
  set s [string trim $s]
  regsub -all {[\t\n ]+} $s { } s


  if { [info tclversion] > 8.4 } {
    if { [string is list $s]} {
      return $s
    } else {
      return [split $s]
    }
  } else {
    if {![catch {llength $s}]} {
      return $s
    } else {
      return [split $s]
    }
  }
}

# where:
#   begin: remove $needle if it is at the beginning of $haystack
#   end  : remove $needle if it is at the end of $haystack
#   any  : remove first found $needle anywhere inside $haystack
proc substring_remove {needle haystack {where {begin}}} {
  if {$where eq {begin}} {
    set needle_length [string length $needle]
    if {[string compare -length $needle_length $needle $haystack] == 0} {
     return [string range $haystack $needle_length end]
    }
    return $haystack
  } elseif {$where eq {end}} {
    set needle_length [string length $needle]
    set pos [expr {[string length $haystack] -$needle_length}]
    set haystack_end [string range $haystack $pos end]
    if {[string compare $needle $haystack_end] == 0} {
      incr pos -1
      return [string range $haystack 0 $pos]
    }
    return $haystack
  } elseif {$where eq {any}} {
    set needle_length [string length $needle]
    set pos [string first $needle $haystack]
    if {$pos >= 0} {
      set before [expr {$pos - 1}]
      set after [expr {$pos + $needle_length}]
      return [string range $haystack 0 $before][string range $haystack $after end]
    }
    return $haystack
  }
}


# Initialize the tcl sim array variable (if not already set)
# setting up simulator / wave viewer commands
proc set_sim_defaults {{reset {}}} {
  global sim terminal USER_CONF_DIR has_x bespice_listen_port env OS
  # (A "did this call rebuild the array?" flag used to be computed here and used
  # to gate the item-6 profile normalization at the end of this proc. It was
  # wrong -- an rc that APPENDS a row to an already-built array rebuilds nothing
  # and still needs the walk -- and the gate is now a row-count memo instead;
  # see sim_profile_normalize / sim_profile_normalize_if_changed.)
  if {$reset eq {reset} } { file delete ${USER_CONF_DIR}/simrc }
  if { $reset eq {} } {
    set failure 0
    if { [info exists has_x] && [winfo exists .sim] } {
      foreach tool $sim(tool_list) {
        for {set i 0} {$i < $sim($tool,n)} { incr i} {
          set sim($tool,$i,cmd) [.sim.topf.f.scrl.center.$tool.r.$i.cmd get 1.0 {end - 1 chars}]
        }
      }
    }
    if { ![info exists sim] } {
      if { [file exists ${USER_CONF_DIR}/simrc] } {
        # get conf from simrc
        if { [catch {source ${USER_CONF_DIR}/simrc} err]} {
          puts "Problems opening simrc file: $err"
          if {[info exists has_x]} {
            tk_messageBox -message  "Problems opening simrc file: $err" -icon warning \
               -parent [xschem get topwindow] -type ok
          }
          set failure 1
        }
      }
    }
  }
  if {( $reset eq {reset} ) || ![info exists sim] || $failure} {
    if {[info exists sim]} {unset sim}
    # no simrc, set a reasonable default
    set sim(tool_list) {spice spicewave spectre verilog verilogwave vhdl vhdlwave}
    if {$OS == "Windows"} {
      set_ne sim(spice,0,cmd) {ngspice -i "$N" -a}
    } else {
      set_ne sim(spice,0,cmd) {$terminal -e {ngspice -i "$N" -a || sh}}
    }
    # can not use set_ne as variables bound to entry widgets always exist if widget exists
    set sim(spice,0,name) {Ngspice interactive}
    set_ne sim(spice,0,fg) 0
    set_ne sim(spice,0,st) 0


    set_ne sim(spice,1,cmd) {ngspice "$N" -a}
    set sim(spice,1,name) {Ngspice Control mode}
    set_ne sim(spice,1,fg) 0
    set_ne sim(spice,1,st) 1


    set_ne sim(spice,2,cmd) {ngspice -b -r "$n.raw" "$N"}
    set sim(spice,2,name) {Ngspice batch}
    set_ne sim(spice,2,fg) 0
    set_ne sim(spice,2,st) 1

    set_ne sim(spice,3,cmd) {Xyce "$N"}
    set sim(spice,3,name) {Xyce batch}
    set_ne sim(spice,3,fg) 0
    set_ne sim(spice,3,st) 1

    set_ne sim(spice,4,cmd) {mpirun /path/to/parallel/Xyce "$N"}
    set sim(spice,4,name) {Xyce parallel batch}
    set_ne sim(spice,4,fg) 0
    set_ne sim(spice,4,st) 1

    # number of configured spice simulators, and default one
    set_ne sim(spice,n) 5
    set_ne sim(spice,default) 0

    ### spice wave view
    set_ne sim(spicewave,0,cmd) {gaw "$n.raw" }
    set sim(spicewave,0,name) {Gaw viewer}
    set_ne sim(spicewave,0,fg) 0
    set_ne sim(spicewave,0,st) 0

    set_ne sim(spicewave,1,cmd) {$terminal -e ngspice}
    set sim(spicewave,1,name) {Ngspice Viewer}
    set_ne sim(spicewave,1,fg) 0
    set_ne sim(spicewave,1,st) 0

    set_ne sim(spicewave,2,cmd) {rawtovcd -v 1.5 "$n.raw" > "$n.vcd" && gtkwave "$n.vcd" "$n.sav" 2>/dev/null}
    set sim(spicewave,2,name) {Rawtovcd}
    set_ne sim(spicewave,2,fg) 0
    set_ne sim(spicewave,2,st) 0

    # A server communicating with bespice wave was set up in the function setup_tcp_bespice().
    # This server is listening on port $bespice_listen_port.
    set_ne sim(spicewave,3,cmd) {$env(HOME)/analog_flavor_eval/bin/bspwave --socket localhost $bespice_listen_port}
    set sim(spicewave,3,name) {Bespice wave}
    set_ne sim(spicewave,3,fg) 0
    set_ne sim(spicewave,3,st) 0
    # number of configured spice wave viewers, and default one
    set_ne sim(spicewave,n) 4
    set_ne sim(spicewave,default) 0

    ### spectre (vacask simulator)
    set_ne sim(spectre,0,cmd) {vacask "$N"}
    set sim(spectre,0,name) {Vacask}
    set_ne sim(spectre,0,fg) 0
    set_ne sim(spectre,0,st) 1

    # number of configured spectre simulators, and default one
    set_ne sim(spectre,n) 1
    set_ne sim(spectre,default) 0

    ### icarus verilog
    set_ne sim(verilog,0,cmd) {sh -c "iverilog -o .verilog_object -g2012 '$N' && vvp .verilog_object"}
    set sim(verilog,0,name) {Icarus verilog}
    set_ne sim(verilog,0,fg) 0
    set_ne sim(verilog,0,st) 1

    ### verilator
    set_ne sim(verilog,1,cmd) {sh -c "verilator -Wno-fatal --binary --timing --cc --Mdir obj_$s -o $s '$N' --trace \
                                     && ./obj_$s/$s"}
    set sim(verilog,1,name) {Verilator}
    set_ne sim(verilog,1,fg) 0
    set_ne sim(verilog,1,st) 1

    # number of configured verilog simulators, and default one
    set_ne sim(verilog,n) 2
    set_ne sim(verilog,default) 0

    ### verilog wave view
    set_ne sim(verilogwave,0,cmd) {gtkwave dumpfile.vcd "$N.sav" 2>/dev/null}
    set sim(verilogwave,0,name) {Gtkwave}
    set_ne sim(verilogwave,0,fg) 0
    set_ne sim(verilogwave,0,st) 0
    # number of configured verilog wave viewers, and default one
    set_ne sim(verilogwave,n) 1
    set_ne sim(verilogwave,default) 0

    ### vhdl
    set_ne sim(vhdl,0,cmd) {ghdl -c --ieee=synopsys -fexplicit "$N" -r "$s" "--wave=$n.ghw"}
    set sim(vhdl,0,name) {Ghdl}
    set_ne sim(vhdl,0,fg) 0
    set_ne sim(vhdl,0,st) 1
    # number of configured vhdl simulators, and default one
    set_ne sim(vhdl,n) 1
    set_ne sim(vhdl,default) 0

    ### vhdl wave view
    set_ne sim(vhdlwave,0,cmd) {gtkwave "$n.ghw" "$N.sav" 2>/dev/null}
    set sim(vhdlwave,0,name) {Gtkwave}
    set_ne sim(vhdlwave,0,fg) 0
    set_ne sim(vhdlwave,0,st) 0
    # number of configured vhdl wave viewers, and default one
    set_ne sim(vhdlwave,n) 1
    set_ne sim(vhdlwave,default) 0
  }
}

# =========================================================================
# THE SIMULATOR DIALOG (`Simulation > Configure simulators and tools`)
# =========================================================================
#
# What this dialog edits is the stock `sim()` array: per tool, N rows of
# name / default-radio / free-form `cmd` / Fg / Status. The widget PATHS on that
# line are load-bearing -- `.sim.topf.f.scrl.center.<tool>.r.<i>.cmd` is read by
# `set_sim_defaults` and by test_ase_dialogs G13.
#
# ⚠ `fluid-editing`'s casemode item 13 grew a SECOND line on every row -- Exe /
# Args / Case / -n / Test / status -- and it is gone at the `annotate` merge
# along with the `sim()` profile fields it edited. Those fields are properties
# of the ASE-L simulator registry entry now, and ASE-L's Setup > Simulators… is
# their one door. See the tombstone above simconf_read_cmds.
#
# WHEN DOES A WIDGET COMMIT TO `sim()`? THIS IS THE SHARPEST QUESTION ABOUT THIS
# DIALOG, because the answer it shipped with was "at unpredictable moments, and
# Cancel could not take it back". MEASURED TWICE (casemode items 9 and 11, and
# pinned by test_ase_dialogs G13): `::set_sim_defaults` IS NOT A READ -- with
# `.sim` open, its first loop slurps every `...r.$i.cmd` text widget back into
# `sim($tool,$i,cmd)`, so any code that merely ASKED a question about the
# simulator configuration committed the user's half-typed edits.
#
# ⚠ THE TWO ASKERS THAT CAUSED IT ARE BOTH GONE, and not by being careful. Items
# 9 and 11 fixed themselves by asking read-only (`init 0`); the questions they
# were asking were "what case mode does this session request", and those now go
# to the registry, which has no lazy init and no side effect. Nothing outside
# this file asks `sim()` a question any more.
#
# WHAT STILL PROTECTS THE USER'S EDITS, and it is `fluid-editing`'s work, kept:
# CANCEL RESTORES THE WHOLE ARRAY to the snapshot taken when the dialog opened.
# The stock widgets bind `-textvariable`/`-variable` straight to
# `sim($tool,$i,name)`, `,fg)`, `,st)` and `sim($tool,default)`, so those have
# ALWAYS been written the instant a key is pressed and Cancel had never taken
# them back; and any code anywhere may still slurp the `cmd` widgets. A
# per-field discipline cannot fix somebody else's write, and a snapshot does:
# Cancel means "the configuration is what it was when this window opened".
# THE ORDER MATTERS -- the window is destroyed FIRST, because Tk re-creates a
# `-textvariable` element the moment it is unset and an `array unset sim` under
# a live widget would put the widget's own string straight back.
#
# BUILDING THIS DIALOG STARTS NO PROCESS. It never did except through item 13's
# Test button and its armed auto-probe on Add, and both went with the profile
# line; the registry's capability probe is deliberate and lives elsewhere.

# The row frame's widget path. Hard-coded the same way `set_sim_defaults`
# hard-codes it (and test_ase_dialogs G13 with it): the scroll frame `sframe`
# builds is always `.sim.topf.f.scrl`.
proc simconf_rowpath {tool i} { return .sim.topf.f.scrl.center.$tool.r.$i }

# Tk present at all? xschem runs --nogui, where `winfo` does not exist; every
# proc here must be callable in that mode so the model half of this item is
# testable without a display.
proc simconf_have_tk {} {
  return [expr {[info exists ::has_x] && [llength [info commands winfo]] > 0}]
}
proc simconf_dialog_open {} {
  if {![simconf_have_tk]} { return 0 }
  return [expr {[winfo exists .sim] ? 1 : 0}]
}

# --- THE ITEM-13 PROFILE LINE WAS HERE AND IS GONE ---------------------------
#
# `fluid-editing`'s casemode batch item 13 gave every simulator row a second
# line -- Exe / Args / Case / -n / Test / status -- staged in
# `::simconf_ui(<tool>,<i>,<field>)` and committed into the `sim()` profile
# fields on Accept. Twenty procs served it: simconf_stage_fields / _stage_row /
# _stage_all / _stage_clear / _commit_row / _commit_all, simconf_mode_floor /
# _mode_floor_label / _mode_menu_items / _mode_label / _mode_pick /
# _mode_refresh, simconf_status_line / _probe_note / _do_probe / _test_row /
# _row_register / _register_armed / _report_errors, and
# simconf_build_profile_row.
#
# ALL OF IT GOES WITH THE STORE IT EDITED (the `annotate` merge). Those fields
# now live on the ASE-L simulator registry entry, which has its own front door
# -- ASE-L, Setup > Simulators… -- with CRUD, validation, a capability probe and
# a saved list that survives a restart.
#
# ⚠ THE PROMISE ABOVE WAS NOT KEPT FOR TEN MONTHS, AND ISSUE 1371 IS WHAT IT
# COST. The store moved and the door was never built: `ase::ui::simdlg_editor`
# offered Name and Program only, so the case mode could be set solely by hand
# editing the saved list -- and pressing Edit… on an entry that had been hand
# edited erased it again. A user whose build was measured `fold preserve
# distinguish` got `v(vbg)` instead of `v(VBG)` on every run and had nothing to
# read that explained why. The Case and -n rows exist in that dialog now. The
# Help text below said otherwise until the same fix; do not re-point either of
# them at this window. Two dialogs editing two records that
# describe one machine is worse than one dialog, however good each was: it is
# the shape in which a user's case mode can end up describing a binary they are
# no longer running.
#
# WHAT THIS DIALOG IS AGAIN, AND ALWAYS WAS: stock xschem's `sim()` editor --
# the per-tool `cmd` strings, names, Fg and Status flags, and which row is the
# default. That is not ASE-L's registry and it is not going anywhere; only the
# profile line built on top of it is.
#
# The snapshot/Cancel machinery below (simconf_snapshot_take / _file_restore /
# _snapshot_restore, simconf_read_cmds) is `fluid-editing`'s too and STAYS: it
# is about this dialog's Cancel actually cancelling, which has nothing to do
# with where a case mode is stored.

proc simconf_read_cmds {} {
  global sim
  if {![simconf_dialog_open]} { return 0 }
  set n 0
  foreach tool $sim(tool_list) {
    for {set i 0} {$i < $sim($tool,n)} {incr i} {
      set w [simconf_rowpath $tool $i].cmd
      if {[winfo exists $w]} { set sim($tool,$i,cmd) [$w get 1.0 {end - 1 chars}] ; incr n }
    }
  }
  return $n
}

proc simconf_snapshot_take {} {
  global sim USER_CONF_DIR
  set ::simconf_snap [array get sim]
  # THE FILE, TOO, AND THAT IS NOT BELT-AND-BRACES. `Reset to default` calls
  # `set_sim_defaults reset`, which DELETES $USER_CONF_DIR/simrc from disk
  # immediately; restoring only the in-memory array left the session looking
  # recovered while the user's configuration was gone at the next xschem start
  # -- with this dialog's own Help text and spec section 17.11 both promising
  # that Cancel undid it. Measured through the real buttons: simrc exists at
  # open = 1, after Reset = 0, after Cancel = 0.
  set f [file join $USER_CONF_DIR simrc]
  set ::simconf_filesnap [list path $f exists 0 bytes {}]
  if {[file isfile $f]} {
    if {![catch {open $f rb} fd]} {
      set d [read $fd]
      close $fd
      set ::simconf_filesnap [list path $f exists 1 bytes $d]
    }
  }
  return [llength $::simconf_snap]
}

# Put $USER_CONF_DIR/simrc back the way the dialog found it -- and ONLY when it
# has actually moved. Cancel may not write a file nobody asked it to write
# (SDG14b pins that), so this is a no-op unless something inside this dialog
# session changed the file on disk. In practice that is exactly one route:
# `Reset to default`, which writes through immediately.
# Returns 1 when it put something back.
proc simconf_file_restore {} {
  if {![info exists ::simconf_filesnap]} { return 0 }
  set f    [dict get $::simconf_filesnap path]
  set want [dict get $::simconf_filesnap exists]
  set body [dict get $::simconf_filesnap bytes]
  set now [expr {[file isfile $f] ? 1 : 0}]
  set cur {}
  if {$now} {
    if {[catch {open $f rb} fd]} { return 0 }
    set cur [read $fd]
    close $fd
  }
  if {$want == $now && $cur eq $body} { return 0 }
  if {!$want} {
    catch {file delete -force $f}
    return 1
  }
  if {[catch {open $f wb} fd]} { return 0 }
  puts -nonewline $fd $body
  close $fd
  return 1
}

# Put the configuration back exactly as the dialog found it. Refuses while the
# window still exists -- see the header: Tk would resurrect every
# `-textvariable` element from the widget that owns it.
proc simconf_snapshot_restore {} {
  global sim
  if {![info exists ::simconf_snap]} { return 0 }
  if {[simconf_dialog_open]} {
    return -code error {simconf_snapshot_restore: the dialog must be destroyed first}
  }
  array unset sim
  array set sim $::simconf_snap
  unset ::simconf_snap
  return 1
}

# The two Accept buttons. Returns 1 when the dialog closed. An invalid value
# KEEPS THE WINDOW OPEN: a report destroyed together with the window it was
# printed on is not a report.
proc simconf_accept {save} {
  global USER_CONF_DIR
  simconf_read_cmds
  if {$save} { save_sim_defaults ${USER_CONF_DIR}/simrc }
  unset -nocomplain ::simconf_snap
  unset -nocomplain ::simconf_filesnap
  simconf_close
  return 1
}

proc simconf_close {} {
  if {![simconf_have_tk]} { return 0 }
  if {![winfo exists .sim]} { return 0 }
  destroy .sim
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return 1
}

# CANCEL MEANS CANCEL. Window first, then the array, then the file -- see the
# header for why that order is not cosmetic. (There was a fourth step, clearing
# the item-13 staging area; it went with the profile line.)
proc simconf_cancel {} {
  simconf_close
  simconf_snapshot_restore
  simconf_file_restore
  unset -nocomplain ::simconf_filesnap
  return 1
}

# Add a row to a tool and build its widgets. (It used to ARM B3's auto-probe on
# the new row as well -- the one gesture in this dialog that could start a
# process; that went with the profile line, and the registry's own capability
# probe replaces it.)
proc simconf_add_gui {tool} {
  global sim
  set i $sim($tool,n)
  simconf_add $tool
  if {[simconf_dialog_open]} {
    set sf .sim.topf.f.scrl
    simconf_build_row $sf $tool $i
    set e [simconf_rowpath $tool $i].lab
    if {[winfo exists $e]} { focus $e }
    sframeyview .sim.topf
  }
  return $i
}

# One row's widgets: the five stock ones, at the paths they have always had.
# (`fluid-editing` packed a second, profile line underneath; it went with the
# store it edited, so a row is back to one line.)
proc simconf_build_row {sf tool i} {
  global sim simconf_ui
  set bg {#dddddd}
  if {[info exists simconf_ui(bg,$tool)]} { set bg $simconf_ui(bg,$tool) }
  set row ${sf}.center.$tool.r.$i
  frame $row
  pack $row -fill x -expand yes
  entry $row.lab -textvariable sim($tool,$i,name) -width 18 -background $bg -fg black
  entry_replace_selection $row.lab
  radiobutton $row.radio -background $bg -fg black \
     -selectcolor white -variable sim($tool,default) -value $i
  text $row.cmd -undo 1 -width 20 -height 3 -wrap none -background $bg -fg black
  $row.cmd insert 1.0 $sim($tool,$i,cmd)
  checkbutton $row.fg -text Fg -variable sim($tool,$i,fg) \
    -selectcolor white -background $bg -fg black
  checkbutton $row.st -text Status -variable sim($tool,$i,st) \
    -selectcolor white -background $bg -fg black
  pack $row.lab -side left -fill y
  pack $row.radio -side left -fill y
  pack $row.cmd -side left -fill x -expand yes
  pack $row.fg -side left -fill y
  pack $row.st -side left -fill y
  return $row
}

proc simconf_reset {} {
  global sim

  set answer [tk_messageBox -message  "Warning: delete simulation configuration file and reset to default?" \
            -icon warning -parent .sim  -type okcancel]
  if { $answer eq {ok}} {
    set_sim_defaults reset
    # REBUILD, do not patch the `cmd` boxes in place (casemode item 13). A reset
    # changes the ROW COUNT as well as the text -- the old loop walked to the NEW
    # `n` and left any extra row's widgets standing, and it knew nothing about
    # the profile line. The snapshot is KEPT across the rebuild -- BOTH halves of
    # it, the array and the simrc bytes -- so Cancel still undoes the reset
    # itself. `set_sim_defaults reset` unlinks the file immediately, so the array
    # half alone would have restored the session and still lost the user's
    # configuration at the next start.
    simconf 1
  }
}

# `simconf_saveconf` USED TO BE HERE. It was the old `Accept, Save and Close`
# body: slurp every cmd box, then save. Casemode item 13 rewired that button to
# `simconf_accept 1`, which validates the staged profile fields, registers an
# armed Add and refuses to close on a bad value before it saves -- so the old
# proc became a second, DIVERGENT save path with no caller anywhere in the tree
# (grep: definition only). Left standing it was a trap for the next editor, who
# would have wired up a save that skips every guard this item added. Removed
# rather than commented: spec section 17.12.

# `keepsnap` 1 rebuilds the window WITHOUT re-taking Cancel's snapshot -- the
# route simconf_reset uses, so that Cancel can still undo a "Reset to default".
proc simconf {{keepsnap 0}} {
  global sim USER_CONF_DIR simconf_default_geometry simconf_ui

  if {[winfo exists .sim]} {
    destroy .sim
    xschem set semaphore [expr {[xschem get semaphore] -1}]
  }
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  set_sim_defaults
  # CANCEL'S SNAPSHOT (casemode item 13). Taken after set_sim_defaults, so it is
  # the configuration the user is about to see -- and taken for the WHOLE array,
  # because the pre-existing widgets write `name`/`fg`/`st`/`default` straight
  # into it through -textvariable and anybody's `set_sim_defaults` may still
  # slurp the `cmd` boxes.
  if {!$keepsnap} { simconf_snapshot_take }
  toplevel .sim -class Dialog
  wm title .sim {Simulation Configuration}
  wm geometry .sim 1010x520
  # wm transient .sim [xschem get topwindow]
  frame .sim.topf
  set scrollframe [sframe .sim.topf]
  frame ${scrollframe}.center
  frame .sim.bottom
  pack ${scrollframe}.center -fill both -expand yes
  set bg(0) {#dddddd}
  set bg(1) {#aaaaaa}
  set toggle 0
  foreach tool $sim(tool_list) {
    frame ${scrollframe}.center.$tool
    label ${scrollframe}.center.$tool.l -width 12 -text $tool  -background $bg($toggle) -fg black
    frame ${scrollframe}.center.$tool.r
    pack ${scrollframe}.center.$tool -fill both -expand yes
    pack ${scrollframe}.center.$tool.l -fill y -side left
    pack ${scrollframe}.center.$tool.r -fill both -expand yes
    # remembered so simconf_add_gui can build a NEW row in the same colour
    set simconf_ui(bg,$tool) $bg($toggle)
    for {set i 0} { $i < $sim($tool,n)} {incr i} {
      simconf_build_row $scrollframe $tool $i
    }
    incr toggle
    set toggle [expr {$toggle %2}]
  }
  button .sim.bottom.cancel  -text Cancel -command { simconf_cancel }
  button .sim.bottom.help  -text Help -command {
    viewdata {In this dialog box you set the commands xschem uses to launch the
various external tools. The commands go through a tcl 'subst' round
 to do TCL variable and command substitution, so you may use the TCL
'{' and '}' characters for grouping arguments with spaces.
Xschem has 3 main netlisting modes (spice, verilog, vhdl) and for each
netlisting mode some simulators and some viewers can be defined.
The following variables are defined and will get substituted by
XSCHEM before sending commands to the shell:

 - N: complete filename of netlist for current netlisting mode
   (example: /home/schippes/.xschem/simulations/opamp.spice for spice)
   (example: /home/schippes/.xschem/simulations/opamp.v for verilog)
 - n: complete filename of netlist as above but without extension
   (example: /home/schippes/.xschem/simulations/opamp)
 - S: full pathname of schematic being used (example:
      /home/schippes/.xschem/xschem_library/opamp.sch)
 - s: name of schematic being used (example: opamp)
 - d: simulation directory (example: /home/schippes/.xschem/simulations)
 - terminal: terminal to be used for applications that need to be
   executed in terminal (example: $terminal -e ngspice -i "$N" -a)

If for a given tool there are multiple rows then the radiobutton
tells which one will be called by xschem.
Variables should be used with the usual substitution character $: $n, $N, etc.
Foreground (Fg) checkbutton tells xschem to wait for child process to finish.
Status checkbutton tells xschem to report a status dialog (stdout, stderr,
exit status) when process finishes.

If 'Accept, Save and Close' is pressed then changes made in the dialog box
entries will be saved in ~/.xschem/simrc, changes will be persistent.

If 'Accept, no Save and Close' is pressed then the changes are kept in
memory and dialog is closed without writing to a file,
if xschem is restarted changes will be lost.

If no ~/.xschem/simrc is present then a minimal default setup is presented.
To reset to default use the corresponding button or just delete the
~/.xschem/simrc file manually.

WHICH PROGRAM RUNS, AND HOW IT TREATS UPPER CASE

This window does NOT choose the simulator program. That lives in ASE-L,
under Setup > Simulators..., where each entry carries the program, its
extra arguments, the case mode it asks for (fold / preserve / distinguish)
and whether to pass --no-spiceinit. The saved list is
~/.xschem/ase_simulators: it holds every simulator you have registered,
from the dialog or from the CIW, and comes back at the next start.
Which one a test bench runs is not in that list. That is part of the
ASE-L state and is saved with the session.

Cancel restores the whole configuration to what it was when this window
opened: every row and the ~/.xschem/simrc file itself -- so a 'Reset to
default' you change your mind about is put back on disk as well as in
memory. The window manager's close button (X) is Cancel too.
    } ro
  }
  button .sim.bottom.ok  -text {Accept, Save and Close} -command { simconf_accept 1 }
  button .sim.bottom.reset -text {Reset to default} -command {
    simconf_reset
  }
  button .sim.bottom.close -text {Accept, no Save and Close} -command { simconf_accept 0 }
  # THE TITLEBAR X IS CANCEL (casemode item 13's fix round). Before this item
  # every route out of this dialog committed, so pointing WM_DELETE_WINDOW at
  # Accept matched. Once a real Cancel exists, an X that COMMITS is the one way
  # to lose an edit you meant to abandon -- and worse, `simconf_accept` returns
  # without closing when a field is invalid, so the X button went inert exactly
  # when a user most wants out. Cancel always closes and always rolls back.
  wm protocol .sim WM_DELETE_WINDOW { simconf_cancel }
  # ADD, wired up at last (casemode item 13). It used to be a commented-out block
  # that destroyed the dialog, WROTE THE SIMRC and reopened; a row is appended in
  # place now, nothing is saved behind the user's back, and B3's auto-probe is
  # ARMED on that row and on no other.
  menubutton .sim.bottom.add -text {Add row} -relief raised -indicatoron 1 \
     -menu .sim.bottom.add.m
  menu .sim.bottom.add.m -tearoff 0
  foreach tool $sim(tool_list) {
    .sim.bottom.add.m add command -label $tool -command [list simconf_add_gui $tool]
  }
  label .sim.bottom.msg -textvariable simconf_ui(status) -anchor w -fg red
  pack .sim.bottom.cancel -side left -anchor w
  pack .sim.bottom.help -side left
  pack .sim.bottom.add -side left
  pack .sim.bottom.ok -side right -anchor e
  pack .sim.bottom.close -side right
  pack .sim.bottom.reset -side right
  pack .sim.bottom.msg -side left -fill x -expand yes
  pack .sim.topf -fill both -expand yes
  pack .sim.bottom -fill x
  if { [info exists simconf_default_geometry]} {
     wm geometry .sim "${simconf_default_geometry}"
  }

  bind .sim.topf.f <Configure> {sframeyview .sim.topf}
  bind .sim <Configure> {
    set simconf_default_geometry [wm geometry .sim]
  }
  bind .sim <ButtonPress-4> { sframeyview .sim.topf scroll -0.2}
  bind .sim <ButtonPress-5> { sframeyview .sim.topf scroll 0.2}
  sframeyview .sim.topf place
  set maxsize [expr {[winfo height ${scrollframe}] + [winfo height .sim.bottom]}]
  wm maxsize .sim 9999 $maxsize
  # tkwait window .sim
}

proc simconf_add {tool} {
  global sim
  set n $sim($tool,n)
  set sim($tool,$n,cmd) {}
  set sim($tool,$n,name) {}
  set sim($tool,$n,fg) 0
  set sim($tool,$n,st) 0
  incr sim($tool,n)
}


############ cellview
# proc cellview prints symbol bindings (default binding or "schematic" attr in symbol)
# of all symbols used in current and sub schematics.
# the derived_symbols parameter of cellview should be either empty or 'derived_symbols'
proc cellview_setlabels {w symbol derived_symbol} {
  global dark_gui_colorscheme netlist_type
  if {$dark_gui_colorscheme} {
    set instfg orange1
    set symfg SeaGreen1
    set symbg SeaGreen4
    set missingbg IndianRed4
  } else {
    set instfg orange4
    set symfg SeaGreen4
    set symbg SeaGreen1
    set missingbg IndianRed1
  }
  set save_netlist_type [xschem get netlist_type]
  set current [xschem get current_name]
  set sym_spice_sym_def  [xschem getprop symbol $symbol spice_sym_def 2]
  set abs_sch [xschem get_sch_from_sym -1 $symbol]
  set sym_sch [rel_sym_path $abs_sch]
  set default_sch [add_ext $symbol .sch]
  set new_sch [$w get]
  $w configure -fg [option get . foreground {}]
  $w configure -bg [option get . background {}]
  if { $derived_symbol} {
    $w configure -fg $instfg
  } elseif {$sym_spice_sym_def ne {} } {
    $w configure -fg $symfg
  }
  if { $sym_spice_sym_def eq {}} {
    if { ![file exists [abs_sym_path [$w get]]] } {
      $w configure -bg $missingbg
    } elseif {$new_sch ne $default_sch } {
      $w configure -bg $symbg
    }
  }
  puts ===============
  if {$sym_sch ne $new_sch && $sym_spice_sym_def eq {}} {
    puts "Changing schematic attribute in symbol"
    xschem load -keep_symbols -nodraw -noundoreset $symbol
    set oldprop [xschem get schsymbolprop]
    if { $new_sch eq $default_sch } {
      set newprop [xschem subst_tok $oldprop schematic {}] ;# delete schematic attr in symbol
    } else {
      set newprop [xschem subst_tok $oldprop schematic $new_sch]
    }
    xschem set schsymbolprop $newprop
    xschem set_modify 3 ;# set only modified flag to force a save, do not update window/tab titles
    xschem save fast
    # no! cellview_setlabels called from cellview inside a "foreach {i symbol} $syms {...}"
    # xschem remove_symbols ;# purge all symbols to force a reload from disk
    xschem load -keep_symbols -nodraw -noundoreset $current
    set netlist_type $save_netlist_type
    xschem set netlist_type $netlist_type
    xschem netlist -keep_symbols -noalert;# traverse the hierarchy and retain all encountered symbols
    puts "get netlist"
  }
  puts sym_sch=$sym_sch
  puts default_sch=$default_sch
  puts new_sch=$new_sch
  puts symbol=$symbol
}

proc cellview_edit_item {symbol w} {
  global netlist_type
  set save_netlist_type [xschem get netlist_type]
  set sym_spice_sym_def  [xschem getprop symbol $symbol spice_sym_def 2]
  if {[xschem is_generator [$w get]]} {
    set f [$w get]
    regsub {\(.*} $f {} f
    textwindow [abs_sym_path $f]
  } elseif { $sym_spice_sym_def eq {}} {
    by_hand {xschem load_new_window [$w get]}
  } else {
    set current [xschem get current_name]
    set old_sym_def [xschem getprop symbol $symbol spice_sym_def 2]
    set new_sym_def [editdata $sym_spice_sym_def {Symbol spice_sym_def attribute}]
    if {$new_sym_def ne $old_sym_def} {
      xschem load -keep_symbols -nodraw -noundoreset $symbol
      set oldprop [xschem get schsymbolprop]
      set newprop [xschem subst_tok $oldprop spice_sym_def $new_sym_def]
      xschem set schsymbolprop $newprop
      xschem set_modify 3 ;# set only modified flag to force a save, do not update window/tab titles
      xschem save fast
      puts "$symbol: updated spice_sym_def attribute"
      xschem load -keep_symbols -nodraw -noundoreset $current
      set netlist_type $save_netlist_type
      xschem set netlist_type $netlist_type
      xschem reload_symbols ;# update in-memory symbol data
    }
  }
}

proc cellview_edit_sym {w} {
  set sym [$w cget -text]
  set res [catch {xschem symbol_base_name $sym} base_name]
  if {$res == 0} {
    if {$base_name ne {}} {
      set sym $base_name
    }
  }
  by_hand {xschem load_new_window $sym}
}

# derived_symbols: empty or 'derived_symbols'
# upd: never set by caller (used iinternally to update)
proc cellview { {derived_symbols {}} {upd 0}} {
  global nolist_libs dark_gui_colorscheme netlist_type

  set save_netlist_type [xschem get netlist_type]

  if {$dark_gui_colorscheme} {
    set instfg orange1
    set symfg SeaGreen1
    set symbg SeaGreen4
    set missingbg IndianRed4
  } else {
    set instfg orange4
    set symfg SeaGreen4
    set symbg SeaGreen1
    set missingbg IndianRed1
  }
  if {[info tclversion] >= 8.5} {
    set font {TkDefaultFont 10 bold} ;# Monospace
  } else {
    set font fixed
  }

  set netlist_type $save_netlist_type
  xschem set netlist_type $netlist_type
  xschem reload_symbols ;# purge unused symbols
  xschem netlist -keep_symbols -noalert;# traverse the hierarchy and retain all encountered symbols
  if {!$upd} {
    catch {destroy .cv}
    toplevel .cv
    wm geometry .cv 800x200
    update
    raise .cv
    frame .cv.top
    label .cv.top.sym -text {   SYMBOL} -width 30 -bg grey60 -anchor w -padx 4 -font $font
    label .cv.top.sch -text SCHEMATIC -width 45 -bg grey60 -anchor w -padx 4 -font $font
    label .cv.top.pad -text {      } -width 4 -bg grey60 -font $font
    pack .cv.top.sym .cv.top.sch -side left -fill x -expand 1
    pack .cv.top.pad -side left -fill x
    frame .cv.center
    set sf [sframe .cv.center]
  } else {
    set sf .cv.center.f.scrl
  }

  set syms [join [lsort -index 1 [xschem symbols $derived_symbols]]]
  # puts "syms=$syms"
  foreach {i symbol} $syms {
    if { [catch {set base_name [xschem symbol_base_name $symbol]}] } {
      set base_name $symbol
    }
    # puts "i=$i, symbol=$symbol"
    set derived_symbol 0
    if {$base_name ne {}} {
      set derived_symbol 1
    }
    if { [catch {xschem get_sch_from_sym -1 $symbol} abs_sch ]} {
      set abs_sch [abs_sym_path [add_ext $symbol .sch]]
    }
    if {$derived_symbol} {
      set abs_sym [abs_sym_path $base_name]
    } else {
      set abs_sym [abs_sym_path $symbol]
    }
    set skip 0
    foreach j $nolist_libs {
      if {[regexp $j $abs_sym]} {
        set skip 1
        break
      }
    }
    if {$skip} { continue }
    set sym_sch [rel_sym_path $abs_sch]
    if {[catch {xschem getprop symbol $symbol type} type]} {
      puts "error: $symbol not found: $type"
    }
    set type [xschem getprop symbol $symbol type]
    set sym_spice_sym_def [xschem getprop symbol $symbol spice_sym_def 2]
    if {$type eq {subcircuit}} {

      if {!$upd} {
        frame $sf.f$i
        pack $sf.f$i -side top -fill x
        label  $sf.f$i.l -text $symbol -width 30 -anchor w -padx 4 -borderwidth 1 \
          -relief sunken -pady 1 -font $font
        if {$derived_symbol} {
          $sf.f$i.l configure -fg $instfg
        }
        # puts $sf.f$i.s
        entry $sf.f$i.s -width 45 -borderwidth 1 -relief sunken -font $font
        button $sf.f$i.sym -text Sym -padx 4 -borderwidth 1 -pady 0 -font $font \
               -command "cellview_edit_sym $sf.f$i.l"
        button $sf.f$i.sch -text Sch -padx 4 -borderwidth 1 -pady 0 -font $font \
               -command "cellview_edit_item $symbol $sf.f$i.s"
        if {$sym_spice_sym_def eq {}} {
          $sf.f$i.s insert 0 $sym_sch
        } else {
          if {$derived_symbol} {
            $sf.f$i.s insert 0 {defined in instance spice_sym_def}
          } else {
            $sf.f$i.s insert 0 {defined in symbol spice_sym_def}
          }
        }
      }

      if {[xschem is_generator [ $sf.f$i.s get]]} {
        set f [ $sf.f$i.s get]
        regsub {\(.*} $f {} f
      } elseif { $sym_spice_sym_def eq {}} {
        set f [abs_sym_path [$sf.f$i.s get]]
      } else {
        set ff [split $sym_spice_sym_def \n]
        if {[llength $ff] > 5} {
          set ff [lrange $ff 0 4]
          lappend ff ...
        }
        set f [join $ff \n]
      }
      balloon $sf.f$i.s $f

      cellview_setlabels $sf.f$i.s $symbol $derived_symbol
      if {!$upd} {
        pack $sf.f$i.l $sf.f$i.s -side left -fill x -expand 1
        pack $sf.f$i.sch $sf.f$i.sym -side left
      }
    }
  }

  if {$upd} {return}

  frame .cv.bottom
  button .cv.bottom.update -text Update -command "cellview [list $derived_symbols] 1; xschem reload_symbols"
  pack .cv.bottom.update -side left
  label .cv.bottom.status -text {STATUS LINE}
  pack .cv.bottom.status -fill x -expand yes
  pack .cv.top -side top -fill x -expand no
  pack .cv.center -side top -fill both -expand yes
  pack .cv.bottom -side top -fill x -expand no
  sframeyview .cv.center place
  set maxsize [expr {[winfo height ${sf}] + [winfo height .cv.top] + [winfo height .cv.bottom]}]
  wm maxsize .cv 9999 $maxsize
  bind .cv.center.f <Configure> {sframeyview .cv.center}
  bind .cv <ButtonPress-4> { sframeyview .cv.center scroll -0.1}
  bind .cv <ButtonPress-5> { sframeyview .cv.center scroll 0.1}
  bind .cv <Escape> {destroy .cv}
}
############ /cellview

############ traversal
proc traversal_setlabels {w parent_sch instname inst_sch sym_sch default_sch
                          inst_spice_sym_def sym_spice_sym_def} {
  global traversal dark_gui_colorscheme netlist_type
  set sf .trav.center.f.scrl

  set save_netlist_type [xschem get netlist_type]
  # puts "traversal_setlabels: $w parent: |$parent_sch| inst: $instname def: $sym_sch $inst_sch --> [$w get]"
  # update schematic
  if {$parent_sch ne {} && $sym_spice_sym_def eq {} &&  $inst_spice_sym_def eq {} } {
    set current [xschem get current_name]
    if { $inst_sch ne [$w get] } {
      xschem load -undoreset -nodraw $parent_sch
      if { [$w get] eq  $sym_sch} {
        xschem setprop -fast instance $instname schematic  ;# remove schematic attr on instance
      } else {
        xschem setprop -fast instance $instname schematic [$w get]  ;# set schematic attr on instance
      }
      xschem set_modify 3 ;# set only modified flag to force a save, do not update window/tab titles
      xschem save fast
      set inst_sch [$w get]
      # puts "inst_sch set to: $inst_sch"
      xschem load -undoreset -nodraw $current
      set netlist_type $save_netlist_type
      xschem set netlist_type $netlist_type
    }
  }
  # /update schematic
  if {$dark_gui_colorscheme} {
    set instfg orange1
    set symfg SeaGreen1
    set instbg orange4
    set symbg SeaGreen4
    set missingbg IndianRed4
  } else {
    set instfg orange4
    set symfg SeaGreen4
    set instbg Orange1
    set symbg SeaGreen1
    set missingbg IndianRed1
  }
  $w configure -fg [option get . foreground {}]
  $w configure -bg [option get . background {}]
  if { $sym_spice_sym_def ne {}} {
    $w configure -fg $symfg
  } elseif {$inst_spice_sym_def ne {}} {
    $w configure -fg $instfg
  } elseif { ![file exists [abs_sym_path [$w get]]] } {
    $w configure -bg $missingbg
  } else {
    if {[$w get] eq $default_sch} {
      # ....
    } elseif {[$w get] eq $sym_sch} {
      $w configure -bg $symbg
    } elseif {[$w get] eq $inst_sch} {
      $w configure -bg $instbg
    }
  }
}

# A QUIET WALK GIVES THE WINDOW BACK IN THE MODE IT FOUND IT, UNDER THE TITLE OF THE SHEET IT
# SHOWS (issue 1926).
#
# A walk that goes down into the blocks and back without a redraw (`xschem descend <n> 2`,
# then `xschem go_back 2`) left the sheet it started from wrong where a descend opens a block
# read-only (`descend_readonly`, which src/cadence_style_rc sets): read-only, because the quiet
# way back keeps the mode of the block it left; and under the title of the last block walked,
# because a descend into a read-only block writes a title and the quiet way back writes none.
# The user met it behind every netlist of ASE-L (op_annot::save_cards, the walk of "Save
# device OP parameters"): an editable bench came back read-only and titled as a block, and
# Delete answered "View is Read Only".
#
# The user's ruling of 2026-12-06 puts the cure in the walk: descend_schematic(), go_back()
# and the load of a sheet stay as they are. So a walk brackets itself with this pair:
#
#   quiet_walk_keep          -> what quiet_walk_back needs, read before anything moves: the
#                               window, the level, the sheet and its read-only mode. {} when
#                               the window cannot be read.
#   quiet_walk_back <kept>   once the walk has climbed back, on every way out of it:
#     * another window is current (the walk's own was closed meanwhile): nothing is touched,
#       that window was never walked;
#     * the window shows the sheet the walk left from, at the level it left from: the mode
#       goes back as found, so a window that was read-only stays read-only. `xschem set
#       readonly` writes the title, which then names this sheet;
#     * the walk left the window on another sheet (a climb that did not move): that sheet
#       keeps the mode its own descend gave it, and its title is written again, because the
#       title on the bar is the one of the last block walked.
#   Answers 1 when the window is back on its sheet.
#
# `xschem set readonly` writes no line into the action log (toggle_readonly logs its own).
#
# AN UNSAVED EDIT ON THE SHEET THE WALK LEAVES FROM STAYS ON IT (issue 1936).
#
# What the user met: on a sheet with an edit not saved and two or more blocks under it, each
# of SKY130 > Create FET .save file, Simulation > Graphs > Create device OP .save file and
# `traversal` came back with the sheet as it was SAVED, the edit left only in the autosave
# file beside the cell. Where a descend opens a block read-only the first way back read the
# edits from the autosave file into a read-only window, and a read-only window is never
# flagged modified (set_modify(), src/actions.c): the next descend then recorded "no unsaved
# edits here" (level_backup_is_mine(), src/save.c) and the second way back read the saved
# file. With one block the edit stayed and the flag was gone: no `*`, and Save wrote nothing.
#
# The user's ruling of 2026-12-06 (afternoon): the walk brings the edit back, and where there
# is no autosave file to read it refuses the sheet and says to save first. Three parts:
#
#   quiet_walk_refusal       -> {} when the walk may leave this sheet, else the sentence to
#                               refuse with (quiet_walk_sentence), BEFORE anything moves. A
#                               sheet with unsaved edits is walked only when the edits are in
#                               an autosave file this session wrote (`xschem get
#                               unsaved_levels`) and the autosave is on: go_back() reads no
#                               other file, so without it the way back reads the saved sheet.
#                               With the autosave on the file is first written from the sheet
#                               as it is on screen (close pass, below), so the refusal is left
#                               for two cases, measured (issue 1936): the autosave off, and a
#                               file that cannot be written (the folder is not writable). A
#                               sheet with no block under it is never refused, and nothing is
#                               written for it: no walk leaves it.
#   quiet_walk_keep          for such a sheet, also: the window is held EDITABLE and browse
#                               mode (`descend_readonly`) is parked for the walk. Then no block
#                               of the walk is read-only, every way back flags the sheet it
#                               read from the autosave file, and every descend records the
#                               edits again: the sheet under the walk is the user's sheet at
#                               every step, which is also what the walk's own product is read
#                               from (with the saved sheet under it from the second block on,
#                               the walk's loop went on over a sheet whose instances had
#                               other numbers: a block listed twice, one never reached).
#                               This is how such a walk has always run with browse mode off.
#   quiet_walk_back          browse mode goes back as found, first and on every way out (it is
#                               the user's setting, not this window's). Then, on the sheet the
#                               walk left from: if the sheet was flagged modified and is not
#                               now, the edits are read back from the autosave file with
#                               `xschem load_backup <sheet> 0`, the step ASE-L's own trip uses
#                               (ase::with_design_current); then the mode as found.
#
# The autosave file: quiet_walk_refusal writes it once from the window before the walk, with
# the editor's own verb; when the last edit was made with the autosave on those are the
# bytes it held. A way back that reads a sheet from it writes it again from what it read
# (load_backup_as(), set_modify(1), src/save.c), as it does with browse mode off and on the
# user's own way back up. Nothing here removes it. The undo history is kept: the quiet load
# of a sheet does not clear it.
#
# What the pair does not give back:
#   * the wires of a sheet that an ordinary load tidies (`autotrim_wires`); the quiet way
#     back reads them as the file holds them (issue 1926, limits).
proc quiet_walk_sentence {} {
  set cell {This sheet}
  catch {set cell [file tail [xschem get schname]]}
  return "$cell has unsaved edits, and the autosave backup is off or its file does not hold\
 these edits. This command goes down into the blocks and reads the sheet again on the way\
 back, which would lose the edits. Save the sheet first (File > Save), then run it again.\
 Nothing was changed."
}
proc quiet_walk_refusal {} {
  if {[catch {xschem get modified} m] || $m ne {1}} { return {} }
  # a sheet with no block under it is not left by any walk: nothing to lose, nothing refused,
  # and nothing written
  set blocks 0
  if {[catch {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
      set sym [xschem getprop instance $i cell::name]
      if {[xschem getprop symbol $sym type] eq {subcircuit}} { set blocks 1 ; break }
    }
  }]} { set blocks 1 }
  if {!$blocks} { return {} }
  set on 1
  if {[info exists ::autosave_backup] && [string is false -strict $::autosave_backup]} { set on 0 }
  # THE WINDOW IS THE TRUTH (issue 1936, close pass). The way back reads the autosave file,
  # so before the first descend the file is brought up to date from the sheet as it is on
  # screen, with the verb every edit writes it with (`xschem backup write`, write_backup(),
  # src/save.c: the file and nothing else; with the autosave off it writes nothing). An edit
  # made while the autosave was off is then in the file like any other, and no order of
  # switching the autosave and editing can make the walk lose one.
  #
  # AND THE WRITE HAS TO HAVE HAPPENED (issue 1938, second pass). The verb answers 1 only when
  # the file now holds the sheet (write_backup(), src/save.c: opened, written, flushed and
  # closed without an error). It used to answer nothing, and the question after it, "is there
  # a file this session wrote for this level", was answered yes by the file of an EARLIER
  # edit: with that file read-only or the disk full, the walk's way back read the older sheet
  # and a device deleted since was back on the sheet, with nothing said (measured through
  # ASE-L's netlist, Create device OP .save file and the PDK's .save command). No answer of 1,
  # no walk: the sentence, before anything moves. What this cannot see is in the issue file.
  set wrote 0
  if {$on} { catch {set wrote [xschem backup write]} }
  set mine 0
  if {![catch {xschem get unsaved_levels} levels] && ![catch {xschem get currsch} lev]} {
    if {[lsearch -exact $levels $lev] >= 0} { set mine 1 }
  }
  if {$on && $mine && $wrote eq {1}} { return {} }
  return [quiet_walk_sentence]
}
proc quiet_walk_keep {} {
  set kept {}
  foreach what {current_win_path currsch schname readonly modified} {
    if {[catch {xschem get $what} v]} { return {} }
    lappend kept $v
  }
  set held {}
  if {[lindex $kept 4] eq {1}} {
    set had [info exists ::descend_readonly]
    set val {}
    if {$had} { set val $::descend_readonly }
    set ::descend_readonly 0
    # issue 1938: the OP annotation switch as found, for quiet_walk_back (third word)
    set annot {}
    catch {set annot [xschem get annot_show]}
    set held [list $had $val $annot]
    if {[lindex $kept 3] ne {0}} { catch {xschem set readonly 0} }
  }
  lappend kept $held
  return $kept
}
proc quiet_walk_back {kept} {
  if {[llength $kept] != 6} { return 0 }
  lassign $kept win lev sheet ro mod held
  set browse 0
  if {[llength $held] >= 2} {
    if {[lindex $held 0]} {
      set ::descend_readonly [lindex $held 1]
      if {[string is true -strict $::descend_readonly]} { set browse 1 }
    } else {
      unset -nocomplain ::descend_readonly
    }
  }
  if {[catch {xschem get current_win_path} now] || $now ne $win} { return 0 }
  set home 1
  foreach {what want} [list currsch $lev schname $sheet] {
    if {[catch {xschem get $what} now] || $now ne $want} { set home 0 ; break }
  }
  if {!$home} {
    # a block the walk reached with browse mode parked: the mode its descend would have given
    if {$browse && ![catch {xschem get currsch} now] && $now > $lev} { catch {xschem set readonly 1} }
    if {![catch {xschem get readonly} now]} { catch {xschem set readonly $now} }
    return 0
  }
  if {$mod eq {1} && ![catch {xschem get modified} now] && $now ne {1}} {
    catch {xschem set readonly 0}
    catch {xschem load_backup $sheet 0}
  }
  catch {xschem set readonly $ro}
  # ISSUE 1938 -- THE OP ANNOTATION SWITCH AS THE WALK FOUND IT. A way back that reads a sheet
  # from its autosave file switches the annotation off: for the length of that load the root
  # sheet's name is the autosave file's, and the engine takes the annotation for one armed on
  # another design (load_backup_as(), src/save.c; annot_show_check_root(), src/actions.c). The
  # walk of a sheet with unsaved edits takes that road once per block. ASE-L's netlist now
  # walks such a sheet (the device OP save cards of a bench with unsaved edits), and a user
  # reading OP values on the bench lost them at Netlist and Run; Create device OP .save file,
  # traversal and the two PDK walks lost them the same way. Given back on the sheet the walk
  # left from, as ase::with_design_current does for its own trip (issue 1935). The write
  # itself is op_annot::switch_back's (src/op_annot.tcl): this file's writers of the switch
  # are the two Annotate Operating Point menu bodies and no other (rows N22 and Y10 of
  # test_op_annot count them).
  catch {::op_annot::switch_back [lindex $held 2]}
  return 1
}

# This proc traverses the hierarchy and prints all instances in design.
#
# Issue 0600. The body sets keep_symbols / no_draw / no_undo and restores them on its
# NORMAL path only, so any raise in between leaked all three for the rest of the
# session (dead screen, undo silently a no-op, symbols pinned in memory). The cheapest
# raise needs no error injection: `toplevel .trav` raises
#   window name ".trav" already exists in parent
# whenever a previous traversal window is still up, and .trav is destroyed only by its
# <Escape> binding, by the Upd button, or by the WM -- none of which a second scripted
# call performs. This wrapper restores all three unconditionally, unwinds any hierarchy
# level the walk was still inside, and re-raises the body's error with its original
# errorInfo (an eaten error would be a worse defect than the leak).
#
# Wrapper + _body rather than reindenting the body into a catch, exactly as
# hi_descend_do (xschem.tcl:6118) -- it keeps the diff off every line of a proc that
# lives in an actively-edited file. The body's own in-place restore stays where it is:
# moving it to the end would put its final `update` under no_draw=1 and suppress the
# window's first paint, and it makes the wrapper's restore an idempotent no-op on the
# normal path.
#
# no_draw/no_undo go back to a hardcoded 0, which is what the body's normal-path restore
# already did. `xschem get no_undo` does not exist (scheduler.c:12868 is a setter only),
# so a true save/restore of that one is impossible from Tcl and remains issue 0432's
# residual. Guardian: tests/headless/test_traversal_flag_leak.tcl.
proc traversal {{only_subckts 1} {all_hierarchy 1}} {
  global keep_symbols
  # Issue 1936: a sheet with unsaved edits that no autosave file holds is not walked (the way
  # back would read the saved sheet); refused here, before anything is set or moves.
  set why [quiet_walk_refusal]
  if {$why ne {}} { return -code error $why }
  set save_keep $keep_symbols
  set save_level [xschem get currsch]
  # Issue 1926: this walk goes down quietly too (`xschem descend 1 6` in hier_traversal), so
  # it gives the window back as editable as it found it (see quiet_walk_keep above).
  set kept {}
  catch {set kept [quiet_walk_keep]}
  set rc [catch {traversal_body $only_subckts $all_hierarchy} res opts]
  # keep_symbols first: it is a plain Tcl variable and cannot raise, so it is restored
  # even if the `xschem set` calls below fail (they can only fail with no xctx, in which
  # case there is no C-side flag left to restore anyway).
  set keep_symbols $save_keep
  set rrc [catch {
    xschem set no_draw 0
    xschem set no_undo 0
    # BOUNDED: `xschem go_back` is a silent no-op while xctx->semaphore != 0
    # (scheduler.c:5907), so an unbounded while would spin forever on a raise taken
    # under the semaphore. CADMAXHIER is the real ceiling; 64 is comfortably above it.
    set guard 0
    while {[xschem get currsch] > $save_level && [incr guard] <= 64} { xschem go_back 2 }
  } rres ropts]
  catch {quiet_walk_back $kept}
  # The body's error wins: a failure to restore must not replace it.
  if {$rc} { return -options $opts $res }
  if {$rrc} { return -options $ropts $rres }
  return $res
}

proc traversal_body {only_subckts all_hierarchy} {
  global traversal keep_symbols
  set traversal(only_subckts) $only_subckts
  set traversal(all_hierarchy) $all_hierarchy
  set traversal(cnt) 0
  set save_keep $keep_symbols
  set keep_symbols 1
  xschem unselect_all
  xschem set no_draw 1 ;# disable screen update
  xschem set no_undo 1 ;# disable undo

  if {[info tclversion] >= 8.5} {
    set font {TkDefaultFont 10 bold} ;# Monospace
  } else {
    set font fixed
  }

  toplevel .trav
  frame .trav.top
  label .trav.top.inst -text {INSTANCE} -width 25 -bg grey60 -anchor w -padx 4 -font $font
  label .trav.top.sym  -text {SYMBOL} -width 30 -bg grey60 -anchor w -padx 4 -font $font
  label .trav.top.sch  -text SCHEMATIC -width 45 -bg grey60 -anchor w -padx 4 -font $font
  label .trav.top.pad  -text {        } -bg grey60 -font $font
  pack .trav.top.inst -side left -fill x -expand 1
  pack .trav.top.sym .trav.top.sch -side left -fill x
  pack .trav.top.pad -side left -fill x
  frame .trav.center
  set sf [sframe .trav.center]
  hier_traversal 0 $only_subckts $all_hierarchy
  xschem set no_draw 0
  xschem set no_undo 0
  set keep_symbols $save_keep

  frame .trav.bottom
  label .trav.bottom.status -text {STATUS LINE}
  pack .trav.bottom.status -fill x -expand yes
  pack .trav.top -side top -fill x -expand no
  pack .trav.center -side top -fill both -expand yes
  pack .trav.bottom -side top -fill x -expand no
  sframeyview .trav.center place
  set maxsize [expr {[winfo height ${sf}] + [winfo height .trav.top] + [winfo height .trav.bottom]}]
  wm maxsize .trav 9999 $maxsize
  bind .trav.center.f <Configure> {sframeyview .trav.center}
  bind .trav <ButtonPress-4> { sframeyview .trav.center scroll -0.1}
  bind .trav <ButtonPress-5> { sframeyview .trav.center scroll 0.1}
  bind .trav <Escape> "
    set traversal(geom) \[winfo geometry .trav\]
    destroy .trav
  "
  if {[info exists traversal(geom)]} {
    wm geometry .trav $traversal(geom)
  } else {
    wm geometry .trav 1200x400
  }
  update
  set traversal(geom) [winfo geometry .trav]
  return {}
}

# recursive procedure
proc hier_traversal {{level 0} {only_subckts 0} {all_hierarchy 1}} {
  global nolist_libs traversal

  if {[info tclversion] >= 8.5} {
    set font {TkDefaultFont 10 bold} ;# Monospace
  } else {
    set font fixed
  }
  set parent_sch [xschem get current_name]
  # puts $parent_sch
  set sf .trav.center.f.scrl
  set done_print 0
  set schpath [xschem get sch_path]
  set instances  [xschem get instances]
  set current_level [xschem get currsch]
  for {set i 0} { $i < $instances} { incr i} {
    # puts "hier_traversal: i=$i, current_level=$current_level, parent_sch=$parent_sch"
    set instname [xschem getprop instance $i name]
    set symbol [xschem getprop instance $i cell::name]
    set default_sch [add_ext $symbol .sch]
    set sym_sch [rel_sym_path [xschem get_sch_from_sym -1 $symbol]]
    set abs_symbol [abs_sym_path $symbol]
    set type [xschem getprop symbol $symbol type]
    set schematic [xschem get_sch_from_sym $i]
    set sch_exists [expr {[file exists $schematic] ? {} : {**missing**}}]
    set inst_sch [rel_sym_path $schematic]
    set sch_rootname [file tail [file rootname $inst_sch]]
    set inst_spice_sym_def [xschem getprop instance $i spice_sym_def]
    set sym_spice_sym_def [xschem getprop instance $i cell::spice_sym_def]
    if {$only_subckts && ($type ne {subcircuit})} { continue }

    set skip 0
    foreach j $nolist_libs {
      if {[regexp $j $abs_symbol]} {
        set skip 1
        break
      }
    }
    if {$skip} { continue }
    incr traversal(cnt)
    set cnt $traversal(cnt)

    # puts "building frame $sf.f$cnt"
    frame $sf.f$cnt
    pack $sf.f$cnt -side top -fill x
    label  $sf.f$cnt.i -text "[spaces $level 1 {* }]$instname" \
        -width 25 -anchor w -padx 4 -borderwidth 1 \
        -relief sunken -pady 1 -font $font
    label  $sf.f$cnt.l -text $symbol -width 30 -anchor w -padx 4 -borderwidth 1 \
        -relief sunken -pady 1 -font $font
    entry $sf.f$cnt.s -width 45 -borderwidth 1 -relief sunken -font $font
    if {$type eq {subcircuit}} {
      if {$inst_spice_sym_def ne {}} {
        $sf.f$cnt.s insert 0 "$sch_rootname defined in instance spice_sym_def"
      } elseif {$sym_spice_sym_def ne {}} {
        $sf.f$cnt.s insert 0 "$sch_rootname defined in symbol spice_sym_def"
      } else {
        $sf.f$cnt.s insert 0 "$inst_sch"
      }
    }
    button $sf.f$cnt.bsym -text {Sym} -padx 4 -borderwidth 1 -pady 0 -font $font \
           -command "
              by_hand {xschem load_new_window \[$sf.f$cnt.l cget -text\]}
            "
    button $sf.f$cnt.bsch -text {Sch} -padx 4 -borderwidth 1 -pady 0 -font $font \
         -command "
            if { [list $sym_spice_sym_def] eq {} && [list $inst_spice_sym_def] eq {}} {
              by_hand {xschem load_new_window \[$sf.f$cnt.s get\]}
            } elseif {[list $sym_spice_sym_def] ne {}} {
              editdata [list $sym_spice_sym_def] {Symbol spice_sym_def attribute}
            } else {
              editdata [list $inst_spice_sym_def] {Instance spice_sym_def attribute}
            }"
    button $sf.f$cnt.upd -text Upd  -padx 4 -borderwidth 1 -pady 0 -font $font \
      -command "
        traversal_setlabels $sf.f$cnt.s [list $parent_sch] [list $instname] [list $inst_sch] \
        [list $sym_sch] [list $default_sch] [list $inst_spice_sym_def] [list $sym_spice_sym_def]
        set traversal(geom) \[winfo geometry .trav\]
        destroy .trav
        traversal $traversal(only_subckts) $traversal(all_hierarchy)
      "

    traversal_setlabels $sf.f$cnt.s $parent_sch $instname $inst_sch $sym_sch \
                        $default_sch $inst_spice_sym_def $sym_spice_sym_def
    pack $sf.f$cnt.i -side left -fill x -expand 1
    pack $sf.f$cnt.l $sf.f$cnt.s -side left -fill x
    pack $sf.f$cnt.bsym $sf.f$cnt.bsch $sf.f$cnt.upd -side left
    set done_print 1
    if {$type eq {subcircuit} && $all_hierarchy} {
      xschem select instance $i fast nodraw
      set descended [xschem descend 1 6]
      if {$descended} {
        incr level
        set dp [hier_traversal $level $only_subckts 1]
        xschem go_back 2
        incr level -1
      } elseif {[xschem get currsch] > $current_level} {
        # descended into a blank schematic. Go back. Only when the descend moved (issue 1936):
        # one it refused left the window on this sheet, and a way back from here would leave
        # the sheet the walk started from.
        xschem go_back 2
      }
    }
  }
  return $done_print
}
############ /traversal

proc bespice_getdata {sock} {
  global bespice_server_getdata
  if {[eof $sock] || [catch {gets $sock bespice_server_getdata(line,$sock)}]} {
    puts "Closing connection $sock to bespice : $bespice_server_getdata(addr,$sock)"
    unset bespice_server_getdata(addr,$sock)
    unset bespice_server_getdata(line,$sock)
    # we remove the closing socket from the list of clients
    set search_index [ lsearch $bespice_server_getdata(clients) $sock]
    # puts " search_index for $sock in $bespice_server_getdata(clients) ==> $search_index"
    if { $search_index >= 0 } {
      set bespice_server_getdata(clients) [ lreplace $bespice_server_getdata(clients) $search_index $search_index ]
    }
    set nb [ llength $bespice_server_getdata(clients) ]
    if { $nb == 0 } {
      # no more clients left => communication closed
      unset bespice_server_getdata(sock)
    } else {
       # we have another client connection => use this one
       set new_sock [lindex $bespice_server_getdata(clients) 0]
       puts "Communicating to bespice over socket $new_sock"
       set bespice_server_getdata(sock) [list $new_sock ]
    }
    close $sock

    # puts "Clients = $bespice_server_getdata(clients)"
    # set nb [ llength $bespice_server_getdata(clients) ]
    # puts "number of Clients = $nb"

  } else {
    puts "bespice --> $bespice_server_getdata(line,$sock)"
    set bespice_server_getdata(last) $bespice_server_getdata(line,$sock)
  }
}

proc xschem_getdata {sock} {
  global xschem_server_getdata tclcmd_puts debug_var

  while {1} {
    if {[gets $sock line] < 0} {
      break
    } else {
      append xschem_server_getdata(line,$sock) $line \n
    }
  }
  if {$debug_var<=-1} {puts "tcp<-- $xschem_server_getdata(line,$sock)"}
  # xschem command must be executed at global scope...
  redef_puts
  xschem log_action -reset
  script_text_in   ;# issue 1954: a line on the port is script text (already_open_by_hand)
  set tcp_rc [uplevel #0 [list catch $xschem_server_getdata(line,$sock) tclcmd_puts]]
  script_text_out
  rename puts {}
  rename ::tcl::puts puts
  # action-log (issue 0003): record the TCP-driven command AFTER evaluation, the
  # ciw_exec pattern -- raw on success, '# failed:' comment on error so the log
  # stays source-able; dedup-gated so a self-logging `xschem <verb>` is written
  # once. A failed multi-line script gets EVERY line commented (a bare prefix
  # would leave lines 2..n live on replay). Results stay on the socket, never
  # in the file (spec decision 7 / D1).
  set tcp_cmd [string trimright $xschem_server_getdata(line,$sock) \n]
  if {$tcp_cmd ne {}} {
    if {$tcp_rc} {
      if {![xschem log_action -emitted]} {
        regsub -all {\n} $tcp_cmd "\n# " tcp_cmd
        xschem log_action "# failed: $tcp_cmd"
      }
    } elseif {![xschem log_action -emitted]} {
      xschem log_action $tcp_cmd
    }
  }
  if {$debug_var<=-1} {puts "tcp--> $tclcmd_puts"}
  set xschem_server_getdata(res,$sock) "$tclcmd_puts"
  puts -nonewline $sock "$xschem_server_getdata(res,$sock)"
  flush $sock
  close $sock ;# server closes
  if {$debug_var<=-1} {puts "Close $xschem_server_getdata(addr,$sock)"}
  unset xschem_server_getdata(addr,$sock)
  unset xschem_server_getdata(line,$sock)
  unset xschem_server_getdata(res,$sock)
}

# this function is called as soon as bespice wave connects to the communication server listening on $bespice_listen_port
# it makes sure the communication over the socket connection is possible
proc bespice_server {sock addr port} {
  global bespice_server_getdata
  if { ![info exists bespice_server_getdata(sock)] } {
    puts "Accepting bespice connection $sock from $addr port $port"
    set bespice_server_getdata(clients) [list $sock]
  } else {
    # we can' t handle more tha one socket at once
    #	however we put this socket to a list in case the 1st socket is closed.
    #	we can then use the 2nd socket
    puts "Can't handle bespice connection $sock from $addr port $port"
    lappend bespice_server_getdata(clients) [list $sock]
  }

  fconfigure $sock -buffering line
  set bespice_server_getdata(addr,$sock) [list $addr $port]
  set bespice_server_getdata(sock) [list $sock]
  fileevent $sock readable [list bespice_getdata $sock]
  # this informs bespice wave that it receives it's instructions from xschem. Some features will be adjusted for that.
  puts $bespice_server_getdata(sock) "set_customer_specialization xschem"

  # puts "Clients = $bespice_server_getdata(clients)"
  # set nb [ llength $bespice_server_getdata(clients) ]
  # puts "number of Clients = $nb"
}

proc xschem_server {sock addr port} {
  global xschem_server_getdata debug_var
  if {$debug_var<=-1} {puts "Accept $sock from $addr port $port"}
  fconfigure $sock -buffering line -blocking 0
  set xschem_server_getdata(addr,$sock) [list $addr $port]
  set xschem_server_getdata(line,$sock) {}
  fileevent $sock readable [list xschem_getdata $sock]
}

proc list_hierarchy {} {
  set s [xschem list_hierarchy]
  set r {}
  foreach {a b} [lsort -decreasing -dictionary -index 0 -stride 2 $s] {
    append r  $a {  } $b \n
  }
  return $r
}

## given a path (x1.x2.m4) descend into x1.x2 and return m4 whether m4 found or not
proc descend_hierarchy {path {redraw 1}} {
  xschem set no_draw 1
  # return to top level if not already there
  while { [xschem get currsch] } { xschem go_back }
  # recursively descend into sub-schematics
  while { [regexp {\.} $path] } {
    xschem unselect_all
    set inst $path
    regsub {\..*} $inst {} inst    ;# take 1st path component: xlev1[3].xlev2.m3 -> xlev1[3]
    regsub {[^.]+\.} $path {} path ;# take remaining path: xlev1[3].xlev2.m3 -> xlev2.m3
    xschem search exact 1 name $inst 1
    # handle vector instances: xlev1[3:0] -> xlev1[3],xlev1[2],xlev1[1],xlev1[0]
    # descend into the right one
    set inst_list [split [lindex [xschem expandlabel [lindex [xschem selected_set] 0 ] ] 0] {,}]
    set instnum [expr {[lsearch -exact  $inst_list $inst] + 1}]
    xschem descend $instnum
  }
  xschem set no_draw 0
  if {$redraw} {xschem redraw}
  return $path
}

## given a hierarchical instname name (x1.xamp.m1) go down in the hierarchy and
## select the specified instance (m1).
## this search assumes it is given from the top of hierarchy
proc select_inst {fullinst {redraw 1 } } {
  xschem set no_draw 1
  set inst [descend_hierarchy $fullinst 0]
  set res [xschem select instance $inst]
  # if nothing found return to top
  if {!$res} {
    while { [xschem get currsch] } { xschem go_back }
  }
  xschem set no_draw 0
  if {$redraw} {xschem redraw}
  if {$res} {return $inst} else { return {} }
}

proc pin_label {} {
  return [rel_sym_path [find_file_first lab_pin.sym]]
}

## given a hierarchical net name x1.xamp.netname go down in the hierarchy and
## highlight the specified net.
## this search assumes it is given from the top of hierarchy
proc probe_net {fullnet {redraw 1} } {
  xschem set no_draw 1
  set net [descend_hierarchy $fullnet 0]
  set res [xschem hilight_netname $net]
  if {$res==0  && [regexp {^net[0-9]+$} $net]} {
    set net \#$net
    set res [xschem hilight_netname $net]
  }
  if {!$res} {
    while { [xschem get currsch] } { xschem go_back }
  }
  xschem set no_draw 0
  if {$redraw} {xschem redraw}
  if {$res} {return $net} else { return {} }
}

# backannotate newnet to be connected to specified hierarchical instance name and pin.
# places a label close to the instance pin to be re-routed.
# actual reconnect is human assisted!
proc reroute_inst {fullinst pinattr pinval newnet} {
  if { [regexp {\.} $fullinst] } { set hier 1 } else { set hier 0 }
  set res [descend_hierarchy $fullinst 0]
  if {$res ne {} } {
    set coord [xschem instance_pin_coord $res $pinattr $pinval]
    if { $coord eq {} } {
      while { [xschem get currsch] } { xschem go_back }
      return 0
    }
    set pinname [lindex $coord 0]
    set x [expr {[lindex $coord 1] - 10} ]
    set y [expr {[lindex $coord 2] - 10} ]
    set oldnet [xschem instance_net $res $pinname]

    regsub {.*\.} $newnet {} newnet
    if { $oldnet eq $newnet } {
      while { [xschem get currsch] } { xschem go_back }
      puts "Warning: netlist patch already done? "
      return 0
    }

    xschem instance [pin_label] $x $y 0 0 [list name=l1 lab=$newnet]
    xschem hilight_netname $newnet
    xschem select instance $res
    xschem hilight_netname $oldnet
    if {$hier} { xschem save} ;# save so we can process other reroute_inst without beink asked to save.
    xschem redraw
    return 1
  }
  return 0
}

## put $new net labels close to pins on all elements connected to $old
proc reroute_net {old new} {
  xschem push_undo
  xschem set no_undo 1
  xschem unhilight
  probe_net $old
  set old_nopath [regsub {.*\.} $old {}]
  set new_nopath [regsub {.*\.} $new {}]
  set devlist [xschem instances_to_net $old_nopath]
  foreach i $devlist {
    set instname [lindex $i 0]
    set x  [expr {[lindex $i 2] - 10}]
    set y  [expr {[lindex $i 3] - 10}]
    xschem instance [pin_label] $x $y 0 0 [list name=l1 lab=$new_nopath]
    xschem select instance $instname
  }
  xschem hilight_netname $new_nopath
  xschem set no_undo 0
}

## $N : netlist file full path (/home/schippes/simulations/opamp.spice)
## $n : netlist file full path with extension chopped (/home/schippes/simulations/opamp)
## $s : schematic name (opamp) or netlist_name if given
## $S : schematic name full path (/home/schippes/.xschem/xschem_library/opamp.sch)
## $d : netlist directory
proc sim_cmd {cmd} {
  global  netlist_dir terminal
  regsub {/$} $netlist_dir {} netlist_dir
  set tool [xschem get netlist_type]
  set d ${netlist_dir}
  set S [xschem get schname]

  set custom_netlist_file [xschem get netlist_name]
  if {$custom_netlist_file ne {}} {
    set s [file rootname $custom_netlist_file]
  } else {
    set s [file tail [file rootname $S]]
  }
  set n ${netlist_dir}/${s}
  if {$tool eq {verilog}} {
    set N ${n}.v
  } else {
    set N ${n}.${tool}
  }
  # puts "N=$N\nn=$n\ns=$s\nS=$S\nd=$d"
  return [subst $cmd]
}

# wrapper to proc simulate, if called from button.
proc simulate_from_button {{callback {}}} {
   global simulate_bg
   set simvar tctx::[xschem get current_win_path]_simulate
   if {![info exists $simvar] || [set $simvar] ne {orange}} {
     simulate $callback
   } elseif {[info exists $simvar] && [set $simvar] eq {orange}} {
     set simulate_id tctx::[xschem get current_win_path]_simulate_id
     if { [info exists $simulate_id] } {
       set id [set $simulate_id]
       set res [kill_running_cmds $id -15]
       if { $res == 0} {
         # something went wrong. Forget about the process
         unset tctx::[xschem get current_win_path]_simulate_id
         set tctx::[xschem get current_win_path]_simulate $simulate_bg
         catch {[xschem get top_path].menubar entryconfigure Simulate -background $simulate_bg}
       }
     }
   }
}

## $N : netlist file full path (/home/schippes/simulations/opamp.spice)
## $n : netlist file full path with extension chopped (/home/schippes/simulations/opamp)
## $s : schematic name (opamp) or netlist_name if given
## $S : schematic name full path (/home/schippes/.xschem/xschem_library/opamp.sch)
## $d : netlist directory
proc simulate {{callback {}}} {

  global netlist_dir terminal sim env
  global execute XSCHEM_SHAREDIR has_x OS

  regsub {/$} $netlist_dir {} netlist_dir
  set_sim_defaults
  set netlist_type [xschem get netlist_type]
  if { [set_netlist_dir 0] ne {}} {
    set d ${netlist_dir}
    set tool $netlist_type
    set S [xschem get schname]
    set custom_netlist_file [xschem get netlist_name]
    if {$custom_netlist_file ne {}} {
      set s [file rootname $custom_netlist_file]
    } else {
      set s [file tail [file rootname $S]]
    }
    set n ${netlist_dir}/${s}
    if {$tool eq {verilog}} {
      set N ${n}.v
    } else {
      set N ${n}.${tool}
    }
    if { ![info exists  sim($tool,default)] } {
      if { [info exists has_x] } {alert_ "Warning: simulator for $tool is not configured"}
      puts "Warning: simulator for $tool is not configured"
      return -1
    }
    set def $sim($tool,default)
    set fg  $sim($tool,$def,fg)
    set st  $sim($tool,$def,st)
    if {$fg} {
      set fg {execute_wait}
    } else {
      set fg {execute}
    }
    set cmd [subst -nobackslashes $sim($tool,$def,cmd)]

    ## COMPOSE FROM THE SIMULATOR REGISTRY -- issues 0506 and 1238.
    ## Until 0506 landed, everything the Simulators dialog measured about a
    ## registered simulator -- its executable, and the case mode its Test button
    ## proved it could deliver -- stopped at the dialog: this proc ran `cmd`
    ## verbatim, so a user could probe one binary and simulate with another, at
    ## `fold`. The `annotate` merge moved the store onto the ASE-L registry and
    ## the bridge went with it; 1238 is the user's ruling to rebuild it there.
    ## Nothing registered and the shipped `fold` floor -- stock xschem, ase.tcl
    ## sourced, no ASE-L session anywhere -- composes a BYTE-IDENTICAL command
    ## line. See sim_compose_cmd for the rulings that keep the rewrite narrow
    ## enough to be sound, and for the two shipped templates it must DECLINE.
    set compose [sim_compose_cmd $tool $sim($tool,$def,cmd) $cmd]
    set cmd [dict get $compose cmd]
    sim_compose_report $compose

    # window interface       tabbed interface
    # -----------------------------------------
    # top_path   win_path    top_path   win_path
    #  {}        .drw         {}        .drw
    #  .x1       .x1.drw      {}        .x1.drw
    #  .x2       .x2.drw      {}        .x2.drw
    set execute(callback) "
       set_simulate_button [list [xschem get top_path] [xschem get current_win_path]]
       relay_sim_case_collisions
       $callback
    "
    if {$fg eq {execute_wait}} {xschem set semaphore [expr {[xschem get semaphore] +1}]}

    set save [pwd]
    cd $netlist_dir
    # Note: Windows $cmd cannot be surrounded by {} as exec will change forward slash to backward slash
    set id [eval execute $st $cmd]   ;# Start simulation process
    cd $save

    if {[info exists has_x] && $id >= 0 } {
      set tctx::[xschem get current_win_path]_simulate_id $id
      set button_path [xschem get top_path].menubar
      catch {$button_path entryconfigure Simulate -background orange}
      set tctx::[xschem get current_win_path]_simulate orange
    }

    puts "Simulation started: execution ID: $id"

    if {$fg eq {execute_wait}} {
      if {$id >= 0} {
        vwait execute(pipe,$id)
      }
      xschem set semaphore [expr {[xschem get semaphore] -1}]
    }
    return $id
  } else {
    return -1
  }
}

## RELAY THE SIMULATOR'S OWN CASE-COLLISION LINE -- casemode item 14(a).
## DECISIONS.md C2, doc/claude/specs/raw_case_mode.md section 14.
##
## ngspice (ver_50 and later) emits, MEASURED on the 2026-08-15 build:
##   Warning: node names 'Out' and 'OUT' differ only in case and name one node (casemode=fold)
##   ... name two nodes (casemode=distinguish)
## and it emits it on STDERR, at PARSE time -- before any `.control` block runs,
## so a deck cannot capture it with a redirect from inside one. The run log is
## the only place it can be picked up, which is why this half lives in Tcl: the
## run log is `execute(data,last)` + `execute(error,last)`, and there is no run
## log in C at all.
##
## BOTH streams are scanned, and stderr is not the optional one: measured, the
## line appears ONLY on stderr for `ngspice -b -n -D casemode=... deck.cir`, so a
## stdout-only scan finds nothing at all. Tcl hands us stderr in the error text
## of the pipe `close`, which execute_fileevent already stores.
##
## ALWAYS ON, not gated by mode -- deliberately unlike our own netlist-time check
## (node_hash.c), which is silent under `distinguish`. Three reasons:
##   1. It is the simulator's own statement about a run that has happened, and it
##      NAMES THE OUTCOME ("one node" / "two nodes"), so under `distinguish` it
##      reads as information rather than as an alarm.
##   2. It sees `.include`d PDK cards, which our netlister structurally cannot --
##      C2's reason for warning rather than erroring. Suppressing it would throw
##      away the only evidence available for the one class we are blind to.
##   3. The line carries `(casemode=<mode>)`, i.e. the mode the run ACTUALLY had.
##      A `.spiceinit` can override what we requested (A2, measured), so anything
##      we could gate on is less authoritative than the line itself.
##
## Deduped on the QUOTED PAIR, order-normalised, because a pair inside a
## `.subckt` body is reported once per instantiation. MEASURED REFINEMENT, and it
## partly refutes the premise: ngspice prefixes the instance path, so three
## instantiations give 'X1.Mid'/'X2.Mid'/'X3.Mid' -- three DIFFERENT pairs, all
## of which correctly survive. What the dedup really earns its place against is
## the same line reaching us twice, which our own two-stream scan can do whenever
## a configured command merges stderr into stdout.
##
## Returns the lines it relayed (verbatim, as C2 asks -- ngspice's wording names
## the outcome better than a paraphrase would), so the behaviour is testable
## without a CIW: ciw_echo is silent when there is no window.
proc sim_case_collision_lines {text} {
  set out {}
  array set seen {}
  foreach ln [split $text \n] {
    set ln [string trim $ln]
    if {$ln eq {}} continue
    if {![regexp -nocase {differ only in case} $ln]} continue
    ## key on the two quoted names when they parse, else on the whole line: the
    ## phrase is the stable half of upstream's sentence, the wording around it is
    ## not ours to depend on.
    ##
    ## ANCHORED ON THE PHRASE, not on the first apostrophe on the line -- the fix
    ## round's finding 4. `'([^']*)'[^']*'([^']*)'` keyed a line reading
    ## "Warning: can't parse: node names 'Out' and 'OUT' differ only in case ..."
    ## on a="t parse: node names " b=" and ", which is the SAME key for every such
    ## line, so two genuinely different collisions collapsed into one and the
    ## second was silently dropped (measured: 1 line back, 2 expected). Anchoring
    ## on `' and '` + the phrase makes a mis-parse fail SAFE: the key falls back to
    ## the whole line, i.e. no dedup, never an over-dedup that loses a collision.
    set key $ln
    if {[regexp {'([^']*)' and '([^']*)' differ only in case} $ln -> a b]} {
      set key [join [lsort [list $a $b]] \x1f]
    }
    if {[info exists seen($key)]} continue
    set seen($key) 1
    lappend out $ln
  }
  return $out
}

## Scan the last finished process's run log and relay what it said. Hooked from
## proc simulate's execute callback, which runs after execute_fileevent has set
## data,last / error,last. The CIW is the channel because this is a Tcl-side
## message about a RUN: the netlist-time half uses statusmsg(str, 2), i.e. the
## ERC/info window, because that is where every other netlist warning goes -- and
## that window's text belongs to the netlist pass, not to a simulation that
## happens minutes later. Two channels, each the established one for its own
## side; no third channel.
proc relay_sim_case_collisions {} {
  global execute
  set txt {}
  foreach k {data error} {
    if {[info exists execute($k,last)]} { append txt $execute($k,last) \n }
  }
  set lines [sim_case_collision_lines $txt]
  foreach ln $lines { catch {ciw_echo $ln note} }
  return $lines
}

proc gaw_echoline {} {
  global gaw_fd
  gets $gaw_fd line
  if {[eof $gaw_fd]} {
     puts "finishing connection from gaw"
     close $gaw_fd
     unset gaw_fd
  } else {
    # generate a variable event we can vwait for
    set gaw_fd $gaw_fd
  }
  puts "gaw -> $line"
}

proc setup_tcp_gaw {} {
  global gaw_fd gaw_tcp_address netlist_dir has_x

  regsub {/$} $netlist_dir {} netlist_dir
  if { [info exists gaw_fd] } { return 1; }
  set custom_netlist_file [xschem get netlist_name]
  if {$custom_netlist_file ne {}} {
    set s [file rootname $custom_netlist_file]
  } else {
    set s [file tail [file rootname [xschem get schname 0]]]
  }
  if { ![info exists gaw_fd] && [catch {eval socket $gaw_tcp_address} gaw_fd] } {
    puts "Problems opening socket to gaw on address $gaw_tcp_address"
    unset gaw_fd
    if {[info exists has_x]} {
      tk_messageBox -type ok -title {Tcp socket error} \
       -message [concat "Problems opening socket to gaw on address $gaw_tcp_address. " \
         "Ensure the following line is present uncommented in ~/.gaw/gawrc: up_listenPort = 2020." \
         "If you recently closed gaw the port may be in a TIME_WAIT state for a minute or so ." \
         "Close gaw, Wait a minute or two, then send waves to gaw again."]
    }
    return 0
  }
  fconfigure $gaw_fd -blocking 1 -buffering line -encoding binary -translation binary
  fileevent $gaw_fd readable gaw_echoline
  puts $gaw_fd "table_set $s.raw"
  return 1
}

proc gaw_cmd {cmd} {
  global gaw_fd gaw_tcp_address netlist_dir has_x

  regsub {/$} $netlist_dir {} netlist_dir
  if { ![info exists gaw_fd] && [catch {eval socket $gaw_tcp_address} gaw_fd] } {
    puts "Problems opening socket to gaw on address $gaw_tcp_address"
    unset gaw_fd
    if {[info exists has_x]} {
      tk_messageBox -type ok -title {Tcp socket error} \
       -message [concat "Problems opening socket to gaw on address $gaw_tcp_address. " \
         "If you recently closed gaw the port may be in a TIME_WAIT state for a minute or so ." \
         "Close gaw, Wait a minute or two, then send waves to gaw again."]
    }
    return
  }
  fconfigure $gaw_fd -blocking 0 -buffering line -encoding binary -translation binary
  puts $gaw_fd "$cmd"
  set n [regexp -all \n $cmd]
  incr n
  puts "gaw command lines: $n"
  fileevent $gaw_fd readable gaw_echoline
  while { $n} {
    #timeout for abnormal deadlocks
    set wd [after 10000 set gaw_fd stalled]
    vwait gaw_fd
    if { $gaw_fd ne {stalled} } {
      after cancel $wd
    } else {
      puts "timeout waiting for gaw response.."
      break
    }
    incr n -1
  }
  close $gaw_fd
  unset gaw_fd
}

proc waves {{type {}}} {
  ## $N : netlist file full path (/home/schippes/simulations/opamp.spice)
  ## $n : netlist file full path with extension chopped (/home/schippes/simulations/opamp)
  ## $s : schematic name (opamp) or netlist_name if given
  ## $S : schematic name full path (/home/schippes/.xschem/xschem_library/opamp.sch)
  ## $d : netlist directory

  global netlist_dir terminal sim XSCHEM_SHAREDIR has_x
  global bespice_listen_port env simulate_bg execute

  regsub {/$} $netlist_dir {} netlist_dir
  if {$type ne {external} } {
    load_raw $type
    return
  }
  set netlist_type [xschem get netlist_type]
  set_sim_defaults
  if { [set_netlist_dir 0] ne {}} {
    set d ${netlist_dir}
    set tool ${netlist_type}
    set S [xschem get schname]

    set custom_netlist_file [xschem get netlist_name]
    if {$custom_netlist_file ne {}} {
      set s [file rootname $custom_netlist_file]
    } else {
      set s [file tail [file rootname $S]]
    }
    set n ${netlist_dir}/${s}
    if {$tool eq {verilog}} {
      set N ${n}.v
    } else {
      set N ${n}.${tool}
    }
    set tool ${tool}wave
    if {![info exists  sim($tool,default)] } {
      if { [info exists has_x] } {alert_ "Warning: viewer for $tool is not configured"}
      puts "Warning: viewer for $tool is not configured"
      return
    }
    set def $sim($tool,default)
    set fg  $sim($tool,$def,fg)
    set st  $sim($tool,$def,st)
    if {$fg} {
      set fg {execute_wait}
    } else {
      set fg {execute}
    }
    set cmd [subst -nobackslashes $sim($tool,$def,cmd)]

    set save [pwd]
    cd $netlist_dir
    set id [eval execute $st $cmd]
    cd $save

    if {$fg eq {execute_wait}} {
      if {$id >= 0} {
        xschem set semaphore [expr {[xschem get semaphore] +1}]
        vwait execute(pipe,$id)
        xschem set semaphore [expr {[xschem get semaphore] -1}]
      }
    }
  }
}
# ============================================================


proc graph_push_undo {} {
  global graph_change_done

  if {$graph_change_done == 0} {
    xschem push_undo
    set graph_change_done 1
  }
}

# allow change color (via graph_change_wave_color) of double clicked wave
proc graph_edit_wave {n n_wave} {
  global graph_sel_color graph_selected graph_sel_wave
  global graph_schname cadlayers
  if {[winfo exists .graphdialog]} {return}
  set graph_schname [xschem get schname]
  set_ne graph_sel_color 4
  set graph_selected $n
  set graph_sel_wave $n_wave
  set col  [xschem getprop rect 2 $graph_selected color]
  set node [xschem my_strtok_r [xschem getprop rect 2 $graph_selected node] \n \" 0]
  # add default colors if unspecified in col
  set i 0
  foreach graph_node $node {
    if {[lindex $col $i] eq {}} { lappend col $graph_sel_color}
    incr i
  }
  # remove excess colors
  set col [lrange $col 0 [expr {$i - 1}]]
  set graph_sel_color [lindex $col $graph_sel_wave]
  xschem setprop -fast rect 2 $graph_selected color $col
  xschem draw_graph  $graph_selected
  toplevel .graphdialog -class Dialog
  wm transient .graphdialog [xschem get topwindow]
  frame .graphdialog.f
  button .graphdialog.ok -text OK -command {
    destroy .graphdialog
  }
  button .graphdialog.cancel -text Cancel -command {destroy .graphdialog}
  for {set i 0} {$i < $cadlayers} {incr i} {
    radiobutton .graphdialog.f.r$i -value $i -background [lindex $tctx::colors $i] \
         -variable graph_sel_color -command {graph_change_wave_color $graph_sel_wave } \
         -selectcolor white -foreground black
    pack .graphdialog.f.r$i -side left -fill both -expand yes
  }
  grid .graphdialog.f  - -sticky nsew
  grid .graphdialog.ok .graphdialog.cancel -sticky ew
  grid rowconfig .graphdialog 0 -weight 1
  grid column .graphdialog 0 -weight 1
  grid column .graphdialog 1 -weight 1
  tkwait window .graphdialog
  set graph_schname {}
}


# get selected text from a text widget:
#
# .graphdialog.center.right.text1 get sel.first sel.last
#
# see if a selection is present:
# .graphdialog.center.right.text1 tag ranges sel
#
# replace selected text:
# .graphdialog.center.right.text1 replace sel.first sel.last BUS
#
# programmatically select text:
# .graphdialog.center.right.text1 tag add sel 1.0 {end - 1 chars}
# clear selection
# .graphdialog.center.right.text1 tag remove sel 1.0 end
# get position of cursor:
# .graphdialog.center.right.text1  index insert
# set cursor position:
# .graphdialog.center.right.text1 mark set insert 2.18


# add nodes from provided list of {node color} ....
# used in hilight_net()
proc graph_add_nodes_from_list {nodelist} {
  global graph_bus graph_selected graph_schname has_x
  if {$graph_bus} {
    set sep ,
  } else {
    set sep \n
  }
  if { [info exists has_x] && [winfo exists .graphdialog] } {
    set sel {}
    set current_node_list [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}]
    set col  [xschem getprop rect 2 $graph_selected color]
    if {[string length $current_node_list] > 0 && ![regexp "\n$" $current_node_list]} {
      .graphdialog.center.right.text1 insert end \n
    }
    set change_done 0
    set first 0
    foreach {i c} $nodelist {
      if {$sel ne {}} {append sel $sep}
      if {!$first  || !$graph_bus } {
        regsub {\[.*} $i {} busname
        lappend col $c
      }
      append sel $i
      set change_done 1
      set first 1
    }
    if {$change_done && $graph_bus} {
      set sel "[string toupper $busname];${sel}\n"
    } else {
      set sel "${sel}\n"
    }
    if {$change_done} {
      .graphdialog.center.right.text1 insert end $sel
      if { [xschem get schname] eq $graph_schname } {
        set node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
        xschem setprop -fastundo rect 2 $graph_selected color $col
        graph_update_nodelist
        regsub -all {[\\"]} $node {\\&} node_quoted
        xschem setprop -fast rect 2 $graph_selected node $node_quoted
        xschem draw_graph $graph_selected
      }
    }
  } else {
    set sel {}
    set change_done 0
    set first 0
    set col  [xschem getprop rect 2 [xschem get graph_lastsel] color]
    set nnn [xschem getprop rect 2 [xschem get graph_lastsel] node]
    foreach {i c} $nodelist {
      if {$sel ne {}} {append sel $sep}
      if {!$first  || !$graph_bus } {
        regsub {\[.*} $i {} busname
        lappend col $c
      }
      append sel $i
      set change_done 1
      set first 1
    }
    if {$change_done && $graph_bus} {
      set sel "[string toupper $busname];${sel}\n"
    } else {
      set sel "${sel}\n"
    }

    if {$change_done} {
      xschem setprop -fastundo rect 2 [xschem get graph_lastsel] color $col
      if {[string length $nnn] > 0 && ![regexp "\n$" $nnn]} {
        append nnn "\n"
      }
      append nnn $sel
      regsub -all {[\\"]} $nnn {\\&} node_quoted
      xschem setprop -fast rect 2 [xschem get graph_lastsel] node $node_quoted
      xschem draw_graph [xschem get graph_lastsel]
    }
  }
}

# add nodes from left listbox
proc graph_add_nodes {} {
  global graph_bus graph_sel_color graph_selected
  set sel_idx [.graphdialog.center.left.list1 curselection]
  set sel {}
  if {$graph_bus} {
    set sep ,
  } else {
    set sep \n
  }
  set current_node_list [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}]
  if {[string length $current_node_list] > 0 && ![regexp "\n$" $current_node_list]} {
    .graphdialog.center.right.text1 insert end \n
  }
  set change_done 0
  foreach i $sel_idx {
    set c [.graphdialog.center.left.list1 get $i]
    # escape [ and ] characters.
    set c [regsub -all {([][])}  $c {\\\1}]
    if { ![regexp "(^|\[ \t\n\])${c}($|\[ \t\n\])" $current_node_list]} {
      if {$sel ne {}} {append sel $sep}
      append sel [.graphdialog.center.left.list1 get $i]
      set change_done 1
    }
  }
  if {$change_done && $graph_bus} {
    set sel "BUS_NAME;${sel}\n"
  } else {
    set sel "${sel}\n"
  }
  if {$change_done} {
    set tag [.graphdialog.center.right.text1 tag names insert]
    if { $tag eq {}} {set tag [.graphdialog.center.right.text1 tag names {insert - 1 char}]}
    .graphdialog.center.right.text1 insert {insert lineend + 1 char} $sel
    # insert $graph_sel_color colors along with inserted nodes, so previous wave colors are preserved
    if { [regexp {^t} $tag]} {
      set index [string range $tag 1 end]
      incr index
      set col  [xschem getprop rect 2 $graph_selected color]
      set col [linsert $col $index $graph_sel_color]
      xschem setprop -fast rect 2 $graph_selected color $col
    }
  }
}

proc graph_delete_nodes {} {
  global graph_selected
  set tag [.graphdialog.center.right.text1 tag names insert]
  if { [regexp {^t} $tag]} {
    set change_done 1
    set index [string range $tag 1 end]
    set col  [xschem getprop rect 2 $graph_selected color]
    set node [xschem my_strtok_r [xschem getprop rect 2 $graph_selected node] \n \" 1]

    set col [lreplace $col $index $index]
    set node [lreplace $node $index $index]
    set node [join $node \n]
    graph_push_undo
    .graphdialog.center.right.text1 delete 1.0 end
    .graphdialog.center.right.text1 insert 1.0 $node
    xschem setprop -fast rect 2 $graph_selected color $col
  }
}

# The Graph dialog's signal-list filter, retrofitted onto the shared matcher
# `wviewer::sig_match` (doc/claude/signal_browser_batch/PLAN.md item 3, settled
# decisions 3/4, and DRIVER RULING 16, which fixed the match subject).
#
# This dialog is a COMPAT surface: the point of the retrofit is code-sharing and
# the invalid-regexp fix, NOT behaviour change. Its on-screen result must equal
# the pre-retrofit body's for every pattern, with exactly the two RULED
# exceptions (e) and (f) below. Six things here are load-bearing:
#
#  (a) THE MATCH SUBJECT IS THE STRIPPED NAME (`out`), not the full raw name
#      (`v(out)`) — driver ruling 16. The legacy body regsub'd and only THEN ran
#      `regexp $pattern $i` (`afdd44a0^:src/xschem.tcl:4479-4483`), so a
#      full-raw-name subject cannot reproduce it: it silently broke a user's
#      `^out$` against a `v()`-wrapped name, and made a bare `v` return every
#      voltage in the raw. Settled decision 2's full-name subject governs the
#      NEW search surfaces (PLAN items 4-15), where the type filter derives from
#      the `v(`/`i(` prefix and so needs it; THIS dialog has no type filter, so
#      it strips first and matches — and displays — the same stripped list.
#      `wviewer::sig_match` is NOT touched by any of this and stays whole-name
#      anchored (decision 3).
#  (b) THE SORT RUNS ON THE FULL NAMES, BEFORE THE STRIP, exactly as the legacy
#      body did (it `lsort`ed, then stripped inside the loop). The legacy
#      `-decreasing`/`-increasing` mapping is kept LINE FOR LINE — same truth
#      test on `graph_sort`, same throw on a junk value; do NOT collapse it.
#      Because the sort has already happened by the time sig_match is called,
#      sig_match is called with `-sort 0` and MUST NOT be handed `$direction`:
#      that would re-sort the STRIPPED list. Measured — "v(aa)\nmm" with
#      graph_sort 1 displays `mm aa`; sorting the stripped list gives `aa mm`.
#  (c) `.*(?:$pattern).*` is THE COMPAT DEVICE. sig_match's regexp arm is
#      WHOLE-NAME anchored (decision 3), the legacy `regexp $pattern $i` was
#      UNANCHORED. Wrapping the user's pattern makes sig_match compute
#      `^(?:.*(?:$pattern).*)$`, which IS the unanchored semantics — without it,
#      typing `out` returns NOTHING where it returns `about x1.out` today.
#      The non-capturing group is not cosmetic: it keeps a user's alternation
#      whole (`x|y` over {xa ay zz} is {ay xa} with it, {} without). The EMPTY
#      pattern is passed through UNTOUCHED so sig_match's own documented
#      "empty pattern matches everything" short-circuit is what fires.
#  (d) The strip is the legacy `regsub {^v\((.*)\)$}`, NOT `wviewer::sig_bare`.
#      sig_bare strips any `<fn>(...)` wrapper and would put `v1` on screen
#      where the dialog shows `i(v1)`. The trailing `$` is load-bearing too:
#      without it `v(a)x` would become `ax`.
#  (e) RULED CHANGE — an invalid regexp yields {} (settled decision 4), where
#      the legacy `if {$err} {set pattern {}}` showed the ENTIRE signal list.
#  (f) RULED DIVERGENCE (ruling 16, delta 3) — ARE directors and embedded
#      options (`(?i)out`, `***=foo`) are legal only at the very START of an RE,
#      so the (c) wrap turns them into an error and the dialog shows {} where
#      the legacy body matched. ACCEPTED rather than hoisted out of the wrap:
#      vanishingly rare in a signal-name box, and it now fails VISIBLY instead
#      of misbehaving silently. Pinned by GS13 so it cannot drift back unnoticed.
#
# (e) and (f) are the ONLY two permitted on-screen differences from the
# pre-retrofit body; ruling 16 reversed the other two this retrofit had (a bare
# `v` matching every voltage, and `^…$` failing on a wrapped name). All four are
# pinned by GS08/GS12/GS13/GS14 in tests/headless/test_wave_sigsearch.tcl.
#
# ⚠ THAT "ONLY TWO" IS MACHINE-CHECKED, not asserted. `tests/headless/
# test_wave_sigsearch.tcl` carries a DIFFERENTIAL PROPERTY ORACLE (checks
# GSO01-GSO06, driver ruling 17): a FROZEN copy of the pre-retrofit body
# (`git show afdd44a0^:src/xschem.tcl`) is run beside this proc over a generated
# 52-name x 94-pattern matrix in both sort directions — 10,340 comparisons — and
# ZERO differences are permitted beyond (e) and (f), each excluded by its own
# narrow predicate. So a behaviour-changing edit to this proc — the strip regsub,
# the wrap, the sort mapping, the split, the err arm — fails GSO01 with a printed
# name/pattern/got/exp repro, including edits nobody anticipated. If you MEANT to
# change the dialog's behaviour, GSO01 is not an obstacle to route around: it is
# telling you that you need a driver ruling and a third sanctioned difference.
# Do not edit the frozen reference proc to agree with your change.
#
# The strength of that guarantee is BOUNDED, and the bound is measured rather
# than asserted (an earlier revision of this comment said "ANY behaviour-changing
# edit", which was false): for the `v(...)` strip regsub's capture group, ANY
# narrowing that excludes a PRINTABLE ASCII character fails GSO01 — all 95 were
# swept one at a time as `(.*)` -> `([^c]*)`, 95/95 caught. Narrowings that
# exclude only non-printable or non-ASCII characters are NOT caught; that residue
# is stated as item 4 of the oracle's "WHAT THIS ORACLE STILL CANNOT SEE" list
# and ruling 17 deliberately withdrew chasing it.
#
# ⚠ This is the FIRST src/xschem.tcl -> wviewer:: call in the tree, so
# wave_viewer.tcl is now load-bearing for the legacy Graph dialog. It is sourced
# unconditionally -- see the `source ... wave_viewer.tcl` line further down this
# file (a bare line number rots: it has been wrong three times running, because
# every edit above it moves it). Do NOT add an `info procs` fallback: it would
# be an untestable branch.
proc graph_get_signal_list {siglist pattern } {
  global graph_sort
  set direction {-decreasing}
  if {$graph_sort} {set direction {-increasing}}
  # (b) sort the FULL names, then (a)/(d) strip — the stripped list is both the
  # match subject and what goes on screen, as in the legacy body.
  set names {}
  foreach i [lsort $direction -dictionary [split $siglist \n]] {
    regsub {^v\((.*)\)$} $i {\1} i
    lappend names $i
  }
  if {$pattern ne {}} { set pattern ".*(?:$pattern).*" }
  set r [wviewer::sig_match $names $pattern -syntax regexp -case 1 -sort 0]
  if {[lindex $r 0] ne {ok}} { return {} }
  return [lindex $r 1]
}

proc touches {sel tag} {
  set res 0
  scan $sel {%d.%d %d.%d} sel_linestart sel_charstart sel_lineend sel_charend
  scan $tag {%d.%d %d.%d} tag_linestart tag_charstart tag_lineend tag_charend
  set selstart [expr {$sel_linestart * 1000000 + $sel_charstart}]
  set selend [expr {$sel_lineend * 1000000 + $sel_charend}]
  set tagstart [expr {$tag_linestart * 1000000 + $tag_charstart}]
  set tagend [expr {$tag_lineend * 1000000 + $tag_charend}]
  # puts "selstart: $selstart"
  # puts "selend: $selend"
  # puts "tagstart: $tagstart"
  # puts "tagend: $tagend"
  if { ($tagstart >= $selstart && $tagstart <= $selend) ||
       ($tagend >= $selstart && $tagend <= $selend) ||
       ($selstart >= $tagstart && $selstart <= $tagend) ||
       ($selend >= $tagstart && $selend <= $tagend)
     } {
    set res 1
  }
  # puts "touch: returning $res"
  return $res
}

proc set_graph_default_colors {} {
  global graph_selected graph_schname cadlayers
  if { [xschem get schname] ne $graph_schname } return
  set n_nodes [xschem count_items [xschem getprop rect 2 $graph_selected node] "\n" \"]
  set color {}
  for {set i 0} {$i < $n_nodes} { incr i} {
    append color [expr {$i%($cadlayers - 4) + 4}] { }
  }
  xschem setprop -fast rect 2 $graph_selected color $color
  graph_update_nodelist
  xschem draw_graph $graph_selected
}

# change color of selected wave in text widget and redraw graph
# OR
# change color attribute of wave given as parameter, redraw graph
proc graph_change_wave_color {{wave {}}} {
  global graph_sel_color graph_selected graph_schname

  if { [xschem get schname] ne $graph_schname } return
  graph_push_undo
  #  get tag the cursor is on:
  if { $wave eq {}} {
    set sel_range [.graphdialog.center.right.text1 tag ranges sel]
    if {$sel_range ne {}} {
      # puts "sel_range --> $sel_range"
      foreach tag [.graphdialog.center.right.text1 tag names] {
        if {$tag eq {sel}} {continue}
        set tag_range [.graphdialog.center.right.text1 tag ranges $tag]
        # puts "$tag --> $tag_range"

        if { [touches $sel_range $tag_range]} {
          set index [string range $tag 1 end]
          set col  [xschem getprop rect 2 $graph_selected color]
          set col [lreplace $col $index $index  $graph_sel_color]
          xschem setprop -fast rect 2 $graph_selected color $col
        }
      }
      graph_update_nodelist
      xschem draw_graph $graph_selected
    } else {
      set tag [.graphdialog.center.right.text1 tag names insert]
      # if { $tag eq {}} {set tag [.graphdialog.center.right.text1 tag names {insert - 1 char}]}
      if { [regexp {^t} $tag]} {
        set index [string range $tag 1 end]
        set col  [xschem getprop rect 2 $graph_selected color]
        set col [lreplace $col $index $index  $graph_sel_color]
        xschem setprop -fast rect 2 $graph_selected color $col
        graph_update_nodelist
        xschem draw_graph $graph_selected
      }
    }
  # wave to change provided as parameter
  } else {
    set col  [xschem getprop rect 2 $graph_selected color]
    set col [lreplace $col $wave $wave  $graph_sel_color]
    xschem setprop -fast rect 2 $graph_selected color $col
    xschem draw_graph $graph_selected
  }
}

# set txt [xschem getprop rect 2 $n node 2]
# set txt [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}]
# return first and last indexes of nodes in txt
proc graph_tag_nodes {txt} {
  global graph_selected graph_sel_color
  # delete old tags
  if { [winfo exists .graphdialog.center.right.text1] } {
    eval .graphdialog.center.right.text1 tag delete [ .graphdialog.center.right.text1 tag names]
    set col  [xschem getprop rect 2 $graph_selected color]
    set col [string trim $col " \n"]
  }


  set start 0
  # transform escaped newlines into two spaces, so tagging of multiline nodes is simpler
  regsub -all "\\\\\n" $txt {  } txt
  if {[regexp {^tcleval\(} $txt]} {
    set start 8
    regsub {\)[ \n]*$} $txt {} txt
  }
  set regx {("[^"]+")|([^\n]+)}

  set tt {}
  set cc {}
  while {[regexp -indices -start $start $regx $txt idxall]} {
    lappend tt [lindex $idxall 0]
    set ccc [lindex $idxall 1]
    lappend cc $ccc
    set start [expr {$ccc + 1}]
  }
  if { [winfo exists .graphdialog.center.right.text1] } {
    set n 0
    if { $tt ne {} } {
      foreach t $tt c $cc {
        set col_idx [lindex $col $n]
        # add missing colors
        if {$col_idx eq {}} {
          set col_idx $graph_sel_color
          lappend col $graph_sel_color
        }
        set b [lindex $tctx::colors $col_idx]
        .graphdialog.center.right.text1 tag add t$n "1.0 + $t chars" "1.1 + $c chars"
        if { [info tclversion] > 8.4} {
          .graphdialog.center.right.text1 tag configure t$n -background $b -selectbackground grey40
        } else {
          .graphdialog.center.right.text1 tag configure t$n -background $b
        }
        incr n
      }
      # remove excess colors
      set col [lrange $col 0 [expr {$n - 1}]]
    } else {
      set col {}
    }
    xschem setprop -fast rect 2 $graph_selected color $col
  }
  return [list $tt $cc]
}

# tag nodes in text widget with assigned colors
proc graph_update_nodelist {} {
  global graph_selected graph_sel_color graph_schname
  if { [xschem get schname] ne $graph_schname } return
  # tagging nodes in text widget:
  set txt [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}]
  graph_tag_nodes $txt
}

## THE INTAKE FOR A GRAPH RECT ATTRIBUTE, AND THERE IS NO EVALUATOR IN IT.
## Issues 0821 / 0822. A `.sch` is a document people mail each other, so every
## byte of `rawfile=`, `sim_type=` and `autoload=` is untrusted input. This
## proc used to be three inline reads each wrapped in
##     uplevel #0 {subst [xschem getprop rect ...]}
## and (for rawfile) `eval uplevel #0 {subst $rawfile}`. The sink is NOT
## `subst`: `eval`/`uplevel` CONCATENATE their arguments and evaluate the
## result AS A SCRIPT, so the attribute is RE-PARSED -- a `[...]` in it ran
## while the script's own words were being parsed, before `subst` was called
## at all, and a `}` in it closed `subst`'s word and everything after it ran
## as a command. All three fields were measured executing an `exec touch` out
## of a merely-opened schematic.
##
## THE VALUE IS HANDED ON RAW, ON PURPOSE. `rawfile` is consumed only by
## `xschem raw read|switch|table_read`, which land in extra_rawfile()
## (src/save.c), which resolves the path with resolve_rawfile_path()
## (src/util.c) -- the ONE C resolver issue 0812 shipped: a byte scanner that
## expands `$name` / `${name}` / `$ns::name` through Tcl_GetVar2Ex and copies
## every other byte literally. src/draw.c reads the same three attributes with
## get_tok_value() and no substitution at all, so dropping the Tcl pass makes
## this dialog and the renderer see byte-identical values (invariant I1, ONE
## name builder) and makes the route SINGLE-pass, which retires issue 0820's
## double-resolution exposure for it. Do NOT add a resolver here: two
## resolvers that disagree is worse than the bug, because the raw registry is
## keyed by strcmp() on the resolved string (0812 constraint 3).
##
## Consequence, recorded rather than discovered later: a `[...]` command
## substitution in any of the three fields no longer runs, and `$a(1)` means
## "the value of a, then the literal (1)" (0812 decision D2). The shipped
## corpus spells `rawfile=$netlist_dir/<name>.raw` and a bare name, both of
## which still resolve; nothing shipped uses `$env(...)` or a `[...]`.
proc graph_rect_attr {n tok {with_quotes 0}} {
  return [xschem getprop rect 2 $n $tok $with_quotes]
}

proc graph_fill_listbox {} {
  global graph_selected
  set pattern [.graphdialog.center.left.search get]
  set retv {}
  set autoload [graph_rect_attr $graph_selected autoload 2]
  set rawfile [graph_rect_attr $graph_selected rawfile]
  set sim_type [graph_rect_attr $graph_selected sim_type 2]
  ## `string is boolean -strict` because a crafted `autoload=` is not a
  ## boolean and a bare `&& $autoload` would throw out of this proc: a mailed
  ## schematic must not be able to BREAK the Graph dialog either. Same
  ## data-from-a-document class as the injection, one line away from it.
  if {$autoload ne {} && [string is boolean -strict $autoload] && $autoload} {
    set autoload read
  } else {
    set autoload switch
  }
  # puts "graph_fill_listbox: $rawfile $sim_type"
  if {$rawfile ne {}} {
    if {$sim_type eq {table}} {
      set res [xschem raw table_read $rawfile $sim_type]
    } else {
      set res [xschem raw $autoload $rawfile $sim_type]
    }
    if {$res} {
      set retv [graph_get_signal_list [xschem raw_query list] $pattern]
      xschem raw switch_back
    }
    # puts "switch back"
  } elseif {[xschem raw loaded] != -1} {
    set retv [graph_get_signal_list [xschem raw_query list] $pattern]
  }
  .graphdialog.center.left.list1 delete 0 end
  eval .graphdialog.center.left.list1 insert 0 $retv

}

# called from event handlers (OK, KeyRelease, DoubleClick) in graph_edit_properties
proc graph_update_node {node} {
  global graph_selected
  graph_update_nodelist
  # add a backslash before " and \ characters
  # note the double escaping for regsub replace string
  regsub -all {[\\"]} $node {\\&} node_quoted
  graph_push_undo
  xschem setprop -fast rect 2 $graph_selected node $node_quoted
  xschem draw_graph $graph_selected
}

proc graph_update_div {graph_selected div} {
  set divis [.graphdialog.top2.$div get]
  if {[regexp {^[0-9]+$} $divis] && $divis < 1} {
    set divis 1
    .graphdialog.top2.$div delete 0 end
    .graphdialog.top2.$div insert 0 $divis
  }
  graph_push_undo
  xschem setprop rect 2 $graph_selected $div $divis
  xschem draw_graph $graph_selected
}

proc graph_set_linewidth {graph_sel} {
  global graph_linewidth_mult
  set custom_lw [.graphdialog.top.lwe get]
  if {[regexp {^[ \t]*$} $custom_lw]} {
    set custom_lw  $graph_linewidth_mult
  }
  graph_push_undo
  if {$custom_lw != $graph_linewidth_mult} {
    xschem setprop rect 2 $graph_sel linewidth_mult $custom_lw
  } else {
    xschem setprop rect 2 $graph_sel linewidth_mult ;# delete attribute since it is default
  }
}

# `raw_is_loaded {rawfile type}` WAS HERE, AND IS DELIBERATELY GONE.
# Issue 0507, closed by the results batch item 9 -- doc/claude/specs/
# results_selection.md R304c, invariant T-K.
#
# WHAT IT DID WRONG. It answered "is this (rawfile, sim_type) in the registry?"
# by reading `xschem raw info` BY WORD: a word-range over the whole blob, then
# three variables at a time. The blob is LINE-structured -- one
# `<i> <rawfile> <sim_type-or-<NULL>>` line per slot (extra_rawfile() what == 4,
# src/save.c:2264-2277) -- so ONE rawfile path containing a space turned one
# database into two malformed slots and truncated the path.
#
# WHY REMOVED, NOT RE-EXPRESSED. Its four callers were all in the graph dialog
# and ad96e222 replaced every one with `xschem raw loaded`: the ENGINE answers
# this. Nothing has asked in Tcl since. What needs the registry reads it per
# LINE -- wviewer::rawinfo_parse (src/wave_viewer.tcl) via results::list
# (src/results.tcl) -- and read-vs-switch lives in C in `xschem raw select`.
# LINE-NEUTRAL WITH THE PROC IT REPLACES ON PURPOSE: 478 `xschem.tcl:<line>`
# citations point below here; deleting 18 lines would stale every one (L9).
#
# The second reason, from `annotate` (issue 0821 section 4), and it is a
# DIFFERENT defect in the same proc: it carried the evaluator sink
# `catch "uplevel #0 {subst $rawfile}"` -- the same one graph_fill_listbox
# above had -- measured executing a payload on a direct call. Two branches
# deleted this proc for two reasons and neither reason is redundant.
#
# ⚠ THE LINE-NEUTRALITY ABOVE DID NOT SURVIVE THIS MERGE. `annotate` adds
# ~1100 lines to this file, so the 478 `xschem.tcl:<line>` citations L9 was
# protecting are stale regardless of what happens in this block. Re-resolve a
# citation by SYMBOL, not by line, until someone re-shoots them.
proc set_rect_flags {graph_selected} {
      global graph_private_cursor graph_unlocked

      if {$graph_private_cursor} {
        set private_cursor {,private_cursor}
      } else {
        set private_cursor {}
      }
      if {$graph_unlocked} {
        set unlocked {,unlocked}
      } else {
        set unlocked {}
      }
      xschem setprop -fast rect 2 $graph_selected flags "graph$unlocked$private_cursor"
  }

proc graph_set_raw_props {} {
  global graph_selected
  xschem setprop -fast rect 2 $graph_selected rawfile [.graphdialog.center.right.rawentry get]
  xschem setprop -fast rect 2 $graph_selected sim_type [.graphdialog.center.right.list get]
  graph_fill_listbox
}

proc graph_edit_properties {n} {
  global graph_bus graph_sort graph_digital graph_selected graph_sel_color graph_legend
  global graph_vlegend graph_unlocked graph_schname graph_logx graph_logy cadlayers graph_rainbow
  global graph_linewidth_mult graph_change_done has_x graph_dialog_default_geometry
  global graph_autoload graph_private_cursor

  if { ![info exists has_x]} {return}
  set graph_change_done 0
  if { [winfo exists .graphdialog]} {
    set graph_dialog_default_geometry [winfo geometry .graphdialog]
  }
  catch {destroy .graphdialog}
  toplevel .graphdialog -class Dialog ;# -width 1 -height 1
  wm withdraw .graphdialog
  wm transient .graphdialog [xschem get topwindow]
  update idletasks

  set graph_selected $n
  set graph_schname [xschem get schname]
  set_ne graph_sel_color 4
  set_ne graph_sort 0
  set graph_rainbow 0
  if {[xschem getprop rect 2 $n rainbow] == 1} {set graph_rainbow 1}
  set graph_logx 0
  if {[xschem getprop rect 2 $n logx] == 1} {set graph_logx 1}
  set graph_logy 0
  if {[xschem getprop rect 2 $n logy] == 1} {set graph_logy 1}
  set graph_legend 1
  if {[xschem getprop rect 2 $n legend] == 0} {set graph_legend 0}
  set graph_vlegend 0
  if {[xschem getprop rect 2 $n vlegend] == 1} {set graph_vlegend 1}
  set graph_digital 0
  if {[xschem getprop rect 2 $n digital] == 1} {set graph_digital 1}

  if {[regexp {private_cursor} [xschem getprop rect 2 $n flags]]} {
    set graph_private_cursor 1
  } else {
    set graph_private_cursor 0
  }

  if {[regexp {unlocked} [xschem getprop rect 2 $n flags]]} {
    set graph_unlocked 1
  } else {
    set graph_unlocked 0
  }

  ## `string is boolean -strict`: a crafted `autoload=` out of a mailed
  ## schematic is not a boolean, and a bare `&& $autoload` threw
  ## "expected boolean value" HERE -- before the dialog was even built, so the
  ## Graph dialog could not be opened at all on that file. Issues 0821/0822:
  ## a document must not be able to break the tool that reads it. The same
  ## guard is in graph_fill_listbox; both had to change (measured).
  set autoload [xschem getprop rect 2 $n autoload]
  if {$autoload ne {} && [string is boolean -strict $autoload] && $autoload} {
    set graph_autoload 1
  } else {
    set graph_autoload 0
  }

  frame .graphdialog.top
  # another row of buttons
  frame .graphdialog.top2
  frame .graphdialog.top3
  frame .graphdialog.top4
  frame .graphdialog.top5
  panedwindow .graphdialog.center -orient horiz
  frame .graphdialog.bottom
  frame .graphdialog.center.left
  frame .graphdialog.center.right
  .graphdialog.center add .graphdialog.center.left .graphdialog.center.right
  pack .graphdialog.top -side top -fill x
  pack .graphdialog.top2 -side top -fill x
  pack .graphdialog.top3 -side top -fill x
  pack .graphdialog.top4 -side top -fill x
  pack .graphdialog.top5 -side top -fill x
  pack .graphdialog.center -side top -fill both -expand yes
  pack .graphdialog.bottom -side top -fill x
  # center-left frame
  label .graphdialog.center.left.labsearch -text Search:
  entry .graphdialog.center.left.search -width 10
  entry_replace_selection .graphdialog.center.left.search
  button .graphdialog.center.left.add -text Add -command {
    graph_add_nodes
    if { [xschem get schname] eq $graph_schname } {
      graph_update_node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
    }
  }
  button .graphdialog.center.left.del -text Del -command {
    graph_delete_nodes
    if { [xschem get schname] eq $graph_schname } {
      graph_update_node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
    }
  }
  listbox .graphdialog.center.left.list1 -width 20 -height 5 -selectmode extended \
     -yscrollcommand {.graphdialog.center.left.yscroll set} \
     -xscrollcommand {.graphdialog.center.left.xscroll set}
  scrollbar .graphdialog.center.left.yscroll -command {.graphdialog.center.left.list1 yview}
  scrollbar .graphdialog.center.left.xscroll -orient horiz -command {.graphdialog.center.left.list1 xview}

  grid configure .graphdialog.center.left.labsearch -row 0 -column 0
  grid configure .graphdialog.center.left.search -row 0 -column 1 -sticky ew
  grid configure .graphdialog.center.left.add -row 0 -column 2
  grid configure .graphdialog.center.left.del -row 0 -column 3
  grid .graphdialog.center.left.list1 - - - .graphdialog.center.left.yscroll -sticky nsew
  grid .graphdialog.center.left.xscroll - - - -sticky nsew
  grid rowconfig .graphdialog.center.left 0 -weight 0
  grid rowconfig .graphdialog.center.left 1 -weight 1 -minsize 2c
  # grid columnconfig .graphdialog.center.left 0 -weight 1
  grid columnconfig .graphdialog.center.left 1 -weight 1

  # center right frame
  checkbutton .graphdialog.center.right.autoload -text {Auto load}  -variable graph_autoload \
    -command {
      if {$graph_autoload} {
        xschem setprop -fast rect 2 $graph_selected autoload 1
      } else {
        xschem setprop -fast rect 2 $graph_selected autoload 0
      }
    }
  label .graphdialog.center.right.lab2 -text {    Sim type:}
  if { [info tclversion] > 8.4} {
    ttk::combobox .graphdialog.center.right.list \
      -values {dc ac tran op sp spectrum noise constants table}  -width 9
  } else {
    entry .graphdialog.center.right.list -width 4
    entry_replace_selection .graphdialog.center.right.list
  }
  if { [info tclversion] > 8.4} {
    bind .graphdialog.center.right.list <<ComboboxSelected>> {
      xschem setprop -fast rect 2 $graph_selected sim_type [.graphdialog.center.right.list get]
      graph_fill_listbox
    }
    if { [xschem getprop rect 2 $graph_selected sim_type 2] ne {}} {
      .graphdialog.center.right.list set [xschem getprop rect 2 $graph_selected sim_type 2]
    } else {
      .graphdialog.center.right.list set {}
    }
  } else {
    .graphdialog.center.right.list delete 0 end
    if { [xschem getprop rect 2 $graph_selected sim_type 2] ne {}} {
      .graphdialog.center.right.list insert 0 [xschem getprop rect 2 $graph_selected sim_type 2]
    } else {
      .graphdialog.center.right.list insert 0 {}
    }
  }

  bind .graphdialog.center.right.list <KeyRelease> {
    xschem setprop -fast rect 2 $graph_selected sim_type [.graphdialog.center.right.list get]
    graph_fill_listbox
  }


  entry .graphdialog.center.right.rawentry -width 20
  entry_replace_selection .graphdialog.center.right.rawentry
  button .graphdialog.center.right.rawbut -text {Raw file:} -command {
    regsub {/$} $netlist_dir {} netlist_dir
   .graphdialog.center.right.rawentry delete 0 end
   .graphdialog.center.right.rawentry insert 0 \
     [string map [list $netlist_dir {$netlist_dir}] [select_raw .graphdialog]]
    graph_set_raw_props
  }

  bind .graphdialog.center.right.rawentry <KeyRelease> graph_set_raw_props
  bind .graphdialog.center.right.rawentry <Leave> graph_set_raw_props

  .graphdialog.center.right.rawentry insert 0 [xschem getprop rect 2 $graph_selected rawfile 2]
  .graphdialog.center.right.rawentry xview moveto 1
  text .graphdialog.center.right.text1 -undo 1 -wrap none -width 50 -height 5 -background grey90 -fg black \
     -insertbackground grey40 -exportselection 1 \
     -yscrollcommand {.graphdialog.center.right.yscroll set} \
     -xscrollcommand {.graphdialog.center.right.xscroll set}
  scrollbar .graphdialog.center.right.yscroll -command {.graphdialog.center.right.text1 yview}
  scrollbar .graphdialog.center.right.xscroll -orient horiz -command {.graphdialog.center.right.text1 xview}

  grid .graphdialog.center.right.autoload \
       .graphdialog.center.right.lab2 .graphdialog.center.right.list \
       .graphdialog.center.right.rawbut  .graphdialog.center.right.rawentry -
  grid configure .graphdialog.center.right.rawentry -sticky ew
  grid .graphdialog.center.right.text1 - - - - .graphdialog.center.right.yscroll -sticky nsew
  grid .graphdialog.center.right.xscroll - - - - - -sticky ew
  grid rowconfig .graphdialog.center.right 0 -weight 0
  grid rowconfig .graphdialog.center.right 1 -weight 1 -minsize 3c
  grid rowconfig .graphdialog.center.right 2 -weight 0
  grid columnconfig .graphdialog.center.right 0 -weight 0
  grid columnconfig .graphdialog.center.right 1 -weight 0
  grid columnconfig .graphdialog.center.right 2 -weight 0
  grid columnconfig .graphdialog.center.right 3 -weight 0
  grid columnconfig .graphdialog.center.right 4 -weight 1
  grid columnconfig .graphdialog.center.right 5 -weight 0

  # bottom frame
  button .graphdialog.bottom.cancel -padx 1 -borderwidth 1 -pady 0 -text Cancel -command {
    set graph_dialog_default_geometry [winfo geometry .graphdialog]
    destroy .graphdialog
    set graph_selected {}
    set graph_schname {}
  }
  button .graphdialog.bottom.ok -padx 1 -borderwidth 1 -pady 0 -text OK -command {
    if { [xschem get schname] eq $graph_schname } {
      graph_push_undo
      graph_update_node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
      xschem setprop -fast rect 2 $graph_selected x1 [.graphdialog.top3.xmin get]
      xschem setprop -fast rect 2 $graph_selected x2 [.graphdialog.top3.xmax get]
      xschem setprop -fast rect 2 $graph_selected y1 [.graphdialog.top3.ymin get]
      xschem setprop -fast rect 2 $graph_selected y2 [.graphdialog.top3.ymax get]
      set_rect_flags $graph_selected
    }
    set graph_dialog_default_geometry [winfo geometry .graphdialog]
    destroy .graphdialog
    set graph_selected {}
    set graph_schname {}
  }
  button .graphdialog.bottom.apply -padx 1 -borderwidth 1 -pady 0 -text Apply -command {
    if { [xschem get schname] eq $graph_schname } {
      graph_push_undo
      graph_update_node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
      xschem setprop -fast rect 2 $graph_selected x1 [.graphdialog.top3.xmin get]
      xschem setprop -fast rect 2 $graph_selected x2 [.graphdialog.top3.xmax get]
      xschem setprop -fast rect 2 $graph_selected y1 [.graphdialog.top3.ymin get]
      xschem setprop -fast rect 2 $graph_selected y2 [.graphdialog.top3.ymax get]
      set_rect_flags $graph_selected
    }
  }

  # top packs
  pack .graphdialog.bottom.ok -side left
  pack .graphdialog.bottom.apply -side left
  pack .graphdialog.bottom.cancel -side left

  for {set i 0} {$i <= $cadlayers} {incr i} {
    if {$i == $cadlayers } {
      button .graphdialog.top4.r$i -padx 1 -borderwidth 1 -pady 0 \
        -command "set_graph_default_colors" \
        -text {AUTO SET}
    } else {
      radiobutton .graphdialog.top4.r$i -value $i -background [lindex $tctx::colors $i] \
        -variable graph_sel_color -command graph_change_wave_color \
        -selectcolor white -foreground black
    }
    pack .graphdialog.top4.r$i -side left
  }

  checkbutton .graphdialog.top5.legend -text {Legend} -variable graph_legend -indicatoron 1 \
    -command {
       if { [xschem get schname] eq $graph_schname } {
         graph_push_undo
         xschem setprop -fast rect 2 $graph_selected legend $graph_legend
         xschem draw_graph $graph_selected
       }
     }

  # top2 frame
  checkbutton .graphdialog.top5.vlegend -text {V. legend} -variable graph_vlegend -indicatoron 1 \
    -command { 
       if { [xschem get schname] eq $graph_schname } {
         graph_push_undo
         xschem setprop -fast rect 2 $graph_selected vlegend $graph_vlegend
         xschem draw_graph $graph_selected
       }
     } 

  label .graphdialog.top2.labunitx -text {X units}
  spinbox .graphdialog.top2.unitx -values {f p n u m 1 k M G T} -width 2 \
   -command {
      graph_push_undo
      xschem setprop rect 2 $graph_selected unitx [.graphdialog.top2.unitx get]
      xschem draw_graph $graph_selected
    }

  label .graphdialog.top2.labunity -text {  Y units}
  spinbox .graphdialog.top2.unity -values {f p n u m 1 k M G T} -width 2 \
   -command {
      graph_push_undo
      xschem setprop rect 2 $graph_selected unity [.graphdialog.top2.unity get]
      xschem draw_graph $graph_selected
    }

  label .graphdialog.top2.labdivx -text {  X div.}
  entry .graphdialog.top2.divx -width 2
  entry_replace_selection .graphdialog.top2.divx
  bind .graphdialog.top2.divx <KeyRelease> {
    graph_update_div $graph_selected divx
  }

  label .graphdialog.top2.labdivy -text {  Y div.}
  entry .graphdialog.top2.divy -width 2
  entry_replace_selection .graphdialog.top2.divy
  bind .graphdialog.top2.divy <KeyRelease> {
    graph_update_div $graph_selected divy
  }

  label .graphdialog.top2.labsubdivx -text {  X subdiv.}
  entry .graphdialog.top2.subdivx  -width 2
  entry_replace_selection .graphdialog.top2.subdivx
  bind .graphdialog.top2.subdivx <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected subdivx [.graphdialog.top2.subdivx get]
    xschem draw_graph $graph_selected
  }

  label .graphdialog.top2.labsubdivy -text {  Y subdiv.}
  entry .graphdialog.top2.subdivy -width 2
  entry_replace_selection .graphdialog.top2.subdivy
  bind .graphdialog.top2.subdivy <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected subdivy [.graphdialog.top2.subdivy get]
    xschem draw_graph $graph_selected
  }

  label .graphdialog.top2.labsweep -text {  Sweep}
  entry .graphdialog.top2.sweep -width 10
  entry_replace_selection .graphdialog.top2.sweep

  label .graphdialog.top2.labmode -text {Mode}
  if  { [info tclversion] > 8.4} {
    ttk::combobox .graphdialog.top2.mode -values {Line HistoV HistoH} -width 6
    bind .graphdialog.top2.mode <<ComboboxSelected>> {
      graph_push_undo
      xschem setprop rect 2 $graph_selected mode [.graphdialog.top2.mode get]
      xschem draw_graph $graph_selected
    }
  } else {
    spinbox .graphdialog.top2.mode -values {Line HistoV HistoH} -width 6 \
     -command {
        graph_push_undo
        xschem setprop rect 2 $graph_selected mode [.graphdialog.top2.mode get]
        xschem draw_graph $graph_selected
      }
  }

  # bind .graphdialog.top2.sweep <KeyRelease> {
  #   graph_push_undo
  #   xschem setprop rect 2 $graph_selected sweep [.graphdialog.top2.sweep get]
  #   xschem draw_graph $graph_selected
  # }

  bind .graphdialog.top2.sweep <Leave> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected sweep [.graphdialog.top2.sweep get]
    xschem draw_graph $graph_selected
  }

  .graphdialog.top2.sweep insert 0 [xschem getprop rect 2 $graph_selected sweep]

  set graph_divx [xschem getprop rect 2 $graph_selected divx]
  if {$graph_divx eq {}} { set graph_divx 5}
  .graphdialog.top2.divx insert 0 $graph_divx

  set graph_divy [xschem getprop rect 2 $graph_selected divy]
  if {$graph_divy eq {}} { set graph_divy 5}
  .graphdialog.top2.divy insert 0 $graph_divy

  set graph_subdivx [xschem getprop rect 2 $graph_selected subdivx]
  if {$graph_subdivx eq {}} { set graph_subdivx 1}
  .graphdialog.top2.subdivx insert 0 $graph_subdivx

  set graph_subdivy [xschem getprop rect 2 $graph_selected subdivy]
  if {$graph_subdivy eq {}} { set graph_subdivy 1}
  .graphdialog.top2.subdivy insert 0 $graph_subdivy

  set graph_unitx [xschem getprop rect 2 $graph_selected unitx]
  if {$graph_unitx eq {}} { set graph_unitx 1}
  .graphdialog.top2.unitx set $graph_unitx

  set graph_unity [xschem getprop rect 2 $graph_selected unity]
  if {$graph_unity eq {}} { set graph_unity 1}
  .graphdialog.top2.unity set $graph_unity

  set graph_mode [xschem getprop rect 2 $graph_selected mode]
  if {$graph_mode eq {}} { set graph_mode Line}
  .graphdialog.top2.mode set $graph_mode

  label .graphdialog.top5.legendlabmag -text { Legend mag:}
  entry .graphdialog.top5.legendmag -width 4
  entry_replace_selection .graphdialog.top5.legendmag
  bind .graphdialog.top5.legendmag <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected legendmag [.graphdialog.top5.legendmag get]
    xschem draw_graph $graph_selected
  }

  label .graphdialog.top5.xlabmag -text { X lab mag:}
  entry .graphdialog.top5.xmag -width 4
  entry_replace_selection .graphdialog.top5.xmag
  bind .graphdialog.top5.xmag <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected xlabmag [.graphdialog.top5.xmag get]
    xschem draw_graph $graph_selected
  } 

  label .graphdialog.top5.ylabmag -text { Y lab mag:}
  entry .graphdialog.top5.ymag -width 4
  entry_replace_selection .graphdialog.top5.ymag
  bind .graphdialog.top5.ymag <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected ylabmag [.graphdialog.top5.ymag get]
    xschem draw_graph $graph_selected
  }

  pack .graphdialog.top2.labunitx .graphdialog.top2.unitx \
       .graphdialog.top2.labunity .graphdialog.top2.unity -side left

  pack .graphdialog.top5.legend \
       .graphdialog.top5.vlegend .graphdialog.top5.legendlabmag .graphdialog.top5.legendmag \
       .graphdialog.top5.xlabmag .graphdialog.top5.xmag .graphdialog.top5.ylabmag .graphdialog.top5.ymag \
       -side left

  pack .graphdialog.top2.labdivx .graphdialog.top2.divx \
       .graphdialog.top2.labdivy .graphdialog.top2.divy \
       .graphdialog.top2.labsubdivx .graphdialog.top2.subdivx \
       .graphdialog.top2.labsubdivy .graphdialog.top2.subdivy -side left
  pack .graphdialog.top2.labmode .graphdialog.top2.mode .graphdialog.top2.labsweep -side left
  pack .graphdialog.top2.sweep -side left -fill x -expand yes

  # top frame
  checkbutton .graphdialog.top.bus -text Bus -padx 2 -variable graph_bus
  checkbutton .graphdialog.top.incr -text {Incr. sort} -variable graph_sort -indicatoron 1 \
    -command graph_fill_listbox
  checkbutton .graphdialog.top.rainbow -text {Rainbow col.} -variable graph_rainbow \
    -command {
       if { [xschem get schname] eq $graph_schname } {
         graph_push_undo
         xschem setprop -fast rect 2 $graph_selected rainbow $graph_rainbow
         xschem draw_graph $graph_selected
       }
     }
  label .graphdialog.top.lw -text "  Line width:"
  entry .graphdialog.top.lwe -width 4
  entry_replace_selection .graphdialog.top.lwe
  bind .graphdialog.top.lwe <KeyRelease> {
    graph_set_linewidth $graph_selected
    xschem draw_graph $graph_selected
  }
  set custom_lw [xschem getprop rect 2 $n linewidth_mult]
  if {[regexp {^[ \t]*$} $custom_lw]} {
    .graphdialog.top.lwe insert 0 $graph_linewidth_mult
  } else {
    .graphdialog.top.lwe insert 0 $custom_lw
  }

  label .graphdialog.top.labdset -text {  Dataset}
  entry .graphdialog.top.dset -width 4
  entry_replace_selection .graphdialog.top.dset
  bind .graphdialog.top.dset <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected dataset [.graphdialog.top.dset get]
    xschem draw_graph $graph_selected
  }
  .graphdialog.top.dset insert 0 [xschem getprop rect 2 $graph_selected dataset]

  checkbutton .graphdialog.top.priv_curs -text {Priv. Cursor} -variable graph_private_cursor \
  -command {set_rect_flags $graph_selected }

  checkbutton .graphdialog.top.unlocked -text {Unlock. X axis} -variable graph_unlocked \
  -command {set_rect_flags $graph_selected }

  checkbutton .graphdialog.top.dig -text {Digital} -variable graph_digital -indicatoron 1 \
    -command {
       if { [xschem get schname] eq $graph_schname } {
         graph_push_undo
         xschem setprop -fast rect 2 $graph_selected digital $graph_digital
         xschem draw_graph $graph_selected
       }
     }
  label .graphdialog.top3.xlabmin -text { X min:}
  entry .graphdialog.top3.xmin -width 7
  entry_replace_selection .graphdialog.top3.xmin
  bind .graphdialog.top3.xmin <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected x1 [.graphdialog.top3.xmin get]
    xschem draw_graph $graph_selected
  }
  label .graphdialog.top3.xlabmax -text { X max:}
  entry .graphdialog.top3.xmax -width 7
  entry_replace_selection .graphdialog.top3.xmax
  bind .graphdialog.top3.xmax <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected x2 [.graphdialog.top3.xmax get]
    xschem draw_graph $graph_selected
  }


  label .graphdialog.top3.ylabmin -text { Y min:}
  entry .graphdialog.top3.ymin -width 7
  entry_replace_selection .graphdialog.top3.ymin
  bind .graphdialog.top3.ymin <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected y1 [.graphdialog.top3.ymin get]
    xschem draw_graph $graph_selected
  }

  label .graphdialog.top3.ylabmax -text { Y max:}
  entry .graphdialog.top3.ymax -width 7
  entry_replace_selection .graphdialog.top3.ymax
  bind .graphdialog.top3.ymax <KeyRelease> {
    graph_push_undo
    xschem setprop rect 2 $graph_selected y2 [.graphdialog.top3.ymax get]
    xschem draw_graph $graph_selected
  }


  pack .graphdialog.top.incr -side left
  pack .graphdialog.top.bus -side left
  pack .graphdialog.top.priv_curs -side left
  pack .graphdialog.top.dig -side left
  pack .graphdialog.top.unlocked -side left
  pack .graphdialog.top.rainbow -side left
  pack .graphdialog.top.lw -side left
  pack .graphdialog.top.lwe -side left
  pack .graphdialog.top.labdset -side left
  pack .graphdialog.top.dset -side left
  .graphdialog.top3.ymin insert 0 [xschem getprop rect 2 $graph_selected y1]
  .graphdialog.top3.ymax insert 0 [xschem getprop rect 2 $graph_selected y2]
  .graphdialog.top3.xmin insert 0 [xschem getprop rect 2 $graph_selected x1]
  .graphdialog.top3.xmax insert 0 [xschem getprop rect 2 $graph_selected x2]

  set tmp [xschem getprop rect 2 $graph_selected xlabmag]
  if {$tmp eq {}} { set tmp 1.0}
  .graphdialog.top5.xmag insert 0 $tmp

  set tmp [xschem getprop rect 2 $graph_selected ylabmag]`
  if {$tmp eq {}} { set tmp 1.0}
  .graphdialog.top5.ymag insert 0 $tmp

  set tmp [xschem getprop rect 2 $graph_selected legendmag]
  if {$tmp eq {}} { set tmp 1.0}
  .graphdialog.top5.legendmag insert 0 $tmp

  # top3 frame
  set graph_rainbow [xschem getprop rect 2 $graph_selected rainbow]
  set graph_logx [xschem getprop rect 2 $graph_selected logx]
  set graph_logy [xschem getprop rect 2 $graph_selected logy]
  if { $graph_rainbow eq {} } { set graph_rainbow 0 }
  if { $graph_logx eq {} } { set graph_logx 0 }
  if { $graph_logy eq {} } { set graph_logy 0 }
  checkbutton .graphdialog.top3.logx -padx 2 -text {Log X} -variable graph_logx \
     -command {
       if { [xschem get schname] eq $graph_schname } {
         graph_push_undo
         xschem setprop -fast rect 2 $graph_selected logx $graph_logx
         if { $graph_logx eq 1} {
           graph_push_undo
           xschem setprop -fast rect 2 $graph_selected subdivx 8
           .graphdialog.top2.subdivx delete 0 end
           .graphdialog.top2.subdivx insert 0 8
           xschem setprop rect 2 $graph_selected fullxzoom
           xschem setprop rect 2 $graph_selected fullyzoom
         } else {
           graph_push_undo
           xschem setprop -fast rect 2 $graph_selected subdivx 4
           .graphdialog.top2.subdivx delete 0 end
           .graphdialog.top2.subdivx insert 0 4
           xschem setprop rect 2 $graph_selected fullxzoom
           xschem setprop rect 2 $graph_selected fullyzoom
         }
         xschem draw_graph $graph_selected
       }
     }

  checkbutton .graphdialog.top3.logy -text {Log Y} -variable graph_logy \
     -command {
       if { [xschem get schname] eq $graph_schname } {
         graph_push_undo
         xschem setprop -fast rect 2 $graph_selected logy $graph_logy
         if { $graph_logy eq 1} {
           graph_push_undo
           xschem setprop -fast rect 2 $graph_selected subdivy 8
           .graphdialog.top2.subdivy delete 0 end
           .graphdialog.top2.subdivy insert 0 8
           xschem setprop rect 2 $graph_selected fullyzoom
         } else {
           graph_push_undo
           xschem setprop -fast rect 2 $graph_selected subdivy 4
           .graphdialog.top2.subdivy delete 0 end
           .graphdialog.top2.subdivy insert 0 4
           xschem setprop rect 2 $graph_selected fullyzoom
         }
         xschem draw_graph $graph_selected
       }
     }
  pack .graphdialog.top3.logx .graphdialog.top3.logy \
   .graphdialog.top3.xlabmin .graphdialog.top3.xmin .graphdialog.top3.xlabmax .graphdialog.top3.xmax \
   .graphdialog.top3.ylabmin .graphdialog.top3.ymin .graphdialog.top3.ylabmax .graphdialog.top3.ymax \
   -fill x -expand yes -side left

  pack .graphdialog.top5.xlabmag .graphdialog.top5.xmag .graphdialog.top5.ylabmag .graphdialog.top5.ymag \
    -side left
  # binding
  bind .graphdialog.center.left.search <KeyRelease> {
    graph_fill_listbox
  }
  bind .graphdialog.center.left.list1 <Double-Button-1> {
    graph_add_nodes
    if { [xschem get schname] eq $graph_schname } {
      graph_update_node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
    }
  }

  bind .graphdialog.center.right.text1 <KeyRelease> {
    if { [xschem get schname] eq $graph_schname } {
      graph_update_node [string trim [.graphdialog.center.right.text1 get 1.0 {end - 1 chars}] " \n"]
    }
  }
  bind .graphdialog <Control-Return> {
    .graphdialog.bottom.ok invoke
  }
  bind .graphdialog <Escape> {
    .graphdialog.bottom.cancel invoke
  }
  wm protocol .graphdialog  WM_DELETE_WINDOW {
    .graphdialog.bottom.cancel invoke
  }
  # fill data in left listbox
  graph_fill_listbox

  # fill data in right textbox
  set plotted_nodes [xschem getprop rect 2 $n node 2]
  if {[string length $plotted_nodes] > 0 && [string index $plotted_nodes end] ne "\n"} {append plotted_nodes \n}
  .graphdialog.center.right.text1 insert 1.0 $plotted_nodes
  graph_update_nodelist
  # add stuff in textbox at end of line + 1 char (after newline)
  # .graphdialog.center.right.text1 insert {insert lineend + 1 char} foo\n
  # tkwait window .graphdialog
  wm deiconify .graphdialog
  if {$graph_dialog_default_geometry ne {}} { wm geometry .graphdialog $graph_dialog_default_geometry}
}

proc graph_show_measure {{action show}} {
  global measure_id measure_text has_x

  if {![info exists has_x]} return;
  set_ne measure_text "y=\nx="
  if { [info exists measure_id] } {
    after cancel $measure_id
    unset measure_id
  }
  destroy .measure
  if {$action eq {stop}} { return }
  set measure_id [after 400 {
    unset measure_id
    toplevel .measure -background {}
    label .measure.lab -text $measure_text -background black -fg yellow -justify left
    pack .measure.lab
    wm overrideredirect .measure 1
    wm geometry .measure +[expr {[winfo pointerx .measure] +10}]+[expr {[winfo pointery .measure] -8}]
  }]
}

# launch a terminal shell, if 'curpath' is given set path to 'curpath'
proc get_shell { {curpath {}} } {
 global netlist_dir debug_var
 global  terminal

 regsub {/$} $netlist_dir {} netlist_dir
 set save [pwd]
 if { $curpath ne {} } {
   cd $curpath
   eval execute 0 $terminal
 } else {
   eval execute 0 $terminal
 }
 cd $save
}

proc edit_netlist {netlist } {
 global netlist_dir debug_var
 global editor terminal OS

 regsub {/$} $netlist_dir {} netlist_dir
 set netlist_type [xschem get netlist_type]

 if { [regexp vim $editor] } { set ftype "-c \":set filetype=$netlist_type\"" } else { set ftype {} }
 if { [set_netlist_dir 0] ne "" } {
   if {![editor_exists]} {
     # no external editor available: internal text window with a Save button
     textwindow [file join $netlist_dir $netlist]
     return {}
   }
   set save [pwd]
   cd $netlist_dir
   if {$OS == "Windows"} {
     set cmd "$editor \"${netlist}\""
     eval exec $cmd &
   } else {
     eval execute 0 $editor $ftype  \"${netlist}\"
   }
   cd $save
 }
 return {}
}


# 20180926
# global_initdir should be set to:
#   INITIALLOADDIR  for load
#   INITIALINSTDIR  for instance placement
# ext:  .sch or .sym or .sch.sym or .sym.sch
#
proc save_file_dialog { msg ext global_initdir {initialf {}} {overwrt 1} } {
  upvar #0 $global_initdir initdir
  set temp $initdir
  if { $initialf ne {}} {
    set initialdir [file dirname $initialf]
    set initialf [file tail $initialf]
  } else {
    set initialdir $initdir
    set initialf {}
  }
  set initdir $initialdir
  set r [load_file_dialog $msg $ext $global_initdir 0 $overwrt $initialf]
  set initdir $temp
  return $r
}

# Make a freshly-opened NEW top-level WINDOW full-zoom correctly once it has settled to its
# real on-screen size. A descend draws into the new window before it has processed its queued
# Map/Configure events, so that draw used a transient geometry -- the window comes up blank /
# grid-only / off-screen until a manual zoom-full (F). issue 0035/0037. Two parts:
#  1. Arm pending_fullzoom: if the WM delivers a settling ConfigureNotify, resetwin() performs
#     the zoom_full() against the real size immediately (the fast path on a normal X server).
#  2. A deferred backstop: some WMs (notably WSLg) do NOT send a settling Configure on open --
#     the window just stays blank until the user resizes it (which the reporter confirmed
#     fixes it). So once the window is realized at a sane size, force the same work the
#     Configure path / a manual resize would do (`xschem resetwin` -> re-read geometry +
#     deferred zoom_full). Retries until the window is mapped, then self-terminates; if a real
#     Configure already fit it (pending cleared) it is a no-op, so it never fights the WM or
#     overrides a later user zoom.
# Only for real WINDOWS: a new TAB shares the already-sized main canvas and has no race (and
# arming it would cause a spurious full-zoom on the next user resize).
proc newwin_defer_fullzoom {win} {
  global has_x
  if { ![info exists has_x] || !$has_x } return   ;# no geometry race without X
  xschem set pending_fullzoom 1
  after 120 [list _newwin_fit_fullzoom $win 0]
}
proc _newwin_fit_fullzoom {win tries} {
  if {![winfo exists $win]} return
  # Act only while this window is still the armed, active context. If a real Configure already
  # fit it (pending cleared), or the user has moved on, there is nothing to do.
  if {[xschem get current_win_path] ne $win} return
  if {[xschem get pending_fullzoom] == 0} return
  # Wait until the window is actually realized with a real size, else our zoom_full would use
  # the same transient geometry the descend already did. Retry briefly, then give up (the
  # pending arm still rides any eventual Configure).
  if {[winfo ismapped $win] && [winfo width $win] > 1 && [winfo height $win] > 1} {
    # Pass Tk's known canvas size through: a just-mapped window can still report a transient
    # 1x1 via XGetWindowAttributes, which would defeat resetwin's deferred-zoom gate.
    xschem resetwin [winfo width $win] [winfo height $win]
  } elseif {$tries < 25} {
    after 120 [list _newwin_fit_fullzoom $win [expr {$tries + 1}]]
  }
}

# Force a window to repaint after a load that was initiated while the window did NOT
# have focus -- e.g. opened from the persistent Library Manager dialog. WSLg repaints
# a window only after it processes an X event for it, so such a load leaves the canvas
# blank (and its renamed tab stale) until the user moves the pointer in / activates it,
# even though the data, draw(), tab name and title are all already correct (issue 0052).
# Do the same work a resize/expose would do -- xschem resetwin: recreate the backing
# pixmap + redraw (performing the armed full-zoom if one is pending) -- from a timer, so
# it runs in the event loop (which is what makes WSLg flush). Retries until the window is
# realized, then stops. Unlike _newwin_fit_fullzoom this does NOT require a pending
# full-zoom, so it also repaints an in-place reuse load (untitled-reuse) where nothing is
# zoom-pending and the load already fit the view. Cheap, invisible no-op on a normal X
# server (the window already painted).
proc force_window_repaint {win {tries 0}} {
  global has_x
  if { ![info exists has_x] || !$has_x } return
  if {![winfo exists $win]} return
  # only act while this window is still the active context (the user may have moved on)
  if {[xschem get current_win_path] ne $win} return
  if {[winfo ismapped $win] && [winfo width $win] > 1 && [winfo height $win] > 1} {
    xschem resetwin [winfo width $win] [winfo height $win]
  } elseif {$tries < 25} {
    after 120 [list force_window_repaint $win [expr {$tries + 1}]]
  }
}

# Raise an already-open top-level to the front. On WSLg/Weston this is genuinely hard: that WM
# applies stacking ONLY at map time, so a plain `raise`, the EWMH `_NET_ACTIVE_WINDOW` message
# (every source indication + a real timestamp) and `_NET_WM_STATE_ABOVE` are ALL ignored once a
# window is mapped (exhaustively verified -- see doc/claude/issues/0054 and its probes). The one
# thing that brings a mapped window forward is to re-MAP it (withdraw + deiconify): a fresh map
# re-runs the WM's stacking.
#
# The unavoidable cost is a ~32px North-West CREEP per raise: on each map this WM computes the
# new client position as (previous position - 32) and IGNORES any geometry we request -- proven
# by re-mapping to a fixed +X+Y every cycle and watching winfo rootx still sink -32 while
# `wm geometry` falsely echoed the requested value. No Tk- or X-level trick stops it
# (`positionfrom user`, pre-compensation, post-map geometry set, measure-and-correct -- all
# failed). The user chose raise-with-creep over no-raise. Keep it to a SINGLE re-map: the
# earlier measure/double-remap variant fired a second map on alternating raises, which read as
# the Library Manager "disappearing and reappearing every other time". Dead ends that must NOT
# come back: `-topmost` toggle (no drift but no raise), `wm iconify` (stuck minimized in tray),
# a user-set flag. The trailing `xschem activate_window` (_NET_ACTIVE_WINDOW) is a no-op on
# Weston but helps real EWMH WMs / the title-bar active tint. Callers add their own focus. (0054)
# ⚠ issue 0843: A DROPPED RE-MAP USED TO LOSE THE WINDOW OUTRIGHT, and nothing
# noticed. The mapped arm below is `wm withdraw` + `wm deiconify` -- the WSLg
# idiom of issue 0054, because a plain `raise` is an inert no-op there once a
# window is mapped. But issue 0616 already records that that WM is *documented
# to DROP a re-map*, and the withdraw is not conditional on the deiconify
# succeeding: withdraw always works, deiconify may not, and the net effect is a
# window the user was looking at a moment ago that is simply GONE.
#
# The user hit it twice on `Session > Design Window`, which passes the default
# `always` raise_mode precisely because it is the documented recovery for a
# missing window -- so the one command whose job is to bring a window back was
# the one most likely to make one disappear.
#
# VERIFY, DEFERRED. Not a synchronous check: `winfo ismapped` reflects Tk's view
# of the last MapNotify, so an immediate read races the server's reply and would
# false-negative on a re-map that is merely in flight. And an `update` here would
# re-enter -- this proc is called from menu commands, focus handlers and the
# viewer open path. `after` is the idiom the surrounding code already uses for
# exactly this (ase_window.tcl's `after 120 force_window_repaint`, issue 0052).
#
# The recovery is deliberately dumb -- deiconify again, then `wm state normal`
# -- because the failure being recovered from is the WM ignoring a request, and
# the only useful response to that is to ask again.
proc _remap_verify {top {tries 2}} {
  if {![winfo exists $top]} return
  if {[winfo ismapped $top]} return
  catch { wm deiconify $top }
  catch { wm state $top normal }
  catch { raise $top }
  if {$tries > 1} { after 250 [list _remap_verify $top [expr {$tries - 1}]] }
}

# ⚠ SPLIT IN TWO, ISSUE 1340, RULING DD-6, AND THE SPLIT IS THE POINT.
# The Results Display Window (src/rdw.tcl) needs everything above -- the WSLg
# re-map, the creep note, issue 0843's deferred recovery -- and must NOT have
# the last line. The user's words: "the RDW needs to be raised (no need to
# focus, just raise), just as the Library Manager is raised when one does
# Ctrl-Alt-S". `xschem activate_window` sets _NET_ACTIVE_WINDOW, which IS
# activation: on a real EWMH WM it takes the keyboard off the schematic the
# user is working on, and the grammar that fills the RDW (bare 1/2/3/4 and the
# command mode's Escape) lives on the CANVAS, so a stolen focus leaves a mode
# the user cannot leave (rdw::_focus_canvas records the same failure).
#
# ⚠ SO THE LAST LINE MOVED, IT WAS NOT DELETED. Deleting it satisfies every
# RDW row and silently stops the Library Manager, the CIW, create_instance,
# copy_form, save_as_form, the wave viewer, ASE and alt2_toggle_view taking the
# focus they ARE entitled to -- fourteen call sites, on a path no RDW suite
# walks. Rows RA5 (test_rdw_keys_1245, behavioural) and RH2
# (test_rdw_window_1245, headless) are the fence.
#
# Callers that want the raise WITHOUT the activation call `raise_toplevel`
# directly; every pre-existing caller keeps calling `raise_activate_toplevel`
# and its behaviour is unchanged, line for line.
proc raise_toplevel {top} {
  global has_x
  if { ![info exists has_x] || !$has_x } return
  if {![winfo exists $top]} return
  if {[winfo ismapped $top]} {
    set geo [wm geometry $top]
    wm withdraw $top
    wm deiconify $top
    catch { wm geometry $top $geo }   ;# best-effort; this WM ignores it for client placement
    after 150 [list _remap_verify $top]   ;# issue 0843: the withdraw is not undone by a dropped deiconify
  } else {
    catch { wm deiconify $top }       ;# never mapped / withdrawn: a deiconify maps + raises it
    after 150 [list _remap_verify $top]   ;# issue 0843: same request, same WM, same risk
  }
  raise $top
}

# The two guards are repeated rather than inherited from `raise_toplevel`'s
# early returns: `winfo id` on a destroyed window RAISES, and the pre-split
# proc never reached that line in either case.
proc raise_activate_toplevel {top} {
  global has_x
  if { ![info exists has_x] || !$has_x } return
  if {![winfo exists $top]} return
  raise_toplevel $top
  catch { xschem activate_window [winfo id $top] }
}

# A new-window descend reloads the parent from DISK, so any UNSAVED edits in the source window
# (e.g. an instance just added but not saved) are missing from the new window -- and a descend
# into such a freshly-added instance then no-ops, leaving the new window on the stale parent
# (wrong title + wrong schematic). issue 0037. Bridge the edits through the cell's "~" autosave
# backup: persist them from the source here (returns the source cell path, or "" if nothing to
# carry), ...
proc newwin_capture_unsaved {} {
  if { ![xschem get modified] } { return {} }
  xschem backup write          ;# write <cell>~.sch with the current in-memory content
  return [xschem get schname]
}
# ... then reload them into the just-opened new window (same cell -> same backup file) so the
# descend target is present. Best-effort: if no backup exists the new window keeps the disk
# parent (no worse than before).
proc newwin_restore_unsaved {src} {
  if { $src eq {} } return
  catch { xschem load_backup $src }
}

# Say WHY a new-window descend did not happen. Held (issue 0248), because the plain
# status line is clobbered one call later by select.c's "n= x= y= w= h=" info line --
# the same discipline the C-side descend refusals use (descend_speak, actions.c).
proc newwin_refuse {msg} {
  catch { xschem statusmsg -hold $msg }
  if {[info procs ciw_echo] ne {}} { ciw_echo $msg error }
  return 0
}

# Did `xschem schematic_in_new_window` really open something?
#
# Two ways it can say yes and mean no, and BOTH end with open_sub_schematic
# descending into somebody else's window (issue 0256 c1/c2):
#   * schematic_in_new_window returns 0 for a selection it will not act on -- but the
#     old code read last_created_window and ran copy_hierarchy BEFORE testing $res.
#   * new_schematic() is void on refusal: past MAX_NEW_WINDOWS it logs "no more free
#     slots" and returns, and schematic_in_new_window still returns 1. last_created_window
#     is a static in xinit.c, only ever assigned on a SUCCESSFUL create and never reset,
#     so it then names an unrelated earlier window -- the user's 20th window gets hijacked
#     and the call reports success.
# The window COUNT is the honest test for the second one: a slot was taken or it was not.
# (A last_created_window delta is not: destroying a window frees its slot, so the next
# create legitimately reuses the same path.)
# Closed in Tcl rather than by plumbing a return value out of new_schematic()/
# create_new_tab()/create_new_window() -- see issue 0256 for that (larger, deferred) fix.
proc newwin_open_ok {res nwin_before} {
  if {!$res} { return 0 }
  if {[llength [xschem windows]] <= $nwin_before} { return 0 }
  if {[xschem get last_created_window] eq {}} { return 0 }
  return 1
}

# The new window is open but the descend into it was refused (a label/title-block
# instance, a missing symbol, ...). Leaving it up is issue 0256(b'): an orphan window
# sitting on the PARENT sheet, reported to the caller as a successful descend.
# Tear it down and report the reason the C side recorded. issue 0251.
proc newwin_descend_failed {src_win new_win} {
  set why [xschem get descend_error]
  # must be IN the tab to close it (destroy_tab refuses otherwise); and the doomed
  # context carries the source's restored edits, so drop its modified flag first or the
  # close prompts about data that still lives in the source window. set_modify 0 does
  # NOT delete the crash-recovery ~ backup.
  catch { xschem new_schematic switch $new_win }
  catch { xschem set_modify 0 }
  catch { xschem new_schematic destroy $new_win }
  catch { xschem new_schematic switch $src_win }
  set tail [expr {$why eq {} ? {} : " ($why)"}]
  newwin_refuse "Open in new window: cannot descend into the selected instance$tail"
  return 0
}

# opens indicated instance (or selected one) into a separate tab/window
# keeping the hierarchy path, as it was descended into (as with 'e' key).
#
# issue 0256. Three things this proc used to get wrong, all of the same shape as the
# rest of the descend census -- a refusal that is indistinguishable from a success:
#  (a) it refused, silently and without creating anything, any selection of 2+ objects
#      (control fell into the else-arm written for the ARGUMENT form, where
#      `lsearch -exact $instlist {}` is -1) -- while `e` accepts that same selection.
#  (b) it returned 1 for a selection with no instance in it, having duplicated the
#      PARENT sheet into a new window and descended nothing.
#  (c) it read last_created_window and ran copy_hierarchy before testing whether the
#      open had worked at all.
# The results of `xschem select instance` and `xschem descend` were both discarded and
# the tail `return 1` was unconditional.
proc open_sub_schematic {{inst {}} {inst_number 0}} {
  global search_schematic
  set rawfile {}
  set n_sel [xschem get lastsel]
  set current_win_path [xschem get current_win_path] ;# .drw or .x1.drw or .x2.drw ...

  if { $inst eq {} && $n_sel == 0} {
    # documented arm: nothing selected -> re-open THIS sheet in another window/tab
    set src_unsaved [newwin_capture_unsaved]
    if {$search_schematic == 1} {
      set f [abs_sym_path [xschem get current_name] {.sch}]
    } else {
      set f [file rootname [xschem get schname]].sch
    }
    xschem new_schematic create {} $f
    return 1
  } elseif { $inst eq {} } {
    # ANY selection that contains an instance -- selected_set is ELEMENT-only, so a
    # rubber-band that also caught wires/text/pins resolves to the same instance `e`
    # would descend into. 0256(a).
    set inst [lindex [xschem selected_set] 0]
    if {$inst eq {}} {
      # 0256(b): this used to fall through the whole window-creating body and return 1
      return [newwin_refuse "Open in new window: select an instance to descend into"]
    }
    xschem unselect_all
  } else {
    set instlist {}
    # get list of instances (instance names only)
    foreach {i s t} [xschem instance_list] {lappend instlist $i}
    # if provided $inst is not in the list refuse -- and now say so
    if {[lsearch -exact $instlist $inst] == -1} {
      return [newwin_refuse "Open in new window: no such instance: $inst"]
    }
  }
  # carry the source window's unsaved edits across to the new window (issue 0037) -- capture
  # BEFORE opening the new window, while the source is still the active context, but AFTER
  # the refusals above: `xschem backup write` for an operation that never happened leaves a
  # <cell>~.sch nobody asked for (issue 0256).
  set src_unsaved [newwin_capture_unsaved]
  # open a new top level in another window / tab
  if {[xschem raw loaded] >= 0} {
    set rawfile [xschem raw_query rawfile]
    set sim_type [xschem raw_query sim_type]
    set raw_level [xschem get raw_level]
  }
  set nwin_before [llength [xschem windows]]
  set res [xschem schematic_in_new_window force]
  # 0256(c): check the open BEFORE touching last_created_window -- on failure it names a
  # stale earlier window, and copy_hierarchy into it clobbers that window's hierarchy.
  if {![newwin_open_ok $res $nwin_before]} {
    return [newwin_refuse "Open in new window: could not open a new window or tab"]
  }
  set new_window_path [xschem get last_created_window] ;# something like .x1.drw
  xschem copy_hierarchy $current_win_path $new_window_path
  xschem copy_hilights
  xschem new_schematic switch $new_window_path
  newwin_restore_unsaved $src_unsaved   ;# pull source's unsaved edits into the new window
  if { $rawfile ne {}} {
    if {$sim_type eq {op}} {
      xschem annotate_op $rawfile
    } else {
      xschem raw_read $rawfile $sim_type
    }
    xschem set raw_level $raw_level
  }
  xschem select instance $inst fast
  # -fallback, issue 0979: this is a control a person presses, so it must never
  # leave them one level down on a blank page.
  if {![xschem descend -fallback]} {
    # before newwin_defer_fullzoom, so no `after` is scheduled against a window path
    # that is about to disappear
    return [newwin_descend_failed $current_win_path $new_window_path]
  }
  # In window mode the just-created window has not settled to its real size, so the
  # descend's zoom_full used a transient geometry (blank / off-screen until F). A new tab
  # shares the already-sized main canvas, so skip it there. issue 0035/0037.
  if {!([info exists ::tabbed_interface] && $::tabbed_interface)} {
    newwin_defer_fullzoom $new_window_path
  }
  return 1
}

# ===========================================================================
#  hi_descend  --  human-interface descend with view + destination choice
#  doc/claude/specs/hi_descend.md
#
#  hi_descend ?view? ?key=value ...?
#    - no args            -> open the modal chooser dialog (this is what 'E' runs)
#    - view (positional)  -> the named view to descend into (schematic, symbol,
#                            schematic_old, ...); default = the cell's default
#                            schematic view
#    - view=<name>        -> explicit form of the positional view
#    - type=schematic|symbol  -> disambiguate the view kind
#    - target=current|new_window|new_tab   -> destination (default current)
#    - inst=<instname>    -> operate on a named instance instead of the selection
#
#  The default 'E' binding is installed in set_bindings; remap it from Tcl with
#  hi_descend_set_key (e.g. `hi_descend_set_key d`) or a raw
#  `bind <canvas> <Key-X> {hi_descend; break}`.
# ===========================================================================

# transient one-shot view override consumed by get_sch_from_sym() in C (see
# doc/claude/specs/hi_descend.md). Keep it defined so tclgetvar() never errors.
if {![info exists hi_descend_view_path]} { set hi_descend_view_path {} }
# the key that runs the interactive hi_descend dialog (default E). A user rc may
# pre-set it before this file is sourced.
if {![info exists hi_descend_key]} { set hi_descend_key e }

# Resolve which instance hi_descend should act on: an explicit name, else the
# single selected instance. Returns the instance name, or {} (after a ciw_echo)
# when there is nothing usable / the selection is ambiguous.
# The symbol reference behind a named instance (e.g. "devices/nmos4" or "lib/cell"),
# or {} if not found. Single place that walks `xschem instance_list`.
proc hi_descend_inst_sym {instname} {
  foreach {i s t} [xschem instance_list] { if {$i eq $instname} { return $s } }
  return {}
}

proc hi_descend_target_inst {inst} {
  if {$inst ne {}} {
    if {[hi_descend_inst_sym $inst] eq {}} {
      ciw_echo "hi_descend: no such instance: $inst" error
      return {}
    }
    return $inst
  }
  # Use the selected INSTANCES only (selected_set returns ELEMENT selections), so a
  # mixed rubber-band selection (instance + wires/text) still descends into the
  # instance, matching the old C descend's sel_array[0] behaviour. Descend into the
  # first selected instance when several are selected.
  set sel [xschem selected_set]
  if {[llength $sel] == 0} { ciw_echo "hi_descend: select an instance to descend into" error; return {} }
  # ISSUE 0260. `selected_set` brace-wraps each selected instance's instname with no emptiness
  # check, so an instance with no name= property comes back as a 1-element list whose element is
  # the EMPTY STRING (measured on xschem_library/logic/test_ngspice.sch, instances 2 and 14).
  # Every consumer of this resolver is NAME-keyed, and hi_descend_inst_sym {} matches the FIRST
  # nameless row in `xschem instance_list` -- so letting "" through does not fail, it silently
  # enumerates and descends into ANOTHER CELL. It must keep refusing. What it owes is a reason:
  # before this, hi_descend and hi_descend_dialog both returned 0 with ZERO echoes, an untouched
  # descend_error and an untouched status line -- byte-identical to having done nothing at all.
  if {[lindex $sel 0] eq {}} { return [hi_descend_nameless_refuse] }
  return [lindex $sel 0]
}

# The refusal 0260 was missing. Both channels, because neither alone reaches everyone: ciw_echo is
# the CIW transcript (absent in a plain xschem session), the held status line is what a user
# without a CIW actually reads. -hold so the next selection/coordinate readout cannot eat it
# (issue 0248). Deliberately NO descend_error stamp: issue 0378 records that a Tcl-level stamp must
# be opt-in -- hi_descend_finish and hier_traversal reach their refusal path AFTER the C verb has
# recorded an accurate token, and an unconditional stamp here would destroy
# not-descendable:<type> / missing-symbol:<name> / load-failed. (There is no `xschem set
# descend_error` in this tree, so there is no way to stamp it from Tcl anyway.)
# Returns {} so it is a drop-in for the `return [lindex $sel 0]` it replaces.
proc hi_descend_nameless_refuse {} {
  set m "hi_descend: the selected instance has no name= property; it cannot be addressed by name"
  ciw_echo $m error
  xschem statusmsg -hold $m
  return {}
}

# ISSUE 1228. The schematic file THIS COPY opens, as opposed to the one its symbol
# names. `xschem get_sch_from_sym <instname>` is the instance form of the resolver:
# it honours a per-copy "schematic" setting, and it is the call
# doc/claude/specs/hi_descend.md section 5 named all along. Returns {} when the
# copy cannot be resolved.
# The save/restore is not decoration. The instance form of the resolver READS AND
# CLEARS the one-shot view override (src/actions.c, get_sch_from_sym) -- a reader
# would assume a lookup is free of side effects, and this one is not. Enumerating
# the choices must not eat an override some other caller has already armed.
proc hi_descend_inst_defsch {instname} {
  set save {}
  if {[info exists ::hi_descend_view_path]} { set save $::hi_descend_view_path }
  set r {}
  catch { set r [xschem get_sch_from_sym $instname] }
  set ::hi_descend_view_path $save
  return $r
}

# Enumerate the views available for the cell behind instance $instname.
# Returns a list of {viewname type abspath} rows, type in {schematic symbol
# ngspice_state} (the last for ASE simulation-state views,
# doc/claude/specs/ase_l.md — hi_descend_do routes those to ase::open_state).
# Covers both the OpenAccess lib/cell/view layout (alternates like schematic_old)
# and the legacy flat layout (default schematic + symbol).
proc hi_descend_enum_views {instname} {
  set sym [hi_descend_inst_sym $instname]
  if {$sym eq {}} { return {} }

  set rows {}                 ;# {name type abspath}
  set seen {}                 ;# abspath dedup

  # OpenAccess lib/cell/view layout: rel_sym_path yields "lib/cell" only for a
  # cell physically organized as <lib>/<cell>/<view>/<cell>.<ext>.
  set symabs [abs_sym_path $sym]
  set rel [rel_sym_path $symabs]
  if {[regexp {^([^/]+)/([^/]+)$} $rel -> lib cell]} {
    foreach v [cell_views $lib $cell] {
      set p [cellview_resolve $lib $cell $v]
      if {$p eq {} || [lsearch -exact $seen $p] >= 0} { continue }
      switch -- [file extension $p] {
        .sch    { set ty schematic }
        .state  { set ty ngspice_state }
        default { set ty symbol }
      }
      lappend rows [list $v $ty $p]
      lappend seen $p
    }
  }

  # Always make sure the default schematic view and the symbol view are present
  # (covers legacy flat cells, and OA cells whose default sits outside cell_views).
  # This row is deliberately still built from the SYMBOL, so it always names the
  # cell's own schematic and every existing fixture keeps the row it had.
  set defsch {}
  catch { set defsch [xschem get_sch_from_sym -1 $sym] }
  if {$defsch ne {} && ![xschem is_generator $defsch] && [lsearch -exact $seen $defsch] < 0} {
    lappend rows [list schematic schematic $defsch]
    lappend seen $defsch
  }

  # ISSUE 1228 -- THE ROW THAT WAS MISSING, AND THE WHOLE OF FAULT B.
  # A single copy of a symbol can be told which schematic file IT opens, with its
  # own "schematic" setting. Every row above is worked out from the SYMBOL, which
  # cannot see that setting -- so the file the copy actually opens was not among
  # the choices at all, hi_descend_pick_view returned the cell's own schematic,
  # hi_descend_is_default_sch compared that against the copy's setting, found them
  # different, and FORCED the cell's own sheet through the one-shot C override.
  # Pressing E on a copy bound to a real, existing file opened a different real
  # file, with no prompt, no message and no error on any channel.
  # doc/claude/specs/hi_descend.md section 5 always said this enumeration had to
  # use the instance form of the resolver; this is that sentence, finally obeyed.
  set instsch [hi_descend_inst_defsch $instname]
  if {$instsch ne {} && ![xschem is_generator $instsch] && [lsearch -exact $seen $instsch] < 0} {
    # Name it after its own file. A copy whose bound file happens to be called
    # schematic.sch would otherwise produce TWO rows named "schematic" pointing at
    # two different files, and every picker here is name-keyed -- it would return
    # whichever came first. Fall back to the literal name "instance" on a clash.
    set iname [file rootname [file tail $instsch]]
    if {$iname eq {}} { set iname instance }
    foreach r $rows { if {[lindex $r 0] eq $iname} { set iname instance ; break } }
    lappend rows [list $iname schematic $instsch]
    lappend seen $instsch
  }

  if {[lsearch -exact $seen $symabs] < 0} {
    lappend rows [list symbol symbol $symabs]
    lappend seen $symabs
  }
  return $rows
}

# Pick the view row to descend into from the enumerated $rows, honoring an
# explicit $view name and/or $type. Returns the {name type abspath} row, or {}.
# ISSUE 1228: $defpath is the file THIS COPY is set to open (see
# hi_descend_inst_defsch). It is a 4th OPTIONAL argument so no existing caller or
# test stub breaks, and it only steers the case where the person named no view and
# no type -- i.e. plain E. A reader would otherwise assume the row named
# "schematic" is always the right default; it is the right default only for a copy
# that carries no setting of its own.
proc hi_descend_pick_view {rows view type {defpath {}}} {
  if {$view eq {}} {
    # no view name: honor an explicit type (e.g. type=symbol -> first symbol view);
    # otherwise prefer the view this copy is set to open, then the view named
    # "schematic", else the first schematic-type row.
    if {$type ne {}} {
      foreach r $rows { if {[lindex $r 1] eq $type} { return $r } }
      return {}
    }
    if {$defpath ne {}} {
      foreach r $rows { if {[lindex $r 2] eq $defpath} { return $r } }
    }
    foreach r $rows { if {[lindex $r 0] eq {schematic} && [lindex $r 1] eq {schematic}} { return $r } }
    foreach r $rows { if {[lindex $r 1] eq {schematic}} { return $r } }
    return [lindex $rows 0]
  }
  foreach r $rows {
    if {[lindex $r 0] eq $view && ($type eq {} || [lindex $r 1] eq $type)} { return $r }
  }
  return {}
}

# Is $abspath the instance's effective DEFAULT schematic? (If so we use a plain
# `xschem descend` and avoid the C view override -- keeps generators / web symbols
# resolving the normal way.) Resolved for THIS instance (the inst form of
# get_sch_from_sym honors an instance-level schematic= attribute), not the bare symbol.
proc hi_descend_is_default_sch {instname abspath} {
  set defsch {}
  catch { set defsch [xschem get_sch_from_sym $instname] }
  return [expr {$defsch ne {} && $defsch eq $abspath}]
}

# Expanded iteration labels of a (possibly bussed) instance, e.g. x1[3:0] ->
# {x1[3] x1[2] x1[1] x1[0]}. Returns {} when the instance is not bussed (mult 1).
# Bus notation is whatever `xschem expandlabel` recognizes (the same expansion
# descend_schematic uses), so the dialog and the descend always agree.
proc hi_descend_iters {instname} {
  set res [xschem expandlabel $instname]
  set mult [lindex $res end]
  if {![string is integer -strict $mult] || $mult <= 1} { return {} }
  return [split [join [lrange $res 0 end-1]] ,]
}

# Do the actual descend into the chosen view + iteration, then apply the edit mode.
# vtype: schematic|symbol; iter: 1-based bit (leftmost=1), 1 for a plain instance;
# mode: readonly|edit (read-only browse is the default).
proc hi_descend_finish {instname vtype vpath iter mode} {
  # Only schematic/symbol views descend. Anything else (e.g. an ngspice_state
  # ASE view) is routed by hi_descend_do to its own handler before it can get
  # here; refuse rather than fall into the binary schematic/symbol branch
  # below, so no future direct caller can "descend" into a state file.
  if {$vtype ni {schematic symbol}} {
    ciw_echo "hi_descend: view type '$vtype' does not descend; open it from the Library Manager" error
    return 0
  }
  set lvl [xschem get currsch]
  if {$vtype eq {symbol}} {
    # `xschem descend_symbol` now evaluates to 1/0 like `xschem descend` (issue 0251):
    # the C function always had a return value, the dispatcher used to Tcl_ResetResult
    # it away, and this arm compensated by watching the hierarchy level rise. The proxy
    # is gone -- it could not carry a REASON, so a refusal (missing symbol, ambiguous
    # selection) arrived here as an indistinguishable 0.
    set ok [xschem descend_symbol]
  } else {
    if {![hi_descend_is_default_sch $instname $vpath]} {
      set ::hi_descend_view_path $vpath        ;# one-shot, consumed by get_sch_from_sym
    }
    # ISSUE 0979. -fallback: once the enumeration tells the truth (issue 1228), a
    # copy whose "schematic" setting names a file that is not there resolves to a
    # dangling path -- and without the flag E would go from opening the WRONG sheet
    # to opening a BLANK one, one level down, with no way back but Pop schematic.
    set ok [xschem descend -fallback $iter]
    set ::hi_descend_view_path {}              ;# belt-and-suspenders if descend bailed early
  }
  if {$ok} {
    # browse-friendly default: the descended view opens read-only unless Edit was asked.
    # Explicit per-descend control, independent of the global descend_readonly flag.
    if {$mode eq {edit}} {
      xschem set readonly 0
    } else {
      xschem set readonly 1
      # A fresh read-only browse view has no user edits; clear any 'modified' that the
      # LOAD itself set (e.g. on-load auto-normalization, which happens before read-only
      # is applied), so the browse window shows no bogus '*' and never prompts to save on
      # close (issue 0035). set_modify 0 does not delete the crash-recovery ~ backup.
      xschem set_modify 0
    }
  } else {
    # issue 0251. Eleven sibling failure arms in this proc family already echo to the
    # CIW; the one that fires when the DESCEND ITSELF is refused said nothing, so a
    # refused hi_descend was indistinguishable from a successful one at the console.
    # `xschem get descend_error` is the per-context reason the C side recorded
    # (not-descendable:<type>, missing-symbol:<name>, no-selection, load-failed, ...).
    # Also covers hi_descend_newwin, which routes every descend through here.
    set why [xschem get descend_error]
    set tail [expr {$why eq {} ? {} : " ($why)"}]
    ciw_echo "hi_descend: cannot descend into $instname$tail" error
  }
  return $ok
}

# Descend in the CURRENT window into the chosen view.
proc hi_descend_current {instname row iter mode} {
  lassign $row vname vtype vpath
  xschem unselect_all
  if {[catch {xschem select instance $instname fast}]} {
    ciw_echo "hi_descend: cannot select $instname" error; return 0
  }
  return [hi_descend_finish $instname $vtype $vpath $iter $mode]
}

# Descend into the chosen view in a NEW window ($dest==window) or NEW tab
# ($dest==tab), keeping the hierarchy path and copying highlights -- generalizes
# open_sub_schematic to honor the view + iteration + window/tab + edit mode.
proc hi_descend_newwin {instname row dest iter mode} {
  lassign $row vname vtype vpath
  set current_win_path [xschem get current_win_path]
  # carry the source window's unsaved edits across (issue 0037) -- capture BEFORE unselect_all
  # / opening the new window, while the source is still the active context
  set src_unsaved [newwin_capture_unsaved]

  # Open the CURRENT (parent) schematic in the new window, then descend -- NOT the
  # instance's schematic directly. With the instance still selected,
  # schematic_in_new_window takes its lastsel==1 branch and loads solar_ctl as a fresh
  # top level; copy_hierarchy then clobbers it with the parent and the later descend
  # finds no such instance, leaving a desynced window (schname=parent, currsch=0,
  # read-only not applied). Unselecting first (as open_sub_schematic does) makes
  # schematic_in_new_window open the parent, so the descend below is a real descend that
  # preserves the hierarchy path. The target instance is re-selected after the switch.
  xschem unselect_all

  # preserve an annotated raw waveform across the new window (as open_sub_schematic does)
  set rawfile {}
  if {[xschem raw loaded] >= 0} {
    set rawfile [xschem raw_query rawfile]
    set sim_type [xschem raw_query sim_type]
    set raw_level [xschem get raw_level]
  }

  if {$dest eq {window}} {
    set res [xschem schematic_in_new_window force window]
  } else {
    set res [xschem schematic_in_new_window force]   ;# a tab in tabbed mode, else a window
  }
  # Check the open result BEFORE touching last_created_window: on failure it is a stale
  # prior window, and copy_hierarchy into it would clobber that window's hierarchy path.
  if {!$res} { ciw_echo "hi_descend: could not open a new window/tab" error; return 0 }
  set new_window_path [xschem get last_created_window]
  xschem copy_hierarchy $current_win_path $new_window_path

  xschem copy_hilights
  xschem new_schematic switch $new_window_path
  newwin_restore_unsaved $src_unsaved   ;# pull source's unsaved edits into the new window
  if {$rawfile ne {}} {
    if {$sim_type eq {op}} { xschem annotate_op $rawfile } else { xschem raw_read $rawfile $sim_type }
    xschem set raw_level $raw_level
  }
  xschem select instance $instname fast
  set ok [hi_descend_finish $instname $vtype $vpath $iter $mode]
  # Cross-window descend chain (issue 0053): link the new window/tab to the window it
  # was descended FROM, and remember the level it was born at (its "entry level"), so the
  # Cadence return (Ctrl-E) / return-to-top (Alt-E) can step back to the PARENT window
  # instead of ascending this child in place. Recorded for both window and tab dests; the
  # Cadence nav reads ::descend_parent_win()/::descend_entry_level() (harmless when unused).
  if {$ok} {
    set ::descend_parent_win($new_window_path)  $current_win_path
    set ::descend_entry_level($new_window_path) [xschem get currsch]
  }
  # A real new window has not yet settled to its on-screen size when descend runs (its
  # Map/Configure events are still queued), so the descend's zoom_full used a transient
  # geometry and the window comes up blank / grid-only / off-screen until a manual zoom-full
  # (F). A new TAB shares the already-sized main canvas and has no such race. issue 0035/0037.
  if {$ok && $dest eq {window}} { newwin_defer_fullzoom $new_window_path }
  return $ok
}

# Headless entry point shared by the dialog and by scripted calls.
#
# 0201 S2/R3. This is the one choke point every real descend passes through -- the bare
# dialog, `hi_descend view=... target=...`, and the deferred verb-noun continuation all
# land here -- and it is downstream of the modal dialog's tkwait, so a suspend taken here
# cannot be stranded by a Cancel. The suspend is a no-op when the verb-noun arm already
# took one (S1); the resume is unconditional and covers every failure path in the whole
# subtree (bad view, non-subcircuit, CADMAXHIER, a cancelled Save-As or iteration prompt,
# schematic_in_new_window refusing, load_schematic failing) because they are all inner
# frames -- D4, "descend cancelled or failed resumes in place", as a finally, not a
# success path.
#
# resume_all reads the canvas ITSELF, here, after the body: that is what makes D2 come
# out right for all three destinations. target=current returns the unchanged parent path;
# new_window/new_tab return the child path, which alloc_xschem_data already installed as
# current_win_path inside `xschem schematic_in_new_window`. Read any earlier and the mode
# resumes on the window the user just left.
#
# Split into a wrapper + _body (rather than reindenting the body into a catch) to keep
# the diff off every line of a proc that lives in an actively-edited file.
proc hi_descend_do {instname view type target iter mode} {
  cmdmode::suspend_all
  set rc [catch {hi_descend_do_body $instname $view $type $target $iter $mode} res opts]
  cmdmode::resume_all
  if {$rc} { return -options $opts $res }
  return $res
}

proc hi_descend_do_body {instname view type target iter mode} {
  set rows [hi_descend_enum_views $instname]
  if {![llength $rows]} { ciw_echo "hi_descend: no views found for $instname" error; return 0 }
  set row [hi_descend_pick_view $rows $view $type [hi_descend_inst_defsch $instname]]
  if {$row eq {}} {
    set names {}
    foreach r $rows { lappend names [lindex $r 0] }
    ciw_echo "hi_descend: no view \"$view\" for $instname (have: [join $names {, }])" error
    return 0
  }
  # ASE state views (doc/claude/specs/ase_l.md) do not descend: route to
  # ase::open_state, ignoring target/iter/mode (meaningless for a state view).
  # Intercepted HERE — the shared dialog + scripted entry — so no target arm
  # (in particular hi_descend_newwin) can first open a window that would end
  # up orphaned. lib/cell are derived exactly as hi_descend_enum_views did.
  if {[lindex $row 1] eq {ngspice_state}} {
    set rel [rel_sym_path [abs_sym_path [hi_descend_inst_sym $instname]]]
    if {![regexp {^([^/]+)/([^/]+)$} $rel -> lib cell]} {
      # cannot happen for rows the enum built (only its OA branch, gated by
      # this very regexp, emits ngspice_state rows) — defensive only
      ciw_echo "hi_descend: cannot derive lib/cell for the state view of $instname" error
      return 0
    }
    return [ase::open_state $lib $cell [lindex $row 0]]
  }
  if {$iter eq {} || ![string is integer -strict $iter]} { set iter 1 }
  switch -- $target {
    current     { return [hi_descend_current $instname $row $iter $mode] }
    new_window  { return [hi_descend_newwin  $instname $row window $iter $mode] }
    new_tab     { return [hi_descend_newwin  $instname $row tab $iter $mode] }
    default     { ciw_echo "hi_descend: bad target \"$target\" (current|new_window|new_tab)" error; return 0 }
  }
}

# Public command. No args -> dialog; else scripted.
proc hi_descend {args} {
  if {[xschem get semaphore] >= 2} return
  if {![llength $args]} { return [hi_descend_dialog] }

  set view {}; set type {}; set target current; set inst {}; set iter 1; set mode readonly
  foreach a $args {
    if {[regexp {^([a-zA-Z_]+)=(.*)$} $a -> k v]} {
      switch -- $k {
        view   { set view $v }
        type   { set type $v }
        target { set target $v }
        inst   { set inst $v }
        iter   { set iter $v }
        mode   { set mode $v }
        default { ciw_echo "hi_descend: unknown option $k" error; return 0 }
      }
    } elseif {$view eq {}} {
      set view $a
    } else {
      ciw_echo "hi_descend: unexpected argument \"$a\"" error; return 0
    }
  }
  if {$mode ni {readonly edit}} { ciw_echo "hi_descend: mode must be readonly|edit" error; return 0 }
  set instname [hi_descend_target_inst $inst]
  if {$instname eq {}} { return 0 }
  return [hi_descend_do $instname $view $type $target $iter $mode]
}

# Keep the dialog's view-path label in sync with the selected view (a trace on
# ::hi_descend_dlg_view). Greys a missing file.
proc hi_descend_dlg_pathupd {args} {
  if {![winfo exists .hi_descend.view.path]} return
  foreach r $::hi_descend_dlg_rows {
    if {[lindex $r 0] eq $::hi_descend_dlg_view} {
      set p [lindex $r 2]
      .hi_descend.view.path configure -text [expr {[file exists $p] ? $p : "$p  (missing)"}]
      return
    }
  }
  .hi_descend.view.path configure -text {}
}

# --- verb-noun descend: pick the instance AFTER the verb ----------------------------
# doc/claude/issues/0200-descend-has-no-verb-noun-pick.md
#
# `E` (or Edit > Push schematic) with NOTHING selected used to be a dead end: the
# resolver had two arms only -- an explicit inst=, or the current selection -- so it
# answered "select an instance to descend into" and stopped. It now arms a one-shot
# canvas pick; the next click names the instance and the chooser opens on it.
#
# The pick is NOT a selection. `xschem descend_pick` arms MENUSTARTDESCEND, and the C arm
# resolves the click with find_closest_instance() -- read-only -- before calling back
# here. The user's selection, the highlight tables and the modified flag all survive a
# descend steered by a click, because the click supplies an argument to one command
# rather than changing what is selected.
#
# Why this is more than convenience: while another mode owns Button-1 (ASE Direct Plot,
# Ctrl-4, seizes it) no instance CAN be selected, so this is the only way to descend at
# all. Resuming that interrupted mode afterwards is issue 0201, deliberately not here.

# Arm the pick. Headless (no Tk, so no click will ever arrive) keeps the old message.
proc hi_descend_pick_arm {} {
  if {![info exists ::has_x]} {
    ciw_echo "hi_descend: select an instance to descend into" error
    return 0
  }
  # 0201 S1. The interrupted command must let go of Button-1 BEFORE the pick is armed:
  # ASE Direct Plot's seize `break`s on <ButtonPress-1> ahead of the generic dispatcher,
  # so with it still up the armed pick would never see the click at all. Suspending here
  # (rather than nesting a pick above a live seize) is also what keeps the binding slots
  # strictly LIFO with no overlap, so this needs no gesture stack -- issue 0202 stays a
  # latent hazard rather than a blocker.
  #
  # Placed AFTER the has_x guard on purpose: headless never arms, so headless never
  # suspends, so there is nothing stranded on the arm-failed path.
  #
  # The matching resume is whichever terminal this pick reaches: hi_descend_do (a real
  # descend, on the descended canvas), hi_descend_dialog (Cancel / no views), or
  # hi_descend_pick_cancel (clicked empty space, or ESC). cmdmode's latch makes the
  # first one to arrive the only one that acts.
  cmdmode::suspend_all
  xschem descend_pick
  ciw_echo "hi_descend: click the instance to descend into (ESC to cancel)"
  return 1
}

# Called from C when the armed click landed on an instance. The chooser is modal (grab +
# tkwait) and we are still inside callback(): opening it here would pump a nested event
# loop and leave every subsequent event at semaphore >= 2 -- which gates the hover
# outline, the fly-lines, the ESC abort and the button-chord dispatcher. One idle turn
# puts the dialog outside the callback.
proc hi_descend_pick_done {instname} {
  after idle [list hi_descend_dialog $instname]
}

# Called from C when the armed click hit no instance: no dialog, no descend, and (since
# the pick never selected anything) nothing to undo.
#
# 0201 R4/R5: this is the single terminal for BOTH cancels -- the click on empty space
# (callback.c check_menu_start_commands) and ESC while the pick was armed
# (callback.c abort_operation, which had no Tcl continuation at all before 0201).
# Nothing was descended, so the interrupted command comes back on the current canvas,
# which is still the one it was seized on.
proc hi_descend_pick_cancel {} {
  cmdmode::resume_all
  ciw_echo "hi_descend: descend cancelled"
}

# The modal chooser dialog (bare `hi_descend`). Drop-downs for the view (and, for a
# bussed instance, the iteration), plus Mode (read-only browse default / edit) and
# Destination radios; then runs the shared hi_descend_do path.
# With no argument it resolves the target from the selection -- or, with nothing
# selected, arms the verb-noun pick (0200) and returns; the pick calls back with the
# instance name, which is what the optional argument carries.
#
# 0201 R2. The target resolution moved up into this wrapper so the arm-the-pick return is
# OUTSIDE the resume: that return means "the descend has not happened yet, a click is
# pending", and resuming there would put the seize straight back and eat the very click
# the pick is waiting for. Every other way out of the body -- no views, Cancel, Escape on
# the dialog, the WM closing it, or a Tk error building it -- is a terminal, and resumes.
# The success path delegates to hi_descend_do, which owns its own resume (R3); cmdmode's
# latch makes that inner one the winner and this one a no-op.
proc hi_descend_dialog {{instname {}}} {
  if {$instname eq {}} {
    if {[llength [xschem selected_set]] == 0} { return [hi_descend_pick_arm] }
    set instname [hi_descend_target_inst {}]
    if {$instname eq {}} { cmdmode::resume_all; return 0 }
  }
  set rc [catch {hi_descend_dialog_body $instname} res opts]
  cmdmode::resume_all
  if {$rc} { return -options $opts $res }
  return $res
}

proc hi_descend_dialog_body {instname} {
  set rows [hi_descend_enum_views $instname]
  if {![llength $rows]} { ciw_echo "hi_descend: no views found for $instname" error; return 0 }

  set w .hi_descend
  catch {destroy $w}
  toplevel $w -class Dialog
  wm title $w "Descend into $instname"
  wm transient $w [xschem get topwindow]

  label $w.title -text "Instance $instname" -anchor w
  pack $w.title -side top -fill x -padx 6 -pady {6 2}

  # --- View drop-down ---
  set ::hi_descend_dlg_rows $rows
  set viewnames {}; set default_view {}
  # ISSUE 1228: the drop-down opens on the file THIS COPY is set to open, not on
  # the cell's own schematic. Offered and preselected are two different things and
  # both are user-visible -- a person who presses E and then OK without reading the
  # drop-down must land where the copy says, which is what the toolbar button and
  # the Cadence chords already did.
  set dlgdef [hi_descend_inst_defsch $instname]
  foreach r $rows {
    lassign $r vname vtype vpath
    lappend viewnames $vname
    if {$dlgdef ne {} && $vpath eq $dlgdef} { set default_view $vname }
  }
  if {$default_view eq {}} {
    foreach r $rows {
      lassign $r vname vtype vpath
      if {$vname eq {schematic} && $vtype eq {schematic}} { set default_view $vname ; break }
    }
  }
  if {$default_view eq {}} { set default_view [lindex $viewnames 0] }
  set ::hi_descend_dlg_view $default_view
  frame $w.view
  pack $w.view -side top -fill x -padx 6 -pady 3
  label $w.view.l -text "View:" -width 10 -anchor w
  eval tk_optionMenu $w.view.om ::hi_descend_dlg_view $viewnames
  label $w.view.path -text {} -anchor w -fg gray40
  pack $w.view.l $w.view.om -side left
  pack $w.view.path -side left -padx 8
  trace add variable ::hi_descend_dlg_view write hi_descend_dlg_pathupd
  hi_descend_dlg_pathupd

  # --- Iteration drop-down (only for a bussed instance, e.g. x1[3:0]) ---
  set iters [hi_descend_iters $instname]
  catch {unset ::hi_descend_dlg_iterlabel}
  if {[llength $iters] > 1} {
    set ::hi_descend_dlg_iterlabel [lindex $iters 0]
    frame $w.iter
    pack $w.iter -side top -fill x -padx 6 -pady 3
    label $w.iter.l -text "Iteration:" -width 10 -anchor w
    eval tk_optionMenu $w.iter.om ::hi_descend_dlg_iterlabel $iters
    pack $w.iter.l $w.iter.om -side left
  }

  # --- Mode radios (read-only browse is the default) ---
  labelframe $w.mode -text "Mode"
  pack $w.mode -side top -fill x -padx 6 -pady 3
  set ::hi_descend_dlg_mode readonly
  radiobutton $w.mode.ro -text "Read only" -variable ::hi_descend_dlg_mode -value readonly
  radiobutton $w.mode.ed -text "Edit"      -variable ::hi_descend_dlg_mode -value edit
  pack $w.mode.ro $w.mode.ed -side left -padx 6 -pady 2

  # --- Destination radios ---
  labelframe $w.dest -text "Destination"
  pack $w.dest -side top -fill x -padx 6 -pady 3
  set ::hi_descend_dlg_target current
  radiobutton $w.dest.cur -text "Current window" -variable ::hi_descend_dlg_target -value current
  radiobutton $w.dest.win -text "New window"     -variable ::hi_descend_dlg_target -value new_window
  radiobutton $w.dest.tab -text "New tab"        -variable ::hi_descend_dlg_target -value new_tab
  pack $w.dest.cur $w.dest.win $w.dest.tab -side left -padx 6 -pady 2
  if {!([info exists ::tabbed_interface] && $::tabbed_interface)} { $w.dest.tab configure -state disabled }

  # --- buttons --- (wait on window destruction, the idiom of the other modal dialogs)
  frame $w.b
  pack $w.b -side top -fill x -padx 6 -pady {3 6}
  set ::hi_descend_dlg_done 0
  button $w.b.ok -text OK -width 8 -command "set ::hi_descend_dlg_done 1; destroy $w"
  button $w.b.cancel -text Cancel -width 8 -command "set ::hi_descend_dlg_done -1; destroy $w"
  pack $w.b.ok $w.b.cancel -side left -padx 4
  bind $w <Return> "set ::hi_descend_dlg_done 1; destroy $w"
  bind $w <Escape> "set ::hi_descend_dlg_done -1; destroy $w"

  catch {grab $w}
  tkwait window $w
  catch {trace remove variable ::hi_descend_dlg_view write hi_descend_dlg_pathupd}
  if {$::hi_descend_dlg_done != 1} { return 0 }

  set iter 1
  if {[info exists ::hi_descend_dlg_iterlabel] && [llength $iters] > 1} {
    set idx [lsearch -exact $iters $::hi_descend_dlg_iterlabel]
    if {$idx >= 0} { set iter [expr {$idx + 1}] }
  }
  return [hi_descend_do $instname $::hi_descend_dlg_view {} \
            $::hi_descend_dlg_target $iter $::hi_descend_dlg_mode]
}

# The script bound to the hi_descend key. Only a PLAIN press opens the dialog; a press
# with Ctrl / Alt / Super held is forwarded verbatim to the C input dispatcher exactly
# as the generic <KeyPress> binding would (so Ctrl-E still pops up one level,
# Alt/Super-E still does descend-in-new-window, etc.). A bare <Key-x> binding is greedy
# -- with no more-specific <Control-Key-x> on the tag it swallows the modified presses
# too -- so we discriminate on the modifier mask here. 0x4c = Control|Mod1(Alt)|Mod4
# (Super); Lock/NumLock are ignored (a plain key + NumLock must still open the dialog).
proc hi_descend_keybind_script {} {
  return {if {[expr {%s & 0x4c}]} {xschem callback %W %T %x %y %N 0 0 %s} else {hi_descend}; break}
}

# Remap the interactive hi_descend key (default E) to $newkey on every open
# canvas and for future windows. Pass a bare keysym, e.g. `hi_descend_set_key d`.
# Restores the previous key to the normal C dispatch.
proc hi_descend_set_key {newkey} {
  global hi_descend_key
  foreach win [hi_descend_canvases] {
    if {$hi_descend_key ne {} && [winfo exists $win]} { bind $win <Key-$hi_descend_key> {} }
    if {[winfo exists $win]} { bind $win <Key-$newkey> [hi_descend_keybind_script] }
  }
  set hi_descend_key $newkey
}

# All open drawing canvases (.drw plus detached/tab .x<n>.drw).
proc hi_descend_canvases {} {
  set res {}
  if {[winfo exists .drw]} { lappend res .drw }
  foreach win [xschem windows] {
    set c [lindex $win 0]
    if {$c ne {} && $c ne {.drw} && [winfo exists $c]} { lappend res $c }
  }
  return $res
}


proc is_xschem_file {f} {
  # puts "is_xschem_file $f"
  ## ISSUE 1604. Strip a generator's argument list, and ONLY that.
  ## The old spelling was an UNANCHORED regsub of {\(.*} -- it ate the FIRST
  ## open parenthesis and everything after it, anywhere in the string. So an
  ## ordinary schematic saved as bandgap(rev2).sch was tested for existence as
  ## /lib/bandgap, which is not there, and this proc answered 0: the Insert
  ## dialog refused to place the file and showed no preview, and the Open
  ## dialog accused it of not being an xschem file. Same for foo (1).sch, the
  ## name a browser or a file manager gives a duplicate.
  ## THE GRAMMAR BELOW IS is_generator IN src/token.c, CHARACTER FOR CHARACTER:
  ##     ^[^ \t()]+\([^()]*\)[ \t]*$
  ## MEASURED through the C entry point, "xschem is_generator": the head admits
  ## no space, no tab and no parenthesis; the argument list never nests and may
  ## be empty, as the shipped symbolgen.tcl with an empty list is; and nothing
  ## but optional whitespace may follow the closing parenthesis.
  ## Agreeing with is_generator EXACTLY is the point, not merely anchoring to
  ## the tail. save.c load_schematic and paste.c both ask is_generator whether
  ## to popen the name, so a name this proc called GENERATOR while is_generator
  ## refused it would be opened as a plain file and fail. A tail-only anchor
  ## would do that to a generator living under a directory whose name has a
  ## space, which is not a generator to C either.
  ## An absent argument list is legal and must NOT be touched: load_schematic
  ## and place_symbol call this proc on a bare generator path and append an
  ## empty argument list themselves once the answer comes back GENERATOR.
  ## Test: tests/headless/test_generator_paren_1604.tcl
  regsub {^([^ \t()]+)\([^()]*\)[ \t]*$} $f {\1} f
  if { ![file exists $f] } { return 0
  } elseif { [file isdirectory $f] } { return 0 }
  set a [catch {open "$f" r} fd]
  set ret 0
  set score 0
  set instances 0
  set symbol 0
  set nline 0
  set generator 0
  if {$a} {
    puts stderr "Can not open file $f"
  } else {
    fconfigure $fd -translation binary
    while { [gets $fd line] >=0 } {

      #### Can not use this. schematics may containg 8 bit extended characters
      # if {[regexp {[^[:print:][:space:]]} $line]} { ;# line contains non ascii chars
      #   close $fd
      #   return 0
      #  }

      # this is a script. not an xschem file
      if { $nline == 0 && [regexp {^#!} $line] } {
        #### too dangerous executing an arbitrary script...
        # close $fd
        # set fd [open "|$f"]
        set generator 1
        break
        # continue
      }
      if { [regexp {format *= *"@} $line] } { incr symbol; incr score}
      if { [regexp {template *= *"} $line] } { incr symbol; incr score}
      if { [regexp {^[TKFGVSE] \{} $line] } { incr score }
      if { [regexp {^[BL] +[0-9]+ +[-0-9.eE]+ +[-0-9.eE]+ +[-0-9.eE]+ +[-0-9.eE]+ +\{} $line] } {incr score}
      if { [regexp {^N +[-0-9.eE]+ +[-0-9.eE]+ +[-0-9.eE]+ +[-0-9.eE]+ +\{} $line] } {incr score}
      if { [regexp {^C +\{[^{}]+\} +[-0-9.eE]+ +[-0-9.eE]+ +[0-3]+ +[0-3]+ +\{} $line] } {
        incr instances
        incr score
        if {[regexp {ipin\.sym|opin\.sym|iopin\.sym} $line]} {set symbol 0}
      }

      if { [regexp "^v\[ \t\]+\{xschem\[ \t\]+version\[ \t\]*=.*\[ \t\]+file_version\[ \t\]*=" $line] } {
        set ret 1
      }
      if {$instances >= 4} {break}
      if {$score > 2000} {break}  ;# give up on extremely big files
      incr nline
    }
    if { $score > 4 }  { set ret 1} ;# Heuristic decision :-)
    if {$generator eq {1}} {
      set ret GENERATOR
    } elseif { $ret ne {0}} {
      if {$symbol && $instances < 4} {
        set ret SYMBOL
      } else {
        set ret SCHEMATIC
      }
    }
    close $fd
  }
  # puts "ret=$ret score=$score"
  return $ret
}

# "xschem hash_string" in scheduler.c is faster
proc hash_string {s} {
  set hash 5381
  set len [string length $s]
  for {set i 0} { $i < $len} { incr i} {
    set c [string index $s $i]
    set ascii [scan $c %c]
    set hash [expr {($hash + ($hash << 5) + $ascii)%4294967296} ]
  }
  return $hash
}

## Recent component toolbar
namespace eval c_toolbar {
  # Create a variable inside the namespace
  variable c_t
  variable i
  set c_t(w) .load.l.recent
  set c_t(hash) [xschem hash_string $::XSCHEM_LIBRARY_PATH]
  set c_t(n) 25
  set c_t(top) 0
  for {set i 0} {$i < $c_t(n)} {incr i} {
    set c_t($i,text) {}
    set c_t($i,file) {}
  }

  proc clear {} {
    variable c_t
    ## restore new recent component list...
    ### ... first delete...
    if {[info exists c_t(n)]} {
      set c_t(top) 0
      for {set i 0} {$i < $c_t(n)} {incr i} {
        set c_t($i,text) {}
        set c_t($i,file) {}
      }
    }
    # ... then reload.
    set c_t(hash) [xschem hash_string $::XSCHEM_LIBRARY_PATH]
  }

  proc cleanup {} {
      variable c_t
      if {![info exists c_t(n)]} return
      set j 0
      set n $c_t(n)
      set top $c_t(top)
      set i $top
      while {1} {
        set f [abs_sym_path $c_t($i,file)]
        if { $c_t($i,text) eq {} } {break}
        if { $j } {
          set k [expr {$i - $j}]
          if {$k < 0 } { set k [expr {$k + $n}]}
          set c_t($k,text) $c_t($i,text)
          set c_t($k,file) $c_t($i,file)
          set c_t($i,text) {}
          set c_t($i,file) {}
        }
        if {$f ne {} && ![file exists $f]} {
          incr j
        } elseif {[array names files -exact $f] ne {}} {
          incr j
        }
        set files($f) 1
        set i [expr {($i + 1) % $n} ]
        if {$i == $top} break
      }
  }

  proc command {i} {
    variable c_t
    set f $c_t($i,file)
    set file_dialog_retval {}
    if {[xschem get ui_state] & 8192 } { xschem abort_operation }
    file_dialog_display_preview $f
    xschem place_symbol $f
  }

  proc display {} {
    global has_x
    variable c_t

    if {![info exists has_x]} {return}

    if { [winfo exists $c_t(w)]} {
      set w $c_t(w)
      set n $c_t(n)
      cleanup
      destroy $w.title
      for {set i 0} {$i < $n} {incr i} {
        destroy $w.b$i
      }
      set i $c_t(top)
      button $w.title -text Recent -takefocus 0 -pady 0 -padx 0 -state disabled -disabledforeground black \
        -background grey60 -borderwidth 0 -font {TkDefaultFont 12 bold}
      pack $w.title -side top -fill x
      while {1} {
        button $w.b$i -text $c_t($i,text)  -pady 0 -padx 0 -command "c_toolbar::command $i" -takefocus 0
        pack $w.b$i -side top -fill x
        set i [expr {($i + 1) % $n}]
        if { $i == $c_t(top) } break
      }
    }
  }

  proc add {f} {
    variable c_t
    for {set i 0} {$i < $c_t(n)} {incr i} {
      if {  $c_t($i,file) eq $f } { return 0}
    }
    set ret 0
    set ret 1
    set i [expr { ($c_t(top)-1) % $c_t(n) } ];# last element
    set c_t($i,file) $f
    set c_t($i,text)  [file tail [file rootname $f]]
    set c_t(top) $i
    if {$ret} {write_recent_file}
    return $ret
  }
}
## end c_toolbar namespace

proc file_dialog_set_colors1 {} {
  global file_dialog_files1 dircolor
  for {set i 0} { $i< [.load.l.paneleft.list index end] } { incr i} {
    set maxlen 0
    set name "[lindex $file_dialog_files1 $i]"
    .load.l.paneleft.list itemconfigure $i -foreground black -selectforeground black
    foreach j [array names dircolor] {
      set pattern $j
      set color $dircolor($j)
      set len [string length [regexp -inline $pattern $name]]
      if { $len > $maxlen } {
        .load.l.paneleft.list itemconfigure $i -foreground $color -selectforeground $color
        set maxlen $len
      }
    }
  }
}

proc file_dialog_set_colors2 {} {
  global file_dialog_index1 file_dialog_files2 dircolor file_dialog_files1
  set dir1 [abs_sym_path [lindex $file_dialog_files1 $file_dialog_index1]]
  for {set i 0} { $i< [.load.l.paneright.f.list index end] } { incr i} {
    set maxlen 0
    set name "$dir1/[lindex $file_dialog_files2 $i]"
    if {[ file isdirectory $name]} {
      .load.l.paneright.f.list itemconfigure $i -foreground blue
      foreach j [array names dircolor] {
        set pattern $j
        set color $dircolor($j)
        set len [string length [regexp -inline $pattern $dir1]]
        # puts "len=$len\npattern=$pattern\nname=$name\n\n\n"
        if { $len > $maxlen } {
          .load.l.paneright.f.list itemconfigure $i -foreground $color -selectforeground $color
          set maxlen $len
        }
      }

    } else {
      .load.l.paneright.f.list itemconfigure $i -foreground black
    }
  }
}

proc file_dialog_set_names1 {} {
  global file_dialog_names1 file_dialog_files1 load_file_dialog_fullpath

  set file_dialog_names1 {}
  foreach i $file_dialog_files1 {
    if { $load_file_dialog_fullpath == 1} {
      set item $i
    } else {
      set item [get_cell $i 0]
    }
    lappend file_dialog_names1 $item
  }
}

proc file_dialog_set_home {dir} {
  global pathlist  file_dialog_files1 file_dialog_index1 file_dialog_names1

  set curr_dirname [xschem get current_dirname]
  .load.l.paneleft.list selection clear 0 end
  if { $dir eq {.}} { set dir $curr_dirname}
  # puts "set home: dir=$dir, pathlist=$pathlist"
  set pl {}
  foreach path_elem $pathlist {
    if { ![string compare $path_elem .]} {
      set path_elem $curr_dirname
    }
    lappend pl $path_elem
  }
  set i [lsearch -exact $pl $dir]
  if { $i>=0 } {
    set file_dialog_files1 $pathlist
    file_dialog_set_names1
    update
    file_dialog_set_colors1
    .load.l.paneleft.list xview moveto 1
    set file_dialog_index1 $i
    .load.l.paneleft.list selection set $file_dialog_index1
  } else {
    set file_dialog_files1 [list $dir]
    file_dialog_set_names1
    update
    file_dialog_set_colors1
    .load.l.paneleft.list xview moveto 1
    set file_dialog_index1 0
    .load.l.paneleft.list selection set 0
  }
}

# Autosave "~" backups (cellName~.sch / cellName~.sym, written by write_backup in
# save.c) are internal crash-recovery artifacts, not cells. They must never be
# listed as cells in the file dialog, the library browser, or directory scans.
# (Symbol->schematic resolution never looks for a "~" name, so hiding them here is
# both safe and complete.) doc/claude/specs/descend_hierarchy_in_memory.md (B7)
proc is_backup_file {name} {
  set t [file tail $name]
  return [expr {[string match {*~.sch} $t] || [string match {*~.sym} $t]}]
}
proc filter_backup_files {names} {
  set out {}
  foreach n $names { if {![is_backup_file $n]} { lappend out $n } }
  return $out
}

# Crash recovery (B8): called after interactively opening $cellfile. If an autosave
# backup (cellName~.sch / cellName~.sym, written by write_backup on every edit and
# removed by a real save or a clean discard) is still present, the previous session
# ended without committing -- i.e. a crash. Offer to restore it. A backup OLDER than
# the on-disk cell is stale junk (the cell was saved more recently) and is removed
# without asking. Returns 1 if the backup was restored, 0 otherwise.
# doc/claude/specs/descend_hierarchy_in_memory.md
proc xschem_recover_backup {cellfile} {
  set bak [xschem backup name]
  if {$bak eq {} || ![file exists $bak]} { return 0 }
  # cell at least as new as the backup -> backup is stale: drop it silently
  if {[file exists $cellfile] && [file mtime $cellfile] >= [file mtime $bak]} {
    catch {file delete -force $bak}
    return 0
  }
  set ans [tk_messageBox -type yesno -icon question -title {Recover unsaved changes?} \
    -message "Unsaved changes from a previous session were found for:\n\n$cellfile\n\nRecover them? (choosing No discards the backup.)"]
  if {$ans eq {yes}} {
    return [xschem load_backup $cellfile]
  } else {
    catch {file delete -force $bak}
    return 0
  }
}

proc setglob {dir} {
      global file_dialog_globfilter file_dialog_files2 OS
      # puts "setglob: $dir, filter=$file_dialog_globfilter"
      set file_dialog_files2 [lsort [glob -nocomplain -directory $dir -tails -type d .* *]]
      if { $file_dialog_globfilter eq {*}} {
        set file_dialog_files2 ${file_dialog_files2}\ [lsort [filter_backup_files [
           glob -nocomplain -directory $dir -tails -type {f} .* $file_dialog_globfilter]]]
      } else {
        if {$OS == "Windows"} {
          regsub {:} $file_dialog_globfilter {\:} file_dialog_globfilter
        }

        if {![catch {glob -nocomplain -directory $dir -tails -type {f} $file_dialog_globfilter} res]} {
          set flist $res
        } else {
          set flist [glob -nocomplain -directory $dir -tails -type {f} {*}]
        }
        set file_dialog_files2 ${file_dialog_files2}\ [lsort [filter_backup_files $flist]]
      }
}

proc load_file_dialog_mkdir {dir} {
  global file_dialog_dir1 has_x
  if { $dir ne {} } {
    if {[catch {file mkdir "${file_dialog_dir1}/$dir"} err]} {
      puts $err
      if {[info exists has_x]} {
        tk_messageBox -message "$err" -icon error -parent [xschem get topwindow] -type ok
      }
    }
    setglob ${file_dialog_dir1}
    file_dialog_set_colors2
  }
}

proc load_file_dialog_up {dir} {
  global file_dialog_dir1
  bind .load.l.paneright.draw <Expose> {}
  bind .load.l.paneright.draw <Configure> {}
  .load.l.paneright.draw configure -background white
  set d [file dirname $dir]
  if { [file isdirectory $d]} {
    file_dialog_set_home $d
    setglob $d
    file_dialog_set_colors2
    set file_dialog_dir1 $d
  }
}

# navigate the file dialog into directory d, typed in the File: entry or
# picked from the Recent drop-down; mirrors load_file_dialog_up
proc file_dialog_navigate {d} {
  global file_dialog_dir1
  if { ![file isdirectory $d] } return
  bind .load.l.paneright.draw <Expose> {}
  bind .load.l.paneright.draw <Configure> {}
  .load.l.paneright.draw configure -background white
  file_dialog_set_home $d
  setglob $d
  file_dialog_set_colors2
  set file_dialog_dir1 $d
  update_recent_dir $d
  .load.buttons_bot.entry delete 0 end
}

# Return key in the File: entry (also used when picking a Recent item).
# A directory navigates the dialog into it; an existing file (absolute,
# ~ prefixed, relative to the browsed directory, to the cwd or to the library
# search path) is accepted as the dialog result through the normal
# file_dialog_retval + destroy route, so file_dialog_getresult still runs its
# is_xschem_file checks. In load mode a path that resolves nowhere pops an
# error and keeps the dialog open; in save mode it is accepted unchanged
# (saving under a new name is the normal case there); in place-symbol mode
# only the directory navigation applies.
proc file_dialog_entry_enter {} {
  global file_dialog_dir1 file_dialog_loadfile
  set p [string trim [.load.buttons_bot.entry get]]
  if {$p eq {}} return
  if { [string index $p 0] eq {~} } { catch {set p [file normalize $p]} }
  set resolved {}
  if { [regexp {^https?://} $p] } {
    set resolved $p
  } elseif { [regexp {^/} $p] } {
    if { [file exists $p] } { set resolved $p }
  } else {
    regsub {/*$} $file_dialog_dir1 {/} dir1
    if { [file exists "$dir1$p"] } {
      set resolved "$dir1$p"
    } elseif { [file exists $p] } {
      set resolved [file normalize $p]
    } else {
      set q [abs_sym_path $p]
      if { $q ne {} && [file exists $q] } { set resolved $q }
    }
  }
  if { $resolved ne {} && ![regexp {^https?://} $resolved] &&
       [file isdirectory $resolved] } {
    file_dialog_navigate $resolved
    return
  }
  if { $file_dialog_loadfile == 2 } return
  if { $resolved eq {} } {
    if { $file_dialog_loadfile == 1 } {
      tk_messageBox -type ok -icon error -parent .load \
        -message "No such file or directory:\n$p"
      return
    }
    # save mode: keep the typed name, file_dialog_getresult resolves it
    # against the browsed directory
    set resolved $p
  }
  .load.buttons_bot.entry delete 0 end
  .load.buttons_bot.entry insert 0 $resolved
  .load.buttons_bot.ok invoke
}

# (re)populate the file dialog Recent menu: recent files first (full paths, so
# same-named cells from different projects stay distinguishable), then recent
# directories: the explicitly visited ones plus the recent files' directories.
# Entries that no longer exist on disk are skipped, not deleted: the stored
# lists are untouched, so a path on a temporarily unmounted filesystem
# reappears once it is reachable again (web urls can't be checked and are
# always shown).
proc file_dialog_fill_recent_menu {m} {
  $m delete 0 end
  set nfiles 0
  if { [info exists tctx::recentfile] } {
    foreach f $tctx::recentfile {
      if { ![regexp {^https?://} $f] && ![file exists [abs_sym_path $f]] } continue
      $m add command -label $f -command [list file_dialog_recent_pick $f]
      incr nfiles
    }
  }
  set dirs {}
  if { [info exists tctx::recentdirs] } { set dirs $tctx::recentdirs }
  if { [info exists tctx::recentfile] } {
    foreach f $tctx::recentfile {
      set d [file dirname [abs_sym_path $f]]
      if { [lsearch -exact $dirs $d] < 0 } { lappend dirs $d }
    }
  }
  set valid_dirs {}
  foreach d $dirs {
    if { [file isdirectory $d] } { lappend valid_dirs $d }
  }
  if { [llength $valid_dirs] && $nfiles } { $m add separator }
  foreach d $valid_dirs {
    $m add command -label $d/ -command [list file_dialog_recent_pick $d]
  }
  if { !$nfiles && ![llength $valid_dirs] } {
    $m add command -label {(no recent files)} -state disabled
  }
}

# picking a Recent item behaves exactly like typing it and pressing Enter
proc file_dialog_recent_pick {path} {
  if { ![winfo exists .load] } return
  .load.buttons_bot.entry delete 0 end
  .load.buttons_bot.entry insert 0 $path
  file_dialog_entry_enter
}

proc file_dialog_getresult {loadfile confirm_overwrt} {
  global file_dialog_dir1 file_dialog_retval file_dialog_ext has_x
  if { $file_dialog_retval ne {}} {
    if { [regexp {^https?://} $file_dialog_retval] } {
      set fname $file_dialog_retval
    } elseif { [regexp {^/} $file_dialog_retval]} {
      set fname $file_dialog_retval
    } else {
      regsub {/*$} $file_dialog_dir1 {/} file_dialog_dir1
      set fname "${file_dialog_dir1}${file_dialog_retval}"
    }
    if {![file exists "$fname"] } {
      return "$fname"
    }
    if { $loadfile == 0 } {
      if {[file exists "$fname"]} {
        if {$confirm_overwrt == 1 } {
          set answer [alert_ "Overwrite $fname?" {} 0 1]
        } else {
          set answer 1
        }
        if {$answer eq {1}} {
          return "$fname"
        } else {
          set file_dialog_retval {}
          return {}
        }
      }
    }
    set type [is_xschem_file "$fname"]
    if { $type eq {0}  || $type eq {GENERATOR} } {
      if { $type eq {0} } {
        set answer [alert_ "$fname does not seem to be an xschem file...\nContinue?" {} 0 1]
      } else { ;# $type == GENERATOR
        set answer 1
      }
      if { $answer eq {0}} {
        set file_dialog_retval {}
        return {}
      } else { ;# $answer == 1
        if { $type eq {GENERATOR} } {
          return "${fname}"
        }
        # $type == 0 but $answer==1 so return selected filename
        return "$fname"
      }
    # $type == SYMBOL or SCHEMATIC
    } elseif { $type ne {SYMBOL} && ($file_dialog_ext eq {*.sym}) } { ;# SCHEMATIC
      set answer [
        alert_ "$fname does not seem to be a SYMBOL file...\nContinue?" {} 0 1]
      if { $answer eq {0}} {
        set file_dialog_retval {}
        return {}
      } else {
        return "$fname"
      }
    } else { ;# SYMBOL
      return "$fname"
    }
  } else {
    return {}
  }
}

proc file_dialog_place_symbol {} {
  global file_dialog_retval

  set entry [.load.buttons_bot.entry get]
  # puts "entry=$entry"
  set file_dialog_retval  $entry
  set sym [file_dialog_getresult 2 0]
  # puts "sym=$sym"
  if { [xschem get ui_state] & 8192 } {
    xschem abort_operation
  }
  if {$sym ne {}} {
    xschem place_symbol "$sym"
  }
}

## SITE 1 of issue 1601. A binding script is Tcl source, evaluated fresh every
## time the event fires, so a file NAME spliced into it is CODE. Measured on the
## shipped Open dialog at f8647d8d: selecting a real schematic called
## `pwn[set ::CANARY OPEN_DIALOG]ed.sch` and letting the preview pane be exposed
## executed `set ::CANARY OPEN_DIALOG`. Nobody has to type anything -- the payload
## arrives as a file in a library directory, a PDK, a tarball or a git checkout.
## `list` quotes each element for exactly one round of parsing, which is exactly
## what a binding gets. See doc/claude/issues/1601-*.md.
## The DIRECT call below is NOT the same exposure and never was: `$f` there is one
## substitution whose result Tcl does not rescan (measured -- the canary stayed
## quiet on every direct call). Only the stored script was a defect.
proc file_dialog_display_preview {f} {
  set type [is_xschem_file $f]
  if { $type ne {0} } {
    if { [winfo exists .load] } {
      .load.l.paneright.draw configure -background {}
      xschem preview_window draw .load.l.paneright.draw $f
      set preview_script [list xschem preview_window draw .load.l.paneright.draw $f]
      bind .load.l.paneright.draw <Expose> $preview_script
      bind .load.l.paneright.draw <Configure> $preview_script
    }
  } else {
    bind .load.l.paneright.draw <Expose> {}
    bind .load.l.paneright.draw <Configure> {}
    .load.l.paneright.draw configure -background white
  }
}

proc file_dialog_right_listboxselect {dirselect} {
    global file_dialog_yview file_dialog_dir1 file_dialog_dir2  file_dialog_retval file_dialog_sel
    global OS file_dialog_loadfile file_dialog_index1 file_dialog_files1 file_dialog_globfilter
    global file_dialog_others
    set file_dialog_yview [.load.l.paneright.f.list yview]
    set file_dialog_sel [lindex [.load.l.paneright.f.list curselection] 0]

    if { $file_dialog_sel ne {} } {
      set curr_dir [abs_sym_path [lindex $file_dialog_files1 $file_dialog_index1]]
      set curr_item [.load.l.paneright.f.list get $file_dialog_sel]

      if {$curr_item eq {..}} {
        set file_dialog_d [file dirname $curr_dir]
      } elseif {$curr_item eq {.} } {
        set file_dialog_d  $curr_dir
      } else {
        if {$OS == "Windows"} {
          if {[regexp {^[A-Za-z]\:/$} $curr_dir]} {
            set file_dialog_d "$curr_dir$curr_item"
          } else {
            set file_dialog_d "$curr_dir/$curr_item"
          }
        } else {
          if {$curr_dir eq "/"} {
            set file_dialog_d "$curr_dir$curr_item"
          } else {
            set file_dialog_d "$curr_dir/$curr_item"
          }
        }
      }

      if { !$dirselect && [file isdirectory $file_dialog_d] } {
        .load.buttons_bot.entry delete 0 end
        set file_dialog_retval  {   }
        return
      }

      set file_dialog_dir1 $curr_dir
      set file_dialog_dir2 $curr_item

      set file_dialog_others {}
      if {$file_dialog_loadfile == 1} {
        foreach i [lrange [.load.l.paneright.f.list curselection] 1 end] {
          set file_dialog_retval [.load.l.paneright.f.list get $i]
          lappend file_dialog_others [file_dialog_getresult 1 0]
        }
      }
      set file_dialog_retval {} ;# we used this variable above to communicate with file_dialog_getresult


      if { [file isdirectory $file_dialog_d]} {
        bind .load.l.paneright.draw <Expose> {}
        bind .load.l.paneright.draw <Configure> {}
        .load.l.paneright.draw configure -background white
        file_dialog_set_home $file_dialog_d
        setglob $file_dialog_d
        file_dialog_set_colors2
        set file_dialog_dir1 $file_dialog_d
      } else {
        .load.buttons_bot.entry delete 0 end
        .load.buttons_bot.entry insert 0 $file_dialog_dir2

        file_dialog_display_preview  $file_dialog_d
        # puts "xschem preview_window draw .load.l.paneright.draw \"$file_dialog_dir1/$file_dialog_dir2\""
      }
    }
    if {$file_dialog_loadfile == 2} {
      # set to something different to any file to force a new placement in file_dialog_place_symbol
      set file_dialog_retval  {   }
    }
}

proc load_additional_files {} {
  global file_dialog_others

  if {$file_dialog_others ne {} } {
    foreach i $file_dialog_others {
      by_hand {xschem load_new_window $i}
    }
  }
}

proc fuzzy_subseq_score {q s} {
  set q [string tolower $q]
  regsub -all { } $q {} q
  set s [string tolower $s]
  set n [string length $q]
  set m [string length $s]
  if {$n == 0} { return 0 }
  if {$n > $m} { return -1 }
  set qi 0
  set last -2
  set score 0
  for {set i 0} {$i < $m && $qi < $n} {incr i} {
    if {[string index $q $qi] eq [string index $s $i]} {
      incr score 1
      if {$i == $last + 1} { incr score 3 }
      if {$i == 0} {
        incr score 6
      } else {
        if {[regexp {[/_\-. ]} [string index $s [expr {$i-1}]]]} { incr score 4 }
      }
      set last $i
      incr qi
    }
  }
  if {$qi < $n} { return -1 }
  return [expr {$score * 100 - $last}]
}

proc fuzzy_match_glob {pat name} {
  if {[regexp {^(.*)\{([^{}]+)\}(.*)$} $pat -> pre alts post]} {
    foreach alt [split $alts ","] {
      if {[string match "${pre}${alt}${post}" $name]} { return 1 }
    }
    return 0
  }
  return [string match $pat $name]
}

proc fuzzy_walk {dir maxdepth} {
  set out {}
  if {$maxdepth <= 0} { return $out }
  if {[catch {glob -nocomplain -directory $dir -tails *} entries]} { return $out }
  foreach e $entries {
    if {[string index $e 0] eq "."} { continue }
    set full [file join $dir $e]
    if {[file isdirectory $full]} {
      foreach sub [fuzzy_walk $full [expr {$maxdepth - 1}]] {
        lappend out [file join $e $sub]
      }
    } else {
      lappend out $e
    }
  }
  return $out
}

proc fuzzy_filter_files2 {q} {
  global file_dialog_files2 file_dialog_dir1 file_dialog_ext
  if {$q eq {}} {
    setglob $file_dialog_dir1
    return
  }
  set all [fuzzy_walk $file_dialog_dir1 6]
  set ext_pat $file_dialog_ext
  if {$ext_pat ne {} && $ext_pat ne {*}} {
    set filt {}
    foreach f $all {
      if {[fuzzy_match_glob $ext_pat [file tail $f]]} { lappend filt $f }
    }
    set all $filt
  }
  set scored {}
  foreach name $all {
    set sc [fuzzy_subseq_score $q $name]
    if {$sc >= 0} { lappend scored [list $sc $name] }
  }
  set sorted [lsort -decreasing -integer -index 0 $scored]
  set out {}
  set n 0
  foreach pair $sorted {
    if {$n >= 500} break
    lappend out [lindex $pair 1]
    incr n
  }
  set file_dialog_files2 $out
}

# global_initdir: name of global variable containing the initial directory
# loadfile: set to 0 if calling for saving instead of loading a file
#           set to 2 for non blocking operation (symbol insertion)
# confirm_overwrt: ask before overwriting an existing file
# initialf: fill the file entry box with this name (used when saving)
#
proc load_file_dialog {{msg {}} {ext {}} {global_initdir {INITIALINSTDIR}}
     {loadfile {1}} {confirm_overwrt {1}} {initialf {}}} {
  global file_dialog_index1 file_dialog_files2 file_dialog_files1 file_dialog_retval file_dialog_dir1 pathlist OS
  global file_dialog_default_geometry file_dialog_sp0 file_dialog_sp1 file_dialog_v_sp0 file_dialog_yview
  global file_dialog_names1 tcl_version file_dialog_globfilter file_dialog_dir2
  global file_dialog_save_initialfile file_dialog_loadfile file_dialog_ext

  if { [winfo exists .load] } {
    .load.buttons_bot.cancel invoke
  }
  set file_dialog_loadfile $loadfile
  if {$ext ne {}} {set file_dialog_ext $ext}
  set file_dialog_globfilter $file_dialog_ext

  set file_dialog_save_initialfile $initialf
  set file_dialog_retval {}
  upvar #0 $global_initdir initdir
  if { $loadfile != 2} {xschem set semaphore [expr {[xschem get semaphore] +1}]}
  toplevel .load -class Dialog
  wm title .load $msg
  # wm transient .load [xschem get topwindow]
  set_ne file_dialog_index1 0
  if { ![info exists file_dialog_files1]} {
    set file_dialog_files1 $pathlist
    file_dialog_set_names1
    update
    set file_dialog_index1 0
  }
  set_ne file_dialog_files2 {}
  panedwindow  .load.l -orient horizontal -height 8c
  if { $loadfile == 2} {frame .load.l.recent -takefocus 0}
  frame .load.l.paneleft -takefocus 0 -highlightcolor red -highlightthickness 2 -bg {grey90} \
    -highlightbackground [option get . background {}]
  eval [subst {listbox .load.l.paneleft.list -listvariable file_dialog_names1 -width 40 -height 12 \
    -fg black -background {grey90} -highlightthickness 0 -relief flat -borderwidth 0 \
    -yscrollcommand ".load.l.paneleft.yscroll set" -selectmode browse \
    -xscrollcommand ".load.l.paneleft.xscroll set" -exportselection 0}]
  if { ![catch {.load.l.paneleft.list cget -justify}]} {
    .load.l.paneleft.list configure -justify right
  }
  file_dialog_set_colors1
  scrollbar .load.l.paneleft.yscroll -command ".load.l.paneleft.list yview" -takefocus 0
  scrollbar .load.l.paneleft.xscroll -command ".load.l.paneleft.list xview" -orient horiz -takefocus 0
  bind .load.l.paneleft.list <<ListboxSelect>> {
    set file_dialog_sel [.load.l.paneleft.list curselection]
    if { $file_dialog_sel ne {} } {
      set file_dialog_dir1 [abs_sym_path [lindex $file_dialog_files1 $file_dialog_sel]]
      set file_dialog_index1 $file_dialog_sel

      set file_dialog_globfilter  *[.load.buttons_bot.src get]*
      if { $file_dialog_globfilter eq {**} } { set file_dialog_globfilter * }

      setglob $file_dialog_dir1
      file_dialog_set_colors2
    }
  }

  panedwindow .load.l.paneright -orient vertical
  frame .load.l.paneright.f -takefocus 0
  frame .load.l.paneright.draw -background white -height 3.8c -takefocus 0
  .load.l.paneright add .load.l.paneright.f
  .load.l.paneright add .load.l.paneright.draw -minsize 150

  if { ![catch {.load.l.paneright  panecget .load.l.paneright.f -stretch}]} {
    set optnever {-stretch never}
    set optalways {-stretch always}
  } else {
    set optnever {}
    set optalways {}
  }


  eval .load.l.paneright paneconfigure .load.l.paneright.f $optnever
  eval .load.l.paneright paneconfigure .load.l.paneright.draw $optalways

  if {$global_initdir eq {INITIALINSTDIR}} {
    set selmode browse
  } else {
    set selmode extended
  }

  listbox .load.l.paneright.f.list  -background {grey90} -listvariable file_dialog_files2 -width 20 -height 12\
    -fg black -highlightcolor red -highlightthickness 2 \
    -highlightbackground [option get . background {}] \
    -yscrollcommand ".load.l.paneright.f.yscroll set" -selectmode $selmode \
    -xscrollcommand ".load.l.paneright.f.xscroll set" -exportselection 0
  scrollbar .load.l.paneright.f.yscroll -command ".load.l.paneright.f.list yview" -takefocus 0
  scrollbar .load.l.paneright.f.xscroll -command ".load.l.paneright.f.list xview" -orient horiz -takefocus 0

  if { $loadfile == 2} {
    .load.l  add .load.l.recent
    c_toolbar::display
  }
  .load.l  add .load.l.paneleft -minsize 40
  .load.l  add .load.l.paneright -minsize 150
  eval .load.l paneconfigure .load.l.paneleft $optnever
  eval .load.l paneconfigure .load.l.paneright $optalways
  frame .load.buttons -takefocus 0
  frame .load.buttons_bot -takefocus 0
  button .load.buttons_bot.ok -width 5 -text OK -takefocus 0 -command "
    set file_dialog_retval \[.load.buttons_bot.entry get\]
    xschem preview_window destroy .load.l.paneright.draw {}
    destroy .load
    set $global_initdir \"\$file_dialog_dir1\"
  "
  button .load.buttons_bot.cancel -width 5 -text Cancel -takefocus 0 -command "
    set file_dialog_retval {}
    if {\$file_dialog_loadfile == 2} {xschem abort_operation}
    xschem preview_window destroy .load.l.paneright.draw {}
    destroy .load
    set $global_initdir \"\$file_dialog_dir1\"
  "
  wm protocol .load WM_DELETE_WINDOW {.load.buttons_bot.cancel invoke}
  button .load.buttons.home -width 5 -text {Home} -takefocus 0 -command {
    bind .load.l.paneright.draw <Expose> {}
    bind .load.l.paneright.draw <Configure> {}
    .load.l.paneright.draw configure -background white
    set file_dialog_files1 $pathlist
    file_dialog_set_names1
    update
    file_dialog_set_colors1
    .load.l.paneleft.list xview moveto 1
    set file_dialog_index1 0
    set file_dialog_dir1 [abs_sym_path [lindex $file_dialog_files1 $file_dialog_index1]]
    setglob $file_dialog_dir1
    file_dialog_set_colors2
    .load.l.paneleft.list selection clear 0 end
    .load.l.paneright.f.list selection clear 0 end
    .load.l.paneleft.list selection set $file_dialog_index1
  }
  label .load.buttons_bot.label  -text { File:}
  entry .load.buttons_bot.entry -highlightcolor red -highlightthickness 2 \
    -highlightbackground [option get . background {}]
  entry_replace_selection .load.buttons_bot.entry
  if { $loadfile == 1 } {
    # recent files / recent directories drop-down; .load.l.recent is taken
    # (insert symbol mode), hence the buttons_bot parent
    menubutton .load.buttons_bot.recent -text Recent -relief raised \
      -indicatoron 1 -takefocus 0 -menu .load.buttons_bot.recent.m
    menu .load.buttons_bot.recent.m -tearoff 0 \
      -postcommand {file_dialog_fill_recent_menu .load.buttons_bot.recent.m}
  }
  label .load.buttons_bot.srclab  -text { Search:}
  entry .load.buttons_bot.src -width 18 -highlightcolor red -highlightthickness 2 \
    -highlightbackground [option get . background {}]
  entry_replace_selection .load.buttons_bot.src
  .load.buttons_bot.src delete 0 end
  .load.buttons_bot.src insert 0 $file_dialog_globfilter
  if { $file_dialog_save_initialfile ne {} } {
    .load.buttons_bot.entry insert 0 $file_dialog_save_initialfile
  }
  bind .load.buttons_bot.src <KeyRelease> {
    if {$file_dialog_save_initialfile eq {} } {
      set file_dialog_globfilter  *[.load.buttons_bot.src get]*
      if { $file_dialog_globfilter eq {**} } { set file_dialog_globfilter * }
      setglob $file_dialog_dir1
      if {[.load.buttons_bot.entry get] ne {}} {
        .load.l.paneright.f.list yview moveto 1.0
      } else {
        if { [info exists file_dialog_yview]} {
         .load.l.paneright.f.list yview moveto  [lindex $file_dialog_yview 0]
        }
      }
    }
    # set to something different to any file to force a new placement in file_dialog_place_symbol
    set file_dialog_retval {   }
  }
  bind .load.buttons_bot.entry <ButtonPress> {
    # set to something different to any file to force a new placement in file_dialog_place_symbol
    set file_dialog_retval {   }
  }
  # break: don't fall through to the generic bind .load <Return> below
  bind .load.buttons_bot.entry <Return> {file_dialog_entry_enter; break}

  label .load.buttons_bot.fzflab -text { Fuzzy:}
  entry .load.buttons_bot.fzf -width 18 -highlightcolor red -highlightthickness 2 \
    -highlightbackground [option get . background {}]
  entry_replace_selection .load.buttons_bot.fzf
  bind .load.buttons_bot.fzf <KeyRelease> {
    fuzzy_filter_files2 [.load.buttons_bot.fzf get]
    file_dialog_set_colors2
    set file_dialog_retval {   }
  }
  bind .load.buttons_bot.fzf <FocusIn> {
    fuzzy_filter_files2 [.load.buttons_bot.fzf get]
    file_dialog_set_colors2
    set file_dialog_retval {   }
  }

  button .load.buttons.up -width 5 -text Up -command {load_file_dialog_up  $file_dialog_dir1} -takefocus 0
  label .load.buttons.mkdirlab -text { New dir: }
  entry .load.buttons.newdir -width 16 -takefocus 0
  entry_replace_selection .load.buttons.newdir
  button .load.buttons.mkdir -width 5 -text Create -takefocus 0 -command {
    load_file_dialog_mkdir [.load.buttons.newdir get]
  }
  button .load.buttons.rmdir -width 5 -text Delete -takefocus 0 -command {
    if { [.load.buttons.newdir get] ne {} } {
      file delete "${file_dialog_dir1}/[.load.buttons.newdir get]"
      setglob ${file_dialog_dir1}
      file_dialog_set_colors2
    }
  }
  button .load.buttons.pwd -text {Current dir} -takefocus 0 -command {load_file_dialog_up  [xschem get schname]}
  checkbutton .load.buttons.path -text {Library paths} -variable load_file_dialog_fullpath -takefocus 0 \
    -command {
      file_dialog_set_names1
      update
      file_dialog_set_colors1
      .load.l.paneleft.list xview moveto 1
    }

  pack .load.l -expand true -fill both
  pack  .load.l.paneleft.yscroll -side right -fill y
  pack  .load.l.paneleft.xscroll -side bottom -fill x
  pack  .load.l.paneleft.list -fill both -expand true -padx 12

  pack .load.buttons.home .load.buttons.up .load.buttons.pwd .load.buttons.path -side left
  pack .load.buttons.mkdirlab -side left
  pack .load.buttons.newdir -expand true -fill x -side left
  pack .load.buttons.rmdir .load.buttons.mkdir -side right
  pack .load.buttons_bot.srclab -side left
  pack .load.buttons_bot.src -side left
  pack .load.buttons_bot.fzflab -side left
  pack .load.buttons_bot.fzf -side left
  pack .load.buttons_bot.label -side left
  pack .load.buttons_bot.entry -side left -fill x -expand true
  if { $loadfile == 1 } { pack .load.buttons_bot.recent -side left -padx 2 }

  pack  .load.l.paneright.f.yscroll -side right -fill y
  pack  .load.l.paneright.f.xscroll -side bottom -fill x
  pack  .load.l.paneright.f.list -side bottom  -fill both -expand true

  pack .load.buttons_bot.cancel .load.buttons_bot.ok -side left
  pack .load.buttons_bot -side bottom -fill x
  pack .load.buttons -side bottom -fill x
  if { [info exists file_dialog_default_geometry]} {
     wm geometry .load "${file_dialog_default_geometry}"
  }
  file_dialog_set_home $initdir
  if { $loadfile != 2} {
    bind .load <Return> "
      set file_dialog_retval \[.load.buttons_bot.entry get\]
      if {\$file_dialog_retval ne {} && !\[file isdirectory \$file_dialog_retval\]} {
        bind .load.l.paneright.draw <Expose> {}
        bind .load.l.paneright.draw <Configure> {}
        xschem preview_window destroy .load.l.paneright.draw {}
        destroy .load
        set $global_initdir \"\$file_dialog_dir1\"
      }
    "
    bind .load.l.paneright.f.list <Double-Button-1> "
      set file_dialog_retval \[.load.buttons_bot.entry get\]
      if {\$file_dialog_retval ne {} && !\[file isdirectory \$file_dialog_retval\]} {
        bind .load.l.paneright.draw <Expose> {}
        bind .load.l.paneright.draw <Configure> {}
        xschem preview_window destroy .load.l.paneright.draw {}
        destroy .load
        set $global_initdir \"\$file_dialog_dir1\"
      }
    "
  }
  bind .load <Escape> "
    set file_dialog_retval {}
    if {\$file_dialog_loadfile == 2} {xschem abort_operation}
    xschem preview_window destroy .load.l.paneright.draw {}
    destroy .load
    set $global_initdir \"\$file_dialog_dir1\"
  "
  # don't hijack H/U typed into one of the entry widgets
  bind .load <KeyPress-H> {
    if { [focus] eq {} || [winfo class [focus]] ne {Entry} } {.load.buttons.home invoke}
  }
  bind .load <KeyPress-U> {
    if { [focus] eq {} || [winfo class [focus]] ne {Entry} } {.load.buttons.up invoke}
  }
  ### update

  if { [info exists file_dialog_v_sp0] } {
    eval .load.l.paneright sash mark 0 [.load.l.paneright sash coord 0]
    eval .load.l.paneright sash dragto 0 [subst {1 $file_dialog_v_sp0}]
  }

  if { [info exists file_dialog_sp0] } {
    if { $file_dialog_loadfile == 2} {
      eval .load.l sash mark 1 [.load.l sash coord 1]
      eval .load.l sash dragto 1 [subst {$file_dialog_sp0 1}]
    } else {
      eval .load.l sash mark 0 [.load.l sash coord 0]
      eval .load.l sash dragto 0 [subst {$file_dialog_sp0 1}]
    }
  }
  if { $file_dialog_loadfile == 2 && [info exists file_dialog_sp1] } {
    eval .load.l sash mark 0 [.load.l sash coord 0]
    eval .load.l sash dragto 0 [subst {$file_dialog_sp1 1}]
  }
  ### update
  .load.l.paneleft.list xview moveto 1

  bind .load <Configure> {
    set file_dialog_v_sp0 [lindex [.load.l.paneright sash coord 0] 1]
    if { $file_dialog_loadfile == 2} {
      set file_dialog_sp0 [lindex [.load.l sash coord 1] 0]
    } else {
      set file_dialog_sp0 [lindex [.load.l sash coord 0] 0]
    }
    if {$file_dialog_loadfile == 2} {
      set file_dialog_sp1 [lindex [.load.l sash coord 0] 0]
    }
    set file_dialog_default_geometry [wm geometry .load]
    .load.l.paneleft.list xview moveto 1
    # regsub {\+.*} $file_dialog_default_geometry {} file_dialog_default_geometry
  }

  bind .load.l.paneright.f.yscroll <Motion> {
    set file_dialog_yview [.load.l.paneright.f.list yview]
  }

  xschem preview_window create .load.l.paneright.draw {}
  set file_dialog_dir1 [abs_sym_path [lindex $file_dialog_files1 $file_dialog_index1]]
  setglob $file_dialog_dir1
  file_dialog_set_colors2


  if {$file_dialog_loadfile == 2} {
    bind .load <Leave> {
      if { {%W} eq {.load} && $file_dialog_retval ne {} && [.load.buttons_bot.entry get] ne $file_dialog_retval} {
        file_dialog_place_symbol
      }
    }
  }

  bind .load.l.paneright.f.list <KeyRelease-Return> {
    file_dialog_right_listboxselect 1
  }

  bind .load.l.paneright.f.list <ButtonRelease-1> {
    file_dialog_right_listboxselect 1
  }

  bind .load.l.paneright.f.list <KeyRelease-Up> {
    file_dialog_right_listboxselect 0
  }

  bind .load.l.paneright.f.list <KeyRelease-Down> {
    file_dialog_right_listboxselect 0
  }

  # bind .load.l.paneright.f.list <<ListboxSelect>> {
  #   file_dialog_right_listboxselect
  # }

  if { [info exists file_dialog_yview]} {
   .load.l.paneright.f.list yview moveto  [lindex $file_dialog_yview 0]
  }
  if {$loadfile == 1} {
    # open/merge/compare: the File: entry is the type/paste-a-path fast path
    focus .load.buttons_bot.entry
  } else {
    focus .load.buttons_bot.src
    .load.buttons_bot.src selection range 0 end
  }
  if {$loadfile != 2} {
    tkwait window .load
    xschem set semaphore [expr {[xschem get semaphore] -1}]
  }
  return [file_dialog_getresult $loadfile $confirm_overwrt]
}

# recursive procedure. Returns list of directories containing
# files by extension 'ext' from a list of supplied 'paths'
# if paths empty use XSCHEM_LIBRARY_PATH list.
# 'levels' is set to the number of levels to descend into.
# 'level' is used internally by the function and should not be set.
# incl_base_levels: if set to 1 always include level 0 dirs
proc get_list_of_dirs_with_files {{paths {}} {levels -1} \
                                  {ext {\.(sch|sym)$}}  \
                                  {level -1} \
                                  {incl_base_levels 1} \
                                 } {
  # puts "get_list_of_dirs_with_files paths=$paths"
  global pathlist
  set dir_with_symbols {}
  if {$level == -1} { set level 0}
  if {$levels >=0 && $level > $levels} {return {}}
  if {$paths eq {}} {set paths $pathlist}


  # if invalid pattern set to empty
  set err [catch {regexp $ext {12345}} res]
  if {$err} {set ext {}}
  foreach i $paths {
    # puts "dir:$i"
    set filelist [glob -nocomplain -directory $i -type f *]
    set there_are_symbols 0
    if {$incl_base_levels == 0 || $level > 0} {
      foreach f $filelist {
        if {[is_backup_file $f]} { continue } ;# ~ backups don't make a dir "have cells"
        if {[regexp $ext $f]} {
          # puts "match: $f"
          set there_are_symbols 1
          break
        }
      }
    }
    if {($incl_base_levels && $level == 0) || $there_are_symbols} {
      lappend dir_with_symbols $i
    }
    set dirlist [lsort -dictionary [glob -nocomplain -directory $i -type d *]]
    if {$level < $levels} {
      foreach d $dirlist {
        set dirs [get_list_of_dirs_with_files [list $d] $levels $ext [expr {$level + 1} ]]
        if { $dirs ne {}} {
          foreach dd $dirs {
            if {[lsearch $dir_with_symbols $dd] < 0} {
              lappend dir_with_symbols $dd
            }
          }
        }
      }
    }
  }
  return $dir_with_symbols
}

#######################################################################
##### new alternate file_chooser browser
#######################################################################

#### Display preview of selected symbol and start sym placement
proc file_chooser_draw_preview {f} {
  global file_chooser
  # puts "file_chooser_draw_preview"
  if {[winfo exists .ins]} {
    .ins.center.right configure -bg {}
    xschem preview_window create .ins.center.right {}
    xschem preview_window draw .ins.center.right $f


    ## preview window draw causes a save / restore context.
    ## restore_ctx writes XSCHEM_LIBRARY_PATH --> set_paths --> .ins.top4.reset invoke
    ## this rewrites the file_chooser(dirtails) list variable and list loses selection...
    # .ins.center.leftdir.l selection set  [.ins.center.leftdir.l index active]

    ## SITE 2 of issue 1601. The braces used to be INSIDE a double-quoted string
    ## that $f was interpolated into, so they were not protection: a name holding
    ## a close brace terminated the group early and the rest of the name became
    ## script. Measured on a real <Expose> with a schematic whose name was a
    ## close brace, a semicolon, a `set` command and a reopening brace: it ran.
    ## `list` builds the same script as data instead.
    ## ⚠ THE HOSTILE NAME IS DESCRIBED, NOT QUOTED, AND THAT IS DELIBERATE. A
    ## comment lives inside this proc's brace-quoted body, and Tcl counts braces
    ## before it ever notices a `#`: an unbalanced brace here silently ends the
    ## enclosing `if` early, so the lines below it run unguarded and the body's
    ## own closing brace becomes a command. Measured -- this exact comment, with
    ## the name quoted verbatim, made file_chooser_draw_preview raise an
    ## `invalid command name` error naming a close brace, on every call.
    ## Rows S15, B17 and B18 hold it. See doc/claude/issues/1601-*.md.
    set preview_script [list xschem preview_window draw .ins.center.right $f]
    bind .ins.center.right <Expose> $preview_script
    bind .ins.center.right <Configure> $preview_script
    if {$file_chooser(action) eq {symbol}} {
      file_chooser_place symbol
    }
    if {$file_chooser(action) eq {symbol1}} {
      set file_chooser(action) {load}
      file_chooser_place symbol
    }
  }
}

proc file_chooser_preview {} {
  # puts "file_chooser_preview"
  global file_chooser
  if {[info exists file_chooser(f)]} {
    after cancel ".ins.center.right configure -bg white"
    ## SITE 3 of issue 1601, and the half that is easy to get wrong. `after
    ## cancel` matches on the SCRIPT STRING, so this spelling must be built
    ## exactly the way the `after 200` below builds it -- both through `list` --
    ## or the cancel stops matching and a stale preview redraw survives.
    ## Row C1 of tests/headless/test_preview_name_inject_1601.tcl measures that.
    after cancel [list file_chooser_draw_preview $file_chooser(f)]
    unset file_chooser(f)
  }
  xschem preview_window close .ins.center.right {}
  bind .ins.center.right <Expose> {}
  bind .ins.center.right <Configure> {}
  set sel [lindex [.ins.center.left.l curselection] 0]
  if {$sel ne {} && [info exists file_chooser(fullpathlist)]} {
    # puts "set fileindex=$sel"
    .ins.center.left.l see $sel
    set f [lindex $file_chooser(fullpathlist) $sel]
    # puts "file_chooser_preview: f=$f"
    if {$f ne {}} {
      set file_chooser(f) $f
      set type [is_xschem_file $f]
      if {$type ne {0}} {
        set dir [rel_sym_path $f]
        set file_chooser(abs_filename) $f
        set file_chooser(rel_filename) $dir
        # global used to cancel delayed script
        ## SITE 4 of issue 1601. `after` takes a script, so the same brace
        ## termination applied here on a different clock -- and this one needs no
        ## <Expose> at all, it fires on a 200 ms timer as soon as the entry is
        ## selected. Built through `list`, in the same spelling as the `after
        ## cancel` in file_chooser_preview, so the cancel still matches.
        after 200 [list file_chooser_draw_preview $f]
      } else {
        after 200 {.ins.center.right configure -bg white}
      }
    }
  }
}

proc file_chooser_dirlist {} {
  # puts "file_chooser_dirlist [xschem get topwindow]"
  global file_chooser pathlist dark_gui_colorscheme new_file_browser_depth new_file_browser_ext
  if {$dark_gui_colorscheme} { set col {cyan} } else { set col {blue} }
  # regenerate list of dirs
  set file_chooser(dirs) [
    get_list_of_dirs_with_files {} $new_file_browser_depth $new_file_browser_ext
  ]
  set file_chooser(dirtails) {}
  set path_l  $pathlist
  foreach i $file_chooser(dirs) {
    set found 0
    foreach p $path_l {
      ## p = /home/schippes/.xschem/xschem_library
      ## i = /home/schippes/.xschem/xschem_library/matias_ota_5t
      ## --> t = xschem_library/matias_ota_5t
      if {[string first $p $i] == 0} {
        set pp [file dirname $p]/
        set t [substring_remove $pp $i begin]
        # puts "$p\n  $pp\n  $i\n  $t"
        if {$t ne $i} {
          lappend file_chooser(dirtails) $t
          set found 1
          break
        }
      }
    }
    if {$found == 0} {lappend file_chooser(dirtails) [file tail $i]}
  }
  set i 0
  foreach p $file_chooser(dirs) {
    # puts "--> $p"
    if {[lsearch -exact $path_l $p] != -1} {
      .ins.center.leftdir.l itemconfigure $i -foreground $col -selectforeground $col
    }
    incr i
  }
}

#### fill list of files matching pattern
proc file_chooser_filelist {} {
  global file_chooser new_file_browser_ext new_file_browser_depth
  if {![info exists file_chooser(dirs)]} {return}
  set sel [lindex [.ins.center.leftdir.l curselection] 0]
  if {$sel eq {}} { return }
  set file_chooser(dirindex) $sel
  set path [lindex $file_chooser(dirs) $sel]
  set file_chooser(abs_filename) $path
  set file_chooser(rel_filename) {}
  # check if regex is valid
  set regex $file_chooser(regex)
  set err [catch {regexp $regex {12345}} res]
  if {$err} {set regex {}}
  set f {}
  if {$path ne {} } {
    if {$file_chooser(searchall) == 0} {
      set f [match_file $regex [list $path] 0 $file_chooser(fullpath)]
    } else {
      set f [match_file $regex {} $new_file_browser_depth $file_chooser(fullpath)]
    }
  }
  set filelist {}
  set file_chooser(fullpathlist) {}
  set sel [lindex [.ins.center.left.l curselection] 0]
  if {$sel ne {}} {
    # puts "set fileindex=$sel"
  }
  if {$sel eq {}} { set sel 0}
  .ins.center.left.l selection clear 0 end
  .ins.center.left.l activate $sel
  .ins.center.left.l selection set $sel
  # just check if pattern is a valid regexp
  set nfbe $new_file_browser_ext
  set err [catch {regexp $nfbe {12345}} res1]
  if {$err} {set nfbe {}}
  foreach i $f {
    if {$file_chooser(searchall) == 0} {
      set fname [file tail $i]
    } else {
      set fname $i
    }
    set err [catch {regexp $nfbe $fname} type]
    if {!$err && $type} {
      lappend filelist $fname
      lappend file_chooser(fullpathlist) $i
    }
  }
  set file_chooser(nitems) [llength $filelist]
  # assign listbox variable all at the end, it is faster...
  set file_chooser(files) $filelist
}

# called when double clicking a file item in the file_chooser file listbox
proc file_chooser_symbol_or_schematic {{shift 0}} {
  global file_chooser
  if {[xschem get semaphore] > 0} {return}
  set sel [.ins.center.left.l index active]
  if {$sel ne {}} {
    set f [lindex $file_chooser(fullpathlist) $sel]
    if {$f ne {}} {
      set type [is_xschem_file $f]
      if {$type eq {SCHEMATIC}} {
        if {$shift == 0} {
          file_chooser_place load
        } else {
          file_chooser_place load_new_win
        }
      } elseif {$type eq {SYMBOL}} {
        if {$shift == 0} {
          set file_chooser(action) {symbol1} ;# only one time insert symbol
          file_chooser_preview
        } else {
          file_chooser_place load_new_win
        }
      }
    }
  }
}

proc file_chooser_place {action} {
  # puts file_chooser_place
  global file_chooser open_in_new_window
  if {[xschem get semaphore] > 0} {return}
  set sel [.ins.center.left.l index active]
  if {$sel ne {}} {
    set f [lindex $file_chooser(fullpathlist) $sel]
    if {$f ne {}} {
      set type [is_xschem_file $f]
      # puts "file_chooser_place: file=$f, type=$type"
      if {$type ne {0}} {
        if { [xschem get ui_state] & 8192 } {
          xschem abort_operation
        }
        if {$action eq {symbol}} {
          xschem place_symbol $f
        } elseif {$action eq {load}} {
          if {$open_in_new_window} {
            by_hand {xschem load_new_window $f}
            xschem log_action "xschem load_new_window {$f}"
          } else {
            by_hand {
              xschem load -gui $f
            }
          }
        } elseif {$action eq {load_new_win}} {
         by_hand {xschem load_new_window $f}
         xschem log_action "xschem load_new_window {$f}"
        }
      }
    }
  }
}

proc file_chooser_select {f} {
  global file_chooser
  if {$f ne {} && [info exists file_chooser(dirs)] && [info exists file_chooser(files)]} {
    set dir [file dirname $f]
    if {$file_chooser(searchall) == 0} {
      set file [file tail $f]
    } else {
      set file $f
    }
    # puts "file=$file"
    # puts "   dir=$dir"
    set dirindex [lsearch -exact  $file_chooser(dirs) $dir]
    if {$dirindex != -1} {
      # puts "dirindex=$dirindex"
      .ins.center.leftdir.l activate $dirindex
      .ins.center.leftdir.l selection clear 0 end
      .ins.center.leftdir.l selection set $dirindex
      .ins.center.leftdir.l see $dirindex
      file_chooser_filelist
      set fileindex [lsearch -exact  $file_chooser(files) $file]
      if {$fileindex != -1} {
        # puts "fileindex=$fileindex"
        .ins.center.left.l selection clear 0 end
        .ins.center.left.l activate $fileindex
        .ins.center.left.l selection set $fileindex
        .ins.center.left.l see $fileindex
        file_chooser_preview
      }
    }
  }
}

proc file_chooser_search {{current {}}} {
  global file_chooser new_file_browser_depth new_file_browser_ext
  # just check if pattern is a valid regexp
  set nfbe $new_file_browser_ext
  set err [catch {regexp $nfbe {12345}} res1]
  if {$err} {set nfbe {}}
  set regex $file_chooser(regex)
  # check if regex is valid
  set err [catch {regexp $regex {12345}} res]
  if {$err} {set regex {}}
  set nth 0
  set f {}
  if {$file_chooser(dirs) ne {} } {
    set allfiles [
      match_file $regex {} $new_file_browser_depth $file_chooser(fullpath)
    ]
    foreach i $allfiles {
      set err [catch {regexp $nfbe $i} type]
      if {!$err && $type} {
        incr nth
        if {$current ne {}} {
          set dir1 [file dirname $i]
          set sel [.ins.center.leftdir.l index active]
          if {$sel ne {}} {
            set dir2 [lindex $file_chooser(dirs) $sel]
            # puts "  dir1=$dir1\n  dir2=$dir2\n  sel=$sel\n------\n"
            if {$dir2 ne {}} {
              if {$dir1 eq $dir2} {
                set f $i
                set file_chooser(nth) $nth
	        break
              }
            }
          }
        } else {
          if {$nth == $file_chooser(nth)} {
            set f $i
            break
          }
        }
      }
    }
  }
  if {$f ne {}} {
    file_chooser_select $f ;# calls file_chooser_filelist
  } else {
    file_chooser_filelist
    if {$file_chooser(nth) > 0} {
      incr file_chooser(nth) -1
    } else {
      set file_chooser(nth) 1
    }
  }
}

proc file_chooser_browsedir {} {
  set pos [.editpaths.center.paths index insert]
  set row [regsub {\..*} $pos {}]
  set initialdir [.editpaths.center.paths get ${row}.0 "${row}.0 + 1 lines - 1 chars"]
  # puts $initialdir
  if {$row > 1} {
    incr row -1
  }
  # puts $row

  set dir [tk_chooseDirectory -initialdir $initialdir -parent .editpaths \
          -title {Directory to add to search paths}]
  # puts $dir

  if {$dir ne {}} {
    .editpaths.center.paths insert ${row}.0 ${dir}\n
  }
}

proc file_chooser_set_paths {} {
  global XSCHEM_LIBRARY_PATH
  if {$tctx::rcode == 1} {
    set paths $tctx::retval
    regsub -all -line {^[ \t]*\n} $paths {} paths ;# remove blank lines
    regsub -all \n $paths : paths
    set XSCHEM_LIBRARY_PATH $paths
  }
}

proc file_chooser_edit_paths {} {
  global pathlist XSCHEM_LIBRARY_PATH dark_gui_colorscheme file_chooser
  if {$dark_gui_colorscheme} { set col {cyan} } else { set col {blue} }
  set tctx::rcode 0
  if {[winfo exists .editpaths]} {
    raise .editpaths
    return
  }
  toplevel .editpaths
  frame .editpaths.top
  frame .editpaths.top2
  frame .editpaths.center
  frame .editpaths.bottom

  pack .editpaths.top -side top -fill x
  pack .editpaths.top2 -side top -fill x
  pack .editpaths.center -side top -expand 1 -fill both
  pack .editpaths.bottom -side top -fill x
  text .editpaths.center.paths -height 30 -width 80 -foreground $col
  pack .editpaths.center.paths

  button .editpaths.bottom.ok -text OK -command {
    set tctx::rcode 1
    set tctx::retval [.editpaths.center.paths get 1.0 {end - 1 chars}]
    file_chooser_set_paths
    .ins.top4.reset invoke
    destroy .editpaths
  }

  button .editpaths.bottom.apply -text Apply -command {
    set tctx::rcode 1
    set tctx::retval [.editpaths.center.paths get 1.0 {end - 1 chars}]
    file_chooser_set_paths
    .ins.top4.reset invoke
  }
  button .editpaths.bottom.dismiss -text Dismiss -command {
    destroy .editpaths
  }
  button .editpaths.bottom.browse -text {Browse directory} -command {
    file_chooser_browsedir
  }

  button .editpaths.bottom.show -text {Show resulting XSCHEM_LIBRARY_PATH} -command {
    set tctx::rcode 1
    set tctx::retval [.editpaths.center.paths get 1.0 {end - 1 chars}]
    file_chooser_set_paths
    .ins.top4.reset invoke
    if {[winfo exists .editdata]} {destroy .editdata}
    editdata "set XSCHEM_LIBRARY_PATH {$XSCHEM_LIBRARY_PATH}" {XSCHEM_LIBRARY_PATH} char 0
  }

  wm protocol .editpaths WM_DELETE_WINDOW {.editpaths.bottom.dismiss invoke}
  bind .editpaths  <KeyPress-Escape> {.editpaths.bottom.dismiss invoke}
  pack .editpaths.bottom.ok .editpaths.bottom.apply .editpaths.bottom.dismiss -side left
  pack .editpaths.bottom.browse .editpaths.bottom.show -side left

  set paths $XSCHEM_LIBRARY_PATH
  regsub {^[ :]+} $paths {} paths ;# remove leading : if present
  regsub {[ :]+$} $paths {} paths ;# remove trailing : if present
  regsub -all {:} $paths \n paths
  .editpaths.center.paths delete 1.0 end
  .editpaths.center.paths insert 1.0 $paths
}

proc file_chooser_saveas {} {
  global file_chooser

  set f $file_chooser(abs_filename)
  if {[file exists $f]} {
    if {[file isdirectory $f]} {return}
    if {[xschem get modified]} { ;# modified
      if {[xschem get schname] eq $f} { ;# file name not changed
        xschem saveas
        .ins.top2.save configure -bg [option get . background {}]
        file_chooser_filelist
      } else { ;# file name changed
        set answer [tk_messageBox -message "Warning: file $f already exists. Overwrite?" \
            -icon warning -parent .ins -type okcancel]
        if {$answer ne {ok}} { return }
        xschem saveas
        .ins.top2.save configure -bg [option get . background {}]
        file_chooser_filelist
      }
    } else { ;# not modified
      if {[xschem get schname] eq $f} { ;# file name not changed
        # ...
      } else { ;# file name changed
        set answer [tk_messageBox -message "Warning: file $f already exists. Overwrite?" \
            -icon warning -parent .ins -type okcancel]
        if {$answer ne {ok}} { return }
        xschem saveas
        .ins.top2.save configure -bg [option get . background {}]
        file_chooser_filelist
      }
    }
  } else { ;# file does not exist
    xschem saveas $f
    .ins.top2.save configure -bg [option get . background {}]
    file_chooser_filelist
  }
}

proc file_chooser_delete {} {
  global file_chooser

  set f $file_chooser(abs_filename)
  if {[file exists $f]} {
    if {[file isdirectory $f]} { return }
    set answer [tk_messageBox -message "Delete $f ?" \
        -icon warning -parent .ins -type okcancel]
    if {$answer eq {ok}} {
      file delete -force $f
      file_chooser_filelist
    }
  }
}

proc fuzzy_chooser_inline {q} {
  global file_chooser new_file_browser_depth new_file_browser_ext pathlist
  if {$q eq {}} {
    set file_chooser(files) {}
    set file_chooser(fullpathlist) {}
    set file_chooser(nitems) 0
    .ins.center.leftdir.l selection clear 0 end
    file_chooser_dirlist
    return
  }
  set nfbe $new_file_browser_ext
  if {[catch {regexp $nfbe {12345}}]} { set nfbe {} }
  set allfiles [match_file {} {} $new_file_browser_depth 1]
  set scored {}
  foreach f $allfiles {
    if {$nfbe ne {}} {
      set ok 0
      catch {set ok [regexp $nfbe $f]}
      if {!$ok} continue
    }
    set sc [fuzzy_subseq_score $q $f]
    if {$sc >= 0} { lappend scored [list $sc $f] }
  }
  set sorted [lsort -decreasing -integer -index 0 $scored]
  set hits {}
  set n 0
  foreach pair $sorted {
    if {$n >= 500} break
    lappend hits [lindex $pair 1]
    incr n
  }
  set seen_dir [dict create]
  set new_dirs {}
  foreach f $hits {
    set d [file dirname $f]
    if {![dict exists $seen_dir $d]} {
      dict set seen_dir $d 1
      lappend new_dirs $d
    }
  }
  set new_tails {}
  foreach d $new_dirs {
    set t {}
    foreach p $pathlist {
      set pp [file dirname $p]/
      if {[string first $pp $d] == 0} {
        set t [string range $d [string length $pp] end]
        break
      }
    }
    if {$t eq {}} { set t [file tail $d] }
    lappend new_tails $t
  }
  set file_chooser(dirs) $new_dirs
  set file_chooser(dirtails) $new_tails
  set file_chooser(files) $hits
  set file_chooser(fullpathlist) $hits
  set file_chooser(nitems) [llength $hits]
  global dark_gui_colorscheme
  if {$dark_gui_colorscheme} { set col cyan } else { set col blue }
  set i 0
  foreach p $file_chooser(dirs) {
    if {[lsearch -exact $pathlist $p] != -1} {
      .ins.center.leftdir.l itemconfigure $i -foreground $col -selectforeground $col
    } else {
      .ins.center.leftdir.l itemconfigure $i -foreground black -selectforeground black
    }
    incr i
  }
}

proc file_chooser {} {
  global file_chooser new_file_browser_ext new_file_browser_depth USER_CONF_DIR
  set file_chooser(action) load
  set file_chooser(old_new_file_browser_ext) $new_file_browser_ext
  set file_chooser(old_new_file_browser_depth) $new_file_browser_depth
  set_ne file_chooser(fullpath) 0
  set_ne file_chooser(ontop) 0
  set file_chooser(enter) 1 ;# let file_chooser show current open schematic file name when mouse enters
  # xschem set semaphore [expr {[xschem get semaphore] +1}]
  if {[winfo exists .ins]} {
    raise .ins
    return
  }
  set_ne file_chooser(regex) {}
  set_ne file_chooser(nth) 1
  toplevel .ins
  wm title .ins "File Browser"
  if {$file_chooser(ontop)} {
    wm transient .ins [xschem get topwindow]
  } else {
    wm transient .ins {}
  }
  frame .ins.top -takefocus 0
  frame .ins.top2 -takefocus 0
  frame .ins.top3 -takefocus 0
  frame .ins.top4 -takefocus 0
  panedwindow  .ins.center -orient horizontal
  frame .ins.center.leftdir  -takefocus 0
  frame .ins.center.left  -takefocus 0
  frame .ins.center.right -width 50 -height 40 -bg white -takefocus 0
  .ins.center add .ins.center.leftdir
  .ins.center add .ins.center.left
  .ins.center add .ins.center.right
  frame .ins.bottom  -takefocus 0
  pack .ins.top -side top -fill x
  pack .ins.top2 -side top -fill x
  pack .ins.top3 -side top -fill x
  pack .ins.top4 -side top -fill x
  pack .ins.center -side top -expand 1 -fill both
  pack .ins.bottom -side top -fill x

  listbox .ins.center.leftdir.l -listvariable file_chooser(dirtails) -width 40 -height 5 \
    -yscrollcommand ".ins.center.leftdir.s set" -highlightcolor red -highlightthickness 2 \
    -activestyle underline -highlightbackground [option get . background {}] \
    -exportselection 0

  balloon .ins.center.leftdir.l [string cat \
    "The list of search paths is shown here\n" \
    "The directories provided in the\n" \
    "XSCHEM_LIBRARY_PATH are shown with a\n" \
    "different background.\n" \
    "Subdirectories as deep as specified in the\n" \
    "\"Levels down\" entry are shown after the\n" \
    "primary directory.\n" \
    "Only directories containing xschem files\n" \
    "matching the \"Ext\" pattern are shown."] 0 1 3000
  listbox .ins.center.left.l -listvariable file_chooser(files) -width 20 -height 5 \
    -yscrollcommand ".ins.center.left.s set" -highlightcolor red -highlightthickness 2 \
    -activestyle underline -highlightbackground [option get . background {}] \
    -exportselection 0

  balloon .ins.center.left.l [string cat \
    "List of symbols in selected directory\n" \
    "Double click on a schematic will load in current window\n" \
    "Shift-Double click on a schematic will load it in a new window\n" \
    "Double click on a symbol will place the symbol in current window\n" \
    "Shift-Double click on a symbol will load it in a new window"] 0 1 3000
  scrollbar .ins.center.leftdir.s -command ".ins.center.leftdir.l yview" -takefocus 0
  scrollbar .ins.center.left.s -command ".ins.center.left.l yview" -takefocus 0

  pack .ins.center.left.l -expand 1 -fill both -side left
  pack .ins.center.left.s -fill y -side left

  pack .ins.center.leftdir.l -expand 1 -fill both -side left
  pack .ins.center.leftdir.s -fill y -side left

  label .ins.top2.dir_l -text {Full path:} -width 12
  entry .ins.top2.dir_e -width 20 -state normal -textvariable file_chooser(abs_filename) \
    -readonlybackground [option get . background {}] -takefocus 0

  button .ins.top2.save  -takefocus 0 -text {Save current window} -command {
    set file_chooser(regex) {}
    file_chooser_select [xschem get schname]
    file_chooser_saveas
  }
  button .ins.top2.delete  -takefocus 0 -text {Delete} -command {
    file_chooser_delete
  }

  balloon .ins.top2.delete "Delete the shown file"
  label .ins.top3.pat_l -text Pattern: -width 12
  balloon .ins.top3.pat_l {Show files matching regular expression}
  entry .ins.top3.pat_e -width 30 -highlightcolor red -highlightthickness 2 \
     -textvariable file_chooser(regex) -highlightbackground [option get . background {}]
  balloon .ins.top3.pat_e {Show files matching regular expression}
  label .ins.top.dir_l -text { Symbol Reference in schematic: }
  balloon .ins.top.dir_l "This is the relative path of the symbol\nwhen instantiated in the schematic"
  entry .ins.top.dir_e -width 25 -state readonly -relief flat -textvariable file_chooser(rel_filename) \
    -readonlybackground [option get . background {}] -takefocus 0
  balloon .ins.top.dir_e "This is the relative path of the symbol\nwhen instantiated in the schematic"
  button .ins.top.editpaths -takefocus 0 -text {Edit library paths} -command {
    file_chooser_edit_paths
  }
  balloon .ins.top.editpaths [string cat \
    "Allows to edit XSCHEM_LIBRARY_PATH.\n" \
    "A hash (#) before a line will comment out\n" \
    "the path so it will not be used. You can enable it\n" \
    "later by removing the hash comment character"]
  checkbutton .ins.top.ontop  -takefocus 0 -text {Ontop   } -variable file_chooser(ontop) \
    -command {
      if { $file_chooser(ontop) } {
        wm transient .ins [xschem get topwindow]
      } else {
        wm transient .ins {}
      }
    }
  balloon .ins.top.ontop "Make the file browser window always\nshow above current xschem window"
  label .ins.top.lev_l -text {Levels down:}
  entry .ins.top.lev_e -width 3  -takefocus 0 -textvariable new_file_browser_depth
  label .ins.top3.ext_l -text {  Extension:}
  balloon .ins.top3.ext_l "Show only files matching the\nextension regular expression"
  entry .ins.top3.ext_e -width 30 -takefocus 0  -state normal -textvariable new_file_browser_ext
  balloon .ins.top3.ext_e "Show only files matching the\nextension regular expression"

  label .ins.top3.fzf_l -text {  Fuzzy:}
  entry .ins.top3.fzf_e -width 25 -highlightcolor red -highlightthickness 2 \
    -highlightbackground [option get . background {}]
  balloon .ins.top3.fzf_e "Subsequence-match across all library paths.\nLeft pane shows dirs with hits; middle pane shows full paths."
  bind .ins.top3.fzf_e <KeyRelease> {
    fuzzy_chooser_inline [.ins.top3.fzf_e get]
  }
  bind .ins.top3.fzf_e <FocusIn> {
    fuzzy_chooser_inline [.ins.top3.fzf_e get]
  }

  button .ins.top4.reset -takefocus 0 -text "Reset" -command {
    set file_chooser(regex) {}
    set file_chooser(abs_filename) {}
    set file_chooser(rel_filename) {}
    set file_chooser(fullpathlist) {}
    set file_chooser(files) {}
    .ins.center.left.l selection clear 0 end
    xschem preview_window close .ins.center.right {}
    .ins.center.right configure -bg white
    file_chooser_dirlist
    file_chooser_filelist
    file_chooser_select [xschem get schname]
  }
  balloon .ins.top4.reset "Reset and re-reads list of files"

  button .ins.top4.search_curr -takefocus 0 -text {Search curr. dir.} -activebackground red -command {
    file_chooser_search current
  }
  balloon .ins.top4.search_curr "Show and select match\n in current directory"
  checkbutton .ins.top4.search_all -takefocus 0 -variable file_chooser(searchall) -text {Search all} \
    -activebackground red -command {
      file_chooser_search
    }
  balloon .ins.top4.search_all "Show all matches in all directories"
  button .ins.top4.search -takefocus 0 -text {Search first} -activebackground red -command {
    set file_chooser(nth) 1
    file_chooser_search
  }
  balloon .ins.top4.search "Show and select first match\nlooking in all directories"
  button .ins.top4.prev -takefocus 0 -text Prev -command {
    incr file_chooser(nth) -1
    file_chooser_search
  }
  balloon .ins.top4.prev {show and select previous match}
  button .ins.top4.next -takefocus 0 -text Next -command {
    incr file_chooser(nth)
    file_chooser_search
  }
  balloon .ins.top4.next {show and select next match}
  checkbutton .ins.top4.fullpath -takefocus 0 -variable file_chooser(fullpath) -text {match full path  }
  balloon .ins.top4.fullpath "Perform regular expression matching on\nfull path instead of only file name"
  button .ins.top4.clear -takefocus 0 -text Clear -command {
    .ins.top3.pat_e delete 0 end
    file_chooser_filelist
    file_chooser_preview
  }
  balloon .ins.top4.clear {Clear pattern entry box}
  # -command {
  #   file_chooser_search
  #   file_chooser_filelist
  #   file_chooser_preview
  # }
  bind .ins <KeyPress-Escape> {.ins.bottom.dismiss invoke}
  bind .ins <Enter> {
    if {{%W} eq {.ins} && $file_chooser(enter) } {
      # set file_chooser(regex) {}
      # file_chooser_select [xschem get schname]
      if {[xschem get modified]} {
        .ins.top2.save configure -bg red
      } else {
        .ins.top2.save configure -bg [option get . background {}]
      }
      set file_chooser(enter) 0 ;# do not reset shown filename to current xschem filename when entering again
    }
  }

  bind .ins.top3.pat_e <KeyRelease> {
    if {[winfo exists .ins.top3.fzf_e] && [.ins.top3.fzf_e get] ne {}} {
      .ins.top3.fzf_e delete 0 end
      fuzzy_chooser_inline {}
    }
    file_chooser_search current
  }
  bind .ins.center.leftdir.l <<ListboxSelect>> {
    listbox:select %W
    if {[.ins.center.leftdir.l curselection] ne {}} {
      set file_chooser(abs_filename) {}
      set file_chooser(rel_filename) {}
      set file_chooser(fullpathlist) {}
      set file_chooser(files) {}
      .ins.center.left.l selection clear 0 end
      xschem preview_window close .ins.center.right {}
      .ins.center.right configure -bg white
      file_chooser_filelist
    }
  }
  bind .ins.center.left.l <<ListboxSelect>> {
    listbox:select %W
    if {[.ins.center.left.l curselection] ne {}} {
      if { [xschem get ui_state] & 8192 } {
        xschem abort_operation
      }
      file_chooser_preview
    }
  }
  bind .ins.center.left.l <KeyPress-Return> {
    if {$file_chooser(action) eq {load}} {
      .ins.bottom.load invoke
    }
    xschem preview_window close .ins.center.right {}
    destroy .ins
  }
  label .ins.bottom.n -text { N. of items:}
  label .ins.bottom.nitems -textvariable file_chooser(nitems)
  button .ins.bottom.dismiss -takefocus 0 -text Dismiss -command {
    if {[winfo exists .searchall]} { .searchall.b.dismiss invoke }
    if {![winfo exists .editpaths]} {
      if { [xschem get ui_state] & 8192 } {
        xschem abort_operation
      } else {
        xschem preview_window close .ins.center.right {}  ;# check if regex is valid
        destroy .ins
      }
    }
  }
  button .ins.bottom.load -takefocus 0 -text {Open} -command {
    file_chooser_place load
  }

  button .ins.bottom.load_new_win -takefocus 0 -text {Open in new Window / Tab} -command {
    file_chooser_place load_new_win
  }

  button .ins.bottom.sym -text {Place symbol} -takefocus 0 \
     -command {
       set file_chooser(action) {symbol1} ;# only one time insert symbol
       file_chooser_preview
     }
  balloon .ins.bottom.sym {insert the currently selected symbol}

  checkbutton .ins.bottom.stickysym -text {Place symbol} -onvalue symbol -offvalue load -takefocus 0 \
     -variable file_chooser(action) \
     -command {
       if {$file_chooser(action) eq {symbol}} { ;# persistent insert symbol
         file_chooser_preview
       }
     }
  balloon .ins.bottom.stickysym {persistent insert symbol mode}

  bind .ins.center.left.l <Double-Button-1> {file_chooser_symbol_or_schematic 0}
  bind .ins.center.left.l <Shift-Double-Button-1> {file_chooser_symbol_or_schematic 1}

  wm protocol .ins WM_DELETE_WINDOW {.ins.bottom.dismiss invoke}
  pack .ins.bottom.dismiss -side left
  pack .ins.bottom.load -side left
  pack .ins.bottom.load_new_win -side left
  pack .ins.bottom.sym -side left
  pack .ins.bottom.stickysym -side left
  pack .ins.bottom.n -side left
  pack .ins.bottom.nitems -side left
  pack .ins.top2.dir_l -side left
  pack .ins.top2.dir_e -side left -fill x -expand 1
  pack .ins.top2.delete -side left
  pack .ins.top2.save -side left
  pack .ins.top4.reset -side left
  pack .ins.top3.pat_l -side left
  pack .ins.top3.pat_e -side left
  pack .ins.top4.clear -side left
  pack .ins.top4.search_all -side left
  pack .ins.top4.search_curr -side left
  pack .ins.top4.search -side left
  pack .ins.top4.prev -side left
  pack .ins.top4.next -side left
  pack .ins.top4.fullpath -side left
  pack .ins.top.dir_l -side left
  pack .ins.top.dir_e -side left -fill x -expand 1
  pack .ins.top.ontop -side left
  pack .ins.top.lev_l -side left
  pack .ins.top.lev_e -side left
  pack .ins.top.editpaths -side left
  pack .ins.top3.ext_l -side left
  pack .ins.top3.ext_e -side left
  pack .ins.top3.fzf_l -side left
  pack .ins.top3.fzf_e -side left
  if { [info exists file_chooser(geometry)]} {
    wm geometry .ins "${file_chooser(geometry)}"
  } elseif {[file exists $USER_CONF_DIR/file_chooser_geometry]} {
      source $USER_CONF_DIR/file_chooser_geometry
      set valid 0
      set xmax [winfo screenwidth .]
      set ymax [winfo screenheight .]
      if {[info exists file_chooser(geometry)]} {
        set n [scan $file_chooser(geometry) {%dx%d+%d+%d} x y dx dy]
        if {$n == 4} {
          # puts "xmax=$xmax, ymax=$ymax, x=$x, y=$y dx=$dx dy=$dy"
          # off screen. do not use.
          set valid 1
          if { $dx > $xmax - 100 || $dy > $ymax - 100} {
            set valid 0
          }
        }
      }
      if {$valid} {wm geometry .ins "${file_chooser(geometry)}"}
  } else {
    # wm geometry .ins 800x300
  }
  .ins.center paneconfigure .ins.center.leftdir -minsize [winfo reqwidth .ins.center.leftdir]
  .ins.center paneconfigure .ins.center.left -minsize [winfo reqwidth .ins.center.left]
  update
  if { [info exists file_chooser(sp0)]} {
    .ins.center sash place 0 $file_chooser(sp0) 1
  }
  if { [info exists file_chooser(sp1)]} {
    .ins.center sash place 1 $file_chooser(sp1) 1
  }
  bind .ins <Configure> {
    # puts "sash0: [.ins.center sash coord 0]"
    # puts "sash1: [.ins.center sash coord 1]"
    set file_chooser(geometry) [wm geometry .ins]
    set file_chooser(sp0) [lindex [.ins.center sash coord 0] 0]
    set file_chooser(sp1) [lindex [.ins.center sash coord 1] 0]

    write_data [string cat \
      "set file_chooser(geometry) $file_chooser(geometry)\n" \
      "set file_chooser(sp0) $file_chooser(sp0)\n" \
      "set file_chooser(sp1) $file_chooser(sp1)\n" \
    ] $USER_CONF_DIR/file_chooser_geometry
  }
  set file_chooser(files) {}
  set file_chooser(fullpathlist) {}
  set file_chooser(nitems) 0
  set file_chooser(searchall) 0
  file_chooser_dirlist
  file_chooser_filelist
  set file_chooser(old_dirs) $file_chooser(dirs)
  return {}
}
#######################################################################
##### /new alternate file_chooser browser
#######################################################################

# get last n path components: example , n=1 --> /aaa/bbb/ccc/ddd.sch -> ccc/ddd.sch
proc get_cell {s n } {
  set slist [file split $s]
  set l [llength $slist]
  if { $n >= $l } {set n [expr {$l - 1}]}
  set p {}
  for {set i [expr {$l-1-$n}]} {$i < $l} { incr i } {
    append p [lindex $slist $i]
    if {$i < $l - 1} {
      append p {/}
    }
  }
  return $p
}

# chop last n path components from s
proc path_head {s n } {
  set slist [file split $s]
  set l [llength $slist]
  if { $n < 0 } { set n 0 }
  set p {}
  for {set i 0} {$i < [expr {$l - $n}]} { incr i } {
    append p [lindex $slist $i]
    if {$i < $l -$n- 1 && ([lindex $slist $i] ne {/})} {
      append p {/}
    }
  }
  return $p
}


proc delete_files { dir } {
 if  { [info tclversion]  >=8.4} {
   set x [tk_getOpenFile -title "DELETE FILES" -multiple 1 -initialdir [file dirname $dir] ]
 } else {
   set x [tk_getOpenFile -title "DELETE FILES" -initialdir [file dirname $dir] ]
 }
 foreach i  $x {
   file delete $i
 }
}

proc create_user_xschemrc {} {
  global USER_CONF_DIR XSCHEM_SHAREDIR

  if {![file exists $USER_CONF_DIR/xschemrc]} {
    file copy $XSCHEM_SHAREDIR/xschemrc $USER_CONF_DIR/xschemrc
    puts stderr "copied system $XSCHEM_SHAREDIR/xschemrc to $USER_CONF_DIR/xschemrc"
    puts stderr "Please review the file and make your changes, then restart xschem"
  } else {
    puts stderr "$USER_CONF_DIR/xschemrc already exists, will not overwrite."
  }
}

proc create_pins {} {
  global env USER_CONF_DIR
  global filetmp

  set tctx::retval [ read_data_nonewline $filetmp ]
  regsub -all {<} $tctx::retval {[} tctx::retval
  regsub -all {>} $tctx::retval {]} tctx::retval
  set lines [split $tctx::retval \n]
  set dirprefix [file dirname [rel_sym_path [find_file_first ipin.sym]]]
  if {$dirprefix == {.}} { set dirprefix {}} else {append dirprefix {/}}

  # viewdata $tctx::retval
  set pcnt 0
  set y 0
  set fd [open $USER_CONF_DIR/.clipboard.sch w]
  foreach i $lines {
    puts $fd "C \{${dirprefix}[lindex $i 1].sym\} 0 [set y [expr {$y-20}]] \
                0 0 \{ name=p[incr pcnt] lab=[lindex $i 0] \}"
  }
  close $fd
  xschem merge $USER_CONF_DIR/.clipboard.sch
}

proc rectorder {x1 y1 x2 y2} {
  if {$x2 < $x1} {set tmp $x1; set x1 $x2; set x2 $tmp}
  if {$y2 < $y1} {set tmp $y1; set y1 $y2; set y2 $tmp}
  return [list $x1 $y1 $x2 $y2]
}

proc order {x1 y1 x2 y2} {
  if {$x2 < $x1} {set tmp $x1; set x1 $x2; set x2 $tmp; set tmp $y1; set y1 $y2; set y2 $tmp
  } elseif {$x2==$x1 && $y2<$y1} {set tmp $y1; set y1 $y2; set y2 $tmp}
  return [list $x1 $y1 $x2 $y2]
}

proc rotation {x0 y0 x y rot flip} {
  set tmp [expr {$flip? 2*$x0-$x : $x}]
  if {$rot==0} {set rx $tmp; set ry $y }
  if {$rot==1} {set rx [expr {$x0 - $y +$y0}]; set ry [expr {$y0+$tmp-$x0}]}
  if {$rot==2} {set rx [expr {2*$x0-$tmp}]; set ry [expr {2*$y0-$y}]}
  if {$rot==3} {set rx [expr {$x0+$y-$y0}]; set ry [expr {$y0-$tmp+$x0}]}
  return [list $rx $ry]
}

proc schpins_to_sympins {} {
  global env USER_CONF_DIR
  set pinhsize 2.5
  set first 1
  xschem copy
  set clipboard [read_data_nonewline $USER_CONF_DIR/.clipboard.sch]
  set lines [split $clipboard \n]
  set fd [open $USER_CONF_DIR/.clipboard.sch w]
  foreach i $lines {
    set ii [split [regexp -all -inline {\S+} $i]]
    if {[regexp {^C \{.*(i|o|io)pin} $i ]} {
      ## `lab` and `dir` are each assigned only when their own regexp matches, inside
      ## a loop over every clipboard line -- so they used to CARRY OVER. A pin with no
      ## lab= token took the PREVIOUS pin's name (two symbol pins called the same
      ## thing), and if the very first pin had none the proc died with
      ## `can't read "lab": no such variable` AFTER the clipboard file had already been
      ## truncated by the [open ... w] above, destroying the copy and generating
      ## nothing. Reset both per line. Issue 0185.
      set lab {}
      set dir {}
      if {[regexp {ipin} [lindex $ii 1]]} { set dir in }
      if {[regexp {opin} [lindex $ii 1]]} { set dir out }
      if {[regexp {iopin} [lindex $ii 1]]} { set dir inout }
      ## The outer regexp matches (i|o|io)pin ANYWHERE in the line, so a non-pin
      ## instance whose properties merely mention one -- `lab=ipin` on a lab_pin --
      ## reaches here with no direction. It is not a pin: skip it rather than emit a
      ## phantom one carrying the previous pin's dir. Issue 0185.
      if {$dir eq {}} { continue }
      set rot [lindex $ii 4]
      set flip [lindex $ii 5]
      while {1} {
        if { [regexp {lab=} $i] } {
          regsub {^.*lab=} $i {} lab
          regsub {[\} ].*} $lab {} lab
        }
        if { [regexp {\}} $i]} { break}
      }
      set x0 [lindex $ii 2]
      set y0 [lindex $ii 3]
      if {$first} {
        puts $fd "G {$x0 $y0 }"
        set first 0
      }
      set pinx1 [expr {$x0-$pinhsize}]
      set pinx2 [expr {$x0+$pinhsize}]
      set piny1 [expr {$y0-$pinhsize}]
      set piny2 [expr {$y0+$pinhsize}]
      if {![string compare $dir  "out"] || ![string compare $dir "inout"] } {
        set linex1 [expr {$x0-20}]
        set liney1 $y0
        set linex2 $x0
        set liney2 $y0
        set textx0 [expr {$x0-25}]
        set texty0 [expr {$y0-4}]
        set textflip [expr {!$flip}]
      } else {
        set linex1 [expr {$x0+20}]
        set liney1 $y0
        set linex2 $x0
        set liney2 $y0
        set textx0 [expr {$x0+25}]
        set texty0 [expr {$y0-4}]
        set textflip [expr {$flip}]
      }
      ## lassign not available pre-tck8.5
      lassign [rotation $x0 $y0 $linex1 $liney1 $rot $flip] linex1 liney1
      lassign [rotation $x0 $y0 $linex2 $liney2 $rot $flip] linex2 liney2
      lassign [order $linex1 $liney1 $linex2 $liney2] linex1 liney1 linex2 liney2
      lassign [rotation $x0 $y0 $textx0 $texty0 $rot $flip] textx0 texty0
      foreach {textx0 texty0} [rotation $x0 $y0 $textx0 $texty0 $rot $flip] break
      ## An UNQUOTED empty value makes get_tok_value() read the following " dir=..."
      ## as the name, so a pin with `lab=` would land in the generated symbol with no
      ## `dir` at all. `name=""` reads back as present-and-empty and leaves dir alone.
      ## Issue 0183.
      ## a value made only of separator chars is blank to get_tok_value() too -- ';'
      ## counts as one, see str_is_blank() in token.c -- so trim before testing.
      set labtok $lab
      if {[string trim $labtok " \t\n;"] eq {}} { set labtok {""} }
      puts $fd "B 5 $pinx1 $piny1 $pinx2 $piny2 \{name=$labtok dir=$dir\}"
      puts $fd "L 4 $linex1 $liney1 $linex2 $liney2 \{\}"
      puts $fd "T \{$lab\} $textx0 $texty0 $rot $textflip 0.2 0.2 \{\}"
    }
  }
  close $fd
  xschem paste
}


proc add_lab_no_prefix {} {
  global env USER_CONF_DIR
  global filetmp

  set dirprefix [file dirname [rel_sym_path [find_file_first ipin.sym]]]
  if {$dirprefix == {.}} { set dirprefix {}} else {append dirprefix {/}}
  set tctx::retval [ read_data_nonewline $filetmp ]
  regsub -all {<} $tctx::retval {[} tctx::retval
  regsub -all {>} $tctx::retval {]} tctx::retval
  set lines [split $tctx::retval \n]
  # viewdata $tctx::retval
  set pcnt 0
  set y 0
  set fd [open $USER_CONF_DIR/.clipboard.sch w]
  foreach i $lines {
    puts $fd "C \{${dirprefix}lab_pin.sym\} 0 [set y [expr {$y+20}]] \
               0 0 \{ name=p[incr pcnt] verilog_type=wire lab=[lindex $i 0] \}"
  }
  close $fd
  xschem merge $USER_CONF_DIR/.clipboard.sch
}

proc add_lab_prefix {} {
  global env USER_CONF_DIR
  global filetmp

  set dirprefix [file dirname [rel_sym_path [find_file_first ipin.sym]]]
  if {$dirprefix == {.}} { set dirprefix {}} else {append dirprefix {/}}
  set tctx::retval [ read_data_nonewline $filetmp ]
  regsub -all {<} $tctx::retval {[} tctx::retval
  regsub -all {>} $tctx::retval {]} tctx::retval
  set lines [split $tctx::retval \n]
  # viewdata $tctx::retval
  set pcnt 0
  set y 0
  set fd [open $USER_CONF_DIR/.clipboard.sch w]
  foreach i $lines {
    puts $fd "C \{${dirprefix}lab_pin.sym\} 0 [set y [expr {$y+20}]] \
               0 0 \{ name=p[incr pcnt] verilog_type=reg lab=i[lindex $i 0] \}"
  }
  close $fd
  xschem merge $USER_CONF_DIR/.clipboard.sch
}

# Create an xschem symbol from a list of in, out, inout pins.
# Example:
#   create_symbol test.sym {CLK RST D} {Q QB} {VCC VSS}
#
proc create_symbol {name {in {}} {out {}} {inout {}}} {
  set symname [file rootname $name].sym
  set res [catch {open $symname {WRONLY CREAT EXCL}} fd]
  if {$res} {puts $fd; return 0} ;# Error. Print reason and exit.
  puts $fd {v {xschem version=3.4.8RC file_version=1.3}}
  puts $fd {K {type=subcircuit format="@name @pinlist @symname" template="name=X1"}}
  set x -150
  set y 0
  ## An empty element in any of the three pin lists writes `name= dir=in`, and
  ## get_tok_value() then reads " dir=in" as the NAME -- so the .sym this proc writes to
  ## disk carries a pin with no direction at all. Measured: `create_symbol s.sym {A {} B}`
  ## produced `B 5 ... {name= dir=in}`, which reads back as name=<<dir=in>>, dir absent.
  ## `name=""` reads back as present-and-empty and leaves dir alone. Issue 0183.
  ## The pin is still emitted rather than skipped: the caller passed a list element, and
  ## the pin count and geometry are part of this proc's contract. A value of nothing but
  ## separator characters is blank to the tokenizer as well, hence the trim.
  foreach pin $in { ;# create all input pins on the left
    set pintok $pin ; if {[string trim $pintok " \t\n;"] eq {}} { set pintok {""} }
    puts $fd "B 5 [expr {$x - 2.5}] [expr {$y - 2.5}] [expr {$x + 2.5}] [expr {$y + 2.5}] {name=$pintok dir=in}"
    puts $fd "T {$pin} [expr {$x + 25}] [expr {$y - 6}] 0 0 0.2 0.2 {}"
    puts $fd "L 4 $x $y [expr {$x + 20}] $y {}"
    incr y 20
  }
  set x 150
  set y 0
  foreach pin $out { ;# create all out pins on the top right
    set pintok $pin ; if {[string trim $pintok " \t\n;"] eq {}} { set pintok {""} }  ;# issue 0183
    puts $fd "B 5 [expr {$x - 2.5}] [expr {$y - 2.5}] [expr {$x + 2.5}] [expr {$y + 2.5}] {name=$pintok dir=out}"
    puts $fd "T {$pin} [expr {$x - 25}] [expr {$y - 6}] 0 1 0.2 0.2 {}"
    puts $fd "L 4 [expr {$x - 20}] $y $x $y {}"
    incr y 20
  }
  foreach pin $inout { ;# create all inout pins on the bottom right
    set pintok $pin ; if {[string trim $pintok " \t\n;"] eq {}} { set pintok {""} }  ;# issue 0183
    puts $fd "B 5 [expr {$x - 2.5}] [expr {$y - 2.5}] [expr {$x + 2.5}] [expr {$y + 2.5}] {name=$pintok dir=inout}"
    puts $fd "T {$pin} [expr {$x - 25}] [expr {$y - 6}] 0 1 0.2 0.2 {}"
    puts $fd "L 7 [expr {$x - 20}] $y $x $y {}"
    incr y 20
  }
  puts $fd "B 4 -130 -10 130 [expr {$y - 10}] {fill=0}" ;# symbol box
  puts $fd "T {@symname} 0 [expr {($y - 20) / 2}] 0 0 0.3 0.3 {hcenter=1 vcenter=1}" ;#symbol name
  puts $fd "T {@name} 130 -10 2 1 0.2 0.2 {}" ;# instance name
  close $fd
  puts "Created symbol ${symname}"
  return 1
}

# Target .sym path for a schematic's symbol view. In an OA/nested library the symbol
# is the cell's <view> view: <libpath>/<cell>/<view>/<cell>.sym (view defaults to
# "symbol"). In a flat/unregistered layout it is the legacy same-dir <cell>.sym.
# doc/claude/specs/create_symbol_view.md
proc symbol_view_path {schpath {view symbol}} {
  set cv [schematic_cellview $schpath]
  if {$cv ne {} && [lindex $cv 3] eq {nested}} {
    set lib [lindex $cv 0]; set cell [lindex $cv 1]
    return [file join [library_resolve $lib] $cell $view "$cell.sym"]
  }
  return [file rootname $schpath].sym
}

proc make_symbol {name {ask {no}} {view symbol}} {
  global XSCHEM_SHAREDIR symbol_width
  set name [abs_sym_path $name ]
  set symname [symbol_view_path $name $view]
  if { $ask eq {no} && [file exists $symname] } {
    set answer [tk_messageBox -message "Warning: symbol $symname already exists. Overwrite?" \
        -icon warning -parent [xschem get topwindow] -type okcancel]
    if {$answer ne {ok}} { return {}}

  }
  file mkdir [file dirname $symname]   ;# ensure the (possibly new) view dir exists
  # puts "make_symbol{}, executing: ${XSCHEM_SHAREDIR}/make_sym.awk $symbol_width ${name} -> $symname"
  eval exec {awk -v outsym=$symname -f ${XSCHEM_SHAREDIR}/make_sym.awk $symbol_width $name}
  return $symname
}

# Interactive, library-aware "Make symbol from schematic" (the Symbol menu entry).
# Asks for the view (name + action) via the adaptive dialog, generates the symbol
# into the proper view dir (OA symbol view, or legacy same-dir for flat), and opens
# the new view in a new window for editing. doc/claude/specs/create_symbol_view.md
proc make_symbol_dialog {schpath} {
  if {$schpath eq {} || [string match {*untitled*} [file tail $schpath]]} {
    catch {ciw_echo "Save the schematic to a real file before making a symbol." error}
    return
  }
  set ans [ask_symbol_view $schpath]
  if {$ans eq {}} return                       ;# user cancelled
  lassign $ans view action
  set sympath [symbol_view_path $schpath $view]
  switch -- $action {
    create -
    replace { make_symbol $schpath yes $view } ;# dialog already confirmed -> ask=yes
    modify  { modify_symbol_pins $schpath $sympath } ;# P3
    default { return }
  }
  # open the freshly created/updated symbol view for editing in a new window
  if {[info exists ::has_x] && $::has_x && [file exists $sympath]} {
    by_hand {xschem load_new_window $sympath}
  }
}

# Adaptive dialog for make_symbol_dialog: a "View:" entry (default "symbol") whose
# action button reflects whether that view already exists for the cell -- "Create"
# when absent, "Replace" when present (Modify added in P3). Returns {view action}
# or {} on cancel. GUI only (has_x); headless tests stub this proc.
proc ask_symbol_view {schpath} {
  set tctx::svr {}
  if {![info exists ::has_x] || !$::has_x} { return {} }  ;# no GUI -> nothing to ask
  set cv [schematic_cellview $schpath]
  set nested [expr {$cv ne {} && [lindex $cv 3] eq {nested}}]
  set existing {}
  if {$nested} { set existing [cell_views [lindex $cv 0] [lindex $cv 1]] }
  catch {destroy .symview}
  toplevel .symview -class Dialog
  wm title .symview {Make symbol view}
  wm transient .symview [xschem get topwindow]
  set msg "Cell: [file rootname [file tail $schpath]]"
  if {$nested} { append msg "   Library: [lindex $cv 0]" } \
  else { append msg "\n(flat layout: symbol written next to the schematic)" }
  label .symview.l -text $msg -justify left -padx 16 -pady 12 -anchor w
  frame .symview.f -pady 6
  label .symview.f.vl -text "View:"
  entry .symview.f.ve -width 22
  .symview.f.ve insert 0 symbol
  pack .symview.f.vl .symview.f.ve -side left -padx 4
  label .symview.hint -text {} -fg gray40 -pady 2
  frame .symview.b -pady 8
  # action buttons; refreshed as the view name changes. When the view exists the
  # primary button becomes Replace and a Modify button (add missing pins, keep
  # artwork) is enabled; otherwise the primary button is Create and Modify is off.
  button .symview.b.ok -width 10 -padx 8 -pady 4
  button .symview.b.modify -text Modify -width 10 -padx 8 -pady 4
  button .symview.b.cancel -text Cancel -width 10 -padx 8 -pady 4 \
    -command {set tctx::svr {}; destroy .symview}
  pack .symview.b.ok .symview.b.modify .symview.b.cancel -side left -padx 6
  pack .symview.l .symview.f .symview.hint .symview.b -side top -fill x
  proc symview_refresh {existing} {
    set v [string trim [.symview.f.ve get]]
    if {$v eq {}} {
      .symview.b.ok configure -state disabled
      .symview.b.modify configure -state disabled
      return
    }
    .symview.b.ok configure -state normal
    if {[lsearch -exact $existing $v] >= 0} {
      .symview.hint configure -text "View \"$v\" exists — Replace regenerates it; Modify adds only missing pins."
      .symview.b.ok configure -text Replace \
        -command "set tctx::svr \[list $v replace\]; destroy .symview"
      .symview.b.modify configure -state normal \
        -command "set tctx::svr \[list $v modify\]; destroy .symview"
    } else {
      .symview.hint configure -text "View \"$v\" will be created."
      .symview.b.ok configure -text Create \
        -command "set tctx::svr \[list $v create\]; destroy .symview"
      .symview.b.modify configure -state disabled
    }
  }
  bind .symview.f.ve <KeyRelease> [list symview_refresh $existing]
  bind .symview <Return> {.symview.b.ok invoke}
  bind .symview <Escape> {.symview.b.cancel invoke}
  symview_refresh $existing
  tkwait visibility .symview
  focus .symview.f.ve
  grab set .symview
  tkwait window .symview
  return $tctx::svr
}

# Modify mode: add to the EXISTING symbol $sympath ONLY the pins present in $schpath
# but missing from the symbol. Existing artwork and pins are left untouched (records
# are appended, never rewritten); new inputs go on the left column, new outputs/inouts
# on the right, stacked below the existing pins. The symbol box is NOT resized -- a
# new pin may sit below it, by design. doc/claude/specs/create_symbol_view.md
proc modify_symbol_pins {schpath sympath} {
  global XSCHEM_SHAREDIR symbol_width
  if {![file exists $sympath]} { return [make_symbol $schpath yes] } ;# nothing to merge into

  # 1. existing pins (names) + column x per side + bottommost pin y
  set fp [open $sympath r]; set symtext [read $fp]; close $fp
  array set have {}
  set lx -150; set rx 150; set maxy {}
  foreach ln [split $symtext \n] {
    if {[regexp {^B 5 +([-0-9.]+) +([-0-9.]+) +([-0-9.]+) +([-0-9.]+) +\{(.*)\}$} $ln -> x1 y1 x2 y2 props]} {
      if {![regexp {name=([^ \}]+)} $props -> pname]} continue
      if {![regexp {dir=([^ \}]+)} $props -> pdir]}  continue
      set have($pname) 1
      set cx [expr {($x1+$x2)/2.0}]; set cy [expr {($y1+$y2)/2.0}]
      if {$pdir eq {in}} { set lx $cx } else { set rx $cx }
      if {$maxy eq {} || $cy > $maxy} { set maxy $cy }
    }
  }
  if {$maxy eq {}} { set maxy 0 }

  # 2. the full pin set, in schematic order, from a throwaway temp symbol
  set tmp [file join [file dirname $sympath] ".__modtmp__[pid].sym"]
  catch {file delete -force $tmp}
  eval exec {awk -v outsym=$tmp -f ${XSCHEM_SHAREDIR}/make_sym.awk $symbol_width [abs_sym_path $schpath]}
  set order {}
  set fp [open $tmp r]
  foreach ln [split [read $fp] \n] {
    if {[regexp {^B 5 .*name=([^ \}]+) +[^\}]*dir=([^ \}]+)} $ln -> pname pdir]} {
      lappend order [list $pname $pdir]
    }
  }
  close $fp
  catch {file delete -force $tmp}

  # 3. append the missing pins (B box + L stub + T label), matching the canonical style
  set ni 0; set no 0; set add {}
  foreach pd $order {
    lassign $pd pname pdir
    if {[info exists have($pname)]} continue
    if {$pdir eq {in}} {
      set x $lx; incr ni; set y [expr {$maxy + 20*$ni}]
      lappend add [format {B 5 %g %g %g %g {name=%s dir=%s}} [expr {$x-2.5}] [expr {$y-2.5}] [expr {$x+2.5}] [expr {$y+2.5}] $pname $pdir]
      lappend add [format {L 4 %g %g %g %g {}} $x $y [expr {$x+20}] $y]
      lappend add [format "T {%s} %g %g 0 0 0.2 0.2 {}" $pname [expr {$x+25}] [expr {$y-4}]]
    } else {
      set x $rx; incr no; set y [expr {$maxy + 20*$no}]
      lappend add [format {B 5 %g %g %g %g {name=%s dir=%s}} [expr {$x-2.5}] [expr {$y-2.5}] [expr {$x+2.5}] [expr {$y+2.5}] $pname $pdir]
      lappend add [format {L 4 %g %g %g %g {}} [expr {$x-20}] $y $x $y]
      lappend add [format "T {%s} %g %g 0 1 0.2 0.2 {}" $pname [expr {$x-25}] [expr {$y-4}]]
    }
  }
  if {[llength $add] == 0} { return $sympath } ;# nothing missing -> symbol untouched
  set fp [open $sympath a]
  foreach rec $add { puts $fp $rec }
  close $fp
  return $sympath
}

proc make_symbol_lcc {name} {
  global XSCHEM_SHAREDIR
  set name [abs_sym_path $name]
  # puts "make_symbol{}, executing: ${XSCHEM_SHAREDIR}/make_sym_lcc.awk ${name}"
  eval exec {awk -f ${XSCHEM_SHAREDIR}/make_sym_lcc.awk $name}
  return {}
}

# point netlist_dir to  simulation dir 'simulation/' under current schematic directory
proc simuldir {} {
  global netlist_dir local_netlist_dir has_x
  if { $local_netlist_dir == 1 } {
    set simdir [xschem get current_dirname]/simulation
    set netlist_dir $simdir
    regsub {/$} $netlist_dir {} netlist_dir
    return $netlist_dir
  }
  if { $local_netlist_dir == 2 } {
    set simdir [xschem get current_dirname]/simulation/[get_cell [xschem get current_name] 0]
    set netlist_dir $simdir
    regsub {/$} $netlist_dir {} netlist_dir
    return $netlist_dir
  }
  return {}
}

#
# what==0: force creation of $netlist_dir (if netlist_dir variable not empty)
#           and return current setting.
#
# what==1: if no dir given prompt user
#           else set netlist_dir to dir
#
# what==2: just set netlist_dir according to local_netlist_dir setting
#
# Return current netlist directory
#
# quiet (issue 1916): 1 for a caller that was asked to raise no modal box
# (`xschem netlist -noalert`). A directory that cannot be made is then said on
# stderr only; the empty answer tells the caller, as it always did.
proc set_netlist_dir { what {dir {} } {quiet 0}} {
  global netlist_dir env OS has_x local_netlist_dir USER_CONF_DIR

  if { ![info exists netlist_dir] } {
    set netlist_dir {}
  }
  #### set local-to-schematic-dir if local_netlist_dir tcl var is set
  simuldir
  regsub {/$} $netlist_dir {} netlist_dir
  if {$what == 2} { return $netlist_dir }

  #### what == 0
  if {$what == 0} {
    if {$netlist_dir eq {}} { set netlist_dir "$USER_CONF_DIR/simulations" }
    if {![file exist $netlist_dir]} {
      if {[catch {file mkdir "$netlist_dir"} err]} {
        puts stderr $err
        if {[info exists has_x] && !$quiet} {
          tk_messageBox -message "$err" -icon error -parent [xschem get topwindow] -type ok
        }
      }
    }
  #### what == 1
  } else {
    # if local_netlist_dir is set can not provide a dir, set dir to netlist_dir as set by proc simuldir
    if {$local_netlist_dir != 0} {
      set dir $netlist_dir
    }
    if { $dir eq {} } {
      # set to default simulations/ directory.
      if {$local_netlist_dir == 0  && $netlist_dir eq {}} {
        set initdir "$USER_CONF_DIR/simulations"
      } elseif {$local_netlist_dir == 0 } {
        set initdir $netlist_dir
      } elseif { $netlist_dir ne {} }  {
        set initdir $netlist_dir
      } else {
        if {$OS == "Windows"} {
          set initdir  $env(windir)
        } else {
          set initdir  [pwd]
        }
      }
      # prompt user for a dir
      set new_dir [tk_chooseDirectory -initialdir $initdir \
         -parent [xschem get topwindow] -title {Select netlist DIR} -mustexist false]
    } else {
      # use provided dir argument
      set new_dir $dir
    }

    # create new dir if not already existing
    if {$new_dir ne {} } {
      if {![file exist $new_dir]} {
        if {[catch {file mkdir "$new_dir"} err]} {
          puts stderr $err
          if {[info exists has_x] && !$quiet} {
            tk_messageBox -message "$err" -icon error -parent [xschem get topwindow] -type ok
          }
        }

      }
      set netlist_dir $new_dir
    }
  } ;# what == 1
  regsub {^~/} $netlist_dir ${env(HOME)}/ netlist_dir
  regsub {/$} $netlist_dir {} netlist_dir
  # return $netlist_dir if valid and existing, else return empty string
  if {$netlist_dir ne {} && [file exists $netlist_dir]} {
    return $netlist_dir
  }
  return {}
}


# Floor a modal dialog's minimum size to its natural requested size so a
# remembered-too-short (or WM-placed-short) geometry can never clip the
# packed-at-bottom action button row (OK/Cancel/Load/Del). See doc/claude/issues/0006.
# Call AFTER all widgets are packed and BEFORE the modal tkwait.
#
# Gridded caveat: dialogs whose text widget uses -setgrid 1 (text_line,
# edit_prop_legacy) make the toplevel GRIDDED, so `wm minsize` is interpreted in
# GRID units (characters), not pixels. Feeding it pixel reqwidth/reqheight there
# sets a catastrophically huge minimum (a 739x717-cell window) that the WM can't
# honor — the dialog balloons and jumps around. For a gridded window the natural
# requested size is exactly the grid base (baseWidth x baseHeight from `wm grid`),
# so use that; for a plain window use pixels.
proc dialog_minsize_floor {w} {
  update idletasks
  set grid [wm grid $w]
  if {[llength $grid] == 4} {
    wm minsize $w [lindex $grid 0] [lindex $grid 1]
  } else {
    wm minsize $w [winfo reqwidth $w] [winfo reqheight $w]
  }
}

# ---------------------------------------------------------------------------
# Slick enter_text: the text-appearance attributes (font, bold, italic, centering,
# colour/layer, hidden, floater) are discoverable widgets instead of a raw token
# box. The widget-independent core (parse/assemble/bool-safety) lives in
# src/property_form.tcl (slickprop::text_*); this namespace is the thin Tk view
# that binds widgets to it. The previous raw-box dialog is preserved verbatim as
# enter_text_legacy for rollback. Spec: doc/claude/specs/slick_text_dialog.md.
# ---------------------------------------------------------------------------
namespace eval slicktext {
  variable orig {}     ;# the property string the dialog opened with
  variable chk          ;# array: bool field -> current checkbox state
  variable chk0         ;# array: bool field -> initial checkbox state
  variable loaded       ;# array: field    -> value it opened with
  variable val          ;# array: combo/layer field -> current value
}

# Seed the per-field state arrays from the incoming property string.
proc slicktext::init {props} {
  variable orig; variable chk; variable chk0; variable loaded; variable val
  array unset chk; array unset chk0; array unset loaded; array unset val
  set orig $props
  foreach row [slickprop::text_fields $props] {
    set tok [dict get $row tok]
    set v   [dict get $row value]
    set loaded($tok) $v
    if {[dict get $row widget] eq "bool"} {
      set chk0($tok) [slickprop::text_bool_checked $tok $v]
      set chk($tok)  $chk0($tok)
    } else {
      set val($tok) $v
    }
  }
}

# The {tok val ...} desired-token list from the current field state (no widget
# reads, so it is unit-testable headlessly).
proc slicktext::desired {} {
  variable chk; variable chk0; variable loaded; variable val
  set desired {}
  foreach row [slickprop::text_schema] {
    set tok [dict get $row tok]
    if {[dict get $row widget] eq "bool"} {
      lappend desired $tok [slickprop::text_bool_value $tok $loaded($tok) $chk0($tok) $chk($tok)]
    } else {
      lappend desired $tok [string trim $val($tok)]
    }
  }
  return $desired
}

# Assemble the final property string from the current widget state (called on OK).
proc slicktext::collect {} {
  variable orig
  set extra [string trim [.dialog.edit.other.e get]]
  return [slickprop::text_assemble $orig [slicktext::desired] $extra]
}

proc enter_text {textlabel {preserve_disabled disabled}} {
  global has_cairo preserve_unchanged_attrs wm_fix props
  global text_tabs_setting tabstop cadlayers
  set tctx::rcode {}
  slicktext::init $props
  toplevel .dialog -class Dialog
  wm title .dialog {Enter text}
  wm transient .dialog [xschem get topwindow]

  set X [expr {[winfo pointerx .dialog] - 30}]
  set Y [expr {[winfo pointery .dialog] - 25}]
  if { $wm_fix } { tkwait visibility .dialog }
  # Position only — size to content every open (the slick edit_form convention).
  # The legacy remembered-size mechanism mis-sized the second open and pushed the
  # Appearance widgets out of reach; sizing to content keeps them visible.
  wm geometry .dialog "+$X+$Y"

  # --- text label + preserve checkbox ---
  frame .dialog.f1
  label .dialog.f1.txtlab -text $textlabel
  checkbutton .dialog.f1.l1 -text "preserve unchanged props" -variable preserve_unchanged_attrs \
     -state $preserve_disabled
  pack .dialog.f1 -side top -fill x
  pack .dialog.f1.l1 -side left
  pack .dialog.f1.txtlab -side left -expand yes -fill x

  # --- the (unchanged) multi-line text content ---
  frame .dialog.f2
  eval text .dialog.f2.txt -undo 1 -width 90 -height 9 $text_tabs_setting -yscrollcommand \".dialog.f2.yscroll set\"
  scrollbar .dialog.f2.yscroll -command ".dialog.f2.txt yview"
  .dialog.f2.txt delete 1.0 end
  .dialog.f2.txt insert 1.0 $tctx::retval
  pack .dialog.f2 -side top -fill both -expand yes
  pack .dialog.f2.txt -side left -fill both -expand yes
  pack .dialog.f2.yscroll -side left -expand no -fill y

  # --- the edit block: size + Appearance panel + Other properties ---
  frame .dialog.edit
  pack .dialog.edit -side top -fill x

  # size (existing hsize/vsize entries)
  frame .dialog.edit.sz
  if {$has_cairo} {
    label .dialog.edit.sz.hl -text "size:"
    entry .dialog.edit.sz.he -relief sunken -textvariable tctx::vsize -width 12
    entry_replace_selection .dialog.edit.sz.he
    pack .dialog.edit.sz.hl .dialog.edit.sz.he -side left
  } else {
    label .dialog.edit.sz.hl -text "hsize:"
    entry .dialog.edit.sz.he -relief sunken -textvariable tctx::hsize -width 12
    entry_replace_selection .dialog.edit.sz.he
    label .dialog.edit.sz.vl -text "  vsize:"
    entry .dialog.edit.sz.ve -relief sunken -textvariable tctx::vsize -width 12
    entry_replace_selection .dialog.edit.sz.ve
    pack .dialog.edit.sz.hl .dialog.edit.sz.he .dialog.edit.sz.vl .dialog.edit.sz.ve -side left
  }
  pack .dialog.edit.sz -side top -fill x -pady 2

  # Appearance panel — discoverable widgets, bound to slicktext:: state
  labelframe .dialog.edit.appear -text "Appearance"
  frame .dialog.edit.appear.r1
  label .dialog.edit.appear.r1.fl -text "Font:"
  set ltk [expr {[info tclversion] > 8.4}]
  if {$ltk} {
    ttk::combobox .dialog.edit.appear.r1.fe -textvariable slicktext::val(font) -width 18 \
      -values [lsort -unique [font families]]
  } else {
    entry .dialog.edit.appear.r1.fe -textvariable slicktext::val(font) -width 18
  }
  set lvals {}
  for {set i 0} {$i < $cadlayers} {incr i} { lappend lvals $i }
  label .dialog.edit.appear.r1.cl -text "   Color (layer):"
  if {$ltk} {
    ttk::combobox .dialog.edit.appear.r1.ce -textvariable slicktext::val(layer) -width 5 -values $lvals
  } else {
    entry .dialog.edit.appear.r1.ce -textvariable slicktext::val(layer) -width 5
  }
  pack .dialog.edit.appear.r1.fl .dialog.edit.appear.r1.fe \
       .dialog.edit.appear.r1.cl .dialog.edit.appear.r1.ce -side left
  frame .dialog.edit.appear.r2
  checkbutton .dialog.edit.appear.r2.bold   -text "Bold"     -variable slicktext::chk(weight)
  checkbutton .dialog.edit.appear.r2.ital   -text "Italic"   -variable slicktext::chk(slant)
  checkbutton .dialog.edit.appear.r2.hcen   -text "Center H" -variable slicktext::chk(hcenter)
  checkbutton .dialog.edit.appear.r2.vcen   -text "Center V" -variable slicktext::chk(vcenter)
  checkbutton .dialog.edit.appear.r2.hide   -text "Hidden"   -variable slicktext::chk(hide)
  checkbutton .dialog.edit.appear.r2.float  -text "Floater"  -variable slicktext::chk(floater)
  pack .dialog.edit.appear.r2.bold .dialog.edit.appear.r2.ital .dialog.edit.appear.r2.hcen \
       .dialog.edit.appear.r2.vcen .dialog.edit.appear.r2.hide .dialog.edit.appear.r2.float -side left
  pack .dialog.edit.appear.r1 -side top -anchor w -fill x
  pack .dialog.edit.appear.r2 -side top -anchor w -fill x
  pack .dialog.edit.appear -side top -fill x -pady 2

  # Other properties — the leftover (non-owned) tokens, round-tripped verbatim
  frame .dialog.edit.other
  label .dialog.edit.other.l -text "Other properties:"
  entry .dialog.edit.other.e -width 60
  .dialog.edit.other.e insert 0 [slickprop::text_extra $props]
  pack .dialog.edit.other.l -side left
  pack .dialog.edit.other.e -side left -fill x -expand yes
  pack .dialog.edit.other -side top -fill x -pady 2

  # --- buttons ---
  frame .dialog.buttons
  button .dialog.buttons.ok -text "OK" -command \
  {
   set props [slicktext::collect]
   set tctx::retval [.dialog.f2.txt get 1.0 {end - 1 chars}]
   if {$has_cairo} { set tctx::hsize $tctx::vsize }
   set tctx::rcode {ok}
   destroy .dialog
  }
  button .dialog.buttons.cancel -text "Cancel" -command \
  {
   set tctx::retval {}
   set tctx::rcode {}
   destroy .dialog
  }
  button .dialog.buttons.b3 -text "Load" -command \
  {
    global INITIALTEXTDIR
    if { ![info exists INITIALTEXTDIR] } { set INITIALTEXTDIR [xschem get current_dirname] }
    set a [tk_getOpenFile -parent .dialog -initialdir $INITIALTEXTDIR ]
    if [string compare $a ""] {
     set INITIALTEXTDIR [file dirname $a]
     read_data_window  .dialog.f2.txt  $a
    }
  }
  button .dialog.buttons.b4 -text "Del" -command \
  {
    .dialog.f2.txt delete 1.0 end
  }
  pack .dialog.buttons.ok .dialog.buttons.cancel .dialog.buttons.b3 .dialog.buttons.b4 \
       -side left -fill x -expand yes
  pack .dialog.buttons -side bottom -fill x
  bind .dialog <Escape> {
    if ![string compare $tctx::retval [.dialog.f2.txt get 1.0 {end - 1 chars}]] {
      .dialog.buttons.cancel invoke
    }
  }
  # Enter = OK from any field. The multi-line text content is the sole exception
  # (there Enter is a newline): its widget-level bindings below insert the newline
  # and `break`, so the toplevel <Return> never fires while typing text. Shift-
  # Enter in the text box still commits (OK). KP_Enter (keypad) mirrors Return.
  bind .dialog <Return>   {.dialog.buttons.ok invoke}
  bind .dialog <KP_Enter> {.dialog.buttons.ok invoke}
  bind .dialog.f2.txt <Return>       {%W insert insert "\n"; break}
  bind .dialog.f2.txt <KP_Enter>     {%W insert insert "\n"; break}
  bind .dialog.f2.txt <Shift-Return> {.dialog.buttons.ok invoke; break}
  # Tab leaves the multi-line text field for the next form field (size, Font, …)
  # instead of inserting a tab; Shift-Tab steps back. Without this the text widget
  # traps keyboard focus and the Appearance widgets are unreachable by keyboard.
  bind .dialog.f2.txt <Tab>          {focus [tk_focusNext %W]; break}
  bind .dialog.f2.txt <Shift-Tab>    {focus [tk_focusPrev %W]; break}
  bind .dialog.f2.txt <ISO_Left_Tab> {focus [tk_focusPrev %W]; break}
  # Read-only view (issue 0051): a property VIEWER — disable OK and make every
  # commit chord (Enter / keypad Enter / Shift-Enter in the text box) Cancel
  # instead, so the text can be read but not written back.
  if {[xschem get readonly]} {
    .dialog.buttons.ok configure -state disabled
    bind .dialog <Return>              {.dialog.buttons.cancel invoke}
    bind .dialog <KP_Enter>            {.dialog.buttons.cancel invoke}
    bind .dialog.f2.txt <Shift-Return> {.dialog.buttons.cancel invoke; break}
    ro_view_mark .dialog
  }
  .dialog.f2.txt tag add sel 1.0 {end - 1 chars}
  .dialog.f2.txt mark set insert 1.0
  focus .dialog.f2.txt
  dialog_minsize_floor .dialog
  tkwait window .dialog
  return $tctx::retval
}

proc enter_text_legacy {textlabel {preserve_disabled disabled}} {
  global has_cairo preserve_unchanged_attrs wm_fix props enter_text_default_geometry
  global text_tabs_setting tabstop
  set tctx::rcode {}
  toplevel .dialog -class Dialog
  wm title .dialog {Enter text}
  wm transient .dialog [xschem get topwindow]

  set X [expr {[winfo pointerx .dialog] - 30}]
  set Y [expr {[winfo pointery .dialog] - 25}]

  bind .dialog <Configure> {
    set enter_text_default_geometry [wm geometry .dialog]
    regsub {\+.*} $enter_text_default_geometry {} enter_text_default_geometry
  }

  # 20100203
  if { $wm_fix } { tkwait visibility .dialog }
  wm geometry .dialog "${enter_text_default_geometry}+$X+$Y"
  frame .dialog.f1
  frame .dialog.f2
  label .dialog.f1.txtlab -text $textlabel
  eval text .dialog.f2.txt -undo 1 -width 90 -height 9 $text_tabs_setting -yscrollcommand \".dialog.f2.yscroll set\"
  scrollbar .dialog.f2.yscroll -command  ".dialog.f2.txt yview"

  .dialog.f2.txt delete 1.0 end
  .dialog.f2.txt insert 1.0 $tctx::retval
  checkbutton .dialog.f1.l1 -text "preserve unchanged props" -variable preserve_unchanged_attrs \
     -state $preserve_disabled
  pack .dialog.f1 -side top -fill x ;# -expand yes
  pack .dialog.f2 -side top -fill both -expand yes
  pack .dialog.f1.l1 -side left
  pack .dialog.f1.txtlab -side left -expand yes -fill x

  pack .dialog.f2.txt -side left -fill both -expand yes
  pack .dialog.f2.yscroll -side left -expand no -fill y
  frame .dialog.edit
  frame .dialog.edit.hsize
  frame .dialog.edit.vsize
  frame .dialog.edit.props
  pack  .dialog.edit.hsize -side bottom -expand yes -fill x
  pack  .dialog.edit.vsize -side bottom -expand yes -fill x
  pack  .dialog.edit.props -side bottom -expand yes -fill x
  pack .dialog.edit  -side top  -fill x
  if {$has_cairo } {
    entry .dialog.edit.hsize.hsize -relief sunken -textvariable tctx::vsize -width 20
    entry_replace_selection .dialog.edit.hsize.hsize
  } else {
    entry .dialog.edit.hsize.hsize -relief sunken -textvariable tctx::hsize -width 20
    entry_replace_selection .dialog.edit.hsize.hsize
  }
  entry .dialog.edit.vsize.vsize -relief sunken -textvariable tctx::vsize -width 20
  entry_replace_selection .dialog.edit.vsize.vsize
  text .dialog.edit.props.props -undo 1 -width 70 -height 3
  .dialog.edit.props.props insert 1.0 $props
  label .dialog.edit.hsize.hlab -text "hsize:"
  label .dialog.edit.vsize.vlab -text "vsize:"
  label .dialog.edit.props.proplab -text "props:"
  pack .dialog.edit.hsize.hlab -side left
  pack .dialog.edit.hsize.hsize -side left -fill x -expand yes
  pack .dialog.edit.vsize.vlab  -side left
  pack .dialog.edit.vsize.vsize -side left -fill x -expand yes
  pack .dialog.edit.props.proplab -side left
  pack .dialog.edit.props.props -side left -fill x -expand yes
  frame .dialog.buttons
  button .dialog.buttons.ok -text "OK" -command  \
  {
   set props [.dialog.edit.props.props get 1.0 {end - 1 chars}]
   set tctx::retval [.dialog.f2.txt get 1.0 {end - 1 chars}]
   if {$has_cairo} {
     set tctx::hsize $tctx::vsize
   }
   set tctx::rcode {ok}
   destroy .dialog
  }
  button .dialog.buttons.cancel -text "Cancel" -command  \
  {
   set tctx::retval {}
   set tctx::rcode {}
   destroy .dialog
  }
  button .dialog.buttons.b3 -text "Load" -command \
  {
    global INITIALTEXTDIR
    if { ![info exists INITIALTEXTDIR] } { set INITIALTEXTDIR [xschem get current_dirname] }
    set a [tk_getOpenFile -parent .dialog -initialdir $INITIALTEXTDIR ]
    if [string compare $a ""] {
     set INITIALTEXTDIR [file dirname $a]
     read_data_window  .dialog.f2.txt  $a
    }
  }
  button .dialog.buttons.b4 -text "Del" -command \
  {
    .dialog.f2.txt delete 1.0 end
  }
  pack .dialog.buttons.ok  -side left -fill x -expand yes
  pack .dialog.buttons.cancel  -side left -fill x -expand yes
  pack .dialog.buttons.b3  -side left -fill x -expand yes
  pack .dialog.buttons.b4  -side left -fill x -expand yes
  pack .dialog.buttons -side bottom -fill x
  bind .dialog <Escape> {
    if ![string compare $tctx::retval [.dialog.f2.txt get 1.0 {end - 1 chars}]] {
      .dialog.buttons.cancel invoke
    }
  }
  bind .dialog.f2.txt <Shift-KeyRelease-Return> {return_release %W; .dialog.buttons.ok invoke}
  .dialog.f2.txt tag add sel 1.0 {end - 1 chars}
  .dialog.f2.txt mark set insert 1.0
  focus .dialog.f2.txt
  #grab set .dialog
  dialog_minsize_floor .dialog
  tkwait window .dialog
  return $tctx::retval
}

# will redefine puts to output into tclcmd_puts
proc redef_puts {} {
  global tclcmd_puts
  set tclcmd_puts {}
  if ![llength [info command ::tcl::puts]] {
    rename puts ::tcl::puts
    proc puts args {
      # ::tcl::puts "puts: args=$args"
      global tclcmd_puts
      set la [llength $args]
      if {$la<1 || $la>3} {
        error "usage: puts ?-nonewline? ?channel? string"
      }
      set nl \n
      if {[lindex $args 0]=="-nonewline"} {
        set nl ""
        set args [lrange $args 1 end]
      }
      if {[llength $args]==1} {
        set args [list stdout [join $args]] ;# (2)
      }
      foreach {channel s} $args break
      #set s [join $s] ;# (1) prevent braces at leading/tailing spaces
      if {$channel=="stdout" || $channel=="stderr"} {
        append tclcmd_puts $s$nl
      } else {
        set cmd ::tcl::puts
        if {$nl==""} {lappend cmd -nonewline}
        lappend cmd $channel $s
        eval $cmd
      }
      return {}
    };# puts
  }
  return {}
}

# return key release, used to remove last entered character
# when binding close text-widget window to Shift-return or Control-return.
proc return_release {window} {
  set curs [$window index insert]
  $window delete "$curs - 1 chars" $curs
}

## A COMMAND A PERSON TYPED (issue 1930, the third pass). A door at which a
## person types a command line (the Command window's ciw_exec, the Execute TCL
## dialog below) marks what it evaluates as typed by hand, for the time of that
## evaluation and no longer: `set m [typed_mark_on]` before, `typed_mark_off $m`
## after, on every way out. `typed_by_hand` answers 1 for a command that is
## being evaluated with no file being read (`info script` is empty), or inside
## such a mark while the file being read is still the one that was being read
## when the mark was set: a script that sits in the event loop (`vwait`, a
## dialog it waits for) while the user types does not make the typing its own.
## A `source` typed at the door is a file again while it is read (the mark names
## another file then). Asked by the Waveform Viewer, for which a plain number on
## a logarithmic axis is a value by hand and a power of ten in a file
## (wviewer::log_plain_is).
proc typed_mark_on {} {
  set was {}
  if {[info exists ::typed_by_hand_in]} { set was [list $::typed_by_hand_in] }
  set ::typed_by_hand_in [info script]
  return $was
}
proc typed_mark_off {was} {
  if {[llength $was]} { set ::typed_by_hand_in [lindex $was 0] } else { unset -nocomplain ::typed_by_hand_in }
}
proc typed_by_hand {} {
  if {[info script] eq {}} { return 1 }
  return [expr {[info exists ::typed_by_hand_in] && $::typed_by_hand_in eq [info script] ? 1 : 0}]
}

proc tclcmd_ok_button {} {
  global tclcmd_txt tclcmd_puts

  set tclcmd_txt [.tclcmd.t.t get 1.0 end]
  regsub -all -line {^ *= *} $tclcmd_txt {= } tclcmd_txt
  redef_puts
  set typed_ [typed_mark_on]
  catch {uplevel #0 $tclcmd_txt} tclcmd_cmd
  typed_mark_off $typed_
  rename puts {}
  rename ::tcl::puts puts
  if {$tclcmd_cmd ne {}} {
    if {$tclcmd_puts ne {}} {
      if {[string index $tclcmd_puts end] != "\n"} {
        append tclcmd_puts \n $tclcmd_cmd
      } else {
        append tclcmd_puts $tclcmd_cmd
      }
    } else {
      set tclcmd_puts $tclcmd_cmd
    }
  }
  if {$tclcmd_puts != {} && [string index $tclcmd_puts end] != "\n"} {
    append tclcmd_puts "\n"
  }
  .tclcmd.r.r insert end $tclcmd_puts
  .tclcmd.r.r yview moveto 1
}

# evaluate a tcl command from GUI
proc tclcmd {} {
  global tclcmd_txt tclcmd_default_geometry
  set_ne tclcmd_default_geometry {}
  if {[winfo exists .tclcmd]} {
    destroy .tclcmd
  }
  toplevel .tclcmd -class dialog
  label .tclcmd.txtlab -text {Enter TCL expression. Shift-Return will evaluate}
  panedwindow .tclcmd.p -orient vert

  bind .tclcmd <Configure> {
    set tclcmd_default_geometry [wm geometry .tclcmd]
  }

  frame .tclcmd.t
  text .tclcmd.t.t -width 60 -height 4 -font {Monospace 10} -yscrollcommand ".tclcmd.t.yscroll set"
  scrollbar .tclcmd.t.yscroll -command  ".tclcmd.t.t yview"

  frame .tclcmd.r
  text .tclcmd.r.r -width 60 -height 5 -font {Monospace 10} -yscrollcommand ".tclcmd.r.yscroll set"
  scrollbar .tclcmd.r.yscroll -command  ".tclcmd.r.r yview"

  .tclcmd.p add .tclcmd.t .tclcmd.r
  .tclcmd.t.t insert 1.0 $tclcmd_txt

  frame .tclcmd.b
  button .tclcmd.b.cleari -text {Clear Input} -command {
    .tclcmd.t.t delete 1.0 end
  }
  button .tclcmd.b.clear -text {Clear Results} -command {
    .tclcmd.r.r delete 1.0 end
  }
  button .tclcmd.b.close -text Close -command {
    set tclcmd_txt [.tclcmd.t.t get 1.0 {end - 1 chars}]
    destroy .tclcmd
  }
  button .tclcmd.b.ok -text Evaluate -command {tclcmd_ok_button}
  # bind .tclcmd.t <Shift-KeyPress-Return> { .tclcmd.b.ok invoke }
  bind .tclcmd.t.t <Shift-KeyRelease-Return> {return_release %W; .tclcmd.b.ok invoke }
  bind .tclcmd.t.t <Shift-Delete> {
    .tclcmd.r.r delete 1.0 end
  }
  bind .tclcmd <Escape> {.tclcmd.b.close invoke}
  pack .tclcmd.txtlab -side top -fill x
  pack .tclcmd.b -side bottom -fill x
  pack .tclcmd.p -side top -fill  both -expand yes
  pack .tclcmd.r.yscroll -side right -fill y
  pack .tclcmd.r.r -side top -fill  both -expand yes
  pack .tclcmd.t.yscroll -side right -fill y
  pack .tclcmd.t.t -side top -fill  both -expand yes
  pack .tclcmd.b.ok -side left -expand yes -fill x
  pack .tclcmd.b.clear -side left -expand yes -fill x
  pack .tclcmd.b.cleari -side left -expand yes -fill x
  pack .tclcmd.b.close -side left -expand yes -fill x
  if { $tclcmd_default_geometry ne {}} {wm geometry .tclcmd $tclcmd_default_geometry}
}

proc select_layers {} {
  global dark_colorscheme enable_layer
  # xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel .sl -class Dialog
  wm transient .sl [xschem get topwindow]
  if { $dark_colorscheme == 1 } {
    set txt_color black
  } else {
    set txt_color white
  }
  set j 0
  set f 0
  frame .sl.f0
  frame .sl.f1
  pack .sl.f0 .sl.f1 -side top -fill x
  button .sl.f1.ok -text OK -command { destroy .sl}
  pack .sl.f1.ok -side left -expand yes -fill x
  frame .sl.f0.f$f
  pack .sl.f0.f$f -side left -fill y
  foreach i $tctx::colors {
    if { $dark_colorscheme == 1 } {
      set ind_bg white
    } else {
      set ind_bg black
    }
    if {  $j == [xschem get pinlayer] } {
      set laylab [format %2d $j]-PIN
      set layfg $txt_color
    } elseif { $j == [xschem get wirelayer] } {
      set laylab [format %2d $j]-WIRE
      set layfg $txt_color
    } elseif { $j == [xschem get textlayer] } {
      set laylab [format %2d $j]-TEXT
      set layfg $txt_color
    } elseif { $j == [xschem get backlayer] } {
      set laylab [format %2d $j]-BG
      if { $dark_colorscheme == 1 } {
        set layfg white
        set ind_bg black
      } else {
        set layfg black
        set ind_bg white
      }
    } elseif { $j == [xschem get gridlayer] } {
      set laylab [format %2d $j]-GRID
      set layfg $txt_color
    } else {
      set laylab "[format %2d $j]        "
      set layfg $txt_color
    }

    checkbutton .sl.f0.f$f.cb$j -text $laylab  -variable enable_layer($j) -activeforeground $layfg \
       -selectcolor $ind_bg -anchor w -foreground $layfg -background $i -activebackground $i \
       -command {
           xschem enable_layers
           xschem redraw
        }
    pack .sl.f0.f$f.cb$j -side top -fill x
    incr j
    if { [expr {$j%10}] == 0 } {
      incr f
      frame .sl.f0.f$f
      pack .sl.f0.f$f -side left  -fill y
    }
  }
  # tkwait window .sl
  # xschem set semaphore [expr {[xschem get semaphore] -1}]
}

# selection dim (doc/claude/specs/selection_dim.md): set how far everything that is not selected
# moves towards the background. A number from 0 to 100, kept as a whole percent; anything else
# is refused in the status line and the amount stays. Returns 1 when it was set. The status line
# is written through an xschem command, and a dim frame is repainted at the new amount when that
# command is done (sel_dim_sync() in xinit.c), so no redraw is asked for here.
proc selection_dim_percent_set {v} {
  global selection_dim_percent
  set t [string trim $v]
  if {![string is double -strict $t] || !($t >= 0 && $t <= 100)} {
    catch {xschem statusmsg -hold "Dimming amount: \"$v\" is not a number from 0 to 100.\
 It stays at $selection_dim_percent%"}
    return 0
  }
  set selection_dim_percent [expr {int(round($t))}]
  set how {}
  if {$selection_dim_percent == 0} { set how {: nothing is dimmed} }
  if {$selection_dim_percent == 100} { set how {: what is not selected is not drawn} }
  catch {xschem statusmsg -hold "Dimming amount: $selection_dim_percent%$how"}
  # the action log gets the amount that was set, whichever door it came through (a menu entry,
  # the dialog, the palette): a line that sets the same amount when it is replayed
  catch {xschem log_action "selection_dim_percent_set $selection_dim_percent"}
  return 1
}

# View > Dimming amount > Other..., and the command palette's "Dimming amount": ask for it.
# The dialog's OK runs selection_dim_percent_set, which writes its own line to the action log;
# a dialog that is cancelled or refused leaves a comment there, so that the menu's logger does
# not record the bare name of this proc, which replayed would open the dialog again.
proc selection_dim_percent_ask {} {
  global selection_dim_percent
  catch {xschem log_action -reset}
  input_line {Dimming of what is not selected, percent (0 to 100):} \
    selection_dim_percent_set $selection_dim_percent
  set emitted 1
  catch {set emitted [xschem log_action -emitted]}
  if {!$emitted} { catch {xschem log_action "# selection_dim_percent_ask: the amount was not changed"} }
}

proc color_dim {} {
  global dim_bg dim_value enable_dim_bg
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel .dim -class Dialog
  wm title .dim {Dim colors}
  wm transient .dim [xschem get topwindow]
  checkbutton .dim.bg -text {Dim background} -variable enable_dim_bg
  # xschem color_dim <scale value> sets also dim_value variable
  scale .dim.scale -digits 2 -label {Dim factor} -length 256 \
     -showvalue 1 -command {xschem color_dim} -orient horizontal \
     -from -5 -to 5 -resolution 0.1
  button .dim.ok -text OK -command {destroy .dim}
  .dim.scale set $dim_value
  pack .dim.scale
  pack .dim.bg -side left
  pack .dim.ok -side right -anchor e
  tkwait window .dim
  xschem set semaphore [expr {[xschem get semaphore] -1}]
}

# show xschem about dialog
proc about {} {
  global OS running_in_src_dir
  if [winfo exists .about] {
    bind .about.link <Button-1> {}
    bind .about.link2 <Button-1> {}
    destroy .about
  }
  toplevel .about -class Dialog
  wm title .about {About XSCHEM}
  wm transient .about [xschem get topwindow]
  label .about.xschem -text "XSCHEM V[xschem get version]" -font {Sans 24 bold}
  label .about.descr -text "Schematic editor / netlister for VHDL, Verilog, SPICE, tEDAx"
  button .about.link -text {http://repo.hu/projects/xschem} -font Underline-Font -fg blue -relief flat
  button .about.link2 -text {https://github.com/StefanSchippers/xschem} -font Underline-Font -fg blue -relief flat
  button .about.link3 -text {Online XSCHEM Manual} -font Underline-Font -fg blue -relief flat
  button .about.link4 -text {Local XSCHEM Manual} -font Underline-Font -fg blue -relief flat
  label .about.copyright -text "\n Copyright (C) 1998-2024 Stefan Schippers (stefan.schippers@gmail.com) \n
 This is free software; see the source for copying conditions.  There is NO warranty;
 not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE\n"
  button .about.close -text Close -command {destroy .about} -font {Sans 18}
  pack .about.xschem
  pack .about.link
  pack .about.link2
  pack .about.link3
  pack .about.link4
  pack .about.descr
  pack .about.copyright
  pack .about.close
  if {$OS == "Windows"} {
    bind .about.link <Button-1> {eval start http://repo.hu/projects/xschem}
    bind .about.link2 <Button-1> {eval start https://github.com/StefanSchippers/xschem}
    bind .about.link3 <Button-1> {eval start http://repo.hu/projects/xschem/index.html}
    bind .about.link4 <Button-1> {
      if {$running_in_src_dir} {
        eval start [pwd]/../doc/xschem_man/xschem_man.html
      } else {
        eval start $XSCHEM_SHAREDIR/../doc/xschem/xschem_man/xschem_man.html
      }
    }
  } else {
    bind .about.link <Button-1> {execute 0 xdg-open http://repo.hu/projects/xschem}
    bind .about.link2 <Button-1> {execute 0 xdg-open https://github.com/StefanSchippers/xschem}
    bind .about.link3 <Button-1> {execute 0 xdg-open http://repo.hu/projects/xschem/index.html}
    bind .about.link4 <Button-1> {
      if {$running_in_src_dir} {
        execute 0 xdg-open file://$XSCHEM_SHAREDIR/../doc/xschem_man/xschem_man.html
      } else {
        execute 0 xdg-open file://$XSCHEM_SHAREDIR/../doc/xschem/xschem_man/xschem_man.html
      }
    }
  }
}

proc property_search {} {
  global search_value search_found
  global search_exact search_case
  global search_select
  global custom_token OS

  set search_found 0
  while { !$search_found} {
    if { [winfo exists .dialog] } return
    xschem set semaphore [expr {[xschem get semaphore] +1}]
    toplevel .dialog -class Dialog
    wm title .dialog {Search}
    wm transient .dialog [xschem get topwindow]
    if { ![info exists X] } {
      set X [expr {[winfo pointerx .dialog] - 60}]
      set Y [expr {[winfo pointery .dialog] - 35}]
    }
    wm geometry .dialog "+$X+$Y"
    frame .dialog.custom
    label .dialog.custom.l -text "Token"
    entry .dialog.custom.e -width 32
    entry_replace_selection .dialog.custom.e
    .dialog.custom.e insert 0 $custom_token
    pack .dialog.custom.e .dialog.custom.l -side right
    frame .dialog.val
    label .dialog.val.l -text "Value"
    entry .dialog.val.e -width 32
    entry_replace_selection .dialog.val.e
    .dialog.val.e insert 0 $search_value
    pack .dialog.val.e .dialog.val.l -side right
    frame .dialog.but
    button .dialog.but.ok -text OK -command {
          set search_value [.dialog.val.e get]
          set custom_token [.dialog.custom.e get]
          if {$debug_var<=-1} { puts stderr "|$custom_token|" }
          if { $search_exact==1 } {
            set search_found [xschem searchmenu exact $search_select $custom_token $search_value $search_case]
          } else {
            set search_found [xschem searchmenu regex $search_select $custom_token $search_value $search_case]
          }
          destroy .dialog
    }
    button .dialog.but.cancel -text Cancel -command { set search_found 1; destroy .dialog }

    # Window doesn't support regular expression, has to be exact match for now
    checkbutton .dialog.but.sub -text {Exact search} -variable search_exact
    checkbutton .dialog.but.case -text {Match case} -variable search_case
    radiobutton .dialog.but.nosel -text {Highlight} -variable search_select -value 0
    radiobutton .dialog.but.sel -text {Select} -variable search_select -value 1
    # 20171211 added unselect
    radiobutton .dialog.but.unsel -text {Unselect} -variable search_select -value -1
    pack .dialog.but.ok  -anchor w -side left
    pack .dialog.but.sub  -side left
    pack .dialog.but.case  -side left
    pack .dialog.but.nosel  -side left
    pack .dialog.but.sel  -side left
    pack .dialog.but.unsel  -side left
    pack .dialog.but.cancel -anchor e
    pack .dialog.custom  -anchor e
    pack .dialog.val  -anchor e
    pack .dialog.but -expand yes -fill x
    focus  .dialog
    bind .dialog <Escape> {.dialog.but.cancel invoke}
    bind .dialog <Return> {.dialog.but.ok invoke}
    wm protocol .dialog WM_DELETE_WINDOW {.dialog.but.cancel invoke}
    # grab set .dialog
    tkwait window .dialog
    xschem set semaphore [expr {[xschem get semaphore] -1}]
  }
  return {}
}

#20171029
# allows to call TCL hooks from 'format' strings during netlisting
# example of symbol spice format definition:
# format="@name @pinlist @symname @tcleval(<script>) m=@m"
# NOTE: spaces and quotes in <script> must be escaped
# symname and instname are predefined variables in the <script> context
# they can be used together with TCL xschem command to query instance or symbol
# attributes.
#
proc tclpropeval {s instname symname} {
  # puts "tclpropeval: $s $instname $symname"
  global env debug_var
  regsub {^@tcleval\(} $s {} s
  regsub {\)([ \t\n]*)$} $s {\1} s
  # puts "tclpropeval: $s $instname $symname"
  if { [catch {subst $s} res] } {
    # puts stderr $res
    set res ?\n
  }
  return $res
}

# this hook is called in translate() if whole string is contained in a tcleval(...) construct
proc tclpropeval2 {s} {
  global debug_tcleval env path debug_var sch_basename

  set raw_level [xschem get raw_level]
  set netlist_type [xschem get netlist_type]
  # puts "tclpropeval2: s=|$s|"
  if {$debug_var <=-1} {puts "tclpropeval2: $s"}
  set path [string range [xschem get sch_path] 1 end]
  set sch_basename [file tail [file rootname [xschem get current_name]]]
  # skip hierarchy components above the level where raw file has been loaded.
  # node path names to look up in raw file begin from there.
  set skip 0
  while { $skip < $raw_level } {
    regsub {^[^.]*\.} $path {} path
    incr skip
  }

  if { $netlist_type eq {spice} } {
    # this is necessary if spiceprefix is being used in netlists
    regsub {^([^xX])} $path {x\1} path
    while { [regsub {\.([^xX])} $path {.x\1} path] } {}
  }

  ## no more necessary, ':' are converted to '.' when reading raw file */
  #  if { [sim_is_xyce]} {
  #    regsub -all {\.} [string toupper $path] {:} path
  #  }

  if { $debug_var<=-1 } { puts "---> path=$path" }
  regsub {^tcleval\(} $s {} s
  regsub {\)([ \n\t]*)$} $s {\1} s
  # puts "tclpropeval2: s=|$s|"
  # puts "tclpropeval2: subst $s=|[subst $s]|"
  if { [catch {uplevel #0 "subst \{$s\}"} res] } {
    if { $debug_tcleval > 0} { puts "tclpropeval2 warning: $s --> $res"}
    set res ?\n
  }
  # puts "tclpropeval2: res=|$res|"
  return $res
}

proc attach_labels_to_inst {} {
  global use_lab_wire use_label_prefix custom_label_prefix do_all_inst rotated_text

  set tctx::rcode {}
  if { [winfo exists .dialog] } return
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel .dialog -class Dialog
  wm title .dialog {Add labels to instances}
  wm transient .dialog [xschem get topwindow]

  # 20100408
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]
  wm geometry .dialog "+$X+$Y"

  frame .dialog.custom
  label .dialog.custom.l -text "Prefix"
  entry .dialog.custom.e -width 32
  entry_replace_selection .dialog.custom.e
  .dialog.custom.e insert 0 $custom_label_prefix
  pack .dialog.custom.e .dialog.custom.l -side right


  frame .dialog.but
  button .dialog.but.ok -text OK -command {
        set custom_label_prefix [.dialog.custom.e get]
        #### put command here
        set tctx::rcode yes
        destroy .dialog
  }
  button .dialog.but.cancel -text Cancel -command { set tctx::rcode {}; destroy .dialog }
  checkbutton .dialog.but.wire -text {use wire labels} -variable use_lab_wire
  checkbutton .dialog.but.do_all -text {Do all} -variable do_all_inst
  label .dialog.but.rot -text {Rotated Text}
  entry .dialog.but.rotated -textvariable rotated_text -width 2
  entry_replace_selection .dialog.but.rotated
  checkbutton .dialog.but.prefix -text {use prefix} -variable use_label_prefix
  pack .dialog.but.ok  -anchor w -side left
  pack .dialog.but.prefix  -side left
  pack .dialog.but.wire  -side left
  pack .dialog.but.do_all  -side left
  pack .dialog.but.rotated  -side left
  pack .dialog.but.rot  -side left
  pack .dialog.but.cancel -anchor e

  pack .dialog.custom  -anchor e
  pack .dialog.but -expand yes -fill x

  focus  .dialog
  bind .dialog <Escape> {.dialog.but.cancel invoke}
  bind .dialog <Return> {.dialog.but.ok invoke}
  grab set .dialog
  tkwait window .dialog
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return {}
}

# if no_ask_save is set to 1 just return yes (always save)
proc ask_save_optional { {ask {save file?}} {cancel 1}} {
  global no_ask_save

  if { $no_ask_save } {
    return yes
  } else {
    return [ask_save $ask $cancel]
  }
}

proc ask_save { {ask {save file?}} {cancel 1}} {
  global wm_fix
  set tctx::rcode {}
  if { [winfo exists .dialog] } return
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel .dialog -class Dialog
  wm title .dialog {Ask Save}
  wm transient .dialog [xschem get topwindow]

  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]
  if { $wm_fix } { tkwait visibility .dialog }

  wm geometry .dialog "+$X+$Y"
  wm minsize .dialog 360 110
  label .dialog.l1  -text $ask -wraplength 420 -justify left -padx 20 -pady 16 -anchor w
  frame .dialog.f1 -pady 8
  button .dialog.f1.b1 -text {Yes} -width 10 -padx 8 -pady 4 -command\
  {
   set tctx::rcode {yes}
   destroy .dialog
  }
  if {$cancel} {
    button .dialog.f1.b2 -text {Cancel} -width 10 -padx 8 -pady 4 -command\
    {
     set tctx::rcode {}
     destroy .dialog
    }
  }
  button .dialog.f1.b3 -text {No} -width 10 -padx 8 -pady 4 -command\
  {
   set tctx::rcode {no}
   destroy .dialog
  }
  pack .dialog.l1 .dialog.f1 -side top -fill x
  pack .dialog.f1.b1 -side left -fill x -expand yes
  bind .dialog <Return> {.dialog.f1.b1 invoke}
  bind .dialog <y> {.dialog.f1.b1 invoke}
  bind .dialog <n> {.dialog.f1.b3 invoke}
  if { $cancel} {
    pack .dialog.f1.b2 -side left -fill x -expand yes
  }
  pack .dialog.f1.b3 -side left -fill x -expand yes
  if {$cancel} {
    bind .dialog <Escape> {.dialog.f1.b2 invoke}
  }
  # needed, otherwise problems when descending with double clixk 23012004
  tkwait visibility .dialog
  raise .dialog
  grab set .dialog
  tkwait window .dialog
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return $tctx::rcode
}


proc edit_vi_prop {txtlabel} {
  global XSCHEM_TMP_DIR symbol prev_symbol debug_var editor
  global user_wants_copy_cell

  set netlist_type [xschem get netlist_type]
  set user_wants_copy_cell 0
  set tctx::rcode {}
  if {![editor_exists]} {
    # external editor missing: internal dialog, keeping the vi-path contract
    # (rcode set to ok ONLY if the text really changed, retval untouched otherwise)
    set prev $tctx::retval
    xschem set semaphore [expr {[xschem get semaphore] +1}]
    text_line $txtlabel 0 header
    xschem set semaphore [expr {[xschem get semaphore] -1}]
    if {$tctx::rcode ne {} && [string compare $tctx::retval $prev]} {
      set tctx::rcode ok
    } else {
      set tctx::retval $prev
      set tctx::rcode {}
    }
    return $tctx::rcode
  }
  set filename .xschem_edit_file.[pid]
  if ![string compare $netlist_type "vhdl"] { set suffix vhd } else { set suffix v }
  set filename $filename.$suffix
  write_data $tctx::retval $XSCHEM_TMP_DIR/$filename
  # since $editor can be an executable with options (gvim -f) I *need* to use eval
  eval execute_wait 0 $editor $XSCHEM_TMP_DIR/$filename ;# 20161119
  if {$debug_var<=-1} {puts "edit_vi_prop{}:\n--------\nretval=$tctx::retval\n---------\n"}
  if {$debug_var<=-1} {puts "edit_vi_prop{}:\n--------\nsymbol=$symbol\n---------\n"}
  set tmp [read_data $XSCHEM_TMP_DIR/$filename]
  file delete $XSCHEM_TMP_DIR/$filename
  if {$debug_var<=-1} {puts "edit_vi_prop{}:\n--------\n$tmp\n---------\n"}
  if [string compare $tmp $tctx::retval] {
         set tctx::retval $tmp
         if {$debug_var<=-1} {puts "modified"}
         set tctx::rcode ok
         return  $tctx::rcode
  } else {
         set tctx::rcode {}
         return $tctx::rcode
  }
}

proc edit_vi_netlist_prop {txtlabel} {
  global XSCHEM_TMP_DIR debug_var editor
  global user_wants_copy_cell

  set netlist_type [xschem get netlist_type]
  set user_wants_copy_cell 0
  set filename .xschem_edit_file.[pid]
  if ![string compare $netlist_type "vhdl"] { set suffix vhd } else { set suffix v }
  set filename $filename.$suffix
  regsub -all {\\?"} $tctx::retval {"} tctx::retval
  regsub -all {\\?\\} $tctx::retval {\\} tctx::retval
  if {![editor_exists]} {
    # external editor missing: internal dialog on the unescaped text; on change
    # re-escape and wrap in quotes exactly like the editor path below
    set prev $tctx::retval
    xschem set semaphore [expr {[xschem get semaphore] +1}]
    text_line $txtlabel 0 header
    xschem set semaphore [expr {[xschem get semaphore] -1}]
    if {$tctx::rcode ne {} && [string compare $tctx::retval $prev]} {
      regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
      set tctx::retval \"${tctx::retval}\"
      set tctx::rcode ok
    } else {
      set tctx::retval $prev
      set tctx::rcode {}
    }
    return $tctx::rcode
  }
  write_data $tctx::retval $XSCHEM_TMP_DIR/$filename
  if { [regexp vim $editor] } { set ftype "\{-c :set filetype=$netlist_type\}" } else { set ftype {} }
  # since $editor can be an executable with options (gvim -f) I *need* to use eval
  eval execute_wait 0 $editor  $ftype $XSCHEM_TMP_DIR/$filename
  if {$debug_var <= -1}  {puts "edit_vi_prop{}:\n--------\n$tctx::retval\n---------\n"}
  set tmp [read_data $XSCHEM_TMP_DIR/$filename]
  file delete $XSCHEM_TMP_DIR/$filename
  if {$debug_var <= -1}  {puts "edit_vi_prop{}:\n--------\n$tmp\n---------\n"}
  if [string compare $tmp $tctx::retval] {
         set tctx::retval $tmp
         regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
         set tctx::retval \"${tctx::retval}\"
         if {$debug_var <= -1}  {puts "modified"}
         set tctx::rcode ok
         return  $tctx::rcode
  } else {
         set tctx::rcode {}
         return $tctx::rcode
  }
}

proc reset_colors {ask} {
  global dark_colors light_colors dark_colorscheme USER_CONF_DIR svg_colors ps_colors
  global light_colors_save dark_colors_save

  if {$ask} {
    set answer [tk_messageBox -message  "Warning: delete 'colors' configuration file?" \
        -icon warning -parent [xschem get topwindow] -type okcancel]
    if {$answer ne {ok}} { return }
  }
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  set light_colors $light_colors_save
  set dark_colors $dark_colors_save
  if { $dark_colorscheme == 1 } {
    set tctx::colors $dark_colors
  } else {
    set tctx::colors $light_colors
  }
  regsub -all {"} $light_colors  {} ps_colors
  regsub -all {#} $ps_colors  {0x} ps_colors
  regsub -all {"} $tctx::colors {} svg_colors
  regsub -all {#} $svg_colors {0x} svg_colors
  file delete ${USER_CONF_DIR}/colors
  xschem build_colors
  xschem redraw
  xschem set semaphore [expr {[xschem get semaphore] -1}]
}

proc change_color {} {
  global dark_colors light_colors dark_colorscheme cadlayers USER_CONF_DIR svg_colors ps_colors

  set n [xschem get rectcolor]
  if { $n < 0 || $n >=$cadlayers} return
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  if { $dark_colorscheme == 1 } {
    set c $dark_colors
  } else {
    set c $light_colors
  }
  set initial_color [lindex $c $n]
  set value [tk_chooseColor -initialcolor $initial_color]
  if {[string compare $value {}] } {
    set cc [lreplace $c $n $n $value]
    set tctx::colors $cc
    if { $dark_colorscheme == 1 } {
      set dark_colors $cc
    } else {
      set light_colors $cc
      regsub -all {"} $cc  {} ps_colors
      regsub -all {#} $ps_colors  {0x} ps_colors
    }
    regsub -all {"} $tctx::colors {} svg_colors
    regsub -all {#} $svg_colors {0x} svg_colors

    xschem build_colors
    xschem redraw
    set    savedata "#### THIS FILE IS AUTOMATICALLY GENERATED BY XSCHEM, DO NOT EDIT.\n"
    append savedata "set cadlayers $cadlayers\n"
    append savedata "set light_colors {$light_colors}\n"
    append savedata "set dark_colors {$dark_colors}\n"
    write_data $savedata ${USER_CONF_DIR}/colors
  }
  xschem set semaphore [expr {[xschem get semaphore] -1}]
}

# Read-only "Pin properties" viewer (pin_selection.md D5). Invoked from C
# edit_property() when the selection is a single instance pin. All fields are
# disabled (greyed) because a pin on an instance is not editable; this is a
# reference/probe aid (e.g. to confirm the pin and its attached net before
# saving terminal currents). Values arrive in the pin_view(...) Tcl array.
proc pin_property_viewer {} {
  global pin_view
  set w .pinpropview
  catch {destroy $w}
  toplevel $w
  wm title $w {Pin properties (read-only)}
  set r 0
  foreach {lbl key} {Instance inst {Pin name} name Direction dir Net net} {
    label $w.l$r -text $lbl -anchor e
    entry $w.e$r -width 32
    $w.e$r insert 0 [expr {[info exists pin_view($key)] ? $pin_view($key) : {}}]
    $w.e$r configure -state disabled -disabledforeground black
    grid $w.l$r $w.e$r -sticky ew -padx 4 -pady 2
    incr r
  }
  grid columnconfigure $w 1 -weight 1
  button $w.close -text Close -command [list destroy $w]
  grid $w.close -columnspan 2 -pady 6
  bind $w <Escape> [list destroy $w]
  bind $w <Return> [list destroy $w]
  catch {wm transient $w [winfo toplevel [focus]]}
  focus $w.close
}

# The "Edit Properties" dialog. v1 (slick-property-forms) delegates to the
# structured per-field form (src/property_form.tcl); the legacy raw-text-box
# implementation is preserved below as edit_prop_legacy for rollback/reference.
proc edit_prop {txtlabel} {
  return [slickprop::edit_form $txtlabel]
}

proc edit_prop_legacy {txtlabel} {
  global edit_prop_size infowindow_text edit_symbol_prop_new_sel edit_prop_pos
  global prev_symbol symbol no_change_attrs preserve_unchanged_attrs copy_cell debug_var
  global user_wants_copy_cell editprop_sympath text_tabs_setting
  global tabstop
  set user_wants_copy_cell 0
  set tctx::rcode {}
  set tctx::retval_orig $tctx::retval
  if {$debug_var <= -1}  {puts " edit_prop{}: tctx::retval=$tctx::retval"}
  if { [winfo exists .dialog] } return
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel .dialog  -class Dialog
  wm title .dialog {Edit Properties}
  wm transient .dialog [xschem get topwindow]
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]

  # 20160325 change and remember widget size
  bind .dialog <Configure> {
    # puts [wm geometry .dialog]
    if { $edit_symbol_prop_new_sel != 1 } {
      set edit_prop_size [wm geometry .dialog]
      set edit_prop_pos $edit_prop_size
      regsub {\+.*} $edit_prop_size {} edit_prop_size
      regsub {[^+]*\+} $edit_prop_pos {+} edit_prop_pos
    }
  }
  wm geometry .dialog "${edit_prop_size}+$X+$Y"
  set prev_symbol $symbol
  set editprop_sympath [get_directory [abs_sym_path [tclpropeval2 $symbol]]]
  frame .dialog.f4
  label .dialog.f4.l1  -text $txtlabel
  label .dialog.f4.path  -text "Path:"
  entry .dialog.f4.symprop  -textvariable editprop_sympath -width 0 -state readonly
  entry_replace_selection .dialog.f4.symprop
  eval text .dialog.symprop -undo 1 -yscrollcommand \".dialog.yscroll set\" -setgrid 1 \
                  -xscrollcommand \".dialog.xscroll set\" -wrap none $text_tabs_setting
    .dialog.symprop delete 1.0 end
    .dialog.symprop insert 1.0 $tctx::retval
  scrollbar .dialog.yscroll -command  ".dialog.symprop yview"
  scrollbar .dialog.xscroll -command ".dialog.symprop xview" -orient horiz
  frame .dialog.f1
  frame .dialog.f2
  label .dialog.f1.l2 -text "Symbol"
  entry .dialog.f1.e2 -width 30
  entry_replace_selection .dialog.f1.e2
  .dialog.f1.e2 insert 0 $symbol
  button .dialog.f1.b5 -text "Browse" -command {
    set r [tk_getOpenFile -parent .dialog -initialdir $INITIALINSTDIR ]
    if {$r ne {} } {
      .dialog.f1.e2 delete 0 end
      .dialog.f1.e2 insert 0 $r
    }
    raise .dialog .drw
  }
  button .dialog.f1.b1 -text "OK" -command   {
    set tctx::retval [.dialog.symprop get 1.0 {end - 1 chars}]
    if { $tctx::selected_tok ne {<ALL>} } {
      regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
      set tctx::retval \"${tctx::retval}\"
      set tctx::retval [xschem subst_tok $tctx::retval_orig $tctx::selected_tok $tctx::retval]
      set tctx::selected_tok {<ALL>}
    }
    set symbol [.dialog.f1.e2 get]
    set abssymbol [abs_sym_path $symbol]
    set tctx::rcode {ok}
    set user_wants_copy_cell $copy_cell
    set prev_symbol [abs_sym_path $prev_symbol]
    if { ($abssymbol ne $prev_symbol) && $copy_cell } {
      if { ![regexp {^/} $symbol] && ![regexp {^[a-zA-Z]:} $symbol] } {
        set symlist [file split $symbol]
        set symlen [llength $symlist]
        set abssymbol "[path_head $prev_symbol $symlen]/$symbol"
      }
      # puts "$abssymbol   $prev_symbol"
      if { [file exists "[file rootname $prev_symbol].sch"] } {
        if { ! [file exists "[file rootname ${abssymbol}].sch"] } {
          file copy "[file rootname $prev_symbol].sch" "[file rootname $abssymbol].sch"
          # puts "file copy [file rootname $prev_symbol].sch [file rootname $abssymbol].sch"
        }
      }
      if { [file exists "$prev_symbol"] } {
        if { ! [file exists "$abssymbol"] } {
          file copy "$prev_symbol" "$abssymbol"
          # puts "file copy [file rootname $prev_symbol].sym [file rootname $abssymbol].sym"
        }
      }
    }
    #puts "symbol: $symbol , prev_symbol: $prev_symbol"
    set copy_cell 0 ;# 20120919
    destroy .dialog
  }
  button .dialog.f1.b2 -text "Cancel" -command  {
    set tctx::rcode {}
    set edit_symbol_prop_new_sel {}
    destroy .dialog
  }
  wm protocol .dialog  WM_DELETE_WINDOW {
    set tctx::rcode {}
    set edit_symbol_prop_new_sel {}
    destroy .dialog
  }
  button .dialog.f1.b3 -text "Load" -command {
    global INITIALPROPDIR
    set a [tk_getOpenFile -parent .dialog -initialdir $INITIALPROPDIR ]
    if [string compare $a ""] {
     set INITIALPROPDIR [file dirname $a]
     read_data_window  .dialog.symprop  $a
    }
  }
  button .dialog.f1.b4 -text "Del" -command {
    .dialog.symprop delete 1.0 end
  }
  checkbutton .dialog.f2.r1 -text "No change properties" -variable no_change_attrs -state normal
  checkbutton .dialog.f2.r2 -text "Preserve unchanged props" -variable preserve_unchanged_attrs -state normal
  checkbutton .dialog.f2.r3 -text "Copy cell" -variable copy_cell -state normal
  set tok_list "<ALL> [list_tokens $tctx::retval]"
  set tctx::selected_tok {<ALL>}
  set tctx::old_selected_tok {<ALL>}
  label .dialog.f2.r4 -text {   Edit Attr:}
  if  { [info tclversion] > 8.4} {
    ttk::combobox .dialog.f2.r5 -values $tok_list -textvariable tctx::selected_tok -width 14
  }
  pack .dialog.f1.l2 -side left
  pack .dialog.f1.e2 -side left -fill x -expand yes
  pack .dialog.f1.b1 -side left
  pack .dialog.f1.b2 -side left
  pack .dialog.f1.b3 -side left
  pack .dialog.f1.b4 .dialog.f1.b5 -side left
  pack .dialog.f4 -side top  -anchor nw
  #pack .dialog.f4.path .dialog.f4.symprop .dialog.f4.l1 -side left -fill x
  pack .dialog.f4.path -side left
  pack .dialog.f4.symprop -side left
  pack .dialog.f1 .dialog.f2 -side top -fill x
  pack .dialog.f2.r1 -side left
  pack .dialog.f2.r2 -side left
  pack .dialog.f2.r3 -side left
  if { [info tclversion] > 8.4 } {
    pack .dialog.f2.r4 -side left
    pack .dialog.f2.r5 -side left
  }
  pack .dialog.yscroll -side right -fill y
  pack .dialog.xscroll -side bottom -fill x
  pack .dialog.symprop  -fill both -expand yes
  bind .dialog.symprop <Shift-KeyRelease-Return> {return_release %W;.dialog.f1.b1 invoke}
  bind .dialog <Escape> {
    if { ![string compare $tctx::retval [.dialog.symprop get 1.0 {end - 1 chars}]] && \
         ![string compare $symbol [ .dialog.f1.e2 get]] } {
      .dialog.f1.b2 invoke
    }
  }
  if  { [info tclversion] > 8.4} {
    bind .dialog.f2.r5 <<ComboboxSelected>> {
      if {$tctx::old_selected_tok ne $tctx::selected_tok} {
        if { $tctx::old_selected_tok eq {<ALL>} } {
          set tctx::retval_orig [.dialog.symprop get 1.0 {end - 1 chars}]
        } else {
          set tctx::retval [.dialog.symprop get 1.0 {end - 1 chars}]
          regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;# vim syntax fix "
          set tctx::retval \"${tctx::retval}\"
          set tctx::retval_orig [xschem subst_tok $tctx::retval_orig $tctx::old_selected_tok $tctx::retval]
        }
      }
      if {$tctx::selected_tok eq {<ALL>} } {
        set tctx::retval $tctx::retval_orig
      } else {
        set tctx::retval [xschem get_tok $tctx::retval_orig $tctx::selected_tok 2]
        # regsub -all {\\?"} $tctx::retval {"} tctx::retval
      }
      .dialog.symprop delete 1.0 end
      .dialog.symprop insert 1.0 $tctx::retval
      set tctx::old_selected_tok $tctx::selected_tok
    }

    bind .dialog.f2.r5 <KeyRelease> {
      set tctx::selected_tok [.dialog.f2.r5 get]
      if { $tctx::old_selected_tok eq {<ALL>}} {
        set tctx::retval_orig [.dialog.symprop get 1.0 {end - 1 chars}]
      } else {
        set tctx::retval [.dialog.symprop get 1.0 {end - 1 chars}]
        if {$tctx::retval ne {}} {
          regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
          set tctx::retval \"${tctx::retval}\"
          set tctx::retval_orig [xschem subst_tok $tctx::retval_orig $tctx::old_selected_tok $tctx::retval]
        }
      }
      if {$tctx::selected_tok eq {<ALL>} } {
        set tctx::retval $tctx::retval_orig
      } else {
        set tctx::retval [xschem get_tok $tctx::retval_orig $tctx::selected_tok 2]
        # regsub -all {\\?"} $tctx::retval {"} tctx::retval
      }
      .dialog.symprop delete 1.0 end
      .dialog.symprop insert 1.0 $tctx::retval
      set tctx::old_selected_tok $tctx::selected_tok
    }
  }
  if {$edit_symbol_prop_new_sel == 1} {
    wm geometry .dialog $edit_prop_pos
  }
  set edit_symbol_prop_new_sel 0

  tkwait visibility .dialog
  # select text after value= or lab= and place cursor just before selection

  set sym_sel_attr [xschem get_tok $tctx::retval select] ;# get from instance
  if {$sym_sel_attr eq {}} {
    if {[catch {xschem getprop symbol $symbol select} sym_sel_attr]} {
      set sym_sel_attr {}
    }
  }
  if {$sym_sel_attr eq {*}} {
     .dialog.symprop tag add sel 1.0 {end - 1 chars}
     .dialog.symprop mark set insert 1.0
  } else {
    foreach attr [list $sym_sel_attr value lab name] {
      if {$attr eq {}} {continue}
      set regx {}
      set regx1 {}
      append regx $attr { *= *("([^"]|(\\"))+"|[^ \t\n"]+)} ;# vim syntax fix "
      append regx1 $attr { *= *[^ \n]}
      if  { [info tclversion] > 8.4} {
        set idx [.dialog.symprop search -regexp -nolinestop -count nchars $regx 1.0]
        .dialog.symprop search -regexp -nolinestop -count len $regx1 1.0
      } else {
        set idx [.dialog.symprop search -regexp -count nchars $regx 1.0]
        .dialog.symprop search -regexp -count len $regx1 1.0
      }
      if {$idx ne {}} break
    }
    if { $idx ne {} } {
      incr len -1
      .dialog.symprop tag add sel "$idx + $len chars" "$idx + $nchars chars"
      .dialog.symprop mark set insert "$idx + $len chars"
    }
  }
  focus .dialog.symprop
  dialog_minsize_floor .dialog
  tkwait window .dialog
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return $tctx::rcode
}

# reads metadata tokens from header component of the symbol inside `v {data}` element
# and returns dictionary in name of the token as key and value of the token as value in dictionary
# Courtesy @georgtree
proc symbolParse {file} {
    try {
        set file [open $file r]
    } on error {errmsg erropts} {
        puts stderr "Error while reading symbol file '$file': $errmsg"
        return
    }
    set data [read $file]
    close $file
    # pattern to find v {} and extract content inside brackets
    set pattern {(?:^|\n)v\s+\{((?:[^{}]|\\[{}])*)\}}
    if {![regexp $pattern $data -> content]} {
        return
    }
    # outer braces {...} are not part of content, so remove escaping of inner {, } and \ .
    set content [string map { \\\{ \{ \\\} \} \\\\ \\ } $content]
    # pattern to find: name="value" or name=value or name = "value" or name = value
    set pattern {(\w+)\s*=\s*(?:"((?:[^"]|\\["])*)"|(\S+))}
    set start 0
    # 'match' variable holds the complete matched pattern, used for searching next one
    while {[regexp -start $start $pattern $content -> name quotedValue unquotedValue]} {
        # Determine the value (quoted or unquoted)
        if {[string length $quotedValue] > 0} {
            set value $quotedValue
            # outer quotes are removed from value,
            # remove escaping of internal backslashes and doublequotes
            dict append tokens $name [string map {\\\\ \\ \\\" \" } $value]
        } else {
            set value $unquotedValue
            dict append tokens $name $value
        }
        # Update the start index to continue searching after this match
        set start [expr {[string first $value $content $start] + [string length $value]}]
        # Safety check to prevent infinite loops
        if {$start <= 0} {
            break
        }
    }
    return $tokens
}

proc read_data_nonewline {f} {
  set res [catch {open $f r} fid]
  if {$res} { puts "read_data_nonewline: $fid"; return {}}
  set data [read -nonewline $fid]
  close $fid
  return $data
}

proc read_data {f} {
  set res [catch {open $f r} fid]
  if {$res} { puts "read_data: $fid"; return {}}
  set data [read $fid]
  close $fid
  return $data
}

proc read_data_window {w f} {
  set res [catch {open $f r} fid]
  if {$res} { puts "read_data_window: $fid"; return {}}
  set t [read $fid]
  #  $w delete 0.0 end
  ## 20171103 insert text at cursor position instead of at beginning (insert index tag)
  $w insert insert $t
  close $fid
}

proc write_data {data f} {

  set res [catch {open $f w} fid]
  if {$res} { puts "write_data: $fid"; return {}}
  puts  -nonewline $fid $data
  close $fid
  return {}
}

# ---------------------------------------------------------------------------
# Slick text_line: when editing a GRAPHICAL object (rect/line/poly/arc/wire — the
# `normal` caller path) whose type has a slickprop::gfx_schema, show a discoverable
# Appearance panel instead of the raw token box. The global-netlist-prop and
# header paths (genuinely freeform) keep the legacy editor. The edited type is the
# first selected object's type (`xschem selection`): whenever this graphical path
# is reached the primary selection is sel_array[0] (an instance primary routes to
# the slick instance form instead), so that type is exactly what C edits.
# Spec: doc/claude/specs/slick_text_line_dialog.md. Legacy preserved as text_line_legacy.
# ---------------------------------------------------------------------------
namespace eval gfxform {
  variable orig {}      ;# property string the dialog opened with (tctx::retval)
  variable type {}      ;# the edited object type (pin/pinname/rect/...) -> Apply routing
  variable scope_label {} ;# pin editor "Apply to" combobox label (Only Current/All Selected/All)
  variable schema {}    ;# the per-type slickprop::gfx_schema
  variable val          ;# array: int/num-field tok -> current value (dash, bus)
  variable loaded       ;# array: tok -> value it opened with
  variable chk          ;# array: bool-field tok -> current checkbox state
  variable chk0         ;# array: bool-field tok -> initial checkbox state
  variable ind          ;# array: editable tok -> its modified-dot indicator widget path
  variable fillchoices {}
  variable fill_label {} ;# enum combobox var (a choice label)
  variable fill_label0 {}
  variable ell_on 0 ; variable ell_on0 0
  variable ell_start 0 ; variable ell_end 360
}

# First selected object's type, in sel_array order (matches the C primary type on
# the graphical text_line path). Empty if nothing selected.
proc gfxform::selected_type {} {
  set sel [xschem selection]
  if {[llength $sel] == 0} { return {} }
  set first [lindex $sel 0]
  # selection row = {tname n col id}; a rect on the pin layer (5) is a symbol PIN. It has
  # TWO editors (doc/claude/specs/cadence_pin_name_text.md D-split): `pin` (Q on the pin
  # body) edits identity; `pinname` (Q on the displayed name text -- C retargets the
  # selection to the pin and sets ::gfxform_via_name) edits the name-text appearance.
  if {[lindex $first 0] eq {rect} && [lindex $first 2] == 5} {
    if {[info exists ::gfxform_via_name] && $::gfxform_via_name} { return pinname }
    return pin
  }
  return [lindex $first 0]
}

# The choice label whose mapped value == <v>; falls back to the empty-mapped
# label so an unknown value round-trips untouched (collect writes the loaded value
# when the label is unchanged).
proc gfxform::label_for {choices v} {
  dict for {lab val} $choices { if {$val eq $v} { return $lab } }
  dict for {lab val} $choices { if {$val eq {}}  { return $lab } }
  return [lindex [dict keys $choices] 0]
}

# Seed the field state from the incoming property string for object <type>.
proc gfxform::init {prop type} {
  variable orig; variable schema; variable val; variable loaded; variable chk; variable chk0
  variable fillchoices; variable fill_label; variable fill_label0
  variable ell_on; variable ell_on0; variable ell_start; variable ell_end
  variable ind
  array unset val; array unset loaded; array unset chk; array unset chk0; array unset ind
  set orig $prop
  set ::gfxform::type $type   ;# remembered for the OK/Apply routing (param shadows the var)
  set schema [slickprop::gfx_schema $type]
  set ell_on 0; set ell_on0 0; set ell_start 0; set ell_end 360
  foreach row [slickprop::schema_fields $schema $prop] {
    if {[dict exists $row hide] && [dict get $row hide]} continue ;# preserved, not a field
    set tok [dict get $row tok]
    set v   [dict get $row value]
    set loaded($tok) $v
    switch -- [dict get $row widget] {
      int - num - string { set val($tok) $v }
      bool {
        set chk0($tok) [slickprop::bool_checked $tok $v]
        set chk($tok)  $chk0($tok)
      }
      enum {
        set fillchoices [dict get $row choices]
        set fill_label0 [gfxform::label_for $fillchoices $v]
        set fill_label  $fill_label0
      }
      ellipse {
        if {$v ne {}} {
          set ell_on0 1; set ell_on 1
          set parts [regexp -all -inline {-?[0-9]+} $v]
          if {[lindex $parts 0] ne {}} { set ell_start [lindex $parts 0] }
          if {[lindex $parts 1] ne {}} { set ell_end   [lindex $parts 1] }
        }
      }
    }
  }
}

# {tok val ...} desired-token list from the current field state (no widget reads).
proc gfxform::desired {} {
  variable schema; variable val; variable loaded; variable chk; variable chk0; variable fillchoices
  variable fill_label; variable fill_label0
  variable ell_on; variable ell_start; variable ell_end
  set d {}
  foreach row $schema {
    if {[dict exists $row hide] && [dict get $row hide]} continue ;# preserved via orig, not edited
    set tok [dict get $row tok]
    if {[dict exists $row readonly] && [dict get $row readonly]} {
      # read-only field (e.g. a wire's Net name): never a user edit, so re-emit the
      # value it loaded with -> the token round-trips byte-for-byte on both the
      # "extra unchanged" and "extra edited" assemble paths.
      lappend d $tok $loaded($tok)
      continue
    }
    switch -- [dict get $row widget] {
      int - num {
        set v [string trim $val($tok)]
        if {$v eq {} || $v eq "0"} { lappend d $tok {} } else { lappend d $tok $v }
      }
      string {
        # write verbatim (a name may legitimately be "0"); empty removes the token
        lappend d $tok $val($tok)
      }
      bool {
        lappend d $tok [slickprop::bool_value [dict get $row on] $loaded($tok) $chk0($tok) $chk($tok)]
      }
      enum {
        if {$fill_label eq $fill_label0} {
          lappend d $tok $loaded($tok)
        } else {
          lappend d $tok [dict get $fillchoices $fill_label]
        }
      }
      ellipse {
        if {$ell_on} {
          set s [string trim $ell_start]; if {$s eq {}} { set s 0 }
          set e [string trim $ell_end];   if {$e eq {}} { set e 360 }
          lappend d $tok "$s $e"
        } else {
          lappend d $tok {}
        }
      }
    }
  }
  return $d
}

# Assemble the final property string from the current widget state (called on OK).
proc gfxform::collect {} {
  variable orig; variable schema
  set extra [string trim [.dialog.other.e get]]
  return [slickprop::schema_assemble $schema $orig [gfxform::desired] $extra]
}

# Live modified-cue for an editable field: show an accent dot in its indicator
# column when the current widget value differs from what it loaded with, blank when
# it matches. Bound to the entry's <KeyRelease> (int/num/string) and the
# checkbutton's -command (bool). Mirrors slickprop::update_dirty for the instance
# form, over gfxform's val()/chk()/loaded() state model.
proc gfxform::update_dirty {tok} {
  variable val; variable chk; variable loaded; variable chk0; variable ind
  if {![info exists ind($tok)] || ![winfo exists $ind($tok)]} return
  set dirty 0
  if {[info exists chk($tok)]} {
    if {[info exists chk0($tok)] && $chk($tok) != $chk0($tok)} { set dirty 1 }
  } elseif {[info exists val($tok)] && [info exists loaded($tok)]} {
    if {$val($tok) ne $loaded($tok)} { set dirty 1 }
  }
  if {$dirty} {
    $ind($tok) configure -text "●"
  } else {
    $ind($tok) configure -text " "
  }
}

# ---- "Apply to" scope for the pin body editor (doc/claude/specs/symbol_editor_apply_scope.md)
# Cadence-style scope selector: Only Current / All Selected / All. dir + show_pinname fan to
# the chosen set of pins (apply_pin_prop <scope> ...); the Name is per-pin identity, greyed
# when the set is >1 pin with DIFFERING names. Default Only Current (matches the instance
# editor); sticky across opens via ::gfxform_pin_scope. Pin editor only (D9): pinname / other
# graphical types keep the default (selected) routing.
proc gfxform::scope_label_for {v} {
  switch -- $v {
    selected { return {All Selected} }
    all      { return {All} }
    default  { return {Only Current} }
  }
}
proc gfxform::scope_value_for {lab} {
  switch -- $lab {
    {All Selected} { return selected }
    {All}          { return all }
    default        { return current }
  }
}
# Is the Name field editable under <scope>? Editable iff the in-scope pins' names are uniform
# (a single pin, or all already the same); greyed otherwise so a rename can't silently fan
# across differently-named pins (§4.2). The uniformity test is the same resolver an Apply
# uses. On any error default to editable.
proc gfxform::name_editable {scope} {
  if {[catch {xschem pin_scope_prop_uniform $scope name} u]} { return 1 }
  return $u
}
# Discard any pending edit in the Name field, restoring the value the form opened with.
# Called when the scope greys the Name entry so a name typed under a narrower (uniform)
# scope can't leak and fan across pins once the scope is widened (spec §4.2).
proc gfxform::revert_name {} {
  variable val; variable loaded
  if {[info exists loaded(name)]} { set val(name) $loaded(name) }
}
# Re-grey the Name entry for the current scope (called on open + on every scope change).
# When the scope makes Name non-editable, ALSO revert its value -- disabling the widget
# alone leaves a previously-typed value in gfxform::val(name), which collect would still fan.
proc gfxform::pin_scope_greying {} {
  variable type
  if {$type ne {pin}} return
  set editable [gfxform::name_editable $::gfxform_pin_scope]
  if {!$editable} { gfxform::revert_name }
  # widget restyle only when the dialog is up (winfo is absent under --nogui)
  if {[catch {winfo exists .dialog.appear.name.e} ex] || !$ex} return
  .dialog.appear.name.e configure -state [expr {$editable ? {normal} : {disabled}}]
}
# Outline the pins the current scope would touch, on the symbol canvas (the apply-set
# overlay, distinct from the selection outline). Same resolver as the apply, so
# outlined == applied. No-op for non-pin editors. (symbol_editor_apply_scope.md §4.4/SP3)
proc gfxform::update_pin_highlight {} {
  variable type
  if {$type ne {pin}} return
  if {[catch {winfo exists .dialog} ex] || !$ex} return ;# a deferred call may fire after close
  catch {xschem highlight_pin_scope $::gfxform_pin_scope}
  # WSLg does not flush the draw() above while the dialog is (re)mapping, so the overlay only
  # appeared after a later interaction. The overlay persists in the C scope_hi store, so a
  # deferred force_window_repaint (xschem resetwin from a timer = an event the WM flushes,
  # retrying until the canvas is viewable) re-strokes it. See wslg-dialog-open-repaint.
  catch {after 120 [list force_window_repaint [xschem get current_win_path] 0]}
}
proc gfxform::clear_pin_highlight {} {
  variable type
  if {$type ne {pin}} return   ;# only the pin editor sets the overlay
  catch {xschem highlight_pin_scope clear}
}
# Combobox change -> update the canonical scope var + re-grey + re-highlight the apply set.
proc gfxform::on_scope_change {} {
  variable scope_label
  set ::gfxform_pin_scope [gfxform::scope_value_for $scope_label]
  gfxform::pin_scope_greying
  gfxform::update_pin_highlight
}
# Commit <prop> to the pins. The pin editor passes its scope; pinname (a single retargeted
# pin) and other types keep the default (selected) routing.
proc gfxform::do_apply {prop} {
  variable type
  if {$type eq {pin}} {
    xschem apply_pin_prop $::gfxform_pin_scope $prop
  } else {
    xschem apply_pin_prop $prop
  }
}

# Apply the current form state to the selected pin(s) and redraw, WITHOUT closing the
# dialog -- the live "Apply" for the pin/pinname editors so a change (e.g. font) is visible
# at once (cadence_pin_name_text.md). xschem apply_pin_prop is a no-op (no undo) when
# nothing changed, so repeated Apply / Apply-then-OK does not spam the undo stack.
proc gfxform::apply {} {
  if {[xschem get readonly]} return
  catch {gfxform::do_apply [gfxform::collect]}
}

# Remember the dialog geometry per object type, so reopening the same editor restores
# its size+position (mirrors the instance form's ::slickprop_geometry). Keyed by type
# so a small wire form is not resized to a large pin form's remembered geometry.
proc gfxform::save_geom {} {
  variable type
  if {[winfo exists .dialog]} { catch {set ::gfxform_geom($type) [wm geometry .dialog]} }
}

# OK: for pin/pinname, apply HERE (same path as Apply) and tell C not to re-apply
# (rcode {}), so OK-after-Apply never double-commits. Other graphical types keep the
# legacy C round-trip (rcode {ok} -> C applies tctx::retval after tkwait).
proc gfxform::ok {} {
  variable type
  set ::tctx::retval [gfxform::collect]
  gfxform::save_geom
  if {$type eq {pin} || $type eq {pinname}} {
    if {![xschem get readonly]} { catch {gfxform::do_apply $::tctx::retval} }
    set ::tctx::rcode {}
  } else {
    set ::tctx::rcode {ok}
  }
  gfxform::clear_pin_highlight
  destroy .dialog
}

# The slick graphical-object property dialog (rect in L1). Reads/writes tctx::retval
# (the property string C passes in and applies to every selected same-type object);
# sets tctx::rcode ({ok}|{}) and returns it — same contract as text_line_legacy.
proc text_line_slick {txtlabel clear preserve_disabled type} {
  global wm_fix cadlayers
  set tctx::rcode {}
  if { [winfo exists .dialog] } return
  gfxform::init $tctx::retval $type
  slickprop::init_fonts ;# the 4 named fonts (slickPropLabel/Value/Header/Hint) shared with the instance form
  toplevel .dialog -class Dialog
  set title [expr {$type eq {pinname} ? {Pin Name Text} : [string totitle $type]}]
  wm title .dialog "Edit $title properties"
  wm transient .dialog [xschem get topwindow]
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]
  if { $wm_fix } { tkwait visibility .dialog }
  wm geometry .dialog "+$X+$Y" ;# position only, size to content (may be overridden below)

  # --- header bar: what is being edited (grey60 bold, xschem convention) --------
  # For a wire the header names its NET (the lab token) -- "#net3  —  wire" -- mirroring
  # the instance form's "R1  —  res"; other graphical types show the type title.
  set hdrtxt $title
  if {$type eq {wire}} {
    set net {}
    catch {set net [xschem get_tok $tctx::retval lab 2]}
    if {$net ne {}} { set hdrtxt "$net  —  wire" }
  }
  label .dialog.hdr -text "  $hdrtxt" -bg grey60 -anchor w -font slickPropHeader
  pack .dialog.hdr -side top -fill x

  # "Apply to" scope selector -- pin body editor only (symbol_editor_apply_scope.md D9).
  if {$type eq {pin}} {
    if {![info exists ::gfxform_pin_scope]} { set ::gfxform_pin_scope current } ;# sticky, default Only Current
    set gfxform::scope_label [gfxform::scope_label_for $::gfxform_pin_scope]
    frame .dialog.scope
    label .dialog.scope.l -text "Apply to:"
    if {[info tclversion] > 8.4} {
      ttk::combobox .dialog.scope.cb -state readonly -width 12 \
        -textvariable gfxform::scope_label -values {{Only Current} {All Selected} {All}}
      bind .dialog.scope.cb <<ComboboxSelected>> {gfxform::on_scope_change}
    } else {
      # Tcl 8.4 has no ttk::combobox: a plain entry, but still wire the change back to the
      # canonical scope var (a bare -textvariable would leave ::gfxform_pin_scope stale, so
      # Apply/OK would ignore the typed scope).
      entry .dialog.scope.cb -textvariable gfxform::scope_label -width 12
      bind .dialog.scope.cb <KeyRelease> {gfxform::on_scope_change}
      bind .dialog.scope.cb <FocusOut>   {gfxform::on_scope_change}
    }
    pack .dialog.scope.l .dialog.scope.cb -side left
    pack .dialog.scope -side top -fill x -padx 4 -pady 4
  }

  labelframe .dialog.appear -text "Appearance" -font slickPropLabel
  set ltk [expr {[info tclversion] > 8.4}]
  foreach row $gfxform::schema {
    if {[dict exists $row hide] && [dict get $row hide]} continue ;# hidden: preserved, no widget
    set tok [dict get $row tok]
    set lab [dict get $row label]
    set ro  [expr {[dict exists $row readonly] && [dict get $row readonly]}]
    set f .dialog.appear.$tok
    frame $f
    switch -- [dict get $row widget] {
      int - num - string {
        set ww [expr {[dict exists $row width] ? [dict get $row width] : \
                     ([dict get $row widget] eq {string} ? 24 : 6)}]
        # dot | right-aligned label | monospace value entry -- the instance form's row shape.
        label $f.i -width 2 -anchor center -text " " -font slickPropLabel -fg [slickprop::accent]
        label $f.l -text "$lab:" -width 12 -anchor e -font slickPropLabel
        if {$ro} {
          # read-only field (a wire's Net name): shown, not edited; no dirty dot.
          entry $f.e -textvariable gfxform::val($tok) -width $ww -font slickPropValue \
            -state readonly -relief flat
        } else {
          entry $f.e -textvariable gfxform::val($tok) -width $ww -font slickPropValue \
            -relief sunken -borderwidth 1
          set gfxform::ind($tok) $f.i
          bind $f.e <KeyRelease> [list gfxform::update_dirty $tok]
        }
        pack $f.i $f.l $f.e -side left
      }
      bool {
        label $f.i -width 2 -anchor center -text " " -font slickPropLabel -fg [slickprop::accent]
        checkbutton $f.ck -text "$lab" -variable gfxform::chk($tok) -font slickPropLabel \
          -command [list gfxform::update_dirty $tok]
        set gfxform::ind($tok) $f.i
        pack $f.i $f.ck -side left
      }
      enum {
        label $f.l -text "$lab:" -width 12 -anchor e -font slickPropLabel
        if {$ltk} {
          ttk::combobox $f.cb -state readonly -width 10 \
            -textvariable gfxform::fill_label -values [dict keys $gfxform::fillchoices]
          bind $f.cb <KeyPress> {combo_letter_cycle %W %A; break}
        } else {
          entry $f.cb -textvariable gfxform::fill_label -width 10 -font slickPropValue
        }
        pack $f.l $f.cb -side left
      }
      ellipse {
        checkbutton $f.ck -text "$lab" -variable gfxform::ell_on -font slickPropLabel
        label $f.sl -text "  Start:" -font slickPropLabel
        entry $f.se -textvariable gfxform::ell_start -width 5 -font slickPropValue
        label $f.el -text "End:" -font slickPropLabel
        entry $f.ee -textvariable gfxform::ell_end -width 5 -font slickPropValue
        pack $f.ck $f.sl $f.se $f.el $f.ee -side left
      }
    }
    pack $f -side top -anchor w -pady 1
  }
  pack .dialog.appear -side top -fill x -padx 4 -pady 4

  frame .dialog.other
  label .dialog.other.l -text "Other properties:" -font slickPropLabel
  entry .dialog.other.e -width 50 -font slickPropValue
  .dialog.other.e insert 0 [slickprop::schema_extra $gfxform::schema $tctx::retval]
  pack .dialog.other.l -side left
  pack .dialog.other.e -side left -fill x -expand yes
  pack .dialog.other -side top -fill x -padx 4 -pady 2

  frame .dialog.buttons
  button .dialog.buttons.ok -text OK -default active -font slickPropLabel -command gfxform::ok
  # Live Apply for the pin / pin-name-text editors: commit + redraw, keep the form open so
  # the effect (e.g. a font change) is visible without dismissing (cadence_pin_name_text.md).
  if {$type eq {pin} || $type eq {pinname}} {
    button .dialog.buttons.apply -text Apply -font slickPropLabel -command gfxform::apply
  }
  button .dialog.buttons.cancel -text Cancel -font slickPropLabel -command {
    set ::tctx::rcode {}
    gfxform::save_geom
    gfxform::clear_pin_highlight
    destroy .dialog
  }
  # route the WM close button through Cancel so the apply-set overlay is always cleared
  catch {wm protocol .dialog WM_DELETE_WINDOW {.dialog.buttons.cancel invoke}}
  if {[winfo exists .dialog.buttons.apply]} {
    pack .dialog.buttons.ok .dialog.buttons.apply .dialog.buttons.cancel -side left -fill x -expand yes
  } else {
    pack .dialog.buttons.ok .dialog.buttons.cancel -side left -fill x -expand yes
  }
  pack .dialog.buttons -side bottom -fill x
  # footer hint (grey50, small) mirroring the instance form; rewritten under read-only.
  label .dialog.hint -text "Enter: OK    Esc: Cancel" -font slickPropHint -fg grey50 -anchor center
  pack .dialog.hint -side bottom -fill x -pady {0 2}
  # No multi-line text box here, so Enter = OK from anywhere; Escape = Cancel.
  bind .dialog <Return>   {.dialog.buttons.ok invoke}
  bind .dialog <KP_Enter> {.dialog.buttons.ok invoke}
  bind .dialog <Escape>   {.dialog.buttons.cancel invoke}
  # Read-only view (issue 0051): a property VIEWER — disable OK + Apply, Enter == Esc (Cancel).
  if {[xschem get readonly]} {
    .dialog.buttons.ok configure -state disabled
    catch {.dialog.buttons.apply configure -state disabled}
    .dialog.hint configure -text "Read-only view — changes cannot be applied"
    bind .dialog <Return>   {.dialog.buttons.cancel invoke}
    bind .dialog <KP_Enter> {.dialog.buttons.cancel invoke}
    ro_view_mark .dialog
  }
  dialog_minsize_floor .dialog
  # restore this editor type's remembered geometry (size+pos), overriding the initial
  # pointer-relative position; first open falls back to that position + size-to-content.
  if {[info exists ::gfxform_geom($type)] && $::gfxform_geom($type) ne {}} {
    catch {wm geometry .dialog $::gfxform_geom($type)}
  }
  # Initial Name greying + apply-set overlay. update_pin_highlight sets the overlay and schedules
  # a deferred force_window_repaint so it is flushed once the dialog has mapped (a synchronous
  # draw before tkwait is not flushed under WSLg -> the outline used to appear only after the
  # first scope change; see wslg-dialog-open-repaint).
  if {$type eq {pin}} { gfxform::pin_scope_greying; gfxform::update_pin_highlight }
  tkwait window .dialog
  return $tctx::rcode
}

proc text_line {txtlabel clear {preserve_disabled disabled}} {
  # Slick Appearance panel only for a graphical object with a known schema; every
  # other caller (global netlist props, header text, types without a schema yet)
  # keeps the legacy raw-token editor.
  if {$preserve_disabled eq {normal}} {
    set t [gfxform::selected_type]
    set ::gfxform_via_name 0  ;# consume the pin/pinname marker: it applies to this one dialog
    if {$t ne {} && [llength [slickprop::gfx_schema $t]] > 0} {
      return [text_line_slick $txtlabel $clear $preserve_disabled $t]
    }
  }
  return [text_line_legacy $txtlabel $clear $preserve_disabled]
}

# Add-pin dialog (symbol editor): choose Name + Direction like the Create Instance form
# (one name/value pair per row), then place the pin interactively. The chosen values are
# handed to C via ::pin_new_name / ::pin_new_dir; `xschem add_symbol_pin -place` reads
# them and arms the cursor placement (routes through create_pin so the pin owns its name).
# Type a letter in a readonly combobox -> advance to the NEXT value whose first char
# matches (case-insensitive), wrapping. Readonly ttk::comboboxes don't cycle by default.
proc combo_letter_cycle {w ch} {
  if {[string length $ch] != 1} return
  set vals [$w cget -values]
  set n [llength $vals]
  if {$n == 0} return
  set start [lsearch -exact $vals [$w get]]
  for {set k 1} {$k <= $n} {incr k} {
    set v [lindex $vals [expr {($start + $k) % $n}]]
    if {[string equal -nocase [string index $v 0] $ch]} {
      $w set $v
      event generate $w <<ComboboxSelected>>
      return
    }
  }
}

# addpin -- the Cadence-style "Add Pin" form (doc/claude/specs/schematic_add_pin.md,
# cadence_pin_name_text.md item #3). MODELESS, VIEW-AWARE: in a SYMBOL view it places symbol
# pins (`xschem add_symbol_pin -place` -> PINLAYER rects); in a SCHEMATIC view it places
# ipin/opin/iopin INSTANCES (`xschem add_sch_pin -place`). The verb is chosen by place_verb.
#
# The Pin Name field takes ONE OR MORE names separated by spaces: they form a QUEUE. A cursor
# PREVIEW of the current name follows the mouse; a canvas click drops it and the NEXT queued
# name auto-arms. When the last name is placed, placement STOPS but the form stays open (type
# more names, or Esc/Close to dismiss). Ctrl+MMB (edit.cycle_pin_type) cycles the direction/type
# of the pin being placed and re-arms the current name. There is NO "Place" button.
#
# Both C `-place` verbs self-manage undo across the per-keystroke re-arms (push ONE baseline at
# the first arm, drop the previous preview undo-free); the drop keeps the baseline;
# abort_operation tears down an undropped preview undo-free.
namespace eval addpin {
  variable name {}
  variable dir  inout
  # a preview is armed; after each drop it advances the queue (or stops if drained).
  variable armed          0
  variable hook_installed 0
  # last {name dir} actually armed -- lets arm() skip a redundant rebuild when a keystroke
  # (arrows, Shift/Ctrl/Tab, ...) did not change the pin, avoiding canvas flicker.
  variable last           {}
  # multi-name queue: pending = names not yet placed this pass; current = head (the armed one).
  variable pending        {}
  variable current        {}
  # issue 0122 E1: `xschem get sympin_drops_pin` snapshot taken when the current preview is armed.
  # after_drop only advances/drains if the count actually rose (a real commit) -- so an external
  # gesture that abandoned the preview cannot make a stray click consume an un-placed name.
  # issue 0246: it is the PIN part of the witness, not the shared total, so a drop committed by
  # the Add-Wire-Label form leaves it equal and this form pauses instead of draining.
  variable drop_snap      0
}

proc addpin::status {msg} { catch {.addpin.status configure -text $msg} }

# START_SYMPIN (xschem.h) = 16384: an Add-Pin preview is attached to the cursor.
proc addpin::placing {} { return [expr {[xschem get ui_state] & 16384}] }
# issue 0246: MY committed drops. The C splits the one commit-funnel count by owner
# (wirelabel_preview at the bump, callback.c), which is the only place that fact is still live --
# it is already cleared by the time after_drop runs. This replaces `::sympin_place`, a bare global
# that was written after a `-place` that may have armed nothing, never cleared, and read ABOVE the
# E1 compare, so a stale value silently suppressed the pause.
proc addpin::drops {} { return [xschem get sympin_drops_pin] }
proc addpin::abort_if_placing {} { if {[addpin::placing]} { catch {xschem abort_operation} } }

# map the human Direction label to the stored dir token (in/out/inout)
proc addpin::dirtok {} {
  variable dir
  set map {input in output out inout inout}
  return [expr {[dict exists $map $dir] ? [dict get $map $dir] : {inout}}]
}

# ---- pure helpers (no Tk; headless-testable, see tests/headless/test_sch_add_pin.tcl) ----
# Split a Pin Name entry into a list of names on any run of whitespace (trims ends).
proc addpin::names_from {s} { return [regexp -all -inline {\S+} $s] }

# Cycle the Direction label input -> output -> inout -> input (Ctrl+MMB, Direction combobox).
proc addpin::next_dir {d} {
  set order {input output inout}
  set i [lsearch -exact $order $d]
  if {$i < 0} { return input }
  return [lindex $order [expr {($i + 1) % 3}]]
}

# The C -place verb for the CURRENT view: schematic -> add_sch_pin (ipin/opin/iopin instances);
# symbol (.sym) -> add_symbol_pin (PINLAYER pin rects). Ask the C `editing_symbol_view()` truth
# (real loaded path), NOT a `*.sym` match on current_name: a library-manager symbol displays as
# the extension-less "lib/cell" reference, so a name match wrongly picks add_sch_pin -- a no-op in
# a symbol view -> the Add-Pin preview never arms and nothing is placed (was: existing / made
# symbols dead while untitled.sym worked).
proc addpin::place_verb {} {
  return [expr {[xschem get editing_symbol_view] ? "add_symbol_pin" : "add_sch_pin"}]
}

# Re-arm the next pin after each canvas drop, so placement continues until Esc. Appended
# (+) to the canvas ButtonRelease so it runs AFTER xschem handled the drop; a no-op unless
# a preview is armed and a drop just completed (mirror of ciform::after_drop).
proc addpin::install_drop_hook {} {
  variable hook_installed
  if {$hook_installed} return
  if {![winfo exists .drw]} return
  bind .drw <ButtonRelease> {+addpin::after_drop %b}
  set hook_installed 1
}
proc addpin::after_drop {b} {
  variable armed; variable pending; variable current; variable name; variable drop_snap
  if {$b != 1} return             ;# only a LEFT-click drops (Ctrl+MMB must not count)
  if {!$armed} return
  if {![winfo exists .addpin]} { set armed 0; return }
  if {[addpin::placing]} return   ;# preview still attached -> no drop happened
  # issue 0122 E1: require a REAL PIN commit. If MY part of the drop count did not rise, this
  # ButtonRelease is not our pin drop. Two ways that happens, and both end here (issue 0246):
  #  - an unrelated canvas gesture (wire/move) abandoned the preview (placing cleared, armed ours);
  #  - the Add-Wire-Label form is ALSO open and IT armed the preview that just committed
  #    (add_wire_label.md #8, cross-form drop cross-talk) -- its commit moves the LABEL part only.
  # Either way do not consume a name: disarm and tell the user placement paused (E1-F2) -- editing
  # the name or reopening re-arms. Saying so is the point: the sibling's `-place` already tore this
  # form's preview down, so staying armed and silent was a lie about the gesture (0244/0267/0270).
  if {[addpin::drops] == $drop_snap} {
    set armed 0
    addpin::status "placement paused (another action took over) -- edit the name or reopen to resume"
    return
  }
  # a drop completed -> advance the queue to the next typed name
  set pending [lrange $pending 1 end]
  set current [lindex $pending 0]
  # Consume the just-placed name from the Pin Name entry so the field always shows what is still
  # queued (e.g. "IN OUT VDD" -> "OUT VDD" after dropping IN). Setting the textvariable does not
  # fire the entry's KeyRelease, so this does NOT re-trigger start_pass / rebuild the queue.
  set name [join $pending " "]
  if {[string trim $current] ne {}} {
    addpin::arm                   ;# arm the next queued name
  } else {
    set armed 0                   ;# all typed names placed -> stop; form stays open (D2)
    addpin::status "all pins placed -- type more names, or Esc/Close to finish"
  }
}

# Recompute the queue from the Name entry and arm its head. Editing the Name field RESTARTS
# the pass (fresh queue); called on every keystroke in the Name entry.
proc addpin::start_pass {} {
  variable name; variable pending; variable current
  set pending [addpin::names_from $name]
  set current [lindex $pending 0]
  addpin::arm
}

# (Re)arm the cursor preview from the CURRENT queued name + Direction. Empty -> no preview
# (nothing to place yet), aborting any attached one. `-place` re-issues are undo-safe (see the
# C side), so calling this on every keystroke / dir change / Ctrl+MMB cycle is fine. The verb is
# view-aware (add_sch_pin in a schematic, add_symbol_pin in a symbol view).
proc addpin::arm {} {
  variable current; variable armed; variable last; variable pending
  if {![winfo exists .addpin]} { set armed 0; return }
  if {[string trim $current] eq {}} {
    set armed 0; set last {}
    addpin::abort_if_placing
    addpin::status "type a Pin Name (space-separated for several), then move onto the canvas"
    return
  }
  set d [addpin::dirtok]
  # nothing changed AND a preview is still attached -> don't rebuild it (a non-editing key
  # fired KeyRelease).
  if {[list $current $d] eq $last && [addpin::placing]} return
  set last [list $current $d]
  set ::pin_new_name $current
  set ::pin_new_dir  $d
  xschem [addpin::place_verb] -place ;# self-aborts the previous preview (no undo) and re-arms
  set armed 1
  variable drop_snap
  set drop_snap [addpin::drops]  ;# issue 0122 E1 / 0246: PIN witness baseline for THIS preview
  set nleft [llength $pending]
  set more [expr {$nleft > 1 ? " (+[expr {$nleft-1}] queued)" : {}}]
  addpin::status "placing '$current' ($d)$more -- click to place; Ctrl+MMB cycles type; Esc finishes"
}

# Name entry edited -> rebuild the queue. Direction combobox picked -> re-arm current with new dir.
proc addpin::on_name_change {} { addpin::start_pass }
proc addpin::on_dir_change  {} { addpin::arm }

# Ctrl+MMB while placing: advance the direction/type and re-arm the CURRENT name so the user
# can place differently-typed pins from one queue without touching the Direction combobox.
proc addpin::cycle_type {} {
  variable dir; variable current
  if {[info commands winfo] ne {} && [winfo exists .addpin] && [addpin::placing]} {
    if {[string trim $current] eq {}} return
    set dir [addpin::next_dir $dir]    ;# the Direction combobox updates via -textvariable
    addpin::arm                        ;# re-arm current name with the new direction/type
    return
  }
  # placed-pin fallback (doc/claude/specs/pin_type_editing.md): Ctrl+MMB cycles the type
  # of the selected pin(s) in EITHER view (set_pin_type is view-aware); with no pin in
  # the selection, click-select whatever is under the pointer and retry. Selection is
  # left where it lands (click-acts-on-object), so a miss on empty canvas deselects.
  if {[catch {xschem set_pin_type -cycle} n] || $n == 0} {
    catch {
      xschem unselect_all
      xschem select_at [xschem get mousex_snap] [xschem get mousey_snap]
      xschem set_pin_type -cycle
    }
  }
}

# issue 0122 E2 / 0245: THREE modeless placement forms (.addpin, .addlabel, .ciform) share the
# single `.drw <Key-Escape>` slot. canvas_esc_release is the one owner-handoff: the dying form
# names itself and the slot goes to the first surviving sibling, or is cleared if there is none.
# `self` is excluded EXPLICITLY rather than trusted to `winfo exists`, because this runs from a
# <Destroy> handler where the dying toplevel can still answer yes. It replaces three pairwise
# release procs (and create_instance.tcl's blanket unbind, which named nothing and stranded a
# still-open sibling -- issue 0245 K5, the live 0122-E2 clobber).
proc canvas_esc_release {self} {
  if {[info commands winfo] eq {}} return          ;# no Tk (headless): nothing to hand over
  foreach {w grab} {.addlabel addlabel::grab_esc .addpin addpin::grab_esc .ciform ciform::grab_esc} {
    if {$w eq $self} continue
    # only the SUCCESSFUL handover ends the walk: if the sibling's grab proc errored the slot
    # still holds the dying form's script, so fall through and clear it rather than leave it.
    if {[winfo exists $w] && ![catch {$grab}]} return
  }
  catch {bind .drw <Key-Escape> {}}
}

# grab_esc points that slot at THIS form -- called on open/raise so the form the user just focused
# owns canvas-Esc. The script is TOTAL (issue 0245): form alive -> the form's canvas_escape, form
# gone -> straight to the C Escape terminal. The else arm matters because a grab can outlive its
# form -- clone_canvas_bindings copies a live grab onto every newly created canvas and release_esc
# only ever unbinds `.drw` (0122-F3) -- and a stale grab with an empty else swallows Escape forever.
# SCOPE (0122-F3): like the whole form mechanism (the `.drw <ButtonRelease>` drop hook in
# install_drop_hook, and the sibling ciform), this targets the MAIN window canvas `.drw` only --
# not a detached window / non-first tab (`.xN.drw`). Pre-existing single-canvas assumption.
proc addpin::grab_esc {} {
  bind .drw <Key-Escape> {if {[winfo exists .addpin]} {addpin::canvas_escape} else {xschem escape}; break}
}
proc addpin::release_esc {} { canvas_esc_release .addpin }

# Esc / Close: end placement and dismiss the form.
proc addpin::escape {} {
  variable armed
  set armed 0
  addpin::abort_if_placing
  catch {destroy .addpin}
}
# The CANVAS Escape (issue 0245). Everything ::escape does, and THEN the C Escape terminal that
# the seized `.drw <Key-Escape>` slot would otherwise swallow whole: with the form idle,
# abort_if_placing is a no-op (it is gated on START_SYMPIN), so a canvas Escape used to close the
# form and abort NOTHING -- measured under xvfb, an armed `xschem wire` survived it byte-identical
# and the next canvas click began an unrequested wire draw.
# Deliberately NOT folded into ::escape: that is also the Close BUTTON's -command and the
# form-focused <Key-Escape>, and with focus in the form neither ever reached callback.c. Neither
# may gain the terminal -- clicking Close must not stop a running simulation (tclstop) or abort an
# unrelated armed gesture. See tests/headless/test_sch_add_pin.tcl row P3.
proc addpin::canvas_escape {} {
  addpin::escape
  catch {xschem escape}
}
# Form destroyed by any means: abort an armed preview and hand canvas-Esc back to the sibling form.
# Also wipe the Pin Name so a NEW invocation opens blank (never retains the previous names).
proc addpin::on_destroy {} {
  variable armed; variable last; variable pending; variable current; variable name
  set armed 0; set last {}; set pending {}; set current {}; set name {}
  catch {addpin::release_esc}
  addpin::abort_if_placing
}

# ---------------------------------------------------------------------------
# schpin -- Edit Properties form for a schematic PORT instance (ipin/opin/iopin).
# doc/claude/specs/pin_type_editing.md item 3: `q` on a pin instance opens THIS
# form (routed from slickprop::edit_form) instead of the generic instance form,
# mirroring the symbol editor's pin panel: Name (the lab= token) + Direction
# combobox. Modeless like the slick form (M2). Apply: lab via `xschem setprop
# instance`, direction via `xschem set_pin_type <dir> <inst>` (each its own undo
# slot, v1 accepted). Sets tctx::applied for the C caller's contract.
# ---------------------------------------------------------------------------
namespace eval schpin {
  variable inst {}   ;# instance name= captured at open (stable across applies)
  variable name {}   ;# form Name field (the lab= token)
  variable dir  {}   ;# form Direction label (input/output/inout)
  variable name0 {}  ;# values at open / last apply, for change detection
  variable dir0 {}
}

# symbol basename -> Direction label, and label -> set_pin_type token
proc schpin::dir_of_sym {sym} {
  # accept both 'ipin.sym' and the library-manager 'ipin' (lib/cell, no .sym) forms
  switch -- [file rootname [file tail $sym]] {
    ipin  { return input }
    opin  { return output }
    default   { return inout }
  }
}
proc schpin::dirtok {lbl} {
  set map {input in output out inout inout}
  return [expr {[dict exists $map $lbl] ? [dict get $map $lbl] : {inout}}]
}

proc schpin::apply {} {
  variable inst; variable name; variable dir; variable name0; variable dir0
  if {$inst eq {}} return
  set changed 0
  if {$name ne $name0 && [string trim $name] ne {}} {
    xschem setprop instance $inst lab [string trim $name]
    set name0 $name
    set changed 1
  }
  if {$dir ne $dir0} {
    xschem set_pin_type [schpin::dirtok $dir] $inst
    set dir0 $dir
    set changed 1
  }
  if {$changed} {
    set ::tctx::applied 1
    catch {xschem redraw}
  }
}

proc schpin::edit_form {} {
  variable inst; variable name; variable dir; variable name0; variable dir0
  global symbol
  set ::tctx::rcode {}
  if {[winfo exists .dialog]} { return {} }
  catch {slickprop::init_fonts}
  set inst  [xschem get_tok $::tctx::retval name 2]
  set name  [xschem get_tok $::tctx::retval lab 2]
  set dir   [schpin::dir_of_sym $symbol]
  set name0 $name; set dir0 $dir
  toplevel .dialog -class Dialog
  wm title .dialog {Edit Pin}
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]
  wm geometry .dialog "+$X+$Y"
  # header bar: slick convention (grey60 bold), like the symbol editor pin panel
  set hdr "$inst  —  [file tail $symbol]"
  if {[catch {label .dialog.hdr -text "  $hdr" -bg grey60 -anchor w -font slickPropHeader}]} {
    label .dialog.hdr -text "  $hdr" -bg grey60 -anchor w
  }
  pack .dialog.hdr -side top -fill x
  frame .dialog.f
  grid [label .dialog.f.ln -text {Pin Name:} -anchor w] -row 0 -column 0 -sticky w -padx 4 -pady 4
  grid [entry .dialog.f.en -textvariable schpin::name -width 24] -row 0 -column 1 -sticky we -padx 4
  grid [label .dialog.f.ld -text {Direction:} -anchor w] -row 1 -column 0 -sticky w -padx 4 -pady 4
  grid [ttk::combobox .dialog.f.cd -textvariable schpin::dir -state readonly \
        -values {input output inout} -width 10] -row 1 -column 1 -sticky w -padx 4
  bind .dialog.f.cd <Key> {combo_letter_cycle %W %A}
  grid columnconfigure .dialog.f 1 -weight 1
  pack .dialog.f -side top -fill x
  frame .dialog.b
  button .dialog.b.ok     -text OK     -command {schpin::apply; destroy .dialog}
  button .dialog.b.apply  -text Apply  -command {schpin::apply}
  button .dialog.b.cancel -text Cancel -command {destroy .dialog}
  pack .dialog.b.ok .dialog.b.apply .dialog.b.cancel -side left -expand 1 -fill x
  pack .dialog.b -side bottom -fill x -pady 3
  bind .dialog <Return> {schpin::apply; destroy .dialog}
  bind .dialog <Escape> {destroy .dialog}
  # read-only sheet: a viewer, as the instance form (slickprop::edit_form)
  if {[xschem get readonly]} {
    wm title .dialog {Pin (read-only)}
    .dialog.b.ok    configure -state disabled
    .dialog.b.apply configure -state disabled
    bind .dialog <Return> {destroy .dialog}
    ro_view_mark .dialog
  }
  raise .dialog
  focus .dialog.f.en
  return {}
}

proc addpin::open {} {
  if {[xschem get readonly]} { readonly_notice; return }
  set w .addpin
  addpin::install_drop_hook
  if {[winfo exists $w]} {
    raise_activate_toplevel $w
    focus $w.f.ename
    addpin::grab_esc            ;# 0122 E2: re-focused form re-claims the shared canvas-Esc slot
    addpin::start_pass
    return
  }
  catch {slickprop::init_fonts}   ;# reuse the slick property-form fonts for the look
  toplevel $w
  wm title $w "Add Pin"
  ttk::frame $w.f -padding 8
  pack $w.f -side top -fill both -expand 1
  ttk::label $w.f.lname -text "Pin Name" -anchor w
  ttk::entry $w.f.ename -textvariable addpin::name -width 28
  ttk::label $w.f.ldir  -text "Direction" -anchor w
  ttk::combobox $w.f.edir -textvariable addpin::dir -state readonly \
     -values {input output inout} -width 26
  bind $w.f.edir <KeyPress> {combo_letter_cycle %W %A; break}
  catch {$w.f.lname configure -font slickPropLabel}
  catch {$w.f.ename configure -font slickPropValue}
  catch {$w.f.ldir  configure -font slickPropLabel}
  grid $w.f.lname -row 0 -column 0 -sticky w  -padx {0 10} -pady 3
  grid $w.f.ename -row 0 -column 1 -sticky we -pady 3
  grid $w.f.ldir  -row 1 -column 0 -sticky w  -padx {0 10} -pady 3
  grid $w.f.edir  -row 1 -column 1 -sticky we -pady 3
  grid columnconfigure $w.f 1 -weight 1

  ttk::label $w.status -anchor w -relief sunken -padding {4 2} \
    -text "type Pin Name(s) (space-separated), then move onto the canvas; Ctrl+MMB cycles type; Esc finishes"
  pack $w.status -side bottom -fill x

  ttk::frame $w.b
  ttk::button $w.b.close -text "Close" -command addpin::escape
  pack $w.b.close -side right -padx 4 -pady 4
  pack $w.b -side bottom -fill x

  # editing the name rebuilds the queue; picking a direction re-arms the current name
  bind $w.f.ename <KeyRelease>         {+addpin::on_name_change}
  bind $w.f.edir  <<ComboboxSelected>> {+addpin::on_dir_change}
  # Esc ends placement AND dismisses the form -- at any time, whether or not a preview is
  # armed. Focus lands on the canvas after each drop, so Esc there must also close the form
  # (mirror of the Add-Wire-Label form); dismiss whenever the form exists. `break` pre-empts
  # the generic <KeyPress> -> C dispatcher so the same key does not also fire a canvas verb.
  # grab_esc claims the shared canvas-Esc slot (0122 E2); on_destroy hands it back to the sibling.
  # BOTH Escape routes end at the C terminal (issue 0245). The form-focused one matters as much as
  # the canvas one: Tk routes a key to `[focus]`, and open() below ends with `focus $w.f.ename`, so
  # from the moment the form appears until the user next clicks the canvas THIS binding is the one
  # that fires -- not the `.drw` slot. Measured under xvfb: `xschem wire` (ui 65536, ui2 1) then
  # addpin::open then Escape left both words byte-identical until this line forwarded too.
  # The Close BUTTON keeps plain ::escape -- a mouse click on Close is not the Escape key.
  addpin::grab_esc
  bind $w   <Key-Escape> {addpin::canvas_escape}
  bind $w   <Destroy>    {if {{%W} eq {.addpin}} {addpin::on_destroy}}

  raise_activate_toplevel $w
  focus $w.f.ename
  addpin::start_pass   ;# a reopened singleton may already hold name(s) -> build the queue + arm
}

# addlabel -- the Cadence-style "Add Wire Label" form (doc/claude/specs/add_wire_label.md), a
# close sibling of addpin::. MODELESS: the Label Name field takes one or more names (a QUEUE); a
# cursor PREVIEW of the current name (a lab_pin.sym net-label INSTANCE) follows the mouse; a
# canvas click DROPS it -- but only where its pin lands on copper (a wire or an instance pin),
# else the drop is refused and the preview stays attached (no stray net-labels). "Split bus"
# expands bus ranges (B[2:0] -> B[2] B[1] B[0]); "Place multiple labels at once" is reserved
# (inert) for later.
#
# ⚠ A COMMA HERE ALWAYS SEPARATES LABELS -- nothing in this form changes that (user's ruling,
# 2026-09-30, issue 1625): "When commas are used in the create form, that's multiple labels, not a
# bus. So the user can only specify bits of a bus using the property edit form." Issue 1623 briefly
# put a "Vertically justified" checkbox here that collapsed the typed comma list into ONE stacked
# label; it is gone, because every label this form makes is a single token and a single token has
# nothing to stack. The stacking itself is unchanged and general -- a DISPLAY transform applied by
# sym_text_vstack() (src/draw.c) to any instance carrying `vjust=1` with a comma-containing lab=,
# never to the stored string, because expandlabel() eats a newline as whitespace and concatenates
# the tokens into wrong bus-bit names. The flag is now set per instance on the Edit Properties
# form: slickprop::inst_schema (src/property_form.tcl).
# Placement is driven by `xschem add_wire_label
# -place` (arms) + the shared C drop gate (wire_label_try_commit); this form only manages the
# name queue and re-arms after each committed drop.
namespace eval addlabel {
  variable name           {}
  variable split_bus      0   ;# Split bus unchecked by default (user request)
  variable place_multiple 0   ;# reserved (inert)
  variable armed          0
  variable hook_installed 0
  variable last           {}
  variable pending        {}
  variable current        {}
  # issue 0122 E1 / 0246: the LABEL part of the committed-drop witness, snapshotted at the arm.
  # Not the shared total: a drop committed by the Add-Pin form must leave it equal, so this form
  # pauses instead of draining a name it never placed.
  variable drop_snap      0
}

proc addlabel::status {msg} { catch {.addlabel.status configure -style TLabel -text $msg} }
# Placement-time syntax error: red status line, keep the bad name so the user can fix it in place.
proc addlabel::status_error {msg} { catch {.addlabel.status configure -style AddLabelErr.TLabel -text $msg} }

# START_SYMPIN (xschem.h) = 16384: a preview is attached to the cursor.
proc addlabel::placing {} { return [expr {[xschem get ui_state] & 16384}] }
proc addlabel::abort_if_placing {} { if {[addlabel::placing]} { catch {xschem abort_operation} } }
# issue 0246: MY committed drops -- the LABEL half of the split C witness (see addpin::drops).
proc addlabel::drops {} { return [xschem get sympin_drops_label] }

# ---- pure helper (no Tk; headless-testable, see tests/headless/test_add_wire_label.tcl) ----
# Split a Label Name entry into placement names. Tokens separate on any run of whitespace and/or
# commas; each token's angle brackets normalise to square (B<2:0> -> B[2:0]). When split_bus is
# true a bit RANGE token (base[hi:lo]) expands to one name per bit, walking hi->lo (or lo->hi for
# an ascending range); non-range tokens and the split_bus=false case pass through verbatim (so a
# vector like B[2:0] stays a single label).
proc addlabel::expand_names {s split_bus} {
  set out {}
  foreach tok [regexp -all -inline {[^,\s]+} $s] {
    set tok [string map {< \[ > \]} $tok]
    if {$split_bus && [regexp {^(.+)\[\s*(\d+)\s*:\s*(\d+)\s*\]$} $tok -> base hi lo]} {
      # Force DECIMAL parsing: Tcl treats a leading-zero integer as OCTAL, so `08`/`09` would
      # throw and `010` would mis-expand (silent netlist corruption). scan %d fixes both.
      scan $hi %d hi; scan $lo %d lo
      if {abs($hi - $lo) + 1 > 4096} {
        # pathological width (typo/paste like A[20000000:0]): do NOT build a multi-million
        # element list on this keystroke -- keep the token as a single vector label.
        lappend out $tok
      } elseif {$hi >= $lo} {
        for {set i $hi} {$i >= $lo} {incr i -1} { lappend out "${base}\[$i\]" }
      } else {
        for {set i $hi} {$i <= $lo} {incr i}    { lappend out "${base}\[$i\]" }
      }
    } else {
      lappend out $tok
    }
  }
  return $out
}

# issue 1623 -- the DISPLAY tokeniser for "Vertically justified". Split a Label Name entry into
# the LINES one stacked label draws: one token per run of commas and/or whitespace, angle brackets
# normalised to square (the only spelling xschem treats as a bus range -- `<3:0>` is an ordinary
# identifier to parselabel.l and netlists silently wrong, issue 1624). Runs of separators collapse
# and empty tokens are dropped, because an empty token would draw a BLANK line and the feature
# forbids one.
#
# A SIBLING of expand_names, not a flag on it, and deliberately so: the two have the same
# separators today but opposite contracts. expand_names answers "how many SEPARATE labels does
# this entry place" (a QUEUE -- pinned by the 14 rows in section A of
# tests/headless/test_add_wire_label.tcl) and this one answers "how many LINES does ONE label
# draw". It also never expands a bus range: with the flag on, `busname<3:0>` must render exactly
# as it does with the flag off, which is the user's own acceptance test for this feature.
#
# ⚠ Whitespace separates here as well as a comma, and that is not cosmetic: a space that reached
# lab= would make get_tok_value TRUNCATE the label at it, because SPACE(c) in src/token.c counts
# ' ' and '\t'.
#
# ⚠ ITS CALLER CHANGED AT ISSUE 1625. It was written for a create-form pass that joined these
# tokens back into one lab=; that pass is gone (a comma on that form always separates labels), so
# nothing here builds a lab= any more. What it IS, and the only thing it is: the Tcl-side statement
# of the display-line contract sym_text_vstack() (src/draw.c) implements in C. Rows V1-V5 pin the
# contract; V12b pins the C side's matching collapse.
# ⚠ AND IT IS NOT REACHED FROM THE PRODUCT AT ALL -- only from those rows. A first draft of this
# very comment claimed it "remains reached as the per-token splitter inside addlabel::name_ok's
# comma-list arm -- the validator a comma-containing lab= must pass". That is FALSE, and an
# adversarial verifier measured it rather than read it: name_ok's only production caller is
# addlabel::arm, start_pass -> expand_names has already stripped every comma by then (instrumented,
# `any_arg_with_comma = 0`), and property_form.tcl never routes a lab= through name_ok at all
# (`grep -c 'addlabel\|name_ok' src/property_form.tcl` = 0). So name_ok's comma-list arm is dead
# from the product's side and validates nothing. Recorded rather than deleted because CLAUDE.md's
# rule is to check a cross-reference instead of trusting it, and this comment was itself the
# counterexample -- the same shape as the /* select all */ comment that misled issue 1617.
proc addlabel::split_display_tokens {s} {
  set out {}
  foreach tok [regexp -all -inline {[^,\s]+} $s] {
    lappend out [string map {< \[ > \]} $tok]
  }
  return $out
}

# Placement-time name validity (doc/claude/specs/add_wire_label.md "Name parsing"). The form ACCEPTS
# any text at entry so paste-from-elsewhere is never fought; a name is validated only when it is
# about to be placed (armed). Valid = a non-empty base of non-bracket chars, optionally followed by
# ONE bus suffix `[i]` or `[hi:lo]` (digits, single colon). Angle brackets normalise to square first,
# so `B<2:0>` is valid; `B{2:0]`, `C[2;0]`, `B[2:0` (unclosed) and a bare `[2:0]` are rejected.
# issue 1623: a COMMA LIST is valid iff every one of its tokens is -- the regexp below permits at
# most ONE bracketed suffix and nothing after it, so without this arm the user's own example
# (bg_trim<3:0>,en_fast,iref_trim<2:0>) took the status_error path. ONE definition of a valid name,
# applied per token: not a second, looser regexp.
# ⚠ NOTHING REACHES THIS ARM ANY MORE (issue 1625), and the first version of this comment got that
# wrong in a way worth keeping as a warning. A comma on the create form always separates labels, so
# addlabel::arm -- name_ok's ONLY production caller -- can only ever hand it a single token;
# start_pass -> expand_names has stripped every comma before this point. The comment used to claim
# the arm "is the validator a comma-containing lab= must pass, and that spelling is now made on the
# Edit Properties form". The second half is false: property_form.tcl never routes a lab= through
# name_ok (`grep -c 'addlabel\|name_ok' src/property_form.tcl` = 0), so the Edit Properties route
# does NOT come through here and a comma-containing lab= is validated by nothing.
# The arm is kept deliberately anyway -- it is the grammar's statement that a comma list is legal and
# is checked per token rather than by a looser second regexp -- but it is reached only by rows V6-V10,
# not by the product. An adversarial verifier measured this; the comment had been believed twice.
proc addlabel::name_ok {n} {
  if {[string first , $n] >= 0} {
    set toks [addlabel::split_display_tokens $n]
    if {![llength $toks]} { return 0 }
    foreach t $toks { if {![addlabel::name_ok1 $t]} { return 0 } }
    return 1
  }
  return [addlabel::name_ok1 $n]
}
proc addlabel::name_ok1 {n} {
  # '#' is reserved for the engine's auto-named nets (get_unnamed_node mints "#net<N>";
  # issue 0156). A user-typed '#' name collides with that private namespace -- fly-lines
  # rule A6 hides it, the fluid-editing guards read it as regenerable, and the netlister
  # strips the '#', so it can alias a different net. Refuse it at the point of entry;
  # existing files keep loading (thousands of committed lab=#netN records depend on that).
  if {[string index $n 0] eq "#"} { return 0 }
  set n [string map {< \[ > \]} $n]
  return [regexp {^[^][{}<>;:]+(\[[0-9]+(:[0-9]+)?\])?$} $n]
}

# Re-arm the next label after each committed canvas drop (mirror of addpin::after_drop). A no-op
# unless a preview is armed and a drop just COMMITTED (a refused drop leaves the preview attached,
# so placing==1 and we do not advance).
proc addlabel::install_drop_hook {} {
  variable hook_installed
  if {$hook_installed} return
  if {![winfo exists .drw]} return
  bind .drw <ButtonRelease> {+addlabel::after_drop %b}
  set hook_installed 1
}
proc addlabel::after_drop {b} {
  variable armed; variable pending; variable current; variable name; variable drop_snap
  if {$b != 1} return
  if {!$armed} return
  if {![winfo exists .addlabel]} { set armed 0; return }
  if {[addlabel::placing]} return   ;# preview still attached (not committed, or refused) -> wait
  # issue 0122 E1 / 0246: require a REAL LABEL commit -- a stray ButtonRelease after an external
  # gesture abandoned the preview, or after the ALSO-open Add-Pin form's own drop committed
  # (add_wire_label.md #8, cross-form drop cross-talk: a pin commit moves the PIN part only), must
  # not consume a queued label (see addpin::after_drop). Disarm and tell the user placement paused
  # (E1-F2); editing the name or reopening re-arms.
  if {[addlabel::drops] == $drop_snap} {
    set armed 0
    addlabel::status "placement paused (another action took over) -- edit the name or reopen to resume"
    return
  }
  set pending [lrange $pending 1 end]
  set current [lindex $pending 0]
  # Consume the just-placed name from the Label Name entry so the field always shows what is still
  # queued (e.g. "A B[2:0]" -> "B[2:0]" after dropping A). Setting the textvariable does not fire
  # the entry's KeyRelease, so this does NOT re-trigger start_pass / rebuild the queue.
  set name [join $pending " "]
  if {[string trim $current] ne {}} {
    addlabel::arm
  } else {
    set armed 0
    addlabel::status "all labels placed -- type more names, or Esc/Close to finish"
  }
}

# Recompute the queue from the Label Name entry + Split bus, and arm its head. Editing either
# RESTARTS the pass (fresh queue).
proc addlabel::start_pass {} {
  variable name; variable split_bus; variable pending; variable current
  # ⚠ UNCONDITIONAL, and that is a ruling (user, 2026-09-30, issue 1625): "When commas are used
  # in the create form, that's multiple labels, not a bus. So the user can only specify bits of a
  # bus using the property edit form." Issue 1623 briefly branched here on a "Vertically
  # justified" checkbox, which collapsed the typed comma list into ONE label; that box is gone
  # and this proc reads no flag at all. Bits of a bus are spelled on the Edit Properties form
  # (slickprop::inst_schema, src/property_form.tcl). Rows V18/V19/V24 hold it shut.
  set pending [addlabel::expand_names $name $split_bus]
  set current [lindex $pending 0]
  addlabel::arm
}

# (Re)arm the cursor preview from the CURRENT queued name. Empty -> no preview (abort any attached
# one). `-place` re-issues are undo-safe (the C driver owns one baseline), so calling this on
# every keystroke / Split-bus toggle is fine.
proc addlabel::arm {} {
  variable current; variable armed; variable last; variable pending
  if {![winfo exists .addlabel]} { set armed 0; return }
  if {[string trim $current] eq {}} {
    set armed 0; set last {}
    addlabel::abort_if_placing
    addlabel::status "type a Label Name (space/comma-separated for several), then move onto the canvas"
    return
  }
  # Enforce syntax at placement time: an invalid head does NOT arm a preview (nothing to drop) --
  # red status prompts the user to fix the name; editing the field re-runs start_pass -> arm.
  if {![addlabel::name_ok $current]} {
    set armed 0; set last {}
    addlabel::abort_if_placing   ;# never leave a stale preview attached to the cursor
    addlabel::status_error "'$current' has a syntax error -- fix it to place (use \[\] or <> for buses)"
    return
  }
  if {$current eq $last && [addlabel::placing]} return
  set last $current
  set ::label_new_name $current
  # ⚠ ZERO, republished on EVERY arm, and that is load-bearing (issue 1625, row V20c).
  # place_wire_label() (src/actions.c) still reads ::label_new_vjust and writes `vjust=1` from it,
  # but this form no longer offers the flag -- so it must actively CLEAR the global rather than
  # leave it alone. One stray 1 left by an old script, a replayed action log or a pre-1625 session
  # would otherwise stack every label this form places from then on, with no control anywhere to
  # turn it off. The flag is set per instance on the Edit Properties form instead.
  set ::label_new_vjust 0
  xschem add_wire_label -place   ;# self-aborts the previous preview (no undo) and re-arms
  set armed 1
  variable drop_snap
  set drop_snap [addlabel::drops]  ;# issue 0122 E1 / 0246: LABEL witness baseline for THIS preview
  set nleft [llength $pending]
  set more [expr {$nleft > 1 ? " (+[expr {$nleft-1}] queued)" : {}}]
  addlabel::status "placing '$current'$more -- click ON a wire or pin to drop; Esc finishes"
}

proc addlabel::on_name_change  {} { addlabel::start_pass }
proc addlabel::on_split_change {} { addlabel::start_pass }

# Called from the C drop gate when a click lands OFF copper: keep the user informed.
proc addlabel::on_reject {} {
  variable current
  addlabel::status "'$current' must land ON a wire or an instance pin -- move and click again"
}

# issue 0122 E2 / 0245: shared `.drw <Key-Escape>` slot (see addpin::grab_esc for the full note).
# grab_esc claims it for THIS form with a TOTAL script (form alive -> canvas_escape, form gone ->
# the C Escape terminal); release_esc hands the slot to the first surviving sibling.
proc addlabel::grab_esc {} {
  bind .drw <Key-Escape> {if {[winfo exists .addlabel]} {addlabel::canvas_escape} else {xschem escape}; break}
}
proc addlabel::release_esc {} { canvas_esc_release .addlabel }

# Esc / Close: end placement and dismiss the form.
proc addlabel::escape {} {
  variable armed
  set armed 0
  addlabel::abort_if_placing
  catch {destroy .addlabel}
}
# The CANVAS Escape (issue 0245) -- ::escape, then the C Escape terminal the seized slot would
# otherwise swallow. NOT folded into ::escape: that is the Close button and the form-focused key,
# which never reached callback.c and must gain nothing. See addpin::canvas_escape.
proc addlabel::canvas_escape {} {
  addlabel::escape
  catch {xschem escape}
}
# Hand canvas-Esc back to the sibling form on close; wipe the Label Name so a NEW invocation opens
# blank (never retains the previous names).
proc addlabel::on_destroy {} {
  variable armed; variable last; variable pending; variable current; variable name
  set armed 0; set last {}; set pending {}; set current {}; set name {}
  catch {addlabel::release_esc}
  addlabel::abort_if_placing
}

proc addlabel::open {} {
  if {[xschem get readonly]} { readonly_notice; return }
  set w .addlabel
  addlabel::install_drop_hook
  if {[winfo exists $w]} {
    raise_activate_toplevel $w
    focus $w.f.ename
    addlabel::grab_esc          ;# 0122 E2: re-focused form re-claims the shared canvas-Esc slot
    addlabel::start_pass
    return
  }
  catch {slickprop::init_fonts}
  catch {ttk::style configure AddLabelErr.TLabel -background #c0392b -foreground white}
  toplevel $w
  wm title $w "Add Wire Label"
  ttk::frame $w.f -padding 8
  pack $w.f -side top -fill both -expand 1
  ttk::label $w.f.lname -text "Label Name" -anchor w
  ttk::entry $w.f.ename -textvariable addlabel::name -width 28
  ttk::checkbutton $w.f.split -text "Split bus" -variable addlabel::split_bus \
     -command addlabel::on_split_change
  # reserved for later work (add_wire_label.md) -- present but inert
  ttk::checkbutton $w.f.multi -text "Place multiple labels at once" \
     -variable addlabel::place_multiple -state disabled
  # NO vertical-justification box here (issue 1625): a comma in this form always separates
  # labels, so every label it makes is a single token and a single token has nothing to stack.
  # The flag is set per instance on the Edit Properties form -- see slickprop::inst_schema.
  catch {$w.f.lname configure -font slickPropLabel}
  catch {$w.f.ename configure -font slickPropValue}
  grid $w.f.lname -row 0 -column 0 -sticky w  -padx {0 10} -pady 3
  grid $w.f.ename -row 0 -column 1 -sticky we -pady 3
  grid $w.f.split -row 1 -column 0 -columnspan 2 -sticky w -pady {6 0}
  grid $w.f.multi -row 2 -column 0 -columnspan 2 -sticky w
  grid columnconfigure $w.f 1 -weight 1

  ttk::label $w.status -anchor w -relief sunken -padding {4 2} \
    -text "type Label Name(s), then move onto the canvas; click ON a wire or pin to drop; Esc finishes"
  pack $w.status -side bottom -fill x

  ttk::frame $w.b
  ttk::button $w.b.close -text "Close" -command addlabel::escape
  pack $w.b.close -side right -padx 4 -pady 4
  pack $w.b -side bottom -fill x

  bind $w.f.ename <KeyRelease> {+addlabel::on_name_change}
  # Focus lands on the canvas after a drop, so Esc there must also close the form/command mode --
  # dismiss whenever the form exists, not only while a preview is still attached (queue drained).
  # grab_esc claims the shared canvas-Esc slot (0122 E2); on_destroy hands it back to the sibling.
  # The FORM-focused Escape forwards to the C terminal as well (issue 0245): open() ends with
  # `focus $w.f.ename`, so until the user next clicks the canvas Tk fires THIS binding and never
  # the `.drw` slot. The Close BUTTON keeps plain ::escape. See addpin::open for the measurement.
  addlabel::grab_esc
  bind $w   <Key-Escape> {addlabel::canvas_escape}
  bind $w   <Destroy>    {if {{%W} eq {.addlabel}} {addlabel::on_destroy}}

  raise_activate_toplevel $w
  focus $w.f.ename
  addlabel::start_pass
}

proc text_line_legacy {txtlabel clear {preserve_disabled disabled} } {
  global text_line_default_geometry preserve_unchanged_attrs wm_fix tabstop
  global debug_var text_tabs_setting

  set buttonstate $preserve_disabled
  if {$preserve_disabled eq {header}} { set buttonstate {disabled}}

  if {$preserve_disabled eq {disabled}} {
    set tctx::selected_mode [xschem get netlist_type]
    set glob_attr [string map {
          spice     schprop
          vhdl      schvhdlprop
          verilog   schverilogprop
          tedax     schtedaxprop
          symbol    schsymbolprop
          spectre   schspectreprop
        } $tctx::selected_mode]
    set mode_list {Spice[S] Vhdl[G] Verilog[V] Tedax[E] Symbol[K] Spectre[F]}
    set tctx::selected_mode [string map {
         spice           Spice[S]
         vhdl            Vhdl[G]
         verilog         Verilog[V]
         tedax           Tedax[E]
         symbol          Symbol[K]
         spectre         Spectre[F]} $tctx::selected_mode]
    set tctx::old_selected_mode $tctx::selected_mode
    set tctx::retval [xschem get $glob_attr]
  }

  set tctx::retval_orig $tctx::retval
  if $clear==1 then {set tctx::retval ""}
  set tctx::rcode {}
  if { [winfo exists .dialog] } return
  toplevel .dialog  -class Dialog
  wm title .dialog {Text input}
  wm transient .dialog [xschem get topwindow]
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]

  set tok_list "<ALL> [list_tokens $tctx::retval]"
  set tctx::selected_tok {<ALL>}
  set tctx::old_selected_tok {<ALL>}
  bind .dialog <Configure> {
    # puts [wm geometry .dialog]
    set text_line_default_geometry [wm geometry .dialog]
    regsub {\+.*} $text_line_default_geometry {} text_line_default_geometry
  }

  # 20100203
  if { $wm_fix } { tkwait visibility .dialog }
  wm geometry .dialog "${text_line_default_geometry}+$X+$Y"

  frame .dialog.f0
  frame .dialog.f1
  label .dialog.f0.l1  -text $txtlabel
  eval text .dialog.textinput -undo 1 -relief sunken -bd 2 -yscrollcommand \".dialog.yscroll set\" -setgrid 1 \
       -xscrollcommand \".dialog.xscroll set\" -wrap none -width 90 -height 40 $text_tabs_setting
  scrollbar .dialog.yscroll -command  ".dialog.textinput yview"
  scrollbar .dialog.xscroll -command ".dialog.textinput xview" -orient horiz
  .dialog.textinput delete 1.0 end
  .dialog.textinput insert 1.0 $tctx::retval
  button .dialog.f1.b1 -text "OK" -command  \
  {
    set tctx::retval [.dialog.textinput get 1.0 {end - 1 chars}]
    if { $tctx::selected_tok ne {<ALL>} } {
      regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
      set tctx::retval \"${tctx::retval}\"
      set tctx::retval [xschem subst_tok $tctx::retval_orig $tctx::selected_tok $tctx::retval]
      set tctx::selected_tok {<ALL>}
    }

    set tctx::rcode {ok}
    destroy .dialog
  }
  button .dialog.f1.b2 -text "Cancel" -command  \
  {
    set tctx::retval [.dialog.textinput get 1.0 {end - 1 chars}]
    set tctx::rcode {}
    destroy .dialog
  }
  button .dialog.f1.b3 -text "Load" -command \
  {
    global INITIALPROPDIR
    set a [tk_getOpenFile -parent .dialog -initialdir $INITIALPROPDIR ]
    if [string compare $a ""] {
     set INITIALPROPDIR [file dirname $a]
     read_data_window  .dialog.textinput  $a
    }
  }
  button .dialog.f1.b4 -text "Del" -command \
  {
    .dialog.textinput delete 1.0 end
  }

  if  { [info tclversion] > 8.4} {
    if {$preserve_disabled eq {disabled}} {
      label .dialog.f1.r6 -text {Mode:}
      ttk::combobox .dialog.f1.r7 -values $mode_list -textvariable tctx::selected_mode -width 14
    }
    if { $preserve_disabled ne {header} } {
      label .dialog.f1.r4 -text {   Edit Attr:}
      ttk::combobox .dialog.f1.r5 -values $tok_list -textvariable tctx::selected_tok -width 14
    }
  }

  checkbutton .dialog.f0.l2 -text "preserve unchanged props" -variable preserve_unchanged_attrs \
     -state $buttonstate
  pack .dialog.f0 -fill x
  pack .dialog.f0.l2 -side left
  pack .dialog.f0.l1 -side left -expand yes
  pack .dialog.f1  -fill x
  pack .dialog.f1.b1 -side left -fill x -expand yes
  pack .dialog.f1.b2 -side left -fill x -expand yes
  pack .dialog.f1.b3 -side left -fill x -expand yes
  pack .dialog.f1.b4 -side left -fill x -expand yes
  if  { [info tclversion] > 8.4} {
    if { $preserve_disabled ne {header} } {
      pack .dialog.f1.r4 -side left
      pack .dialog.f1.r5 -side left
    }
    if {$preserve_disabled eq {disabled}} {
      pack .dialog.f1.r6 -side left
      pack .dialog.f1.r7 -side left
    }
  }


  pack .dialog.yscroll -side right -fill y
  pack .dialog.xscroll -side bottom -fill x
  pack .dialog.textinput   -expand yes -fill both
  bind .dialog <Escape> {
    if ![string compare $tctx::retval [.dialog.textinput get 1.0 {end - 1 chars}]] {
      .dialog.f1.b2 invoke
    }
  }

  if  { $preserve_disabled ne {header} && [info tclversion] > 8.4} {
      bind .dialog.f1.r5 <<ComboboxSelected>> {
        if {$tctx::old_selected_tok ne $tctx::selected_tok} {
          if { $tctx::old_selected_tok eq {<ALL>} } {
            set tctx::retval_orig [.dialog.textinput get 1.0 {end - 1 chars}]
          } else {
            set tctx::retval [.dialog.textinput get 1.0 {end - 1 chars}]
            regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
            set tctx::retval \"${tctx::retval}\"
            set tctx::retval_orig [xschem subst_tok $tctx::retval_orig $tctx::old_selected_tok $tctx::retval]
          }
        }
        if {$tctx::selected_tok eq {<ALL>} } {
          set tctx::retval $tctx::retval_orig
        } else {
          set tctx::retval [xschem get_tok $tctx::retval_orig $tctx::selected_tok 2]
          # regsub -all {\\?"} $tctx::retval {"} tctx::retval
        }
        .dialog.textinput delete 1.0 end
        .dialog.textinput insert 1.0 $tctx::retval
        set tctx::old_selected_tok $tctx::selected_tok
      }
      bind .dialog.f1.r5 <KeyRelease> {
        set tctx::selected_tok [.dialog.f1.r5 get]
        if { $tctx::old_selected_tok eq {<ALL>}} {
          set tctx::retval_orig [.dialog.textinput get 1.0 {end - 1 chars}]
        } else {
          set tctx::retval [.dialog.textinput get 1.0 {end - 1 chars}]
          if {$tctx::retval ne {}} {
            regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
            set tctx::retval \"${tctx::retval}\"
            set tctx::retval_orig [xschem subst_tok $tctx::retval_orig $tctx::old_selected_tok $tctx::retval]
          }
        }
        if {$tctx::selected_tok eq {<ALL>} } {
          set tctx::retval $tctx::retval_orig
        } else {
          set tctx::retval [xschem get_tok $tctx::retval_orig $tctx::selected_tok 2]
          # regsub -all {\\?"} $tctx::retval {"} tctx::retval
        }
        .dialog.textinput delete 1.0 end
        .dialog.textinput insert 1.0 $tctx::retval
        set tctx::old_selected_tok $tctx::selected_tok
      }
  }

  if  { [info tclversion] > 8.4} {
    if {$preserve_disabled eq {disabled}} {
      bind .dialog.f1.r7 <<ComboboxSelected>> {
        proc set_global_mode {} {

          set tctx::retval [.dialog.textinput get 1.0 {end - 1 chars}]
          if { $tctx::selected_tok ne {<ALL>} } {
            regsub -all {(["\\])} $tctx::retval {\\\1} tctx::retval ;#"  editor is confused by the previous quote
            set tctx::retval \"${tctx::retval}\"
            set tctx::retval [xschem subst_tok $tctx::retval_orig $tctx::selected_tok $tctx::retval]
          }

          if {$tctx::retval ne $tctx::retval_orig} {
            xschem push_undo
            xschem set_modify 1
            set glob_attr [string map {
                Spice[S]    schprop
                Vhdl[G]     schvhdlprop
                Verilog[V]  schverilogprop
                Tedax[E]    schtedaxprop
                Symbol[K]   schsymbolprop
                Spectre[F]  schspectreprop
                } $tctx::old_selected_mode]
            xschem set $glob_attr $tctx::retval
          }
          set mode [string map  {
             Spice[S]     spice
             Vhdl[G]      vhdl
             Verilog[V]   verilog
             Tedax[E]     tedax
             Symbol[K]    symbol
             Spectre[F]   spectre} $tctx::selected_mode]

          set glob_attr [string map {
                spice     schprop
                vhdl      schvhdlprop
                verilog   schverilogprop
                tedax     schtedaxprop
                symbol    schsymbolprop
                spectre   schspectreprop
              } $mode]

          set tctx::old_selected_mode $tctx::selected_mode
          set $tctx::selected_tok {<ALL>}
          set tctx::retval [xschem get $glob_attr]
          set tctx::retval_orig $tctx::retval
          set tok_list "<ALL> [list_tokens $tctx::retval]"
          .dialog.f1.r5 configure -values $tok_list
          .dialog.textinput delete 1.0 end
          .dialog.textinput insert 1.0 $tctx::retval
        }
        set_global_mode
      }
    }
  }

  bind .dialog.textinput <Shift-KeyRelease-Return> {return_release %W; .dialog.f1.b1 invoke}
  # Read-only view (issue 0051): a property VIEWER — disable OK (the global-props
  # path below also self-guards), force Esc to always cancel, and disable the Mode
  # selector (changing it commits via set_global_mode). The text stays editable, to
  # try things, under a read-only banner (ro_view_mark); nothing is written back.
  if {[xschem get readonly]} {
    catch {.dialog.f1.b1 configure -state disabled}
    catch {.dialog.f1.r7 configure -state disabled}
    bind .dialog <Escape> {.dialog.f1.b2 invoke}
    ro_view_mark .dialog
  }
  #tkwait visibility .dialog
  #grab set .dialog
  #focus .dialog.textinput
  set tctx::rcode {}
  dialog_minsize_floor .dialog
  tkwait window .dialog

  if {$preserve_disabled eq {disabled} && ![xschem get readonly]} {
    if {$tctx::retval ne $tctx::retval_orig} {
      xschem push_undo
      xschem set_modify 1
      set glob_attr [string map {
          Spice[S]    schprop
          Vhdl[G]     schvhdlprop
          Verilog[V]  schverilogprop
          Tedax[E]    schtedaxprop
          Symbol[K]   schsymbolprop
          Spectre[F]  schspectreprop
          } $tctx::selected_mode]
      xschem set $glob_attr $tctx::retval
    }
  }

  return $tctx::rcode
}

# alert_ text [position] [nowait] [yesno]
# show an alert dialog box and display 'text'.
# if 'position' is empty (example: alert_ {hello, world} {}) show at mouse coordinates
# otherwise use specified coordinates example: alert_ {hello, world} +300+400
# if nowait is 1 do not wait for user to close dialog box
# if yesnow is 1 show yes and no buttons and return user choice (1 / 0).
# (this works only if nowait is unset).
proc alert_ {txtlabel {position +200+300} {nowait {0}} {yesno 0}} {
  global has_x
  set tctx::rcode 1
  if {![info exists has_x] } {return}
  toplevel .alert -class Dialog
  wm title .alert {Alert}
  wm transient .alert [xschem get topwindow]
  set X [expr {[winfo pointerx .alert] - 70}]
  set Y [expr {[winfo pointery .alert] - 60}]
  if { [string compare $position ""] != 0 } {
    wm geometry .alert $position
  } else {
    wm geometry .alert "+$X+$Y"
  }
  label .alert.l1 -font {Sans 10 bold} -justify left \
       -text "                              \n${txtlabel}  \n" -wraplength 750
  if { $yesno} {
    set oktxt Yes
  } else {
    set oktxt OK
  }
  button .alert.b1 -text $oktxt -command  \
  {
    set tctx::rcode 1
    destroy .alert
  }
  if {$yesno} {
    button .alert.b2 -text "No" -command  \
    {
      set tctx::rcode 0
      destroy .alert
    }
  }

  pack .alert.l1 -side top -fill both -expand yes
  pack .alert.b1 -side left -fill x -expand yes
  if {$yesno} {pack .alert.b2 -side left -fill x -expand yes}
  tkwait visibility .alert
  # grab set .alert
  focus .alert.b1
  bind .alert <Return> { destroy .alert }
  bind .alert <Escape> { destroy .alert }
  bind .alert <Visibility> {
    if { [winfo exists .alert] && [winfo ismapped .alert] && [winfo ismapped .] && [wm stackorder .alert isbelow . ]} {
      if { [winfo exists .drw] } {
        raise .alert .drw
      } else {
        raise .alert
      }

    }
  }
  if {!$nowait} {tkwait window .alert}
  return $tctx::rcode
}

proc show_infotext {{err 0}} {
  global has_x infowindow_text show_infowindow_after_netlist
  set s $show_infowindow_after_netlist
  if {$s == 1} { set s always}
  if {$s == 0} { set s onerror}
  if {[info exists has_x]} {
    infowindow
  }
  if {($s eq {always}) || ($err != 0 && $s eq {onerror})} {
    if {[info exists has_x]} {
      wm deiconify .infotext
    } else {
      xschem log_write  [xschem get infowindow_text]
    }
  }
}

proc infowindow {} {
  global infowindow_text has_x
  set infowindow_text [xschem get infowindow_text]
  if {![info exists has_x]} { return }
  set z {.infotext}
  if ![string compare $infowindow_text ""] {
    if [winfo exists $z] {
      $z.f1.text delete 1.0 end
    }
  }
  if ![winfo exists $z] {
    toplevel $z
    wm title $z {Info window}
    # wm transient $z [xschem get topwindow]
    wm geometry $z 90x24+0+400 ;# gridded window: grid units, not pixels
    wm iconname $z {Info window}
    wm withdraw $z
    wm protocol .infotext WM_DELETE_WINDOW "wm withdraw $z; set show_infowindow 0"
    #  button $z.dismiss -text Dismiss -command  "destroy $z"
    frame $z.f1
    frame $z.f2
    text $z.f1.text -undo 1 -relief sunken -bd 2 -yscrollcommand "$z.f1.yscroll set" -setgrid 1 \
         -height 6 -width 50  -xscrollcommand "$z.f1.xscroll set" -wrap none
    scrollbar $z.f1.yscroll -command "$z.f1.text yview" -orient v
    scrollbar $z.f1.xscroll -command "$z.f1.text xview" -orient h
    grid $z.f1.text - $z.f1.yscroll -sticky nsew
    grid $z.f1.xscroll - -sticky ew
    # grid $z.dismiss - -
    grid rowconfig $z.f1 0 -weight 1
    grid columnconfig $z.f1 0 -weight 1
    pack $z.f1 -fill both -expand yes
    button $z.f2.dismiss -text Dismiss -command "wm withdraw $z; set show_infowindow 0"
    pack $z.f2.dismiss
    pack $z.f2 -fill x
    bind $z <Escape> "wm withdraw $z; set show_infowindow 0"
  }
  $z.f1.text delete 1.0 end
  $z.f1.text insert 1.0 $infowindow_text
  ## does not work in tcl/tk8.4
  # set lines [$z.f1.text count -displaylines 1.0 end]
  set lines [regexp -all \n [$z.f1.text get 1.0 end]]
  $z.f1.text see ${lines}.0
  return {}
}

## Check and Save: the Virtuoso Schematic Composer gesture. Runs the checks below on the
## current level, saves, and lists what it found in one window where each line selects the
## culprit. The checks never block the save, which is what Virtuoso does too.
##   own symbol   the schematic's ipin/opin/iopin set against its OWN .sym (names and directions)
##   placed cells every placed subcircuit's symbol against its schematic, plus the netlister's
##                ERC (shorted nets, overlapped instances, missing names): `xschem check_schematic`
##   connectivity unconnected pins, nets with a single connection, labels on nothing
##   symbols      placed symbols whose file is missing
##   names        duplicate instance names
## A finding is a dict: sev (error|warning), text, and optionally inst (instance names),
## sym (a symbol name: click selects its instances) and net (click highlights it).
namespace eval chksave {}

# The symbol file that belongs to schematic file $sch: lib/cell/symbol/cell.sym in the
# cellview layout (the schematic sits in lib/cell/schematic/), else cell.sym beside it.
proc chksave::own_symbol {sch} {
  set dir [file dirname $sch]
  set cell [file rootname [file tail $sch]]
  if {[file tail $dir] eq {schematic}} {
    set f [file join [file dirname $dir] symbol $cell.sym]
  } else {
    set f [file join $dir $cell.sym]
  }
  if {[file isfile $f]} { return $f }
  return {}
}

# name -> dir for every pin box (layer 5) of symbol file $f.
proc chksave::sym_pins {f} {
  set r [dict create]
  if {[catch {open $f} fd]} { return $r }
  set t [read $fd]
  close $fd
  foreach {- attrs} [regexp -all -inline {(?:^|\n)B 5 [^\{\n]*\{([^\}]*)\}} $t] {
    set n [xschem get_tok $attrs name]
    if {$n eq {}} continue
    dict set r $n [xschem get_tok $attrs dir]
  }
  return $r
}

# The instances of the current level as {name symbol type} triples.
proc chksave::instances {} {
  set r {}
  foreach line [split [xschem instance_list] \n] {
    if {[llength $line] == 3} { lappend r $line }
  }
  return $r
}

# name -> {dir instance} for the schematic's own pins (ipin/opin/iopin instances).
proc chksave::sch_pins {} {
  set r [dict create]
  foreach i [chksave::instances] {
    lassign $i name sym type
    if {$type ni {ipin opin iopin}} continue
    set dir [dict get {ipin in opin out iopin inout} $type]
    set lab [xschem getprop instance $name lab]
    if {$lab ne {}} { dict set r $lab [list $dir $name] }
  }
  return $r
}

proc chksave::own_symbol_findings {sch} {
  set f [chksave::own_symbol $sch]
  if {$f eq {}} { return {} }
  set cell [file rootname [file tail $f]]
  set sp [chksave::sym_pins $f]
  set cp [chksave::sch_pins]
  set r {}
  dict for {n v} $cp {
    lassign $v dir inst
    if {![dict exists $sp $n]} {
      lappend r [dict create sev error inst [list $inst] \
        text "Pin $n is in the schematic but not on symbol $cell"]
    } elseif {[dict get $sp $n] ne {} && [dict get $sp $n] ne $dir} {
      lappend r [dict create sev error inst [list $inst] \
        text "Pin $n is $dir in the schematic but [dict get $sp $n] on symbol $cell"]
    }
  }
  dict for {n dir} $sp {
    if {![dict exists $cp $n]} {
      lappend r [dict create sev error \
        text "Pin $n is on symbol $cell but not in the schematic"]
    }
  }
  return $r
}

# A bus-like or wildcard name is not counted: its bits do not appear under its own spelling.
proc chksave::plain_net {n} {
  return [expr {$n ne {} && ![regexp {[\[\],:*]} $n]}]
}

proc chksave::global_net {n inst_globals} {
  if {$n eq {0} || [string index $n end] eq {!}} { return 1 }
  return [expr {[lsearch -exact $inst_globals $n] >= 0}]
}

proc chksave::connectivity_findings {} {
  set count [dict create]
  set where [dict create]
  set ports {}
  set globals {}
  set labels {}
  foreach i [chksave::instances] {
    lassign $i name sym type
    if {$type eq {label}} {
      set lab [xschem getprop instance $name lab]
      lappend labels [list $name $lab]
      if {[xschem getprop instance $name cell::global] in {true 1}} { lappend globals $lab }
      continue
    }
    set map [lrange [xschem instance_nodemap $name] 1 end]
    foreach {pin net} $map {
      if {$net eq {}} continue
      dict incr count $net
      dict lappend where $net [list $name $pin]
      if {$type in {ipin opin iopin}} { lappend ports $net }
    }
  }
  set r {}
  dict for {net n} $count {
    if {$n != 1 || $net in $ports || ![chksave::plain_net $net]} continue
    if {[chksave::global_net $net $globals]} continue
    lassign [lindex [dict get $where $net] 0] inst pin
    if {[string index $net 0] eq {#}} {
      lappend r [dict create sev warning inst [list $inst] \
        text "Pin $pin of $inst is unconnected"]
    } else {
      lappend r [dict create sev warning inst [list $inst] net $net \
        text "Net $net has one connection ($inst $pin)"]
    }
  }
  set pinat [chksave::pin_coords]
  foreach l $labels {
    lassign $l name lab
    if {![chksave::plain_net $lab] || [dict exists $count $lab]} continue
    if {[chksave::global_net $lab $globals]} continue
    if {[chksave::label_touches $name $pinat]} continue
    lappend r [dict create sev warning inst [list $name] \
      text "Label $lab connects to nothing"]
  }
  return $r
}

# "x y" -> instances with a pin exactly there, for every instance of the current level.
proc chksave::pin_coords {} {
  set r [dict create]
  foreach i [chksave::instances] {
    set n [lindex $i 0]
    foreach pin [xschem instance_pins $n] {
      set c [lrange [xschem instance_pin_coord $n name $pin] 1 2]
      if {[llength $c] == 2} { dict lappend r [join $c] $n }
    }
  }
  return $r
}

# Whether label instance $name's pin sits on a wire or on another instance's pin.
proc chksave::label_touches {name pinat} {
  set c [lrange [xschem instance_pin_coord $name name [lindex [xschem instance_pins $name] 0]] 1 2]
  if {[llength $c] != 2} { return 0 }
  lassign $c x y
  if {[dict exists $pinat "$x $y"]} {
    foreach o [dict get $pinat "$x $y"] { if {$o ne $name} { return 1 } }
  }
  set nw [xschem get wires]
  for {set i 0} {$i < $nw} {incr i} {
    lassign [xschem wire_coord $i] x1 y1 x2 y2
    if {$x < min($x1,$x2) || $x > max($x1,$x2) || $y < min($y1,$y2) || $y > max($y1,$y2)} continue
    if {abs(($x2 - $x1) * ($y - $y1) - ($y2 - $y1) * ($x - $x1)) < 1e-9} { return 1 }
  }
  return 0
}

proc chksave::name_findings {} {
  set seen [dict create]
  foreach i [chksave::instances] { dict incr seen [lindex $i 0] }
  set r {}
  dict for {n c} $seen {
    if {$c > 1 && $n ne {}} {
      lappend r [dict create sev error inst [list $n] text "Instance name $n is used $c times"]
    }
  }
  return $r
}

proc chksave::symbol_findings {} {
  set r {}
  foreach line [split [xschem check_symbols] \n] {
    if {[regexp {^Warning: symbol (.*) not found$} $line -> p]} {
      lappend r [dict create sev error text "Symbol $p not found"]
    }
  }
  return $r
}

# The netlister's ERC text, one finding per message; an indented line continues the last one.
proc chksave::erc_findings {text} {
  set r {}
  foreach line [split $text \n] {
    set line [string trimright $line]
    if {$line eq {}} continue
    if {[regexp {^(Error|Warning):\s*(.*)$} $line -> kind body]} {
      set d [dict create sev [string tolower $kind] text $body]
      if {[regexp {shorted: (\S+) - (\S+)} $body -> n1 n2]} { dict set d net $n1 }
      if {[regexp {overlapped instance found: ([^(\s]+)\(.*-> (\S+)} $body -> i1 i2]} {
        dict set d inst [list $i1 $i2]
      } elseif {[regexp {instance:? ([^\s,:(]+)} $body -> i1]} {
        dict set d inst [list $i1]
      }
      if {[regexp {^Symbol ([^\s:]+)} $body -> s]} { dict set d sym $s }
      lappend r $d
    } elseif {[llength $r] && [string is space [string index $line 0]]} {
      set d [lindex $r end]
      dict append d text " [string trim $line]"
      lset r end $d
    }
  }
  return $r
}

# Every finding for the current level, errors first.
proc chksave::run {} {
  set sch [xschem get schname]
  set all [concat \
    [chksave::own_symbol_findings $sch] \
    [chksave::erc_findings [xschem check_schematic]] \
    [chksave::symbol_findings] \
    [chksave::name_findings] \
    [chksave::connectivity_findings]]
  set e {} ; set w {} ; set seen [dict create]
  foreach d $all {
    set key [list [dict get $d sev] [dict get $d text]]
    if {[dict exists $seen $key]} continue
    dict set seen $key 1
    if {[dict get $d sev] eq {error}} { lappend e $d } else { lappend w $d }
  }
  return [concat $e $w]
}

proc chksave::summary {findings saved} {
  set ne 0 ; set nw 0
  foreach d $findings { if {[dict get $d sev] eq {error}} { incr ne } else { incr nw } }
  set s "Check and Save: $ne error[expr {$ne == 1 ? {} : {s}}], $nw warning[expr {$nw == 1 ? {} : {s}}]"
  if {$saved} { append s ", saved" } else { append s ", NOT saved" }
  return $s
}

# Select, and zoom to, what finding $d points at.
proc chksave::show {d} {
  xschem unselect_all
  set any 0
  if {[dict exists $d inst]} {
    foreach i [dict get $d inst] {
      if {![catch {xschem select instance $i}]} { set any 1 }
    }
  }
  if {[dict exists $d sym]} {
    foreach i [chksave::instances] {
      if {[file rootname [lindex $i 1]] eq [file rootname [dict get $d sym]]} {
        catch {xschem select instance [lindex $i 0]}
        set any 1
      }
    }
  }
  if {$any} { catch {xschem zoom_selected} }
  if {[dict exists $d net]} { catch {xschem hilight_netname [dict get $d net]} }
}

proc chksave::report {findings summary} {
  global has_x
  if {![info exists has_x]} return
  set w .chksave
  if {![winfo exists $w]} {
    toplevel $w
    wm title $w {Check and Save}
    frame $w.b
    button $w.b.close -text Close -command [list destroy $w]
    pack $w.b.close -side right
    # Esc closes it, from anywhere inside it; the report takes the keyboard
    # when it opens (the end of this proc), so Esc works at once.  Closing it
    # by any route puts the keyboard back where it was ($chksave::back).
    bind $w <Escape> [list destroy $w]
    bind $w <Destroy> [list chksave::give_back %W $w]
    label $w.sum -anchor w
    text $w.t -width 80 -height 14 -wrap word -cursor arrow \
      -yscrollcommand [list $w.sb set]
    scrollbar $w.sb -command [list $w.t yview]
    pack $w.sum -side top -fill x
    pack $w.b -side bottom -fill x
    pack $w.sb -side right -fill y
    pack $w.t -side left -fill both -expand 1
    $w.t tag configure error -foreground red3
    $w.t tag configure warning -foreground darkorange3
    $w.t tag configure hover -underline 1
  }
  $w.sum configure -text $summary
  $w.t configure -state normal
  $w.t delete 1.0 end
  set k 0
  foreach d $findings {
    set tag f$k
    $w.t insert end "[string toupper [dict get $d sev]]: [dict get $d text]\n" \
      [list [dict get $d sev] $tag]
    $w.t tag bind $tag <Button-1> [list chksave::show $d]
    $w.t tag bind $tag <Enter> [list $w.t tag add hover $tag.first $tag.last]
    $w.t tag bind $tag <Leave> [list $w.t tag remove hover 1.0 end]
    incr k
  }
  $w.t configure -state disabled
  wm deiconify $w
  raise $w
  # The report takes the keyboard, so Esc dismisses it straight away (the
  # user's ruling for this window, 2026-11-11), remembering where it was.
  set f [focus]
  if {$f ne {} && ![string match $w* $f]} { set ::chksave::back $f }
  focus $w.t
}

# The report's <Destroy>: it fires once per widget inside it, so act on the
# toplevel's own only, and hand the keyboard back to where it was taken from.
# Deferred to idle: during <Destroy> Tk has yet to move the focus off the dying
# window, and would move it again after us.
proc chksave::give_back {win w} {
  variable back
  if {$win ne $w || ![info exists back]} return
  after idle [list catch [list focus $back]]
  unset back
}

# Check and Save (Virtuoso's Shift+X). Returns the findings.
proc check_and_save {} {
  if {[xschem get readonly]} {
    catch {xschem statusmsg -hold {Check and Save: read-only, NOT saved}}
    return {}
  }
  if {[file extension [xschem get schname]] eq {.sym}} {
    xschem save
    catch {xschem statusmsg -hold {Check and Save: symbol saved (checks apply to schematics)}}
    return {}
  }
  set findings [chksave::run]
  xschem save
  set saved [expr {![xschem get modified]}]
  set s [chksave::summary $findings $saved]
  catch {xschem statusmsg -hold $s}
  if {[llength $findings]} {
    chksave::report $findings $s
  } elseif {[info commands winfo] ne {} && [winfo exists .chksave]} {
    destroy .chksave
  }
  return $findings
}

# Toggle Case: swap the letter case of every selected pin, net label, symbol pin and
# text (case -> CASE, CASE -> case, cAsE -> CaSe), as ONE undo step. Ctrl-5 in the
# Cadence profile (edit.toggle_case), and Edit > Toggle Case.
#   * a pin or label (ipin/opin/iopin/label/... instances) changes its `lab`;
#   * a symbol's pin (a box on the pin layer) changes its `name`;
#   * a text changes its string, except @attribute tokens (@name stays @name, or the
#     substitution would break) and a tcleval(...) text, which is code.
# Other selected objects (devices, wires, lines) are left alone. Only what is selected
# changes: a pin's unselected net labels keep their old case.
namespace eval togglecase {}

proc togglecase::swap {s} {
  set out {}
  foreach ch [split $s {}] {
    if {[string is upper $ch]} {
      append out [string tolower $ch]
    } elseif {[string is lower $ch]} {
      append out [string toupper $ch]
    } else {
      append out $ch
    }
  }
  return $out
}

# Swap a text's string, leaving each @token as it is. A tcleval(...) text is returned
# unchanged.
proc togglecase::swap_text {s} {
  if {[string match {tcleval(*} $s]} { return $s }
  set out {} ; set pos 0
  foreach r [regexp -all -inline -indices {@[A-Za-z_][A-Za-z0-9_:.#]*} $s] {
    lassign $r a b
    append out [swap [string range $s $pos [expr {$a - 1}]]] [string range $s $a $b]
    set pos [expr {$b + 1}]
  }
  append out [swap [string range $s $pos end]]
  return $out
}

# The changes the selection asks for, each {kind index attr value}. Nothing is changed.
proc togglecase::changes {} {
  set ch {}
  foreach o [xschem objects -selected] {
    array unset d ; array set d $o
    switch -- $d(type) {
      instance {
        set t [xschem getprop instance $d(index) cell::type]
        if {$t ni {label ipin opin iopin scope show_label bus_tap}} continue
        set cur [xschem getprop instance $d(index) lab]
        if {[string match {tcleval(*} $cur]} continue
        set new [swap $cur]
        if {$new ne $cur} { lappend ch [list instance $d(index) lab $new] }
      }
      rect {
        if {$d(layer) != 5} continue
        set cur [xschem getprop rect 5 $d(index) name]
        set new [swap $cur]
        if {$new ne $cur} { lappend ch [list rect $d(index) name $new] }
      }
      text {
        set cur [xschem text_string $d(index)]
        set new [swap_text $cur]
        if {$new ne $cur} { lappend ch [list text $d(index) txt_ptr $new] }
      }
    }
  }
  return $ch
}

# Returns the number of objects changed.
proc toggle_case {} {
  if {[xschem get readonly]} {
    catch {xschem statusmsg -hold {Toggle Case: read-only}}
    return 0
  }
  if {[xschem get lastsel] == 0} {
    catch {xschem statusmsg -hold {Toggle Case: select pins, labels or text first}}
    return 0
  }
  set ch [togglecase::changes]
  if {![llength $ch]} {
    catch {xschem statusmsg -hold {Toggle Case: nothing in the selection has letters to change}}
    return 0
  }
  xschem push_undo
  foreach c $ch {
    lassign $c kind idx attr val
    switch -- $kind {
      instance {
        xschem setprop -fast instance $idx $attr $val
        xschem recompute_inst_bbox $idx
      }
      rect { xschem setprop -fast rect 5 $idx $attr $val }
      text { xschem setprop -fast text $idx $attr $val }
    }
  }
  xschem set_modify 1
  xschem redraw
  catch {xschem statusmsg -hold "Toggle Case: [llength $ch] changed"}
  return [llength $ch]
}

proc editdata {{data {}} {title {Edit data}} {wrap {none}} {ro 1}} {
  global text_tabs_setting tabstop
  set window .editdata
  set tctx::retval $data
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel $window
  wm title $window $title
  wm iconname $window $title
  # wm transient $window [xschem get topwindow]
  frame $window.buttons
  pack $window.buttons -side bottom -fill x -pady 2m
  button $window.buttons.copy -text {Copy to clipboard} -command "
     clipboard clear
     clipboard append \[$window.text get 1.0 {end - 1 chars}\]
  "
  button $window.buttons.ok -text OK -command "
     set tctx::retval \[$window.text get 1.0 {end - 1 chars}\]; destroy $window
  "
  button $window.buttons.cancel -text Cancel -command "destroy $window"

  pack $window.buttons.ok -side left -expand 1
  pack $window.buttons.cancel -side left -expand 1
  pack $window.buttons.copy -side left -expand 1

  if { $ro ne {1} } {
    button $window.buttons.saveas -text {Save a copy} -command {
      proc editdata_save {} {
        global OS env

        if {$OS == "Windows"} {
          set editdata_filename [tk_getSaveFile -initialdir $env(windir) ]
        } else {
          set editdata_filename [tk_getSaveFile -initialdir [pwd] ]
        }
        if { $editdata_filename != "" } {
          if {[catch {open $editdata_filename w} editdata_fileid]} {
            puts "editdata: $editdata_fileid"
          } else {
            puts -nonewline $editdata_fileid [.editdata.text get 1.0 {end - 1 chars}]
            close $editdata_fileid
          }
        }
      }
      editdata_save
    }
    pack $window.buttons.saveas  -side left -expand 1
  }

  eval text $window.text -undo 1 -relief sunken -bd 2 -yscrollcommand \"$window.yscroll set\" -setgrid 1 \
       -xscrollcommand \"$window.xscroll set\" -wrap $wrap -height 30 $text_tabs_setting
  scrollbar $window.yscroll -command  "$window.text yview"
  scrollbar $window.xscroll -command "$window.text xview" -orient horiz
  pack $window.yscroll -side right -fill y
  pack $window.text -expand yes -fill both
  pack $window.xscroll -side bottom -fill x
  bind $window <Escape> "$window.buttons.cancel invoke"

  # 20171103 insert at insertion cursor(insert tag) instead of 0.0
  $window.text insert insert $data
  tkwait window $window
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return $tctx::retval
}

proc textwindow {filename {ro {}}} {
  global textwindow_wcounter
  global textwindow_w
  # set textwindow_w .win$textwindow_wcounter
  # catch {destroy $textwindow_w}
  set textwindow_wcounter [expr {$textwindow_wcounter+1}]
  set textwindow_w .win$textwindow_wcounter


  global textwindow_filename text_tabs_setting tabstop
  global textwindow_fileid
  set textwindow_filename $filename
  toplevel $textwindow_w
  wm title $textwindow_w $filename
  wm iconname $textwindow_w $filename
  # wm transient $textwindow_w [xschem get topwindow]
 frame $textwindow_w.buttons
  pack $textwindow_w.buttons -side bottom -fill x -pady 2m
  button $textwindow_w.buttons.dismiss -text Dismiss -command "destroy $textwindow_w"
  pack $textwindow_w.buttons.dismiss -side left -expand 1
  if { $ro eq {} } {
    ## issue 1723 item 5: the window and the file are BOUND at creation. This
    ## used to be a braced script reading the globals $textwindow_filename and
    ## $textwindow_w at the PRESS, i.e. whichever window opened LAST: with two
    ## text windows open, Save in the first wrote the second's text into the
    ## second's file and closed the second. ASE-L's Include Files... opens one
    ## window per file, so two at once is the ordinary case there.
    button $textwindow_w.buttons.save -text "Save" \
      -command [list textwindow_save $textwindow_w $filename]
    pack $textwindow_w.buttons.save  -side left -expand 1
  }

  eval text $textwindow_w.text -undo 1 -relief sunken -bd 2 -yscrollcommand \"$textwindow_w.yscroll set\" -setgrid 1 \
       -xscrollcommand \"$textwindow_w.xscroll set\" -wrap none -height 30 $text_tabs_setting
  scrollbar $textwindow_w.yscroll -command  "$textwindow_w.text yview"
  scrollbar $textwindow_w.xscroll -command "$textwindow_w.text xview" -orient horiz
  pack $textwindow_w.yscroll -side right -fill y
  pack $textwindow_w.text -expand yes -fill both
  pack $textwindow_w.xscroll -side bottom -fill x
  bind $textwindow_w <Escape> "$textwindow_w.buttons.dismiss invoke"
  ## one open, inside the catch: a second bare `open` here leaked a channel on
  ## every call and raised out of the proc on a file it cannot read
  set was [list 0 {}]
  if {[catch {open $filename r} textwindow_fileid]} {
    puts "textwindow: $textwindow_fileid"
  } else {
    set data [read $textwindow_fileid]
    close $textwindow_fileid
    $textwindow_w.text insert insert $data
    set was [list 1 $data]
  }
  ## issue 1723 fix round 2, finding 13: WHAT THIS WINDOW READ, so its Save can
  ## tell a file that changed under it (textwindow_save). Kept only for a window
  ## that can save, and dropped with the window.
  if { $ro eq {} } {
    set ::textwindow_read($textwindow_w) $was
    bind $textwindow_w <Destroy> [list textwindow_forget %W $textwindow_w]
  }
  return {}
}

proc textwindow_forget {W w} {
  if {$W eq $w} { unset -nocomplain ::textwindow_read($w) }
}

# Has FILENAME changed since a text window read it? WAS is what textwindow kept:
# {1 <the text read>} or {0 {}} for a file it could not read. -> 1|0. It reads
# the file the way textwindow does (text mode) and changes nothing.
proc textwindow_disk_changed {filename was} {
  lassign $was had text
  set now 0
  set cur {}
  if {![catch {open $filename r} fid]} {
    if {![catch {read $fid} cur]} { set now 1 }
    close $fid
  }
  if {$now != $had} { return 1 }
  return [expr {$now && $cur ne $text}]
}

# The question Save asks before it writes over a file that changed since the
# window read it. -> 1 to write anyway. A suite redefines it to answer.
proc textwindow_ask_overwrite {w filename} {
  set a [tk_messageBox -parent $w -icon warning -type yesno -default no \
    -title {File changed on disk} \
    -message "$filename changed on disk after this window read it (another\
 program, or XSCHEM itself, may have rewritten it).\n\nSave anyway,\
 replacing what is in the file now with this window's text?"]
  return [expr {$a eq {yes}}]
}

# Save for the text window W, writing FILENAME: the pair textwindow bound at
# creation. A failed write keeps the window, so the text is not lost with it.
# -> 1 when the file was written, 0 when not.
#
# ⚠ IT ASKS BEFORE IT WRITES OVER A FILE THAT CHANGED SINCE THE WINDOW READ IT
# (issue 1723 fix round 2, finding 13). ASE-L's Setup > Include Files… opens a
# nodeset include here, and Apply Corrections rewrites that same file at its
# OK; a Save in the window still holding the old text then put the stale names
# back with no word, the backup holding the same stale text, so the correction
# existed nowhere and the next Run was refused again. A "no" keeps the window
# and its text, and writes nothing.
proc textwindow_save {w filename} {
  if {![winfo exists $w.text]} { return 0 }
  if {[info exists ::textwindow_read($w)] &&
      [textwindow_disk_changed $filename $::textwindow_read($w)] &&
      ![textwindow_ask_overwrite $w $filename]} {
    return 0
  }
  if {[catch {open $filename w} fid]} {
    puts "textwindow: $fid"
    return 0
  }
  puts -nonewline $fid [$w.text get 1.0 {end - 1 chars}]
  close $fid
  destroy $w
  return 1
}

proc viewdata {data {ro {}} {win .view} {wrap none}} {
  global viewdata_wcounter viewdata_filename
  global viewdata_w OS viewdata_fileid env has_x text_tabs_setting tabstop
  if {![info exists has_x]} {return}
  # set viewdata_w .view$viewdata_wcounter
  # catch {destroy $viewdata_w}
  if {$win eq {.view}} {
    set viewdata_wcounter [expr {$viewdata_wcounter+1}]
    set viewdata_w $win$viewdata_wcounter
  } else {
    set viewdata_w $win
  }
  set tctx::rcode {}
  toplevel $viewdata_w
  wm title $viewdata_w {View data}
  # wm transient $viewdata_w [xschem get topwindow]
  frame $viewdata_w.buttons
  pack $viewdata_w.buttons -side bottom -fill x -pady 2m

  button $viewdata_w.buttons.dismiss -text Dismiss -command  "destroy $viewdata_w"
  pack $viewdata_w.buttons.dismiss -side left -expand 1

  if { $ro eq {} } {
    button $viewdata_w.buttons.saveas -text {Save As} -command  {
      if {$OS == "Windows"} {
        set viewdata_filename [tk_getSaveFile -initialdir $env(windir) ]
      } else {
        set viewdata_filename [tk_getSaveFile -initialdir [pwd] ]
      }
      if { $viewdata_filename != "" } {
        if {[catch {open $viewdata_filename w} viewdata_fileid]} {
          puts "viewdata: $viewdata_fileid"
        } else {
          puts -nonewline $viewdata_fileid [$viewdata_w.text get 1.0 {end - 1 chars}]
          close $viewdata_fileid
        }
      }
    }
    pack $viewdata_w.buttons.saveas  -side left -expand 1
  }

  eval text $viewdata_w.text -undo 1 -relief sunken -bd 2 -yscrollcommand \"$viewdata_w.yscroll set\" -setgrid 1 \
       -xscrollcommand \"$viewdata_w.xscroll set\" -wrap $wrap -height 30 $text_tabs_setting
  scrollbar $viewdata_w.yscroll -command  "$viewdata_w.text yview"
  scrollbar $viewdata_w.xscroll -command "$viewdata_w.text xview" -orient horiz
  pack $viewdata_w.yscroll -side right -fill y
  pack $viewdata_w.text -expand yes -fill both
  pack $viewdata_w.xscroll -side bottom -fill x
  # 20171103 insert at insertion cursor(insert tag) instead of 0.0
  $viewdata_w.text insert insert $data
  bind $viewdata_w <Escape> "$viewdata_w.buttons.dismiss invoke"
  return $tctx::rcode
}

proc sub_match_file { f {paths {}} {maxdepth -1} {first 0} {fullpath 1}} {
  global pathlist match_file_dir_arr match_file_level nolist_libs
  set res {}
  if {$maxdepth eq {}} {set maxdepth 0}
  if {$paths eq {}} {set paths $pathlist}
  foreach i $paths {
    foreach j [concat \
                [lsort -dictionary [glob -nocomplain -type f -directory $i *]] \
                [lsort -dictionary [glob -nocomplain -type d -directory $i *]] \
              ] {
      set skip 0
      foreach k $nolist_libs {
        # just check if pattern is a valid regexp
        set err [catch {regexp $k {12345}} res1]
        if {$err} {continue}
        if {[regexp $k $j]} {
          set skip 1
          break
        }
      }
      if {$skip} { continue }
      if {[is_backup_file $j]} { continue } ;# never list ~ autosave backups as cells

      if {[file isdirectory $j] && [file readable $j]} {
        if { $maxdepth == -1 || $match_file_level < $maxdepth} {
          set jj [regsub {/ $} [file normalize ${j}/\ ] {}]
          # if {[array names match_file_dir_arr -exact $jj] == {}} { ... }
          if {![info exists match_file_dir_arr($jj)]} {
            set match_file_dir_arr($jj) 1
            incr match_file_level
            set sub_res [sub_match_file $f $j $maxdepth $first $fullpath] ;# recursive call
            incr match_file_level -1
            if {$sub_res != {} } {
              set res [concat $res $sub_res]
              if {$first} {return $res}
            }
          }
        }
      } else {
        if {![info exists match_file_dir_arr($j)]} {
         set match_file_dir_arr($j) 1
         if {$fullpath} { set file $j } else { set file [file tail $j]}
          if {[regexp $f $file]} {
            lappend res $j
            if {$first} {return $res}
          }
        }
      }
    }
  }
  return $res
}

# find files into $paths directories matching $f
# use $pathlist global search path if $paths empty
# recursively descend directories
proc match_file  { f {paths {}} {maxdepth -1} {fullpath 1} } {
  global match_file_dir_arr match_file_level
  set err [catch {regexp $f {12345}} res]
  if {$err} {return {}}
  set match_file_level 0
  catch {unset match_file_dir_arr}
  set res  [sub_match_file $f $paths $maxdepth 0 $fullpath]
  catch {unset match_file_dir_arr}
  # return [join $res \n]
  return $res
}

# find files into $paths directories matching $f
# use $pathlist global search path if $paths empty
# recursively descend directories
# only return FIRST FOUND
proc match_file_first  { f {paths {}} {maxdepth -1} {fullpath 1} } {
  global match_file_dir_arr match_file_level
  set err [catch {regexp $f {12345}} res]
  if {$err} {return {}}
  set match_file_level 0
  catch {unset match_file_dir_arr}
  set res  [sub_match_file $f $paths $maxdepth 1 $fullpath]
  catch {unset match_file_dir_arr}
  return $res
}


proc sub_find_file { f {paths {}} {maxdepth -1} {first 0}} {
  global pathlist match_file_dir_arr match_file_level nolist_libs
  set res {}
  if {$paths eq {}} {set paths $pathlist}
  foreach i $paths {
    foreach j [glob -nocomplain -directory $i *] {

      set skip 0
      foreach k $nolist_libs {
        # just check if pattern is a valid regexp
        set err [catch {regexp $k {12345}} res1]
        if {$err} {continue}
        if {[regexp $k $j]} {
          set skip 1
          break
        }
      }
      if {$skip} { continue }

      if {[file isdirectory $j]  && [file readable $j]} {
        if { $maxdepth == -1 || $match_file_level < $maxdepth} {
          set jj [regsub {/ $} [file normalize ${j}/\ ] {}]
          # if {[array names match_file_dir_arr -exact $jj] == {}} { ... }
          if {![info exists match_file_dir_arr($jj)]} {
            set match_file_dir_arr($jj) 1
            incr match_file_level
            set sub_res [sub_find_file $f $j $maxdepth $first] ;# recursive call
            incr match_file_level -1
            if {$sub_res != {} } {
              set res [concat $res $sub_res]
              if {$first} {return $res}
            }
          }
        }
      } else {
        set fname [file tail $j]
        if {![info exists match_file_dir_arr($j)]} {
          set match_file_dir_arr($j) 1
          if {$fname == $f} {
            lappend res $j
            if {$first} {return $res}
          }
        }
      }
    }
  }
  return $res
}

# find given file $f into $paths directories
# use $pathlist global search path if $paths empty
# recursively descend directories
proc find_file { f {paths {}} {maxdepth -1}} {
  global match_file_dir_arr match_file_level
  set match_file_level 0
  catch {unset match_file_dir_arr}
  set res  [sub_find_file $f $paths $maxdepth 0]
  catch {unset match_file_dir_arr}

  return $res
}

# find given file $f into $paths directories
# use $pathlist global search path if $paths empty
# recursively descend directories
# only return FIRST FOUND
proc find_file_first  { f {paths {}} {maxdepth -1}} {
  global match_file_dir_arr match_file_level
  set match_file_level 0
  catch {unset match_file_dir_arr}
  set res  [sub_find_file $f $paths $maxdepth 1]
  catch {unset match_file_dir_arr}
  return $res
}


# alternative implementation of "file dirname ... "
# that does not mess with http:// (file dirname removes double slashes)
proc get_directory {f} {
  if {![regexp {/} $f]} {
    set r .
  } else {
    set r [regsub {/[^/]*$} $f {}]
  }
  regsub {/\.$} $r {} r
  return $r
}

# set 'n' last directory components to every symbol
proc fix_symbols {n {pattern {}}} {
  xschem push_undo
  # just check if pattern is a valid regexp
  set err [catch {regexp $pattern {12345}} res1]
  if {$err} {return}
  foreach {i s t} [xschem instance_list] {
    if {$pattern ne {} && ![regexp $pattern $s]} {continue}
    if {![regexp {\(.*\)$} $s param]} { set param {}}
    regsub {\([^)]*\)$} $s {} s
    set sympath  [find_file_first [file tail $s]]
    if { $sympath  ne {}} {
      set new_sym_ref [get_cell $sympath $n]$param
      puts "Remapping $i:  $s$param --> $new_sym_ref"
      xschem reset_symbol $i $new_sym_ref
    }
  }
  xschem reload_symbols
  xschem set_modify 1
  xschem redraw
}

# fetch a remote url into ${XSCHEM_TMP_DIR}/xschem_web
proc download_url {url} {
  global XSCHEM_TMP_DIR download_url_helper OS has_x
  # puts "download_url: $url"
  # puts "xschem_web_dirname: $xschem_web_dirname"
  set xschem_web_dirname [xschem get xschem_web_dirname]
  if {![file exists $xschem_web_dirname]} {
    set msg {xschem_web_xxxxx directory was not created. Remote url download will not work}
    puts stderr $msg
    if {[info exists has_x]} {
      alert_ $msg {} 0 0
    }
    return 1 ;# fail
  }
  if {$OS eq "Windows"} {
    set cmd "cmd /c \"cd ${xschem_web_dirname} & $download_url_helper $url\""
    set r [catch {eval exec $cmd } res]
  } else {
    set r [catch {exec sh -c "cd ${xschem_web_dirname}; $download_url_helper $url"} res]
  }
  # puts "download_url: url=$url, exit code=$r, res=$res"
  return $r
}

# use some heuristic to find a sub sch/sym reference in the web repository.
proc try_download_url {dirname sch_or_sym} {
  set url $dirname/$sch_or_sym
  # puts "try_download_url: dirname=$dirname, sch_or_sym=$sch_or_sym"
  set r [download_url $url]
  if { $r!=0} {
    # count # of directories in sch/sym reference
    set nitems [regexp -all {/+} $sch_or_sym]
    # puts "try_download_url: dirname=$dirname, sch_or_sym=$sch_or_sym, nitems=$nitems"
    while { $nitems > 0} {
      # remove one path component from dirname and try to download URL
      set dirname [get_directory $dirname]
      incr nitems -1
      set url $dirname/$sch_or_sym
      set r [download_url $url]
      # done if url found
      if { $r == 0 } { break }
    }
  }
}

# Given an absolute path 'symbol' of a symbol/schematic remove the path prefix
# if file is in a library directory (a $pathlist dir)
# Example: rel_sym_path /home/schippes/share/xschem/xschem_library/devices/iopin.sym
#          devices/iopin.sym
proc rel_sym_path {symbol {paths {}} } {
  global OS pathlist env
  # puts "rel_sym_path: $symbol    $paths"

  if { $paths eq {}} {set paths $pathlist}
  regsub {^~/} $symbol ${env(HOME)}/ symbol
  ## rule 2 (library-manager): a symbol-view path inside a registered library
  ## relativizes to the portable "lib/cell" reference. On a miss fall through to
  ## the legacy prefix stripping below. See doc/claude/code_analysis/library_manager_design.md.
  set q [lib_qualified_rel $symbol]
  if {$q ne {}} { return $q }
  # if {$OS eq "Windows"} {
  #   if {![regexp {^[A-Za-z]\:/} $symbol]} {
  #     set symbol [pwd]/$symbol
  #   }
  # } else {
  #   if {![regexp {^/} $symbol]} {
  #     set symbol [pwd]/$symbol
  #   }
  # }
  set curr_dirname [pwd]
  set name {}
  foreach path_elem $paths {
    if { ![string compare $path_elem .]  && [info exist curr_dirname]} {
      set path_elem $curr_dirname
    }
    regsub {/*$} $path_elem {/} path_elem
    set pl [string length $path_elem]
    if { [string equal -length $pl $path_elem $symbol] } {
      set name [string range $symbol [expr {$pl}] end]
      # When $path_elem is "C:/", string equal will match,
      # but $path_elem should not be removed from $name if $name
      # has more / for more directory levels.
      if {$OS eq "Windows" && [regexp {^[A-Za-z]\:/$} $path_elem ] && [regexp {/} $name]} {
           set name {}
           continue
      }
      break
    }
  }
  if {$name eq {} } {
    # no known lib, so return full path
    set name ${symbol}
    if {[file dirname $name] eq $curr_dirname} {
      # remove path if file is in pwd
      set name [file tail $name]
    }

  }

  return $name
}

# given a symbol reference 'sym' return its absolute path
# Example: % abs_sym_path devices/iopin.sch
#          /home/schippes/share/xschem/xschem_library/devices/iopin.sym
proc abs_sym_path {fname {ext {} } {paths {}}} {
  global pathlist OS

  if { $paths eq {}} {set paths $pathlist}
  set curr_dirname [pwd]
  ## empty: do nothing
  if {$fname eq {} } return {}
  ## add extension for 1.0 file format compatibility
  if { $ext ne {} } {
    set fname [file rootname $fname]$ext
  }
  # web url: return as is
  if { [regexp {^https?://} $fname]} {
     return "$fname"
  }
  if {$OS eq "Windows"} {
    ## absolute path: return as is
    if { [regexp {^[A-Za-z]\:/} $fname ] } {
      return "$fname"
    }
    # network drive, return as is
    if { [regexp {^/} $fname] } {
      return "$fname"
    }
  } else {
    ## absolute path: return as is
    if { [regexp {^/} $fname] } {
      return "$fname"
    }
  }
  ## replace all runs of multiple / with single / in fname
  regsub -all {/+} $fname {/} fname
  ## replace all '/./' with '/'
  while {[regsub {/\./} $fname {/} fname]} {}
  ## transform  a/b/../c to a/c or a/b/c/.. to a/b
  while {[regsub {([^/]*\.*[^./]+[^/]*)/\.\./?} $fname {} fname] } {}
  ## remove trailing '/'  or '/.'
  while {[regsub {/\.?$} $fname {} fname]} {}
  ## 'found' set to 1 if fname begins with './' or  '../'
  set found 0
  ## remove any leading './'
  while {[regsub {^\./} $fname {} fname]} {set found 1}
  ## if previous operation left fname empty set to '.'
  if { $fname eq {} } { set fname . }
  ## if fname is just "." return $curr_dirname
  if {[regexp {^\.$} $fname] } { return "$curr_dirname" }
  set tmpdirname $curr_dirname
  set tmpfname $fname
  ## if tmpfname begins with '../' remove this prefix and remove one path component from tmpdirname
  while { [regsub {^\.\./} $tmpfname {} tmpfname] } {
    set found 1
    set tmpdirname [file dirname $tmpdirname]
  }
  ## if tmpfname reduced to '..' return dirname of tmpdirname
  if { $tmpfname eq {..}} { return "[file dirname $tmpdirname]" }
  ## if given file begins with './' or '../' and dir or file exists relative to curr_dirname
  ## just return it.
  if {$found } {
    set tmpfname "${tmpdirname}/$tmpfname"
    if { [file exists "$tmpfname"] } { return "$tmpfname" }
    ## if file does not exists but directory does return anyway
    if { [file exists [file dirname "$tmpfname"]] } { return "$tmpfname" }
  }
  ## rule 2 (library-manager): a lib-qualified reference "lib/cell[.ext]" whose
  ## library is registered resolves under the lib/cell/view layout. On any miss
  ## fall through to the legacy search below (rule 3) so flat libraries and old
  ## references keep working. See doc/claude/code_analysis/library_manager_design.md.
  set libabs [lib_qualified_abs $fname]
  if {$libabs ne {}} { return $libabs }
  ## if fname is present in one of the paths paths get the absolute path
  set name {}
  foreach path_elem $paths {
    if { ![string compare $path_elem .]  && [info exist curr_dirname]} {
      set path_elem $curr_dirname
    }
    regsub {/*$} $path_elem {/} path_elem
    set fullpath "${path_elem}${fname}"
    if { [file exists $fullpath] } {
      set name $fullpath
      break
    }
  }
  ## nothing found -> use current schematic directory
  if {$name eq {} } {
    set name "$curr_dirname/$fname"
  }
  return "$name"
}

proc add_ext {fname ext} {
  return [file rootname $fname]$ext
}

proc swap_compare_schematics {} {
  global compare_sch XSCHEM_TMP_DIR
  set sch1 [xschem get schname]
  set sch2 [xschem get sch_to_compare]
  if { $sch1 eq $sch2} {
    set msg "Swapping with same schematic name on disk. Suggest to cancel to avoid losing/overwriting data"
    set answer [tk_messageBox -message  $msg \
       -icon warning -parent [xschem get topwindow]  -type okcancel]
    if { $answer ne {ok} } {return}
  }
  puts "swap_compare_schematics:\n  sch1=$sch1\n  sch2=$sch2"
  if {$sch2 ne {}} {
    xschem load -nofullzoom -gui $sch2
    set current  [xschem get schname]
    # Use "file tail" to handle equality of
    # https://raw.githubusercon...tb_reram.sch and /tmp/xschem_web/tb_reram.sch
    if {( [regexp "^${XSCHEM_TMP_DIR}/xschem_web_" $current] && [file tail $current] eq [file tail $sch2] ) ||
        ( $current eq $sch2 )} { ;# user did not cancel loading
      puts "swapping..."
      if {$compare_sch} {
        xschem compare_schematics $sch1
      } else {
        xschem set sch_to_compare $sch1
      }
    }
  }
}
proc input_line {txt {cmd {}} {preset {}}  {w 12}} {
  global wm_fix
  set tctx::retval $preset
  if { [winfo exists .dialog] } {return}
  xschem set semaphore [expr {[xschem get semaphore] +1}]
  toplevel .dialog -class Dialog
  wm title .dialog {Input number}
  wm transient .dialog [xschem get topwindow]
  set X [expr {[winfo pointerx .dialog] - 60}]
  set Y [expr {[winfo pointery .dialog] - 35}]
  # 20100203
  if { $wm_fix } { tkwait visibility .dialog }
  wm geometry .dialog "+$X+$Y"
  frame .dialog.f1
  label .dialog.f1.l -text $txt
  entry .dialog.f1.e -width $w
  entry_replace_selection .dialog.f1.e
  .dialog.f1.e insert 0 $preset
  .dialog.f1.e selection range 0 end

  pack .dialog.f1.l .dialog.f1.e -side left
  frame .dialog.f2

  ## ⚠ THE TYPED TEXT IS A VALUE, NOT A SCRIPT (issue 1352).
  ## This button used to read `eval $cmd \[.dialog.f1.e get\]`. `eval`
  ## concatenates its arguments into a script and evaluates it, so the entry
  ## contents were SPLICED INTO A SCRIPT rather than passed as a value: typing
  ## `7 ; set ::INJECTED yes` into the shipped Simulation > "Set netlist /
  ## graph / annotation precision" dialog set the precision AND ran the second
  ## command, `[...]` and `$...` were substituted, and a space, a lone `"` or an
  ## unbalanced brace raised instead of reaching $cmd. `list` makes the text
  ## exactly ONE list element whatever it holds, so every caller's fixed $cmd
  ## prefix -- `set ev_precision`, `xschem set cadsnap`, `xschem line_width`,
  ## `xschem set netlist_name` -- receives it as a single argument.
  ## ⚠ THE EMPTINESS GUARD IS NOT DECORATION, it holds the one behaviour `list`
  ## would otherwise change. With an empty entry the old form appended nothing,
  ## so `set X` was a harmless READ and every `xschem ...` caller fell short of
  ## its own `argc` guard and did nothing. Quoted, an empty entry would become
  ## an explicit `{}` argument: `xschem line_width {}` is `change_linewidth(0)`
  ## and `xschem set cadsnap {}` is `set_snap(0)` -> the default snap. Pressing
  ## OK on an emptied field must keep doing nothing.
  ## Do NOT drop either half: rows S1-S4 of
  ## tests/headless/test_input_line_inject_1352.tcl are structural and redden.
  button .dialog.f2.ok -text OK  -command  "
    if { {$cmd} ne {} && \[.dialog.f1.e get\] ne {} } {
      eval $cmd \[list \[.dialog.f1.e get\]\]
    }
    set tctx::retval \[.dialog.f1.e get\]
    destroy .dialog
  "
  button .dialog.f2.cancel -text Cancel -command {  set tctx::retval {}; destroy .dialog }
  pack .dialog.f2.ok  -anchor w -side left
  pack .dialog.f2.cancel -anchor e
  pack .dialog.f1
  pack .dialog.f2 -expand yes -fill x
  bind .dialog <Escape> {.dialog.f2.cancel invoke}
  bind .dialog <Return> {.dialog.f2.ok invoke}
  tkwait visibility .dialog
  grab set .dialog
  focus .dialog.f1.e
  tkwait window .dialog
  xschem set semaphore [expr {[xschem get semaphore] -1}]
  return $tctx::retval
}

proc launcher {launcher_var {launcher_program {} } } {
  # env, XSCHEM_SHAREDIR and netlist_dir not used directly but useful in paths passed thru launcher_var
  global launcher_default_program env XSCHEM_SHAREDIR netlist_dir OS

  regsub {/$} $netlist_dir {} netlist_dir
  if { ![string compare $launcher_program {}] } { set launcher_program $launcher_default_program}
  if {$OS == "Windows"} {
    eval exec $launcher_program \"\" {[subst $launcher_var]}
  } else {
    eval exec  [subst $launcher_program] {[subst $launcher_var]} &
  }
}

proc reconfigure_layers_button { { topwin {} } } {
   global dark_colorscheme
   set c [xschem get rectcolor]
   $topwin.menubar entryconfigure Layers -background [lindex $tctx::colors $c]
   if { $dark_colorscheme == 1 && $c == 0} {
     $topwin.menubar entryconfigure Layers -foreground white
   } else {
     $topwin.menubar entryconfigure Layers -foreground black
   }
}

proc reconfigure_layers_menu { {topwin {} } } {
   global dark_colorscheme
   set j 0
   foreach i $tctx::colors {
     set ind_bg white
     if {  $j == [xschem get backlayer] } {
        if { $dark_colorscheme == 1 } {
          set layfg white
        } else {
          set layfg black
        }
     } else {
        if { $dark_colorscheme == 1 } {
          set layfg black
        } else {
          set layfg white
        }
     }
     $topwin.menubar.layers entryconfigure $j -activebackground $i \
        -background $i -foreground $layfg -activeforeground $layfg
     incr j
   }
   reconfigure_layers_button $topwin
}

proc get_file_path {ff} {
  global env OS
  # Absolute path ? return as is.
  #        Linux                Windows
  if { [regexp {^/} $ff] || [regexp {^[a-zA-Z]:} $ff] } { return $ff }
  if {$OS == "Windows"} {
    set mylist [split $env(PATH) \;]
  } else {
    set mylist [split $env(PATH) :]
  }
  foreach i $mylist {
    set ii $i/$ff
    if { [file exists $ii]} {return $ii}
  }
  # nothing found, return $ff as is and hope for the best :-)
  return $ff
}

#
# Balloon help system, from https://wiki.tcl-lang.org/page/balloon+help
#
proc balloon {w help {pos 1} {motion_kill 0} {delay 1000}} {
    bind $w <Enter>     "after $delay   [list balloon_show %W [list $help] $pos]"
    bind $w <Leave>     "after cancel [list balloon_show %W [list $help] $pos]; destroy %W.balloon"
    if {$motion_kill} {
      bind $w <Motion> "
        if {\[winfo exists %W.balloon\]} {
          after cancel [list balloon_show %W [list $help] $pos]; destroy %W.balloon
        }"
    }
    bind $w <FocusOut>  "after cancel [list balloon_show %W [list $help] $pos]; destroy %W.balloon"
}

# ---------------------------------------------------------------------------
# TAKING A TIP BACK, AND ARMING ONE ONLY WHEN THE TEXT IS REALLY CUT OFF.
# Issue 1384, for the RDW's status-bar hint -- the first tooltip in this tree
# whose STRING CHANGES and whose widget is shared with something else.
#
# `balloon` bakes the help string into <Enter> at bind time and has no undo, so
# the two callers it never had are the two this needs:
#
#   * RE-ARMING.  A label whose text changes needs the binding re-made or the
#     tip shows the PREVIOUS sentence.  Re-binding alone is not enough: the
#     <Enter> that already fired left an `after 1000 balloon_show <w> {old} 1`
#     in flight, and `balloon`'s own <Leave> can only cancel the string it was
#     bound with -- so a re-arm without this pops the old sentence one second
#     later, over the new one.  `after info` is scanned instead of remembering
#     the string, because then a caller that loses track still cannot leak one.
#
#   * DISARMING.  A mode prompt's tip must die with the mode: `.statusbar.10`
#     goes back to being C's `DRAW WIRE!` slot (callback.c:9902), and a stale
#     <Enter> there would explain a sentence that is no longer on the label.
#
# ⚠ IT CLEARS ONLY BINDINGS THAT ARE BALLOONS.  `bind $w <Enter> {}` DESTROYS a
# binding, and FOUR status-bar labels carry a build-time tip of their own
# (.statusbar.2, .4, .6 and .7 -- xschem.tcl:18723 and its siblings).  A blanket
# clear on one of those would silently delete a tip nobody asked about, so the
# script is tested first.  MEASURED before writing this: `.statusbar.10` and
# `.statusbar.1` carry NO <Enter>, <Leave>, <Motion> or <FocusOut> binding at
# all, so on the widget this was written for the test is free.
proc balloon_off {w} {
    foreach id [after info] {
        if {[catch {lindex [after info $id] 0} scr]} continue
        if {[lindex $scr 0] eq {balloon_show} && [lindex $scr 1] eq $w} {
            catch {after cancel $id}
        }
    }
    foreach ev {<Enter> <Leave> <Motion> <FocusOut>} {
        if {[catch {bind $w $ev} old]} continue
        if {[string first {balloon_show} $old] < 0} continue
        catch {bind $w $ev {}}
    }
    catch {destroy $w.balloon}
    return {}
}

# DOES THIS LABEL'S OWN WIDTH HOLD THIS STRING?  The question the tip is for:
# a tooltip repeating text the reader can already see in full is noise.
#
# ⚠ IT ASKS THE WIDGET, NOT THE PACKER.  MEASURED on :99 at 1920x1080, the
# sentence `Click on instance for annotation OP info in Results Display Window`
# in TkDefaultFont on `.statusbar.10`, sweeping the main window's width:
#     1400/1110/1000/900/850/820/815 px  ->  winfo width 471, font measure 467
#      800 px -> 456   750 -> 406   700 -> 356   650 -> 306   500 -> 156
# So `pack -side left` really does SHRINK the label once the bar runs out of
# room rather than letting it hang over the edge, and `winfo width` alone is
# the honest measure -- no `winfo x` arithmetic against the parent is needed.
# The clipping threshold on that window is between 800 and 815 px wide.
#
# The label's own trim comes off: a Label draws its text inside
# borderwidth + highlightthickness + padx on each side (1 + 0 + 1 here, so 4 px
# of the 471). An UNMAPPED or not-yet-packed widget answers 1, which is not a
# measurement -- it answers "fits", so a caller cannot arm a tip on a guess.
proc label_clipped {w text} {
    if {[catch {winfo exists $w} e] || !$e} { return 0 }
    set f {} ; catch {set f [$w cget -font]}
    if {$f eq {}} { set f TkDefaultFont }
    set pad 0
    foreach opt {-borderwidth -highlightthickness -padx} {
        if {![catch {$w cget $opt} v] && [string is integer -strict $v]} { incr pad [expr {2 * $v}] }
    }
    set avail [expr {[winfo width $w] - $pad}]
    if {$avail <= 1} { return 0 }
    if {[catch {font measure $f $text} need]} { return 0 }
    return [expr {$need > $avail ? 1 : 0}]
}

# ARM `balloon` ON $w WITH $text, BUT ONLY IF $text DOES NOT FIT IN $w.
# Always disarms first, so this is also the one call a caller makes when the
# text changed, when the window was resized, and when the tip is no longer
# owed.  Answers 1 when a tip is now armed, 0 when none is.
#
# ⚠ IT IS NOT FREE TO CALL WHEN NOTHING CHANGED, AND THAT COST A SHIPPED
# TOOLTIP.  The `balloon_off` above cancels any PENDING `balloon_show` -- which
# is the whole point when the string moved, and a bug when it did not: a pointer
# that is already on the widget has queued its show and will never send a second
# <Enter> to re-queue one.  Issue 1384's status-bar hint re-armed on every
# `winfo width` change, the label's width oscillated under it, and the tip was
# unreachable by the only gesture that reaches it (measured 3/3).  A periodic
# caller must therefore cache on the ANSWER -- the string and the clipped
# verdict -- and not on the pixels.  Fenced there by row HT15 of
# tests/headless/test_rdw_window_1245.tcl.
# `pos 1` (widget-anchored) and not `pos 0`: issue 1368 measured a moved `pos 0`
# tip landing under the pointer, being destroyed by its own <Leave> and
# flickering forever -- 25 shows in 1.5 s.  A status bar sits on the bottom
# edge of its window, which is exactly where `balloon_show`'s vertical FLIP
# (issue 1368) is load-bearing.
proc balloon_clipped {w text {pos 1} {delay 1000}} {
    balloon_off $w
    if {[catch {winfo exists $w} e] || !$e} { return 0 }
    if {$text eq {} || ![label_clipped $w $text]} { return 0 }
    if {[catch {balloon $w $text $pos 0 $delay}]} { return 0 }
    return 1
}

### pos:
## 0: set balloon close to mouse
## 1: set balloon below related widget
proc balloon_show {w arg pos} {
    if {[eval winfo containing  [winfo pointerxy .]]!=$w} {return}
    set top $w.balloon
    catch {destroy $top}
    toplevel $top -bd 1 -background black -takefocus 0
    wm overrideredirect $top 1
    if {[string equal [tk windowingsystem] aqua]}  {
        ::tk::unsupported::MacWindowStyle style $top help none
    }
    # pack [message $top.txt -aspect 10000 -takefocus 0 -fg black -background lightyellow \
    #     -font fixed -text $arg]
    pack [label $top.txt -justify left -takefocus 0 -fg black -background lightyellow \
        -font fixed -text $arg]
    if { $pos } {
      set wmx [winfo rootx $w]
      set wmy [expr {[winfo rooty $w]+[winfo height $w]}]
    } else {
      set wmx [expr {[winfo pointerx $w] + 20}]
      set wmy [winfo pointery $w]
    }
    ## ⚠ AND IT IS PULLED BACK ON TO THE SCREEN (issue 1368).  MEASURED on a
    ## 1920x1080 display: the RDW's aA button sits at the foot of a button
    ## column on the RIGHT-hand edge of its window, `winfo rootx` 1815, and its
    ## 564 px tip anchored at the widget's left edge wanted to end at 2379 --
    ## more than half of it off the screen, on a tooltip whose whole job is to
    ## be read.  `pos 0` does not help: the pointer is in the same place.
    ##
    ## A tip that ALREADY FITS is not moved at all.  A tip that does not fit is
    ## moved, and that is the point -- including at the two `pos 0` call sites
    ## in the file browser (:9659 and :9674), whose tips are wide and multi-line.
    ##
    ## ⚠ AND A MOVED TIP MUST NOT LAND UNDER THE POINTER.  `balloon`'s own
    ## <Leave> destroys the tip, so a tip that maps under the pointer is torn
    ## down in the instant it appears and the <Enter> that follows re-arms it:
    ## a tooltip that flickers forever and is never read.  MEASURED on :99 with
    ## a first spelling of this clamp that slid every tip left: with the pointer
    ## in the rightmost 564 px of a 1920 px screen a `pos 0` tip showed 25 times
    ## in 1.5 s and was on screen for 2 samples out of 60; the same widget at
    ## `pos 1`, where the anchor is the WIDGET and not the pointer, was fine.
    ## So the two anchors are pulled back DIFFERENTLY: a widget-anchored tip
    ## slides to the screen edge, a pointer-anchored one MIRRORS to the other
    ## side of the pointer, and a final guard pushes any tip that still covers
    ## the pointer clear of it.
    ##
    ## Vertically a widget-anchored tip FLIPS above the widget rather than
    ## sliding, for the same reason.  Both axes are finally clamped to 0 -- a
    ## NEGATIVE offset in a Tk geometry string means "from the far edge", so an
    ## unclamped value would not merely be off-screen, it would be on the wrong
    ## side of the display.  Reachable: a tip WIDER or TALLER than the screen.
    ##
    ## Fenced by rows FZ11 (the horizontal slide and the no-op), FZ17 (the flip
    ## and both zero clamps) and FZ18 (the pointer guard) of
    ## tests/headless/test_rdw_window_1245.tcl.
    set _bw [winfo reqwidth $top.txt] ; set _bh [winfo reqheight $top.txt]
    set _sw [winfo screenwidth $w]    ; set _sh [winfo screenheight $w]
    set _px [winfo pointerx $w]       ; set _py [winfo pointery $w]
    if {$wmx + $_bw > $_sw} {
      if {$pos} { set wmx [expr {$_sw - $_bw}] } else { set wmx [expr {$_px - 20 - $_bw}] }
    }
    if {$wmy + $_bh > $_sh} {
      if {$pos} { set wmy [expr {[winfo rooty $w] - $_bh}] } else { set wmy [expr {$_py - 20 - $_bh}] }
    }
    if {$wmx < 0} { set wmx 0 }
    if {$wmy < 0} { set wmy 0 }
    if {$_px >= $wmx && $_px < $wmx + $_bw && $_py >= $wmy && $_py < $wmy + $_bh} {
      if {$_py - 20 - $_bh >= 0} { set wmy [expr {$_py - 20 - $_bh}] } \
      elseif {$_py + 20 + $_bh <= $_sh} { set wmy [expr {$_py + 20}] }
    }
    wm geometry $top ${_bw}x${_bh}+$wmx+$wmy
    raise $top
}

proc context_menu { } {
  global close_ctxmenu_on_leave
  set tctx::retval 0
  if {[info tclversion] >= 8.5} {
    set font TkDefaultFont
    # set font {Sans 8 bold}
  } else {
    set font fixed
  }
  set selection  [expr {[xschem get lastsel] > 0}]
  toplevel .ctxmenu
  wm overrideredirect .ctxmenu 1
  set x [expr {[winfo pointerx .ctxmenu] - 10}]
  set y [expr {[winfo pointery .ctxmenu] - 10}]
  if { !$selection} {
    button .ctxmenu.b9 -text {Open most recent} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuRecent -compound left \
      -font [subst $font] -command {set tctx::retval 9; destroy .ctxmenu}
  }
  button .ctxmenu.b10 -text {Edit attributes} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuEdit -compound left \
    -font [subst $font] -command {set tctx::retval 10; destroy .ctxmenu}
  button .ctxmenu.b11 -text {Edit attr in editor} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuEdit -compound left \
    -font [subst $font] -command {set tctx::retval 11; destroy .ctxmenu}
  if {$selection} {
    button .ctxmenu.b12 -text {Descend schematic} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuDown -compound left \
      -font [subst $font] -command {set tctx::retval 12; destroy .ctxmenu}
    # "Descend schematic (edit)" descends and forces the child editable. Shown only
    # when descend defaults to read-only (browse mode), where it is the way to edit.
    if {[info exists ::descend_readonly] && $::descend_readonly} {
      # NOTE: distinct widget name (.b26) -- .b22 is the "Rotate selection" button
      # below; reusing it errored ("window name b22 already exists") and broke the
      # whole menu in cadence mode (issue 0019). retval 22 still selects the
      # edit-descend action in callback.c.
      button .ctxmenu.b26 -text {Descend schematic (edit)} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuDown -compound left \
        -font [subst $font] -command {set tctx::retval 22; destroy .ctxmenu}
    }
    button .ctxmenu.b13 -text {Descend symbol} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuDownSym -compound left \
      -font [subst $font] -command {set tctx::retval 13; destroy .ctxmenu}
    button .ctxmenu.b18 -text {Delete selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuDelete -compound left \
      -font [subst $font] -command {set tctx::retval 18; destroy .ctxmenu}
    button .ctxmenu.b7 -text {Cut selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuCut -compound left \
      -font [subst $font] -command {set tctx::retval 7; destroy .ctxmenu}
    button .ctxmenu.b15 -text {Copy selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuCopy -compound left \
      -font [subst $font] -command {set tctx::retval 15; destroy .ctxmenu}
    button .ctxmenu.b16 -text {Move selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuMove -compound left \
      -font [subst $font] -command {set tctx::retval 16; destroy .ctxmenu}
    button .ctxmenu.b17 -text {Duplicate selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuDuplicate -compound left \
      -font [subst $font] -command {set tctx::retval 17; destroy .ctxmenu}
    button .ctxmenu.b22 -text {Rotate selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuRotate -compound left \
      -font [subst $font] -command {xschem rotate; destroy .ctxmenu}
    button .ctxmenu.b23 -text {Flip selection} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuFlip -compound left \
      -font [subst $font] -command {xschem flip; destroy .ctxmenu}
    button .ctxmenu.b24 -text {Rotate in-place sel.} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuRotate -compound left \
      -font [subst $font] -command {xschem rotate_in_place; destroy .ctxmenu}
    button .ctxmenu.b25 -text {Flip in-place sel.} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuFlip -compound left \
      -font [subst $font] -command {xschem flip_in_place; destroy .ctxmenu}
  }
  if {!$selection} {
    button .ctxmenu.b14 -text {Go to upper level} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuUp -compound left \
      -font [subst $font] -command {set tctx::retval 14; destroy .ctxmenu}
    button .ctxmenu.b1 -text {Insert symbol} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuSymbol -compound left \
      -font [subst $font] -command {set tctx::retval 1; destroy .ctxmenu}
    button .ctxmenu.b2 -text {Insert wire} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuWire -compound left \
      -font [subst $font] -command {set tctx::retval 2; destroy .ctxmenu}
    button .ctxmenu.b3 -text {Insert line} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuLine -compound left \
      -font [subst $font] -command {set tctx::retval 3; destroy .ctxmenu}
    button .ctxmenu.b4 -text {Insert box} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuBox -compound left \
      -font [subst $font] -command {set tctx::retval 4; destroy .ctxmenu}
    button .ctxmenu.b5 -text {Insert polygon} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuPoly -compound left \
      -font [subst $font] -command {set tctx::retval 5; destroy .ctxmenu}
    button .ctxmenu.b19 -text {Insert arc} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuArc -compound left \
      -font [subst $font] -command {set tctx::retval 19; destroy .ctxmenu}
    button .ctxmenu.b20 -text {Insert circle} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuCircle -compound left \
      -font [subst $font] -command {set tctx::retval 20; destroy .ctxmenu}
    button .ctxmenu.b6 -text {Insert text} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuText -compound left \
      -font [subst $font] -command {set tctx::retval 6; destroy .ctxmenu}
    button .ctxmenu.b8 -text {Paste clipboard} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuPaste -compound left \
      -font [subst $font] -command {set tctx::retval 8; destroy .ctxmenu}
  }
  button .ctxmenu.b21 -text {Abort command} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuAbort -compound left \
    -font [subst $font] -command {set tctx::retval 21; destroy .ctxmenu}

  pack .ctxmenu.b21 -fill x -expand true
  if {!$selection} {
    pack .ctxmenu.b9  -fill x -expand true
  }
  pack .ctxmenu.b10 .ctxmenu.b11 -fill x -expand true
  if {$selection} {
    pack .ctxmenu.b12 -fill x -expand true
    if {[winfo exists .ctxmenu.b26]} { pack .ctxmenu.b26 -fill x -expand true }
    pack .ctxmenu.b13 .ctxmenu.b18 -fill x -expand true
    pack .ctxmenu.b22 .ctxmenu.b23 -fill x -expand true
    pack .ctxmenu.b24 .ctxmenu.b25 -fill x -expand true
  }
  if {!$selection} {
    pack .ctxmenu.b14 -fill x -expand true
    pack .ctxmenu.b1 .ctxmenu.b2 .ctxmenu.b3 .ctxmenu.b4 .ctxmenu.b5 -fill x -expand true
    pack .ctxmenu.b19 .ctxmenu.b20 .ctxmenu.b6  -fill x -expand true
  }
  if {$selection} {
    pack .ctxmenu.b7 -fill x -expand true
    pack .ctxmenu.b15 .ctxmenu.b16 .ctxmenu.b17 -fill x -expand true
  }
  if {!$selection} {
    pack .ctxmenu.b8 -fill x -expand true
  }
  wm geometry .ctxmenu "+$x+$y"
  update
  # if window has been destroyed (by mouse pointer exiting) do nothing
  if { ![winfo exists .ctxmenu] } { return 0 }

  set wx [winfo width .ctxmenu]
  set wy [winfo height .ctxmenu]
  set sx [winfo screenwidth .]
  set sy [winfo screenheight .]
  if { $y + $wy > $sy } {
    set y [expr {$y - ( $y + $wy - $sy )} ]
  }
  if { $x + $wx > $sx } {
    set x [expr {$x - ( $x + $wx - $sx )} ]
  }
  wm geometry .ctxmenu "+$x+$y";# move away from screen edges
  if { $close_ctxmenu_on_leave } {
    bind .ctxmenu <Leave> {if { {%W} eq {.ctxmenu} } {destroy .ctxmenu}}
    tkwait window .ctxmenu
  } else {
    set prev [bind [xschem get top_path].drw <Button>]
    bind [xschem get top_path].drw  <ButtonPress> "destroy .ctxmenu; $prev"
    tkwait window .ctxmenu
    bind [xschem get top_path].drw  <Button> $prev 
  }
  # when context menu is destroyed an EnterNotify event is generated in the
  # main xschem window. We want to process this event before taking
  # actions based on $tctx::retval.
  update
  return $tctx::retval
}

proc tab_ctx_cmd {tab_but what} {
  global terminal editor netlist_dir OS has_x
  regsub {/$} $netlist_dir {} netlist_dir
  # get win_path from tab name
  set win_path [lindex [$tab_but cget -command] 3] ;# xschem new_schematic switch .x1.drw
  set tablist [xschem tab_list]
  set found 0
  foreach {tabname filename} $tablist {
    if {$win_path eq $tabname} {
      set found 1
      break
    }
  }
  if {!$found} { set filename {}}
  if { $filename ne {} } {
    if {$what eq {dir}} {
      if {$OS == "Windows" } {
        set dir [file dirname $filename]
        set command [list {*}[auto_execok start] {}]
        exec {*}$command $dir &
      } else {
        execute 0 xdg-open [file dirname $filename]
      }
    } elseif {$what eq {copy}} {
      clipboard clear
      clipboard append $filename
    } elseif {$what eq {term}} {
      if {$OS == "Windows" } {
        set save [pwd]
        set dir [file dirname $filename]
        cd $dir
        set command [list {*}[auto_execok start] {}]
        exec {*}$command &
        cd $save
      } else {
        set save [pwd]
        cd [file dirname $filename]
        execute 0 $terminal
        cd $save
      }
    } elseif {$what eq {simterm}} {
      if {$OS == "Windows" } {
        set save [pwd]
        cd $netlist_dir
        set command [list {*}[auto_execok start] {}]
        exec {*}$command &
        cd $save
      } else {
        set save [pwd]
        cd $netlist_dir
        execute 0 $terminal
        cd $save
      }
    } elseif {$what eq {edit}} {
      if {![editor_exists]} {
        textwindow $filename
      } else {
        eval execute 0 $editor $filename
      }
    } elseif {$what eq {netlist}} {
      set old [xschem get current_win_path]
      set save [pwd]
      xschem new_schematic switch $win_path {} 0 ;# no draw
      if {[file exists $netlist_dir] && [file exists "$netlist_dir/[xschem get netlist_name fallback]"]} {
        if {![editor_exists]} {
          textwindow [file join $netlist_dir [xschem get netlist_name fallback]]
        } else {
          cd $netlist_dir
          eval execute 0 $editor \"[xschem get netlist_name fallback]\"
          cd $save
        }
      } else {
        if {[info exists has_x]} {
          alert_ {Netlist not existing, not yet generated} {} 0 0
        } else {
          puts {Netlist not existing, not yet generated}
        }
      }
      xschem new_schematic switch $old {} 0 ;# no draw
    } elseif {$what eq {save}} {
      set old [xschem get current_win_path]
      xschem new_schematic switch $win_path {} 0 ;# no draw
      save_door   ;# issue 1950: a read-only tab says the cure and the way back below is still made
      xschem new_schematic switch $old {} 0 ;# no draw
    } elseif {$what eq {close}} {
      set old [xschem get current_win_path]
      set ntabs [xschem get ntabs]
      xschem new_schematic switch $win_path {} 0 ;# no draw
      set remaining_tabs [xschem exit]
      if { $old != $win_path || $remaining_tabs == $ntabs} {
        # don't switch if we were on the tab that has been closed.
        xschem new_schematic switch $old {} 1 ;# draw
      }
    } elseif {$what eq {detach}} {
      # tear this tab off into its own top-level window (draggable to another
      # monitor). doc/claude/specs/multi_window_detach.md
      xschem new_schematic detach $win_path
      xschem log_action "xschem new_schematic detach $win_path"
    } elseif {[regexp {^open } $what]} {
      set counterpart [lindex $what 1]
      set filetype  [lindex $what 2]

      # see if $counterpart already open, in this case switch to it
      set found 0
      foreach {tabname filename} $tablist {
        if {$filename eq $counterpart} {
          set found 1
          break
        }
      }
      if {$found} {
        xschem new_schematic switch $tabname {} 1 ;# draw
      } else {
        xschem new_schematic create {1} $counterpart
        if {$filetype ne {symbol} } { xschem set netlist_type symbol}
      }
    }
  }
  # puts $filename
}

proc tab_context_menu {tab_but} {
  global search_schematic

  # find filename associated with tab button
  set win_path [lindex [$tab_but cget -command] 3] ;# xschem new_schematic switch .x1.drw
  set tablist [xschem tab_list] ;# .drw filename0 .x1.drw filename1 ...
  set found 0
  foreach {tabname filename} $tablist {
    if {$win_path eq $tabname} {
      set found 1
      break
    }
  }
  if {!$found} { set filename {}}
  set old [xschem get current_win_path]
  xschem new_schematic switch $win_path {} 0 ;# no draw
  set filetype [xschem get netlist_type] ;# symbol or spice or vhdl or tedax or verilog
  xschem new_schematic switch $old {} 0 ;# no draw

  if {$filetype ne {symbol}} {
    if {$search_schematic == 1} {
      set counterpart [abs_sym_path [xschem get current_name] {.sym}]
    } else {
      set counterpart [abs_sym_path $filename .sym]
    }
    set msg {Open symbol}
    set img CtxmenuSymbol
  } else {
    if {$search_schematic == 1} {
      set counterpart [abs_sym_path [xschem get current_name] {.sch}]
    } else {
      set counterpart [abs_sym_path $filename .sch]
    }
    set msg {Open schematic}
    set img CtxmenuSchematic
  }
  # puts $counterpart

  # puts $tab_but
  set tctx::retval 0
  if {[info tclversion] >= 8.5} {
    set font {Sans 8 bold}
  } else {
    set font fixed
  }
  toplevel .ctxmenu
  wm overrideredirect .ctxmenu 1
  set x [expr {[winfo pointerx .ctxmenu] - 10}]
  set y [expr {[winfo pointery .ctxmenu] - 10}]
  button .ctxmenu.b0 -text {Tab menu} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -fg black -background white -state disabled -disabledforeground black -font [subst $font]
  button .ctxmenu.b1 -text {Copy filename} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuCopy -compound left \
    -font [subst $font] -command "set tctx::retval 1; tab_ctx_cmd $tab_but copy; destroy .ctxmenu"
  button .ctxmenu.b2 -text {Open directory} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuOpendir -compound left \
    -font [subst $font] -command "set tctx::retval 2; tab_ctx_cmd $tab_but dir; destroy .ctxmenu"
  button .ctxmenu.b3 -text {Open circuit dir. term.} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuTerm -compound left \
    -font [subst $font] -command "set tctx::retval 3; tab_ctx_cmd $tab_but term; destroy .ctxmenu"
  button .ctxmenu.b4 -text {Open sim. dir. term.} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuTerm -compound left \
    -font [subst $font] -command "set tctx::retval 4; tab_ctx_cmd $tab_but simterm; destroy .ctxmenu"
  if {$counterpart ne {}} {
    button .ctxmenu.b6 -text $msg -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image $img -compound left \
      -font [subst $font] \
      -command "set tctx::retval 6; tab_ctx_cmd $tab_but {open {$counterpart} $filetype} ; destroy .ctxmenu"
  }
  if {$filetype ne {symbol}} {
    button .ctxmenu.b5 -text {Edit netlist} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuEdit -compound left \
      -font [subst $font] -command "set tctx::retval 5; tab_ctx_cmd $tab_but netlist; destroy .ctxmenu"
  }
  button .ctxmenu.b7 -text {Save} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuSave -compound left \
    -font [subst $font] -command "set tctx::retval 7; tab_ctx_cmd $tab_but save; destroy .ctxmenu"
  button .ctxmenu.b8 -text {Close tab} -padx 3 -pady 0 -anchor w -activebackground grey50 \
     -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuDelete -compound left \
    -font [subst $font] -command "set tctx::retval 8; tab_ctx_cmd $tab_but close; destroy .ctxmenu"
  if {$win_path ne {.drw}} {
    # the main window (.drw) is not a tab and cannot be detached
    button .ctxmenu.b9 -text {Detach to window} -padx 3 -pady 0 -anchor w -activebackground grey50 \
       -bg {#d9d9d9} -fg black -activeforeground black -image CtxmenuOpendir -compound left \
      -font [subst $font] -command "set tctx::retval 9; tab_ctx_cmd $tab_but detach; destroy .ctxmenu"
  }

  pack .ctxmenu.b0 -fill x -expand true
  pack .ctxmenu.b1 -fill x -expand true
  pack .ctxmenu.b2 -fill x -expand true
  pack .ctxmenu.b3 -fill x -expand true
  pack .ctxmenu.b4 -fill x -expand true
  if {$counterpart ne {}} {
    pack .ctxmenu.b6 -fill x -expand true
  }
  if {$filetype ne {symbol}} {
    pack .ctxmenu.b5 -fill x -expand true
  }
  pack .ctxmenu.b7 -fill x -expand true
  pack .ctxmenu.b8 -fill x -expand true
  if {$win_path ne {.drw}} { pack .ctxmenu.b9 -fill x -expand true }
  wm geometry .ctxmenu "+$x+$y"
  update
  # if window has been destroyed (by mouse pointer exiting) do nothing
  if { ![winfo exists .ctxmenu] } { return 0 }

  set wx [winfo width .ctxmenu]
  set wy [winfo height .ctxmenu]
  set sx [winfo screenwidth .]
  set sy [winfo screenheight .]
  if { $y + $wy > $sy } {
    set y [expr {$y - ( $y + $wy - $sy )} ]
  }
  if { $x + $wx > $sx } {
    set x [expr {$x - ( $x + $wx - $sx )} ]
  }
  wm geometry .ctxmenu "+$x+$y";# move away from screen edges
  bind .ctxmenu <Leave> {if { {%W} eq {.ctxmenu} } {destroy .ctxmenu}}
  tkwait window .ctxmenu
  return $tctx::retval
}

#
# toolbar: Public variables that we allow to be overridden
# Code contributed by Neil Johnson (github: nejohnson)
#
proc setup_toolbar {} {
  global toolbar_visible toolbar_horiz toolbar_list XSCHEM_SHAREDIR dark_gui_colorscheme
  global toolbar_icon_zoom ctxmenu_icon_zoom
  set_ne toolbar_visible 1
  set_ne toolbar_horiz   1
  set_ne toolbar_list {
    FileOpen
    FileSave
    FileReload
    ---
    EditUndo
    EditRedo
    EditCut
    EditCopy
    EditPaste
    EditDelete
    ---
    EditDuplicate
    EditMove
    ---
    EditPushSch
    EditPushSym
    EditPop
    ---
    ViewRedraw
    ViewToggleColors
    ---
    ToolInsertSymbol
    ToolInsertText
    ToolInsertWire
    ToolInsertLine
    ToolInsertRect
    ToolInsertPolygon
    ToolInsertArc
    ToolInsertCircle
    ---
    ToolSearch
    ---
    ToolJoinTrim
    ToolBreak
  }
  #
  # Pull in the toolbar graphics resources
  #
  source $XSCHEM_SHAREDIR/resources.tcl
  #
  # Separation bar counter
  #
}

#
# Create a tool button which may be displayed
#
proc toolbar_add {name cmd { help "" } {topwin {} } } {
    global dark_gui_colorscheme toolbar_icon_zoom

    set toolbar_icon_size [expr {$toolbar_icon_zoom * 24}]
    if { $dark_gui_colorscheme ==1} {
      set bg black
    } else {
      set bg white
    }
    if {![winfo exists  $topwin.toolbar]} {
       frame $topwin.toolbar -relief raised -bd 0 -background $bg -takefocus 0
    }
    if { ![winfo exists $topwin.toolbar.b$name]} {
      button $topwin.toolbar.b$name -image img$name -relief flat -bd 0 -takefocus 0 \
      -background $bg -fg $bg -height $toolbar_icon_size  -padx 0 -pady 0 -command $cmd
      if { $help == "" } { balloon $topwin.toolbar.b$name $name } else { balloon $topwin.toolbar.b$name $help }
    }
}

#
# Show the toolbar in horizontal or vertical position, parsing the toolbar list and
# adding any separators as needed.
#
proc toolbar_show { { topwin {} } } {
    global toolbar_horiz toolbar_list toolbar_visible tabbed_interface

    # puts "toolbar_show: $topwin"
    set toolbar_visible 1
    if {![winfo exists  $topwin.toolbar]} {
       frame $topwin.toolbar -relief raised -bd 0 -background white -takefocus 0
    }
    if {[winfo ismapped $topwin.toolbar]} {return}
    if { $toolbar_horiz } {
        # Secondary windows (.x1, .x2 …) never have their own $topwin.tabs widget;
        # that only exists on the main window as the global .tabs frame.  Falling back
        # to $topwin.drw as the "before" anchor keeps the toolbar visible and avoids
        # "bad window path name .x1.tabs" every time a secondary window opens. (issue 0042)
        if {$tabbed_interface && [winfo exists $topwin.tabs]} {
          pack $topwin.toolbar -fill x -before $topwin.tabs
        } else {
          pack $topwin.toolbar -fill x -before $topwin.drw
        }
    } else {
        pack $topwin.toolbar -side left -fill y -before $topwin.drw
    }
    set pos "top"
    if { $toolbar_horiz } { set pos "left" }
    set tlist [ winfo children $topwin.toolbar ]
    set toolbar_sepn 0
    foreach b $toolbar_list {
        if { $b == "---" } {
            if { $toolbar_horiz } {
                frame $topwin.toolbar.sep$toolbar_sepn -background lightgrey -width 2 -takefocus 0
                pack $topwin.toolbar.sep$toolbar_sepn -side $pos -padx 1 -pady 0 -fill y
            } else {
                frame $topwin.toolbar.sep$toolbar_sepn -background lightgrey -height 2 -takefocus 0
                pack $topwin.toolbar.sep$toolbar_sepn -side $pos -padx 0 -pady 1 -fill x
            }
            incr toolbar_sepn
        } else {
            if { [ lsearch -exact $tlist "$topwin.toolbar.b$b" ] != -1 } {
                pack $topwin.toolbar.b$b -side $pos
            } else {
                puts "Error: unknown toolbar item \"$b\""
            }
        }
    }
    set pos "bottom"
    if { $toolbar_horiz } { set pos "right" }
    foreach b { Waves Simulate Netlist } {
        pack $topwin.toolbar.b$b -side $pos
    }
}

#
# Hide the toolbar, unpack the buttons, and remove any separators
#
proc toolbar_hide { { topwin {} } } {
    global toolbar_visible
    set toolbar_visible 0
    if {![winfo exists $topwin.toolbar]} {return}
    if {![winfo ismapped $topwin.toolbar]} {return}
    set tlist [ winfo children $topwin.toolbar ]
    foreach b $tlist {
        pack forget $b
        if { [ string match "$topwin.toolbar.sep*" $b ] == 1 } {
            destroy $b
        }
    }
    pack forget $topwin.toolbar
    set toolbar_visible 0
}


proc add_toolbuttons {{topwin {}}} {
  # toolbar_add FileNew {xschem clear schematic} "New Schematic" $topwin
  # toolbar_add FileNewSym {xschem clear symbol} "New Symbol" $topwin
  toolbar_add FileOpen "xschem load" "Open File" $topwin
  toolbar_add FileSave "save_door" "Save File" $topwin   ;# issue 1950: `xschem save`, or the sentence on a read-only sheet
  # toolbar_add FileMerge "xschem merge" "Merge File" $topwin
  toolbar_add FileReload {
      if {[alert_ "Are you sure you want to reload?" {} 0 1] == 1} {
        xschem reload
      }
    } "Reload File" $topwin
  toolbar_add EditUndo "xschem undo; xschem redraw" "Undo" $topwin
  toolbar_add EditRedo "xschem redo; xschem redraw" "Redo" $topwin
  toolbar_add EditCut "xschem cut" "Cut" $topwin
  toolbar_add EditCopy "xschem copy" "Copy" $topwin
  toolbar_add EditPaste "xschem paste" "Paste" $topwin
  toolbar_add EditDelete "xschem delete" "Delete" $topwin
  toolbar_add EditDuplicate "xschem copy_objects" "Duplicate objects" $topwin
  toolbar_add EditMove "xschem move_objects" "Move objects" $topwin
  toolbar_add EditPushSch "xschem descend -fallback" "Push schematic" $topwin
  toolbar_add EditPushSym "xschem descend_symbol" "Push symbol" $topwin
  toolbar_add EditPop "xschem go_back" "Pop" $topwin
  toolbar_add ViewRedraw "xschem redraw" "Redraw" $topwin
  # toolbar_add ViewZoomIn "xschem zoom_in" "Zoom In" $topwin
  # toolbar_add ViewZoomOut "xschem zoom_out" "Zoom Out" $topwin
  # toolbar_add ViewZoomBox "xschem zoom_box" "Zoom Box" $topwin
  toolbar_add ViewToggleColors {
     xschem toggle_colorscheme
  } "Toggle Color Scheme" $topwin
  toolbar_add ToolInsertSymbol "xschem place_symbol" "Insert Symbol" $topwin
  toolbar_add ToolInsertText "xschem place_text" "Insert Text" $topwin
  toolbar_add ToolInsertWire "xschem wire" "Insert Wire" $topwin
  toolbar_add ToolInsertLine "xschem line" "Insert Line" $topwin
  toolbar_add ToolInsertRect "xschem rect" "Insert Rectangle" $topwin
  toolbar_add ToolInsertPolygon "xschem polygon" "Insert Polygon" $topwin
  toolbar_add ToolInsertArc "xschem arc" "Insert Arc" $topwin
  toolbar_add ToolInsertCircle "xschem circle" "Insert Circle" $topwin
  toolbar_add ToolSearch property_search "Search" $topwin
  toolbar_add ToolJoinTrim "xschem trim_wires" "Join/Trim Wires" $topwin
  toolbar_add ToolBreak "xschem break_wires" "Break wires at selected\ninstance pin intersections" $topwin
  toolbar_add Netlist { xschem netlist -erc } "Create netlist" $topwin
  toolbar_add Simulate "simulate_from_button" "Run simulation" $topwin
  toolbar_add Waves { waves } "View results" $topwin
}

proc pack_tabs {} {
  global toolbar_horiz
  if {[winfo exists .toolbar] && [winfo ismapped .toolbar] } {
    if { $toolbar_horiz == 1 } {
      pack .tabs  -fill x -side top -after .toolbar
    } else {
      pack .tabs  -fill x -side top -before .toolbar
    }
  } else {
    pack .tabs  -fill x -side top -before .drw
  }
}

# Flip the current window between editable and read-only (file-protected) mode.
# The engine refreshes the window title to show/clear the "(read-only)" marker.
# The mode change is recorded to the action log (CIW / Xschem.log) so a session
# replays it; the bare 'xschem set readonly' does not self-log, so replay is safe.
proc toggle_readonly {} {
  set v [expr {[xschem get readonly] ? 0 : 1}]
  xschem set readonly $v
  xschem log_action "xschem set readonly $v"
  ## issue 1950: the status line of a refused Save of this sheet is about the
  ## mode this entry has just changed
  catch {save_readonly_clear}
}

# ISSUE 1950 -- FILE > SAVE ON A READ-ONLY SHEET SAYS THE CURE. A block made
# editable, edited, then made read-only again (Edit > Make Read Only): File >
# Save and the toolbar raised `xschem save: schematic is read-only (use 'saveas'
# to write a copy)` into Tk's error box, which cuts a line off after 45
# characters, and Ctrl-s wrote nothing and said nothing. The user's ruling of
# 7 December 2026: "A sentence that names Edit > Make Editable. In place of the
# raw error."
#
# save_readonly_sentence [prefix] is the ONE author of the words: the command
# `xschem save` raises with them (scheduler.c; a script must not take a sheet
# that was not saved for one that was), and the doors of the window say them
# without a raise through save_readonly_say: File > Save (menu_action_logged),
# the toolbar and the tab menu's Save (save_door), Ctrl-s (callback.c).
# The menu entries are quoted as the menus print them: on a read-only window
# the Edit menu's entry reads `Make Editable` (edit_menu_post), the
# File menu's rows are `Save` and `Save as` (src/actions.csv).
proc save_readonly_sentence {{prefix {}}} {
  set name {This sheet}
  catch {
    set f [xschem get schname]
    if {$f ne {}} { set name "'[file tail $f]'" }
  }
  return "${prefix}$name is read-only, so it was not saved; its unsaved edits are\
 still in the window. Make it editable first (Edit > Make Editable), then save\
 it (File > Save). To write a copy under another name instead: File > Save as.\
 Nothing was changed."
}
# Is the sheet shown the card's case: read-only AND holding unsaved edits? A
# read-only sheet with no unsaved edit (every block a user descends into in
# browse mode) is not: its doors do what they did before issue 1950.
proc save_readonly_case {} {
  set ro 0 ; set mod 0
  catch {set ro [xschem get readonly]}
  catch {set mod [xschem get modified]}
  return [expr {$ro eq {1} && $mod ne {} && $mod ne {0}}]
}
# Say it where the user is: the Command window and the log (the notice channel),
# and the status line of the window, held so the next readout does not eat it.
# The status line NAMES THE SHEET it is about, as the sentence does: the tabs of
# a window share one status line, and the tab menu's Save of another tab says
# it over the tab in front. `save_readonly_status` keeps the words, so that
# save_readonly_clear takes down exactly that line and no other.
# Answers the sentence. Never raises.
proc save_readonly_say {} {
  set msg [save_readonly_sentence]
  catch {::xschem::notify $msg -short {read-only: not saved}}
  set name {This sheet}
  catch {set f [xschem get schname] ; if {$f ne {}} { set name "'[file tail $f]'" }}
  ## the way out FIRST and the sheet's name LAST (the closing pass): the status
  ## line is one label that cuts what does not fit at its end, so a long file
  ## name is what is cut, never the cure (row V11, a name of 40 characters)
  set ::save_readonly_status "NOT saved: Edit > Make Editable first, then File > Save (read-only: $name)"
  catch {xschem statusmsg -hold $::save_readonly_status}
  return $msg
}
# The status line of a refused Save is taken down when it has stopped being
# true: by a save that worked (the `save` branch of the dispatcher, Ctrl-s) and
# by Edit > Make Editable / Make Read Only (toggle_readonly). Only when the
# status line still reads those words.
proc save_readonly_clear {} {
  if {![info exists ::save_readonly_status]} { return {} }
  set now {}
  catch {set now [xschem get statusmsg]}
  if {$now eq $::save_readonly_status} { catch {xschem statusmsg { }} }
  unset -nocomplain ::save_readonly_status
  return {}
}
# The Save of a door of the window that is not the File menu's entry (the
# toolbar, the tab menu): `xschem save`, or the sentence on a read-only sheet
# that holds unsaved edits.
proc save_door {} {
  if {[save_readonly_case]} { save_readonly_say ; return }
  xschem save
}

# Modal "this view is read-only" notice — the Tcl twin of callback.c readonly_block(),
# for edit actions driven from Tcl (e.g. Create Instance, issue 0051) that the C
# keyboard guard never sees. Same wording so the two surfaces stay identical.
proc readonly_notice {} {
  if {![info exists ::has_x] || !$::has_x} return
  tk_messageBox -type ok -icon info -parent [xschem get topwindow] \
    -title {Read-only view} \
    -message "View is Read Only.\n\nUse Edit > Make Editable to enable editing."
}

# Read-only property VIEW (user ruling 2026-11-12). On a read-only sheet a property form
# still lets you type -- trying values is useful (issue 0051) -- but nothing can be
# applied, and the form must SAY so where you are looking: ro_view_mark <form> puts a
# red banner across its top and tints every text field rose. OK/Apply are disabled by
# each form; its own read-only block calls this.
proc ro_view_bg {} { return #ffe4e4 }
proc ro_view_mark {top {msg {Read-only: changes cannot be applied}}} {
  if {![winfo exists $top]} return
  if {![winfo exists $top.robanner]} {
    label $top.robanner -text $msg -bg #c62828 -fg white -anchor center -pady 3
    catch {$top.robanner configure -font slickPropLabel}
    set first [lindex [pack slaves $top] 0]
    if {$first ne {}} {
      pack $top.robanner -side top -fill x -before $first
    } else {
      pack $top.robanner -side top -fill x
    }
  }
  ro_view_tint $top
}
# Tint the text fields under <root>; call again after the form rebuilds its fields.
proc ro_view_tint {root} {
  if {![winfo exists $root]} return
  set todo [list $root]
  while {[llength $todo]} {
    set w [lindex $todo 0]
    set todo [lrange $todo 1 end]
    lappend todo {*}[winfo children $w]
    if {[winfo class $w] in {Entry Text Spinbox}} { catch {$w configure -background [ro_view_bg]} }
  }
}

# Issue 0845, RULED by the user 2026-08-26: the three reopen doors -- Open Most Recent
# (Ctrl+Shift+O), Open Last Closed (Ctrl+Shift+T) and File > Open Recent -- KEEP opening
# read-only. That default is ratified. What was not acceptable is how quietly it happened:
# the ONLY surface that said so was the window title, and a title bar is the one thing a
# person never reads. A whole session of netlist / run / annotate went by on a read-only
# design, and it took an action-log trace to find out.
#
# So the door announces itself, through the house channel (CIW pane, durable log, and the
# short form in the statusbar). Deliberately NOT latched with `-once`: the fact worth
# saying is which window you are in NOW, not that the rule exists. Called from the single
# read-only convergence point in scheduler.c, and only for an INTERACTIVE (-gui) open, so
# scripted loads and action-log replays stay silent.
#
# ⚠ THE SENTENCE IS THE USER'S, VERBATIM, AND IT IS SHORT ON PURPOSE. The first
# version explained the whole rule -- which three doors do this, and why -- and the
# user's verdict on reading it was "full line is too much". A notice fired on EVERY
# reopen, EVERY session, is read once and skimmed forever; length is what turns it
# from a fact into noise. So: what happened, and what to do about it. Nothing else.
#
# That is also why `-menu`/`-command` are NOT passed. They are text-only options
# (src/ciw.tcl xschem::notify appends " Fix: <menu>." and " CIW command: <cmd>" to
# the rendered line) and they were most of the length that was objected to. The
# remedy lives INSIDE the sentence instead, which is the same information in half
# the words. Do not "restore" them here -- that silently re-lengthens the line.
#
# The filename is deliberately gone with them: the notice fires at the instant you
# open the thing, so the name it would repeat is the name you just picked.
# A one-word window census, for the user to type in the CIW at the moment something
# looks wrong.
#
# The waveform-viewer-vs-design confusion (issues 0647, 0840, 0844) is a RACE: the user
# gets a different arrangement every run -- viewer on top, viewer absent, a window that
# shows waveforms until it is clicked -- and prose written after the fact cannot say
# which toplevel was where, which one held which cellview, or what the stacking was.
# This writes the arrangement into the action log they are ALREADY producing, as `#= `
# non-replayable comments, so a bug report can carry evidence instead of memory.
#
# ⚠ NOT gated on a debug flag, unlike wviewer::diag's WVDIAG. A diagnostic you must set
# an environment variable to reach is one you will not have set on the run that finally
# reproduced the thing -- which is exactly what happened to WVDIAG on three sittings.
# It costs nothing until it is typed.
proc window_report {{tag {}}} {
  set cwp {} ; catch {set cwp [xschem get current_win_path]}
  set cn  {} ; catch {set cn  [xschem get current_name]}
  set ro  ?  ; catch {set ro  [xschem get readonly]}
  set out [list "window_report $tag current_win_path='$cwp' current_name='$cn' readonly=$ro"]
  # `wm stackorder .` lists MAPPED toplevels bottom-to-top; an unmapped one is absent
  # from it, which is itself worth seeing, so the two lists are gathered separately and
  # a window missing from the stack prints `stack=-` rather than being dropped.
  set order {} ; catch {set order [wm stackorder .]}
  set tops  {} ; catch {set tops [concat . [winfo children .]]}
  foreach t $tops {
    set cls {} ; if {[catch {winfo class $t} cls]} continue
    if {$t ne {.} && $cls ne {Toplevel}} continue
    set st ? ; catch {set st [wm state $t]}
    set g  ? ; catch {set g  [wm geometry $t]}
    set ti ? ; catch {set ti [wm title $t]}
    # ⚠ `wm state` IS TK'S OWN RECORD. The user hit runs where the census listed a
    # waveform window they could not see anywhere, and the question "does the X SERVER
    # agree this window exists and is on screen" is not answerable from `wm state`
    # alone. Three more facts, all cheap, all from a different source:
    #   id   -- the X window id, so the server's own tree can be cross-checked against
    #           this line afterwards (xwininfo -id <id>) instead of guessed at;
    #   map  -- winfo ismapped, which follows the server's MapNotify rather than Tk's
    #           intent, so `normal`+map=0 is a window Tk believes in and X does not;
    #   OFF-SCREEN -- because a window parked past the screen edge is invisible while
    #           every other field on this line looks perfectly healthy. Measured: a
    #           viewer at +3930+665 sized 1110x790 on a 5120x1440 screen has its bottom
    #           edge at 1455, i.e. under the taskbar and off the display.
    set id ? ; catch {set id [winfo id $t]}
    set mp ? ; catch {set mp [winfo ismapped $t]}
    set off {}
    if {[scan $g {%dx%d+%d+%d} gw gh gx gy] == 4} {
      set sw [winfo screenwidth $t]
      set sh [winfo screenheight $t]
      if {$gx + $gw > $sw || $gy + $gh > $sh || $gx < 0 || $gy < 0} {
        set off [format { OFF-SCREEN(right=%d bottom=%d screen=%dx%d)} \
                   [expr {$gx + $gw}] [expr {$gy + $gh}] $sw $sh]
      }
    }
    set z [lsearch -exact $order $t]
    lappend out [format {  %-10s stack=%-3s %-10s map=%-2s %-20s %-11s '%s'%s} \
      $t [expr {$z < 0 ? {-} : $z + 1}] $st $mp $g $id $ti $off]
  }
  # ⚠ THE FILE, NOT THE PANE. A census is SEVEN lines and the viewer takes two of them
  # 700ms apart, so a plain `log_action` -- which MIRRORS file -> pane (src/util.c
  # log_action_echo, one way) -- put fourteen lines of forensics into the user's CIW
  # every time a waveform window opened. That is where this instrument was read from
  # WRONG: the durable log is where a census is useful (it can be diffed against a
  # later one, and the user hands over /tmp/Xschem.log.N after the fact), the pane is
  # where it is only noise. `-noecho` writes the identical line to the file and skips
  # the mirror (log_action_noecho, util.c:517), and it still sets actionlog_cmd_logged,
  # so the -reset/-emitted gate below reads exactly as it did before.
  #
  # The direct echo stays as the FALLBACK for the case the log cannot take it at all --
  # no --logdir, or a --pipe session -- where the file write is a no-op and a silently
  # dropped census would be worse than a noisy one. Same gate libmgr::open_view uses.
  foreach l $out {
    set done 0
    catch {
      xschem log_action -reset
      xschem log_action -noecho "#= $l"
      set done [xschem log_action -emitted]
    }
    if {!$done} { catch {ciw_echo $l} }
  }
  return [llength $out]
}

proc reopen_readonly_notice {{name {}}} {
  # `name` is unused -- kept in the signature because scheduler.c passes the loaded
  # path and a future recipient (a per-window sink) would want it. See the note above
  # for why the sentence does not spend words on it.
  catch {
    ::xschem::notify {Opened Read-Only. Use Edit > Make Editable (Ctrl-2) if needed} \
      -short {opened read-only}
  }
  return
}

# Shown when instance creation is attempted on a symbol view (single source of the
# message: used by the C symbol_view_block() early-exit for the insert-symbol keys and
# by the Create Instance form's ciform::open guard). A symbol holds only pins + artwork.
proc symbol_view_notice {} {
  if {![info exists ::has_x] || !$::has_x} return
  tk_messageBox -type ok -icon info -parent [xschem get topwindow] \
    -title {Symbol view} \
    -message "This is a symbol view — it holds only pins and artwork.\n\nInstances can only be placed in a schematic."
}

# -postcommand for each window's Edit menu. Read-only is per-window, so this runs
# every time the Edit menu is posted and reflects the CURRENT window's state:
#  - greys out the object-mutating entries when the view is read-only (navigation,
#    clipboard-copy and select-all stay enabled), and
#  - flips the self-aware toggle between "Make Read Only" and "Make Editable".
# The C engine enforces the actual block (see readonly_block() in callback.c); the
# greying is just clear visual feedback so the disabled commands can't be invoked.
proc edit_menu_post {topwin} {
  set m $topwin.menubar.edit
  if {![winfo exists $m]} return
  set ro [xschem get readonly]
  set st [expr {$ro ? "disabled" : "normal"}]
  # entry labels that modify the current schematic/symbol (must match the menu)
  set edit_labels {
    Undo Redo Cut Paste Delete "Create Instance" "Duplicate objects"
    "Move objects" "Move objects stretching attached wires"
    "Move objects adding wires to connected pins"
    "Horizontal Flip in place selected objects"
    "Vertical Flip in place selected objects"
    "Rotate in place selected objects"
    "Vertical Flip selected objects"
    "Horizontal Flip selected objects"
    "Rotate selected objects"
    "Toggle Case"
  }
  foreach lbl $edit_labels {
    catch {$m entryconfigure $lbl -state $st}
  }
  # flip the read-only toggle label (found by its -command, so position-independent)
  set last [$m index end]
  for {set i 0} {$i <= $last} {incr i} {
    if {[catch {$m entrycget $i -command} cmd]} continue
    if {$cmd eq "toggle_readonly"} {
      # accelerators mirror cadence_style_rc: Ctrl-2 -> make editable (shown while
      # read-only), Ctrl-Shift-2 -> make read only (shown while editable).
      $m entryconfigure $i \
        -label       [expr {$ro ? "Make Editable" : "Make Read Only"}] \
        -accelerator [expr {$ro ? "Ctrl+2"        : "Ctrl+Shift+2"}]
      break
    }
  }
}

proc setup_tabbed_interface {} {
  global tabbed_interface toolbar_horiz has_x

  if { $tabbed_interface } {
    if { [info exists has_x] && ![winfo exists .tabs] } {
      frame .tabs -takefocus 0
      button .tabs.x0 -padx 2 -pady 0 -anchor nw -takefocus 0 \
          -text Main -command "xschem new_schematic switch .drw"
      bind .tabs.x0 <ButtonPress-3> {tab_context_menu %W}
      bind .tabs.x0 <ButtonPress-1> {swap_tabs %X %Y press}
      bind .tabs.x0 <ButtonRelease-1> {swap_tabs %X %Y release}
      button .tabs.add -padx 0 -pady 0  -takefocus 0 -text { + } \
          -command "xschem new_schematic create"
      pack .tabs.x0 .tabs.add -side left
      balloon .tabs.add {Create a new tab}
      pack_tabs
    }
  } else {
    destroy .tabs
  }
  if {$tabbed_interface} {
    set_tab_names
  }
  # update tabbed window close (X) function
  if {$tabbed_interface} {
    wm protocol . WM_DELETE_WINDOW main_window_close ;# issue 1720: see main_window_close
  # restore non tabbed window close function for main window
  } else {
    wm protocol . WM_DELETE_WINDOW {
      set old  [xschem get current_win_path]
      save_ctx $old
      restore_ctx .drw
      housekeeping_ctx
      xschem new_schematic switch .drw
      xschem exit closewindow
      # did not exit (user cancel) ... switch back
      restore_ctx $old
      housekeeping_ctx
      xschem new_schematic switch $old
    }
  }
}

proc delete_tab {path} {
  regsub {\.drw$} $path {} path
  destroy .tabs$path
}

# button press on a tab, drag onto another tab, release button --> swap
proc swap_tabs {x y what} {
  if {$what eq {press} } {
    # puts "From: [winfo containing $x $y]"
    set tctx::source_swap_tab [winfo containing $x $y]
    # puts $tctx::source_swap_tab
    set cond1 [regexp {\.tabs\.x} $tctx::source_swap_tab]
    if {$cond1} {
      button .tabs.mm -padx 2 -pady 0 -anchor nw -takefocus 0 -text [$tctx::source_swap_tab cget -text]
      bind . <B1-Motion> {
        place .tabs.mm -x  [expr {[getmousex .tabs]-[winfo width .tabs.mm]/2 }] -y 0
        # raise .tabs.mm
      }
    }
  } else {
    bind . <B1-Motion> {}
    place forget .tabs.mm
    destroy .tabs.mm
    # puts "To: [winfo containing $x $y]"
    set tctx::dest_swap_tab [winfo containing $x $y]
    if {[info exists tctx::source_swap_tab] && [info exists tctx::dest_swap_tab]} {
      set cond1 [regexp {\.tabs\.x} $tctx::source_swap_tab]
      set cond2 [regexp {\.tabs\.x} $tctx::dest_swap_tab]
      set cond3 [expr { $tctx::source_swap_tab ne $tctx::dest_swap_tab }]
      if { $cond1 && $cond2  && $cond3} {
        # puts "ok for swapping ctx"
        set tablist [pack slaves .tabs]
        set sourceidx [lsearch -exact $tablist $tctx::source_swap_tab]
        set destidx [lsearch -exact $tablist $tctx::dest_swap_tab]
        incr sourceidx
        incr destidx
        set following_source_tab [lindex $tablist $sourceidx]
        set following_dest_tab [lindex $tablist $destidx]
        # puts " $tablist  --> $following_source_tab   $following_dest_tab"
        pack $tctx::source_swap_tab -side left -before $following_dest_tab
        pack $tctx::dest_swap_tab -side left -before  $following_source_tab
      }
      set tctx::source_swap_tab {}
      set tctx::dest_swap_tab {}
    }
  }
}

proc prev_tab {} {
  global tabbed_interface
  if { !$tabbed_interface} { return}
  set currwin [xschem get current_win_path]
  regsub {\.drw} $currwin {} tabname
  if {$tabname eq {}} { set tabname .x0}
  regsub {\.x} $tabname {} number
  set found 0
  set next_tab $number
  set wrap_tab $number
  set highest -10000000
  set highest_all -10000000
  set xcoord [winfo rootx .tabs$tabname]
  for {set i 0} {$i < $tctx::max_new_windows} { incr i} {
    if { $i == $number} { continue}
    if { [winfo exists .tabs.x$i] } {
      set tab_coord  [winfo rootx .tabs.x$i]
      if {$tab_coord < $xcoord && $tab_coord > $highest} {
        set found 1
        set next_tab $i
        set highest $tab_coord
      }
      if {$tab_coord > $highest_all} {
        set highest_all $tab_coord
        set wrap_tab $i
      }
    }
  }
  if {$found == 0} { set next_tab $wrap_tab}
  .tabs.x$next_tab invoke
}

proc next_tab {} {
  global tabbed_interface
  if { !$tabbed_interface} {return}
  set currwin [xschem get current_win_path]
  regsub {\.drw} $currwin {} tabname
  if {$tabname eq {}} { set tabname .x0}
  regsub {\.x} $tabname {} number
  set found 0
  set next_tab $number
  set wrap_tab $number
  set lowest 10000000
  set lowest_all 10000000
  set xcoord [winfo rootx .tabs$tabname]
  for {set i 0} {$i < $tctx::max_new_windows} { incr i} {
    if { $i == $number} { continue}
    if { [winfo exists .tabs.x$i] } {
      set tab_coord [winfo rootx .tabs.x$i]
      if {$tab_coord > $xcoord && $tab_coord < $lowest} {
        set found 1
        set next_tab $i
        set lowest $tab_coord
      }
      if {$tab_coord < $lowest_all} {
        set lowest_all $tab_coord
        set wrap_tab $i
      }
    }
  }
  if {$found == 0} { set next_tab $wrap_tab}
  .tabs.x$next_tab invoke
}

proc set_tab_names {{mod {}}} {
  global tabbed_interface has_x dark_gui_colorscheme

  if {$dark_gui_colorscheme == 0} {
    set tab_color Palegreen
  } else {
     set tab_color DarkGreen
  }

  if {[info exists has_x] && $tabbed_interface } {
    set currwin [xschem get current_win_path]
    set currsch [xschem get schname]
    regsub {\.drw} $currwin {} tabname
    if {$tabname eq {}} { set tabname .x0}
    # A detached window (.x1, .x2 …) removes its tab button from .tabs on detach;
    # set_tab_names is still called (e.g. via set_modify) while that window is current,
    # so guard to avoid "invalid command name .tabs.x1". (issue 0042)
    if {[winfo exists .tabs$tabname]} {
      .tabs$tabname configure -text [file tail $currsch]$mod -background $tab_color
      # puts ".tabs$tabname --> name=[file tail $currsch]$mod"
      balloon .tabs$tabname $currsch
    }
    for { set i 0} { $i < $tctx::max_new_windows} { incr i} {
      # tctx::tab_bg is set by C when the first extra tab button is created
      # (scheduler.c).  If only real windows (no tab buttons) have been opened
      # yet, the variable is unset.  Guard so set_tab_names never throws a
      # "can't read tctx::tab_bg" error in that scenario. (issue 0043)
      if { [info exists tctx::tab_bg] && [winfo exists .tabs.x$i] && ($tabname ne ".x$i")} {
         .tabs.x$i configure -background $tctx::tab_bg
      }
    }
  }
}

# what:
#      STORE    : store tab
#      GET      : get most recent tab
#      PREVIOUS : get tab before most recent
#      CLEAR    : clear all entries
#      REMOVE   : remove specified tab
#      LIST     : get full queue of tabs
# win_path:
#      .drw: main window
#      .x1.drw, .x2.drw: additional tabs
#      if unspecified or empty set to current tab.
proc tab_queue {what {win_path {}}} {
  if {$win_path eq {}} {
    set win_path [xschem get current_win_path]
  }
  if {$what eq {STORE}} {
    # remove matching existing entries
    while {[set pos [lsearch -exact $tctx::tab_queue $win_path]] >= 0} {
      set tctx::tab_queue [lreplace $tctx::tab_queue $pos $pos]
    }
    lappend tctx::tab_queue $win_path
    return $win_path
  } elseif {$what eq {GET}} {
    return [lindex $tctx::tab_queue end]
  } elseif {$what eq {PREVIOUS}} {
    set tab [lindex $tctx::tab_queue end-1]
    if {$tab eq {}} {set tab {.drw}}
    return $tab
  } elseif {$what eq {CLEAR}} {
    set tctx::tab_queue {.drw}
    return {}
  } elseif {$what eq {REMOVE}} {
    set found 0
    if {$win_path ne {.drw}} { ;# do not allow to remove main tab
      # remove matching existing entries
      while {[set pos [lsearch -exact $tctx::tab_queue $win_path]] >= 0} {
        set found 1
        set tctx::tab_queue [lreplace $tctx::tab_queue $pos $pos]
      }
    }
    return $found
  } elseif {$what eq {LIST}} {
    return $tctx::tab_queue
  }
}

proc store_geom {win filename} {
  global tabbed_interface USER_CONF_DIR

  # issue 0840: a waveform viewer is built on an `untitled.sch` buffer, so
  # without this it stores its geometry in the slot every untitled scratch
  # buffer shares -- and the next File > New opens where the waveform window
  # was. wviewer::geom_key answers {} for every ordinary window, so this is
  # inert unless a viewer really owns $win.
  if {[llength [info commands ::wviewer::geom_key]]} {
    set _k {}
    catch {set _k [::wviewer::geom_key $win]}
    if {$_k ne {}} { set filename $_k }
  }

  # set geom [winfo width $win]x[winfo height $win]+[winfo rootx $win]+[winfo rooty $win]
  set geom [wm geometry $win]
  # puts "store_geom: geom=$geom"
  set geom_file $USER_CONF_DIR/geometry
  set geom_data {}
  if {$win eq {.} || $tabbed_interface eq 0} {
    if { [file exists $geom_file]} {
      set fd [ open $geom_file]
      while {[gets $fd line] >= 0} {
        if {[catch {
          if { [llength $line] == 2} {
            lassign $line f g
            set d {0}
          } elseif {[llength $line] == 3} {
            lassign $line f g d
          } else {
            continue
          }
          set f [rel_sym_path $f]
          set geom_array($f) [list $g $d]
        }]} continue
      }
      close $fd
    }
    set geom_array($filename) [list $geom [clock seconds]]

    set geom_data {}
    foreach i [array names geom_array] {
      append geom_data [list $i {*}$geom_array($i)] \n
    }
    # sort newest-first (field 2 = timestamp) so the cap below keeps the most recent entries
    set geom_data2 [lsort -stride 3 -decreasing -index 2 -integer $geom_data]

    set geom_data3 {}
    set j 0
    foreach {f g d} $geom_data2 {
      if {$j >= 100} break   ;# cap the geometry history at the 100 most-recent files (bounds file growth)
      append geom_data3 [list $f $g $d] \n
      incr j
    }

    set geom_data $geom_data3
    write_data $geom_data\n $geom_file
  }
}

proc set_geom {win {filename {}}} {
  global USER_CONF_DIR initial_geometry fullscreen
  set geom {}
  # issue 0840, the read half of store_geom's key swap. Without it the viewer
  # RESTORED `untitled.sch`'s geometry -- measured as pixel-for-pixel congruent
  # with the design window, so the schematic looked like it had been replaced.
  if {[llength [info commands ::wviewer::geom_key]]} {
    set _k {}
    catch {set _k [::wviewer::geom_key $win]}
    if {$_k ne {}} { set filename $_k }
  }
  if {$fullscreen ne 0} {return}
  if {[info exists initial_geometry]} {
    set geom $initial_geometry
  } else {
    # puts "set_geom: $win  $filename"
    set geom_file $USER_CONF_DIR/geometry
    if { [file exists $geom_file]} {

      set fd [open $geom_file]
      while {[gets $fd line] >= 0} {
        if { [llength $line] == 2} {
          lassign $line f g
          set d {}
        } elseif {[llength $line] == 3} {
          lassign $line f g d
        } else {
          continue
        }
        set f [rel_sym_path $f]
        set geom_array($f) [list $g $d]
      }
      close $fd

      if {$filename ne {} && [info exists geom_array($filename)]} {
        set geom [lindex $geom_array($filename) 0]
      }
    }
    set xmax [winfo screenwidth .]
    set ymax [winfo screenheight .]
    set n [scan $geom {%dx%d+%d+%d} x y dx dy]
    if {$n == 4} {
      # puts "xmax=$xmax, ymax=$ymax, x=$x, y=$y dx=$dx dy=$dy"
      # off screen or degenerate size (e.g. 1x1 saved while a compositor was
      # wedged — would restore an unusable window and re-save itself on close).
      # do not use.
      if { $dx > $xmax - 100 || $dy > $ymax - 100 || $x < 100 || $y < 100} {
        set geom {}
      }
    }
  }
  if {$geom ne {}} {
    # puts "set_geom: setting geometry of $win to $geom"
    wm geometry $win $geom
  }
  update
}

proc get_lastclosed {} {
  global USER_CONF_DIR

  set geom_file  $USER_CONF_DIR/geometry
  set ret {}
  if {[file exists $geom_file]} {
    set fd [open $geom_file]
    while {[gets $fd line] >= 0} {
      set ret [lindex $line 0]
      if {$ret eq {untitled.sch} || $ret eq {untitled.sym}} {
        continue
      }
      set ret [abs_sym_path $ret]
      if {[xschem check_loaded $ret] ne {}} {
        continue
      }
      if { $ret ne {}} {
        break
      }
    }
    close $fd
  }
  return $ret
}

# The reopen shortcut Ctrl+Shift+O (callback.c case 'O' + ControlMask, `xschem
# load -gui -lastopened`) resolves through here: the most recent entry that is
# not ALREADY open in some window.
#
# ⚠ issue 0839, two ways this used to answer wrongly:
#
#  1. AN EMPTY ELEMENT ALWAYS WON. `xschem check_loaded {}` reports "not
#     loaded", so a {} in the list satisfied the break and Ctrl+Shift+O issued
#     `xschem load {}`. It was reached exactly when the real first entry was
#     already open, which is why the failure looked intermittent -- reopening a
#     file you did NOT have open worked, reopening one you DID silently loaded
#     nothing. Measured list: {/…/tb_bandgap.sch {}}.
#  2. `foreach` LEAVES THE LOOP VARIABLE SET. With every entry already loaded the
#     loop never broke and the proc returned the LAST element -- a file that IS
#     open. The `set f {}` on entry looks like it covers this and does not:
#     foreach overwrites it on the first iteration.
#
# So: skip empties explicitly, and return from inside the loop so falling out of
# it can only mean "nothing suitable" -> {}. The caller must treat {} as "do
# nothing", NOT as a path (scheduler.c, same issue).
proc get_lastopened {} {
  foreach f $tctx::recentfile {
    if {$f eq {}} continue
    if {[xschem check_loaded $f] eq {}} {
      return $f
    }
  }
  return {}
}

## issue 1954 -- THE `already open` QUESTION FOR THE TWO NEW CASES: its words, and who is asked.
## Called from one place in the engine (already_open_ask, src/xinit.c) where a road opens a sheet
## that a window went down from into a block, or that the asking window itself holds while the
## open makes another window or tab. The OLDER case, another window or tab SHOWING the sheet, is
## asked by each road where it asked before the issue, for a hand and for a script alike, and since
## the ruling of 7 December with this same box and these same words (already_open_box, xinit.c).
##   f        the sheet being opened (its file)
##   showing  the sheet the window that holds it shows now
##   win      that window (.drw, .x1.drw, ...)
##   shown    1 when that window shows `f`, 0 when it went down from it
##   same     1 when that window is the one the open is asked from
## Answers `ok` (open it all the same) or `cancel` (open nothing). The box warns and prevents
## nothing: see doc/claude/issues/1954-*.md.
##
## WHO IS ASKED: A REQUEST THAT CAME THROUGH A DOOR A HAND USES, AND CARRIES ITS MARK. The door
## marks what it runs for the length of that run (`by_hand {script}` in Tcl; hand_mark_push and
## hand_mark_pop around a run in C), in the shape of issue 1930's typed_mark_on: the mark notes
## the file being read when it was set, and holds only while that is still the file being read.
## So a door whose handler reads a file with `source` does not make that file's text a hand's.
## Nothing is guessed from the interpreter's state: script text that calls a command itself -- a
## sourced file, --script, --command, a line on the pipe or the TCP port, an `after` body, a
## suite -- carries no mark, is not asked and gets what it got before issue 1954.
## THE DOORS MARKED:
##   keys and mouse buttons on a schematic window   the `callback` branch of the engine's dispatcher
##   the menus built from actions.csv, the palette  menu_action_logged, palette_run (action_registry.tcl)
##   the file dialog's roads                        ask_new_file() and the file dialog's arm of
##                                                  `xschem load_new_window` (File > Open, the toolbar's
##                                                  Open, File > Open in new window)
##   File > Open recent                             the entries built in setup_recent_menu's loop
##   Open most recent, Open last closed             the flags -lastopened and -lastclosed themselves, which
##                                                  only these shortcuts give (`xschem load`, `xschem
##                                                  load_new_window`): the flag is the mark
##   the Library Manager's Open                     libmgr::open_view
##   the file chooser's Open                        file_chooser_place, load_additional_files
##   the Hierarchy list's Sym and Sch buttons       hier_traversal
##   the cell view's buttons                        cellview_edit_item, cellview_edit_sym
##   Make symbol's open of the new symbol           make_symbol_dialog
##   a line typed in the Command window, and the    issue 1930's own mark (ciw_exec,
##   Execute TCL dialog                             tclcmd_ok_button): accepted here as it stands
proc hand_mark_push {} {
  if {[info exists ::hand_door_in]} { lappend ::hand_door_was [list $::hand_door_in] } else { lappend ::hand_door_was {} }
  set ::hand_door_in [info script]
}
proc hand_mark_pop {} {
  set was {}
  if {[info exists ::hand_door_was]} {
    set was [lindex $::hand_door_was end]
    set ::hand_door_was [lrange $::hand_door_was 0 end-1]
  }
  if {[llength $was]} { set ::hand_door_in [lindex $was 0] } else { unset -nocomplain ::hand_door_in }
}
## run `script` in the caller's scope as a request that came through a door a hand uses
proc by_hand {script} {
  hand_mark_push
  set rc [catch {uplevel 1 $script} r o]
  hand_mark_pop
  return -options $o $r
}
## SCRIPT TEXT HANDED IN LINE BY LINE (the second reader's S1). The pipe's reader
## (stdin_repl_read), the TCP port's (xschem_getdata) and the engine's evaluation of --command
## count themselves in and out around the line they evaluate; while the count is up no door's
## mark counts, so a line that gives a reopen flag (-lastopened, -lastclosed) or feeds a key
## through `xschem callback` is script text like any other and does not wait on the box. A key
## or a menu entry generated in a window from the event loop is a door as before.
proc script_text_in {} { incr ::script_text_depth }
proc script_text_out {} { incr ::script_text_depth -1 }
proc already_open_by_hand {} {
  if {[info exists ::script_text_depth] && $::script_text_depth > 0} { return 0 }
  set f [info script]
  if {[info exists ::hand_door_in] && $::hand_door_in eq $f} { return 1 }
  if {[info exists ::typed_by_hand_in] && $::typed_by_hand_in eq $f} { return 1 }
  return 0
}

proc already_open_words {f showing shown same} {
  set cell [file tail $f]
  set now [file tail $showing]
  if {$same} { set who {this tab or window} } else { set who {another tab or window} }
  if {$shown} {
    set head "$cell is already open in $who."
  } else {
    set head "$cell is already open in $who, which went down from it into a block and now shows $now."
  }
  append head "\n\nTwo tabs or windows on one sheet do not keep their unsaved edits apart. "
  append head "When one of them goes down into a block and comes back up, it shows the edits "
  append head "the other one made last, and its own can be gone, with nothing said."
  append head "\n\nTo be safe, edit this sheet in one of them only."
  append head "\n\nOK opens it all the same. Cancel opens nothing."
  return $head
}

proc already_open_question {f showing win shown same} {
  return [tk_messageBox -type okcancel -icon warning -title {Already open} \
            -parent [xschem get topwindow] -message [already_open_words $f $showing $shown $same]]
}

# Cadence-style hierarchy close: when closing/quitting while descended, walk UP the
# descend stack of the current window from the bottom, prompting per cell that needs
# attention (go_back's own per-level Save/No/Cancel dialog), then handle the top
# level. $action is "close" or "quit" (only affects wording). Returns 1 if the caller
# should proceed with the actual teardown, 0 if the user cancelled (abort, stay put).
# doc/claude/specs/descend_hierarchy_in_memory.md
proc hierarchy_close {action} {
  set ::hierarchy_close_no 0
  # Issue 1716 G1: Ctrl-Q / Ctrl-W pressed with Button-1 still held (or File > Quit during a
  # keyboard 'm' move) reach here with a fluid drag LIVE, whose shapes are committed on screen
  # while the sheet still reads clean. End it as its release would, so the prompts below ask about
  # it (end_live_fluid_drag() in src/callback.c).
  xschem end_live_drag
  # Walk up: each dirty intermediate level gets go_back's Save/No/Cancel prompt,
  # which saves (removes ~) or discards (removes ~) that cell, then ascends. A clean
  # level just ascends with no prompt. Cancel leaves currsch unchanged -> abort.
  while {[xschem get currsch] > 0} {
    set before [xschem get currsch]
    xschem go_back 1
    if {[xschem get currsch] >= $before} { return 0 } ;# user cancelled at this level
  }
  # Top level: the last cell that may need attention. Offer Save / No / Cancel.
  if {[xschem get modified]} {
    set cell [get_cell [xschem get schname] 0]
    set verb [expr {$action eq {quit} ? {quitting} : {closing}}]
    set ans [ask_save "Schematic \"$cell\" has unsaved changes.\n\nSave changes before $verb?"]
    if {$ans eq {}} { return 0 }                       ;# Cancel -> abort
    if {$ans eq {yes}} {
      xschem save
      # Yes, and the save did not happen (the file could not be written, "Save anyway?" was
      # declined, a Save As was cancelled): the sheet still reads modified, and the answer was
      # not "drop it". The close or quit stops here. It used to go on, and a Quit with no other
      # window open, or Ctrl-W, then dropped the sheet unasked (issue 1783; row Q4 of
      # tests/headless/test_close_other_window_1720.tcl).
      if {[xschem get modified]} { return 0 }
    } else {
      # discard -> drop the ~, if it is this window's and no other open window or tab still
      # relies on it. It used to be `xschem backup remove`, which removes it whoever needs it:
      # Ctrl-W answered No in a tab opened on an instance of an edited sheet took that sheet's
      # ~ away, and the sheet lost its edit at its next descend and return (issue 1720, row B8
      # of tests/headless/test_close_other_window_1720.tcl).
      xschem backup drop
      set ::hierarchy_close_no 1                       ;# the answer was No: read by quit_xschem
    }
  }
  return 1
}

# Ctrl-W: close the current schematic window/tab, walking up the hierarchy first.
proc close_schematic_window {} {
  if {![hierarchy_close close]} return
  xschem exit force   ;# prompts already handled above -> force skips the generic one
}

# Issue 1720 (the user's ruling of 2026-11-28): THE MAIN WINDOW ACTS ON ITS OWN SHEET. Its close
# button and its menus run commands that act on the CURRENT context, and the current context
# follows the pointer onto a canvas: from a separate window's canvas straight to the main window's
# title bar or menu bar the separate window was still current, so the main window's close button
# asked about and closed THAT window, and `File > Close schematic` in the main window's menu did
# the same. This makes the context the main window shows the current one: `.drw`, or with tabs the
# tab in front (`xschem get drw_front_win`). Returns the path that was current when it had to
# switch, {} otherwise. A busy context refuses the switch, as ever, and the answer is then {}.
# Bands C and P of tests/headless/test_close_other_window_1720.tcl.
proc main_window_current {} {
  set old [xschem get current_win_path]
  set front [xschem get drw_front_win]
  if {$old eq $front} { return {} }
  xschem new_schematic switch $front
  if {[xschem get current_win_path] ne $front} { return {} }
  return $old
}

# What a posted menu makes current: the window the menu belongs to ($win is that window's canvas;
# {} is the main window, see main_window_current). NOT while the current context has a copy riding
# the pointer (ui_state STARTCOPY, 64 in src/xschem.h): the window that holds a copy takes the
# pointer back only as a redraw (handle_window_switching(), src/callback.c), so a switch made
# here left the copy stranded in its window, and the clicks meant to place it acted on this
# window's sheet. The menu then acts on the window with the copy, as it did before issue 1720.
# The key door has the same limit (row Y9). Rows P5 and M4 of
# tests/headless/test_close_other_window_1720.tcl.
proc menu_window_current {{win {}}} {
  if {[xschem get ui_state] & 64} { return {} }
  if {$win eq {}} { return [main_window_current] }
  xschem new_schematic switch $win
  return {}
}

# The main window's close button with the tabbed interface on (the script of its window manager
# delete request). It used to be a bare `xschem exit closewindow`. If xschem is still running
# afterwards and the window that was current is still open, that window is current again, as it
# is after the same button with the tabbed interface off.
proc main_window_close {} {
  set old [main_window_current]
  xschem exit closewindow
  if {$old eq {}} return
  foreach w [xschem windows] {
    if {[lindex $w 0] eq $old} { xschem new_schematic switch $old; return }
  }
}

# Quit, after No at its own question for the window it was pressed in ($pressed): ask about every
# OTHER sheet, each once, by the engine's own question, and close the ones that agree. Returns 1
# when every one of them agreed (quit_xschem then closes $pressed unasked and exits). Returns 0
# when one was kept: the quit stops, $pressed stays with its edit, and its "~" is written again
# (hierarchy_close removed it at No). The main window's sheet is asked about last, without
# closing it (`xschem ask_unsaved`). Issue 1783 item 1.
proc quit_ask_others {pressed} {
  xschem new_schematic destroy_all keep:$pressed
  set agreed [expr {[xschem new_schematic ntabs] == ($pressed eq {.drw} ? 0 : 1)}]
  if {$agreed && $pressed ne {.drw}} {
    xschem new_schematic switch .drw
    # a busy context refuses the switch: an answer about another sheet is not the main
    # window's, so the quit stops with nothing dropped
    if {[xschem get current_win_path] eq {.drw}} { set agreed [xschem ask_unsaved] } else { set agreed 0 }
  }
  catch {xschem new_schematic switch $pressed}
  if {!$agreed} {
    if {[xschem get current_win_path] eq $pressed} { xschem backup write }
    return 0
  }
  return 1
}

proc quit_xschem { {force {}}} {
  global tabbed_interface

  # Issue 1924: QUIT ASKS FIRST. A window that is inside a walk of its hierarchy (a netlist,
  # a hierarchical print, a hierarchy list) is not closed, and Quit used to find that out
  # after `destroy_all` below had closed the other windows: a refused Quit left half of them
  # closed. Now nothing is closed and one line says what to do. A forced quit (a script
  # that asks for the end) is not asked. Rows Q of tests/headless/test_netlist_holds_window_1924.tcl.
  if {$force eq {} && [xschem get walk_hold] > 0} {
    if {[info commands winfo] ne {} && ([winfo exists .alert] || [grab current] ne {})} {
      ciw_echo "Quit: a window is busy, a dialog of the command under way in it is waiting\
 for its answer. Answer the dialog first, then quit." error
    } else {
      ciw_echo "Quit: a window is busy, a netlist, a print or a list of its hierarchy is\
 under way in it. Quit when that has ended." error
    }
    return
  }

  # Interactive quit (force not preset): walk up the current window's hierarchy with
  # per-cell prompts first. Only force the teardown when this is the sole window, so
  # any OTHER open windows still get their own unsaved-data prompt via destroy_all.
  if {$force eq {}} {
    set pressed [xschem get current_win_path]
    if {![hierarchy_close quit]} return
    # item 16: prompt to save any dirty ASE-L session before exit; a Cancel on
    # any aborts the quit. No-op when no ASE window is open (and when ase_window
    # is not loaded), so normal quit / other windows are unaffected.
    if {[info commands ase::ui::prompt_all_on_quit] ne {}} {
      if {![ase::ui::prompt_all_on_quit]} return
    }
    if {[xschem new_schematic ntabs] == 0} { set force force }
    # Issue 1783 item 1: QUIT ASKED TWICE about the window it was pressed in. hierarchy_close
    # has put its question for this window, and after No ("do not save") the sheet still reads
    # modified: with other windows or tabs open the unforced destroy_all below, or the `xschem
    # exit closewindow` after it, asked "UNSAVED data: want to exit?" for the same sheet again.
    # Now the others are asked first (quit_ask_others) and this window, already answered, is
    # closed last and only if every one of them agreed: a Cancel anywhere stops the quit and
    # this sheet stays, with its edit. Only after a real No, and only if this window is still
    # the current one (the ASE-L prompt above runs an event loop); otherwise the old flow
    # below asks as it always did. Band Q of tests/headless/test_close_other_window_1720.tcl.
    if {$force eq {} && $::hierarchy_close_no && [xschem get modified]
        && [xschem get current_win_path] eq $pressed} {
      if {![quit_ask_others $pressed]} return
      set force force
    }
  }
  xschem new_schematic destroy_all $force
  xschem new_schematic switch .drw
  if {[winfo exists .ins]} { .ins.bottom.dismiss invoke }
  set remaining [xschem exit closewindow $force]
  return $remaining
}

proc raise_dialog {parent window_path } {
  global file_dialog_loadfile component_browser_on_top
  foreach i ".dialog .graphdialog .load" {
    if {!$component_browser_on_top && [info exists file_dialog_loadfile ] &&
        $file_dialog_loadfile == 2 && $i eq {.load} } {
      continue
    }
    if {[winfo exists $i] && [winfo ismapped $i] && [winfo ismapped $parent] &&
        [wm stackorder $i isbelow $parent ]} {
      raise $i $window_path
    }
  }
}

proc set_old_tk_fonts {} {
  if {[info tclversion] <= 8.4} {
     set myfont {-*-helvetica-*-r-*-*-12-*-*-*-*-*-*-*}
     set mymonofont fixed
     option add *Button*font $myfont startupFile
     option add *Menubutton*font $myfont startupFile
     option add *Menu*font $myfont startupFile
     option add *Listbox*font $myfont startupFile
     option add *Entry*font $mymonofont startupFile
     option add *Text*font $mymonofont startupFile
     option add *Label*font $myfont startupFile
  }
}

proc every {interval script} {
    uplevel #0 $script
    after $interval [list every $interval $script]
}

## tcl context switching global namespace
namespace eval tctx {
  variable tctx
  variable i
  variable global_list
  variable global_array_list
  variable dialog_list
  variable tab_bg
  variable max_new_windows
  variable source_swap_tab
  variable dest_swap_tab
  variable colors
  variable tab_queue  {.drw} ;# list of last accessed tabs
}

## list of dialogs: when open do not perform context switching
## do not include .infotext as it is always open (in withdrawn mode)
set tctx::dialog_list { .ctxmenu .alert .sim .dialog .tclcmd .sl .dim }

proc no_open_dialogs {} {
  set res 1
  foreach tctx::i $tctx::dialog_list {
    if { [winfo exists $tctx::i] } {
      # puts "$tctx::i dialog open"
      set res 0
    }
  }
  return $res
}

## list of globals to save/restore on context switching
## EXCEPTIONS, not to be saved/restored:
## "textwindow_wcounter" should be kept unique as it is the number of open textwindows
## "viewdata_wcounter" should be kept unique as it is the number of open viewdatas
## "measure_id" should be kept unique since we allow only one measure tooltip in graphs
## "tabbed_interface"
## "open_in_new_window"
## "case_insensitive" case insensitive symbol lookup (on case insensitive filesystems only!)
## "dark_colors_save"
## "light_colors_save" restore default colors
## "menu_debug_var" there is only a global debug mode
## "debug_var" there is only a global debug mode
## "xschem_server_getdata" only one tcp listener per process
## "bespice_server_getdata" only one tcp listener per process
## "file_dialog_*" only one load_file_dialog window is allowed
## some file_chooser(...) vars
## close_ctxmenu_on_leave

set tctx::global_list {
 INITIALINSTDIR INITIALLOADDIR INITIALLOGDIR INITIALPROPDIR INITIALTEXTDIR PDK PDK_ROOT SKYWATER_MODELS
 SKYWATER_STDCELLS XSCHEM_LIBRARY_PATH add_all_windows_drives auto_hilight
 auto_hilight_graph_nodes autofocus_mainwindow auto_set_wire_bus autotrim_wires
 bespice_listen_port big_grid_points
 bus_replacement_char cadence_compat cadgrid cadlayers cadsnap cairo_font_name cairo_font_scale
 change_lw color_ps compare_sch constr_mv copy_cell crosshair_layer crosshair_size cursor_2_hook
 custom_label_prefix custom_token dark_colors dark_colorscheme dark_gui_colorscheme
 dim_bg dim_value disable_unique_names do_all_inst draw_crosshair draw_grid draw_grid_axes
 draw_window edit_prop_pos edit_prop_size edit_symbol_prop_new_sel editprop_sympath
 en_hilight_conn_inst enable_dim_bg enable_stretch env(PDK) env(PDK_ROOT)
 enter_text_default_geometry erc_open_net_is_error erc_shorted_output_is_error ev_precision
 file_chooser(regex) file_chooser(action) file_chooser(dirs)
 filetmp
 fix_broken_tiled_fill flat_netlist fullscreen gaw_fd gaw_tcp_address graph_autoload graph_bus
 graph_change_done graph_dialog_default_geometry graph_digital graph_legend graph_linewidth_mult
 graph_logx graph_logy graph_private_cursor graph_rainbow graph_schname graph_sel_color
 graph_sel_wave graph_selected graph_sort graph_unlocked graph_use_ctrl_key 
 graph_vlegend hide_empty_graphs
 hide_symbols incr_hilight incremental_select infix_interface infowindow_text intuitive_interface
 keep_symbols label_ride label_splits_wires launcher_default_program light_colors line_width
 linewidth_follows_snap
 live_cursor2_backannotate
 local_netlist_dir lvs_ignore lvs_netlist measure_text netlist_dir netlist_show netlist_type
 new_file_browser_depth new_file_browser_ext
 no_ask_save no_ask_simulate no_change_attrs nolist_libs noprint_libs only_probes
 orthogonal_wiring path pathlist persistent_command pin_rename_propagate
 preserve_unchanged_attrs prev_symbol ps_colors
 ps_paper_size rainbow_colors rotated_text search_case search_exact
 search_found search_schematic search_select search_value select_touch
 show_hidden_texts annot_show annot_voltage_layer show_infowindow show_infowindow_after_netlist simconf_default_geometry
 simconf_vpos simulate_bg snap_cursor snap_cursor_size spiceprefix split_files svg_colors
 svg_font_name sym_txt symbol symbol_width tabstop tclcmd_txt tclstop
 tctx::colors tctx::delay_flag tctx::hsize tctx::recentfile tctx::recentdirs
 tctx::selected_mode tctx::old_selected_mode tctx::old_selected_tok tctx::selected_tok
 tctx::rcode tctx::vsize tctx::tctx::retval tctx::retval_orig
 tclcmd_default_geometry text_line_default_geometry text_replace_selection text_tabs_setting
 textwindow_fileid textwindow_filename textwindow_w toolbar_horiz toolbar_list toolbar_visible
 top_is_subckt transparent_svg undo_type unselect_partial_sel_wires uppercase_subckt
 use_cursor_for_selection use_lab_wire use_label_prefix use_tclreadline user_wants_copy_cell
 verilog_2001 verilog_bitblast
 viewdata_fileid viewdata_filename viewdata_w wire_exit_stub xschem_libs xschem_listen_port zoom_full_center
}

## list of global arrays to save/restore on context switching
## will be saved as tctx::.drw_dircolor, tctx::.x1.drw_dircolor and so on
## EXCEPTIONS, not to be saved/restored:
## execute
## `ngspice::ngspice_data` IS DELIBERATELY NOT IN THIS LIST -- casemode item 5b
## fix round, doc/claude/specs/raw_case_mode.md section 13.7. It is no longer
## per-window Tcl state: it is a READ-TRACED LAZY VIEW owned by C (save.c,
## ngspice_data_arm). This list's restore arm below opens with
## `unset -nocomplain <arr>`, and an unset DESTROYS every trace on the variable
## (tcl 8.6.14, measured -- it is the same fact the whole design rests on), after
## which `array set` put back a frozen eager copy keyed only by the database's
## stored spellings. With the Tcl-side fold and `v(...)` rungs deleted (that is
## the point of item 5b), the schematic operating-point overlay then read `?` for
## EVERY node after one tab or window switch. Measured before and after.
## Per-window isolation, which the membership really did buy, is now enforced in C
## instead: the view answers only while the publishing database is reachable from
## the current context (nd_view_owned(), save.c).
set tctx::global_array_list {
  replace_key dircolor sim enable_layer
}

proc delete_ctx {context} {
  global has_x
  if {![info exists has_x]} {return}
  set tctx::tctx $context
  uplevel #0 {
    # puts "delete_ctx $tctx::tctx"
    array unset $tctx::tctx
    foreach tctx::i $tctx::global_array_list {
      regsub {::} $tctx::i {__} arr_name
      if { [array exists ${tctx::tctx}_$arr_name] } {
        array unset ${tctx::tctx}_$tctx::i
      }
    }
  }
}

proc restore_ctx {context} {
  global has_x
  if {![info exists has_x]} {return}
  # puts "restoring tcl context $context : semaphore=[xschem get semaphore]"
  set tctx::tctx $context
  array unset ::sim
  uplevel #0 {
    if { [ array exists tctx::$tctx::tctx ] } {
      # puts "restore_ctx tctx::$tctx::tctx"
      ## Cleanup these vars to avoid side effects from previous ctx
      unset -nocomplain gaw_fd
      foreach tctx::i $tctx::global_list {
        if { [info exists [subst tctx::$tctx::tctx]($tctx::i)] } {
          # puts "restoring:  $tctx::i"
          set $tctx::i [set [subst tctx::$tctx::tctx]($tctx::i)]
        }
      }
    }
    foreach tctx::i $tctx::global_array_list {
      unset -nocomplain $tctx::i
      regsub {::} $tctx::i {__} arr_name
      if { [array exists tctx::${tctx::tctx}_$arr_name] } {
        array set $tctx::i [array get [subst tctx::${tctx::tctx}_$arr_name]]
      }
    }
  }
}


# context is saved in array variable in tctx:: namespace.
# to get list of array names:
#   array names  tctx::.drw
#   array names  tctx::.x1.drw
#   .....
proc save_ctx {context} {
  global has_x
  if {![info exists has_x]} {return}
  # puts "saving tcl context $context : semaphore=[xschem get semaphore]"
  set tctx::tctx $context
  uplevel #0 {
    # puts "save_ctx $tctx::tctx"
    foreach tctx::i $tctx::global_list {
      if { [info exists $tctx::i] } {
        # puts "saving:  $tctx::i"
        set [subst tctx::$tctx::tctx]($tctx::i) [set $tctx::i]
      }
    }
    foreach tctx::i $tctx::global_array_list {
      if { [array exists $tctx::i] } {
        regsub {::} $tctx::i {__} arr_name
        array set [subst tctx::${tctx::tctx}_$arr_name] [array get $tctx::i]
      }
    }
  }
}

proc housekeeping_ctx {} {
  global has_x simulate_bg show_hidden_texts case_insensitive draw_window hide_symbols
  global netlist_type intuitive_interface file_chooser en_pin_select
  if {![info exists has_x]} {return}
  uplevel #0 {
  }
  # puts "housekeeping_ctx, path: [xschem get current_win_path]"
  xschem set hide_symbols $hide_symbols
  xschem set draw_window $draw_window
  xschem set en_pin_select $en_pin_select
  xschem set intuitive_interface  $intuitive_interface
  xschem case_insensitive $case_insensitive
  set_sim_netlist_waves_buttons
  .statusbar.7 configure -text $netlist_type
}

# callback that resets simulate button color at end of simulation
proc set_simulate_button {top_path win_path} {
  global simulate_bg execute has_x

  if {![info exists has_x]} return
  set current_win [xschem get current_win_path]
  set simvar tctx::${win_path}_simulate
  set sim_button $top_path.menubar

  # puts "current_win=|$current_win|"
  # puts "simvar=|$simvar|"
  # puts "win_path=|$win_path|"
  # puts "top_path=|$top_path|"
  # puts "sim_button=|$sim_button|"
  # puts "execute(exitcode,last)=|$execute(exitcode,last)|"

  if {![info exists execute(exitcode,last)]} {
    if { $current_win eq $win_path} {
      catch {$sim_button entryconfigure Simulate -background $simulate_bg}
    }
    set $simvar $simulate_bg
  } elseif { $execute(exitcode,last) == 0} {
    if { $current_win eq $win_path} {
      catch {$sim_button entryconfigure Simulate -background Green}
    }
    set $simvar Green
  } else {
    if { $current_win eq $win_path} {
      catch {$sim_button entryconfigure Simulate -background red}
    }
    set $simvar red
  }
}


# set simulate and netlist buttons on context change
proc set_sim_netlist_waves_buttons {} {
  global simulate_bg execute has_x

  if {![info exists has_x]} {return}
  set win_path [xschem get current_win_path]
  set top_path [xschem get top_path]

  set netlist_var tctx::${win_path}_netlist
  set sim_var  tctx::${win_path}_simulate
  set waves_var tctx::${win_path}_waves
  if {![info exists $netlist_var] || [set $netlist_var] eq $simulate_bg} {
    catch {$top_path.menubar entryconfigure Netlist -background  $simulate_bg}
  } else {
     catch {$top_path.menubar entryconfigure Netlist -background [set $netlist_var]}
  }

  if {![info exists $sim_var] || [set $sim_var] eq $simulate_bg} {
    catch {$top_path.menubar entryconfigure Simulate -background  $simulate_bg}
  } else {
    catch {$top_path.menubar entryconfigure Simulate -background [set $sim_var]}
  }

  if {![info exists $waves_var] || [set $waves_var] eq $simulate_bg} {
    catch {$top_path.menubar entryconfigure Waves -background  $simulate_bg}
  } else {
    catch {$top_path.menubar entryconfigure Waves -background [set $waves_var]}
  }
}

# these two routines are workarounds for broken remote desktop connection tools
# that do not correctly return mouse coordinates (%x, %y) on KeyPress events
proc getmousex {win} {
  set x [winfo pointerx $win]     ;# absolute mouse position in root window
  set originx [winfo rootx $win]  ;# absolute position of left window corner in root window
  set relx [expr {$x - $originx}] ;# mouse position relative to window origin
  return $relx
}
proc getmousey {win} {
  set y [winfo pointery $win]     ;# absolute mouse position in root window
  set originy [winfo rooty $win]  ;# absolute position of top window corner in root window
  set rely [expr {$y - $originy}] ;# mouse position relative to window origin
  return $rely
}

proc switch_window {parent topwin event window} {
  # puts "$parent $topwin $event $window"
  raise_dialog $parent $topwin

  if { $parent eq {.}} {
    if { $window eq $parent} {
      xschem callback .drw $event 0 0 0 0 0 0
      # Cadence-style window-activation log: this editor window is now active. Runs on
      # every FocusIn (so it also fires when focus RETURNS here after a CIW/LibMgr visit,
      # which the C switch_window's "already there" early-return would skip); the callback
      # above has switched xctx, so window_number is this window's. notify_window_active
      # dedupes. doc/claude/specs/window_numbering.md
      catch {notify_window_active [xschem get window_number]}
    }
  } else {
    if {$window eq $parent} {
      # send a fake event just to force context switching in callback()
      xschem callback $parent.drw $event 0 0 0 0 0 0
      catch {notify_window_active [xschem get window_number]}
    }
  }
}
proc show_bindkeys {} {
        global dark_colorscheme dim_value dim_bg
        if {[winfo exists .bk]} {wm deiconify .bk; raise .bk; return}
        toplevel .bk -bg {}
        # wm attributes .bk -fullscreen 1
        wm geometry .bk [winfo width .]x[winfo height .]+[winfo rootx .]+[expr {[winfo rooty .]+30}]

        # set save $dark_colorscheme
        # set dark_colorscheme 0
        # set dim_value 0.0
        # set dim_bg 0.0
        # xschem build_colors

        xschem preview_window create .bk
        xschem preview_window draw .bk [abs_sym_path bindkeys_cheatsheet.sym]

        # set dark_colorscheme $save
        # xschem build_colors

        bind .bk <ButtonPress> {xschem preview_window destroy .bk}
        bind .bk <KeyPress> {xschem preview_window destroy .bk}
        bind .bk <Expose> {xschem preview_window draw .bk }
        wm protocol .bk WM_DELETE_WINDOW {xschem preview_window destroy .bk}
}

# Replicate the user's canvas key/mouse bindings (e.g. those bound to the main
# .drw in cadence_style_rc) onto another window's canvas, so custom shortcuts work
# in new and detached windows too. The standard set_bindings have ALREADY run on
# $dst and tailored its per-window bindings — several of which bake $dst's own path
# into their body (e.g. <Expose>/<Enter>/<Leave> guard `{%W} eq {<canvas>}`, and
# <Control-Shift-Key-P> -> `command_palette <toplevel>`), NOT %W. So we must NOT copy
# any sequence $dst already binds, or we clobber those correct per-window bindings
# with $src's (the guards would never match; the palette would target $src). Only the
# user's EXTRA bindings — sequences set_bindings never touched — are carried over.
# (issue 0020) doc/claude/specs/multi_window_detach.md
proc clone_canvas_bindings {src dst} {
  if {[info commands winfo] eq {}} return ;# --nogui: no Tk, nothing to copy
  if {![winfo exists $src] || ![winfo exists $dst] || $src eq $dst} return
  foreach seq [bind $src] {
    if {[bind $dst $seq] ne {}} continue ;# keep dst's own per-window binding
    # A command mode may be holding this slot on $src (cmdmode.tcl, ordering note):
    # copy what the slot holds underneath the mode, which may be nothing.
    set script [bind $src $seq]
    catch {set script [cmdmode::pristine $src $seq $script bind_seq_spelling]}
    if {$script eq {}} continue
    bind $dst $seq $script
  }
}

# Tk's own spelling of a binding sequence, the one `bind` lists it under
# (`<ButtonPress-1>` is listed as `<Button-1>`). Asked of Tk itself, on a binding
# tag that belongs to no widget, so nothing on screen is touched. A sequence Tk
# does not accept is answered unchanged.
proc bind_seq_spelling {seq} {
  set tag __xschem_seq_spelling
  if {[catch {
    foreach q [bind $tag] { bind $tag $q {} }
    bind $tag $seq {#}
    set r [lindex [bind $tag] 0]
    bind $tag $r {}
  }]} { return $seq }
  return $r
}

# Keep a newly-opened schematic window to a sane size. Only acts when the window
# comes up near-fullscreen (e.g. a stale maximized geometry restored from
# ~/.xschem/geometry, or a window manager that maximizes new toplevels) — a window
# already a reasonable size is left exactly as set_geom placed it. Detects the
# actual display from $win's screen; the width is capped so the window can't span a
# multi-monitor X screen. Tunable via ::new_window_size_frac (fraction of screen
# width, default 0.5 = "half the display"). doc/claude/specs/multi_window_detach.md
proc size_new_window {win} {
  if {![winfo exists $win]} return
  # Try now, and once more after the window is actually mapped. Some WMs maximize a
  # new toplevel only AFTER it is created, so the immediate `winfo width` is still the
  # requested size, not the maximized one — the immediate check would see a "small"
  # window and no-op, leaving it fullscreen (issue 0026). The <Map> handler is one-shot
  # (it removes itself) so a later USER resize is never overridden.
  _size_new_window_apply $win
  bind $win <Map> [list apply {{w} {
    if {[winfo exists $w]} { bind $w <Map> {}; after idle [list _size_new_window_apply $w] }
  }} $win]
}

# The actual clamp: only acts when the window is hogging (near-)the whole screen; a
# window already a reasonable size is left exactly as set_geom placed it.
proc _size_new_window_apply {win} {
  if {![winfo exists $win]} return
  set frac 0.5
  if {[info exists ::new_window_size_frac]} { set frac $::new_window_size_frac }
  update idletasks
  if {![winfo exists $win]} return
  set sw [winfo screenwidth $win]
  set sh [winfo screenheight $win]
  if {[winfo width $win] <= int($sw * 0.9) && [winfo height $win] <= int($sh * 0.9)} return
  set w [expr {int($sw * $frac)}]
  if {$w > 1800} { set w 1800 }   ;# don't straddle monitors on a wide X screen
  set h [expr {int($sh * 0.85)}]
  wm geometry $win ${w}x${h}+60+60
}

# Issue 1720 (the user's ruling of 2026-11-28): A KEY ACTS ON THE WINDOW IT IS TYPED IN, also a key
# this file or an rc file binds on the canvas itself. Such a binding never reaches the engine's
# event entry, where the same rule lives for every other key (handle_window_switching(),
# callback.c): the Cadence-style profile binds many (i, q, X, Ctrl-X, Ctrl-N ...), each acting on
# the current context, and the current context follows the pointer, not the keyboard.
# So every schematic canvas carries this binding tag ahead of its own bindings; its one binding
# makes the context the canvas shows current (`xschem callback_key_window`) and lets the key go on.
# It stands AFTER the waveform viewer's key door (wviewer::key_door_tag): a key the viewer takes
# never gets here. A viewer's own canvas does not carry it (wviewer::strip_bindings takes it off
# with its own tag); a key the viewer's filter hands to the engine is settled there.
# Rows Y6 (the binding) and Y10 (its place in the tag list) of
# tests/headless/test_close_other_window_1720.tcl.
proc key_window_tag {} { return XschemKeyWindow }
proc key_window_attach {cv} {
  if {[info commands bindtags] eq {} || ![winfo exists $cv]} { return 0 }
  set tag [key_window_tag]
  if {[bind $tag <KeyPress>] eq {}} { bind $tag <KeyPress> {catch {xschem callback_key_window %W}} }
  set tags [bindtags $cv]
  if {[lsearch -exact $tags $tag] < 0} {
    set i 0
    if {[info commands ::wviewer::key_door_tag] ne {}} {
      set i [expr {[lsearch -exact $tags [wviewer::key_door_tag]] + 1}]
    }
    bindtags $cv [linsert $tags $i $tag]
  }
  return 1
}
proc key_window_detach {cv} {
  if {[info commands bindtags] eq {} || ![winfo exists $cv]} { return 0 }
  set tags [bindtags $cv]
  set i [lsearch -exact $tags [key_window_tag]]
  if {$i < 0} { return 0 }
  bindtags $cv [lreplace $tags $i $i]
  return 1
}

proc set_bindings {topwin} {
global env has_x OS autofocus_mainwindow hi_descend_key
  ###
  ### Tk event handling
  ###

  if {($OS== "Windows" || [string length [lindex [array get env DISPLAY] 1] ] > 0 ) && [info exists has_x]} {
    set parent [winfo toplevel $topwin]
    # puts "set_binding: topwin=$topwin, parent=$parent"

    bind $parent <Expose> "if {{%W} eq {$parent}} {raise_dialog $parent $topwin}"
    bind $parent <Visibility> [list raise_dialog $parent $topwin]

    # Context switch.
    bind $parent <FocusIn> "
      switch_window $parent $topwin %T %W
      # focus $topwin ;# propagate focus to canvas
    "

    bind $topwin <Leave> "
      if {{%W} eq {$topwin}} {
        xschem callback %W %T %x %y 0 0 0 %s
        graph_show_measure stop
      }
    "

    bind $topwin <Expose> "if {{%W} eq {$topwin}} {xschem callback %W %T %x %y 0 %w %h %s}"

    # Multi-window anim (Phase D): re-arm THIS window's net-highlight tick when its canvas becomes
    # viewable again (deiconified / unobscured after being withdrawn). The D2 visibility gate stops
    # the tick on a non-viewable canvas; without this re-arm an iconify+restore would leave the
    # animation frozen until the next highlight/style edit. Use %W (not a captured $topwin) so
    # clone_canvas_bindings copies it verbatim to each detached canvas and it still targets the
    # right window. net_hilight_anim_update is gated (no-op unless that window animates & is shown).
    bind $topwin <Visibility> {+net_hilight_anim_update %W}

    # transform mousewheel events into button4/5 events
    if {[info tclversion] > 8.7} {
      bind $topwin <MouseWheel> {
        if {%D > 0} {
          xschem callback %W 4 %x %y 0 4 0 %s
        } else {
          xschem callback %W 4 %x %y 0 5 0 %s
        }
      }
    }

    bind $topwin <Double-Button-1> "xschem callback %W -3 %x %y 0 %b 0 %s"
    bind $topwin <Double-Button-2> "xschem callback %W -3 %x %y 0 %b 0 %s"
    bind $topwin <Double-Button-3> "xschem callback %W -3 %x %y 0 %b 0 %s"
    bind $topwin <Configure> "xschem callback %W %T %x %y 0 %w %h 0"
    if {$autofocus_mainwindow} {
      bind $topwin <ButtonPress> "focus $topwin; xschem callback %W %T %x %y 0 %b 0 %s"
    } else {
      bind $topwin <ButtonPress> "focus $topwin; xschem callback %W %T %x %y 0 %b 0 %s"
    }
    bind $topwin <ButtonRelease> "xschem callback %W %T %x %y 0 %b 0 %s"

    #### test: show keybindings
    bind $topwin <KeyPress> "
      if {{%K} eq {Escape}} { destroy .ctxmenu }
      xschem callback %W %T %x %y %N 0 0 %s"
    # Command palette (UI layer): more-specific binding pre-empts the generic
    # <KeyPress> above, so this never reaches the C keysym dispatcher.
    bind $topwin <Control-Shift-Key-P> "command_palette $parent; break"
    # hi_descend on the default key (E): a more-specific binding pre-empts the generic
    # <KeyPress>, so plain E opens the human-interface descend dialog instead of the C
    # descend. The body is window-agnostic (acts on the focused context) so it is correct
    # on every canvas and survives clone_canvas_bindings. Remap via hi_descend_set_key.
    # doc/claude/specs/hi_descend.md
    if {$hi_descend_key ne {}} { bind $topwin <Key-$hi_descend_key> [hi_descend_keybind_script] }
    # (Phase-2 per-key Tcl accelerators were retired at 3d.5a/b: every key goes
    # through the generic <KeyPress> -> C input-binding table; remap via
    # `xschem bind` or keybindings.csv.)
    bind $topwin <KeyRelease> "xschem callback %W %T %x %y %N 0 0 %s"
    # A key typed here while a waveform viewer's context is the current one and
    # the pointer rests in that viewer is the viewer's, whatever this canvas
    # binds for it: a binding tag placed before the canvas's own asks first
    # (wviewer::key_door, src/wave_viewer.tcl, where the reasons are).
    if {[info commands ::wviewer::key_door_attach] ne {}} { wviewer::key_door_attach $topwin }
    # a key acts on the window it is typed in, canvas-level bindings included (issue 1720)
    key_window_attach $topwin
    if {$autofocus_mainwindow} {
      bind $topwin <Motion> "focus $topwin; xschem callback %W %T %x %y 0 0 0 %s"
    } else {
      bind $topwin <Motion> "xschem callback %W %T %x %y 0 0 0 %s"
    }
    bind $topwin <Enter> "
      if {{%W} eq {$topwin}} {
        if {\[winfo exists .ins\]} {
          set file_chooser(enter) 1 ;# so first time mouse enters file chooser current file will be shown
        }
        if {\$close_ctxmenu_on_leave} {destroy .ctxmenu}
        if {\$autofocus_mainwindow} {focus $topwin}
        xschem callback %W %T %x %y 0 0 0 0
      }
    "
    bind $topwin <Unmap> " wm withdraw .infotext; set show_infowindow 0 "

    # on Windows Alt key mask is reported as 131072 (1<<17) so build masks manually with values passed from C code
    if {$OS == "Windows" } {
      bind $topwin <Mod4-KeyPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$Mod4Mask}]}
      bind $topwin <Shift-Mod4-KeyPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$ShiftMask + $Mod4Mask}]}
      bind $topwin <Control-Mod4-KeyPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$ControlMask + $Mod4Mask}]}
      bind $topwin <Alt-Mod4-KeyPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$Mod1Mask + $Mod4Mask}]}
      bind $topwin <Mod4-KeyPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$Mod4Mask}]}
      bind $topwin <Alt-ButtonPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$Mod1Mask}]}
      bind $topwin <Control-Alt-ButtonPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$ControlMask + $Mod1Mask}]}
      bind $topwin <Shift-Alt-ButtonPress> {xschem callback %W %T %x %y 0 %b 0 [expr {$ShiftMask + $Mod1Mask}]}
      bind $topwin <Alt-Motion> {xschem callback %W %T %x %y 0 0 0 [expr {$Mod1Mask+%s}]}
      bind $topwin <Alt-KeyPress> {xschem callback %W %T %x %y %N 0 0 [expr {$Mod1Mask}]}
      bind $topwin <Control-Alt-KeyPress> {xschem callback %W %T %x %y %N 0 0 [expr {$ControlMask + $Mod1Mask}]}
      bind $topwin <Shift-Alt-KeyPress> {xschem callback %W %T %x %y %N 0 0 [expr {$ShiftMask + $Mod1Mask}]}
      bind $topwin <Shift-Insert> {xschem callback %W %T %x %y %N 0 0 [expr {$ShiftMask}]}
      bind $topwin <MouseWheel> { ;# transform MouseWheel into button 4/5 presses.
        if {%D<0} {
          xschem callback %W 4 %x %y 0 5 0 %s
        } else {
          xschem callback %W 4 %x %y 0 4 0 %s
        }
      }
    }

    if {$parent eq {.}} { set parent {}}
    bind ${parent}.statusbar.5 <Leave> \
      "focus ${parent}.drw; set cadgrid \[${parent}.statusbar.5 get\]; xschem set cadgrid \$cadgrid"
    bind ${parent}.statusbar.3 <Leave> \
      "focus ${parent}.drw; set cadsnap \[${parent}.statusbar.3 get\]; xschem set cadsnap \$cadsnap"

    focus ${parent}.drw
  }

}

## this function sets up all tk windows and binds X events. It is executed by xinit.c after completing
## all X initialization. This avoids race conditions.
## In previous flow xschem.tcl was setting up windows and events before X initialization was completed by xinit.c.
## this could lead to crashes on some (may be slow) systems due to Configure/Expose events being delivered
## before xschem being ready to handle them.
proc pack_widgets { { topwin {} } } {
  global env has_x OS tabbed_interface toolbar_visible toolbar_horiz
  # puts "pack_widgets: $topwin"
  if {($OS== "Windows" || [string length [lindex [array get env DISPLAY] 1] ] > 0 ) && [info exists has_x]} {
    pack $topwin.statusbar.2 -side left
    pack $topwin.statusbar.3 -side left
    pack $topwin.statusbar.4 -side left
    pack $topwin.statusbar.5 -side left
    pack $topwin.statusbar.6 -side left
    pack $topwin.statusbar.7 -side left
    pack $topwin.statusbar.10 -side left
    pack $topwin.statusbar.11 -side left
    pack $topwin.statusbar.9 -side left
    pack $topwin.statusbar.8 -side left
    # .statusbar.1 (coordinate readout, statusmsg) requests ~no width and EXPANDS into what is
    # left, so its text can never raise the bar's reqwidth past the window's: a mode prompt
    # plus a longer readout used to grow an unsized toplevel by 12 px on every motion, and the
    # resulting <Configure> overwrote mousex/mousey (issue 1659's mechanism), killing hover.
    pack $topwin.statusbar.1 -side left -fill x -expand true
    pack $topwin.statusbar -side bottom -fill x
    pack $topwin.statusbar.12 -side left
    pack $topwin.drw -side right -fill both -expand true
    setup_tabbed_interface
    if {$toolbar_visible}  {toolbar_show $topwin}

  }
  if {$topwin ne {}} {
    $topwin.menubar.view entryconfigure {Tabbed interface} -state disabled
  }
}

# if undo_type == disk save undo to disk
# if undo_type == memory keep undo in memory
# In memory undo is faster but in case of crashes nothing can be recovered
# On disk undo is slower but can be used to recover state just before a crash
proc switch_undo {} {
  global undo_type
  if { $undo_type eq {memory} } {
    set res [tk_messageBox -type yesno -parent [xschem get topwindow] \
            -message {Ok to keep undo in memory? Undo will be reset.\
            Memory undo is faster but in case of crashes nothing can be recovered.}]
    if {$res eq {yes} } {
      xschem undo_type $undo_type
    } else {
      set undo_type disk
    }
  } else { ;# disk
    set res [tk_messageBox -type yesno -parent [xschem get topwindow] \
            -message {Ok to save undo on disk? Undo will be reset.\
            Disk undo is slower but in case of crashes previous state can be recovered.}]
    if {$res eq {yes} } {
      xschem undo_type $undo_type
    } else {
      set undo_type memory
    }
  }
}


proc select_raw {{parent {.}}} {
  global has_x netlist_dir
  regsub {/$} $netlist_dir {} netlist_dir
  set filename $netlist_dir/[file tail [file rootname [xschem get schname]]].raw
  set types {
      {{Raw Files}       {.raw}        }
      {{All Files}        *            }
  }
  if {[info exists has_x]} {
    set filename [tk_getOpenFile -title "Select file" -multiple 0 -initialdir $netlist_dir \
            -parent $parent -initialfile [file tail $filename]  -filetypes $types]
  }
  return $filename
}

# ---------------------------------------------------------------------------
# THE WAVES MENU IS **GATED** ON `cadence_compat`, NOT REPAIRED.
# User rulings U4 / U12 (doc/claude/results_batch/DECISIONS.md), spec
# doc/claude/specs/results_selection.md R505 + section 17.2 + section 7.2,
# invariant T-L (section 12), issue
# doc/claude/issues/0508-waves-menu-chooser-discards-the-whole-registry-and-no-test-drives-it.md
#
# WHY GATED RATHER THAN FIXED. The Waves menu is LEGACY UPSTREAM xschem, not
# ours: `proc waves` (above in this file) arrives in commit `5e8df730`,
# "populating xschem git repo" -- the repo's FIRST commit -- and the menubar it
# hangs on came from `b23b162f`. The direction is away from it; repairing it in
# place would be adopting it.
#
# WHAT IS BROKEN, AND STAYS BROKEN OUTSIDE CADENCE MODE -- issue 0508.
# `load_raw` below calls `xschem raw_clear` and THEN `xschem raw_read`, and
# `raw_read` ITSELF clears the whole registry (src/scheduler.c:10850-10889, the
# `extra_rawfile(3, NULL, NULL, ...)` at :10865, before the read at :10884) --
# so the wipe happens twice. Those numbers were RE-DERIVED 2026-08-20: items 1
# and 3 of this batch moved scheduler.c, and every doc citing `:10776` for this
# arm (spec L2, CREW_BRIEF, issue 0508) was stale by ~74 lines.
# That is landmine L2: `xschem raw read` (SPACE) APPENDS a database, `xschem
# raw_read` (UNDERSCORE) CLEARS EVERY loaded database and then reads. One
# underscore, opposite semantics. So the eight loading entries of the Waves
# cascade silently discard EVERY other loaded result -- the second database a
# graph was comparing against, or the VCD half of a mixed-signal cosim session
# -- with no prompt and no message. `Op Annotate` does not route through
# `load_raw` at all: it calls `select_raw` itself and then `xschem annotate_op`,
# whose registry effect is a TARGETED delete of a standing 1-point op/dc slot
# plus an APPENDING read (src/scheduler.c:2410-2427), not a registry wipe. It is
# blocked here for the other half of the reason: it adopts a result without
# going through `results::select`.
#
# WARNING -- THIS GATE DOES NOT FIX 0508. `xschem raw_read` still clears the
# whole registry, in C, unchanged; that is the repair user ruling U4 declined.
# WITHOUT `cadence_compat` the Waves menu still reaches it and behaves EXACTLY
# as it always has: a user outside Cadence mode may mess things up if they wish,
# and 0508's registry-wiping behaviour is DOCUMENTED in that mode rather than
# repaired.
#
# WHAT IS BLOCKED, UNDER `cadence_compat` ONLY: the EIGHT loading entries of the
# Waves cascade (`Load first analysis found`, `Op`, `Dc`, `Ac`, `Tran`, `Noise`,
# `Sp`, `Spectrum`), every one of which reaches `load_raw` through
# `waves <type>`, AND `Op Annotate`.
# WHAT KEEPS WORKING, IN BOTH MODES: `Clear` and `External viewer`. Neither
# loads a result, and the `Clear` entry's `xschem raw_clear` is the SOLE
# PERMITTED CALLER of that verb on this surface -- invariant T-L, pinned by
# tests/headless/test_waves_gate.tcl group WA.
#
# R505a -- CREW RULING (item 8, 2026-08-20): THE GATE SITS IN `load_raw`, NOT IN
#   EIGHT MENU-ENTRY BODIES. `load_raw` has exactly ONE caller (`waves`, above)
#   and `waves`'s non-external branch is exactly `load_raw $type`, so gating here
#   gates precisely the eight entries -- plus the two OTHER invocations of the
#   same action, the toolbar `Waves` button (`toolbar_add Waves { waves }`) and
#   the `-W` / `--waves` command line (src/xinit.c:3839, `tcleval("waves ...")`).
#   Gating those two as well is DELIBERATE, not an accident of placement: they
#   perform the identical destructive action, and section 17.2's whole point is
#   that a Cadence-mode user "must not be able to reach a bad state". A gate a
#   toolbar button walks around is not a gate. Eight copies of the guard in eight
#   menu bodies were rejected: they drift, and a T-L that greps eight entry
#   bodies is satisfied by editing one of them.
# R505b -- CREW RULING: `Op Annotate` carries its OWN gate, because it is the one
#   Waves entry that does not route through `load_raw`.
#   ⚠ AMENDED AT THE `annotate` MERGE. R505b's mechanism was to lift the menu body
#   VERBATIM into `waves_op_annotate` so the gate was a call and not a ninth copy.
#   Issue 0683 then added a second guard to that same entry, pinned by a row that
#   scans the live `-command` script's own text, so the body had to come back
#   inline; see the note where that proc used to live, below. The RULING is intact
#   -- the entry still carries its own cadence gate, as the left, short-circuiting
#   term of the guard expression -- only the ninth-copy argument is spent, and it
#   buys less than it looks: this is the only Waves entry that needs it.
#   The IDENTICAL body under `Simulation > Graphs > Annotate Operating
#   Point into schematic` is NOT touched -- U12 names the Waves cascade, and that
#   entry is recorded as a remaining door in spec section 18.
# R505c -- CREW RULING: ONE SENTENCE, COMPOSED ONCE, in `waves_gate_msg`. It says
#   WHY, NAMES `cadence_compat` twice (the setting to look for, and the way out),
#   and points at `ASE-L > Results > Select...` -- which, since results batch item
#   7, is a menu entry that actually exists (src/ase_window.tcl, `$top.mb.results
#   add command -label "Select…"`), so the sentence is a direction and not a
#   promise.
# R505d -- CREW RULING: the CHANNEL is `ciw_echo` plus a modal `alert_` when
#   there is a GUI, and the sentence is ALSO the proc's own to compose so a
#   headless caller can read it. NOT `puts` (results.tcl R802's house rule), and
#   not `results::_emit`: that proc's four hosts are viewer / ase / calc / none
#   and the schematic editor's menubar is none of them -- an emitter that
#   answered a menu click on the ASE-L session's channel would be worse than no
#   channel at all. `ciw_echo` is safe headless (it no-ops without `.ciw.l.t`)
#   and `alert_` is guarded on `has_x`, so `--nogui` reaches neither.
#
# --- item 8 FIXER ROUND, 2026-08-20. Three more rulings, each from a defect a
#     reviewer REPRODUCED against the first draft of this gate.
# R505e -- CREW RULING: the sentence takes TWO parts from the caller, an entry
#   name and a REASON, because the first draft got both wrong in ways its own
#   comments already contradicted. (a) The reason was one hard-coded clause,
#   "it discards every other result already loaded", and `Op Annotate` was told
#   it too -- while the block above states, and src/scheduler.c:2410-2427
#   confirms, that `annotate_op` does a TARGETED delete plus an APPENDING read
#   and wipes nothing. The one sentence a blocked user reads may not assert
#   something this item measured to be false, so `Op Annotate` now carries its
#   own reason: it adopts a result without coming through the door. (b) The
#   entry name was "Loading a result from the Waves menu", but R505a puts the
#   guard in `load_raw`, which is also reached from the toolbar `Waves` button
#   and from `-W`/`--waves` -- so a user who pressed a toolbar button was told a
#   MENU had blocked them. It is now surface-neutral. (c) The pointer named
#   `ASE-L > Results > Select...` without saying that the menu it lives on only
#   exists on an ASE-L session window (src/ase_window.tcl, "ASE-L ONLY", U5): a
#   Cadence-mode user with no session open could not find it in the window they
#   had just clicked in. The sentence now names the step that opens the door,
#   `Tools > Launch ASE-L` (src/xschem.tcl, the Tools cascade).
# R505f -- CREW RULING: the flag is read THE WAY C READS IT -- see the comment
#   in `waves_gate_blocked` below. A `!= 1` test is the house convention here
#   (`cadence_compat_sync` does the same), but this is the first place where the
#   mismatch let a DESTRUCTIVE action escape a gate, so the convention is the
#   bug at this call site.
# R505g -- CREW RULING: the GUI channel never creates a second `.alert`. See the
#   comment in `waves_gate_blocked`. A blocked entry clicked twice threw an
#   uncaught Tcl error before this; and a refusal may not destroy a modal it did
#   not raise, because that would answer somebody else's question.
# ---------------------------------------------------------------------------
proc waves_gate_msg {entry why} {
  return "$entry is blocked in Cadence mode (cadence_compat) because $why; pick a\
result with ASE-L > Results > Select\u2026 instead -- open an ASE-L session first\
from Tools > Launch ASE-L -- or turn cadence_compat off to get the legacy Waves\
behaviour back."
}

## 1 when Cadence mode blocks this Waves entry (and the sentence has been said),
## 0 when the caller may proceed. `cadence_compat` is an established gate, not a
## new mechanism: `set_ne cadence_compat 0` below in this file, a menu
## checkbutton in the Options cascade, read from C via
## tclgetboolvar("cadence_compat") (src/callback.c), and it already carries a
## write-trace that force-enables a bundled setting (cadence_compat_sync ->
## autotrim_wires).
proc waves_gate_blocked {entry why} {
  global cadence_compat has_x waves_gate_alert
  # R505f: read the flag THE WAY C READS IT. `tclgetboolvar("cadence_compat")`
  # (src/callback.c:633) is Tcl_GetBoolean, which takes true/yes/on/TRUE as well
  # as 1, and answers 0 for an unset or non-boolean value (src/scheduler.c:14601-14613).
  # A `!= 1` test left the gate WIDE OPEN for `set cadence_compat true` while C
  # considered the editor to be in Cadence mode -- a destructive action escaping
  # the gate in exactly the state section 17.2 says must not be reachable.
  if {![info exists cadence_compat]} { return 0 }
  if {[catch {expr {$cadence_compat ? 1 : 0}} on]} { return 0 }
  if {!$on} { return 0 }
  set msg [waves_gate_msg $entry $why]
  catch {ciw_echo $msg error}
  if {[info exists has_x]} {
    # R505g: the GUI channel is RE-ENTRANT. `alert_` blocks in
    # `tkwait window .alert` but its `grab set .alert` is COMMENTED OUT (see
    # proc alert_ above), so the menubar stays live while the box is up and a
    # second blocked click re-enters here. A second `toplevel .alert` throws
    # `window name "alert" already exists in parent` out of a menu -command --
    # the user gets Tk's background-error dialog instead of a refusal. So: never
    # create a second box. If the standing one is OUR OWN refusal, retext it in
    # place (the label markup is alert_'s, deliberately copied) and raise it;
    # if it belongs to somebody else, raise it and say nothing more -- destroying
    # a foreign modal would answer its question for the user, and a refused
    # entry must change nothing but the message.
    if {![info exists waves_gate_alert]} { set waves_gate_alert 0 }
    if {[winfo exists .alert]} {
      if {$waves_gate_alert && [winfo exists .alert.l1]} {
        catch {.alert.l1 configure -text "                              \n${msg}  \n"}
      }
      catch {raise .alert}
    } else {
      set waves_gate_alert 1
      catch {alert_ $msg}
      set waves_gate_alert 0
    }
  }
  return 1
}

## The Waves cascade's `Op Annotate` entry (R505b). Body lifted verbatim from the
## menu `-command` it used to be, with the gate in front of it.
# `proc waves_op_annotate` WAS HERE AND IS GONE, at the `annotate` merge.
#
# R505b lifted the Waves > Op Annotate menu body into this proc so the
# cadence_compat gate could be a call and not a ninth copy. Issue 0683's ruling
# then put a SECOND guard on that entry -- refuse without a bound ASE-L session --
# and pinned it with a row that reads the live `-command` script's own text
# (test_annot_show_menu C3, a positional scan). A body living out here is a body
# that row cannot see, and worse, a body a script could still call to annotate
# with no binding at all: precisely the second unguarded annotation path 0683
# refuses. So the body went back inline and both guards now sit in one
# short-circuiting expression at the top of it -- the cadence gate as the left
# term, so it still refuses before anything is read or cleared.
#
# What R505b bought is not lost. `global show_hidden_texts` is unnecessary again
# because the menu body really does run at global scope, and R505's real claim --
# that no Waves door reaches a result in Cadence mode -- is still asserted, now
# against the entry rather than against this proc.

proc load_raw {{type {}}} {
  global netlist_dir has_x

  # R505/U12: refuse in Cadence mode BEFORE anything is cleared or read. The
  # eight loading entries of the Waves cascade all arrive here through
  # `waves <type>`; see the block above for why this is a gate and not a fix.
  # R505e: the entry name is SURFACE-NEUTRAL, because this guard is reached from
  # three surfaces (the eight menu entries, the toolbar `Waves` button, and
  # `-W`/`--waves`) and only one of them is a menu.
  if {[waves_gate_blocked {Loading a simulation result} \
       {it discards every other result already loaded}]} { return }

  regsub {/$} $netlist_dir {} netlist_dir
  if { [xschem raw_query loaded] != -1} { ;# unload existing raw file(s)
    xschem raw_clear
   }
  set filename [select_raw [xschem get topwindow]]
  if {[file exists $filename]} {
    if {$type ne {}} {
      xschem raw_read $filename $type
    } else {
      xschem raw_read $filename
    }
  }
}

## menubuttons not used anymore, but keep this code if needed in the future...
## modified binding for button-1 clicks on menubuttons. Clicking on posted menu will unpost it
# proc tk::menubutton1 {w x y} {
#     # puts $w
#     # puts "--> [array get tk::Priv] "
#     if {[winfo ismapped [$w cget -menu ]]} {
#       MenuUnpost {}
#       return
#     }
#     if {$tk::Priv(inMenubutton) ne ""} {
#       tk::MbPost $tk::Priv(inMenubutton) $x $y
#     }
# }
#
# bind Menubutton <Button-1> {tk::menubutton1 %W %X %Y}

# Action registry: declarative table (actions.csv) that drives the File menu and
# the command palette. Loaded once at startup; build_widgets consumes it per window.
source $XSCHEM_SHAREDIR/action_registry.tcl
load_action_table
# Library registry (Cadence cds.lib analog): `xschem libraries` / `xschem library`
# When 0 (default) the personal ~/.xschem/library.defs is never read or used as a
# write target, so "New library" with a blank directory will NOT silently create
# libraries in ~/.xschem; it requires an explicit XSCHEM_LIBRARY_DEFS or a writable
# library.defs on the search path. Set to 1 to restore the old personal fallback.
if {![info exists library_personal_defs]} { set library_personal_defs 0 }
# When 1, the registry is built ONLY from library.defs files; search-path
# directories are no longer auto-discovered as libraries (used by cadence_style_rc
# to show only the OA registry). Default 0 keeps the legacy flat-dir bridge.
if {![info exists library_registry_defs_only]} { set library_registry_defs_only 0 }
# Layout style for cells created/copied into an empty or undetermined library:
# "nested" (Cadence lib/cell/view) or "flat". A non-empty library keeps its own
# style (inferred from its cells); this only sets the default for empty ones.
if {![info exists library_default_layout]} { set library_default_layout nested }
source $XSCHEM_SHAREDIR/library_defs.tcl
# Library Manager git revision-control backend (doc/claude/specs/library_git.md)
source $XSCHEM_SHAREDIR/library_git.tcl
# Library Manager GUI (Cadence-style Library/Cell/View browser)
source $XSCHEM_SHAREDIR/library_manager.tcl
# Library Manager Copy form, flat + hierarchical (doc/claude/specs/copy_hierarchical.md)
source $XSCHEM_SHAREDIR/copy_form.tcl
# Create Instance browser (Cadence-style Add Instance; doc/claude/specs/cadence_create_instance.md)
source $XSCHEM_SHAREDIR/create_instance.tcl
# Library/Cell/View Save-As form (doc/claude/specs/save_as_cellview.md)
source $XSCHEM_SHAREDIR/save_as_form.tcl

# --- THE NOTICE BOOTSTRAP (issue 0658) ---------------------------------------
#
# THE MEASURED DEFECT. `ase::echo` (src/ase.tcl) and `wviewer::echo`
# (src/wave_viewer.tcl) are one-line delegates onto `::xschem::notify`, and that
# channel lives in src/ciw.tcl -- which THIS FILE sources at :14648, i.e. AFTER
# op_annot (:14600), cmdmode (:14604), ase (:14606), ase_window (:14608),
# wave_viewer (:14610) and calculator (:14613). The channel therefore loads
# after every one of its callers and lives in the very file whose failure is the
# hazard. Measured under `--nogui --pipe -q --logdir`, with the channel renamed
# away: both delegates returned 0, raised nothing, and the DURABLE LOG LINE --
# the sink 0650's own table calls "the one that survives a shut window" -- was
# NOT written. Before 0650 that write was INLINE in ase::echo and had no
# cross-file dependency, so this is a regression 0650 introduced, not a
# pre-existing limitation.
#
# THE FIX IS IN TWO HALVES, because measurement showed one half is not enough:
#
#  1. A MINIMAL BOOTSTRAP CHANNEL, here, BEFORE every caller. src/ciw.tcl
#     REDEFINES `xschem::notify` (and the latch trio) with the full four-sink
#     implementation exactly as before, so in a healthy session nothing below is
#     ever reached. When ciw.tcl does not load, these survive and every notice
#     still reaches the durable log.
#
#  2. A CATCH AROUND `source .../ciw.tcl` (:14648) AND AROUND `ciw_create`
#     (:16705). ⚠ 0658's own reachability sentence -- "any Tcl error anywhere in
#     src/ciw.tcl kills the whole file, and xschem.tcl continues past a failed
#     source" -- IS FALSE, measured three ways by two agents (error at the top
#     of ciw.tcl, error at the end, file absent): :14648 was a BARE `source`, the
#     raise propagated OUT of xschem.tcl, source_tcl_file() (src/xinit.c:1513)
#     merely printed and returned, and Tcl_AppInit walked on into
#     `tclgetdoublevar(cairo_font_line_spacing)` against unset variables. The
#     process SIGSEGV'd at startup -- exit 139, the 0423/0424 signature -- and
#     the bootstrap never got to speak. It is Tcl_AppInit that continues past a
#     failed source of *xschem.tcl*, NOT xschem.tcl past a failed source of
#     *ciw.tcl*. Catching the source is what makes the degraded state REAL; the
#     bootstrap is what makes it SURVIVABLE. This is not 0423's "a silent
#     continue hides the problem": the catch site ANNOUNCES, once, on stderr and
#     in the durable log.
#
# THE BOOTSTRAP IS A DELIBERATELY DEGRADED MODE, NOT A SECOND COPY OF THE
# CHANNEL (invariant I1). It has NO short form, NO 28-char clipping, NO
# statusbar, NO popup, NO latch, NO remedy rendering. The one thing it shares
# with ciw.tcl's sink 2 -- the durable-log write -- is EXTRACTED into
# `xschem::notify_log` below and CONSUMED BY BOTH, which is precisely what stops
# the trimright / trailing-backslash pad / empty-guard block from existing
# twice. Duplicating it is 0658's own rejected alternative #1, and it would
# re-create the two-byte-identical-builders situation 0650 had just deleted.
#
# WHY NOT A NEW src/notify.tcl (the driver floated it and WITHDREW it): a new
# helper needs a src/Makefile.in edit plus a ./configure re-run, which is
# CLAUDE.md's issue-0424 trap -- a helper missing from the install list ships a
# binary that SEGFAULTS at startup while the in-tree tree stays green -- and it
# does not even solve the problem, because notify.tcl could itself fail to load.
# The bootstrap covers the failure of ANY file except xschem.tcl, and if
# xschem.tcl fails nothing works anyway.
#
# SCOPE LIMITS, written down here rather than discovered later:
#   * under `--nolog` (or `--nogui` with no `--logdir`) there is NO action log at
#     all (src/util.c:351), so a degraded notice survives only as the stderr line
#     of last resort. That is honest -- the user asked for no log.
#   * degraded notices carry no remedy and no short form: the remedy contract
#     (R-0653-d) is about the VISIBLE channel, which by definition is not there.
#   * stderr is NEVER counted as a sink. 0650's sink table does not contain it
#     and a GUI user reached nothing by it, so `sinks` stays {} and the return
#     value stays 0 in that case (0652/0657: a report must not lie). It also sits
#     BEHIND the durable log, never in front of it, which is what keeps it from
#     being 0658's rejected alternative #2 (`ihp-sg13g2/sg13g2_procs.tcl:811` is
#     the standing example of a `puts stderr` no GUI user ever sees).
namespace eval xschem {
  ## 1 once the degraded-state announcement has been made. A latch AND a
  ## deliberate test seam: 0497 rule 1 is "count per pass, never alert per
  ## item", so the announcement fires ONCE per session, never once per notice.
  variable notify_degraded 0

  ## 1 once the CHANNEL-FAULT announcement has been made. A SECOND, SEPARATE
  ## one-shot latch, and the separation is the whole of issue 0664's fix: a
  ## raise out of a channel that is still fully alive is a FAULT, not a
  ## degradation, and it must not burn the latch that belongs to the state
  ## where the user really has lost every visible sink. At HEAD the false
  ## positive burnt it and the genuine degradation that followed announced
  ## NOTHING -- measured, in the log the driver read.
  variable notify_fault 0

  ## THE SINKS-FIRED RECORD (issues 0664/0665). Which sinks a single notice has
  ## ACTUALLY reached, appended to as each one succeeds and reset at the
  ## channel's first statement.
  ##
  ## ⚠ IT IS A NAMESPACE VARIABLE ON PURPOSE, and that is the only reason the
  ## mechanism works: ciw.tcl's `sinks` was a LOCAL, so it unwound with the very
  ## raise the record exists to survive. The case that produced 0665's double
  ## durable line is a raise at the channel's LAST statement -- after sink 2 has
  ## already written -- and a record that dies with the error cannot tell
  ## notify_safe that.
  ##
  ## ⚠ IT LIVES HERE, IN src/xschem.tcl, never in src/ciw.tcl. The degraded
  ## state it exists to serve is precisely the state where ciw.tcl is absent.
  variable notify_progress {}
}

## THE ONE APPENDER AND THE ONE RESET of that record (invariant I1). ciw.tcl's
## local `sinks` becomes notify_mark's RETURN VALUE rather than a second list
## kept in step by hand -- one account of one fact, so the record and the
## `::xschem::notify_last` witness cannot drift apart silently (the rejected
## alternative was mirroring every `lappend` into a namespace list, which is two
## accounts and exactly the I1 breach 0658's D2 had just deleted).
proc xschem::notify_mark {sink} {
  variable notify_progress
  lappend notify_progress $sink
  return $notify_progress
}
proc xschem::notify_mark_reset {} {
  variable notify_progress
  set notify_progress {}
  return {}
}

## IS THE LIVE NOTICE CHANNEL THE LOG-ONLY FALLBACK? -- the MEASUREMENT behind
## the announcement (issue 0664, which is 0652's defect class: a report that
## LIES). The old announcement asserted "notices are LOG-ONLY from here on (no
## CIW pane, no status field, no popup)" without ever checking, and was measured
## saying it in a session where `info body ::xschem::notify` was the four-sink
## channel and `::ciw_echo` was alive. The whole feature exists to be believed.
##
## Degraded means exactly one thing: the name `::xschem::notify` resolves to the
## bootstrap below rather than to ciw.tcl's channel. Three states answer that --
## the command is GONE (PS21/NT17's shape, where `info body` itself raises), it
## is not a proc at all, or its body names notify_bootstrap. That last is the
## same discriminator test_ase_core NT16 and test_ase_log_seam_0207 PS20 already
## use to prove the bootstrap was OVERRIDDEN, so the product and the tests now
## measure the identical fact.
proc xschem::notify_channel_degraded {} {
  if {[info commands ::xschem::notify] eq {}} { return 1 }
  if {[catch {info body ::xschem::notify} b]}  { return 1 }
  return [expr {[string first notify_bootstrap $b] >= 0 ? 1 : 0}]
}

## THE ONE DURABLE-LOG WRITER, consumed by ciw.tcl's sink 2 AND by the bootstrap
## below (invariant I1). The body is ciw.tcl's sink 2, moved verbatim.
##
## `#= ` / `#! ` COMMENT lines via log_output() in src/util.c, keyed off the same
## tag the pane got. Comments keep the log source-able, and log_output prefixes
## every embedded newline (a hand-built `# ase: $msg` would not, so a multi-line
## message would become live Tcl on replay). Two replay landmines are guarded:
##   * an EMPTY message logs NOTHING -- `xschem log_action -result` with a
##     missing value fell through the dispatcher's argc gates and wrote the
##     literal line `-result` into Xschem.log, aborting a replay `source`;
##   * a TRAILING BACKSLASH makes the logged line continue onto the NEXT one and
##     swallow it, so it is padded. trimright comes FIRST: log_output emits no
##     prefix after a final newline, so "foo\\\n" also lands as `#= foo\`.
##
## ⚠ `xschem log_action` NEVER REPORTS A CLOSED LOG (src/scheduler.c:7806ff;
## log_output() silently no-ops on a NULL actionlog_fp), so the catch proves only
## that the CALL was well formed. The `log` claim is therefore gated on the file
## really being open -- issue 0657, where notify_last reported `sinks = ciw log`
## under --nolog with no log at all. Returns 1 only when the line really landed.
proc xschem::notify_log {line tag} {
  set lmsg [string trimright $line "\n"]   ;# log_output supplies the terminator
  if {$lmsg eq {}} { return 0 }
  if {[string index $lmsg end] eq "\\"} { append lmsg { } }
  set logopen [expr {![catch {xschem get actionlog_filename} lf] && $lf ne {}}]
  if {$tag eq {error}} {
    if {[catch {xschem log_action -error $lmsg}]}  { return 0 }
  } else {
    if {[catch {xschem log_action -result $lmsg}]} { return 0 }
  }
  return [expr {$logopen ? 1 : 0}]
}

## A CHANNEL FAILURE ANNOUNCES ITSELF -- ONCE PER SESSION, NOT PER NOTICE
## (0497 rule 1: count per pass, never alert per item), AND IT SAYS ONLY WHAT IT
## HAS MEASURED (issue 0664).
##
## ⚠ THE NAME IS HISTORICAL AND THE PROC NOW SPEAKS TWO SENTENCES. It kept its
## name and its {cause} signature because test_ase_core NT1 enumerates it and
## three call sites (:14855's caught ciw.tcl source, :16920's ciw_create guard,
## and notify_safe) would have moved for cosmetics; what changed is that it asks
## notify_channel_degraded which sentence is TRUE before saying either:
##
##   * DEGRADED -- the live channel IS the log-only bootstrap. The consequence
##     clause is a claim about what happens to the user's NEXT notice, not an
##     inventory of which widgets exist (decision D7): under --nogui there are
##     none to inventory, and what matters is where the next notice lands. It is
##     proved rather than asserted by test_ase_log_seam_0207 PS33, which emits a
##     notice immediately afterwards and checks the pane did not grow, the
##     shared statusbar still reads its sentinel, no popup exists and only the
##     log gained a line.
##   * FAULT -- something raised, but the live ::xschem::notify is still the
##     full channel and not the fallback. Announced (0423's standing objection:
##     a silent continue hides the problem) but on its OWN latch, so it can
##     never eat the announcement that belongs to a real degradation.
##
##     ⚠ THIS SENTENCE DELIBERATELY CLAIMS NOTHING ABOUT LATER NOTICES, and an
##     earlier revision of it did -- "the next notice still reaches every sink".
##     That was 0664's own defect wearing the new marker, and it was MEASURED
##     false twice (issue 0675): with a PERSISTENT post-sink-2 raiser
##     (notify_short renamed away, :99, notify_style popup) notice 2 reached
##     {ciw log} while the control reached {ciw log popup} and created
##     .xschem_notify; and with a ciw.tcl that fails BETWEEN notify (:256) and
##     ciw_echo (:464) the pane is dead for the whole session. What this proc
##     measures is PROC IDENTITY, never sink reachability, so reachability is
##     the one thing it must not assert. Issue 0675 carries the real fix.
##
## ⚠ THE FAULT SENTENCE MUST NOT CONTAIN THE SUBSTRING `NOTICE CHANNEL
## DEGRADED`. That marker is golden: NTD1/PS20 assert its ABSENCE in the healthy
## case and NTD4/PS23/NTD6/PS27 count exactly one of it, so re-using it here
## would break four committed rows and re-tell 0664's lie in a new voice.
##
## Returns 1 the one time it actually spoke.
proc xschem::notify_degraded_once {cause} {
  variable notify_degraded
  variable notify_fault
  if {![xschem::notify_channel_degraded]} {
    if {$notify_fault} { return 0 }
    set notify_fault 1
    set l "NOTICE CHANNEL FAULT: $cause. Measured: the live xschem::notify is\
 the full channel, not the log-only fallback. NOT measured, and therefore NOT\
 claimed: which sinks any later notice reaches -- if this cause persists, later\
 notices can keep missing a sink with no further word."
    catch {puts stderr "xschem: $l" ; flush stderr}
    catch {xschem::notify_log $l error}
    return 1
  }
  if {$notify_degraded} { return 0 }
  set notify_degraded 1
  ## 0657's honesty gate, reused: with `--nolog` (or `--nogui` and no
  ## `--logdir`) there is no action log AT ALL (src/util.c:351), so "notices are
  ## LOG-ONLY from here on" would be false in exactly the way 0657's
  ## `sinks = log` with no log open was false. Say where they really go.
  if {![catch {xschem get actionlog_filename} lf] && $lf ne {}} {
    set l "NOTICE CHANNEL DEGRADED: notices are LOG-ONLY from here on (no CIW\
 pane, no status field, no popup, no remedy). Cause: $cause"
  } else {
    set l "NOTICE CHANNEL DEGRADED: no durable log is open (--nolog, or --nogui\
 with no --logdir), so notices reach STDERR ONLY from here on (no CIW pane, no\
 status field, no popup, no remedy). Cause: $cause"
  }
  catch {puts stderr "xschem: $l" ; flush stderr}
  catch {xschem::notify_log $l error}
  return 1
}

## THE DEGRADED CHANNEL. Signature-compatible with xschem::notify so a caller
## needs no knowledge of which one it reached, but deliberately SMALLER: -tag
## (and -cause, which only the delegate fallback passes) are honoured, EVERY
## other option is accepted and IGNORED, and nothing here ever raises. One
## durable line, the honest sink count returned.
##
## Ignoring unknown options rather than mirroring ciw.tcl:257's strict switch is
## deliberate twice over: copying the option table would copy the channel (I1),
## and "the live notify RAISES on -no_such_option" is the sharpest behavioural
## discriminator a test has for proving the bootstrap was OVERRIDDEN rather than
## silently winning (test_ase_core NT16, test_ase_log_seam_0207 PS20).
proc xschem::notify_bootstrap {msg args} {
  set tag {} ; set cause {}
  foreach {o v} $args {
    switch -exact -- $o {
      -tag   { set tag $v }
      -cause { set cause $v }
    }
  }
  if {$cause eq {}} {
    set cause {the notice channel is unavailable (src/ciw.tcl failed to source?)}
  }
  xschem::notify_degraded_once $cause
  ## the SAME one account the full channel keeps, so notify_safe reads an
  ## honest record whichever channel was live (issue 0665)
  set sinks [xschem::notify_mark_reset]
  if {[xschem::notify_log $msg $tag]} { set sinks [xschem::notify_mark log] }
  ## LAST RESORT ONLY, and never claimed as a sink: with no log open there is
  ## nowhere else at all for this to go.
  if {$sinks eq {} && $msg ne {}} { catch {puts stderr "xschem: $msg" ; flush stderr} }
  ## the witness, when it exists (it lives in ciw.tcl, which may be the very
  ## file that failed) -- degraded mode records no short form and no remedy
  catch {xschem::notify_record $tag $msg $msg {} {} {} $sinks}
  return [llength $sinks]
}

## The channel EXISTS from this line on. src/ciw.tcl REDEFINES it with the full
## four-sink implementation; every caller between here and :14648 resolves the
## name at CALL time, so in a healthy session this wrapper is never entered.
proc xschem::notify {msg args} {
  return [xschem::notify_bootstrap $msg {*}$args]
}

## DEGENERATE LATCH TRIO, redefined by ciw.tcl with the real state-keyed one.
## NOT optional, and not decoration: src/ase.tcl:619 and src/ase.tcl:550 call
## ::xschem::notify_latch_ok / _reset UNCAUGHT, they RAISE `invalid command
## name` when the family is missing, and ase.tcl:795's `catch` swallows the raise
## along with the ENTIRE OP-card block -- so a bootstrap that defined only
## `notify` would turn the log rows green while the user's actually-reported
## gate-off nudge stayed dead. Degraded mode keeps no state, so every subject
## gets its turn: noisier than the real latch, and visible, which is the right
## way round when the visible sinks are already gone.
proc xschem::notify_latch_ok {subject {state {}}} { return 1 }
proc xschem::notify_latch_rearm {subject {state {}}} { return }
proc xschem::notify_latch_reset {subject} { return }

## THE ONE DELEGATE BODY behind ase::echo AND wviewer::echo (invariant I1: those
## two were byte-identical eight-line copies before 0650 and must not become two
## copies again). It answers "the catch that hid it", in scope for 0658:
##
##   * the catch is NOT deleted -- a notice may never break a pick or a netlist;
##   * with the bootstrap in place ::xschem::notify ALWAYS exists, so the catch
##     can now only fire on a GENUINE BUG INSIDE notify, and silently returning 0
##     for that is exactly how this class of defect survives. So the raise
##     becomes the CAUSE of the one-time degradation announcement and the notice
##     is re-made through the bootstrap;
##   * what it returns is TRUE (0652 is about a report that LIES): the value is
##     the bootstrap's honest sink count, never a 0 that merely means "I did not
##     check". 0 from the full channel still means "the latch suppressed it",
##     and 0 from here still means "nothing was delivered" -- both are true.
##
## ⚠ ISSUES 0664/0665: IT READS WHAT THE CHANNEL DID, IT NO LONGER ASSUMES.
## The three-line version above treated ANY raise as "the channel is dead,
## re-make the whole notice". But src/ciw.tcl's SINK 2 is the durable log, and
## notify_short, notify_popup, notify_ciw_visible, notify_statusbar and
## notify_record all run AFTER it -- so a raise in any of them re-made a notice
## whose durable line was already on disk. Measured, in one Xschem.log, in this
## order: the real line, a `NOTICE CHANNEL DEGRADED` claim made while the
## four-sink channel was demonstrably alive, the SAME line a second time.
##
## So: on a raise, COMPLETE the notice, never RE-MAKE it. If the record says the
## durable sink already fired, the only thing genuinely missing is the witness;
## write that and announce the raise as a FAULT. Sinks 1/3/4 are NEVER retried
## -- "exactly one ::ciw_echo per notify" is a committed fence (PS8/PS19,
## test_ase_locked_wire_pick_0160:175, test_sod_pick_no_select_0204:138/295) and
## the sink that just raised is the least safe call in the program to repeat.
proc xschem::notify_safe {msg {tag {}}} {
  variable notify_progress
  ## A FRESH record for THIS call, before anything can consult it. Without this
  ## a delegate whose ::xschem::notify is ABSENT would inherit whatever a direct
  ## call left behind and skip a durable write that never happened.
  xschem::notify_mark_reset
  if {![catch {::xschem::notify $msg -tag $tag} r]} { return $r }
  set done $notify_progress   ;# a namespace variable: it SURVIVED the unwind
  if {[lsearch -exact $done log] >= 0} {
    catch {xschem::notify_record $tag $msg $msg {} {} {} $done}
    xschem::notify_degraded_once "xschem::notify raised AFTER delivering to\
 [list $done]: $r"
    return [llength $done]
  }
  if {[catch {::xschem::notify_bootstrap $msg -tag $tag -cause $r} b]} { return 0 }
  return $b
}
# Operating-point annotation: the ONE raw-vector name builder (op_annot::vector) that
# the save-card emitter and the on-screen display must share -- invariant I1 of
# doc/claude/specs/op_annotation.md. Proc definitions only at source time; nothing is
# registered here (a PDK does that from its own procs file; a user from a file sourced
# after startup -- NOT from xschemrc, which is read before this line, spec I5).
source $XSCHEM_SHAREDIR/op_annot.tcl
# The OP parameter list store: the class map, the per-class/per-flavor ordered
# lists, the PDK seed and the strict reader / atomic writer for
# <pwd>/.xschem/op_param_lists.conf (doc/claude/specs/op_param_lists.md section 4.4,
# ruling DD-3 -- that file is DATA and is never sourced). Proc definitions only at
# source time; it reads no file and touches op_annot:: not at all until called, and
# it must follow op_annot.tcl because it seeds from that registry.
source $XSCHEM_SHAREDIR/op_param_lists.tcl
## ⚠ AND THE FILE IT WROTE LAST TIME IS READ BACK HERE, WHICH NOTHING DID.
## THE USER'S WORDS: "'Save' modified list (annotation or summary) for RDW is
## not surviving session. RDW claims saved, and the file exists while Xschem
## still up.  But, relaunch and: No such file or directory."  Both halves were
## true and the second half was a different bug; this line is the first half.
##
## MEASURED at f25eb4a5: `op_param_lists::load` -- the user-then-project tier
## reader, complete, correct and fenced -- had ZERO callers in src/.  Save
## wrote `<pwd>/.xschem/op_param_lists.conf` and every subsequent session
## started with an empty store, so the Save button's own sentence ("wrote the
## operating-point parameter lists to <path>") was true and useless.  Called by
## hand in a fresh process it returned both tier paths and restored the user's
## nine-parameter summary list exactly.
##
## HERE, and not lazily at first use: `load` is DEFINED as the session's
## INITIAL STATE (its own comment, ruling DD-7 -- it stamps nothing, so a later
## Save of one tier still rewrites only the keys this session touched).  A lazy
## first-use load would make "initial" depend on which door the user opened
## first.  It must follow the source above and may precede the PDK's
## declarations, because a STORED list wins over a declared one.
##
## `catch` because a missing file is the ordinary first-run case and a broken
## one must not take the whole GUI down with it (issue 0423: Tcl_AppInit()
## continues after a failed source, and the installed binary then segfaults).
catch {::op_param_lists::load}
# Generic command-mode suspend/resume registry (cmdmode; no Tk, no ASE knowledge).
# doc/claude/issues/0201-no-command-suspend-resume-contract.md. MUST precede ase_window.tcl,
# which calls cmdmode::register at source time.
source $XSCHEM_SHAREDIR/cmdmode.tcl
# ASE-L analog simulation environment core (doc/claude/specs/ase_l.md)
source $XSCHEM_SHAREDIR/ase.tcl
# ASE-L session window GUI (ase::ui; proc definitions only at source time)
source $XSCHEM_SHAREDIR/ase_window.tcl
# Waveform Viewer window shell (wviewer; doc/claude/specs/waveform_viewer.md)
source $XSCHEM_SHAREDIR/wave_viewer.tcl
# `Results > Select` — the pure resolver and the registry readers
# (doc/claude/specs/results_selection.md sections 4 and 5). MUST follow ase.tcl and
# wave_viewer.tcl: results::resolve calls ase::raw_content_verdict / ase::last_rawfile
# and results::list is built on wviewer::rawinfo_parse. Proc definitions only at
# source time. Also listed in src/Makefile.in's /local/install_shares — a helper
# .tcl that is sourced but NOT installed works in the source tree and fails for
# every installed user, which is why test_results_select pins both halves.
source $XSCHEM_SHAREDIR/results.tcl
# Calculator — waveform expression builder (calc; doc/claude/specs/calculator.md).
# Proc definitions only at source time; the window is built on first calc::open.
source $XSCHEM_SHAREDIR/calculator.tcl
# Results Display Window -- the read-only, selectable, copyable pane that
# renders the operating-point parameter set a run's raw actually holds for one
# device (rdw; doc/claude/specs/op_param_lists.md section 4.2, feature 1245).
# Proc definitions only at source time; the window is built on the first
# rdw::open, and every Tk command inside sits behind rdw::have_tk -- this
# `source` block is UNGUARDED, so a Tk command run at source time would abort
# startup (issue 0663). Reaches the simulator only through ase::backend_hook,
# so it must follow ase.tcl, and reads device paths only through
# op_annot::devpath, so it must follow op_annot.tcl. Also listed in
# src/Makefile.in's /local/install_shares -- a helper .tcl that is sourced but
# NOT installed works in the source tree and segfaults for every installed
# user (issue 0424).
source $XSCHEM_SHAREDIR/rdw.tcl
# The OP Analyzer (doc/claude/specs/op_analyzer.md): a resident ngspice, the
# engine, the window. Installed by the same list as rdw.tcl above.
source $XSCHEM_SHAREDIR/opserver.tcl
source $XSCHEM_SHAREDIR/opa.tcl
source $XSCHEM_SHAREDIR/opa_window.tcl
# Slick per-field "Edit Properties" form (replaces the legacy raw-text dialog)
source $XSCHEM_SHAREDIR/property_form.tcl
# The test case a refused move leaves while the FLUID trace is on, and its replay (issue
# 1817). Proc definitions only. Listed in src/Makefile.in's install_shares (issue 0424).
source $XSCHEM_SHAREDIR/fluid_case.tcl
# Alt-2 schematic<->symbol view toggle (action view.toggle_view_type;
# doc/claude/specs/alt2_toggle_view.md). Sourced unconditionally so the default keymap
# binding works without cadence_style_rc; depends on library_defs.tcl above.
source $XSCHEM_SHAREDIR/alt2_toggle_view.tcl
# Replay keybindings.csv / mousebindings.csv (share-dir defaults, then the user's
# USER_CONF_DIR copies) through `xschem bind` -- file-editable input remapping.
# The shipped defaults mirror the built-in C table, so this is a no-op until a
# file is edited or a user copy exists (Phase 3d.4b).
load_input_bindings
# Action-log Layer A: push each row's canonical command into the C action
# registry as the replay command logged when a C-BACKED action dispatches.
# The csv is the single source of commands -- nothing is hand-written in C.
# nolog=1 rows are flagged in the registry instead (Phase 3 slice D): the
# dispatch logs nothing for them, C- or Tcl-backed. Two reasons a row is
# nolog: the csv command is not behavior-equivalent to the dispatched C fn
# (attach_labels), or it is a gesture START whose effect is logged at the
# gesture END (Layer C) -- a start line would double-log the gesture, and
# place_symbol/place_text open dialogs when a log is sourced.
# Ids unknown to the C registry (menu-only rows) are ignored by the C side.
foreach row $action_table {
  if {[dict exists $row nolog] && [dict get $row nolog] ne {}} {
    xschem set_action_nolog [dict get $row id]
    continue
  }
  set acmd [dict get $row command]
  if {$acmd eq {}} continue
  xschem set_action_log_cmd [dict get $row id] $acmd
}

# CIW (Command Interpreter Window): live action-log pane + command entry
# (doc/claude/specs/action_logging.md section 3). Auto-opened for interactive sessions
# in the build-widgets block below.
## ⚠ CAUGHT, DELIBERATELY (issue 0658). This was a BARE `source`, and a bare
## source here is not survivable: a Tcl error anywhere in ciw.tcl (or an absent
## file -- the pure issue-0424 shape) propagates OUT of xschem.tcl,
## source_tcl_file() (src/xinit.c:1513) merely prints it and returns, and
## Tcl_AppInit walks on into `tclgetdoublevar(cairo_font_line_spacing)` against
## variables the rest of this file never got to set. Measured three ways: exit
## 139, SIGSEGV at startup, script never runs. Catching it turns that into a
## degraded-but-alive session in which the bootstrap channel above still carries
## every notice to the durable log. NOT a silent continue (0423's standing
## objection): notify_degraded_once announces it, ONCE, on stderr and in the log.
if {[catch {source $XSCHEM_SHAREDIR/ciw.tcl} ciw_source_err]} {
  xschem::notify_degraded_once "src/ciw.tcl failed to source: $ciw_source_err"
}

# Tip of the day, asked as a quiz (doc/claude/specs/startup_quiz.md). Proc
# definitions only at source time; the question bank beside it is read the first
# time a question is needed. CAUGHT, like ciw.tcl above and for the same reason:
# nothing else depends on this file, so a session without it is a session
# without the quiz, announced once, and not an aborted startup. Every later use
# of a startup_quiz:: proc in this file is behind an `info commands` test.
# Both files are also listed in src/Makefile.in's /local/install_shares.
#
# The announcement is NOT xschem::notify_degraded_once, although ciw.tcl's is: a
# missing tip file is not a fault of the notice channel, and that proc's FAULT
# latch is one-shot (issue 0664), so spending it here would leave the session's
# first real channel fault (a ciw_create failure, a raise in notify_safe) with
# nothing said at all. The same two sinks, stderr and the durable log, without a
# latch: this line runs once per session.
#
# Then the engine's namespace goes. A file that fails PARTWAY (cut short, or a
# slip in an edit) has already defined every proc above the failing command,
# because `source` runs it one command at a time; each later guard tests one proc
# (`info commands`: the Help entries, load_conf's call, Tcl_AppInit's launch
# hook), so without this the session would announce no quiz and then show one,
# in a window whose buttons call procs that were never defined. Then the two
# src/actions.csv rows that name engine procs leave the action table, or the
# command palette (which lists every command row) would offer two entries that
# do nothing when picked. tests/headless/test_startup_quiz.tcl band M starts
# sessions without the file and with one that fails partway.
if {[catch {source $XSCHEM_SHAREDIR/startup_quiz.tcl} startup_quiz_source_err]} {
  set startup_quiz_l "the tip of the day is not available in this session:\
 src/startup_quiz.tcl failed to source: $startup_quiz_source_err"
  catch {puts stderr "xschem: $startup_quiz_l" ; flush stderr}
  catch {xschem::notify_log $startup_quiz_l error}
  catch {namespace delete ::startup_quiz}
  set startup_quiz_keep {}
  foreach row $action_table {
    if {[string match {startup_quiz::*} [dict get $row command]]} continue
    lappend startup_quiz_keep $row
  }
  set action_table $startup_quiz_keep
  unset startup_quiz_l startup_quiz_keep
}

# issue 0123: Help>Debug FLUID_TRACE control. Start picks a PID-named file in the system temp dir
# and hands the path to the C side (`xschem fluid_trace start <path>`), then reports it in the CIW so
# the user knows where to find it. Stop closes it. Portable temp-dir pick (TMPDIR/TEMP/TMP, else /tmp).
# While it is on, a refused move is also saved as a test case beside the log (issue 1817, fluid_case.tcl).
proc fluid_trace_start {} {
  set fn [file join [fluid_case::tmpdir] "xschem_fltrace_[pid].log"]
  set path [xschem fluid_trace start $fn]
  if {[info procs ciw_echo] ne {}} {
    if {$path ne {}} { ciw_echo "FLUID trace STARTED -> $path (a refused move will be saved as a test case beside it)" result } \
    else { ciw_echo "FLUID trace: could NOT open $fn" error }
  }
}
proc fluid_trace_stop {} {
  set path [xschem fluid_trace stop]
  if {[info procs ciw_echo] ne {}} {
    if {$path ne {}} { ciw_echo "FLUID trace STOPPED -> $path" result } \
    else { ciw_echo "FLUID trace stopped (no file was open)" result }
  }
}
# One menu entry, not two: the trace is a binary state, so the menu offers the only
# transition that is legal right now. Start and Stop as permanent siblings made the
# user pick the verb AND remember the state; half the time the pick was a no-op.
proc fluid_trace_toggle {} {
  if {[xschem fluid_trace status] eq {on}} { fluid_trace_stop } else { fluid_trace_start }
}
# -postcommand hook on Help>Debug: relabel the single entry from the C-side state just
# before the menu is posted. Driven by `status` rather than a Tcl mirror variable so a
# FLUID_TRACE=... env launch (traced without anyone touching the menu) shows "Stop" too.
proc fluid_trace_menu_update {m} {
  if {![winfo exists $m]} return
  if {[catch {xschem fluid_trace status} st]} return
  set lab [expr {$st eq {on} ? "Stop FLUID trace" : "Start FLUID trace"}]
  catch {$m entryconfigure {*FLUID trace} -label $lab}
}

## ISSUE 0682 -- THE VIEW-MENU PAIR THAT LIVED HERE IS GONE, AND THIS NOTE IS
## ITS HEADSTONE so the next person does not "restore" it.
##
## `annot_show_menu_sync` (PULL, the View > Show submenu's -postcommand) and
## `annot_show_menu_apply` (PUSH, both checkbuttons' -command) existed ONLY to
## serve the `View > Show / Hide` annotation pair added by issue 0457(b) on
## 2026-08-22 -- measured, exactly three call sites in src/, all of them that
## pair. On 2026-08-24, driving the shipped feature on a real sky130 bench, the
## same user REVERSED that placement, verbatim: "What is View > Show? We want to
## be like Cadence. It needs to ONLY be in ASE-L > Results > Annotate >
## Operating Point Info", and "results (including OP info) only make sense when
## there is a result loaded - meaning an ASE-L is active, to which this schematic
## is 'bound'". 0457(b) answered the question it was asked (where can this control
## live with no new C code); this is a change of DESTINATION, not a repair.
##
## The control now lives in src/ase_window.tcl as `ase::ui::annot_apply` /
## `annot_menu_sync` / `annot_mask` / `annot_goto_design` / `annot_ensure_loaded`,
## hung off the session window's `Results > Annotate` submenu, greyed by
## `ase::has_results` (src/ase.tcl). It has to do more than these two procs did,
## because an ASE-L window is a plain Tk toplevel and the mask is per DESIGN
## CONTEXT -- see the header there.
##
## THE THREE CHORDS ARE UNAFFECTED: `6` / `Alt-6` / `Ctrl-6` (cadence_style_rc)
## write the mask themselves through cadence::annot_mode (utils/annot_mode.tcl),
## never through these procs. Issue 0678 confirmed all three on a real bench.
##
## Guards: tests/headless/test_annot_show_menu.tcl rows B1-B10 (the deletion,
## plus the anti-hollow rows that the replacement exists), and
## test_op_annot.tcl N22/N22b/N22c (which writer lives in which file).

# --- 0683 / R-0653-d req 2: THE ANNOTATION MENU LABELS, ONE SOURCE ------------
#
# The user's 2026-08-25 ruling on issue 0683 is "both stock items check for a live
# bound session and refuse with a clear message naming the ASE-L path if there is
# none". A refusal that names a menu path has to name the path the user can
# actually see, so the two entry labels, the remedy entry's label and the four
# cascade labels above them are DEFINED HERE and the menubar below is BUILT from
# them -- the printed sentence and the widget cannot drift apart because they are
# the same string.
#
# ⚠ THE DRIFT THIS PREVENTS IS MEASURED, NOT HYPOTHETICAL. src/ase_window.tcl's
# `lbl_outputs` / `lbl_save_all` / `lbl_save_op_params` (~:3173) were added for
# exactly this reason after a remedy printed `Outputs > Save All` while the menu
# read `Outputs > Save All… > Save device OP parameters (gm, gds, vth, ...)` --
# one word off, entirely plausible, and `string match` against both constants
# returned 0 (issue 0661). This is that pattern, ported.
#
# ⚠ THE CONSTANTS MUST KEEP RETURNING THE STRINGS THE MENUS ARE LOOKED UP BY:
# tests/headless/test_annot_show_menu.tcl rows C2/C6 read the labels back OFF THE
# LIVE WIDGETS and compare them to BOTH these procs AND the literal goldens, which
# is what stops a constant-vs-constant tautology (the test_ase_window W1t
# discipline). Renaming an entry is a deliberate act; doing it here moves the
# refusal message with it.
#
# `>`-separated, because that is the shipped convention for a printed menu path
# (ase::ui::remedy_op_params_menu) and nothing in these labels contains a `>`.
proc annot_lbl_waves        {} { return {Waves} }
proc annot_lbl_op_annotate  {} { return {Op Annotate} }
proc annot_lbl_simulation   {} { return {Simulation} }
proc annot_lbl_graphs       {} { return {Graphs} }
proc annot_lbl_annotate_op  {} { return {Annotate Operating Point into schematic} }
proc annot_lbl_tools        {} { return {Tools} }
proc annot_lbl_launch_ase   {} { return {Launch ASE-L} }

## The two stock annotation entry points, as the user reads them in the menubar.
proc annot_menu_path_waves_op {} {
  return "[annot_lbl_waves] > [annot_lbl_op_annotate]"
}
proc annot_menu_path_graphs_op {} {
  return "[annot_lbl_simulation] > [annot_lbl_graphs] > [annot_lbl_annotate_op]"
}
## WHERE THE FUNCTION WENT. The ruling's own words: the refusal message is more
## useful than a missing menu "because it tells the user where the function
## went", so this path is the message's payload and not decoration.
proc annot_remedy_menu {} {
  return "[annot_lbl_tools] > [annot_lbl_launch_ase]"
}

# ===========================================================================
# ISSUE 1256 -- THE TWO STOCK Op-Annotate DOORS SAY WHAT THE CHORDS SAY
# ===========================================================================
# `Waves > Op Annotate` and `Simulation > Graphs > Annotate Operating Point into
# schematic` both PRESERVE bit 3 of the mask on purpose (issue 1246) and then
# said nothing at all -- so a user who armed the schematic-parameter declutter
# and then annotated from the MENU got a stripped sheet and not a word about
# why, while the cadence chords describe the same state in full. Two doors, one
# state, two descriptions: that IS the defect.
#
# ⚠ ONE PROC FOR BOTH DOORS, BECAUSE DUPLICATING IT WOULD REBUILD 1256 ONE LAYER
# UP. The two -command bodies are byte-identical duplicates of each other; a copy
# of this tail in each is two more places for one sentence to drift. Row A63 of
# tests/headless/test_annot_declutter_1244.tcl asserts exactly that shape --
# ZERO spellings of the sentence in this file, the cadence mint named on exactly
# ONE code line, and both live -command scripts tailing into this proc.
#
# ⚠ IT OWNS THE REFRESH PAIR, AND THE PAIR IS ALSO THE MEASUREMENT. Bboxes change
# when hidden texts appear (the `Show hidden texts` checkbutton's own pair, with
# annot_show_sync_cache() riding inside the first), and the declutter rung bumps
# `annot_declutter_count` as it removes each text -- so bracketing the pair with
# two reads of that counter answers "did anything actually get hidden" without
# re-deriving the gate. That question is issue 1257 and it is not optional here:
# after the value gate a sheet with no results file carries bit0|bit3 and hides
# NOTHING, so a menu that spoke on the mask alone would ship 1257 in stock code.
#
# ⚠ NOTHING CADENCE-SPECIFIC MAY BE REQUIRED. `::cadence` does not exist in stock
# xschem, so the mint is BORROWED behind an `info commands` guard and this proc
# is silent -- not broken, silent -- wherever the profile is not loaded. It emits
# only the declutter sentence, trimmed to stand alone, and only where something
# was hidden; every other state stays as quiet as it has always been, because a
# stock menu is not the place to grow a state machine the chords already own.
proc annot_declutter_say {} {
  set a {}
  catch {set a [xschem get annot_declutter_count]}
  xschem update_all_sym_bboxes
  xschem redraw
  set b {}
  catch {set b [xschem get annot_declutter_count]}
  set hid 0
  if {[string is integer -strict $a] && [string is integer -strict $b] && $b > $a} { set hid 1 }
  # ONE line names the cadence mint, and it is this one: the sentence itself is
  # spelled nowhere in this file (invariant I1, row A63 leg 1).
  set cl ::cadence::_annot_declutter_clause
  if {![llength [info commands $cl]]} { return 0 }
  set mask 0
  catch {set mask [xschem get annot_show]}
  set m {}
  catch {set m [$cl $mask $hid]}
  set m [string trim $m]
  if {$m eq {}} { return 0 }
  # Through the surface's own 255-byte trimmer, never a second one: the C field
  # behind the status line is `char statusmsg_text[256]` (src/xschem.h).
  catch {xschem statusmsg -hold [::cadence::_annot_fit $m]}
  return 1
}

proc build_widgets { {topwin {} } } {
  global canvas_height canvas_width
  global XSCHEM_SHAREDIR tabbed_interface simulate_bg OS sim
  global dark_gui_colorscheme draw_crosshair grid_point_size
  global color_ps transparent_svg menu_debug_var enable_stretch
  global netlist_show flat_netlist split_files compare_sch intuitive_interface
  global draw_grid big_grid_points sym_txt change_lw incr_hilight symbol_width cadence_compat
  global cadsnap cadgrid draw_window toolbar_visible hide_symbols undo_type snap_cursor
  global disable_unique_names persistent_command autotrim_wires infix_interface orthogonal_wiring en_hilight_conn_inst
  global local_netlist_dir editor netlist_type netlist_dir spiceprefix
  if { $dark_gui_colorscheme} {
    set selectcolor white
  } else {
    set selectcolor black
  }

  menu $topwin.menubar -tearoff 0 -borderwidth 0 -takefocus 0

  $topwin.menubar add cascade -label "File" -menu $topwin.menubar.file
  menu $topwin.menubar.file -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label "Edit" -menu $topwin.menubar.edit
  menu $topwin.menubar.edit -tearoff 0 -takefocus 0 -postcommand [list edit_menu_post $topwin]
  $topwin.menubar add cascade -label "Options" -menu $topwin.menubar.option
  menu $topwin.menubar.option -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label "View" -menu $topwin.menubar.view
  menu $topwin.menubar.view -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label "Properties" -menu $topwin.menubar.prop
  menu $topwin.menubar.prop -tearoff 0 -takefocus 0

  $topwin.menubar add cascade -label "Layers" -menu $topwin.menubar.layers
  menu $topwin.menubar.layers -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label [annot_lbl_tools] -menu $topwin.menubar.tools
  menu $topwin.menubar.tools -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label "Symbol" -menu $topwin.menubar.sym
  menu $topwin.menubar.sym -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label "Highlight" -menu $topwin.menubar.hilight
  menu $topwin.menubar.hilight -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label [annot_lbl_simulation] -menu $topwin.menubar.simulation
  menu $topwin.menubar.simulation -tearoff 0 -takefocus 0
  $topwin.menubar add cascade -label "Help" -menu $topwin.menubar.help
  menu $topwin.menubar.help -tearoff 0 -takefocus 0

  if {$topwin eq {}} {
    . configure -menu .menubar
  } else {
    $topwin configure -menu $topwin.menubar
  }

  ## menubuttons not used anymore, but keep code if needed in the future
  ## activate menus when hovering the mouse, even without button pressed
  # bind Menubutton <Motion> { tk::MbMotion %W down %X %Y}

  $topwin.menubar.help add command -label "Help" -command "textwindow \"${XSCHEM_SHAREDIR}/xschem.help\" ro" \
       -accelerator {?}
  $topwin.menubar.help add command -label "Keys" -command "textwindow \"${XSCHEM_SHAREDIR}/keys.help\" ro"
  $topwin.menubar.help add command -label "Show Keybindings" -command "show_bindkeys"
  # Keyboard cheat-sheet generated from actions.csv (always accurate; supersedes
  # the hand-maintained keys.help prose).
  $topwin.menubar.help add command -label "Keybindings (from table)" -command "show_keybindings_help"
  $topwin.menubar.help add command -label "Command palette" -command "command_palette $topwin" \
       -accelerator {Ctrl+Shift+P}
  # Tip of the day, asked as a quiz (doc/claude/specs/startup_quiz.md). The
  # checkbutton is the same switch (::startup_quiz) as the dialog's "Don't show
  # anymore" box and the command palette's toggle.
  if {[info commands ::startup_quiz::show] ne {}} {
    $topwin.menubar.help add command -label "Tip of the day (quiz)..." -command {startup_quiz::show}
    $topwin.menubar.help add checkbutton -label "Tip of the day at startup" -variable startup_quiz \
       -selectcolor $selectcolor -command {startup_quiz::pref_changed}
  }
  $topwin.menubar.help add command -label "About XSCHEM" -command "about"
  # issue 0123: runtime FLUID_TRACE control. ONE entry that flips between Start and Stop,
  # relabelled by the -postcommand from the C-side `fluid_trace status`. Start opens a
  # PID-named trace file and reports the name in the CIW; Stop flush+closes it. Lets a user
  # capture a fluid-editing trace on demand without relaunching with FLUID_TRACE=...
  # See doc/claude/WIRING.md.
  $topwin.menubar.help add separator
  menu $topwin.menubar.help.debug -tearoff 0 -takefocus 0 \
     -postcommand [list fluid_trace_menu_update $topwin.menubar.help.debug]
  $topwin.menubar.help add cascade -label "Debug" -menu $topwin.menubar.help.debug
  $topwin.menubar.help.debug add command -label "Start FLUID trace" -command {fluid_trace_toggle}

  # File menu is generated from the action registry (actions.csv). The parent
  # menu widget $topwin.menubar.file is created above; submenus (Image export,
  # Open recent) are created by the generator. Other menus remain hand-written.
  build_menu_from_table $topwin file
  $topwin.menubar.option add checkbutton -label "Color Postscript/SVG" -variable color_ps \
     -selectcolor $selectcolor -command {
        if { $color_ps==1 } {xschem set color_ps 1} else { xschem set color_ps 0}
     }
  $topwin.menubar.option add checkbutton -selectcolor $selectcolor  \
     -label "Transparent SVG background" -variable transparent_svg
  $topwin.menubar.option add checkbutton -label "Debug mode" -variable menu_debug_var \
    -selectcolor $selectcolor  -command {
        if { $menu_debug_var==1 } {xschem debug 1} else { xschem debug 0}
     }
  $topwin.menubar.option add checkbutton -selectcolor $selectcolor \
     -label "Undo buffer on Disk" -variable undo_type \
     -onvalue disk -offvalue memory -command {switch_undo}
  $topwin.menubar.option add checkbutton -label "Enable stretch" -variable enable_stretch \
     -selectcolor $selectcolor  -accelerator Y \
     -command {
       # Route the menu toggle through toggle_stretch_cmd so it self-logs the ABSOLUTE
       # resolved state (atom 16 / 0062 tail) -- a bare -variable checkbutton flips the tcl
       # var but records nothing. Tk has ALREADY flipped enable_stretch to the new value;
       # undo that pre-flip so `xschem toggle_stretch` performs exactly one net flip (to the
       # same new value) AND logs `xschem set enable_stretch <new>`.
       set enable_stretch [expr {!$enable_stretch}]
       xschem toggle_stretch
     }
  $topwin.menubar.option add checkbutton -label "Enable pin selection (click a pin to select it)" \
     -variable en_pin_select -selectcolor $selectcolor \
     -command {xschem set en_pin_select $en_pin_select}
  $topwin.menubar.option add checkbutton -label "Enable infix-interface" -variable infix_interface \
     -selectcolor $selectcolor
  $topwin.menubar.option add checkbutton -label "Enable orthogonal wiring" -variable orthogonal_wiring \
     -selectcolor $selectcolor  -accelerator Shift-L \
     -command {
       # Route through toggle_orthogonal_wiring_cmd: applies the manhattan_lines + rubber
       # redraw side effects AND self-logs the ABSOLUTE resolved state (atom 16 / 0062 tail).
       # A bare -variable checkbutton flipped only the tcl var -- no side effect, no log, and
       # this menu is the ONLY interactive control (the verb has no key). Undo Tk's pre-flip so
       # the cmd's single flip lands on the shown value and logs `xschem set orthogonal_wiring <new>`.
       set orthogonal_wiring [expr {!$orthogonal_wiring}]
       xschem toggle_orthogonal_wiring
     }
  $topwin.menubar.option add checkbutton -label "Keep stub out of moved pins (exit stub)" \
     -selectcolor $selectcolor -variable wire_exit_stub
  $topwin.menubar.option add checkbutton -label "Unsel. partial sel. wires after stretch move" \
     -selectcolor $selectcolor -variable unselect_partial_sel_wires

  $topwin.menubar.option add checkbutton -label "Auto Join/Trim Wires" -variable autotrim_wires \
     -selectcolor $selectcolor -command {
         if {$autotrim_wires == 1} {
           xschem trim_wires
           xschem redraw
         }
     }
  $topwin.menubar.option add checkbutton -selectcolor $selectcolor \
    -label "Persistent wire/line place command" -variable persistent_command
  $topwin.menubar.option add checkbutton -label "Intuitive Click & Drag interface" \
    -variable intuitive_interface -selectcolor $selectcolor \
    -command {xschem set intuitive_interface $intuitive_interface}
  # cadence_compat is read fresh from this Tcl variable by the C side, so the
  # checkbutton needs no extra notify. Turning it on also enables Auto Join/Trim
  # Wires via the cadence_compat write-trace (see cadence_compat_sync).
  $topwin.menubar.option add checkbutton -label "Cadence Compatible" \
    -variable cadence_compat -selectcolor $selectcolor
  # Fluid editing: first-click grab of an object tip/edge (rect corner+edge, line/wire
  # end, arc endpoint) -> drag stretches, no pre-select, independent of enable_stretch.
  # Read fresh from this Tcl variable by the C side (doc/claude/specs/fluid_editing.md);
  # no notify needed. Independent of Cadence Compatible so it can be toggled on its own.
  $topwin.menubar.option add checkbutton -label "Fluid editing (first-click tip/edge grab)" \
    -variable fluid_editing -selectcolor $selectcolor
  # Hover fly-lines: on hover, draw transient flight lines from the net under the cursor to its
  # implicitly-connected clusters (labels/pins/global, no drawn wire). Read fresh from this Tcl
  # variable by the C side (doc/claude/specs/hover_flylines.md); the redraw erases a lingering
  # star immediately on toggle-off (flyline_restamp() is gated on the var, so it won't re-appear).
  $topwin.menubar.option add checkbutton -label "Show hover fly-lines (implicit connectivity)" \
    -variable flylines -selectcolor $selectcolor -command {xschem redraw}

  $topwin.menubar.option add cascade -label "Crosshair" \
       -menu $topwin.menubar.option.crosshair
  menu $topwin.menubar.option.crosshair -tearoff 0 -takefocus 0

  $topwin.menubar.option.crosshair add checkbutton -label "Draw snap cursor" \
    -variable snap_cursor -selectcolor $selectcolor  -accelerator {Alt-Z}
  $topwin.menubar.option.crosshair add checkbutton -label "Draw crosshair" \
    -variable draw_crosshair -selectcolor $selectcolor -accelerator {Alt-X}
  $topwin.menubar.option.crosshair add command -label "Crosshair size" \
    -command {
      input_line "Enter crosshair size (int, 0 = full screen width):" \
          "set crosshair_size" $crosshair_size
    }
  $topwin.menubar.option add command -label "Replace \[ and \] for buses in SPICE netlist" \
     -command {
       input_line "Enter two characters to replace default bus \[\] delimiters:" "set bus_replacement_char"
     }
  $topwin.menubar.option add checkbutton \
    -selectcolor $selectcolor -label "Group bus slices in Verilog instances" -variable verilog_bitblast
  # accelerators blanked: these ops ship UNBOUND (no built-in key); they are
  # user-bound via `xschem bind` (doc/claude/specs/keybind_snap_grid_actions.md). The live
  # cheat-sheet (show_bindkeys) reflects whatever the user actually bound.
  $topwin.menubar.option add checkbutton -label "Draw grid" -variable draw_grid \
     -selectcolor $selectcolor -accelerator {} \
     -command {
       xschem redraw
     }
  $topwin.menubar.option add command -label "Half Snap Threshold" -accelerator {} -command {
         xschem set cadsnap [expr {$cadsnap / 2.0} ]
       }
  $topwin.menubar.option add command -label "Double Snap Threshold" -accelerator {} -command {
         xschem set cadsnap [expr {$cadsnap * 2.0} ]
       }
  $topwin.menubar.option add checkbutton -label "Variable grid point size" -variable big_grid_points \
     -selectcolor $selectcolor -command { xschem redraw }
  $topwin.menubar.option add separator

  $topwin.menubar.option add checkbutton -label "No XCopyArea drawing model" -variable draw_window \
         -selectcolor $selectcolor -accelerator {Ctrl+$} \
         -command {
           if { $draw_window == 1} { xschem set draw_window 1} else { xschem set draw_window 0}
         }

  $topwin.menubar.option add checkbutton -label "Fix for GPUs with broken tiled fill" \
         -selectcolor $selectcolor -variable fix_broken_tiled_fill \
         -command {
           if { $fix_broken_tiled_fill == 1} {
             xschem set fix_broken_tiled_fill 1
           } else {
             xschem set fix_broken_tiled_fill 0
           }
           xschem resetwin 1 1 1 0 0
           xschem redraw
         }
  $topwin.menubar.option add checkbutton -label "Fix broken RDP mouse coordinates" \
     -selectcolor $selectcolor -variable fix_mouse_coord -command {xschem set fix_mouse_coord $fix_mouse_coord}

  $topwin.menubar.option add separator

  $topwin.menubar.option add cascade -label "Netlist format / Symbol mode" \
       -menu $topwin.menubar.option.netlist
  menu $topwin.menubar.option.netlist -tearoff 0 -takefocus 0

  $topwin.menubar.option.netlist add checkbutton -label "Flat netlist" -variable flat_netlist \
     -selectcolor $selectcolor -accelerator : \
     -command {
        if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}
     }
  $topwin.menubar.option.netlist add checkbutton -label "Split netlist" -variable split_files \
     -selectcolor $selectcolor -accelerator {}
  $topwin.menubar.option.netlist add radiobutton -label "Spectre netlist"\
       -background grey60 -variable netlist_type -value spectre -accelerator {Ctrl+Shift+V} \
       -selectcolor $selectcolor -command "xschem set netlist_type spectre; xschem redraw"
  $topwin.menubar.option.netlist add radiobutton -label "Spice netlist"\
       -background grey60 -variable netlist_type -value spice -accelerator {Ctrl+Shift+V} \
       -selectcolor $selectcolor -command "xschem set netlist_type spice; xschem redraw"
  $topwin.menubar.option.netlist add radiobutton -label "VHDL netlist"\
       -background grey60 -variable netlist_type -value vhdl -accelerator {Ctrl+Shift+V} \
       -selectcolor $selectcolor -command "xschem set netlist_type vhdl; xschem redraw"
  $topwin.menubar.option.netlist add radiobutton -label "Verilog netlist"\
       -background grey60 -variable netlist_type -value verilog -accelerator {Ctrl+Shift+V} \
       -selectcolor $selectcolor -command "xschem set netlist_type verilog; xschem redraw"
  $topwin.menubar.option.netlist add radiobutton -label "tEDAx netlist" \
       -background grey60 -variable netlist_type -value tedax -accelerator {Ctrl+Shift+V} \
       -selectcolor $selectcolor -command "xschem set netlist_type tedax; xschem redraw"
  $topwin.menubar.option.netlist add radiobutton -label "Symbol global attrs" \
       -background grey60 -variable netlist_type -value symbol -accelerator {Ctrl+Shift+V} \
       -selectcolor $selectcolor -command "xschem set netlist_type symbol; xschem redraw"
  $topwin.menubar.edit add command -label "Undo" -command "xschem undo; xschem redraw" -accelerator U
  $topwin.menubar.edit add command -label "Redo" -command "xschem redo; xschem redraw" -accelerator {Shift+U}
  $topwin.menubar.edit add command -label "Copy" -command "xschem copy" -accelerator Ctrl+C
  $topwin.menubar.edit add command -label "Cut" -command "xschem cut"   -accelerator Ctrl+X
  $topwin.menubar.edit add command -label "Paste" -command "xschem paste" -accelerator Ctrl+V
  $topwin.menubar.edit add command -label "Delete" -command "xschem delete" -accelerator Del
  $topwin.menubar.edit add command -label "Select all" -command "xschem select_all" -accelerator Ctrl+A
  $topwin.menubar.edit add command -label "Create Instance" -command "xschem create_instance"
  $topwin.menubar.edit add command -label "Duplicate objects" -command "xschem copy_objects" -accelerator C
  $topwin.menubar.edit add command -label "Move objects" -command "xschem move_objects" -accelerator M
  $topwin.menubar.edit add command -label "Move objects stretching attached wires" \
      -command "xschem move_objects stretch" -accelerator Control+M
  $topwin.menubar.edit add command -label "Move objects adding wires to connected pins" \
      -command "xschem move_objects kissing" -accelerator Shift+M
  $topwin.menubar.edit add command -label "Horizontal Flip in place selected objects" -state normal \
     -command {xschem flip_in_place} -accelerator {Alt-F}
  $topwin.menubar.edit add command -label "Vertical Flip in place selected objects" -state normal \
     -command {xschem flipv_in_place} -accelerator {Alt-V}
  $topwin.menubar.edit add command -label "Rotate in place selected objects" -state normal \
      -command {xschem rotate_in_place} -accelerator {Alt-R}
  $topwin.menubar.edit add command -label "Vertical Flip selected objects" -state normal \
     -command {xschem flipv} -accelerator {Shift-V}
  $topwin.menubar.edit add command -label "Horizontal Flip selected objects" -state normal \
     -command {xschem flip} -accelerator {Shift-F}
  $topwin.menubar.edit add command -label "Rotate selected objects" -state normal \
      -command {xschem rotate} -accelerator {Shift-R}
  $topwin.menubar.edit add command -label "Toggle Case" -command toggle_case
  $topwin.menubar.edit add radiobutton -label "Unconstrained move" -variable constr_mv \
     -selectcolor $selectcolor -background grey60 -value 0 -command {xschem set constr_mv 0}
  $topwin.menubar.edit add radiobutton -label "Constrained Horizontal move" -variable constr_mv \
     -selectcolor $selectcolor -background grey60 -value 1 -accelerator H -command {xschem set constr_mv 1}
  $topwin.menubar.edit add radiobutton -label "Constrained Vertical move" -variable constr_mv \
     -selectcolor $selectcolor -background grey60 -value 2 -accelerator V -command {xschem set constr_mv 2}
  $topwin.menubar.edit add command -label "Push schematic" -command "hi_descend" -accelerator E
  $topwin.menubar.edit add command -label "Push symbol" -command "xschem descend_symbol" -accelerator I
  $topwin.menubar.edit add command -label "Pop" -command "xschem go_back" -accelerator Ctrl+E
  $topwin.menubar.edit add separator
  # self-aware read-only toggle: edit_menu_post (the menu -postcommand) flips this
  # label to "Make Editable" / "Make Read Only" per window and greys out the
  # object-mutating entries above when the current view is read-only.
  $topwin.menubar.edit add command -label "Make Read Only" -command toggle_readonly

  $topwin.menubar add command -label { - } -state disabled
  $topwin.menubar add command -label Netlist -background {#888888} \
    -activebackground orange -command {xschem netlist -erc}

  $topwin.menubar add command -label Simulate -background green -background {#888888} \
    -activebackground orange -command {
     simulate_from_button
  }

  $topwin.menubar add cascade -label [annot_lbl_waves] -background {#888888} \
    -activebackground orange -menu $topwin.menubar.waves
  menu  $topwin.menubar.waves -tearoff 0 -takefocus 0
  $topwin.menubar.waves add command -label {External viewer} -command {waves external}
  $topwin.menubar.waves add separator
  $topwin.menubar.waves add command -label Clear -command {xschem raw_clear}
  $topwin.menubar.waves add separator
  $topwin.menubar.waves add command -label {Load first analysis found} -command {waves {}}
  $topwin.menubar.waves add command -label [annot_lbl_op_annotate] -command {
     # --- ISSUE 0683, THE USER'S RULING OF 2026-08-25 -------------------------
     #   "Refuse without a bound session. Both stock items check for a live bound
     #    session and refuse with a clear message naming the ASE-L path if there
     #    is none."
     # The trade was stated in the question and accepted: stock xschem with no
     # ASE-L can no longer annotate at all. Two alternatives were explicitly
     # rejected -- making this entry a TOGGLE (a second working annotation control
     # outside ASE-L, a partial retreat from issue 0682's ruling) and DELETING it
     # (the refusal is more useful than a missing menu, because it says where the
     # function went). So the entry stays enabled and the guard is a WRAP.
     #
     # ⚠ IT IS THE FIRST STATEMENT OF THE BODY, AND THAT IS FUNCTIONAL. The raw
     # chooser called just below pops a MODAL tk_getOpenFile (~:14518) and
     # rewrites the global `netlist_dir` merely by being read; a refused user must
     # not be made to answer a file dialog first (issue 0683 section 7). The test
     # that pins the ORDER reads this script's own text, so no name of a later
     # statement may appear in this comment.
     #
     # ⚠ A WRAP, NOT AN EARLY `return`. This script is evaluated at global level
     # by Tk, where a TCL_RETURN out of a -command is not a documented no-op; and
     # the wrap is what keeps the mask-writer count in this file at 2, which four
     # committed rows pin (test_op_annot N22/N22b, test_annot_show_menu B6/B10).
     #
     # The guard speaks the refusal itself -- see ase::annot_no_binding_notice in
     # src/ase.tcl for why that message is a new proc rather than a second
     # spelling of ase::no_session_notice.
     # R505b/R505e, FROM `fluid-editing`: this is the one Waves entry that does NOT
     # route through load_raw -- it opens the chooser itself -- so it carries its
     # own copy of the cadence_compat gate rather than inheriting one. It is the
     # LEFT term and && SHORT-CIRCUITS, so in Cadence mode nothing below runs and
     # nothing is read or cleared, which is the property R505 asks for. Its reason
     # is its own (R505e): this item adopts a result without going through
     # Results > Select. It does NOT discard the registry -- the annotate verb does
     # a targeted delete plus an APPENDING read -- so it must not say it does.
     #
     # ⚠ NOTHING NAMED IN A LATER STATEMENT MAY BE NAMED IN THIS COMMENT EITHER,
     # for the reason the block above gives: the row that pins the order does a
     # POSITIONAL scan of this script's raw text, and a mention above the guard
     # reads to it as a call above the guard. Being the left term of the guard's
     # own expression keeps the binding check ahead of both things it must precede.
     #
     # ⚠ `proc waves_op_annotate` IS GONE at this merge. It existed only to host
     # this body, and hosting it there put the binding guard outside the -command
     # script -- leaving a second, unguarded annotation path, which is exactly what
     # 0683's ruling refuses.
     if {![waves_gate_blocked {Waves > Op Annotate} \
           {it adopts a result without going through Results > Select}] &&
         [ase::annot_binding_ok [annot_menu_path_waves_op]]} {
         set tctx::retval [select_raw [xschem get topwindow]]
         set show_hidden_texts 1
         # doc/claude/specs/op_annotation.md step S8, decision D8. S7 put `hide=op`
         # and `hide=opvolt` texts behind xctx->annot_show and made them ignore
         # show_hidden_texts entirely (its decision D3), so this item used to
         # produce a loaded raw and a STILL-DARK annotator -- measured, the
         # carrier's bbox never grew.
         # MASK 3, NOT 1, SINCE ISSUE 0614. D8 deferred the third bit to "the moment
         # bit1 gets producers"; 0614 is that moment -- bit1 now gates every node
         # voltage and branch current XSCHEM's native OP back-annotation paints. An
         # "Op Annotate" that loaded the raw and then hid the voltages it had just
         # resolved would be a worse first run than the dark annotator this line was
         # written to fix.
         # ⚠ NOT A HARD SET SINCE ISSUE 1246 (item A3, 2026-09-02). It used to write a
         # bare 3, which silently cleared bit 3 -- the schematic-parameter declutter
         # (ruling D-8) -- so this menu item and the Ctrl-Alt-6 chord disagreed about
         # whether the parameters were hidden, and the disagreement was invisible
         # until item A3 made the bit hide text. The merge is src/ase_window.tcl's
         # shipped bit-wise idiom: `| 3` arms operating point + node voltages (this
         # item is still a one-click "annotate this cell", not one of the additive
         # chords), `& ~4` drops the HELD TRANSIENT SNAPSHOT of issue 0868 because a
         # fresh operating point is not the sample the held sentence was minted about
         # (ruling D5-1), and bit 3 is left exactly as the user set it.
         # ⚠ `xschem get annot_show`, NEVER `$::annot_show`: the mask is PER-CONTEXT
         # and the Tcl mirror belongs to whichever context wrote it last (row N22c of
         # tests/headless/test_op_annot.tcl pins that trap).
         # The cadence profile's 6 / Ctrl-6 / Alt-6 (utils/annot_mode.tcl) and ASE-L's
         # Results > Annotate pair (issue 0682, src/ase_window.tcl) are the other
         # writers of this mask.
         xschem set annot_show [expr {([xschem get annot_show] | 3) & ~4}]
         if {$tctx::retval ne {}} {
           xschem annotate_op $tctx::retval
         } else {
           xschem annotate_op
         }
         # Bboxes change when hidden texts appear: the `Show hidden texts`
         # checkbutton's own pair, and annot_show_sync_cache() rides inside the
         # first of them (scheduler.c), so no extra sync call is needed. Both
         # live in annot_declutter_say, which runs them and then -- ONLY when the
         # declutter rung really took text off this sheet -- says so on the held
         # status line, in the same words the cadence chords use (issues 1256,
         # 1257). It is silent in stock xschem and silent when nothing was
         # hidden; it writes no mask and moves no guard.
         annot_declutter_say
     }
  }
  $topwin.menubar.waves add command -label Op -command {waves op}
  $topwin.menubar.waves add command -label Dc -command {waves dc}
  $topwin.menubar.waves add command -label Ac -command {waves ac}
  $topwin.menubar.waves add command -label Tran -command {waves tran}
  $topwin.menubar.waves add command -label Noise -command {waves noise}
  $topwin.menubar.waves add command -label Sp -command {waves ac}
  $topwin.menubar.waves add command -label Spectrum -command {waves ac}

  set simulate_bg [$topwin.menubar entrycget Simulate -background]

  # create  $topwin.menubar.layers.menu
  create_layers_menu $topwin
  $topwin.menubar.view add command -label "Redraw" -command "xschem redraw" -accelerator Esc
  $topwin.menubar.view add command -label "Fullscreen" \
     -accelerator "\\" -command "
        if {\$fullscreen == 1} {set fullscreen 2} ;# avoid hiding menu in true fullscreen
        xschem fullscreen $topwin.drw
     "
  $topwin.menubar.view add command -label "Zoom Full" -command "xschem zoom_full" -accelerator F
  $topwin.menubar.view add command -label "Zoom In" -command "xschem zoom_in" -accelerator Shift+Z
  $topwin.menubar.view add command -label "Zoom Out" -command "xschem zoom_out" -accelerator Ctrl+Z
  $topwin.menubar.view add command -label "Zoom box" -command "xschem zoom_box" -accelerator Z
  $topwin.menubar.view add command -label "Set snap value" \
         -command {
         input_line "Enter snap value (float):" "xschem set cadsnap" $cadsnap
       }
  $topwin.menubar.view add command -label "Set grid spacing" \
       -command {
         input_line "Enter grid spacing (float):" "xschem set cadgrid" $cadgrid
       }
  $topwin.menubar.view add command -label "Toggle colorscheme"  -accelerator {Shift+O} -command {
          xschem toggle_colorscheme
       }
  $topwin.menubar.view add command -label "Dim colors"  -accelerator {} -command {
          color_dim
       }
  $topwin.menubar.view add command -label "Change current layer color"  -accelerator {} -command {
          change_color
       }
  $topwin.menubar.view add command -label "Reset all colors to default" \
         -accelerator {} -command {
          reset_colors 1
         }

  $topwin.menubar.view add cascade -label "Selection look" -menu $topwin.menubar.view.sellook
  menu $topwin.menubar.view.sellook -tearoff 0 -takefocus 0
  foreach {sl_lab sl_val} {Classic classic Bright bright {Bright with box} brightbox Halo halo} {
    $topwin.menubar.view.sellook add radiobutton -label $sl_lab -variable selection_style \
      -value $sl_val -selectcolor $selectcolor -command {xschem build_colors; xschem redraw}
  }
  # selection dim (doc/claude/specs/selection_dim.md). The checkbutton goes through
  # `xschem toggle_selection_dim` as Options > Enable stretch goes through its toggle: Tk has
  # flipped the variable already, so it is flipped back and the command then makes the one
  # net flip, says which way in the status line and logs the state reached.
  $topwin.menubar.view add checkbutton -label "Dim unselected objects" -variable selection_dim \
     -selectcolor $selectcolor -accelerator {Ctrl+Alt+Shift+D} \
     -command {
       set selection_dim [expr {!$selection_dim}]
       xschem toggle_selection_dim
     }
  $topwin.menubar.view add cascade -label "Dimming amount" -menu $topwin.menubar.view.seldim
  menu $topwin.menubar.view.seldim -tearoff 0 -takefocus 0
  foreach sd_val {10 20 30 40 50 60 70 80 90} {
    $topwin.menubar.view.seldim add radiobutton -label "$sd_val %" \
      -variable selection_dim_percent -value $sd_val -selectcolor $selectcolor \
      -command [list selection_dim_percent_set $sd_val]
  }
  $topwin.menubar.view.seldim add separator
  $topwin.menubar.view.seldim add command -label "Other..." -command selection_dim_percent_ask
  $topwin.menubar.view add checkbutton -label "Toggle variable line width" -variable change_lw \
     -selectcolor $selectcolor -accelerator {_} -command {xschem set change_lw $change_lw}
  # Off by default: the automatic line width and the junction/pin dot radius then
  # scale with the STARTUP snap, not the live one, so changing the snap spacing does
  # not restyle the drawing. Ticking this restores the old stock coupling.
  $topwin.menubar.view add checkbutton -label "Line width follows snap" \
     -variable linewidth_follows_snap -selectcolor $selectcolor -accelerator {} \
     -command {xschem set linewidth_follows_snap $linewidth_follows_snap}
  $topwin.menubar.view add command -label "Set line width" -accelerator {Alt+-} \
       -command {
         input_line "Enter linewidth (float):" "xschem line_width"
       }
  $topwin.menubar.view add command -label "Set grid point size" \
       -command {
         input_line "Enter Grid point size (int or -1: $grid_point_size)" "set grid_point_size" $grid_point_size
       }
  $topwin.menubar.view add checkbutton -label "Tabbed interface" -variable tabbed_interface \
    -selectcolor $selectcolor -command setup_tabbed_interface

  $topwin.menubar.view add cascade -label "Show / Hide" \
       -menu $topwin.menubar.view.show
  menu $topwin.menubar.view.show -tearoff 0 -takefocus 0

  $topwin.menubar.view.show add checkbutton -label "Show ERC Info window" \
    -selectcolor $selectcolor -variable show_infowindow -command {
       if { $show_infowindow != 0 } {wm deiconify .infotext
       } else {wm withdraw .infotext}
     }
  $topwin.menubar.view.show add command -label "Visible layers"  -accelerator {} \
    -command {
          select_layers
          xschem redraw
       }
  $topwin.menubar.view.show add checkbutton -label "Symbol text" -variable sym_txt \
     -selectcolor $selectcolor  \
     -accelerator {Ctrl+B} -command { xschem set sym_txt $sym_txt; xschem redraw }
  $topwin.menubar.view.show add checkbutton -label "Show Toolbar" -variable toolbar_visible \
     -selectcolor $selectcolor -command "
        if { \$toolbar_visible } \" toolbar_show $topwin\" else \"toolbar_hide $topwin\"
     "
  $topwin.menubar.view.show add checkbutton -label "Horizontal Toolbar" -variable toolbar_horiz \
     -selectcolor $selectcolor -command "
        if { \$toolbar_visible } \" toolbar_hide $topwin; toolbar_show $topwin \"
     "
  $topwin.menubar.view.show add checkbutton -label "Show hidden texts"  -variable show_hidden_texts \
         -selectcolor $selectcolor -command {xschem update_all_sym_bboxes; xschem redraw}
  $topwin.menubar.view.show add checkbutton -label "Draw grid axes"  -variable draw_grid_axes \
         -selectcolor $selectcolor -command {xschem redraw}
  $topwin.menubar.prop add command -label "Edit" -command "xschem edit_prop" -accelerator Q
  $topwin.menubar.prop add command -label "Edit with editor" -command "xschem edit_vi_prop" -accelerator Shift+Q
  $topwin.menubar.prop add command -label "View" -command "xschem view_prop" -accelerator Ctrl+Shift+Q
  $topwin.menubar.prop add command -label "Toggle *_ignore attribute on selected instances" \
     -command "xschem toggle_ignore" -accelerator Shift+T
  $topwin.menubar.prop add command -label "Change selected object insertion order" \
     -command { xschem change_elem_order -1 } -accelerator Shift+S
  $topwin.menubar.prop add command -label "Edit Header/License text" \
     -command { update_schematic_header } -accelerator Shift+B
  $topwin.menubar.prop add command -background red -label "Edit file (danger!)" \
     -command "xschem edit_file" -accelerator Alt+Q

  $topwin.menubar.sym add cascade -label "Show symbols" -menu $topwin.menubar.sym.sym
  menu $topwin.menubar.sym.sym -tearoff 0 -takefocus 0

  $topwin.menubar.sym.sym add radiobutton -label "Show symbol details" \
     -selectcolor $selectcolor -background grey60 -variable hide_symbols -value 0 \
     -command {xschem set hide_symbols $hide_symbols; xschem redraw} -accelerator Alt+B
  $topwin.menubar.sym.sym add radiobutton -label "Show instance Bounding boxes for subcircuit symbols" \
     -selectcolor $selectcolor -background grey60 -variable hide_symbols -value 1 \
     -command {xschem set hide_symbols $hide_symbols; xschem redraw} -accelerator Alt+B
  $topwin.menubar.sym.sym add radiobutton -label "Show instance Bounding boxes for all symbols" \
     -selectcolor $selectcolor -background grey60 -variable hide_symbols -value 2 \
     -command {xschem set hide_symbols $hide_symbols; xschem redraw} -accelerator Alt+B

  # P5 global pin-name visibility tri-state (doc/claude/specs/cadence_pin_name_text.md §4.8).
  # This is a SESSION-GLOBAL view preference (show_pin_names): it governs the pin-name views
  # of every symbol opened for edit, not just the current one, applied via pin_name_shown()
  # on each load. It does NOT affect pin names on placed instances (that is P6). The command
  # sets the var, reconciles the current symbol's name views and redraws.
  $topwin.menubar.sym add cascade -label "Pin names" -menu $topwin.menubar.sym.pinnames
  menu $topwin.menubar.sym.pinnames -tearoff 0 -takefocus 0
  $topwin.menubar.sym.pinnames add radiobutton -label "Auto (per-pin Show name)" \
     -selectcolor $selectcolor -background grey60 -variable show_pin_names -value auto \
     -command {xschem pin_names auto}
  $topwin.menubar.sym.pinnames add radiobutton -label "Show all pin names" \
     -selectcolor $selectcolor -background grey60 -variable show_pin_names -value on \
     -command {xschem pin_names on}
  $topwin.menubar.sym.pinnames add radiobutton -label "Hide all pin names" \
     -selectcolor $selectcolor -background grey60 -variable show_pin_names -value off \
     -command {xschem pin_names off}

  # P7 pin-name ERC (doc/claude/specs/cadence_pin_name_text.md §4.9): report duplicate pin
  # names, owned-but-nameless pins, and un-adopted legacy name labels of the edited symbol.
  # Non-blocking, display only; warnings land in the Info window.
  $topwin.menubar.sym add command -label "Check pin names" \
     -command {xschem check_pin_names}

  # B6 wire-stubs (doc/claude/specs/wire_stub_netlabel.md §4.8): draw a wire stub +
  # outward-reading net-label out of each selected pin (or each unconnected pin of a
  # selected instance). Also the default SPACE key (edit.add_pin_stubs). Net-name
  # options (prefix/suffix/inst-prefix) are CLI-only via `xschem add_pin_stubs`.
  $topwin.menubar.sym add command -label "Add pin stubs + labels" -accelerator {Space} \
     -command {xschem add_pin_stubs}

  $topwin.menubar.sym add command -label "Set symbol width" \
     -command {
        input_line "Enter Symbol width ($symbol_width)" "set symbol_width" $symbol_width
      }
  $topwin.menubar.sym add command -label "Make symbol from schematic" \
     -command {make_symbol_dialog [xschem get schname]} -accelerator A
  $topwin.menubar.sym add command -label "Make schematic from symbol" \
     -command "xschem make_sch" -accelerator Ctrl+L
  $topwin.menubar.sym add command -label "Make schematic and symbol from selected components" \
     -command "xschem make_sch_from_sel" -accelerator Ctrl+Shift+H
  $topwin.menubar.sym add command -label "Attach net labels to component instance" \
     -command "xschem attach_labels" -accelerator Shift+H
  $topwin.menubar.sym add command -label "Create symbol pins from selected schematic pins" \
          -command "schpins_to_sympins" -accelerator Alt+H
  $topwin.menubar.sym add command -label "Place symbol pin" \
          -command "xschem add_symbol_pin" -accelerator P
  $topwin.menubar.sym add command -label "Place schematic input port" \
          -command "xschem net_label 2" -accelerator Ctrl+P
  $topwin.menubar.sym add command -label "Place schematic output port" \
          -command "xschem net_label 3" -accelerator Ctrl+Shift+P
  $topwin.menubar.sym add command -label "Add Wire Label" \
          -command "xschem add_wire_label" -accelerator l
  $topwin.menubar.sym add command -label "Place net wire label" \
          -command "xschem net_label 0" -accelerator Alt+Shift+L
  $topwin.menubar.sym add command -label "Change selected inst. texts to floaters" \
          -command "xschem floaters_from_selected_inst"
  $topwin.menubar.sym add command -label "Unselect attached floaters" \
          -command "xschem unselect_attached_floaters"


  $topwin.menubar.sym add cascade -label "List of nets" -menu $topwin.menubar.sym.list
  menu $topwin.menubar.sym.list -tearoff 0 -takefocus 0

  $topwin.menubar.sym.list add command -label "Print list of highlight nets" \
          -command "xschem print_hilight_net 1" -accelerator J
  $topwin.menubar.sym.list add command -label "Print list of highlight nets, with buses expanded" \
          -command "xschem print_hilight_net 3" -accelerator Alt-Ctrl-J
  $topwin.menubar.sym.list add command -label "Create labels from highlight nets" \
          -command "xschem print_hilight_net 4" -accelerator Alt-J
  $topwin.menubar.sym.list add command -label "Create labels from highlight nets with 'i' prefix" \
          -command "xschem print_hilight_net 2" -accelerator Alt-Shift-J
  $topwin.menubar.sym.list add command -label "Create pins from highlight nets" \
          -command "xschem print_hilight_net 0" -accelerator Ctrl-J

  $topwin.menubar.sym add checkbutton \
     -selectcolor $selectcolor  \
     -label "Search all search-paths for schematic associated to symbol" -variable search_schematic
  $topwin.menubar.sym add checkbutton -label "Allow duplicated instance names (refdes)" \
      -selectcolor $selectcolor -variable disable_unique_names
  $topwin.menubar.sym add checkbutton -label "Renaming a pin renames its net labels" \
      -selectcolor $selectcolor -variable pin_rename_propagate
  $topwin.menubar.tools add command -label "Library Manager" -command "xschem library_manager"
  $topwin.menubar.tools add command -label "Net highlight styles..." -command {net_hilight_style_editor}
  ## issue 1619 -- the action log's REPLAY DOOR. The engine (replay_action_log) has
  ## shipped for ages and 29 round-trip suites drive it; this entry, the matching
  ## actions.csv row tools.replay_action_log and replay_action_log_dialog are the
  ## only things that ever let a USER reach it. Fenced by rows M1/M2/M3 of
  ## tests/headless/test_replay_door_1619.tcl (M1 matches this line's exact text).
  $topwin.menubar.tools add command -label "Replay action log..." -command {replay_action_log_dialog}
  $topwin.menubar.tools add command -label [annot_lbl_launch_ase] -command "ase::launch_for_current"
  $topwin.menubar.tools add command -label "Calculator" -command "calc::open"
  $topwin.menubar.tools add command -label "Results Display Window" -command "rdw::open"
  $topwin.menubar.tools add command -label "OP Analyzer" -command "opaw::key"
  # PLAN item 12: the schematic -> Signal Browser mirror of the viewer's
  # `Descend to here`. `${topwin}.drw` is the window the gesture happened in
  # (`{}` for the main window, so `.drw`) — the command switches context there
  # and verifies, rather than trusting whatever context happens to be current.
  # TWO-PANE item 17 (R10): the accelerator is now a real, REMAPPABLE binding —
  # `wave.show_in_signal_browser` in the C action registry (src/callback.c,
  # mirrored in src/keybindings.csv), not the cadence-only rc bind it used to
  # advertise. The KEY route deliberately passes no window; only this menu click
  # does, because only a menu click knows which window it happened in.
  $topwin.menubar.tools add command -label "Show in Signal Browser" \
     -accelerator Ctrl+Alt+V -command "ase::show_in_browser_for_current ${topwin}.drw"
  # issue 1764: the run key of an ASE-L design, as a menu entry. Action
  # `ase.netlist_and_run` (src/callback.c, src/keybindings.csv); the window is
  # passed for the reason given above.
  $topwin.menubar.tools add command -label "Netlist and Run (ASE-L)" \
     -accelerator Ctrl+Alt+Shift+R -command "ase::ui::run_for_current ${topwin}.drw"
  $topwin.menubar.tools add separator
  $topwin.menubar.tools add command -label "Insert text" -command "xschem place_text" -accelerator T
  $topwin.menubar.tools add command -label "Insert wire" -command "xschem wire" -accelerator W
  $topwin.menubar.tools add command -label "Insert snap wire" -command "xschem snap_wire" -accelerator Shift+W
  $topwin.menubar.tools add command -label "Insert line" -command "xschem line gui" -accelerator Shift+L
  $topwin.menubar.tools add command -label "Insert rect" -command "xschem rect" -accelerator R
  $topwin.menubar.tools add command -label "Insert polygon" -command "xschem polygon" -accelerator P
  $topwin.menubar.tools add command -label "Insert arc" -command "xschem arc" -accelerator Shift+C
  $topwin.menubar.tools add command -label "Insert circle" -command "xschem circle" -accelerator Ctrl+Shift+C
  $topwin.menubar.tools add command -label "Insert JPG/PNG/SVG image" -command "xschem add_image"
  $topwin.menubar.tools add command -label "Grab screen area" -command "xschem grabscreen" \
    -accelerator {Print Scrn}
  $topwin.menubar.tools add command -label "Search" -accelerator Ctrl+F -command  property_search
  $topwin.menubar.tools add command -label "Align to Grid" -accelerator Alt+U -command  "xschem align"
  $topwin.menubar.tools add command -label "Execute TCL command" -command  "tclcmd" -accelerator {=}
  $topwin.menubar.tools add command -label "Join/Trim wires" \
     -command "xschem trim_wires" -accelerator {&}
  $topwin.menubar.tools add command -label "Break wires at selected instance pins" \
     -command "xschem break_wires" -accelerator {!}
  $topwin.menubar.tools add command -label "Remove wires running through selected inst. pins" \
     -command "xschem break_wires 1" -accelerator {Ctrl-!}
  $topwin.menubar.tools add command -label "Break wires at mouse position" \
     -command "xschem wire_cut noalign" -accelerator {Super-Shift-Right Butt.}
  $topwin.menubar.tools add command -label "Break wires at mouse position, align cut point" \
     -command "xschem wire_cut" -accelerator {Alt-Right Butt.}
  $topwin.menubar.tools add command -label "Select all connected wires/labels/pins" \
     -accelerator {Shift-Right Butt.} \
     -command { xschem connected_nets}
  $topwin.menubar.tools add command -label "Select conn. wires, stop at junctions" \
     -accelerator {Ctrl-Righ Butt.} -command { xschem connected_nets 1 }

  $topwin.menubar.hilight add command \
   -label {Set schematic to compare and compare with} \
   -command "xschem compare_schematics; set compare_sch 1"
  $topwin.menubar.hilight add command \
   -label {Swap compare schematics} \
   -command "swap_compare_schematics"
  $topwin.menubar.hilight add checkbutton \
   -selectcolor $selectcolor -label {Compare schematics} \
   -command {
      xschem unselect_all
      xschem redraw } \
   -variable compare_sch
  $topwin.menubar.hilight add checkbutton -label "View only Probes" -variable only_probes \
         -selectcolor $selectcolor -accelerator {5} \
         -command { xschem only_probes }
  $topwin.menubar.hilight add command \
   -label {Highlight net-pin mismatches on sel. instances} \
   -command "xschem net_pin_mismatch" \
   -accelerator {Shift-X}
  $topwin.menubar.hilight add command -label {Highlight duplicate instance names} \
     -command "xschem check_unique_names 0"  -accelerator {#}
  $topwin.menubar.hilight add command -label {Rename duplicate instance names} \
     -command "xschem check_unique_names 1" -accelerator {Ctrl+#}
  $topwin.menubar.hilight add command -label {Select overlapped instances} \
     -command "xschem warning_overlapped_symbols 1; xschem redraw" -accelerator {}
  $topwin.menubar.hilight add command -label {Propagate Highlight selected net/pins} \
     -command "xschem hilight drill" -accelerator {Ctrl+Shift+K}
  $topwin.menubar.hilight add checkbutton \
     -selectcolor $selectcolor -label "Increment Hilight Color" -variable incr_hilight
  $topwin.menubar.hilight add command -label {Highlight selected net/pins} \
     -command "xschem hilight" -accelerator K
  $topwin.menubar.hilight add command -label {Send selected net/pins to Viewer} \
     -command "xschem send_to_viewer" -accelerator Alt+G
  $topwin.menubar.hilight add command -label {Select hilight nets / pins} \
     -command "xschem select_hilight_net" \
     -accelerator Alt+K
  $topwin.menubar.hilight add command -label {Un-highlight all net/pins} \
     -command "xschem unhilight_all" -accelerator Shift+K
  $topwin.menubar.hilight add command -label {Un-highlight selected net/pins} \
     -command "xschem unhilight" -accelerator Ctrl+K
  # 20160413
  $topwin.menubar.hilight add command -label {Show labels on unconnected instance pins} \
      -command "xschem show_unconnected_pins"
  $topwin.menubar.hilight add checkbutton \
     -selectcolor $selectcolor -label {Auto-highlight net/pins} -variable auto_hilight
  $topwin.menubar.hilight add checkbutton -label {Enable highlight connected instances} \
    -selectcolor $selectcolor -variable en_hilight_conn_inst

  $topwin.menubar.simulation add command -label "Set netlist Dir" \
    -command {
          set local_netlist_dir 0
          set_netlist_dir 1
    }
  $topwin.menubar.simulation add command -label "Set top level netlist name" \
    -command {
          input_line {Set netlist file name} {xschem set netlist_name} [xschem get netlist_name] 40
    }
  $topwin.menubar.simulation add command -label "Set netlist / graph / annotation precision" \
       -command {
         ## ISSUE 1602. This used to pass input_line the literal command
         ## `set ev_precision`, so whatever was typed became the precision and
         ## broke every number the tree formats afterwards. set_ev_precision
         ## refuses a value `format %.Ng` and dtoa_eng cannot use, and says so;
         ## see its comment wall above proc to_eng for the measured bounds and
         ## for why the rule is not inside input_line.
         ## ⚠ IT IS CALLED ON input_line'S RETURN VALUE, NOT AS ITS $cmd.
         ## input_line holds a `grab set .dialog` across the OK callback, so an
         ## alert_ raised from inside that callback maps a toplevel nobody can
         ## click or dismiss -- a deadlock, not a message. On the return value
         ## the grab is already gone. Cancel and Escape return the empty string
         ## and set_ev_precision treats that as a silent no-op.
         set_ev_precision [input_line "Enter precision (int 1-71):" {} $ev_precision]
       }
  $topwin.menubar.simulation add checkbutton -label "Show netlist after netlist command" \
     -selectcolor $selectcolor -variable netlist_show -accelerator {Shift+A}
  $topwin.menubar.simulation add checkbutton -label "Keep symbols when traversing hierarchy" \
     -selectcolor $selectcolor -variable keep_symbols
  $topwin.menubar.simulation add radiobutton -indicatoron 1 -label "Use netlist directory" \
    -background grey60 -variable local_netlist_dir -value 0 \
    -selectcolor $selectcolor -command {set_netlist_dir 1 }
  $topwin.menubar.simulation add radiobutton -indicatoron 1 -label "Use 'simulation' dir in schematic dir" \
    -background grey60 -variable local_netlist_dir -value 1 \
    -selectcolor $selectcolor -command {set_netlist_dir 1 }
  $topwin.menubar.simulation add radiobutton -indicatoron 1 -label "Use 'simulation/\[schname\]' dir in schematic dir" \
    -background grey60 -variable local_netlist_dir -value 2 \
    -selectcolor $selectcolor -command {set_netlist_dir 1 }
  $topwin.menubar.simulation add command -label {Configure simulators and tools} -command {simconf}
  if {$OS == {Windows}} {
    $topwin.menubar.simulation add command -label {List running sub-processes} -state disabled
  } else {
    $topwin.menubar.simulation add command -label {List running sub-processes} -command {
      list_running_cmds
    }
  }
  # SAY SO WHEN THERE IS NOTHING TO SHOW. Both bodies used to be a bare
  # `if {[info exists execute(...,last)]} {viewdata ...}` with no else arm, so
  # in a fresh session the entry did nothing at all -- no window, no message, no
  # status line, indistinguishable from a broken menu.
  #
  # The condition also tests for emptiness, which is a second state and not
  # defensiveness: execute_fileevent (above) sets execute(error,last) to the
  # pipe-close error string, and that is the EMPTY STRING after a clean run, so
  # the slot EXISTS. `viewdata` maps its toplevel unconditionally, so the old
  # condition opened a BLANK window there rather than saying there were no
  # errors -- the common case for anyone who simulates successfully.
  #
  # ⚠⚠ `::xschem::notify` AND NOT `alert_`, AND THE FIRST CUT OF THIS FIX GOT IT
  # WRONG IN A WAY THAT WAS WORSE THAN THE SILENCE IT REPLACED. `alert_` builds a
  # FIXED `.alert` toplevel and blocks in `tkwait window .alert` with its
  # `grab set` COMMENTED OUT, so the menubar stays live while the box is up.
  # These two entries are ADJACENT and both about the last job, so clicking one
  # and then the other -- or the same one twice -- re-enters `alert_`, and the
  # second `toplevel .alert` throws `window name "alert" already exists in
  # parent` out of a menu `-command`: the user gets Tk's background-error dialog
  # instead of a message. That hazard is already ruled on twice in this tree,
  # at R505g above `waves_gate_blocked` (which never creates a second box) and
  # in `src/ciw.tcl`, whose own comment names `alert_` as THE WRONG PRECEDENT
  # for a repeated notice and says why: a modal would stall a run and the second
  # notice would raise.
  #
  # `::xschem::notify` is the house channel for exactly this -- four sinks, a
  # reusable NON-BLOCKING popup that appends and raises, and a recorded sink
  # account -- and it resolves at call time against a signature-compatible
  # degraded wrapper further down this file, so the name is always there.
  # `catch` because a notice may not break the entry it is reporting on, which
  # is the idiom every other caller here uses.
  #
  # The condition tests emptiness as well as existence, which is a second state
  # and not defensiveness: `execute_fileevent` above sets `execute(error,last)`
  # to the pipe-close error string, and that is the EMPTY STRING after a clean
  # run, so the slot EXISTS. `viewdata` maps its toplevel unconditionally, so the
  # old condition opened a BLANK window there rather than saying there were no
  # errors -- the common case for anyone whose simulation worked.
  $topwin.menubar.simulation add command -label {View last job data} -command {
    if { [info exists execute(data,last)] && $execute(data,last) ne {} } {
      viewdata $execute(data,last)
    } else {
      catch {
        ::xschem::notify {No last job data: no job has run yet, or the last one wrote none.}
      }
    }
  }
  $topwin.menubar.simulation add command -label {View last job errors} -command {
    if { [info exists execute(error,last)] && $execute(error,last) ne {} } {
      viewdata $execute(error,last)
    } else {
      catch {
        ::xschem::notify {No last job errors: no job has run yet, or the last one reported none.}
      }
    }
  }
  $topwin.menubar.simulation add command -label {Utile Stimuli Editor (GUI)} -command {
     inutile [xschem get current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]
  }
  $topwin.menubar.simulation add command -label {Utile Stimuli Translate} -command {
     inutile_translate  [xschem get current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]
  }
  $topwin.menubar.simulation add command -label {Shell [simulation path]} -command {
     if { [set_netlist_dir 0] ne "" } {
        get_shell $netlist_dir
     }
   }
  $topwin.menubar.simulation add command -label {Edit Netlist} \
     -command {edit_netlist [xschem get netlist_name fallback]}
  $topwin.menubar.simulation add command -label {Send highlighted nets to viewer} \
    -command {xschem create_plot_cmd} -accelerator Ctrl+Shift+X
  $topwin.menubar.simulation add command -label {Changelog from current hierarchy} -command {
    viewdata [list_hierarchy]
  }
  $topwin.menubar.simulation add separator


  $topwin.menubar.simulation add cascade -label [annot_lbl_graphs] -menu $topwin.menubar.simulation.graph
  menu $topwin.menubar.simulation.graph -tearoff 0 -takefocus 0
  $topwin.menubar.simulation.graph add checkbutton -label {Auto highlight plotted nets} \
   -selectcolor $selectcolor  -variable auto_hilight_graph_nodes
  $topwin.menubar.simulation.graph add command -label {Add waveform graph} -command {xschem add_graph}
  $topwin.menubar.simulation.graph add command -label {Add waveform reload launcher} -command {
      xschem place_symbol [find_file_first launcher.sym] "name=h5\ndescr=\"load waves\"
tclcommand=\"xschem raw_read \$netlist_dir/[file tail [file rootname [xschem get current_name]]].raw tran\"
"
  }
  $topwin.menubar.simulation.graph add command -label [annot_lbl_annotate_op] \
    -command {
     # --- ISSUE 0683, THE USER'S RULING OF 2026-08-25 -------------------------
     #   "Refuse without a bound session. Both stock items check for a live bound
     #    session and refuse with a clear message naming the ASE-L path if there
     #    is none."
     # The trade was stated in the question and accepted: stock xschem with no
     # ASE-L can no longer annotate at all. Two alternatives were explicitly
     # rejected -- making this entry a TOGGLE (a second working annotation control
     # outside ASE-L, a partial retreat from issue 0682's ruling) and DELETING it
     # (the refusal is more useful than a missing menu, because it says where the
     # function went). So the entry stays enabled and the guard is a WRAP.
     #
     # ⚠ IT IS THE FIRST STATEMENT OF THE BODY, AND THAT IS FUNCTIONAL. The raw
     # chooser called just below pops a MODAL tk_getOpenFile (~:14518) and
     # rewrites the global `netlist_dir` merely by being read; a refused user must
     # not be made to answer a file dialog first (issue 0683 section 7). The test
     # that pins the ORDER reads this script's own text, so no name of a later
     # statement may appear in this comment.
     #
     # ⚠ A WRAP, NOT AN EARLY `return`. This script is evaluated at global level
     # by Tk, where a TCL_RETURN out of a -command is not a documented no-op; and
     # the wrap is what keeps the mask-writer count in this file at 2, which four
     # committed rows pin (test_op_annot N22/N22b, test_annot_show_menu B6/B10).
     #
     # The guard speaks the refusal itself -- see ase::annot_no_binding_notice in
     # src/ase.tcl for why that message is a new proc rather than a second
     # spelling of ase::no_session_notice.
     if {[ase::annot_binding_ok [annot_menu_path_graphs_op]]} {
         set tctx::retval [select_raw [xschem get topwindow]]
         set show_hidden_texts 1
         # doc/claude/specs/op_annotation.md step S8, decision D8. S7 put `hide=op`
         # and `hide=opvolt` texts behind xctx->annot_show and made them ignore
         # show_hidden_texts entirely (its decision D3), so this item used to
         # produce a loaded raw and a STILL-DARK annotator -- measured, the
         # carrier's bbox never grew.
         # MASK 3, NOT 1, SINCE ISSUE 0614. D8 deferred the third bit to "the moment
         # bit1 gets producers"; 0614 is that moment -- bit1 now gates every node
         # voltage and branch current XSCHEM's native OP back-annotation paints. An
         # "Op Annotate" that loaded the raw and then hid the voltages it had just
         # resolved would be a worse first run than the dark annotator this line was
         # written to fix.
         # ⚠ NOT A HARD SET SINCE ISSUE 1246 (item A3, 2026-09-02). It used to write a
         # bare 3, which silently cleared bit 3 -- the schematic-parameter declutter
         # (ruling D-8) -- so this menu item and the Ctrl-Alt-6 chord disagreed about
         # whether the parameters were hidden, and the disagreement was invisible
         # until item A3 made the bit hide text. The merge is src/ase_window.tcl's
         # shipped bit-wise idiom: `| 3` arms operating point + node voltages (this
         # item is still a one-click "annotate this cell", not one of the additive
         # chords), `& ~4` drops the HELD TRANSIENT SNAPSHOT of issue 0868 because a
         # fresh operating point is not the sample the held sentence was minted about
         # (ruling D5-1), and bit 3 is left exactly as the user set it.
         # ⚠ `xschem get annot_show`, NEVER `$::annot_show`: the mask is PER-CONTEXT
         # and the Tcl mirror belongs to whichever context wrote it last (row N22c of
         # tests/headless/test_op_annot.tcl pins that trap).
         # The cadence profile's 6 / Ctrl-6 / Alt-6 (utils/annot_mode.tcl) and ASE-L's
         # Results > Annotate pair (issue 0682, src/ase_window.tcl) are the other
         # writers of this mask.
         xschem set annot_show [expr {([xschem get annot_show] | 3) & ~4}]
         if {$tctx::retval ne {}} {
           xschem annotate_op $tctx::retval
         } else {
           xschem annotate_op
         }
         # Bboxes change when hidden texts appear: the `Show hidden texts`
         # checkbutton's own pair, and annot_show_sync_cache() rides inside the
         # first of them (scheduler.c), so no extra sync call is needed. Both
         # live in annot_declutter_say, which runs them and then -- ONLY when the
         # declutter rung really took text off this sheet -- says so on the held
         # status line, in the same words the cadence chords use (issues 1256,
         # 1257). It is silent in stock xschem and silent when nothing was
         # hidden; it writes no mask and moves no guard.
         annot_declutter_say
     }
    }
  # doc/claude/specs/op_annotation.md §4.4 — the PDK-neutral OP-parameter
  # carrier. Every moving part lives in the proc called below (src/op_annot.tcl)
  # so a headless test can drive it; this cascade is built under
  # `if {[info exists has_x]}` and --nogui never enters it.
  $topwin.menubar.simulation.graph add command -label {Add device OP annotator} \
    -command {op_annot::place_annotator}
  # doc/claude/specs/op_annotation.md step S3. The other half of the feature:
  # nothing puts the device vectors INTO the raw, so on an ordinary bench run
  # every `params` row of the annotator above renders blank (issue 0617 is the
  # user-visible report: six blank rows after a real ASE run). This item walks
  # the hierarchy below the current cell and writes one `.save` card per
  # descriptor parameter per NETLISTED device, with `.save all` first (rule R2 —
  # any explicit save cancels the implicit save-everything, so without it every
  # node voltage disappears from the raw). `.include` the file from your
  # testbench.
  #
  # Modelled on IHP's `Create FET and BIP .save file` (ihp-sg13g2/
  # sg13g2_procs.tcl:602-606), generalized off that PDK: the walk is
  # descriptor-driven and the device filter is asked of the netlister rather
  # than mirrored from it.
  #
  # ⚠ IT RUNS A NETLIST, so it can refuse (a pending placement or paste — the
  # netlister tears those down, issue 0263; or unsaved edits with autosave off,
  # issue 0626) and it can raise (a broken oracle). Both must reach the user as
  # text, not as a silent no-op: an empty .save file would kill the very
  # simulation it was generated for. Everything that can go wrong lives in
  # op_annot::write_save_file (src/op_annot.tcl) where
  # tests/headless/test_op_annot.tcl row W26 drives it; what stays here is a
  # label, a call and the one thing only this layer can do — show the message.
  $topwin.menubar.simulation.graph add command -label {Create device OP .save file} \
    -command {
       if {[catch {op_annot::write_save_file} tctx::retval]} {
         catch {ciw_echo "Create device OP .save file: $tctx::retval" error}
         alert_ "$tctx::retval"
       } elseif {$tctx::retval eq {}} {
         alert_ "No operating-point save cards: no device below this cell has an\
 op_annot descriptor, or none of them is in the netlist. Nothing written."
       }
    }
  $topwin.menubar.simulation.graph add checkbutton -label "Live annotate probes with 'b' cursor" \
     -selectcolor $selectcolor -variable live_cursor2_backannotate
  $topwin.menubar.simulation.graph add checkbutton -label "Hide graphs if no spice data loaded" \
     -selectcolor $selectcolor -variable hide_empty_graphs -command {xschem redraw}


  $topwin.menubar.simulation add cascade -label "LVS" -menu $topwin.menubar.simulation.lvs
  menu $topwin.menubar.simulation.lvs -tearoff 0 -takefocus 0
  $topwin.menubar.simulation.lvs add checkbutton -label "LVS netlist + Top level is a .subckt" \
  -selectcolor $selectcolor -variable lvs_netlist
  $topwin.menubar.simulation.lvs add checkbutton -label "Upper case .SUBCKT and .ENDS" \
  -selectcolor $selectcolor -variable uppercase_subckt
  $topwin.menubar.simulation.lvs add checkbutton -label "Top level is a .subckt" \
  -selectcolor $selectcolor -variable top_is_subckt

  $topwin.menubar.simulation.lvs add checkbutton -label "Set 'lvs_ignore' variable" \
         -selectcolor $selectcolor \
         -variable lvs_ignore -command {xschem rebuild_connectivity; xschem unhilight_all}
  $topwin.menubar.simulation.lvs add checkbutton -label "Use 'spiceprefix' attribute" -variable spiceprefix \
         -selectcolor $selectcolor -command {xschem redraw}


  # used to check status of Simulate button later. This variable is constant, never changed
  frame $topwin.drw -background {} -takefocus 1 -width $canvas_width -height $canvas_height

  if { $topwin == {} } {set rootwin .} else { set rootwin $topwin}
  wm  title $rootwin "xschem - "
  wm iconname $rootwin "xschem - "
  $rootwin configure  -background {}
  # Issue 1720: a separate window's close button names ITS window, with the tabbed interface on too
  # (Ctrl-N under the Cadence-style profile, a detached tab, a waveform viewer). It used to run
  # `xschem exit closewindow` there, which closes the CURRENT context -- and the current context
  # follows the pointer onto a canvas, so from the main window's canvas straight to this window's
  # title bar it was the main window's schematic that was asked about and dropped (this window's
  # was moved into the main window), or xschem itself that quit when nothing could be moved in.
  # destroy_window() (xinit.c) asks about the window it is given. Band T of
  # tests/headless/test_close_other_window_1720.tcl.
  if { $rootwin ne {.} } {
    wm protocol $rootwin WM_DELETE_WINDOW "xschem new_schematic destroy $topwin.drw {}"
  } elseif {$tabbed_interface} {
    wm protocol $rootwin WM_DELETE_WINDOW main_window_close ;# issue 1720: see main_window_close
  } else {
    wm protocol $rootwin WM_DELETE_WINDOW {
       set old  [xschem get current_win_path]
       save_ctx $old
       restore_ctx .drw
       housekeeping_ctx
       xschem new_schematic switch .drw
       xschem exit closewindow
       # did not exit ... switch back
       restore_ctx $old
       housekeeping_ctx
       xschem new_schematic switch $old
    }
  }
  # Issue 1720: a menu of a separate window acts on THAT window. `File > Close schematic` is
  # `xschem exit`, which closes the CURRENT context, and nothing made this window current when one
  # of its menus was used: from the main window's canvas straight to this window's menu bar it was
  # the main window's sheet that was dropped, unasked, and this window's that was moved into it.
  # So posting one of this window's menus makes its context current first, as an Enter on its
  # canvas does (a busy context refuses the switch, as ever). A menu that already has a
  # -postcommand keeps it, run after the switch: it reads the context too. Band M of
  # tests/headless/test_close_other_window_1720.tcl.
  # The main window's menus are the mirror (the user's ruling of 2026-11-28): they make the context
  # the main window shows current, which with tabs is the tab in front -- see main_window_current.
  # Band P of the same suite. Both go through menu_window_current, which leaves the context where
  # it is while a copy is being placed.
  if { $rootwin ne {.} } {
    foreach m [winfo children $topwin.menubar] {
      if {[winfo class $m] ne {Menu}} continue
      $m configure -postcommand "[list menu_window_current $topwin.drw]\n[$m cget -postcommand]"
    }
  } else {
    foreach m [winfo children $topwin.menubar] {
      if {[winfo class $m] ne {Menu}} continue
      $m configure -postcommand "menu_window_current\n[$m cget -postcommand]"
    }
  }

  frame $topwin.statusbar   -takefocus 0
  label $topwin.statusbar.1 -text "STATUS BAR 1" -width 1 -anchor w
  label $topwin.statusbar.2 -text "SNAP:"
  entry $topwin.statusbar.3 -width 7 -foreground black -takefocus 0
  balloon  $topwin.statusbar.2 "Mouse coordinates are snapped\nat multiples of this number"
  entry_replace_selection $topwin.statusbar.3
  label $topwin.statusbar.4 -text "GRID:"
  entry $topwin.statusbar.5 -width 7 -foreground black -takefocus 0
  balloon  $topwin.statusbar.4 "Grid points are shown \nat multiples of this number"
  entry_replace_selection $topwin.statusbar.5
  label $topwin.statusbar.6 -text "MODE:"
  label $topwin.statusbar.7 -width 7  ;# netlisting mode
  balloon $topwin.statusbar.6 {This is the current netlisting mode}
  balloon $topwin.statusbar.7 {This is the current netlisting mode}
  label $topwin.statusbar.11 -text {Stretch:}
  label $topwin.statusbar.12 -fg red -text {} ;# xschem is ready or busy doing something

  label $topwin.statusbar.10 -activebackground green -text {} ;# DRAW WIRE or DRAW LINE or ...
  label $topwin.statusbar.9 -textvariable enable_stretch
  label $topwin.statusbar.8 -activebackground red -text {} ;# Caps lock, Num lock status
  add_toolbuttons $topwin
}

proc set_initial_dirs {} {
  global INITIALLOADDIR INITIALINSTDIR INITIALPROPDIR pathlist
  foreach i $pathlist  {
    if { [file exists $i] } {
      if {![info exists INITIALLOADDIR]} {set INITIALLOADDIR $i}
      if {![info exists INITIALINSTDIR]} {set INITIALINSTDIR $i}
      if {![info exists INITIALPROPDIR]} {set INITIALPROPDIR $i}
      break
    }
  }
  if {![info exists INITIALLOADDIR]} {set INITIALLOADDIR {}}
  if {![info exists INITIALINSTDIR]} {set INITIALINSTDIR {}}
  if {![info exists INITIALPROPDIR]} {set INITIALPROPDIR {}}
}

# called whenever XSCHEM_LUBRARY_PATH changes (see trace command at end)
proc trace_set_vars {varname idxname op} {
  # puts trace_set_vars
  if {$varname eq {XSCHEM_LIBRARY_PATH} } {
    # puts stderr "executing set_paths after XSCHEM_LIBRARY_PATH change"
    # puts stderr "   $::XSCHEM_LIBRARY_PATH"
    uplevel #0 set_paths
  } elseif {$varname eq {new_file_browser_ext}} {
    uplevel #0 {
      if {![info exists file_chooser(old_new_file_browser_ext)] ||
           $file_chooser(old_new_file_browser_ext) ne $new_file_browser_ext} {
        set file_chooser(old_new_file_browser_ext) $new_file_browser_ext
        if {[winfo exists .ins]} {
          .ins.top4.reset invoke
        }
      }
    }
  } elseif {$varname eq {new_file_browser_depth}} {
    uplevel #0 {
      if {![info exists file_chooser(old_new_file_browser_depth)] ||
           $file_chooser(old_new_file_browser_depth) ne $new_file_browser_depth} {
        set file_chooser(old_new_file_browser_depth) $new_file_browser_depth
        if {[winfo exists .ins]} {
          .ins.top4.reset invoke
        }
      }
    }
  } elseif {$varname eq {file_chooser} && $idxname eq {dirs}} {
    uplevel #0 {
      if {![info exists file_chooser(old_dirs)] ||
           $file_chooser(old_dirs) ne $file_chooser(dirs)} {
        set file_chooser(old_dirs) $file_chooser(dirs)
        if {[winfo exists .ins]} {
          .ins.top4.reset invoke
        }
      }
    }
  }
}

proc cleanup_paths {paths} {
  global env
  set path_l {}
  foreach i $paths {
    regsub {^~$} $i ${env(HOME)} i
    regsub {^~/} $i ${env(HOME)}/ i
    regsub -all {/+} $i {/} i
    if {![string compare $i .]} {
      # ...
    } elseif { [regexp {^#} $i] } {
      continue
    } elseif { [regexp {\.\.\/} $i] } {
      set i [file normalize $i]
    }
    if { [file exists $i] } {
      lappend path_l $i
    }
  }
  return $path_l
}

proc set_paths {} {
  global XSCHEM_LIBRARY_PATH pathlist OS add_all_windows_drives
  # puts stderr "caching search paths"
  if { [info exists XSCHEM_LIBRARY_PATH] } {
    if {$OS == "Windows"} {
      set path_l_orig [split $XSCHEM_LIBRARY_PATH \;]
      if {$add_all_windows_drives} {
        set win_vol [file volumes]
        foreach disk $win_vol {
          lappend path_l_orig $disk
        }
      }
    } else {
      set path_l_orig [split $XSCHEM_LIBRARY_PATH :]
    }
    set pathlist [cleanup_paths $path_l_orig]
  }
  if {$pathlist eq {}} { set pathlist [pwd] }

  set_initial_dirs

  c_toolbar::clear
  load_recent_file
}

proc print_help_and_exit {} {
  global XSCHEM_SHAREDIR
  if { [xschem get help ]} {
    set fd [open "${XSCHEM_SHAREDIR}/xschem.help" r]
    set helpfile [read $fd]
    puts $helpfile
    close $fd
  }
}

proc set_missing_colors_to_black {} {
  global enable_layer cadlayers svg_colors ps_colors light_colors dark_colors
  ## pad missing colors with black
  for {set i 0} { $i<$cadlayers } { incr i} {
    set_ne enable_layer($i) 1
    foreach j { svg_colors ps_colors light_colors dark_colors } {
      if { ![string compare [lindex [set $j] $i] {} ] } {
        if { ![string compare $j {ps_colors} ] || ![string compare $j {svg_colors} ]} {
          lappend $j {0x000000}
        } else {
          lappend $j {#000000}
        }
      }
    }
  }
  foreach i {svg_colors ps_colors light_colors dark_colors} {
    if { [llength [set $i]] > $cadlayers} {
       set $i [lrange [set $i] 0 [expr {$cadlayers -1}]]
    }
  }
}

proc create_layers_menu { {topwin {} } } {
  global dark_colorscheme
  if { $dark_colorscheme == 1 } { set txt_color black} else { set txt_color white}
  set j 0
  foreach i $tctx::colors {
    ## 20121121
    if {  $j == [xschem get pinlayer] } {
      set laylab [format %2d $j]-PIN
      set layfg $txt_color
    } elseif { $j == [xschem get wirelayer] } {
      set laylab [format %2d $j]-WIRE
      set layfg $txt_color
    } elseif { $j == [xschem get textlayer] } { ;# 20161206
      set laylab [format %2d $j]-TEXT
      set layfg $txt_color
    } elseif { $j == [xschem get backlayer] } { ;# 20161206
      set laylab [format %2d $j]-BG
      if { $dark_colorscheme == 1 } {
        set layfg white
      } else {
        set layfg black
      }
    } elseif { $j == [xschem get gridlayer] } { ;# 20161206
      set laylab [format %2d $j]-GRID
      set layfg $txt_color
    } else {
      set laylab "[format %2d $j]        "
      set layfg $txt_color
    }
    $topwin.menubar.layers add command -label $laylab  -activeforeground $layfg \
       -foreground $layfg -background $i -activebackground $i \
       -command "xschem set rectcolor $j; reconfigure_layers_button $topwin"
    if { [expr {$j%10}] == 0 } { $topwin.menubar.layers entryconfigure $j -columnbreak 1 }
    incr j
  }
}

proc set_replace_key_binding { {win_path {.drw}}} {
  global replace_key
  if {[array exists replace_key]} {
    foreach i [array names replace_key] {
      key_binding "$i" "$replace_key($i)" $win_path
    }
  }
}

proc source_user_tcl_files {} {
  set subst_tcl_files [uplevel #0 {subst $tcl_files}]
  foreach i $subst_tcl_files {
    if {[catch "uplevel #0 {[list source $i]}" retval]} {
      puts $retval
    }
  }
}

# Replay an action log IN-SESSION without re-logging its lines (issue 0071
# Refactor A step 2, the audit's replay re-entrancy hazard, §3.2). This is the
# ONE seam an in-session replay enters. Sourcing a recorded log while the log is
# still OPEN would re-enter the self-logging cores (undo/copy/flip/set cadsnap/
# ...) and DOUBLE every re-executable verb. Wrap the source in the re-entrant
# suppress scope so lines re-EXECUTE (the effect applies) but do NOT re-LOG. The
# scope is a DEPTH COUNTER, so a replayed line that is itself a composite op
# (which push/pops again) stays suppressed throughout. Balanced via catch so a
# mid-file error still pops. (A cross-process replay into a --nolog session --
# what tests/headless/test_action_replay.sh does -- is already safe because
# actionlog_fp is NULL there; this seam is what makes an IN-session replay safe.)
proc replay_action_log {file} {
  xschem log_action -suppress push
  set rc [catch {uplevel #0 [list source $file]} res]
  xschem log_action -suppress pop
  if {$rc} { return -code error $res }
  return $res
}

# ---- the REPLAY DOOR (issue 1619) ------------------------------------------
# The seam above has been the engine's in-session replay path since the suppress
# counter landed, and 29 round-trip suites drive it -- but until issue 1619 NOTHING
# reached it except typing the proc name into the CIW: no actions.csv row, no menu
# entry, no keybinding, no chooser. So "macros and script creation from log files"
# (wish_list.txt old-list item 3) was at zero for want of a door, not an engine.
# The door is: actions.csv row `tools.replay_action_log` and the Tools-menu entry
# -> replay_action_log_dialog -> replay_action_log_run -> the seam above.
# Spec: doc/claude/specs/action_logging.md section 3b.
#
# SPLIT IN TWO for the reason every file-chooser entry in this tree is split in
# two: `tk_getOpenFile` GRABS the display and waits for a human, so no headless
# run and no Xvfb run can press OK in it (ase::ui::simdlg_browse and
# wviewer::rawbar_browse declare the same limit in as many words). Everything
# except the chooser lives in replay_action_log_run, which the fence drives
# directly -- bands R* and L* of tests/headless/test_replay_door_1619.tcl.

# Replay the action log at $path into the CURRENT session. Returns 1 on a clean
# replay, 0 otherwise. Never raises: a caller that is a menu entry has nowhere to
# put an error.
#
# WHY IT CATCHES. The seam RE-RAISES, and a log file is executable Tcl, so a
# syntax or runtime error in the file arrives as a Tcl error. Uncaught from a menu
# callback that reaches Tk's bgerror and pops a stack trace at a user who merely
# picked a file. So the outcome is reported on the CIW -- the action log's own
# feedback channel ([[ciw-feedback-channels]]: ciw_echo, NOT puts/the statusbar)
# -- and returned as 0/1 for the scripted callers.
#
# NO tk_messageBox, DELIBERATELY. A modal box here would make the door's own
# failure paths undrivable on every arm that has a display (the same modal-vwait
# stall that hangs a headless probe), so the failure would become the one thing
# no suite could measure. Known limit of that choice: closing the CIW only
# WITHDRAWS `.ciw` (its WM_DELETE_WINDOW handler in src/ciw.tcl), so its pane
# survives and ciw_echo still writes the outcome into it -- but an interactive
# user who has closed the CIW sees nothing but the effect until they raise it
# again; only a CIW that was never created loses the line. `Raise CIW window`
# is two entries away on the same menu.
#
# WHAT IT CANNOT PROMISE, and says so in its own message: `source` evaluates
# commands ONE AT A TIME, so a log that fails on line 7 has ALREADY applied lines
# 1-6. There is no rollback, and there cannot be a cheap one -- each logged verb
# pushes its OWN undo slot, so a replay is N undo units rather than one, and
# merging them needs a C-side undo barrier that issue 1619 does not ship (row R2
# of the fence pins the N so a future barrier shows up as that row moving).
proc replay_action_log_run {path} {
  if {$path eq {}} { return 0 }                   ;# chooser cancelled -- not a failure
  if {[file isdirectory $path] || ![file readable $path]} {
    catch { ciw_echo "# replay: cannot read action log {$path}" }
    return 0
  }
  if {[catch {replay_action_log $path} res]} {
    catch { ciw_echo "# replay STOPPED in {$path}: $res" }
    catch { ciw_echo "# (lines before the failing one have already been applied; undo is per line)" }
    return 0
  }
  catch { ciw_echo "# replayed action log {$path}" }
  return 1
}

# The Tools-menu / command-palette entry: pick an action log, then replay it.
# Chooser only -- see replay_action_log_run for everything that is testable.
# INITIALLOGDIR follows the house pattern for a per-dialog sticky initial
# directory: seeded from the session's own open log (so the obvious first answer
# is the log this session is writing), then remembered across opens.
proc replay_action_log_dialog {} {
  global INITIALLOGDIR
  if {![info exists INITIALLOGDIR] || ![file isdirectory $INITIALLOGDIR]} {
    set INITIALLOGDIR {}
    catch {
      set lf [xschem get actionlog_filename]
      if {$lf ne {}} { set INITIALLOGDIR [file dirname $lf] }
    }
    if {$INITIALLOGDIR eq {} || ![file isdirectory $INITIALLOGDIR]} { set INITIALLOGDIR [pwd] }
  }
  set path {}
  catch { set path [tk_getOpenFile -initialdir $INITIALLOGDIR \
                      -title {Replay action log} \
                      -filetypes {{{Action logs} {.log}} {{All files} *}}] }
  if {$path eq {}} { return 0 }
  set INITIALLOGDIR [file dirname $path]
  return [replay_action_log_run $path]
}

proc eval_user_startup_commands {} {
  global user_startup_commands
  if {[info exists user_startup_commands]} {
    if {[catch {uplevel #0 $user_startup_commands} res]} {
      puts "executing $user_startup_commands:\n\n$res"
    }
  }
}

proc eval_postinit_commands {} {
  global postinit_commands
  if {[info exists postinit_commands]} {
    if {[catch {uplevel #0 $postinit_commands} res]} {
      puts "executing $postinit_commands:\n\n$res"
    }
  }
}

proc eval_netlist_postprocess {} {
  global netlist_postprocess
  if {[info exists netlist_postprocess]} {
    if {[catch {uplevel #0 $netlist_postprocess} res]} {
      puts "executing $netlist_postprocess:\n\n$res"
    }
  }
}

proc eval_load_file_postprocess {} {
  global load_file_postprocess
  if {[info exists load_file_postprocess]} {
    if {[catch {uplevel #0 $load_file_postprocess} res]} {
      puts "executing $load_file_postprocess:\n\n$res"
    }
  }
}

proc setup_tcp_xschem { {port_number {}} } {
  global xschem_listen_port xschem_server_getdata

  # if a server socket was already set close it.
  if {[info exists xschem_server_getdata(server)]} { close $xschem_server_getdata(server) }
  if {$port_number ne {}} { set xschem_listen_port $port_number}
  if { [info exists xschem_listen_port] && ($xschem_listen_port ne {}) } {
    if {[catch {socket -server xschem_server $xschem_listen_port} err]} {
      puts "setup_tcp_xschem: problems finding a free TCP port"
      puts $err
      return 0
    } else {
      set chan $err
      set xschem_server_getdata(server) $chan
      # this piece of code deals with automatic port number selection (port_number argument set to 0)
      # tcl will automatically choose a free tcp port.
      set assigned_port [lindex [fconfigure $chan -sockname] end]
      set xschem_listen_port $assigned_port
      return $assigned_port
    }
  }
  return 0
}

proc setup_tcp_bespice {} {
  global bespice_listen_port bespice_server_getdata
  if { [info exists bespice_listen_port] && ($bespice_listen_port ne {}) } {
    # We will attempt to open port $bespice_listen_port ... $bespice_listen_port + 1000 this should succeed ...
    # We need to make this attempt as several instances of xschem / bespice might be running.
    # Each of these instances needs it's own server listening on a dedicated port.
    # The variable $bespice_listen_port is passed to bespice wave when the application is started
    # in the function "set_sim_defaults()".

    # if $bespice_listen_port is set to 0 TCL will automatically find a free port
    if {[catch {socket -server bespice_server $bespice_listen_port} err]} {
      # failed
      puts "setup_tcp_bespice: problems finding a free TCP port"
      puts $err
      return 0
    } else {
      # succeded => set $bespice_listen_port and socket connection for communication
      set chan $err
      set bespice_server_getdata(server) $chan
      set assigned_port [lindex [fconfigure $chan -sockname] end]
      set bespice_listen_port $assigned_port
      puts stderr "setup_tcp_bespice: success : listening to TCP port: $bespice_listen_port"
      return 1
    }
    puts "setup_tcp_bespice: problems listening to TCP port: $bespice_listen_port ... $last_port"
    puts $err
    return 0
  }
  # bespice_listen_port not defined, nothing to do
  # puts "setup_tcp_bespice: the functionallity was not set up as the variable \$bespice_listen_port"
  # puts "hasn't been defined in your xschemrc file."
  return 1
}

## this proc must be called for any created entry widgets
proc entry_replace_selection {w} {
  global text_replace_selection OS
  if {$text_replace_selection && $OS != "Windows"} {
    bind $w <<Paste>> {if {[%W selection present]} {%W delete sel.first sel.last}}
  }
}

###
###   MAIN PROGRAM
###

# This variable is set in xinit.c
# set running_in_src_dir 0
# if {[file exists ./systemlib] && [file exists ./xschem.tcl] && [file exists ./xschem]} {
#   set running_in_src_dir 1
# }

# tk_focusFollowsMouse

set_ne dark_colorscheme 1
set_ne dark_gui_colorscheme 0
if { [info exists has_x]} {

  # set or get scaling factor
  if { [info exists tk_scaling] } {
    # set scaling
    tk scaling $tk_scaling ;# useful for 4k displays (set bigger widgets)
  } else {
    # get scaling
    set tk_scaling [tk scaling]
  }

  if { $dark_gui_colorscheme == 0 } { ;# normal GUI
    option add *foreground black startupFile
    option add *activeForeground black startupFile
    option add *background {grey80} startupFile
    option add *activeBackground {#f8f8f8} startupFile
    option add *disabledForeground {grey50} startupFile
    option add *disabledBackground {grey70} startupFile
    option add *readonlyBackground {grey70} startupFile
    option add *highlightBackground {white} startupFile
    option add *highlightThickness 0 startupFile
    option add *highlightColor {grey30} startupFile
    option add *insertBackground {black} startupFile
    option add *selectColor {white} startupFile ;# checkbuttons, radiobuttons
    option add *selectForeground black
    option add *selectBackground grey70
    if { [info tclversion] > 8.4} {
      ttk::style configure TCombobox -fieldbackground grey90
    }
  } else { ;# dark GUI colorscheme
    option add *foreground white startupFile
    option add *activeForeground white startupFile
    option add *background {grey20} startupFile
    option add *activeBackground {grey10} startupFile
    option add *disabledForeground {grey50} startupFile
    option add *disabledBackground {grey20} startupFile
    option add *readonlyBackground {grey20} startupFile
    option add *highlightBackground {black} startupFile
    option add *highlightThickness 0 startupFile
    option add *highlightColor {grey70} startupFile
    option add *insertBackground {white} startupFile
    option add *selectColor {grey10} startupFile ;# checkbuttons, radiobuttons
    option add *selectForeground black
    option add *selectBackground grey70
    if { [info tclversion] > 8.4} {
      ttk::style configure TCombobox -fieldbackground grey20
    }
  }
}

set OS [lindex $tcl_platform(os) 0]
set env(LC_ALL) C
# tcl variable XSCHEM_LIBRARY_PATH  should already be set in xschemrc
set_ne add_all_windows_drives 1
set_paths
print_help_and_exit
set_ne text_replace_selection 1
set_ne sym_pin_name_size 0.2 ;# default text size for a symbol pin's owned name label (Option B)
if {$text_replace_selection && $OS != "Windows"} {
  # deletes selected text when pasting in text widgets, courtesy Wolf-Dieter Busch
  proc tk_textPaste w {
    global tcl_platform
    if {![catch {::tk::GetSelection $w CLIPBOARD} sel]} then {
      set oldSeparator [$w cget -autoseparators]
      if {$oldSeparator} then {
        $w configure -autoseparators 0
        $w edit separator
      }
      foreach {to from} [lreverse [$w tag ranges sel]] {
        $w delete $from $to
      }
      $w insert insert $sel
      if {$oldSeparator} then {
        $w edit separator
        $w configure -autoseparators 1
      }
    }
  }
}

## allow to unpost menu entries when clicking a posted menu

if { [info exists has_x] && [info tclversion] >= 8.6 } {
  bind Menu <Button> {
     if { [%W cget -type] eq "menubar" && [info exists tk::Priv(menuActivated)]} {
       %W activate none
     } else {
       %W activate @%x,%y
     }
     tk::MenuButtonDown %W
  }
}

#####################################################################################
## Procedures to set the PRIMARY selection of selected listbox elements with listbox
## created with -exportselection 0. Courtesy Mark G. Saye
#####################################################################################
## use with:   bind .l <<ListboxSelect>> [list listbox:select %W]
proc listbox:select {W} {
  selection clear -displayof $W
  selection own -command {} $W
  selection handle -type UTF8_STRING $W [list listbox:handle $W]
  selection handle $W [list listbox:handle $W]
}

proc listbox:handle {W offset maxChars} {
  set list {}
  foreach index [$W curselection] { lappend list [$W get $index] }
  set text [join $list \n]
  return [string range $text $offset [expr {$offset+$maxChars-1}]]
}
#####################################################################################

# focus the schematic window if mouse goes over it, even if a dialog box is displayed,
# without needing to click. This allows to move/zoom/pan the schematic while editing attributes.
set_ne autofocus_mainwindow 0

# Focus-follows-mouse for the drawing CANVAS across windows/tabs: when the pointer
# enters a different (visible) schematic window, switch the drawing context to it so its
# crosshair + hover-highlight track the pointer there, without requiring a click to make
# it the active window. Default on. Set to 0 to require a click/FocusIn to switch.
set_ne mouse_follows_focus 1
if {$OS == "Windows"} {
  set_ne XSCHEM_TMP_DIR [xschem get temp_dir]
} else {
  set_ne XSCHEM_TMP_DIR {/tmp}
}

# used in C code

if {[info exists tk_scaling]} {
  set_ne canvas_width [expr {int(800. * $tk_scaling)}]
  set_ne canvas_height [expr {int(500. * $tk_scaling)}]
} else {
  set_ne canvas_width 1000
  set_ne canvas_height 700
}
set_ne xschem_libs {}
set_ne noprint_libs {}
set_ne nolist_libs {}
set_ne debug_var 0
set_ne debug_tcleval 0 ;# debug tclpropeval2 (tcleval() in xschem attributes)
# used to activate debug from menu
set_ne menu_debug_var 0
set textwindow_wcounter 1
set viewdata_wcounter 1
set tctx::retval ""
set prev_symbol ""
set symbol ""

# 20100204 flag to enable fix for dialog box positioning,  issues with some wm
set wm_fix 0

# 20171010
set tclcmd_txt {}
# `simulate_bg` is the Simulate menu entry's own background and is only assigned
# when a menubar is built (see create_toolbar/menu setup below). A --nogui or
# --pipe session never builds one, yet C set_modify() writes
# `set tctx::${win}_netlist $simulate_bg` unconditionally, so every scripted
# load/netlist/save threw `can't read "simulate_bg": no such variable` on
# stderr -- a Tcl error on a completely ordinary headless run. A default makes
# the read legal; a GUI session still overwrites it with the real colour.
set simulate_bg {}

###
### user preferences: set default values
###

if { ![info exists dircolor] } {
  set_ne dircolor(/share/xschem/) red
  set_ne dircolor(/share/doc/xschem/) {#338844}
}

set_ne file_dialog_globfilter {*}
set_ne component_browser_on_top 1
## list of tcl procedures to load at end of xschem.tcl
set_ne tcl_files {}
set_ne download_url_helper {curl -f -s -O -J}
set_ne netlist_dir "$USER_CONF_DIR/simulations"
# this global exists only for netlist_type radiobuttons, don't use, use [xschem] subcommand to get/set values
# it is also used in xschemrc to set initial netlist type.
set_ne netlist_type spice
set_ne local_netlist_dir 0 ;# if set use <sch_dir>/simulation for netlist and sims
set_ne bus_replacement_char {} ;# use {<>} to replace [] with <> in bussed signals
set_ne lvs_netlist 0
set_ne top_is_subckt 0
set_ne uppercase_subckt 0
set_ne lvs_ignore 0
## CASE MODE (casemode batch item 3; doc/claude/specs/raw_case_mode.md section 10)
##
## sim_case_mode is the GLOBAL REQUESTED-MODE FLOOR: the mode we ask a simulator
## for when no simulator profile names one. fold | preserve | distinguish.
## `fold` is the default because that is what a released ngspice does -- an
## `apt install` binary, or a clone of this repo that never builds a case-capable
## fork, accepts `-D casemode=preserve` and silently ignores it (DECISIONS.md A1).
## It is a REQUEST about a run, never a claim about a file somebody else wrote:
## the mode OF A FILE is resolved by `xschem raw casemode`, and when nothing
## establishes it the answer is `unknown`, not this value (B2b).
## Read from C by sim_case_mode_floor(), which validates it and falls back to
## fold; item 6 layers per-profile modes on top of it.
set_ne sim_case_mode fold
## The capital sniff, source 4 of 4 and OFF BY DEFAULT. It looks at the raw file
## alone -- "are there capitals?" -- with no reference point, and upstream
## measured a `fold` run handing back the deck's own spelling when the deck names
## the vector, so `write f.raw v(In)` under fold writes a capital. Sources 1-3
## (an explicit setting, the `Option: casemode=` header, comparison against the
## schematic's own net names) are all better evidence. Set to 1 to let the sniff
## answer when all three of them are silent.
set_ne raw_case_sniff 0
## The simulator probe's HARD TIMEOUT, in milliseconds (casemode batch item 7,
## DECISIONS.md B3 -- "mandatory regardless of this decision"). The probe pipes
## commands into an interactive ngspice, and MEASURED on this tree: EOF on stdin
## does not end one. A probe whose `quit` does not take effect never returns (the
## first attempt hung for two minutes), and in a dialog that is a frozen window.
## A good probe costs 21 ms on build-ver_50 and 52 ms on stock-46, so 5 s can
## only be reached by a binary that is not answering. Raise it for a simulator
## that is slow to start; it is a ceiling, never a wait.
## IT BOUNDS A WHOLE PROBE, NOT ONE INVOCATION: the capability probe runs three
## legs and shares this budget across them (it used to spend it three times over,
## measured at 15016 ms against a silent binary), so the longest an interpreter
## can be blocked by either probe is this value.
set_ne sim_probe_timeout 5000
set_ne hide_empty_graphs 0 ;# if set to 1 waveform boxes will be hidden if no raw file loaded
set_ne graph_use_ctrl_key 0;# if set forces to use Control key to operate on graphs
set_ne spiceprefix 1
set_ne verilog_2001 1
set_ne verilog_bitblast 0
set_ne ev_precision 4
set_ne search_schematic 0
# if set to 1 search symbols (if not in any of the XSCHEM_LIBRARY_PATH directories) in [pwd]
# instead of in the directory of currently loaded schematic.
set_ne split_files 0
set_ne flat_netlist 0
set_ne netlist_show 0
set_ne color_ps 1
set_ne ps_page_title 1 ;# add a title in the top left page corner
## --------------------------------------------------------------------------
## ⚠ THE ISSUE NUMBERS IN THIS FILE'S HIERARCHICAL-PDF COMMENTS ARE THE `op-wcard`
## BRANCH'S NUMBERING, NOT THIS TREE'S.  DO NOT FOLLOW ONE INTO doc/claude/issues/.
##
## This code was ported to `fluid-editing` on 2026-09-24 from a finished batch on the
## `op-wcard` branch. That batch's directory (doc/claude/hier_pdf_links_batch/) and its
## eighteen issue files stayed there and are NOT in this clone -- deliberately, because
## EVERY number they use, 1333 through 1360, is already taken HERE by a completely
## unrelated defect: 1333 here is an op-dump reader with no caller, 1342 a simcaps
## count, 1350 an annotation-order dump. A reader who follows one of these numbers into
## this tree's doc/claude/issues/ will find a real file about something else entirely.
## Read the real ones on the branch that has them:
##     git -C <an op-wcard clone> show op-wcard:doc/claude/issues/1334-*.md
##     git -C <an op-wcard clone> show \
##         op-wcard:doc/claude/hier_pdf_links_batch/DECISIONS.md
## Nothing has been renumbered, on purpose: the eighteen colliding files are committed
## in both trees and cited from source comments and commit messages in both. Who moves,
## if anyone, is the USER'S ruling -- carried as issue 1400 in this tree and issue 1347
## on op-wcard, both still open.
## --------------------------------------------------------------------------
## Issues 1338 / 1339 -- the hierarchical-PDF link preferences. There is no C-side mirror to
## keep in sync, exactly as for ps_page_title just above: ps_link_bbox is read in
## src/psprint.c ps_link_pdfmark(), and ps_link_border / ps_link_noborder_libs in
## src/spice_netlist.c, once per export.
##
## ps_link_border IS RATIFIED. The user ruled on 2026-09-10, verbatim: "Only a symbol for a
## non-PDK cell that has real hierarchy (worth descending into) should have the clickable link
## highlight in the PDF". Item H4. THREE states, and `0`/`1` still parse as the first and last
## so an xschemrc written against item H3 keeps its meaning:
##   none | 0   no border on any link -- what xschem shipped before H4, and the way back
##   hier       the ruling: a border only on links whose target page has a paged child and is
##              not in an excluded library.  THE DEFAULT.
##   all  | 1   a border on every link -- item H3's `ps_link_border 1`, byte for byte
set_ne ps_link_border hier
## The "non-PDK" half of the ruling. Regexps in the noprint_libs / nolist_libs idiom, matched
## against the target page's SCHEMATIC path. A page in one of these libraries is never
## advertised even when it does have a paged child -- which is the case condition `hier` alone
## cannot catch, because a PDK that ships transistor-level standard cells IS hierarchical.
##
## THE DEFAULT IS THE sky130 PDK, and it is a judgement call: sky130 is the only PDK on this
## machine and therefore the only one whose library names could be MEASURED rather than
## guessed (sky130A/xschem_libs/library.defs). A default of {} would preserve behaviour but
## would not implement the user's ruling. Add a line here, or in ~/.xschem/xschemrc, for
## another PDK.
##
## EVERY PATTERN HERE MUST NAME A PDK LIBRARY, NOT A DIRECTORY NAME THAT A PDK HAPPENS TO USE.
## These are unanchored regexps matched against the target page's schematic PATH, so a generic
## component matches anywhere in it. This list shipped for one commit as
##     {{/sky130_fd_pr/} {/sky130_stdcells/} {/stdcells/}}
## and the third pattern was a defect: `stdcells` is one of the commonest directory names in an
## IC project, so `/stdcells/` matched `/home/me/myproject/stdcells/myblock.sch` -- a NON-PDK
## cell with real hierarchy, which is exactly what the user's ruling grants the highlight to --
## and it matched this repo's own `sky130_tests/stdcells/schematic/stdcells.sch`, a cell named
## `stdcells` inside a library that is not a PDK. It also protected nothing: the one library it
## was meant for, sky130A/xschem_libs/stdcells, ships 76 symbols and ZERO .sch, so its cells get
## no page, no link and no border by any route. Dropped. Row S81e fences the shape.
##
## `sky130_fd_pr` and `sky130_stdcells` are actual sky130 PDK library names and are specific
## enough to be safe. A default is a claim about someone else's disk: prefer a pattern that is
## wrong-but-narrow over one that is right-here-and-wide.
set_ne ps_link_noborder_libs {{/sky130_fd_pr/} {/sky130_stdcells/}}
set_ne ps_link_bbox full ;# full: hotspot is symbol+texts (grows with the instance name)
                          # body: hotspot is the symbol body only
## ITEM H6 -- THE NAVIGATION STRIP. Read in src/spice_netlist.c once per export; drawn in
## src/psprint.c ps_hier_nav_strip(), in the 10 pt margin band above the drawing, on every
## page of a HIERARCHICAL export only (a single-page `xschem print` is untouched).
##
## Until this preference existed every link the hierarchical PDF carried was one-way,
## symbol -> child: no way back, no reference to the containing sheet, no outline. The user
## asked for both, twice ("How difficult to add references on a child cell to have links to
## parent schematics?", and "did we succeed in putting Back buttons? ... a clickable button
## means user can keep one hand on the mouse").
##
##   none | 0   no strip at all: exactly what xschem shipped before item H6.  THE DEFAULT.
##   back       the Back button only (a PDF /GoBack named action -- the viewer's own history
##              Back, so it does nothing for a reader who SCROLLED to the page)
##   up         the parent references only: `Up: <sheet>`, one clickable name per sheet that
##              instantiates this cell, however the reader arrived. A cell instantiated in
##              five places lists five
##   both       BOTH -- the Back button and the parent references
## Anything unrecognised takes `both` rather than silently deleting the navigation: an
## unrecognised value is a user who ASKED for the strip and mistyped which half.
##
## ⚠ THE DEFAULT IS `none` BY THE USER'S RULING OF 2026-09-24, AND IT IS NOT AN OVERSIGHT.
## The op-wcard batch that built this shipped it at `both`, arguing that "today's behaviour"
## for a brand-new feature is nothing at all, so shipping it off would deliver an empty
## feature and a variable to find. When that batch's source was ported to this branch the
## user ruled the other way: bring in the export FIX -- the crash, the lost pages, the dead
## and the missing /Link annotations, none of which this line touches and all of which are
## on -- and ship the new VISIBLE navigation off until they have looked at it.
##
## The reason is that the strip's PRESENTATION is the crew's own and is UNRATIFIED: a Back
## link on the top page too, an `Up:` strip on every page, that wording, that position in
## the top margin. Five choices nobody outside the batch has seen, applied to every page of
## every hierarchical export. Off is the state that cannot surprise anyone. Nothing is
## removed: set this to `both` (or `back` / `up`) here or in ~/.xschem/xschemrc and the
## feature works exactly as built. See doc/claude/issues/1357-*.md in the op-wcard tree and
## the `rule` debt filed against it; when a presentation is ratified, this is the line to
## flip. Do not flip it back thinking the `none` was an accident.
set_ne ps_hier_nav none
set_ne draw_crosshair 0
set_ne crosshair_layer 8 ;# Yellow
set_ne crosshair_size 0
set_ne snap_cursor_size 6
set_ne ps_paper_size {a4 842 595}
set_ne transparent_svg 0
set_ne only_probes 0  ; # 20110112
set_ne fullscreen 0
set_ne unzoom_nodrift 0
set_ne zoom_full_center 0
set_ne change_lw 1
## MIRRORED IN C (actions.c linewidth_ref_snap). Whether the automatic line width
## and the wire-junction / pin dot radius scale with the LIVE snap.
##   0 = DEFAULT: they scale with the snap in force at STARTUP, so line weight and
##       dot size track zoom only and changing the snap (Alt+Up/Alt+Down, the View
##       menu items, the snap dialog, the statusbar entry, `xschem set cadsnap`)
##       leaves the drawing's weight alone. At the default snap this renders exactly
##       as it always did.
##   1 = the old stock coupling: doubling the snap doubles every wire/symbol/pin
##       outline and grows the junction dots.
## See doc/claude/specs/snap_spacing_bindkeys.md section 5.
set_ne linewidth_follows_snap 0
set_ne line_width 0
## ISSUE 0864 -- SHIPPED OFF, AND THAT IS A CHANGE, NOT AN OVERSIGHT. This is
## the menu checkbutton `Simulation > Graphs > Live annotate probes with 'b'
## cursor`: while it is on, every drag of cursor B in a graph re-annotates the
## schematic. It shipped ON and `xschem annotate_op` additionally FORCE-SET it,
## so a user who unticked it found it ticked again the next time they pressed
## `6`. It is opt-in now. Nothing that `6` or `Alt-6` PAINT depends on it any
## more (see op_annot::_annotated and token.c's six cursor_b_val branches), so
## flipping this default changes only when the schematic follows the cursor.
## This also restores upstream's own original default: 96f80d1d shipped 0, and
## fc19e646 flipped it to 1 in 2024.
set_ne live_cursor2_backannotate 0
set_ne cursor_2_hook {}
set_ne draw_window 0
set_ne show_hidden_texts 0
## S7 annotation classes: visibility mask. bit0 = device operating-point info --
## hide=op texts AND content-classified branch currents (`@spice_get_current*`, issue
## 0678: a device's terminal current is device OP info). bit1 = node voltages --
## hide=voltage texts and content-classified node voltages. MIRRORED IN C as
## xctx->annot_show; see text_hidden()/annot_class_mask in src/actions.c and
## doc/claude/specs/op_annotation.md. Default 0 = annotations off at rest; put
## `set annot_show 1` in ~/.xschem/xschemrc to have them on from startup.
set_ne annot_show 0
## issue 0615: the layer a CONTENT-classified node voltage renders in, overriding the
## symbol text's own layer= so node voltages stop wearing the device OP block's colour.
## MIRRORED IN C as xctx->annot_voltage_layer; see annot_text_layer() in src/actions.c.
## 9 is #ffffff on the default dark palette (the user's ratified choice) and #00aaaa on
## the default light one -- a layer INDEX, so it travels through the per-layer colour
## machinery instead of hard-coding a white that a light-palette user cannot see.
## Any index outside [1, cadlayers) is the documented off switch: put
## `set annot_voltage_layer -1` in ~/.xschem/xschemrc for the pre-0615 look.
set_ne annot_voltage_layer 9
set_ne en_pin_select 0
set_ne incr_hilight 1
set_ne enable_stretch 0
set_ne constr_mv 0
set_ne unselect_partial_sel_wires 0
set_ne load_file_dialog_fullpath 1
set_ne file_dialog_others {} ;# contains 2nd, 3rd, ... selected filenames on mult. selections in load file

# if set show selected elements while dragging the selection rectangle.
# once selected these can not be unselected by retracting the selection rectangle
# if not set show selected items at end of drag.
set_ne incremental_select 1
set_ne select_touch 1

set_ne draw_grid 1
set_ne big_grid_points 0
set_ne grid_point_size -1 ;# grid point size (>=0) or unspecified (-1)
set_ne draw_grid_axes 1
set_ne persistent_command 0
# ESC key: 0 => abort pending command + redraw only, KEEP current selection;
# 1 => also deselect all (legacy behavior). The standalone deselect-all command is
# `xschem unselect_all`, so a user can bind ESC to redraw+deselect either by setting
# this to 1 or by binding ESC to `xschem unselect_all` in a custom rc.
set_ne escape_deselects 0
set_ne intuitive_interface 1
set_ne use_cursor_for_selection 0
set_ne autotrim_wires 0
# Does a type=label instance's pin CUT the wire it taps into two clickable segments?
# 0 (default, doc/claude/specs/wire_label_ride.md R2/S2): no -- a net label NAMES copper, it
# does not cut it. Its PINLAYER rect is a naming anchor, so it neither splits a wire
# (break_wires_at_attach_points) nor blocks trim_wires' collinear rejoin (any_inst_pin_at).
# A DEVICE pin still does both: wire_segment_splitting.md's per-segment click granularity is
# unchanged for the resistor-tap case that motivated it, and only lost at a net label.
# 1 restores the pre-S2 behaviour byte-for-byte, as a one-release escape hatch -- it also
# restores the measured bug it exists to fix: an EMPTY lab= label sitting on a wire CROSSING
# splits both wires there, and four coincident endpoints ARE connectivity, so two independent
# nets silently merge (spec 4.4).
# Only has any effect when autotrim_wires is on (which cadence_compat force-enables); with
# auto join/trim off nothing splits at any pin and this variable is inert.
set_ne label_splits_wires 0
# Does a net label RIDE the copper it names when that copper moves, rotates or flips?
# 1 (default, doc/claude/specs/wire_label_ride.md R3/S3): yes -- moving a wire carries every net
# label attached to it, and rotating or flipping the wire rotates and flips the label's own text
# with it, the Cadence behaviour. This is what closes issue 0237: before S3 the label was simply
# left behind and the net silently reverted to an auto #netN name, on stock defaults and (as of
# S2, which removed the split that accidentally masked it) under cadence_compat too.
# The switch also owns connect_by_kissing()'s wire-endpoint TETHER -- the zero-length stub that
# used to hold an END-OF-STUB label to a wire being dragged away. The two are a matched pair and
# must never be split: the ride replaces the stub, so 1 gives the ride and no stub, and 0 gives
# the stub and no ride (pre-S3 behaviour, byte-for-byte). Half of each would leave an end-of-stub
# label with neither.
# Deliberately NOT under cadence_compat_sync: 0237 reproduces on stock defaults too (measured --
# autotrim_wires 0 strands the label just the same), so this is a correctness fix for everyone,
# not a Cadence-compatibility mode. It is a one-release escape hatch, like label_splits_wires,
# and has no menu entry for the same reason.
# Two scope rules worth knowing: a label the user has ALSO selected is placed by the normal move
# commit and never ridden -- the explicit selection wins, which matters under Alt-R/Alt-F (each
# object turns about its own origin) and when the wire only stretches; and a label whose copper
# only PARTLY moves stays put, because it is still connected to the part that stayed.
set_ne label_ride 1
set_ne auto_set_wire_bus 0
# autosave: every genuine edit immediately writes a cellName~.sch backup; saving
# the real file removes it. Persists unsaved edits across descend and crashes
# (doc/claude/specs/descend_hierarchy_in_memory.md). Off => no backup files.
set_ne autosave_backup 1
set_ne cadence_compat 0
## CIW text size, in points, for BOTH panes (log display + command entry). The two
## share one named Tk font, CiwFont, built by ciw_font in src/ciw.tcl. Change it at
## runtime with `ciw_set_font_size N` -- NOT by setting this variable, which is only
## read when the font is first created: ciw_create runs during startup, before any
## --script rc, so a later assignment here reaches nothing. See src/cadence_style_rc,
## which bumps it for the Cadence-style workarea.
set_ne ciw_font_size 10
## ASE-L text size, in points, for the Analog Sim Environment window and all of
## its dialogs (issue 1398).  0 -- or anything outside 6..32 -- means "follow
## TkDefaultFont", which is the shipped default and the reason the window is in
## the same face as the CIW, the RDW, the Calculator and the property form
## instead of the Arial/Courier it used to name and never get.  (The Calculator
## is in that face BY DEFAULT and leaves it the moment the user clicks its own aA
## button -- see calc_font_size below.)
##
## ⚠ REFUSED, NOT CLAMPED, exactly like rdw_font_size below: an out-of-band
## value falls back to the system size rather than silently becoming 32.
##
## ⚠ ORDER-INDEPENDENT, unlike ciw_font_size above.  ase::font_size
## (src/ase_window.tcl) is re-read on every ase::theme call and ase::_mkfont
## RECONFIGURES the named fonts, so setting this from an xschemrc, from a
## --script rc, or at any time before a bench window is opened all work; and
## re-calling ase::theme rescales every ASE window already on screen with no
## widget walk.  The four fonts it drives are AseEntryFont (data), AseBodyFont
## (chrome), AseLabelFont (headings, bold) and AseMonoFont (the run log).
set_ne ase_font_size 0
## RDW text size, in points, for the Results Display Window's dump pane and its
## bold block headers (issue 1368).  0 -- or anything outside rdw::font_limits --
## means "follow TkFixedFont", so an ~/.xschem/xschemrc can pick the starting size
## without knowing the window's internals.  Change it at runtime with
## `rdw::set_font_size N`, or with the window's own aA button: plain click +1,
## Ctrl+click -1.
##
## ⚠ THE TWO PANES USE PRIVATE NAMED FONTS (RdwPaneFont / RdwHdrFont, src/rdw.tcl)
## AND NEVER TkFixedFont ITSELF.  Measured on this binary, a bare `text` widget's
## default -font IS TkFixedFont, so resizing it would move the attribute editor,
## the symbol-property editor, the text-input dialog, editpaths, the graph dialog,
## the notify popup and the calculator buffer in the same breath.
set_ne rdw_font_size 0
## Calculator text size, in points, for every widget in the Calculator window.
## 0 -- or anything outside calc::font_limits -- means "follow the stock Tk fonts",
## so an ~/.xschem/xschemrc can pick the starting size without knowing the window's
## internals.  Change it at runtime with `calc::set_font_size N`, or with the
## window's own aA button: plain click +1, Ctrl+click -1.
##
## ⚠ THE BAND IS NARROWER THAN RDW'S 6..32 AND THE CIW'S 4..72, FOR A MEASURED
## REASON RATHER THAN A CAUTIOUS ONE.  Those two windows have a pixel-constant
## minimum; the Calculator's own published `wm minsize` GROWS with the font (22
## radiobuttons, 16 keypad keys, 10 toolbar buttons and 3 comboboxes all widen
## together), running 680 px tall at sizes 6-12 and 926 at size 20 on a 1080 px
## screen.  Nothing clips up to 22 -- the limit is the screen margin.
##
## ⚠ FOUR PRIVATE NAMED FONTS (CalcUiFont / CalcFieldFont / CalcMonoFont /
## CalcMenuFont, src/calculator.tcl) AND NEVER THE Tk* FONTS THEMSELVES, for the
## same measured reason as rdw_font_size above -- and note that paragraph names
## the calculator buffer among what resizing TkFixedFont would have moved.
## `calc::set_font_size` is also TRANSACTIONAL against the real screen: a size
## whose derived minimum would not fit the display is refused and restored,
## because `calc::save_layout` persists the geometry and a window the user can
## neither shrink nor forget has no workaround.
set_ne calc_font_size 0
## The Calculator's plot destination (W13): its OWN setting, separate from
## ASE-L's status-bar drop-down (the viewer has none; user ruling 2026-10-16).
## Empty = Append. A W13 label or a code -- append, replace, newstrip,
## newsubwin, newtab (`calc::w13_saved`, src/calculator.tcl); anything else is
## Append with one CIW warning. W13 writes it, so the choice survives a
## Calculator close for the session, and an rc can preset it: choosing W13
## prints the exact line in the CIW, e.g. `set calc_plot_dest replace`.
set_ne calc_plot_dest {}
## ASE-L's DEFAULT plot destination for `~`, the run-end auto-plot and Direct
## Plot (R-OUT15; user ruling 2026-10-16, "default is Replace"): append,
## replace, newsubwin or newwin. Empty = Replace; anything else is Replace with
## one CIW warning (`ase::plot_dest_default`, src/ase.tcl). It is the starting
## value of a session that saved no choice of its own; a session that saved one
## keeps it. Read live, so an xschemrc or a --script rc may set it. Changing the
## status-bar drop-down prints the exact line in the CIW, e.g.
## `set ase_plot_dest append`.
set_ne ase_plot_dest {}
## Whether a finished ASE-L run plots the outputs ticked Plot (Results > Auto
## Plot Outputs After Simulation; issue 1765). Empty = yes. A session's own
## choice is saved with its state; this is what a session with none reads:
## `set ase_plot_after_sim 0`.
set_ne ase_plot_after_sim {}
## The rc file a CIW hint should name (`<name>: set <var> <value>`): the
## --script file this launch ran (C mirrors it as ::cli_opt_script), else
## `xschemrc`. Run from the source tree xschem sources neither ./xschemrc nor
## ~/.xschem/xschemrc, so for the PDK launcher (`--script <pdk>/cadence_style_rc`)
## that rc is the only one a user line reaches. PURE.
namespace eval ::xschem {}
proc ::xschem::rc_name {} {
  set s {}
  catch {set s $::cli_opt_script}
  if {[string trim $s] ne {}} { return [file tail $s] }
  return xschemrc
}
# recent-files protection: the recent-views list ($USER_CONF_DIR/recent_files) belongs to the USER.
# C sets no_recent_files=1 for a hard-gated automation session (--nogui or --pipe -- all test
# harnesses -- or --norecent); those must never create/rewrite the file, so update below FORCES
# the gate off (a test's rc cannot re-enable it by accident). A --script startup file is NOT
# hard-gated: it may be a config/keybinding rc (cadence_style_rc) that does no loads, so C
# suppresses recents only for the duration of the script body (update_recent_files toggled 0 then
# restored around source_tcl_file in xinit.c) and interactive opens afterward record normally.
# A normal session defaults on; an xschemrc may pre-set it. Consumed by
# update_recent_file/update_recent_dir/write_recent_file.
if {[info exists no_recent_files] && $no_recent_files} {
  set update_recent_files 0
} else {
  set_ne update_recent_files 1
}
# Waveform-viewer Location bar history (signal_browser_batch item 13): how many
# raw files the Location dropdown remembers. Kept HERE, in the user-history
# cluster, because that is what it is -- its store is $USER_CONF_DIR/raw_history
# and it is gated on the SAME update_recent_files flag set just above. That flag
# is the only one covering both the hard-gated --nogui/--pipe session and the
# 0119 --script-BODY window (xinit.c saves/zeroes/restores it around
# source_tcl_file); a private flag would miss the --script case, i.e. reopen
# 0119. Consumed by wviewer::rawhist_max.
set_ne raw_history_max 20
# Tip of the day, asked as a quiz at launch (doc/claude/specs/startup_quiz.md).
# startup_quiz: 1 = ask one question when an interactive session starts, 0 = do
# not. The same switch as the dialog's "Don't show anymore" box, Help > Tip of
# the day at startup and the command palette's toggle, each of which saves it to
# USER_CONF_DIR/startup_quiz -- read back by startup_quiz::load_conf below, AFTER
# an xschemrc line, so the last choice made in the program wins over the rc. Read
# when the launch has finished, so a --script rc or `--command {set startup_quiz
# 0}` decides for that launch.
# startup_quiz_done: the ids already answered (USER_CONF_DIR/startup_quiz_done).
set_ne startup_quiz 1
set_ne startup_quiz_done {}
# Fluid editing: first-click tip/edge grab + incremental wire rip-up-reroute on drag
# (doc/claude/specs/fluid_editing.md, nice_drag_rerouting.md). Default ON as of the
# 0091-0096 reroute chain. The drag-to-move gesture itself still needs the intuitive/
# cadence interface (cadence_compat or intuitive_interface); this only enables the
# reroute + tip-grab once a stretch move is in flight. Read fresh from C (tclgetboolvar)
# each button press.
set_ne fluid_editing 1
# Fluid enforcement (hardening sprint Track B, doc/claude/suggestions/hardening_sprint_plan.md):
# promote the END P1/P2 invariant checker from log-only to rollback-or-refuse -- a connected
# drag that would merge/disconnect nets is refused and the schematic left untouched (with a
# ciw_echo notice), instead of silently saving the short. Read fresh from C (tclgetboolvar) at
# move END. Default ON (enforcement is the point); set 0 as an emergency escape hatch.
set_ne fluid_enforce_invariants 1
set_ne infix_interface 1
# Hover fly-lines (doc/claude/specs/hover_flylines.md): on hover, draw transient flight lines
# from the net under the cursor to its implicitly-connected clusters (labels/pins/global, no wire).
# 'flylines' gates the whole feature (default OFF). Globals (vdd!/gnd!/0) are suppressed unless
# flylines_show_globals; the star is capped at flylines_cap nearest clusters. color/width/dash
# describe the placeholder dashed overlay (Track B, gc_flyline). Read in C via tclget*var.
set_ne flylines 0
set_ne flylines_show_globals 0
set_ne flylines_cap 32
set_ne flylines_color 4
set_ne flylines_width 1
set_ne flylines_dash 4
# autostart the Library Manager window at launch (doc/claude/specs/library_manager_launch.md)
set_ne launch_library_manager 0
set_ne snap_cursor 0
# viewer plan item 9: the DIAMOND SNAP CURSOR that sticks to the nearest sample
# of the nearest trace while the pointer hovers a waveform graph, and publishes
# that sample through `xschem get graph_snap` (item 10's status bar reads it).
# OFF by default and turned on per window by the ASE viewer: the pick walks
# every sample of every trace of the strip, so it is not something to leave
# running on every schematic with an embedded graph.
# ARMING IS PER WINDOW (`xschem set graph_snap_cursor 1`, the no_grid
# precedent), not via a global -- these two vars are only the sizes.
# There is no proximity threshold: the snap is active whenever the pointer is
# inside a strip's PLOT BOX (the rectangle delineated by the two axes and the
# two lines opposite them), and it lands on the nearest sample of the nearest
# trace however far that trace is.
#   graph_snap_cursor_size  half-diagonal of the diamond, screen pixels
set_ne graph_snap_cursor_size 5
set_ne orthogonal_wiring 0
# wire-editing Phase 6 (Issue E): preserve a one-grid stub out of each moved pin along
# its outward normal before the route's first bend. Biggest rubber-band behavior change,
# so default OFF; read in C via tclgetboolvar("wire_exit_stub") at move_objects() END.
set_ne wire_exit_stub 0
set_ne compare_sch 0
set_ne disable_unique_names 0

## Cadence-style pin-rename label propagation: renaming an interface pin's `lab`
## rewrites every net label in the same schematic that carried the old name, so
## the connectivity survives the rename (doc/claude/specs/pin_rename_propagation.md).
## Read from C by propagate_pin_rename(). MIRRORED IN TCL.
set_ne pin_rename_propagate 1
set_ne sym_txt 1
set_ne show_infowindow 0
set_ne show_infowindow_after_netlist onerror
set_ne no_ask_save 0 ;# if set to 1 ctrl-s (save) will not ask to save
set_ne no_ask_simulate 0 ;# if set to 1 no confirmation for simulation ('s')
set_ne erc_open_net_is_error 0;# if set to 1 turn warnings into errors
set_ne erc_shorted_output_is_error 0;# if set to 1 turn warnings into errors
set_ne symbol_width 150
set_ne editor {gvim -f}
set_ne rainbow_colors 0
set_ne edit_symbol_prop_new_sel {}
if {$OS == "Windows"} {
  set_ne launcher_default_program [auto_execok start]
} else {
  set_ne launcher_default_program {xdg-open}
}
set_ne auto_hilight 0
set_ne auto_hilight_graph_nodes 0
## hover (awareness) highlight: mild dashed outline on the object under the
## tracking cursor (Cadence-style). On by default; reads in C (build_colors +
## draw_hover). color = any X color name / #rrggbb; width = screen px (min 1, 0=thin).
set_ne hover_highlight 1
set_ne hover_highlight_color yellow
set_ne hover_highlight_width 1
## selection look (doc/claude/selection_look_batch/PLAN.md), read in C (sel_style_sync), four
## values, also on View > Selection look:
##   classic   = upstream's grey strokes and a box per text;
##   bright    = the same shapes in selection_color, texts as glyphs;
##   brightbox = bright plus a solid selection_color box around each selected object, the
##               hover outline's shape and hover_highlight_width (the default, user ruling
##               2026-11-15; an unknown word means brightbox too);
##   halo      = the object keeps its own colours over a band of selection_color
##               selection_halo_width screen px wide, texts as glyphs.
## selection_color empty = theme default (orange on dark, deep orange on light); any X color
## name / #rrggbb. A change takes effect on the next redraw (the View menu entry rebuilds colors
## and redraws).
set_ne selection_style brightbox
set_ne selection_color {}
set_ne selection_halo_width 3
## how a selected text reads in bright, brightbox and halo (no menu entry): colour (or color) =
## glyphs in selection_color; own = glyphs keep their own colour over a thin band of
## selection_color that follows the letter outlines; auto, the default (user ruling 2026-11-15),
## and ANY OTHER WORD = own in halo, colour in bright and brightbox. Where own applies, a text
## rendered smaller than selection_text_own_px screen px (its font size as drawn: text size x
## zoom x cairo_font_scale) is drawn as colour instead, since the band would fill its letters;
## measured in
## doc/claude/selection_look_batch/receipts/A6-labels.md, MIRRORED IN C (SEL_TEXT_OWN_PX).
## Without cairo every text is colour. Both take effect on the next full redraw. The default 16
## is the user's ruling of 2026-11-15 (the ladder's first open counters were at 12 px, but 12-14 px
## band text read heavy).
set_ne selection_text_style auto
set_ne selection_text_own_px 16
## selection dim (doc/claude/specs/selection_dim.md), read in C (sel_dim_wanted() and
## sel_dim_percent() in xinit.c):
##   selection_dim 1       = while anything is selected, everything that is not is painted in
##                           colours moved towards the background, so the selection is what
##                           the eye finds;
##   selection_dim 0       = never (the default), except while Alt-Shift-RightButton is held:
##                           that peek dims whatever this says, until the button comes up.
## Ctrl-Alt-Shift-D and View > Dim unselected objects flip it. selection_dim_percent is how far
## the colours move: 0 not at all, 100 into the background; the default 30 is MIRRORED IN C
## (SEL_DIM_PERCENT), and a word that is no number means the default too. View > Dimming amount
## sets it. Both are read when an xschem command or a canvas event is done, so a `set` typed in
## the CIW shows with the next pointer motion.
set_ne selection_dim 0
set_ne selection_dim_percent 30
## An rc file may write `set selection_dim true` (or yes, on): C takes any boolean word. The View
## menu's check entry shows a variable as on only when it holds exactly 1, and its command undoes
## the flip Tk makes, which is only a flip between 0 and 1. So a word that is not 0 or 1 is
## rewritten as 1 or 0 (a word that is no boolean is off, as C reads it). Not inside the write
## trace: Tk's own trace of the variable, which keeps the entry's tick, does not see a write made
## from within a trace. As soon as the event loop is idle instead; until then C reads the word.
proc selection_dim_normalise {} {
  global selection_dim selection_dim_normalise_pending
  set selection_dim_normalise_pending 0
  if {![info exists selection_dim]} { return }
  set b [expr {[string is boolean -strict $selection_dim] && $selection_dim ? 1 : 0}]
  if {$selection_dim ne $b} { set selection_dim $b }
}
proc selection_dim_written {args} {
  global selection_dim selection_dim_normalise_pending
  if {$selection_dim eq {0} || $selection_dim eq {1}} { return }
  if {[info exists selection_dim_normalise_pending] && $selection_dim_normalise_pending} { return }
  set selection_dim_normalise_pending 1
  after idle selection_dim_normalise
}
trace add variable selection_dim write selection_dim_written
## ASE waveform viewer active-strip marker (issue 0151,
## doc/claude/specs/waveform_viewer_modes.md): the bar drawn down the right edge
## of the viewer's TARGET strip while more than one strip is up. Color is an X
## color name / #rrggbb resolved in build_colors (NOT a layer index, so the user's
## layer palette cannot recolor it); width is screen px. Only graphs carrying the
## viewer-written `active=1` prop token are marked — ordinary schematic graphs
## never are, and the marker is never exported to SVG/PS.
set_ne graph_active_strip_color #a0a000
set_ne graph_active_strip_width 5
## Waveform-marker callout colour (doc/claude/specs/graph_markers.md). Unlike the
## active-strip marker above this IS a drawing-layer index, because a marker is
## durable CONTENT drawn with the ordinary layer GCs and exported like a trace.
## Layer 7 avoids the cursor colours (1, 3), the hcursor colours (15, 19), the
## grid/selection layer (2) and the usual first trace colour (4).
## Out-of-range values are clamped in C (gc[] is indexed unchecked).
set_ne graph_marker_color 7
## Marker callout font size, as a multiplier on the graph's Y-axis numbering
## size (gr->txtsizey). Not txtsizex, the X-axis numbering size the callout used
## to borrow: BOTH are clamped, and txtsizex's clamp is the BOTTOM MARGIN --
## where the X-axis numbers are drawn, and nothing to do with a callout drawn
## inside the plot box -- so the callout font collapsed with strip height and
## fell below draw_string's 3-px "too small" floor in a tall stack of strips.
## Raise this if the readout is still too small for your display; the value is
## clamped in C to 0.1 .. 10 because it feeds the HIT box as well as the glyphs.
set_ne graph_marker_textmag 1.0
set_ne use_tclreadline 1
set_ne en_hilight_conn_inst 0
## xpm to png conversion
set_ne to_png {gm convert}
## ps to pdf conversion
set_ne to_pdf {ps2pdf}
## tab stop position
set_ne tabstop 8
if { [info tclversion] > 8.4 } {
  set text_tabs_setting {-tabs "[expr {$tabstop * [font measure TkFixedFont 0]}] left" -tabstyle wordprocessor}
} else {
  set text_tabs_setting {-tabs "[expr {$tabstop * [font measure TkFixedFont 0]}] left"}
}

# selected graph user is editing attributes with graph GUI
set_ne graph_bus 0
set_ne graph_private_cursor 0
set_ne graph_logx 0
set_ne graph_logy 0
set_ne graph_rainbow 0
set_ne graph_selected {}
set_ne graph_schname {}
set_ne graph_change_done 0 ;# used to push undo only once when editing graphs
set_ne graph_linewidth_mult 1.4 ;# default multiplier (w.r.t. xschem lines) for line width in graphs
# user clicked this wave
set_ne graph_sel_wave {}
# flag to force simulation stop (Esc key pressed)
set_ne tclstop 0
## undo_type: disk or memory
set_ne undo_type disk

## show tab bar (tabbed interface)
set_ne tabbed_interface 1

## descend into a schematic in read-only (browse) mode by default. 0 = normal
## editable descend (default). cadence_style_rc sets it to 1. Read in
## descend_schematic() (actions.c).
set_ne descend_readonly 0

## File->Open will open in a new window/tab instead of replacing content in current one
## if enabled.
set_ne open_in_new_window 0

## if 1 context menu will be closed if mouse exits context menu window. Otherwise a click is needed
set_ne close_ctxmenu_on_leave 1

## case insensitive symbol lookup (on case insensitive filesystems only!)
set_ne case_insensitive 0

## New alternate load file browser (default: not enabled).
set_ne new_file_browser 0
set_ne new_file_browser_depth 0 ;# depth to descend into each dir of the search paths
set_ne new_file_browser_ext {\.(sch|sym|tcl)$} ;# file extensions (a regex) to look for

set_ne file_dialog_ext {*}

#### toolbar icons are bitmaps. Their size is 24x24. This can be changed to
#### accommodate UHD displays.
#### the zoom factor is an integer that can be used to enlarge these icons
#### Default value: 1
set_ne toolbar_icon_zoom 1
#### context menu icons are 16 x 16. they can be enlarged by the following integer
#### default value: 1
set_ne ctxmenu_icon_zoom 1

## remember edit_prop widget size
set_ne edit_prop_size 80x12
set_ne text_line_default_geometry {}
set_ne enter_text_default_geometry {}
set_ne graph_dialog_default_geometry {}
set_ne terminal xterm

# xschem tcp port number (listen to port and execute commands from there if set)
# set a port number in xschemrc if you want accept remote connections.
set_ne xschem_listen_port {}

# server for bespice waveform connection (listen to port and send commands to bespice if set)
# set a port number in xschemrc if you want xschem to be able to cross-probe to bespice
set_ne bespice_listen_port {}

set_ne keep_symbols 0 ;# if set loaded symbols will not be purged when descending/netlisting.

# hide instance details (show only bbox)
set_ne hide_symbols 0
# P5 global pin-name visibility (cadence_pin_name_text.md §4.8): on=force-show all owned
# symbol pins, off=force-hide, auto=defer to each pin's show_pinname. Set via
# `xschem pin_names on|off|auto|cycle` (which reconciles views + redraws).
set_ne show_pin_names auto
# gaw tcp {host port}
set_ne gaw_tcp_address {localhost 2020}

## cairo stuff 20171112
set_ne cairo_font_scale 1.0
set_ne nocairo_font_xscale .85
set_ne nocairo_font_yscale .88
set_ne cairo_font_line_spacing 1.0
set_ne cairo_vert_correct 0
set_ne nocairo_vert_correct 0

# Arial, Monospace Sans-Serif; default font to use if unspecified in text elements
set_ne cairo_font_name {Sans-Serif}
set_ne svg_font_name {Sans-Serif}

# has_cairo set by c program if cairo enabled
set has_cairo 0
set rotated_text {} ;#20171208
set_ne enable_dim_bg 0
set_ne dim_bg 0.0
set_ne dim_value 0.0
set_ne fix_broken_tiled_fill 1 ;# set to 1 on some broken X11 drivers / GPUs that show garbage on screen */
# this fix uses an alternative method for getting mouse coordinates on KeyPress/KeyRelease
# events. Some remote connection softwares do not generate the correct coordinates
# on such events */
set_ne fix_mouse_coord 0

##### set colors
if {!$rainbow_colors} {
  set_ne cadlayers 22
  ## 20171113
  set_ne light_colors {
   "#ffffff" "#0099cc" "#aaaaaa" "#222222" "#229900"
   "#bb2200" "#0066cc" "#ff0000" "#888800" "#00aaaa"
   "#880088" "#00ff00" "#0000cc" "#666600" "#557755"
   "#aa2222" "#7ccc40" "#00ffcc" "#ce0097" "#d2d46b"
   "#ef6158" "#fdb200"}
  set_ne dark_colors {
   "#000000" "#00ddff" "#4f4f4f" "#cccccc" "#88dd00"
   "#bb2200" "#00aaff" "#ff0000" "#ffff00" "#ffffff"
   "#ff00ff" "#00ff00" "#0044ff" "#aaaa00" "#aaccaa"
   "#ff7777" "#bfff81" "#00ffcc" "#ce0097" "#d2d46b"
   "#ef6158" "#fdb200"}
} else {
  # rainbow colors for bitmapping
  # skip if colors defined in ~/.xschem 20121110
  set_ne cadlayers 35
  #20171113
  set_ne light_colors {
    "#000000" "#00ccee" "#aaaaaa" "#ffffff" "#88dd00"
    "#bb2200" "#0000e0" "#2000e0" "#4000e0" "#6000e0"
    "#8000e0" "#a000e0" "#c000e0" "#e000e0" "#e000c0"
    "#e000a0" "#e00080" "#e00060" "#e00040" "#e00020"
    "#e00000" "#e02000" "#e04000" "#e06000" "#e08000"
    "#e0a000" "#e0c000" "#e0e000" "#e0e020" "#e0e040"
    "#e0e060" "#e0e080" "#e0e0a0" "#e0e0c0" "#e0e0e0"
  }
  set_ne dark_colors {
    "#000000" "#00ccee" "#3f3f3f" "#ffffff" "#88dd00"
    "#bb2200" "#0000e0" "#2000e0" "#4000e0" "#6000e0"
    "#8000e0" "#a000e0" "#c000e0" "#e000e0" "#e000c0"
    "#e000a0" "#e00080" "#e00060" "#e00040" "#e00020"
    "#e00000" "#e02000" "#e04000" "#e06000" "#e08000"
    "#e0a000" "#e0c000" "#e0e000" "#e0e020" "#e0e040"
    "#e0e060" "#e0e080" "#e0e0a0" "#e0e0c0" "#e0e0e0"
  }
}


# Net highlight style table (Cadence display.drf-like). Start it empty: at startup the C
# engine fills it in with the built-in default (one style per active layer, width 1, solid:
# the legacy highlight look), so you can inspect the live setup with 'puts $net_hilight_style'.
# Each row is:
#   {index  color  width  dash-pattern  stripe-angle-deg  blink_ms  anim  rate_persec}
# color: a layer index (0..cadlayers-1) or an X color name / #rrggbb. dash-pattern: a list of
# on/off run lengths ({} = solid). stripe-angle-deg clamps to [-45,45]. blink_ms drives blink
# animation (period ms, 0 = steady); anim (none|march_fwd|march_rev) + rate_persec (periods/sec)
# drive marching ants on a dashed style. There is no 10-style limit.
#
# To EDIT the table, prefer the fault-tolerant helpers (they fill defaults for missing fields,
# keep index==position, and recompile for you) over hand-editing + lset:
#   net_hilight_style_replace {rows}  - table becomes EXACTLY these rows
#   net_hilight_style_merge   {rows}  - overwrite rows by their index column, keep the rest
#   net_hilight_style_append  {rows}  - add rows at the end (index column ignored)
#   net_hilight_style_reset           - re-derive the layer-default table
#   net_hilight_style_remove  {idxs}  - delete rows by position;  net_hilight_style_show
#   net_hilight_apply {styledef} ?net...?  - apply a literal style to the selection / named nets
# (Editing the variable directly still works, but then you must call
# 'xschem update_net_hilight_style' yourself; a raw 'lset ... {}' replaces the WHOLE list.)
# See net_hilight_style_rc for an example.
# Once filled in (or set by you), the table is fixed and no longer tracks the active-layer
# set; net_hilight_style_reset (or set it to {} + update) re-derives the default.
set_ne net_hilight_style {}

# Has the user ever opened the net highlight style editor (Tools > Net highlight styles...)?
# 0 until the first open; while 0 the command palette shows the editor's entry in an attention
# color (see palette_refilter). Persisted as a harmless breadcrumb in
# USER_CONF_DIR/net_hilight_editor_seen (write_net_hilight_editor_seen), sourced at startup.
set_ne net_hilight_editor_seen 0

# Net-highlight animation (Pass 2a, blink). Global kill-switch: set to 0 to freeze all
# net-highlight animation (highlights render steady). When 1 (default), a highlighted net
# whose style has blink_ms>0 blinks at that period via a per-window self-rescheduling timer.
# A trace (see net_hilight_animate_changed) makes toggling this take effect immediately.
set_ne net_hilight_animate 1
# Register the write-trace AFTER the variable exists (set_ne above), so the initial set does
# not fire a redraw during interpreter startup before the drawing canvas is ready.
trace add variable net_hilight_animate write net_hilight_animate_changed

# every 0x#### hex data represents one 16 bit row of the 16x16 bit fill bitmap
# of the specified layer number.
set_ne pixdata(0) {
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
}
set_ne pixdata(1) {
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
}
set_ne pixdata(2) {
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
}
set_ne pixdata(3) {
  0x5555 0x0000 0xaaaa 0x0000 0x5555 0x0000 0xaaaa 0x0000
  0x5555 0x0000 0xaaaa 0x0000 0x5555 0x0000 0xaaaa 0x0000
}
set_ne pixdata(4) {
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
}
set_ne pixdata(5) {
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
}
set_ne pixdata(6) {
  0x0101 0x0000 0x0000 0x0000 0x1010 0x0000 0x0000 0x0000
  0x0101 0x0000 0x0000 0x0000 0x1010 0x0000 0x0000 0x0000
}
set_ne pixdata(7) {
  0x0000 0x8000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0200
  0x0000 0x0080 0x0000 0x0000 0x0000 0x0000 0x0000 0x0002
}
set_ne pixdata(8) {
  0x1111 0x0000 0x0000 0x0000 0x1111 0x0000 0x0000 0x0000
  0x1111 0x0000 0x0000 0x0000 0x1111 0x0000 0x0000 0x0000
}
set_ne pixdata(9) {
  0x0441 0x0000 0x1004 0x0000 0x4110 0x0000 0x0441 0x0000
  0x1004 0x0000 0x4110 0x0000 0x0441 0x0000 0x1004 0x0000
}
set_ne pixdata(10) {
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
  0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff 0xffff
}
set_ne pixdata(11) {
  0x1111 0x0000 0x4444 0x0000 0x1111 0x0000 0x4444 0x0000
  0x1111 0x0000 0x4444 0x0000 0x1111 0x0000 0x4444 0x0000
}
set_ne pixdata(12) {
  0x0404 0x0202 0x0101 0x8080 0x4040 0x2020 0x1010 0x0808
  0x0404 0x0202 0x0101 0x8080 0x4040 0x2020 0x1010 0x0808
}
set_ne pixdata(13) {
  0x1111 0x2222 0x4444 0x8888 0x1111 0x2222 0x4444 0x8888
  0x1111 0x2222 0x4444 0x8888 0x1111 0x2222 0x4444 0x8888
}
set_ne pixdata(14) {
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
}
set_ne pixdata(15) {
  0x4444 0x0000 0x0000 0x0000 0x4444 0x0000 0x0000 0x0000
  0x4444 0x0000 0x0000 0x0000 0x4444 0x0000 0x0000 0x0000
}
set_ne pixdata(16) {
  0x1111 0x0000 0x0000 0x0000 0x2222 0x0000 0x0000 0x0000
  0x4444 0x0000 0x0000 0x0000 0x8888 0x0000 0x0000 0x0000
}
set_ne pixdata(17) {
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
}
set_ne pixdata(18) {
  0x5555 0xaaaa 0x5555 0xaaaa 0x5555 0xaaaa 0x5555 0xaaaa
  0x5555 0xaaaa 0x5555 0xaaaa 0x5555 0xaaaa 0x5555 0xaaaa
}
set_ne pixdata(19) {
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
}
set_ne pixdata(20) {
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
}
set_ne pixdata(21) {
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
  0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000 0x0000
}


# for svg and pdf draw 20121108
regsub -all {"} $dark_colors  {} svg_colors
regsub -all {#} $svg_colors  {0x} svg_colors
regsub -all {"} $light_colors  {} ps_colors
regsub -all {#} $ps_colors  {0x} ps_colors
set_missing_colors_to_black
# read-only vars to store defaults (so we can switch to default colors)
set dark_colors_save $dark_colors
set light_colors_save $light_colors

set_ne tctx::colors $dark_colors
##### end set colors


# 20111005 added missing initialization of globals...
set_ne no_change_attrs 0
set_ne preserve_unchanged_attrs 0
set search_select 0

# 20111106 these vars are overwritten by caller with mktemp file names
if {$OS == "Windows"} {
  set filetmp $env(windir)/.tmp2
} else {
  set filetmp [pwd]/.tmp2
}

# flag bound to a checkbutton in symbol editprop form
# if set cell is copied when renaming it
set_ne copy_cell 0

load_recent_file
load_net_hilight_conf
# ASE-L simulator list: the simulators the user pointed at builds of their
# own, saved in USER_CONF_DIR/ase_simulators by ase::sim_write_conf. Sits with
# the other startup loaders because it has their lifetime: read once here,
# written back only from an explicit save. Issue 0931. ase.tcl is sourced far
# above, so the proc exists; it never throws, and a missing or damaged file
# just leaves the list empty.
#
# A WRITER WITH NO READER IS THE RECORDED WAY THIS GOES WRONG (issue 0925),
# which is why the suite greps this file for this call.
ase::sim_load_conf
# signal_browser_batch item 13: the waveform viewer's Location-bar raw history,
# read from its own store ($USER_CONF_DIR/raw_history) -- NEVER the recent-files
# list. Sits with the other two loaders because it has their lifetime: read once
# at startup, written back only from an ungated interactive load. wave_viewer.tcl
# is sourced unconditionally at :14376, so the proc exists here; it never throws
# (a corrupt store just leaves the dropdown empty).
wviewer::rawhist_load
# Tip-of-the-day quiz: the saved on/off choice and the answered list
# (USER_CONF_DIR/startup_quiz, USER_CONF_DIR/startup_quiz_done). Guarded because
# the `source` of startup_quiz.tcl is caught: after a failed one there is no proc.
if {[info commands ::startup_quiz::load_conf] ne {}} { startup_quiz::load_conf }
# schematic to preload in new windows 20090708
set_ne XSCHEM_START_WINDOW {}

set custom_token {lab}
set search_value {}
set search_exact 0
set search_case 1

# 20171005
set custom_label_prefix {}

###
### build Tk widgets
###
if { ( $OS== "Windows" || [string length [lindex [array get env DISPLAY] 1] ] > 0 ) && [info exists has_x]} {
  setup_toolbar
  # for hyperlink in about dialog
  eval  font create Underline-Font [ font actual TkDefaultFont ]
  font configure Underline-Font -underline true -size 24
  . configure -cursor left_ptr
  set_old_tk_fonts ;# for xschem compiled with old tcl-tk libs
  set infowindow_text {}
  infowindow

  build_widgets {}

  ##
  ## packing top windows (pack instructions) and event binding (bind instructions) done in proc pack_widgets
  ## executed by xinit.c after finalizing X initialization. This avoid potential race conditions
  ## like Configure or Expose events being generated before xschem being ready to handle them.
  ##

  # allow user to modify key bindings
  set_replace_key_binding

  # CIW auto-opens for every interactive session unless --nolog was given
  # (doc/claude/specs/action_logging.md decision 8; issue 0002 -- test runs pass --nolog
  # so short-lived windows don't leak WSLg ghost frames); closing it merely
  # withdraws the window
  ## issue 0658: guarded for the same reason the `source` of ciw.tcl is. This
  ## is the ONLY startup use of a ciw.tcl proc, it runs solely under
  ## [info exists has_x] -- i.e. in exactly the GUI session the user was in --
  ## and an uncaught `invalid command name "ciw_create"` here would take the
  ## whole startup down after the caught source had already saved it.
  if {![info exists cli_opt_nolog] || !$cli_opt_nolog} {
    if {[catch {ciw_create} ciw_create_err]} {
      xschem::notify_degraded_once "ciw_create failed: $ciw_create_err"
    }
  }

  # update
  # xschem windowid . ;# set icon for window
} ;# end if {[exists has_x]}

# read custom colors
if { [file exists ${USER_CONF_DIR}/colors] } {
  source ${USER_CONF_DIR}/colors
}

if { [llength $dark_colors] < $cadlayers || [llength $light_colors] < $cadlayers } {
  puts stderr { Warning: wrong number of configured layers in light_colors or dark_colors variables.}
}
if { $dark_colorscheme == 1} {
  set tctx::colors $dark_colors
} else {
  set tctx::colors $light_colors
}
regsub -all {"} $light_colors  {} ps_colors
regsub -all {#} $ps_colors  {0x} ps_colors
regsub -all {"} $tctx::colors {} svg_colors
regsub -all {#} $svg_colors {0x} svg_colors

if { $show_infowindow } { wm deiconify .infotext }

# xschem listen and bespice listen
setup_tcp_xschem
setup_tcp_bespice

# automatically build pathlist whenever XSCHEM_LIBRARY_PATH changes
trace add variable XSCHEM_LIBRARY_PATH write trace_set_vars
# trigger file_chooser update
trace add variable new_file_browser_depth write trace_set_vars
trace add variable new_file_browser_ext write trace_set_vars

# Cadence-compatible mode bundles in "Auto Join/Trim Wires": whenever cadence_compat
# is turned on -- from the Options menu, an rc file, or a startup --script -- also
# enable autotrim_wires. One-directional (turning cadence_compat off leaves
# autotrim_wires as the user set it). The trace covers values set AFTER this point
# (e.g. a --script); the explicit call below covers a value already set during
# startup (e.g. an rcfile sourced before this line).
proc cadence_compat_sync {args} {
  global cadence_compat autotrim_wires
  if {$cadence_compat == 1} { set autotrim_wires 1 }
}
trace add variable cadence_compat write cadence_compat_sync
cadence_compat_sync

# --- action-log stdin REPL (issue 0003) --------------------------------------
# The built-in Tcl/Tk stdin loop (Tk_MainEx StdinProc / Tcl_Main) evaluates
# piped-stdin commands with no log_action, so an automation session driven
# through `--pipe` used to leave a header-only log. The C loop offers no eval
# hook, so when stdin is a NON-TTY (pipe/fifo/redirect -- the automation
# channel) and the action log is open, take the channel over here, BEFORE
# Tk_MainEx runs (this file is sourced from Tcl_AppInit): dup fd 0, close the
# `stdin` channel, and immediately give the freed std-channel slot to the read
# end of a never-written pipe (Tcl hands the slot to the NEXT opened channel --
# without this a later schematic-file open would become "stdin" and Tk_MainEx
# would eval its CONTENT; /dev/null is no good either: Tcl_Main's stdin
# handler exits the process on EOF, killing headless --nogui sessions such as
# a --tcp_port server). Tk/Tcl then see a silent stdin and stand down; our
# loop serves the same read-eval semantics and records each complete command
# AFTER evaluation (ciw_exec pattern: raw on success, all-lines-commented
# '# failed:' on error, dedup-gated so self-logging `xschem <verb>`s are
# written once). Matching the native non-tty loop: errors go to stderr,
# results are not echoed. Interactive TTY consoles (tclreadline / native
# prompt) stay native and unlogged -- documented residual in issue 0003.
# `--script` files stay one-program-one-record by design (issue 0003 §NOT in
# scope): sourcing them never passes through here. KNOWN LIMIT: a stdin
# command that pumps a nested event loop (vwait/update) during which ANOTHER
# channel logs (e.g. a TCP command) sees the dedup flag set and suppresses its
# own line -- rare, and the concurrent command IS recorded.
proc stdin_repl_read {chan} {
  global stdin_repl_buf
  if {[catch {gets $chan line} n] || $n < 0} {
    if {[catch {eof $chan} e] || $e} { catch {fileevent $chan readable {}}; catch {close $chan} }
    return
  }
  append stdin_repl_buf $line \n
  if {![info complete $stdin_repl_buf]} return
  set cmd [string trimright $stdin_repl_buf \n]
  set stdin_repl_buf {}
  if {$cmd eq {}} return
  xschem log_action -reset
  script_text_in   ;# issue 1954: a line on the pipe is script text (xschem.tcl, already_open_by_hand)
  set rc [catch {uplevel #0 $cmd} res]
  script_text_out
  if {$rc} {
    catch {puts stderr $res}
    if {![xschem log_action -emitted]} {
      regsub -all {\n} $cmd "\n# " cmd   ;# comment EVERY line of a multi-line construct
      xschem log_action "# failed: $cmd"
    }
  } elseif {![xschem log_action -emitted]} {
    xschem log_action $cmd
  }
}
proc stdin_repl_setup {} {
  global tcl_platform stdin_repl_buf
  set stdin_repl_buf {}
  if {$tcl_platform(platform) ne {unix}} return         ;# /dev/fd dup is unix-only
  if {[catch {eof stdin} e] || $e} return                ;# detached / already closed
  if {![catch {chan configure stdin -mode}]} return      ;# a TTY: keep the native console
  if {[catch {xschem get actionlog_filename} lf] || $lf eq {}} return ;# --nolog: no behavior change
  if {[catch {open /dev/fd/0 r} chan]} return            ;# fresh dup of fd 0
  chan configure $chan -blocking 0 -buffering line
  close stdin
  # Adopt the freed stdin slot NOW with the read end of a never-written pipe
  # (write end parked in a global); see the header comment for why /dev/null
  # or a later file open in the slot would be fatal.
  catch {
    lassign [chan pipe] stdin_repl_slot_r ::stdin_repl_slot_w
    chan configure $stdin_repl_slot_r -blocking 0
  }
  fileevent $chan readable [list stdin_repl_read $chan]
}
stdin_repl_setup

