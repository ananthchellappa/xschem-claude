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
## R  the logs of P, X, S and L given again with a display, Q with none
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
# line, with a resistor, a block x1 with its schematic and a second resistor; its own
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
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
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
# what the rows read: the sheet's own property of three kinds and the sheet's mark; the
# wires; the selected devices; the switches of two layers; a setting and a variable
proc props {} { return [list [xschem get schprop] [xschem get schvhdlprop] [xschem get schverilogprop] [xschem get modified]] }
proc sel {} { set o {} ; catch {set o [lsort [xschem selected_set]]} ; return $o }
proc layers {} { set o {} ; foreach n {4 7} { set v ? ; catch {set v $::enable_layer($n)} ; lappend o $v } ; return $o }
proc misc {} { set c ? ; catch {set c [format %g $::cadsnap]} ; return [list $c [expr {[info exists ::a2372] ? $::a2372 : {}}]] }
proc state {} { return [list [props] [wl] [sel] [layers] [misc]] }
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
  proc ::ask_save {args} { return no }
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
    set ::search_select 1 ; set ::search_exact 0
    .dialog.custom.e delete 0 end ; .dialog.custom.e insert 0 name
    .dialog.val.e delete 0 end ; .dialog.val.e insert 0 $value
    if {$how eq {none}} { set ::s_timer [after 700 [list search_wait {} left 0]] }
    .dialog.but.ok invoke
  }
  proc search {value how} {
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
  catch {ciw_create} ; update
}
# one step of a session on the fixture loaded anew: `before` is carried out first and is no
# part of what is read; the lines the log gained are reported with what the rows read, and
# kept as a log of their own with one more line, which says that a replay came to its end
proc step {name script {before {}} {after {}}} {
  fresh
  if {$::GUIC} { set ::tops0 [tops] }
  catch {uplevel #0 $before} ; update
  set ::acted {}
  set n0 [log_size]
  set rc [catch {uplevel #0 $script} e]
  update
  set t [gained $n0]
  wfile [file join $::d $name.log] "$t\nset ::ran_to_end $name"
  rep [list s $name [expr {$rc ? [string range $e 0 80] : 0}] $::acted [lines $t] {*}[state]]
  catch {uplevel #0 $after} ; update
}
# logs given again, one after the other, on the fixture loaded anew, through the door's
# runner: {name; what the runner answered (1: it ran to the last line); whether the last
# line was reached; what the rows read; the sheet's property and the wires after one undo}
proc again_all {files} {
  foreach p $files {
    set name [file rootname [file tail $p]]
    fresh
    if {$::GUIC} { set ::tops0 [tops] ; set ::came {} ; set ::watch [after 400 watch] }
    set rc [catch {replay_action_log_run $p} r]
    if {$::GUIC} { after cancel $::watch }
    update
    set a [list r $name [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $name}] {*}[state]]
    catch {xschem undo} ; update
    rep [concat $a [list [lindex [props] 0] [wl]]]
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

if {!$GUI} {
  puts "skip: P-2372 X-2372 S-2372 L-2372 R-2372 Q-2372 the four forms driven in a second xschem on the display, and their logs given again (no display: a form is the display's)"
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

  ## R, Q: the logs given again
  set segs {} ; foreach n {ok three mode ed vhdl vlog} { lappend segs [seg p1 $n] } ; foreach n {t_wire t_fail t_two s_ok s_none l_tick} { lappend segs [seg x1 $n] }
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
    check "${tag}5-2372 THE SEARCHES AND THE TICKS GIVEN AGAIN $how: no form comes, R1 is selected; the search that found nothing selects nothing and the replay runs on; layer 4 is shown and layer 7 is not ({answer; the last line reached}; the selection; the two switches)" \
      [list [r_of $r s_ok 2 3] [r_of $r s_ok 6 6] [r_of $r s_none 2 3] [r_of $r s_none 6 6] [r_of $r l_tick 2 3] [r_of $r l_tick 7 7]] \
      [list {1 1} R1 {1 1} {{}} {1 1} {{1 0}}]
  }
} e]} {
  check "P-2372 X-2372 S-2372 L-2372 R-2372 Q-2372 the rows on the display ran to their end" $e {}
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
