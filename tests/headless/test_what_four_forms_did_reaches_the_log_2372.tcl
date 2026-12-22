## test_what_four_forms_did_reaches_the_log_2372.tcl -- issue 2372: what four forms did
## reaches the session log.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_what_four_forms_did_reaches_the_log_2372
##
## WHAT THE USER MET. The key q with nothing selected, a text typed into the sheet's own
## property form, OK: the property changed and the session log held nothing. The same for a
## text evaluated in Tools > `Execute TCL command`, for a search made in Tools > `Search`
## (the log held the entry's command, which opens the form again) and for a tick in `Visible
## layers`. A log given again ended with the old property, without the wire, with another
## selection and other layers.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), started under `timeout`. The fixture is this suite's (a scratch folder).
##
## N  (every arm) the four writers called by hand in a second xschem with no display, and
##    the lines they leave given again with no display
## P  the sheet's own property: its form (OK, three steps with an undo, the Mode box, nothing
##    changed, Cancel, a read-only sheet, another tab in front, two more kinds of netlist) and
##    the external editor's road with a stand-in editor
## X  Tools > `Execute TCL command`
## S  Tools > `Search`
## L  View > Show/Hide > `Visible layers`
## Y  a text that brings another tab in front, after a text evaluated there
## D  the doors through Execute TCL command, beside the Command window
## W  a text evaluated, and a tick made, while a pick of the menu bar waits at its form
## E  one typed door pressed while the other waits at a form: a real click, a real key
## R  the logs of P, X, S, L, Y, D and W given again with a display, Q with none
## H  this suite leaves the test home and the X pointer as it found them
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set S [test_scratch four_forms_2372]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2372_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2372_WHY)] || $::env(A2372_WHY) eq {}} { return }
  set f [open $::env(A2372_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. Every second xschem has a home of
## its own inside its own folder, and this suite's own xschem keeps no window places. The
## listing is taken of a TEST home only; the top-level file `lane.display` is a whole
## regression's own (its display lane writes it while a suite runs) and is left out.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch { set f [open $p r] ; fconfigure $f -translation binary ; set h [format %08x [zlib crc32 [read $f]]] ; close $f }
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

# THE FIXTURE: a bench tbb.sch whose own property (the kind of a SPICE netlist) holds one
# line, with a resistor, a block x1 with its schematic, a second resistor and one rectangle on
# each of the layers 4 and 7 (what the engine lets an area take of them: `eng`); its own
# library list; a stand-in editor that writes one line into the file it is handed
set BASE {.param base=0}
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {$BASE}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}\nB 4 2000 -300 2100 -200 {}\nB 7 2400 -300 2500 -200 {}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE colib $FX"
wfile [file join $FX ed.sh] "#!/bin/sh\nprintf '%s' '.param ed=1' > \"\$1\""
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all), with a
# session log of its own in <folder>/logdir. Answers {status, report lines}.
set ::children {}
proc child {tag mode body} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home] ; file mkdir [file join $dir logdir]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set S {@S@} ; set ED [file join $fx ed.sh]
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
# (a report is one word of the file: a text of several lines stays whole)
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f [list $s] ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range $m 0 80] }
proc wl {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] } ; return $o }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
proc gained {n0} { set f [open [xschem get actionlog_filename] r] ; fconfigure $f -translation binary ; seek $f $n0 ; set t [read $f] ; close $f ; return $t }
# the lines of a text; those the Command window adds for a result or an error are left out
proc lines {t} { set o {} ; foreach l [split $t \n] { set l [string trim $l] ; if {$l ne {} && ![string match {#=*} $l] && ![string match {#!*} $l]} { lappend o $l } } ; return $o }
# the lines of a result, of an error and of printed text, and the other lines, each as the
# file holds it (a blank at a line's end is part of it)
proc outs {t} { set o {} ; foreach l [split $t \n] { if {[string match {#=*} $l] || [string match {#!*} $l]} { lappend o $l } } ; return $o }
proc asis {t} { set o {} ; foreach l [split $t \n] { if {$l ne {} && ![string match {#=*} $l] && ![string match {#!*} $l]} { lappend o $l } } ; return $o }
# what the rows read: the sheet's own property of three kinds and the sheet's mark; the
# wires; the selected devices; the switches of two layers; a setting and a variable
proc props {} { return [list [xschem get schprop] [xschem get schvhdlprop] [xschem get schverilogprop] [xschem get modified]] }
proc sel {} { set o {} ; catch {set o [lsort [xschem selected_set]]} ; return $o }
proc layers {} { set o {} ; foreach n {4 7} { set v ? ; catch {set v $::enable_layer($n)} ; lappend o $v } ; return $o }
proc misc {} { set c ? ; catch {set c [format %g $::cadsnap]} ; return [list $c [expr {[info exists ::a2372] ? $::a2372 : {}}]] }
proc state {} { return [list [props] [wl] [sel] [layers] [misc]] }
# what the ENGINE lets an area take of the two rectangles, the one on layer 4 and the one on
# layer 7 (a layer that is switched off in the engine gives none); the selection is put back
proc eng {} {
  set keep {} ; catch {set keep [xschem selected_set]}
  set o {}
  foreach {x1 x2} {1990 2110 2390 2510} {
    catch {xschem unselect_all}
    if {[catch {xschem select_inside $x1 -310 $x2 -190 replace}]} { lappend o ? } else { lappend o [xschem get lastsel] }
  }
  catch {xschem unselect_all}
  foreach i $keep { catch {xschem select instance $i} }
  return $o
}
# the fixture loaded anew: nothing selected, no wire, the sheet not marked, both layers shown
proc fresh {} {
  catch {xschem set_modify 0}
  xschem load [file join $::fx tbb.sch]
  catch {xschem unselect_all}
  catch { set ::enable_layer(4) 1 ; set ::enable_layer(7) 1 ; xschem enable_layers }
  catch {xschem set cadsnap 10}
  unset -nocomplain ::a2372 ::ran_to_end
  catch {xschem set_modify 0}
  update
}
set ::GUIC [expr {[info commands winfo] ne {}}]
set ::acted {}
if {$::GUIC} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { set m {} ; catch {set m [dict get $args -message]} ; lappend ::acted [list box $m] ; return ok }
  catch {rename ::ask_save ::ask_save_child}
  set ::save_answer no
  proc ::ask_save {args} { return $::save_answer }
  proc tops {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu}} { lappend o $w } } ; return [lsort $o] }
  proc newtops {} { set o {} ; foreach w [tops] { if {$w ni $::tops0 && [winfo ismapped $w]} { lappend o $w } } ; return $o }
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } else { catch {destroy $w} } }
  set ::came {}
  proc watch {} { foreach w [newtops] { lappend ::came [winfo name $w] ; catch {closew $w} } ; set ::watch [after 400 watch] }
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
    update
  }
  # THE SHEET'S OWN PROPERTY FORM, opened by the key q on the sheet with nothing selected.
  # `how`: ok (the text put in, OK), same (OK on the text as it stands), cancel (the text
  # put in, Cancel), mode (the text put in, the Mode box moved to the kind of a VHDL
  # netlist, then Cancel), other (a new tab made by the tab row's ` + `, which comes in
  # front, then the text put in and OK)
  proc form_wait {how text try} {
    if {![winfo exists .dialog.f1.b1] || ![winfo ismapped .dialog]} {
      if {$try < 40} { set ::form_timer [after 200 [list form_wait $how $text [incr try]]] } else { lappend ::acted noform }
      return
    }
    set ::form_timer [after 300 [list form_act $how $text]]
  }
  proc form_put {text} { .dialog.textinput delete 1.0 end ; .dialog.textinput insert 1.0 $text ; update }
  proc form_act {how text} {
    lappend ::acted [list [wm title .dialog] $tctx::selected_mode [.dialog.f1.b1 cget -state]]
    switch -- $how {
      ok     { form_put $text ; .dialog.f1.b1 invoke }
      same   { .dialog.f1.b1 invoke }
      cancel { form_put $text ; .dialog.f1.b2 invoke }
      mode   {
        form_put $text
        set tctx::selected_mode {Vhdl[G]} ; event generate .dialog.f1.r7 <<ComboboxSelected>> ; update
        lappend ::acted [list shows $tctx::selected_mode [.dialog.textinput get 1.0 {end - 1 chars}]]
        set ::form_timer [after 300 { .dialog.f1.b2 invoke }]
      }
      other  { lappend ::acted [list newtab [catch {.tabs.add invoke} e]] ; update ; form_put $text ; .dialog.f1.b1 invoke }
    }
  }
  proc form {how {text {}}} {
    catch {xschem unselect_all} ; update
    set ::form_timer [after 300 [list form_wait $how $text 0]]
    set guard [after 12000 { lappend ::acted guard ; catch {destroy .dialog} }]
    xschem callback .drw 2 50 50 113 0 0 0
    after cancel $guard ; after cancel $::form_timer ; update
  }
  # TOOLS > `Execute TCL command`: the entry picked; a text put in and Evaluate pressed
  proc tcl_open {} { set m .menubar.tools ; $m invoke [$m index {Execute TCL command}] ; update }
  proc tcl_eval {text} {
    if {![winfo exists .tclcmd.b.ok]} { tcl_open }
    .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 $text ; update
    .tclcmd.b.ok invoke ; update
  }
  # TOOLS > `Search`: the entry picked; `how`: ok (Select, the token `name`, the value, OK),
  # none (the same with a value no device has: the form comes again and is left), left
  # (Cancel at once)
  proc search_wait {value how try} {
    if {![winfo exists .dialog.but.ok] || ![winfo ismapped .dialog]} {
      if {$try < 40} { set ::s_timer [after 200 [list search_wait $value $how [incr try]]] } else { lappend ::acted noform }
      return
    }
    set ::s_timer [after 300 [list search_act $value $how]]
  }
  proc search_act {value how} {
    lappend ::acted [wm title .dialog]
    if {$how eq {left}} { .dialog.but.cancel invoke ; return }
    set ::search_select $::s_sel ; set ::search_exact $::s_exact
    .dialog.custom.e delete 0 end ; .dialog.custom.e insert 0 name
    .dialog.val.e delete 0 end ; .dialog.val.e insert 0 $value
    if {$how eq {none}} { set ::s_timer [after 700 [list search_wait {} left 0]] }
    .dialog.but.ok invoke
  }
  proc search {value how {sel 1} {exact 0}} {
    set ::s_sel $sel ; set ::s_exact $exact
    set m .menubar.tools
    set ::s_timer [after 300 [list search_wait $value $how 0]]
    set guard [after 12000 { lappend ::acted guard ; catch {destroy .dialog} }]
    set rc [catch {$m invoke [$m index Search]} e]
    after cancel $guard ; after cancel $::s_timer ; update
    return $rc
  }
  # VIEW > Show/Hide > `Visible layers`: the entry picked, a layer's box ticked, the window's OK
  proc layers_open {} { set m .menubar.view.show ; $m invoke [$m index {Visible layers}] ; update }
  proc tick {n} { if {![winfo exists .sl]} { layers_open } ; .sl.f0.f[expr {$n / 10}].cb$n invoke ; update }
  proc layers_close {} { catch {.sl.f1.ok invoke} ; update }
  # AN ENTRY OF THE MENU BAR PICKED WHOSE FORM WAITS WITH NO GRAB; while it waits `what` is
  # done (text: a text evaluated in Execute TCL command; tick: layer 7 ticked in Visible
  # layers), then the form is left by its Cancel, the button `cancel`
  proc inner_wait {cancel what try} {
    if {![winfo exists $cancel] || ![winfo ismapped [winfo toplevel $cancel]]} {
      if {$try < 40} { set ::i_timer [after 200 [list inner_wait $cancel $what [incr try]]] } else { lappend ::acted noform }
      return
    }
    set ::i_timer [after 300 [list inner_act $cancel $what]]
  }
  proc inner_act {cancel what} {
    lappend ::acted [wm title [winfo toplevel $cancel]]
    foreach w $what {
      switch -- $w {
        text { tcl_eval {set ::a2372 3} }
        tick { tick 7 }
      }
    }
    $cancel invoke
  }
  proc pick_inside {menu label cancel what} {
    set m .menubar.$menu
    set ::i_timer [after 300 [list inner_wait $cancel $what 0]]
    set guard [after 12000 { lappend ::acted guard ; catch {destroy .dialog} ; catch {destroy .load} }]
    set rc [catch {$m invoke [$m index $label]} e]
    after cancel $guard ; after cancel $::i_timer ; update
    return $rc
  }
  catch {ciw_create} ; update
}
# one step of a session on the fixture loaded anew: `before` is carried out first and is no
# part of what is read; the lines the log gained are reported with what the rows read and
# with what the engine lets an area take, and kept as a log of their own with one more line
# (the line right after the last line gained), which says that a replay came to its end
proc step {name script {before {}} {after {}}} {
  fresh
  if {$::GUIC} { set ::tops0 [tops] }
  catch {uplevel #0 $before} ; update
  set ::acted {}
  set n0 [log_size]
  set rc [catch {uplevel #0 $script} e]
  update
  set t [gained $n0]
  wfile [file join $::d $name.log] "[string trimright $t \n]\nset ::ran_to_end $name"
  rep [list s $name [expr {$rc ? [string range $e 0 80] : 0}] $::acted [lines $t] {*}[state] [eng] [outs $t] [asis $t]]
  catch {uplevel #0 $after} ; update
}
# logs given again, one after the other, on the fixture loaded anew, through the door's
# runner: {name; what the runner answered (1: it ran to the last line); whether the last
# line was reached; what the rows read; the sheet's property and the wires after one undo;
# what the engine lets an area take, read before that undo; the windows that came}
proc again_all {files} {
  foreach p $files {
    set name [file rootname [file tail $p]]
    fresh
    if {$::GUIC} { set ::tops0 [tops] ; set ::came {} ; set ::watch [after 400 watch] }
    set rc [catch {replay_action_log_run $p} r]
    if {$::GUIC} { after cancel $::watch }
    update
    set a [list r $name [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $name}] {*}[state]]
    set e_ [eng]
    catch {xschem undo} ; update
    rep [concat $a [list [lindex [props] 0] [wl] $e_ [expr {[info exists ::came] ? $::came : {}}]]]
  }
}
xschem load [file join $fx tbb.sch]
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode ne {gui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 200 [info nameofexecutable]
  if {$mode ne {gui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC --logdir [file join $dir logdir]
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [rbin [file join $dir report.txt]] ; llength $rep}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-900 end]"
  return [list $st $rep]
}
# of a child's report: a step's line and a replay's line, from the element `from` on
proc s_of {r name {from 2} {to end}} { foreach l [lindex $r 1] { if {[lindex $l 0] eq {s} && [lindex $l 1] eq $name} { return [lrange $l $from $to] } } ; return {no report} }
proc r_of {r name {from 2} {to end}} { foreach l [lindex $r 1] { if {[lindex $l 0] eq {r} && [lindex $l 1] eq $name} { return [lrange $l $from $to] } } ; return {no report} }
proc seg {tag name} { return [file join $::S $tag $name.log] }

# THE TEXTS AND THE LINES THEY LEAVE
set T ".param zz=1\n.param yy=2"
proc three {kind text} { return [list {xschem push_undo} {xschem set_modify 1} {*}[split [list xschem set $kind $text] \n]] }
set W1 {0 -1000 100 -1000} ; set W2 {0 -1100 100 -1100} ; set W3 {0 -1300 100 -1300}
set CFAIL "if {1} \{\n  error boom\n  xschem wire 0 -1200 100 -1200\n\}"
set CFAILED [list "# failed: if {1} \{" {#   error boom} {#   xschem wire 0 -1200 100 -1200} "# \}"]
set TICKS [list {set enable_layer(4) 0} {xschem enable_layers} {set enable_layer(4) 1} {xschem enable_layers} {set enable_layer(7) 0} {xschem enable_layers}]

## N (every arm): the four writers called by hand where no display is, and their lines given again
set rn [child n1 nogui [string map [list @T@ $T] {
step n_prop { sheet_prop_write schprop {@T@} }
step n_tcl  { tclcmd_log_end [tclcmd_log_begin] 0 "\n xschem wire 0 -1100 100 -1100\n" ; tclcmd_log_end [tclcmd_log_begin] 1 "error boom\nxschem wire 0 -1200 100 -1200" }
step n_srch { property_search_line regex 1 name R1 }
step n_tick { set ::enable_layer(7) 0 ; select_layers_tick 7 }
step n_out  { xschem log_action -result "a\\" ; xschem log_action -error "b\\\nc\\\\" ; xschem log_action -result "d\\\n" }
step n_eb   { tclcmd_log_end [tclcmd_log_begin] 0 "set ::a2372 abc\\ \n" ; tclcmd_log_end [tclcmd_log_begin] 0 "set ::b2372 a\\ \\\n" }
# lines with a carriage return, each kind twice: with the log written as it is, and with the
# log written in the system's encoding (the writer has a branch of its own for that)
foreach {x enc} {{} utf-8 x iso8859-1} {
  step n_bcr$x { xschem log_action -error "x\\\r\nz" ; xschem log_action -result "a\\\r" } "set ::enc0 \[encoding system\] ; encoding system $enc" { encoding system $::enc0 }
  step n_cr$x  { xschem log_action -result "a\rset ::a2372 cr" ; xschem log_action -error "b\rset ::a2372 er\rset ::a2372 e2" } "set ::enc0 \[encoding system\] ; encoding system $enc" { encoding system $::enc0 }
}
leave
}]]
check "N1-2372 THE WRITER OF THE SHEET'S OWN PROPERTY, CALLED BY HAND WHERE NO DISPLAY IS: the undo point, the sheet's mark and the property are carried out and written as lines in that order, a text of two lines as one word ({raised; -; the lines; the property of three kinds and the mark})" \
  [list [lindex $rn 0] [s_of $rn n_prop 2 5]] [list 0 [list 0 {} [three schprop $T] [list $T {} {} 1]]]
check "N2-2372 THE OTHER THREE WRITERS, CALLED BY HAND WHERE NO DISPLAY IS: an evaluated text as its line, cut at its ends, and a text that raised as a comment as a whole; a search as the engine's command of it; a tick as the layer's switch and the engine's command (the lines of each)" \
  [list [s_of $rn n_tcl 2 4] [s_of $rn n_srch 2 4] [s_of $rn n_tick 2 4]] \
  [list [list 0 {} [list {xschem wire 0 -1100 100 -1100} {# failed: error boom} {# xschem wire 0 -1200 100 -1200}]] [list 0 {} [list {xschem search regex 1 name R1}]] [list 0 {} [list {set enable_layer(7) 0} {xschem enable_layers}]]]
set HAND [file join $S hand.log]
wfile $HAND "[join [three schprop $T] \n]\nxschem wire 0 -1100 100 -1100\nxschem search regex 1 name R1\nset enable_layer(7) 0\nxschem enable_layers\nset ::ran_to_end hand"
set rh [child h1 nogui "again_all {[list $HAND]}\nleave"]
check "N3-2372 THE LINES OF THE FOUR, WRITTEN BY HAND, GIVEN AGAIN WHERE NO DISPLAY IS: the property reads the text and the sheet is marked, the wire is drawn, R1 is selected, layer 7 is off; one undo after it takes back the wire and leaves the property ({answer; the last line reached; property and mark; wires; selection; layers 4 and 7}; {the property and the wires after one undo})" \
  [list [lindex $rh 0] [r_of $rh hand 2 7] [r_of $rh hand 9 10]] [list 0 [list 1 1 [list $T {} {} 1] [list $W2] R1 {1 0}] [list $T {}]]
check "N4-2372 A LINE OF A RESULT, OF AN ERROR OR OF PRINTED TEXT THAT ENDS IN AN ODD NUMBER OF BACKSLASHES HAS ONE BLANK AFTER IT, a line that ends in two has none (the engine's writer of those lines, called by hand where no display is: a result `a` and a backslash; an error of two lines, the first with one backslash at its end and the second with two; a result that ends in a backslash and a line end); A TEXT OF Execute TCL command THAT ENDS IN AN ESCAPED BLANK KEEPS IT, also where a backslash on its own follows the blank (the lines as the file holds them)" \
  [list [s_of $rn n_out 11 11] [s_of $rn n_eb 12 12]] [list [list [list "#= a\\ " "#! b\\ " "#! c\\\\" "#= d\\ "]] [list [list "set ::a2372 abc\\ " "set ::b2372 a\\ "]]]
set rh2 [child h2 nogui "again_all {[list [seg n1 n_out] [seg n1 n_eb] [seg n1 n_bcr] [seg n1 n_cr] [seg n1 n_bcrx] [seg n1 n_crx]]}\nleave"]
check "N5-2372 THOSE LINES GIVEN AGAIN WHERE NO DISPLAY IS: the line right after each runs (no comment and no text takes it), and the variable reads the value with its blank ({answer; the last line reached} of each; the variable)" \
  [list [lindex $rh2 0] [r_of $rh2 n_out 2 3] [r_of $rh2 n_eb 2 3] [lindex [r_of $rh2 n_eb 8 8] 0 1]] [list 0 {1 1} {1 1} {abc }]
set CRL [list "#! x\\ \r" "#! z" "#= a\\ \r"] ; set CRB [list "#= a\r#= set ::a2372 cr" "#! b\r#! set ::a2372 er\r#! set ::a2372 e2"]
check "N6-2372 A CARRIAGE RETURN ENDS A LINE FOR THE LOG'S READER: a line of a result or of an error that ends in a backslash and a carriage return has the blank between the two, and after a bare carriage return inside such a text the line's prefix is written again (the engine's writer called by hand where no display is: an error whose first line ends in a backslash, a carriage return and a line end, then a result of `a`, a backslash and a carriage return; a result and an error with a command after each bare carriage return); the same where the log is written in the system's encoding ({the lines as the file holds them} of the two, written as it is; the same two in the system's encoding)" \
  [list [s_of $rn n_bcr 11 11] [s_of $rn n_cr 11 11] [s_of $rn n_bcrx 11 11] [s_of $rn n_crx 11 11]] [list [list $CRL] [list $CRB] [list $CRL] [list $CRB]]
check "N7-2372 THOSE LINES GIVEN AGAIN WHERE NO DISPLAY IS: the line right after the backslash and the carriage return runs, and nothing that stands after a bare carriage return runs ({answer; the last line reached} of the four; the variable the commands after a carriage return would set, after each of the two logs that hold them)" \
  [list [r_of $rh2 n_bcr 2 3] [r_of $rh2 n_cr 2 3] [r_of $rh2 n_bcrx 2 3] [r_of $rh2 n_crx 2 3] [lindex [r_of $rh2 n_cr 8 8] 0 1] [lindex [r_of $rh2 n_crx 8 8] 0 1]] [list {1 1} {1 1} {1 1} {1 1} {} {}]

if {!$GUI} {
  puts "skip: P-2372 X-2372 S-2372 L-2372 Y-2372 D-2372 W-2372 E-2372 R-2372 Q-2372 the four forms driven in a second xschem on the display, and their logs given again (no display: a form is the display's)"
} elseif {[catch {
  ## P: the sheet's own property
  set rp [child p1 gui [string map [list @T@ $T] {
step ok     { form ok {@T@} }
step three  { ciw_type {xschem wire 0 -1000 100 -1000} ; form ok {@T@} ; ciw_type {xschem undo} }
step mode   { form mode {.param mm=3} }
step same   { form same }
step cancel { form cancel {.param cc=4} }
step ro     { form cancel {.param rr=5} } { xschem set readonly 1 } { xschem set readonly 0 }
step ed     { xschem edit_vi_prop } { set ::editor [list sh $::ED] }
step vhdl   { form ok {-- vv=6} } { xschem set netlist_type vhdl } { xschem set netlist_type spice }
step vlog   { form ok {// ww=8} } { xschem set netlist_type verilog } { xschem set netlist_type spice }
rep [list end $::bgerrs]
leave
}]]
  set FORM {{Text input} {Spice[S]} normal}
  check "P1-2372 THE SHEET'S OWN PROPERTY THROUGH ITS FORM, a text of two lines and OK: the log holds the undo point, the sheet's mark and the property of the kind the form showed, in that order ({raised; the form; the lines; the property of three kinds and the mark})" \
    [list [lindex $rp 0] [s_of $rp ok 2 5]] [list 0 [list 0 [list $FORM] [three schprop $T] [list $T {} {} 1]]]
  check "P2-2372 THREE STEPS: a wire typed, the form with a text and OK, one undo typed: the log holds the wire, the three lines and the undo, and the session ends with the wire and the property it began with ({the lines; the property; the wires})" \
    [list [s_of $rp three 4 4] [lindex [s_of $rp three 5 5] 0 0] [s_of $rp three 6 6]] \
    [list [list [list {xschem wire 0 -1000 100 -1000} {*}[three schprop $T] {xschem undo}]] $BASE [list [list $W1]]]
  check "P3-2372 THE MODE BOX MOVED ONCE WITH A CHANGED TEXT, THEN CANCEL: the write made at the change stands with its three lines, of the kind that was shown first; the form then showed the other kind's text and no line names that kind ({the form, what it showed after the change; the lines; the properties and the mark})" \
    [s_of $rp mode 3 5] [list [list $FORM {shows {Vhdl[G]} {}}] [three schprop {.param mm=3}] [list {.param mm=3} {} {} 1]]
  check "P4-2372 NOTHING CHANGED AND OK; A TEXT PUT IN AND CANCEL; A TEXT PUT IN ON A READ-ONLY SHEET (its OK is off): no line, the property and the mark as they were ({the form; the lines; the properties and the mark} of each)" \
    [list [s_of $rp same 3 5] [s_of $rp cancel 3 5] [s_of $rp ro 3 5]] \
    [list [list [list $FORM] {} [list $BASE {} {} 0]] [list [list $FORM] {} [list $BASE {} {} 0]] [list [list {{Text input} {Spice[S]} disabled}] {} [list $BASE {} {} 0]]]
  check "P5-2372 THE EXTERNAL EDITOR'S ROAD, with a stand-in editor that writes one line: the same three lines, written by the engine ({raised; -; the lines; the properties and the mark})" \
    [s_of $rp ed 2 5] [list 0 {} [three schprop {.param ed=1}] [list {.param ed=1} {} {} 1]]
  check "P6-2372 TWO MORE KINDS OF NETLIST, VHDL and Verilog: the form shows the sheet's kind and the third line names that kind's property ({the form; the lines; the properties and the mark} of each)" \
    [list [s_of $rp vhdl 3 5] [s_of $rp vlog 3 5]] \
    [list [list [list {{Text input} {Vhdl[G]} normal}] [three schvhdlprop {-- vv=6}] [list $BASE {-- vv=6} {} 1]] [list [list {{Text input} {Verilog[V]} normal}] [three schverilogprop {// ww=8}] [list $BASE {} {// ww=8} 1]]]
  set ro [child o1 gui {
if {![winfo exists .tabs.add]} { catch {setup_tabbed_interface} ; update }
set n0 [log_size] ; set ::acted {}
form other {.param oo=7}
set front [xschem get current_win_path] ; set there [lindex [props] 0]
xschem new_schematic switch .drw ; update
rep [list other [lindex $::acted 0] [lindex $::acted 1] [expr {$front ne {.drw}}] [lsearch -all -inline -glob [lines [gained $n0]] {xschem set sch*}] [lsearch -all -inline -glob [lines [gained $n0]] {xschem push_undo}] $there [lindex [props] 0]]
leave
}]
  check "P7-2372 ANOTHER TAB IN FRONT AT OK (the tab row's ` + ` pressed while the form waits): the write is held back, nothing is written and no line of a property or of an undo point is in the log ({the form; the new tab; whether another tab was in front after OK; the lines of a property; of an undo point; the new tab's property; this sheet's property})" \
    [list [lindex $ro 0] [lrange [lindex [lindex $ro 1] 0] 1 end]] [list 0 [list $FORM {newtab 0} 1 {} {} {} $BASE]]

  ## X, S, L: the three windows beside
  set rx [child x1 gui [string map [list @CFAIL@ $CFAIL] {
step t_open { tcl_open }
step t_wire { tcl_eval {xschem wire 0 -1100 100 -1100} } { tcl_open }
step t_fail { tcl_eval {@CFAIL@} }
step t_self { tcl_eval {xschem set cadsnap 20} }
step t_two  { tcl_eval "set ::a2372 5\nxschem wire 0 -1300 100 -1300" }
catch {destroy .tclcmd} ; update
step s_ok   { search R1 ok }
step s_none { search ZZ9 none }
step s_left { search {} left }
step l_open { layers_open } {} { layers_close }
step l_tick { tick 4 ; tick 4 ; tick 7 } { layers_open } { layers_close }
rep [list end $::bgerrs]
leave
}]]
  check "X1-2372 TOOLS > `Execute TCL command`, a wire's command evaluated: the log holds the command, the wire is drawn ({raised; -; the lines; -; the wires})" \
    [list [lindex $rx 0] [s_of $rx t_wire 2 6]] [list 0 [list 0 {} [list {xschem wire 0 -1100 100 -1100}] [list $BASE {} {} 1] [list $W2]]]
  check "X2-2372 A TEXT OF SEVERAL LINES THAT RAISES is a comment as a whole and draws nothing; A COMMAND THAT WRITES ITS OWN LINE leaves that line once; TWO COMMANDS ON TWO LINES leave both ({the lines; the wires} of each; the setting and the variable after the last two)" \
    [list [s_of $rx t_fail 4 4] [s_of $rx t_fail 6 6] [s_of $rx t_self 4 4] [lindex [s_of $rx t_self 9 9] 0 0] [s_of $rx t_two 4 4] [s_of $rx t_two 6 6] [lindex [s_of $rx t_two 9 9] 0 1]] \
    [list [list $CFAILED] {{}} {{{xschem set cadsnap 20}}} 20 [list [list {set ::a2372 5} {xschem wire 0 -1300 100 -1300}]] [list [list $W3]] 5]
  check "X3-2372 THE OPENINGS' OWN LINES: the entry `Execute TCL command` leaves its command and `Visible layers` its two, as they did; a Search left by Cancel leaves the comment of a door that did nothing (issue 2373) ({the lines} of each)" \
    [list [s_of $rx t_open 4 4] [s_of $rx l_open 4 4] [s_of $rx s_left 3 4]] [list {tclcmd} {{select_layers {xschem redraw}}} [list Search [list {# declined: property_search}]]]
  check "S1-2372 TOOLS > `Search`, Select, the token `name`, the value R1, OK: the log holds the engine's command of that search and no line that opens the form; R1 is selected ({raised; the form; the lines; -; -; the selection})" \
    [s_of $rx s_ok 2 7] [list 0 Search [list {xschem search regex 1 name R1}] [list $BASE {} {} 0] {} R1]
  check "S2-2372 A SEARCH THAT FINDS NOTHING: the box says so, the form comes again and is left; the log holds the search that was made and no line that opens the form ({the form, the box, the form again; the lines; -; -; the selection})" \
    [s_of $rx s_none 3 7] [list [list Search {box {Not found.}} Search] [list {xschem search regex 1 name ZZ9}] [list $BASE {} {} 0] {} {}]
  check "L1-2372 `Visible layers`, layer 4 ticked off and on, layer 7 ticked off: each tick leaves the layer's switch with the value it left and the engine's command ({the lines; the two switches})" \
    [list [s_of $rx l_tick 4 4] [s_of $rx l_tick 8 8]] [list [list $TICKS] {{1 0}}]
  check "L2-2372 THE ENGINE TOOK THE TICKS OVER: after those ticks an area takes the rectangle on layer 4 and not the one on layer 7 (what the engine lets an area take of the two)" \
    [s_of $rx l_tick 10 10] {{1 0}}

  ## Y: two tabs. A text evaluated in the second tab, then, with the first tab in front, a
  ## text that brings the second tab in front: the log holds the text that was evaluated
  set TWO {
if {![winfo exists .tabs.add]} { catch {setup_tabbed_interface} ; update }
xschem new_schematic create {} [file join $fx blk.sch] ; update
set W2 {} ; foreach {w_ n_} [xschem tab_list] { if {$w_ ne {.drw}} { set W2 $w_ } }
xschem new_schematic switch .drw ; update
# the tab in front, the wires of the first tab and of the second, the variable
proc tabs_state {} {
  set front [xschem get current_win_path] ; set o {}
  foreach w [list .drw $::W2] { xschem new_schematic switch $w ; update ; lappend o [wl] }
  xschem new_schematic switch $front ; update
  return [list $front {*}$o [expr {[info exists ::a2372] ? $::a2372 : {}}]]
}
}
  set YB $TWO ; append YB {
tcl_open
set n0 [log_size]
ciw_type "xschem new_schematic switch $W2"
tcl_eval {xschem wire 0 -400 100 -400}
ciw_type {xschem new_schematic switch .drw}
tcl_eval "xschem new_schematic switch $W2\nset ::a2372 7"
set t [gained $n0]
wfile [file join $d tabs.log] "[string trimright $t "\n"]\nset ::ran_to_end tabs"
rep [list tabs $W2 [lines $t] {*}[tabs_state]]
# a door behind a tab switch: with the first tab in front again, a text of three commands
# (the second tab in front, `xschem load` with its form left, a variable set)
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { return {} }
catch {xschem set_modify 0}
ciw_type {xschem new_schematic switch .drw}
set n1 [log_size]
tcl_eval "xschem new_schematic switch $W2\nxschem load\nset ::a2372 9"
rep [list door [lines [gained $n1]] {*}[tabs_state]]
rep [list end $::bgerrs]
leave
}
  set ry [child y1 gui $YB]
  set SW2 {xschem new_schematic switch .x1.drw}
  set WT {0 -400 100 -400}
  check "Y1-2372 A TEXT THAT BRINGS ANOTHER TAB IN FRONT, AFTER A TEXT EVALUATED THERE (the Command window: the second tab in front; Execute TCL command: a wire; the Command window: the first tab in front; Execute TCL command: a text of two lines, the second tab in front and a variable set): the log holds each line once and the last text as it was evaluated, not the text that was evaluated in the other tab ({raised; the second tab; the lines; the tab in front; the wires of the first tab; of the second; the variable})" \
    [list [lindex $ry 0] [lindex [lindex $ry 1] 0]] \
    [list 0 [list tabs .x1.drw [list $SW2 "xschem wire $WT" {xschem new_schematic switch .drw} $SW2 {set ::a2372 7}] .x1.drw {} [list $WT] 7]]
  check "Y3-2372 A DOOR BEHIND A TAB SWITCH (with the first tab in front again, a text of three commands: the second tab in front, `xschem load` with its form left, a variable set): the door reads the text of its own evaluation, not the text last evaluated in the tab that came in front: the switch's line, the comment of the door that did nothing, the variable's line ({the lines; the tab in front; the variable})" \
    [list [lindex [lindex $ry 1] 1 1] [lindex [lindex $ry 1] 1 2] [lindex [lindex $ry 1] 1 end]] [list [list $SW2 {# declined: xschem load} {set ::a2372 9}] .x1.drw 9]
  set ryr [child y2 gui "$TWO
set ::tops0 \[tops\] ; set ::came {} ; set ::watch \[after 400 watch\]
set rc \[catch {replay_action_log_run {[seg y1 tabs]}} r\]
after cancel \$::watch ; update
rep \[list tabs \[expr {\$rc ? {raised} : \$r}\] \[expr {\[info exists ::ran_to_end\] && \$::ran_to_end eq {tabs}}\] {*}\[tabs_state\]\]
leave"]
  check "Y2-2372 THAT LOG GIVEN AGAIN IN A SECOND XSCHEM WITH THE SAME TWO TABS: it runs to its last line and ends as the session: the second tab in front, no wire in the first tab, the one wire in the second, the variable set ({answer; the last line reached; the tab in front; the wires of the first tab; of the second; the variable})" \
    [list [lindex $ryr 0] [lindex [lindex $ryr 1] 0]] [list 0 [list tabs 1 1 .x1.drw {} [list $WT] 7]]

  ## D: the doors through Execute TCL command, each beside the same line typed in the
  ## Command window: a door that asked and was given up is no live line through either
  set rd [child d1 gui [string map [list @LOG@ [seg x1 t_wire]] {
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { return {} }
set ::save_answer {}
foreach {n text before} [list clear {xschem clear schematic} {xschem set_modify 1} \
                              load {xschem load} {} \
                              reload {xschem reload} {xschem set_modify 1} \
                              two "xschem load\nxschem wire 0 -700 100 -700" {} \
                              desc {xschem descend -inst R1} {}] {
  step d_$n [list tcl_eval $text] "tcl_open ; $before"
  step c_$n [list ciw_type $text] $before
}
# a form called by a text: the window that comes is closed by its window's close (leave),
# or its one value is typed and OK pressed (ok)
proc f_wait {how try} {
  set n [newtops]
  if {![llength $n]} {
    if {$try < 40} { set ::f_timer [after 200 [list f_wait $how [incr try]]] } else { lappend ::acted noform }
    return
  }
  lappend ::acted [wm title [lindex $n 0]]
  if {$how eq {ok}} { .dialog.f1.e delete 0 end ; .dialog.f1.e insert 0 6 ; .dialog.f2.ok invoke } else { closew [lindex $n 0] }
}
proc form_from {door how text} {
  set ::tops0 [tops]
  set ::f_timer [after 400 [list f_wait $how 0]]
  set guard [after 12000 { lappend ::acted guard ; foreach w_ [newtops] { catch {destroy $w_} } }]
  if {$door eq {d}} { tcl_eval $text } else { ciw_type $text }
  after cancel $guard ; after cancel $::f_timer ; update
}
foreach {n text} [list hdr update_schematic_header rel action_reload col change_color srch property_search sym {make_symbol_dialog [xschem get schname]}] {
  step fd_$n [list form_from d leave $text] tcl_open
  step fc_$n [list form_from c leave $text]
}
step id_ok [list form_from d ok {input_line {a value} {set ::a2372}}] tcl_open
step ic_ok [list form_from c ok {input_line {a value} {set ::a2372}}]
step id_left [list form_from d leave {input_line {a value} {set ::a2372}}] tcl_open
step ic_left [list form_from c leave {input_line {a value} {set ::a2372}}]
step d_stale { tcl_eval {xschem wire 0 -900 100 -900} } { tcl_open ; catch {typed_line_declined} ; set ::door_typed_rest [list {set ::a2372 8}] }
step d_rep [list tcl_eval {replay_action_log_run @LOG@}] tcl_open
step c_rep [list ciw_type {replay_action_log_run @LOG@}]
step d_rest [list tcl_eval "xschem load\nxschem set cadsnap 20"] tcl_open
step c_rest [list ciw_type "xschem load\nxschem set cadsnap 20"]
# a question of an earlier command of the text answered No, then a door given up or a form
# of no door left, through each
foreach {n text} [list rl "xschem reload\nxschem load" wrl "xschem wire 0 -700 100 -700\nxschem reload\nxschem load" \
                       wcl "xschem wire 0 -700 100 -700\nxschem clear schematic" cll "xschem clear schematic\nxschem load"] {
  step d_$n [list tcl_eval $text] {tcl_open ; xschem set_modify 1}
  step c_$n [list ciw_type $text] {xschem set_modify 1}
}
step fd_rs [list form_from d leave "xschem reload\nproperty_search"] {tcl_open ; xschem set_modify 1}
step fc_rs [list form_from c leave "xschem reload\nproperty_search"] {xschem set_modify 1}
# the sheet's own property form (`xschem edit_prop` with nothing selected) and the Search
# form, each answered inside a typed text after a wire's command, through each; the sheet's
# form with a command typed behind it, and with its Mode box moved before it is left
proc form_typed {door how text typed} {
  catch {xschem unselect_all} ; update
  set ::form_timer [after 300 [list form_wait $how $text 0]]
  set guard [after 12000 { lappend ::acted guard ; catch {destroy .dialog} }]
  if {$door eq {d}} { tcl_eval $typed } else { ciw_type $typed }
  after cancel $guard ; after cancel $::form_timer ; update
}
proc srch_typed {door typed} {
  set ::s_sel 1 ; set ::s_exact 0
  set ::s_timer [after 300 [list search_wait R1 ok 0]]
  set guard [after 12000 { lappend ::acted guard ; catch {destroy .dialog} }]
  if {$door eq {d}} { tcl_eval $typed } else { ciw_type $typed }
  after cancel $guard ; after cancel $::s_timer ; update
}
set WSP "xschem wire 0 -700 100 -700\nxschem edit_prop"
step d_wsp  [list form_typed d ok {.param w=1} $WSP] tcl_open
step c_wsp  [list form_typed c ok {.param w=1} $WSP]
step d_wsps [list form_typed d ok {.param w=1} "$WSP\nset ::a2372 5"] tcl_open
step d_wspm [list form_typed d mode {.param w=1} $WSP] tcl_open
step d_wsr  [list srch_typed d "xschem wire 0 -700 100 -700\nproperty_search"] tcl_open
step c_wsr  [list srch_typed c "xschem wire 0 -700 100 -700\nproperty_search"]
# the comment of a WHOLE text whose question was given up (`xschem reload` answered No):
# line ends of a carriage return and a line feed; a carriage return inside a word; a text
# that ends in a backslash and answers nothing; through each
foreach {n text} [list crl "xschem wire 0 -700 100 -700\r\nxschem reload\r\n" hcr "xschem reload\nset ::b2372 \"a\rset ::a2372 cr\"" ebs "xschem reload\nunset -nocomplain \\"] {
  step d_$n [list tcl_eval $text] {tcl_open ; xschem set_modify 1}
  step c_$n [list ciw_type $text] {xschem set_modify 1}
}
# a LIVE typed text with a carriage return that no line feed follows (one command for Tcl):
# a wire's command and `xschem reload`; a note and `xschem reload`; the same wire's text typed
# after `xschem load` whose chooser is left; and two commands with the pair between them
foreach {n text before} [list wcr "xschem wire 0 -700 100 -700\rxschem reload" {xschem set_modify 1} \
                              ncr "# a note\rxschem reload" {xschem set_modify 1} \
                              lcr "xschem load\nxschem wire 0 -700 100 -700\rxschem reload" {} \
                              pcr "set ::a2372 1\r\nset ::b2372 2" {}] {
  step d_$n [list tcl_eval $text] "tcl_open ; $before"
  step c_$n [list ciw_type $text] $before
}
# the commands typed BEFORE a door that is given up, with a carriage return that no line feed
# follows: the wire's text and then `xschem clear schematic` with `save file?` left by Cancel;
# the same and then `xschem load` with `save file?` answered No and its chooser left; and two
# commands and the door with the pair between them
foreach {n text ans} [list bcr "xschem wire 0 -700 100 -700\rxschem reload\nxschem clear schematic" {} \
                           bch "xschem wire 0 -700 100 -700\rxschem reload\nxschem load" no \
                           bpc "set ::a2372 1\r\nset ::b2372 2\r\nxschem load" {}] {
  step d_$n [list tcl_eval $text] "tcl_open ; set ::save_answer {$ans}" {set ::save_answer {}}
  step c_$n [list ciw_type $text] "set ::save_answer {$ans}" {set ::save_answer {}}
}
# a carriage return inside the DOOR's own command, the door answered Yes: on a copy of the
# fixture that is this session's own, which the Yes saves (the fixture itself is not written)
set OWNSHEET {file copy -force [file join $::fx tbb.sch] [file join $::d own.sch] ; xschem load [file join $::d own.sch] ; set ::save_answer yes}
step d_ocr [list tcl_eval "xschem wire 0 -700 100 -700\nxschem clear\rschematic"] "tcl_open ; $OWNSHEET" {set ::save_answer {}}
step c_ocr [list ciw_type "xschem wire 0 -700 100 -700\nxschem clear\rschematic"] $OWNSHEET {set ::save_answer {}}
# four more forms through Execute TCL command, each answered: the precision (the menu entry's
# own command), the netlist folder (a stand-in chooser), the dim factor, the compare (a
# stand-in chooser); the compare is the last step
catch {rename ::tk_chooseDirectory ::tk_chooseDirectory_child} ; proc ::tk_chooseDirectory {args} { return [file join $::d nets] }
step q_prec [list form_from d ok {set_ev_precision [input_line "Enter precision (int 1-71):" {} $ev_precision]}] tcl_open
step q_ndir { tcl_eval {set_netlist_dir 1} } { tcl_open ; set ::local_netlist_dir 0 }
proc dim_act {try} {
  if {![winfo exists .dim.scale]} { if {$try < 40} { set ::f_timer [after 200 [list dim_act [incr try]]] } else { lappend ::acted noform } ; return }
  lappend ::acted [wm title .dim] ; .dim.scale set 1.5 ; update ; set ::f_timer [after 250 {catch {.dim.ok invoke}}]
}
proc dim_from_text {} {
  set ::f_timer [after 400 {dim_act 0}]
  set guard [after 12000 { lappend ::acted guard ; catch {destroy .dim} }]
  tcl_eval color_dim
  after cancel $guard ; after cancel $::f_timer ; update
}
step q_dim { dim_from_text } tcl_open { catch {xschem color_dim 0} }
proc ::load_file_dialog {args} { return [file join $::fx blk.sch] }
step q_cmp { tcl_eval compare_schematics_ask } tcl_open { catch {set ::compare_sch 0} }
rep [list end $::bgerrs]
leave
}]]
  set WD {0 -700 100 -700}
  set DOORS [list clear [list {# declined: xschem clear schematic}] load [list {# declined: xschem load}] reload [list {# declined: xschem reload}] \
                  two [list {# declined: xschem load} "xschem wire $WD"] desc [list {# declined: xschem descend -inst R1}]]
  set got {} ; set exp {}
  foreach {n ls} $DOORS { lappend got [list [s_of $rd d_$n 4 4] [s_of $rd c_$n 4 4]] ; lappend exp [list [list $ls] [list $ls]] }
  check "D1-2372 A DOOR THAT ASKED AND WAS GIVEN UP, THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW: `xschem clear schematic` over unsaved work with `save file?` left by Cancel, `xschem load` with its form left, `xschem reload` over unsaved work answered No, a text of two lines (the load given up, then a wire) and `xschem descend -inst` on a device that is no block each leave the comment of a door that did nothing and no live line of the door; the wire typed after the door is its own line ({the lines through Execute TCL command; through the Command window} of each)" \
    [list [lindex $rd 0] $got] [list 0 $exp]
  check "D2-2372 THE WIRE AFTER THE DOOR IS DRAWN, through both ({the wires} of each)" \
    [list [s_of $rd d_two 6 6] [s_of $rd c_two 6 6]] [list [list [list $WD]] [list [list $WD]]]
  set got {} ; set exp {}
  foreach {n text title} [list hdr update_schematic_header {Text input} rel action_reload Alert col change_color Color srch property_search Search sym {make_symbol_dialog [xschem get schname]} {Make symbol view}] {
    lappend got [list [s_of $rd fd_$n 3 4] [s_of $rd fc_$n 3 4]] ; lappend exp [list [list [list $title] [list "# declined: $text"]] [list [list $title] [list $text]]]
  }
  check "D3-2372 A FORM OF NO DOOR CALLED BY A TEXT AND LEFT BY ITS WINDOW (the header's text, the reload's question, a layer's colour, the search, the symbol made from the sheet): through Execute TCL command the text is the comment of a door that did nothing; typed in the Command window it stays its line as typed (the issue's Limits) ({the form; the lines} through each, of each)" \
    $got $exp
  set IL {input_line {a value} {set ::a2372}}
  check "D4-2372 A FORM OF ONE VALUE CALLED BY A TEXT: answered, the value is set and through Execute TCL command the line is the form's own, the command with the value; left, the text is the comment of a door that did nothing; typed in the Command window the text stays its line as typed, answered or left (the issue's Limits) ({the form; the lines}; the variable; of the answered form through each; {the form; the lines} of the form left, through each)" \
    [list [s_of $rd id_ok 3 4] [lindex [s_of $rd id_ok 9 9] 0 1] [s_of $rd ic_ok 3 4] [lindex [s_of $rd ic_ok 9 9] 0 1] [s_of $rd id_left 3 4] [s_of $rd ic_left 3 4]] \
    [list [list {{Input number}} [list {set ::a2372 6}]] 6 [list {{Input number}} [list $IL]] 6 [list {{Input number}} [list "# declined: $IL"]] [list {{Input number}} [list $IL]]]
  check "D5-2372 A NOTE THAT AN EARLIER LINE LEFT IS NOT THE TEXT'S: with the note of a question given up and of commands typed after a door standing before it, a text evaluated in Execute TCL command is its own live line and nothing else (the lines)" \
    [s_of $rd d_stale 4 4] [list [list {xschem wire 0 -900 100 -900}]]
  set cl [s_of $rd c_rep 4 4]
  check "D6-2372 THE DOOR OF A LOG GIVEN AGAIN, TYPED AS ONE COMMAND: through Execute TCL command the line is the one the Command window leaves, the door's own with the record of the log it read; the log's wire is drawn ({the lines; the wires} through Execute TCL command; whether the Command window's line carries a record)" \
    [list [list [s_of $rd d_rep 4 4] [s_of $rd d_rep 6 6]] [expr {[llength [lindex $cl 0 0]] > 2}]] [list [list $cl [s_of $rd c_rep 6 6]] 1]
  set REST [list {# declined: xschem load} {xschem set cadsnap 20}]
  check "D7-2372 A COMMAND TYPED AFTER A DOOR THAT WAS GIVEN UP, WHICH WRITES ITS OWN LINE (`xschem load` with its form left, then a setting of the engine): the door's comment and the engine's line, once, through Execute TCL command as through the Command window ({the lines} of each; the setting)" \
    [list [s_of $rd d_rest 4 4] [s_of $rd c_rest 4 4] [lindex [s_of $rd d_rest 9 9] 0 0]] [list [list $REST] [list $REST] 20]
  check "D8-2372 FOUR MORE FORMS CALLED BY A TEXT OF Execute TCL command AND ANSWERED (the precision through the menu entry's own command, the netlist folder, the dim factor, the compare): each writes its own lines with the value, and the text is no line ({the form; the lines} of the precision and of the dim factor; {the lines} of the netlist folder and of the compare)" \
    [list [s_of $rd q_prec 3 4] [s_of $rd q_ndir 4 4] [s_of $rd q_dim 3 4] [s_of $rd q_cmp 4 4]] \
    [list [list {{Input number}} [list {set_ev_precision 6}]] [list [list {set local_netlist_dir 0} [list set_netlist_dir 1 [file join $S d1 nets]]]] [list {{Dim colors}} [list {xschem color_dim 1.5}]] [list [list [list xschem compare_schematics [file join $FX blk.sch]] {set compare_sch 1}]]]
  set RLD [list {# declined: xschem reload} {# declined: xschem load}]
  set WRL [list "# declined: xschem wire $WD ; xschem reload" {# declined: xschem load}]
  check "D9-2372 A QUESTION OF AN EARLIER COMMAND ANSWERED No AND THEN A DOOR GIVEN UP, IN ONE TEXT, THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW (`xschem reload` over unsaved work answered No, then `xschem load` with `save file?` left by Cancel; the same after a wire's command): the commands before the door are ONE comment of a question given up and no live line, then the door's comment; the wire the text drew is on the sheet ({the lines} of the first text through each; of the second through each; {the wires} of the second through each)" \
    [list [s_of $rd d_rl 4 4] [s_of $rd c_rl 4 4] [s_of $rd d_wrl 4 4] [s_of $rd c_wrl 4 4] [s_of $rd d_wrl 6 6] [s_of $rd c_wrl 6 6]] \
    [list [list $RLD] [list $RLD] [list $WRL] [list $WRL] [list [list $WD]] [list [list $WD]]]
  check "D10-2372 THE SAME BEFORE A FORM OF NO DOOR THAT IS LEFT (`xschem reload` answered No, then the Search form left by its window): through Execute TCL command the reload is a comment of a question given up and the search the comment of a door that did nothing; typed in the Command window the text is one comment as a whole, as it was ({the lines} through each)" \
    [list [s_of $rd fd_rs 4 4] [s_of $rd fc_rs 4 4]] [list [list [list {# declined: xschem reload} {# declined: property_search}]] [list [list {# declined: xschem reload property_search}]]]
  set WCL [list "xschem wire $WD" {# declined: xschem clear schematic}] ; set CLL [list {# declined: xschem clear schematic} {# declined: xschem load}]
  check "D11-2372 A DOOR THAT NOTES ITS OWN QUESTION WRITES THE COMMANDS BEFORE IT LIVE, AS IT DID (controls): a wire's command and then `xschem clear schematic` with `save file?` left by Cancel leave the wire's line and the door's comment; `xschem clear schematic` left and then `xschem load` left leave the two doors' comments ({the lines} of the first text through each; of the second through each)" \
    [list [s_of $rd d_wcl 4 4] [s_of $rd c_wcl 4 4] [s_of $rd d_cll 4 4] [s_of $rd c_cll 4 4]] [list [list $WCL] [list $WCL] [list $CLL] [list $CLL]]
  # of a step: {how many of its lines are no result's; the carriage returns among them; the
  # first of them, cut at its right end, its runs of blanks as one}
  proc one_comment {r name} { set a [lindex [s_of $r $name 12 12] 0] ; return [list [llength $a] [regexp -all {\r} [join $a \n]] [regsub -all { +} [string trimright [lindex $a 0]] { }]] }
  set C1 [list 1 0 "# declined: xschem wire $WD xschem reload"] ; set C2 [list 1 0 {# declined: xschem reload set ::b2372 "a set ::a2372 cr"}]
  check "D16-2372 THE COMMENT OF A WHOLE TEXT WHOSE QUESTION WAS GIVEN UP IS ONE LINE WHATEVER ITS LINE ENDS, AND TAKES NO LINE AFTER IT (a wire's command and `xschem reload` answered No, typed with line ends of a carriage return and a line feed; `xschem reload` answered No and a word that holds a carriage return; `xschem reload` answered No and a command that ends in a backslash and answers nothing), THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW: one comment with no carriage return in it, and one blank after the backslash where the Command window keeps it (the dialog drops it) ({the lines that are no result's; the carriage returns among them; the first, its runs of blanks as one} of the first two texts through each and of the third through the dialog; the third's lines as the file holds them, through the Command window)" \
    [list [one_comment $rd d_crl] [one_comment $rd c_crl] [one_comment $rd d_hcr] [one_comment $rd c_hcr] [one_comment $rd d_ebs] [lindex [s_of $rd c_ebs 12 12] 0]] \
    [list $C1 $C1 $C2 $C2 [list 1 0 {# declined: xschem reload unset -nocomplain}] [list "# declined: xschem reload unset -nocomplain \\ "]]
  set LW [list "xschem wire $WD xschem reload"] ; set LN [list {# a note xschem reload}]
  set LL [list {# declined: xschem load} "xschem wire $WD xschem reload"] ; set LP [list "set ::a2372 1\r" {set ::b2372 2}]
  check "D19-2372 A LIVE TYPED TEXT HOLDS NO CARRIAGE RETURN THAT NO LINE FEED FOLLOWS, THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW (a wire's command, a carriage return and `xschem reload`, which is ONE command for Tcl: a wire is drawn and nothing is asked; a note, a carriage return and `xschem reload`, which is a comment for Tcl; the first text typed after `xschem load` whose chooser is left): the carriage return is a blank in the line, so the line is one line for the log's reader too; two commands with a carriage return AND a line feed between them stay as typed ({the lines as the file holds them} of the four texts, through each; {the wires} of the first through each)" \
    [list [lindex [s_of $rd d_wcr 12 12] 0] [lindex [s_of $rd c_wcr 12 12] 0] [lindex [s_of $rd d_ncr 12 12] 0] [lindex [s_of $rd c_ncr 12 12] 0] [lindex [s_of $rd d_lcr 12 12] 0] [lindex [s_of $rd c_lcr 12 12] 0] \
          [lindex [s_of $rd d_pcr 12 12] 0] [lindex [s_of $rd c_pcr 12 12] 0] [s_of $rd d_wcr 6 6] [s_of $rd c_wcr 6 6]] \
    [list $LW $LW $LN $LN $LL $LL $LP $LP [list [list $WD]] [list [list $WD]]]
  set BC [list "xschem wire $WD xschem reload" {# declined: xschem clear schematic}] ; set BH [list "xschem wire $WD xschem reload" {# declined: xschem load}]
  set BP [list {set ::a2372 1} {set ::b2372 2} {# declined: xschem load}]
  check "D22-2372 THE COMMANDS TYPED BEFORE A DOOR THAT IS GIVEN UP HOLD NO CARRIAGE RETURN THAT NO LINE FEED FOLLOWS, THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW (a wire's command, a carriage return and `xschem reload`, which is ONE command for Tcl, and then `xschem clear schematic` with `save file?` left by Cancel; the same and then `xschem load` with `save file?` answered No and its chooser left): the wire's line holds a blank there and is one line for the log's reader, then the door's comment; two commands and the door with a carriage return AND a line feed between them leave their lines as they did ({the lines as the file holds them} of the three texts, through each; {the wires} of the first through each)" \
    [list [lindex [s_of $rd d_bcr 12 12] 0] [lindex [s_of $rd c_bcr 12 12] 0] [lindex [s_of $rd d_bch 12 12] 0] [lindex [s_of $rd c_bch 12 12] 0] \
          [lindex [s_of $rd d_bpc 12 12] 0] [lindex [s_of $rd c_bpc 12 12] 0] [s_of $rd d_bcr 6 6] [s_of $rd c_bcr 6 6]] \
    [list $BC $BC $BH $BH $BP $BP [list [list $WD]] [list [list $WD]]]
  set OC [list "xschem wire $WD" {xschem save} {xschem clear schematic}]
  check "D25-2372 THE DOOR'S OWN COMMAND, ANSWERED Yes INSIDE A TYPED TEXT OF SEVERAL COMMANDS, HOLDS NO CARRIAGE RETURN THAT NO LINE FEED FOLLOWS, THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW (a wire's command, then `xschem clear`, a carriage return and `schematic`, with `save file?` answered Yes on a copy of the fixture): the wire's line, the save's line and the door's own line with a blank there, one line for the log's reader ({the lines as the file holds them} through each)" \
    [list [lindex [s_of $rd d_ocr 12 12] 0] [lindex [s_of $rd c_ocr 12 12] 0]] [list $OC $OC]
  # a tab's door refused as a LATER door of a text, a carriage return inside its own command,
  # in a session of two tabs: `xschem clear schematic` left at `save file?`, then `xschem
  # load_new_window`, a carriage return and the sheet of the other tab (`already open`
  # answered No); then one more command, typed by itself; their logs go beside the first
  # session's
  set rt [child t1 gui "$TWO\n[string map [list @D1@ [file join $S d1]] {
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { return {} }
proc ::tk_messageBox {args} { lappend ::acted box ; return no }
set ::save_answer {}
set TABCR "xschem clear schematic\nxschem load_new_window\r[file join $::fx blk.sch]"
step d_tcr "tcl_eval {$TABCR} ; tcl_eval {set ::a2372 9}" {tcl_open ; xschem set_modify 1}
step c_tcr "ciw_type {$TABCR} ; ciw_type {set ::a2372 9}" {xschem set_modify 1}
foreach n_ {d_tcr c_tcr} { file copy -force [file join $::d $n_.log] [file join {@D1@} $n_.log] }
rep [list end [llength [xschem tab_list]] $::bgerrs]
leave
}]"]
  set TC [list {# declined: xschem clear schematic} "# declined: xschem load_new_window [file join $FX blk.sch]" {set ::a2372 9}]
  check "D26-2372 THE COMMENT OF A TAB'S DOOR REFUSED AS A LATER DOOR OF A TYPED TEXT HOLDS NO CARRIAGE RETURN THAT NO LINE FEED FOLLOWS, THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW (two tabs; `xschem clear schematic` left at `save file?`, then `xschem load_new_window`, a carriage return and the other tab's sheet with `already open` answered No; then one more command, typed by itself): the first door's comment, the tab door's comment as ONE line with a blank there, and the last command's line ({the lines as the file holds them} through each; the variable the last command sets, through each)" \
    [list [lindex $rt 0] [lindex [s_of $rt d_tcr 12 12] 0] [lindex [s_of $rt c_tcr 12 12] 0] [lindex [s_of $rt d_tcr 9 9] 0 1] [lindex [s_of $rt c_tcr 9 9] 0 1]] [list 0 $TC $TC 9 9]
  set FAGAIN {
foreach n {d_rl c_rl d_wrl c_wrl fd_rs fc_rs d_crl c_crl d_hcr c_hcr d_ebs c_ebs d_wcr c_wcr d_ncr c_ncr d_lcr c_lcr d_bcr c_bcr d_bch c_bch d_tcr c_tcr} {
  fresh
  xschem wire 0 -750 100 -750 ; xschem set_modify 1
  if {$::GUIC} { set ::tops0 [tops] ; set ::came {} ; set ::watch [after 400 watch] }
  set rc [catch {replay_action_log_run [file join $S d1 $n.log]} r]
  if {$::GUIC} { after cancel $::watch }
  update
  rep [list r $n [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $n}] [wl] [xschem get modified] [expr {[info exists ::came] ? $::came : {}}] [lindex [misc] 1]]
}
leave
}
  set WK {0 -750 100 -750}
  foreach {tag mode id id2 id3 id4 id5 how} {fr gui D12 D17 D20 D23 D27 {WITH A DISPLAY} fq nogui D13 D18 D21 D24 D28 {WITH NO DISPLAY}} {
    set rf [child $tag $mode $FAGAIN]
    set got {} ; set exp {}
    foreach n {d_rl c_rl d_wrl c_wrl fd_rs fc_rs} { lappend got [r_of $rf $n 2 6] ; lappend exp [list 1 1 [list $WK] 1 {}] }
    check "$id-2372 THOSE LOGS GIVEN AGAIN $how, each over an unsaved wire: nothing is reloaded (the unsaved wire is there and the sheet is marked still), each log runs to its last line and no form comes; the wire of the second text is in its comment and is not drawn (the issue's Limits) ({answer; the last line reached; the wires; the sheet's mark; the windows that came} of each)" \
      [list [lindex $rf 0] $got] [list 0 $exp]
    set got {} ; set exp {}
    foreach n {d_crl c_crl d_hcr c_hcr d_ebs c_ebs} { lappend got [r_of $rf $n 2 7] ; lappend exp [list 1 1 [list $WK] 1 {} {}] }
    check "$id2-2372 THE LOGS OF THE WHOLE TEXTS WITH A CARRIAGE RETURN OR A LAST BACKSLASH GIVEN AGAIN $how, each over an unsaved wire: nothing is reloaded, nothing that stood after a carriage return runs, and the line right after the comment runs ({answer; the last line reached; the wires; the sheet's mark; the windows that came; the variable a command after a carriage return would set} of each)" \
      $got $exp
    set got {} ; set exp {}
    foreach n {d_wcr c_wcr d_lcr c_lcr} { lappend got [r_of $rf $n 2 6] ; lappend exp [list 1 1 [list $WD $WK] 1 {}] }
    foreach n {d_ncr c_ncr} { lappend got [r_of $rf $n 2 6] ; lappend exp [list 1 1 [list $WK] 1 {}] }
    check "$id3-2372 THE LOGS OF THE LIVE TEXTS WITH A CARRIAGE RETURN GIVEN AGAIN $how, each over an unsaved wire: nothing is reloaded; the wire of the one command is drawn beside the unsaved wire, the note draws nothing ({answer; the last line reached; the wires; the sheet's mark; the windows that came} of the wire's text and of the same after a door, through each; of the note through each)" \
      $got $exp
    set got {} ; set exp {}
    foreach n {d_bcr c_bcr d_bch c_bch} { lappend got [r_of $rf $n 2 6] ; lappend exp [list 1 1 [list $WD $WK] 1 {}] }
    check "$id4-2372 THE LOGS OF THE TEXTS WITH A CARRIAGE RETURN BEFORE A DOOR THAT WAS GIVEN UP, GIVEN AGAIN $how, each over an unsaved wire: nothing is reloaded and the wire of the one command is drawn beside the unsaved wire ({answer; the last line reached; the wires; the sheet's mark; the windows that came} of the text before `xschem clear schematic` and before `xschem load`, through each)" \
      $got $exp
    set got {} ; set exp {}
    foreach n {d_tcr c_tcr} { lappend got [r_of $rf $n 2 7] ; lappend exp [list 1 1 [list $WK] 1 {} 9] }
    check "$id5-2372 THE LOGS OF THE TEXT WITH A CARRIAGE RETURN IN A LATER TAB DOOR THAT WAS REFUSED, GIVEN AGAIN $how, each over an unsaved wire: the log runs to its last line, the line after the tab door's comment runs and nothing that stood behind the carriage return runs as a line ({answer; the last line reached; the wires; the sheet's mark; the windows that came; the variable the last command sets} through each)" \
      $got $exp
  }
  set WSPL [list "xschem wire $WD" {*}[three schprop {.param w=1}]]
  check "D14-2372 THE SHEET'S OWN PROPERTY FORM ANSWERED INSIDE A TYPED TEXT OF SEVERAL COMMANDS (a wire's command, then `xschem edit_prop` with nothing selected, a text put in and OK), THROUGH Execute TCL command AS THROUGH THE COMMAND WINDOW: the wire's line stands first, then the form's three lines; the wire is on the sheet ({the lines; the wires} through each)" \
    [list [s_of $rd d_wsp 4 4] [s_of $rd d_wsp 6 6] [s_of $rd c_wsp 4 4] [s_of $rd c_wsp 6 6]] [list [list $WSPL] [list [list $WD]] [list $WSPL] [list [list $WD]]]
  check "D15-2372 WHAT THAT DOES NOT REACH, HELD AS IT IS (the issue's Limits): a command typed after the sheet's form is carried out and is in no line; a write the form makes at a change of its Mode box, inside its wait, stands with its three lines alone, the wire typed before it in no line; the Search form answered after a wire's command writes the search's line alone, through each door ({the lines; the variable} of the first; {the lines; the wires} of the second; {the lines} of the search through each)" \
    [list [s_of $rd d_wsps 4 4] [lindex [s_of $rd d_wsps 9 9] 0 1] [s_of $rd d_wspm 4 4] [s_of $rd d_wspm 6 6] [s_of $rd d_wsr 4 4] [s_of $rd c_wsr 4 4]] \
    [list [list $WSPL] 5 [list [three schprop {.param w=1}]] [list [list $WD]] [list [list {xschem search regex 1 name R1}]] [list [list {xschem search regex 1 name R1}]]]

  ## W: a write while a pick of the menu bar waits; three more searches; a text beside a
  ## command that writes its own line; a text that ends in a backslash; a carriage return
  set rw [child w1 gui {
step w_text_m { pick_inside file Merge .load.buttons_bot.cancel text } { tcl_open }
step w_text_s { pick_inside tools Search .dialog.but.cancel text }
step t_mix   { tcl_eval "xschem set cadsnap 20\nset ::a2372 9" }
step t_bs    { tcl_eval "error boom \\" }
step t_lbs   { tcl_eval "set ::a2372 4 \\" }
step t_cr    { tcl_eval "error boom\rxschem wire 0 -1500 100 -1500" }
step t_eb    { tcl_eval "set ::a2372 abc\\ " }
step t_selfail { tcl_eval "xschem set cadsnap 20\nerror boom" }
catch {destroy .tclcmd} ; update
step c_mix   { ciw_type "xschem set cadsnap 20\nset ::a2372 9" }
step c_selfail { ciw_type "xschem set cadsnap 20\nerror boom" }
step c_res   { ciw_type "set ::a2372 a\\\\" }
step c_err   { ciw_type "error a\\\\" }
step c_put   { ciw_type "puts a\\\\" }
step c_bcr   { ciw_type {set ::b2372 "a\\\r"} }
step c_cr    { ciw_type {set ::b2372 "a\rset ::a2372 cr"} ; ciw_type {error "a\rset ::a2372 er"} ; ciw_type {puts "a\rset ::a2372 pr"} }
step w_tick_m { pick_inside file Merge .load.buttons_bot.cancel tick } { layers_open } { layers_close }
step w_tick_s { pick_inside tools Search .dialog.but.cancel tick } { layers_open } { layers_close }
step s_hi    { search R1 ok 0 }
step s_unsel { search R1 ok -1 } { xschem select instance R1 }
step s_exact { search R1 ok 1 1 }
rep [list end $::bgerrs]
leave
}]
  set MERGE {# declined: xschem merge} ; set SRCH {# declined: property_search}
  check "W1-2372 A TEXT EVALUATED WHILE A PICK OF THE MENU BAR WAITS AT ITS FORM (File > `Merge`, then Tools > `Search`: neither form holds a grab), THE FORM THEN LEFT: the text's line, and after it the line of the pick that waited, which keeps its own account ({raised; the form; the lines} of each)" \
    [list [lindex $rw 0] [s_of $rw w_text_m 2 4] [s_of $rw w_text_s 2 4]] \
    [list 0 [list 0 {{Merge file}} [list {set ::a2372 3} $MERGE]] [list 0 Search [list {set ::a2372 3} $SRCH]]]
  check "W2-2372 A TICK IN `Visible layers` WHILE SUCH A PICK WAITS, THE FORM THEN LEFT: the tick's two lines, and after them the line of the pick that waited ({the form; the lines} of each)" \
    [list [s_of $rw w_tick_m 3 4] [s_of $rw w_tick_s 3 4]] \
    [list [list {{Merge file}} [list {set enable_layer(7) 0} {xschem enable_layers} $MERGE]] [list Search [list {set enable_layer(7) 0} {xschem enable_layers} $SRCH]]]
  check "S3-2372 TOOLS > `Search`, HIGHLIGHT AND UNSELECT: the line says what the form's choice was, 0 for Highlight and -1 for Unselect; R1, selected before the Unselect, is let go by it ({the lines; -; -; the selection} of each)" \
    [list [s_of $rw s_hi 4 7] [s_of $rw s_unsel 4 7]] \
    [list [list [list {xschem search regex 0 name R1}] [list $BASE {} {} 0] {} {}] [list [list {xschem search regex -1 name R1}] [list $BASE {} {} 0] {} {}]]
  check "S4-2372 TOOLS > `Search`, AN EXACT SEARCH: the line says `exact`; R1 is selected ({the lines; -; -; the selection})" \
    [s_of $rw s_exact 4 7] [list [list {xschem search exact 1 name R1}] [list $BASE {} {} 0] {} R1]
  check "X4-2372 A TEXT OF TWO COMMANDS, ONE OF WHICH WRITES ITS OWN LINE (a setting of the engine, then a variable): that line is in the log once and the other command, carried out in the session, is in no line, through Execute TCL command as through the Command window (the issue's Limits) ({the lines; the setting and the variable} of each)" \
    [list [s_of $rw t_mix 4 4] [s_of $rw t_mix 9 9] [s_of $rw c_mix 4 4] [s_of $rw c_mix 9 9]] \
    [list {{{xschem set cadsnap 20}}} {{20 9}} {{{xschem set cadsnap 20}}} {{20 9}}]
  check "X5-2372 A TEXT THAT ENDS IN A BACKSLASH: one that raised is its comment; one that came through is written without the backslash, which continued the line onto nothing. A CARRIAGE RETURN IN A TEXT THAT RAISED: the `#` of the comment stands after it too ({the lines} of each; the variable)" \
    [list [s_of $rw t_bs 4 4] [s_of $rw t_lbs 4 4] [lindex [s_of $rw t_lbs 9 9] 0 1] [s_of $rw t_cr 4 4]] \
    [list [list [list "# failed: error boom \\"]] {{{set ::a2372 4}}} 4 [list [list "# failed: error boom\r# xschem wire 0 -1500 100 -1500"]]]
  check "X6-2372 THE DIALOG WRITES NO LINE OF A RESULT AND NO LINE OF AN ERROR: a wire's command, a text that raised and two commands whose last answers a value leave none; the Command window writes the result's line after the same kind of text (the lines of a result or of an error, of each)" \
    [list [s_of $rx t_wire 11 11] [s_of $rx t_fail 11 11] [s_of $rx t_two 11 11] [s_of $rw c_mix 11 11]] [list {{}} {{}} {{}} {{{#= 9}}}]
  check "X7-2372 A RESULT, AN ERROR AND A PRINTED TEXT THAT END IN A BACKSLASH, typed in the Command window (a variable set to `a` and a backslash; an error with that message; the same printed): the line of each has one blank after the backslash ({the typed line or its comment; the line of the result, of the error, of the printed text, as the file holds it} of each; the variable)" \
    [list [list [s_of $rw c_res 4 4] [s_of $rw c_res 11 11]] [list [s_of $rw c_err 4 4] [s_of $rw c_err 11 11]] [list [s_of $rw c_put 4 4] [s_of $rw c_put 11 11]] [lindex [s_of $rw c_res 9 9] 0 1]] \
    [list [list [list [list "set ::a2372 a\\\\"]] [list [list "#= a\\ "]]] [list [list [list "# failed: error a\\\\"]] [list [list "#! a\\ "]]] [list [list [list "puts a\\\\"]] [list [list "#= a\\ "]]] "a\\"]
  check "X10-2372 LINES WITH A CARRIAGE RETURN, typed in the Command window (a variable set to `a`, a backslash and a carriage return; then a variable set to, an error with and a printed text of `a`, a carriage return and a command): the blank stands between the backslash and the carriage return, and the line's prefix after each bare carriage return ({the lines of a result, of an error and of printed text, as the file holds them} of the two)" \
    [list [s_of $rw c_bcr 11 11] [s_of $rw c_cr 11 11]] [list [list [list "#= a\\ \r"]] [list [list "#= a\r#= set ::a2372 cr" "#! a\r#! set ::a2372 er" "#= a\r#= set ::a2372 pr"]]]
  check "X8-2372 A TEXT OF Execute TCL command THAT ENDS IN AN ESCAPED BLANK: the session's value ends in the blank and the line is written with the backslash and the blank (the variable; the lines as the file holds them)" \
    [list [lindex [s_of $rw t_eb 9 9] 0 1] [s_of $rw t_eb 12 12]] [list {abc } [list [list "set ::a2372 abc\\ "]]]
  check "X9-2372 A TEXT WHOSE FIRST COMMAND WRITES ITS OWN LINE AND WHOSE SECOND RAISES: the engine's line is in the log once and no comment of a failed command is added, through Execute TCL command as through the Command window ({the lines} of each; the setting)" \
    [list [s_of $rw t_selfail 4 4] [s_of $rw c_selfail 4 4] [lindex [s_of $rw c_selfail 9 9] 0 0]] [list {{{xschem set cadsnap 20}}} {{{xschem set cadsnap 20}}} 20]

  ## E: one press at a time across the two typed doors. A line of the Command window, or a
  ## text of Execute TCL command, waits at the Search form, which holds no grab; meanwhile the
  ## other door is pressed: Evaluate by a real click of the pointer, a line of the Command
  ## window by the real key Return
  set re [child e1 gui [string map [list @RK@ [file join $here real_keys.py]] {
set ::RK {@RK@}
proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
if {![rk_ok]} { rep norealkeys ; leave }
set ::ptr0 [winfo pointerxy .]
proc pane {} { set t {} ; catch {set t [string trim [.tclcmd.r.r get 1.0 end]]} ; return $t }
proc field {} { set t {} ; catch {set t [.tclcmd.t.t get 1.0 {end - 1 chars}]} ; return $t }
proc ciw_said {} { set t {} ; catch {set t [lindex [split [string trim [.ciw.l.t get 1.0 end]] \n] end]} ; return $t }
proc ciw_line {} { set t {} ; catch {set t [.ciw.c.e get 1.0 {end - 1 chars}]} ; return $t }
# a real click of the pointer in the middle of a widget, its window in front
proc clickw {w} {
  catch {raise [winfo toplevel $w]} ; update
  rk m:[expr {[winfo rootx $w] + [winfo width $w] / 2}],[expr {[winfo rooty $w] + [winfo height $w] / 2}] w:150 b:1 w:150
  update
}
# while the form of the door under way waits (`form` is one of its widgets), `what` is done
# and reported, then the form is left: by its button `cancel`, or by its window where the
# row names none
proc e_wait {form cancel what try} {
  if {![winfo exists $form] || ![winfo ismapped [winfo toplevel $form]]} {
    if {$try < 40} { set ::e_timer [after 200 [list e_wait $form $cancel $what [incr try]]] } else { lappend ::acted noform }
    return
  }
  set ::e_timer [after 300 [list e_act $form $cancel $what]]
}
proc e_act {form cancel what} {
  set top [winfo toplevel $form]
  lappend ::acted [list [wm title $top] [expr {[grab current] ne {}}]]
  lassign $what how text
  switch -- $how {
    evaluate {
      .tclcmd.r.r delete 1.0 end ; .tclcmd.t.t delete 1.0 end ; .tclcmd.t.t insert 1.0 $text ; update
      clickw .tclcmd.b.ok
      lappend ::acted [list [pane] [field]]
    }
    line {
      catch {raise .ciw} ; focus -force .ciw.c.e ; update
      .ciw.c.e delete 1.0 end ; .ciw.c.e insert end $text ; update
      rk k:Return w:150 ; update
      lappend ::acted [list [ciw_said] [ciw_line]]
      .ciw.c.e delete 1.0 end
    }
    pick { .menubar.view invoke [.menubar.view index {Zoom Full}] ; update }
  }
  set ::e_timer [after 400 [list e_leave $top $cancel]]
}
proc e_leave {top cancel} { if {$cancel ne {}} { catch {$cancel invoke} } else { catch {closew $top} } }
proc e_run {door text what {form .dialog.but.cancel} {cancel .dialog.but.cancel}} {
  set ::e_timer [after 300 [list e_wait $form $cancel $what 0]]
  set guard [after 15000 { lappend ::acted guard ; catch {destroy .dialog} }]
  if {$door eq {d}} { tcl_eval $text } else { ciw_type $text }
  after cancel $guard ; after cancel $::e_timer ; update
}
set M {xschem wire 0 -750 100 -750 ; xschem set_modify 1}
set RL "xschem reload\nproperty_search" ; set WS "xschem wire 0 -700 100 -700\nproperty_search"
step e_reload   [list e_run c $RL {evaluate {}}] "tcl_open ; $M"
step e_reload_0 [list e_run c $RL none] "tcl_open ; $M"
step e_wire     [list e_run c $WS {evaluate {set ::a2372 1}}] tcl_open
step e_wire_0   [list e_run c $WS none] tcl_open
step e_mirror   [list e_run d $WS {line {set ::a2372 1}}] tcl_open
step e_mirror_0 [list e_run d $WS none] tcl_open
step e_pick_c   [list e_run c $WS pick] tcl_open
step e_pick_d   [list e_run d $WS pick] tcl_open
step e_free_d   { tcl_eval {set ::a2372 2} } tcl_open
step e_free_c   { ciw_type {set ::a2372 3} }
step e_grab     [list e_run c {input_line {a value} {set ::a2372}} {evaluate {set ::a2372 1}} .dialog.f1.e {}] tcl_open
catch {destroy .tclcmd} ; update
rk m:[lindex $::ptr0 0],[lindex $::ptr0 1] w:100
rep [list end $::bgerrs]
leave
}]]
  if {[lindex [lindex $re 1] 0] eq {norealkeys}} {
    puts "skip: E-2372 one press at a time across the two typed doors -- no real keys on this display (python3 with XTEST): the press that is refused is a hand's"
  } else {
    set SAYD {A line of the Command window is still under way: let it end, or answer or close the form it waits at, then press Evaluate again; nothing was evaluated.}
    set SAYC {A text of Tools > Execute TCL command is still under way: let it end, or answer or close the form it waits at, then enter this line again; it was not carried out.}
    set DRL {# declined: xschem reload property_search} ; set WK {0 -750 100 -750}
    set ASKED [list box {Are you sure you want to reload?}]
    set WL [list "xschem wire $WD" property_search] ; set WM [list "xschem wire $WD" {# declined: property_search}]
    check "E1-2372 EVALUATE PRESSED WHILE A LINE OF THE COMMAND WINDOW WAITS AT A FORM (the line: `xschem reload` over unsaved work answered No, then the Search form, which holds no grab; Evaluate pressed by a real click on an empty field; the form then left): nothing is evaluated, the dialog says one sentence that names the way out, and the line is written as with nothing pressed meanwhile, the comment of a line whose question was given up; the wire the session kept is there ({raised; {the question; the form, whether a grab was held; what the dialog said, its field}; the lines}; the wires; {the question; the form; the lines} with nothing pressed meanwhile)" \
      [list [lindex $re 0] [s_of $re e_reload 3 4] [s_of $re e_reload 6 6] [s_of $re e_reload_0 3 4]] \
      [list 0 [list [list $ASKED {Search 0} [list $SAYD {}]] [list $DRL]] [list [list $WK]] [list [list $ASKED {Search 0}] [list $DRL]]]
    check "E2-2372 THE SAME WITH A COMMAND IN THE FIELD (the line: a wire, then the Search form; `set` of a variable in the field): the variable is not set, the text stays in the field, and the typed line is written as with nothing pressed meanwhile: the wire is in its line ({the form; what the dialog said, its field}; the lines; the variable; the same with nothing pressed meanwhile)" \
      [list [s_of $re e_wire 3 4] [lindex [s_of $re e_wire 9 9] 0 1] [s_of $re e_wire_0 3 4]] \
      [list [list [list {Search 0} [list $SAYD {set ::a2372 1}]] $WL] {} [list {{Search 0}} $WL]]
    check "E3-2372 THE MIRROR: A LINE ENTERED IN THE COMMAND WINDOW WHILE A TEXT OF Execute TCL command WAITS AT A FORM (the text: a wire, then the Search form; the line entered by the real key Return): the line is not carried out and stays in the Command window's line, that window says one sentence that names the way out, and the text is written as with nothing entered meanwhile: the wire's line and the comment of the search that was left ({the form; what the Command window said, its line}; the lines; the variable; the same with nothing entered meanwhile)" \
      [list [s_of $re e_mirror 3 4] [lindex [s_of $re e_mirror 9 9] 0 1] [s_of $re e_mirror_0 3 4]] \
      [list [list [list {Search 0} [list $SAYC {set ::a2372 1}]] $WM] {} [list {{Search 0}} $WM]]
    check "E4-2372 WHAT IS NOT REFUSED (controls, each as it was): a pick of the menu bar inside either wait (View > `Zoom Full`) is carried out and writes its line, and the line or the text that waited then finds a line written and adds none for what it did itself, so its wire is in no line (the issue's Limits); after the refusals Evaluate, and a line of the Command window, with nothing under way go on; a real click on Evaluate while a line of the Command window waits at the form of one value, which holds a grab, reaches nothing and nothing is said ({the form; the lines} of the two picks; the wires after each; the lines of the two presses with nothing under way; {the form and its grab; what the dialog said, its field; the lines} at the form of one value; the variable; errors in the background)" \
      [list [s_of $re e_pick_c 3 4] [s_of $re e_pick_d 3 4] [s_of $re e_pick_c 6 6] [s_of $re e_pick_d 6 6] [s_of $re e_free_d 4 4] [s_of $re e_free_c 4 4] [s_of $re e_grab 3 4] [lindex [s_of $re e_grab 9 9] 0 1] [lindex [lindex $re 1] end]] \
      [list [list {{Search 0}} [list {xschem zoom_full}]] [list {{Search 0}} [list {xschem zoom_full} {# declined: property_search}]] [list [list $WD]] [list [list $WD]] {{{set ::a2372 2}}} {{{set ::a2372 3}}} [list [list {{Input number} 1} [list {} {set ::a2372 1}]] [list $IL]] {} {end {}}]
    set EAGAIN {
foreach n {@L@} {
  fresh
  if {$n eq {e_reload}} { xschem wire 0 -750 100 -750 ; xschem set_modify 1 }
  if {$::GUIC} { set ::tops0 [tops] ; set ::came {} ; set ::watch [after 400 watch] }
  set rc [catch {replay_action_log_run [file join $S e1 $n.log]} r]
  if {$::GUIC} { after cancel $::watch }
  update
  rep [list r $n [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $n}] [wl] [expr {[info exists ::came] ? $::came : {}}] [lindex [misc] 1]]
}
leave
}
    set rer [child er gui [string map [list @L@ {e_reload e_wire e_mirror}] $EAGAIN]]
    set req [child eq nogui [string map [list @L@ {e_reload e_mirror}] $EAGAIN]]
    check "E5-2372 THOSE LOGS GIVEN AGAIN WITH A DISPLAY, the first over the same unsaved wire: nothing is reloaded and the wire is there, and no form comes; the typed line of the second draws its wire (its search is the typed line's, and its form comes: the issue's Limits); the text of the third draws its wire and no form comes ({answer; the last line reached; the wires; the windows that came; the variable} of each)" \
      [list [lindex $rer 0] [r_of $rer e_reload 2 6] [r_of $rer e_wire 2 6] [r_of $rer e_mirror 2 6]] \
      [list 0 [list 1 1 [list $WK] {} {}] [list 1 1 [list $WD] dialog {}] [list 1 1 [list $WD] {} {}]]
    check "E6-2372 THE FIRST AND THE THIRD GIVEN AGAIN WITH NO DISPLAY: nothing is reloaded, the wires are there ({answer; the last line reached; the wires; -; the variable} of each)" \
      [list [lindex $req 0] [r_of $req e_reload 2 6] [r_of $req e_mirror 2 6]] [list 0 [list 1 1 [list $WK] {} {}] [list 1 1 [list $WD] {} {}]]
  }

  ## R, Q: the logs given again
  set segs {} ; foreach n {ok three mode ed vhdl vlog} { lappend segs [seg p1 $n] } ; foreach n {t_wire t_fail t_two s_ok s_none l_tick} { lappend segs [seg x1 $n] }
  foreach n {d_clear d_two d_wsp c_wsp} { lappend segs [seg d1 $n] } ; foreach n {t_bs t_lbs t_cr c_res c_err c_put t_eb c_bcr c_cr} { lappend segs [seg w1 $n] } ; foreach n {fd_hdr fd_rel fd_col fd_srch fd_sym id_ok id_left} { lappend segs [seg d1 $n] }
  set rr [child r1 gui "again_all {$segs}\nrep \[list end \$::bgerrs\]\nleave"]
  set rq [child q1 nogui "again_all {$segs}\nleave"]
  foreach {tag r how} [list R $rr {WITH A DISPLAY} Q $rq {WITH NO DISPLAY}] {
    check "${tag}1-2372 THE FORM'S LOG GIVEN AGAIN $how: the property reads the text, the sheet is marked, and one undo brings the property back ({answer; the last line reached; property and mark}; the property after one undo); THE EDITOR'S ROAD the same" \
      [list [lindex $r 0] [r_of $r ok 2 4] [r_of $r ok 9 9] [r_of $r ed 2 4] [r_of $r ed 9 9]] \
      [list 0 [list 1 1 [list $T {} {} 1]] [list $BASE] [list 1 1 [list {.param ed=1} {} {} 1]] [list $BASE]]
    check "${tag}2-2372 THE THREE STEPS GIVEN AGAIN $how: the wire is there and the property is what it was before the form: the undo took back the form's write, not the wire ({answer; the last line reached}; the property; the wires)" \
      [list [r_of $r three 2 3] [lindex [r_of $r three 4 4] 0 0] [r_of $r three 5 5]] [list {1 1} $BASE [list [list $W1]]]
    check "${tag}3-2372 THE MODE BOX'S WRITE AND THE TWO OTHER KINDS GIVEN AGAIN $how ({answer; the last line reached; the property of three kinds and the mark} of each)" \
      [list [r_of $r mode 2 4] [r_of $r vhdl 2 4] [r_of $r vlog 2 4]] \
      [list [list 1 1 [list {.param mm=3} {} {} 1]] [list 1 1 [list $BASE {-- vv=6} {} 1]] [list 1 1 [list $BASE {} {// ww=8} 1]]]
    check "${tag}4-2372 THE EVALUATED TEXTS GIVEN AGAIN $how: the wire is drawn; the text that raised draws nothing and the replay runs on; the two commands set the variable and draw the wire ({answer; the last line reached}; the wires; the variable)" \
      [list [r_of $r t_wire 2 3] [r_of $r t_wire 5 5] [r_of $r t_fail 2 3] [r_of $r t_fail 5 5] [r_of $r t_two 2 3] [r_of $r t_two 5 5] [lindex [r_of $r t_two 8 8] 0 1]] \
      [list {1 1} [list [list $W2]] {1 1} {{}} {1 1} [list [list $W3]] 5]
    check "${tag}5-2372 THE SEARCHES AND THE TICKS GIVEN AGAIN $how: no form comes, R1 is selected; the search that found nothing selects nothing and the replay runs on; layer 4 is shown and layer 7 is not, and the engine took that over: an area takes the rectangle on layer 4 and not the one on layer 7 ({answer; the last line reached}; the selection; the two switches; what the engine lets an area take of the two)" \
      [list [r_of $r s_ok 2 3] [r_of $r s_ok 6 6] [r_of $r s_none 2 3] [r_of $r s_none 6 6] [r_of $r l_tick 2 3] [r_of $r l_tick 7 7] [r_of $r l_tick 11 11]] \
      [list {1 1} R1 {1 1} {{}} {1 1} {{1 0}} {{1 0}}]
    check "${tag}6-2372 THE DOORS' LOGS OF Execute TCL command GIVEN AGAIN $how: the clear that was given up clears nothing, the sheet's property and mark are as they were; the load that was given up asks nothing (no window comes) and the wire after it is drawn ({answer; the last line reached; the property and the mark}; {answer; the last line reached}; the wires; the windows that came)" \
      [list [r_of $r d_clear 2 4] [r_of $r d_two 2 3] [r_of $r d_two 5 5] [r_of $r d_two 12 12]] [list [list 1 1 [list $BASE {} {} 0]] {1 1} [list [list $WD]] {{}}]
    check "${tag}7-2372 THE TEXTS THAT END IN A BACKSLASH AND THE TEXT WITH A CARRIAGE RETURN GIVEN AGAIN $how: the line after each runs; the variable is set; the wire of the text that raised is not drawn ({answer; the last line reached} of the three; the variable; the wires)" \
      [list [r_of $r t_bs 2 3] [r_of $r t_lbs 2 3] [r_of $r t_cr 2 3] [lindex [r_of $r t_lbs 8 8] 0 1] [r_of $r t_cr 5 5]] [list {1 1} {1 1} {1 1} 4 {{}}]
    set got {} ; set exp {}
    foreach n {fd_hdr fd_rel fd_col fd_srch fd_sym id_ok id_left} { lappend got [list [r_of $r $n 2 3] [r_of $r $n 12 12]] ; lappend exp [list {1 1} {{}}] }
    check "${tag}8-2372 THE LOGS OF THE FORMS CALLED BY A TEXT OF Execute TCL command GIVEN AGAIN $how: no form comes and each log runs to its last line (the five forms left, the form of one value answered, and left); the answered form's value is set ({answer; the last line reached} and the windows that came, of each; the variable)" \
      [list $got [lindex [r_of $r id_ok 8 8] 0 1]] [list $exp 6]
    check "${tag}9-2372 THE LINES OF A RESULT, OF AN ERROR AND OF PRINTED TEXT THAT END IN A BACKSLASH, AND THE TEXT THAT ENDS IN AN ESCAPED BLANK, GIVEN AGAIN $how: the line right after each runs; the variables read the value with its backslash, and with its blank ({answer; the last line reached} of the four; the two variables)" \
      [list [r_of $r c_res 2 3] [r_of $r c_err 2 3] [r_of $r c_put 2 3] [r_of $r t_eb 2 3] [lindex [r_of $r c_res 8 8] 0 1] [lindex [r_of $r t_eb 8 8] 0 1]] [list {1 1} {1 1} {1 1} {1 1} "a\\" {abc }]
    check "${tag}10-2372 THE LINES WITH A CARRIAGE RETURN, TYPED IN THE COMMAND WINDOW, GIVEN AGAIN $how: the line right after the backslash and the carriage return runs, and nothing that stands after a bare carriage return runs ({answer; the last line reached} of the two; the variable the commands after a carriage return would set)" \
      [list [r_of $r c_bcr 2 3] [r_of $r c_cr 2 3] [lindex [r_of $r c_cr 8 8] 0 1]] [list {1 1} {1 1} {}]
    set WSPR [list 1 1 [list {.param w=1} {} {} 1] [list $WD]]
    check "${tag}11-2372 THE LOGS OF THE SHEET'S OWN PROPERTY FORM ANSWERED AFTER A WIRE'S COMMAND IN ONE TYPED TEXT, GIVEN AGAIN $how: the wire is drawn and the property reads the text, through Execute TCL command as through the Command window ({answer; the last line reached; the property of three kinds and the mark; the wires} of each)" \
      [list [r_of $r d_wsp 2 5] [r_of $r c_wsp 2 5]] [list $WSPR $WSPR]
  }
} e]} {
  check "P-2372 X-2372 S-2372 L-2372 Y-2372 D-2372 W-2372 E-2372 R-2372 Q-2372 the rows on the display ran to their end" $e {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2372 nothing is left behind: no undo folder and no editor's file of a second xschem, no autosave file beside the fixture's sheets, and the fixture's files are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2372 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2372 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
