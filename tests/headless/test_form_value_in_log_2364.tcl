## test_form_value_in_log_2364.tcl -- issue 2364: the value a form set reaches the session
## log, and a form that was left is no live line.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_form_value_in_log_2364
##
## WHAT THE USER MET. Symbol > `Set symbol width`, 77, OK: the session log held the entry's
## command, `input_line "Enter Symbol width ..." "set symbol_width" $symbol_width`, and the 77
## in no line. The log given again stood at the form and asked a person for the number
## again; without a display it stopped there. The same at eleven more entries of the menu
## bar, and the same line was written, live, where the form was left.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), started under `timeout`. The fixture is this suite's (a scratch folder).
##
## A  each of the twelve entries picked and ANSWERED: the lines the log gained, and the value
## L  each one LEFT three ways (its Cancel, a real key Escape, its window closed): the log
## R  those logs given again in a fresh xschem with a display and with none: no form comes,
##    the values are the session's, the wire drawn after them is there
## X  the roads beside: OK on an emptied field, another tab in front at OK, a line typed in
##    the Command window, the key Alt-minus, the Command palette's rule, the form of the
##    dimming amount (which keeps its own account), the tick of `Dim colors`, a compare that
##    was given up
## Y  an entry picked while a form stands: `Dim colors` picked again under its own form;
##    entries of one value picked under the property form and under Tools > Search; the
##    Command palette's own rows of `Dim colors` and `Set netlist Dir`; the radio entry `Use
##    netlist directory`; the tick of `Dim colors` alone, and both factors moved apart
## N  (every arm) the twelve values' lines, written by hand, given again without a display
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
set S [test_scratch form_value_2364]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2364_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2364_WHY)] || $::env(A2364_WHY) eq {}} { return }
  set f [open $::env(A2364_WHY) a] ; puts $f $s ; close $f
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

# THE FIXTURE: a bench tbb.sch (a resistor, a block x1 with its schematic, a second
# resistor) and its own library list
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE colib $FX"
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# THE TWELVE ENTRIES: key, menu (under .menubar), label, kind of form, the answer, the lines
# the answer leaves (@S@ this run's scratch folder, @FX@ the fixture's)
set ENT {
  symw {sym {Set symbol width} input 77 {{set symbol_width 77}}}
  snap {view {Set snap value} input 5 {{xschem set cadsnap 5}}}
  grid {view {Set grid spacing} input 40 {{xschem set cadgrid 40}}}
  lw   {view {Set line width} input 3 {{xschem line_width 3}}}
  gps  {view {Set grid point size} input 4 {{set grid_point_size 4}}}
  xh   {option.crosshair {Crosshair size} input 9 {{set crosshair_size 9}}}
  bus  {option {Replace [ and ] for buses in SPICE netlist} input <> {{set bus_replacement_char <>}}}
  nn   {simulation {Set top level netlist name} input {mine 2.spice} {{xschem set netlist_name {mine 2.spice}}}}
  prec {simulation {Set netlist / graph / annotation precision} input 7 {{set_ev_precision 7}}}
  dim  {view {Dim colors} dim 2.0 {{xschem color_dim 2.0}}}
  ndir {simulation {Set netlist Dir} dir @S@/nets {{set local_netlist_dir 0} {set_netlist_dir 1 @S@/nets}}}
  cmp  {hilight {Set schematic to compare and compare with} file @FX@/blk.sch {{xschem compare_schematics @FX@/blk.sch} {set compare_sch 1}}}
}
set ENT [string map [list @S@ $S @FX@ $FX] $ENT]
file mkdir [file join $S nets]

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all); `log` 1
# for a session log of its own in <folder>/logdir. Answers {status, report lines}.
set ::children {}
proc child {tag mode log body {from {}}} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from @RK@ [file join $::here real_keys.py] @S@ $::S @ENT@ $::ENT] {
set d {@DIR@} ; set fx {@FX@} ; set from {@FROM@} ; set RK {@RK@} ; set S {@S@} ; set ENT {@ENT@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range $m 0 80] }
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
# the twelve values as the session holds them (a number in one form)
proc num {v} { if {[string is double -strict $v]} { return [format %g $v] } ; return $v }
proc st {} {
  set o {}
  foreach {k e} {symw {set ::symbol_width} snap {set ::cadsnap} grid {set ::cadgrid} lw {xschem get line_width}
                 gps {set ::grid_point_size} xh {set ::crosshair_size} bus {set ::bus_replacement_char}
                 nn {xschem get netlist_name} prec {set ::ev_precision} dim {set ::dim_value}
                 ndir {set ::netlist_dir} cmp {list [xschem get sch_to_compare] $::compare_sch}} {
    set v ? ; catch {set v [uplevel #0 $e]} ; lappend o $k [cut [num $v]]
  }
  return $o
}
proc wl {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] } ; return $o }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_since {n0} {
  set o {}
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  foreach l [split $new \n] { if {[string trim $l] ne {}} { lappend o [cut [string trim $l]] } }
  return $o
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
if {[info commands winfo] ne {}} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { lappend ::acted msgbox ; return ok }
  catch {rename ::ask_save ::ask_save_child}
  proc ::ask_save {args} { return no }
  proc tops {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu}} { lappend o $w } } ; return [lsort $o] }
  proc newtops {} { set o {} ; foreach w [tops] { if {$w ni $::tops0 && [winfo ismapped $w]} { lappend o $w } } ; return $o }
  proc kids {w} { set o {} ; set q [list $w] ; while {[llength $q]} { set c [lindex $q 0] ; set q [lrange $q 1 end] ; foreach k [winfo children $c] { if {[winfo toplevel $k] eq $w} { lappend o $k ; lappend q $k } } } ; return $o }
  proc btn {w text} { foreach k [kids $w] { if {[winfo class $k] in {Button TButton}} { set t {} ; catch {set t [string trim [$k cget -text]]} ; if {$t eq $text} { return $k } } } ; return {} }
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } else { catch {destroy $w} } }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
  # the form that came is answered or left, `road` says how
  proc act_on {road kind value try} {
    set w [lindex [newtops] end]
    if {$w eq {}} { if {$try < 12} { set ::act_timer [after 250 [list act_on $road $kind $value [incr try]]] } else { lappend ::acted noform } ; return }
    lappend ::acted [winfo toplevel $w]
    switch -- $road {
      ok - empty {
        if {$kind eq {input}} { .dialog.f1.e delete 0 end ; .dialog.f1.e insert 0 [expr {$road eq {empty} ? {} : $value}] ; .dialog.f2.ok invoke }
        if {$kind eq {dim}} { .dim.scale set $value ; update ; after 250 {catch {.dim.ok invoke}} }
        if {$kind eq {dimtick}} { set ::enable_dim_bg 1 ; .dim.scale set $value ; update ; after 250 {catch {.dim.ok invoke}} }
      }
      other {
        lappend ::acted [list switch [catch {xschem new_schematic switch $::othertab} e] [xschem get current_win_path]] ; update
        .dialog.f1.e delete 0 end ; .dialog.f1.e insert 0 $value ; .dialog.f2.ok invoke
      }
      cancel { if {$kind eq {dim}} { .dim.ok invoke } else { set b [btn $w Cancel] ; if {$b eq {}} { lappend ::acted nocancel ; destroy $w } else { $b invoke } } }
      escape { rk k:Escape w:150 ; if {$kind eq {dim}} { after 300 {catch {destroy .dim}} } }
      close  { closew $w }
    }
  }
  # one entry of the menu bar picked, the form met on `road`: {key, raised, what was done, the
  # lines the log gained, the twelve values' own one}
  proc pick {key road} {
    lassign [dict get $::ENT $key] menu label kind value lines
    set ::tops0 [tops] ; set ::acted {}
    set n0 [log_size]
    set m .menubar.$menu ; set idx -1
    catch { set last [$m index end] ; for {set i 0} {$i <= $last} {incr i} { if {![catch {$m entrycget $i -label} l] && $l eq $label} { set idx $i } } }
    if {$idx < 0} { return [list $key noentry] }
    set ::act_timer [after 400 [list act_on $road $kind $value 0]]
    set guard [after 9000 { lappend ::acted guard ; foreach w [newtops] { catch {destroy $w} } }]
    set rc [catch {$m invoke $idx} e]
    after cancel $::act_timer ; after cancel $guard ; update
    return [list $key $rc $::acted [log_since $n0] [dict get [st] $key]]
  }
  # a log given again through the door's runner; every window that comes is noted and closed
  set ::came {}
  proc watch {} { foreach w [newtops] { lappend ::came $w ; catch {closew $w} } ; set ::watch [after 400 watch] }
  proc again {} {
    set ::tops0 [tops] ; set ::watch [after 400 watch]
    set rc [catch {replay_action_log_run $::from} r]
    after cancel $::watch ; update
    return [list $rc $::came [st] [wl]]
  }
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
  }
  catch {ciw_create} ; update
} else {
  proc again {} { set rc [catch {replay_action_log_run $::from} r] ; return [list $rc {} [st] [wl]] }
}
xschem load [file join $fx tbb.sch]
update
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode eq {nogui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 150 [info nameofexecutable]
  if {$mode eq {nogui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-900 end]"
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::S $tag logdir] *] 0] }
proc cut {s} { return [string map [list $::FX/ {<fx>/} $::S/ {<s>/}] $s] }
# the report line of a child that begins with `key`
proc line_of {r key} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $key} { return $l } } ; return {} }
# a child's log from its first line of this suite's session on, with a wire's line after it
proc given_again {tag name} {
  set t [rbin [logfile $tag]]
  set p [file join $::S $name.log]
  wfile $p "$t\nxschem wire 0 -2000 100 -2000"
  return $p
}

set KEYS {symw snap grid lw gps xh bus nn prec dim ndir cmp}
set W1 {0 -1900 100 -1900} ; set W2 {0 -2000 100 -2000}
# the twelve values after every answer, as `st` of a child says them
set VALS [list symw 77 snap 5 grid 40 lw 3 gps 4 xh 9 bus <> nn {mine 2.spice} prec 7 dim 2 ndir <s>/nets cmp {<fx>/blk.sch 1}]

## N (every arm): the twelve values' lines, written by hand, given again without a display
set hand {}
foreach k $KEYS { foreach l [lindex [dict get $ENT $k] 4] { lappend hand $l } }
set HANDLOG [file join $S hand.log]
wfile $HANDLOG "[join [lrange $hand 0 end-2] \n]\nxschem wire 0 -1900 100 -1900\n[join [lrange $hand end-1 end] \n]\nxschem wire 0 -2000 100 -2000"
set r [child n1 nogui 0 "rep \[list again {*}\[again\]\]\nleave" $HANDLOG]
set NOCMP [lreplace $VALS end end {{} 0}]
check "N1-2364 THE VALUES' LINES GIVEN AGAIN WHERE NO DISPLAY IS (the lines an answer of each of the twelve entries leaves, written by hand, a wire before the compare's two lines and a wire after them): eleven values are set, the wire before the compare is drawn; the compare draws into a window and is refused there as before, and the lines after it are not run ({status; {raised; forms; the twelve values; wires}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 {} $NOCMP [list $W1]]]

if {!$GUI} {
  puts "skip: A-2364 L-2364 R-2364 X-2364 the twelve entries picked, answered and left in a second xschem on the display (no display: a form is the display's)"
} elseif {[catch {
  ## A, L: one session per road; every entry in turn, a wire before the compare and after it
  set body {
set o {}
foreach k {symw snap grid lw gps xh bus nn prec dim ndir} { rep [list e {*}[pick $k @ROAD@]] }
rep [list mid [st]]
ciw_type {xschem wire 0 -1900 100 -1900} ; update
rep [list e {*}[pick cmp @ROAD@]]
rep [list end [st] [wl] $::bgerrs]
leave
}
  set okbody [string map [list @DIRANS@ [file join $S nets] @FILEANS@ [file join $FX blk.sch]] {
catch {rename ::tk_chooseDirectory ::tk_chooseDirectory_real} ; proc ::tk_chooseDirectory {args} { return {@DIRANS@} }
catch {rename ::load_file_dialog ::load_file_dialog_real} ; proc ::load_file_dialog {args} { return {@FILEANS@} }
}]
  set rkok 1
  set R(ok) [child ok gui 1 "$okbody\n[string map {@ROAD@ ok} $body]"]
  set R(cancel) [child cancel gui 1 [string map {@ROAD@ cancel} $body]]
  set R(close) [child close gui 1 [string map {@ROAD@ close} $body]]
  set R(escape) [child escape gui 1 "if {!\[rk_ok\]} { rep norealkeys ; leave }\n[string map {@ROAD@ escape} $body]"]
  if {[line_of $R(escape) norealkeys] ne {}} { set rkok 0 ; puts "skip: L-2364 (the road of a real key Escape) no real keys on this display (python3 with XTEST): the forms are left by Cancel and by their window only" }
  set roads [expr {$rkok ? {cancel escape close} : {cancel close}}]
  # what ended a form: this suite's guard (it closes a form that still stands after nine
  # seconds), no form at all, a form with no Cancel that this suite destroyed, or the road's
  # own act
  proc ended {acted} { foreach bad {guard noform nocancel} { if {$bad in $acted} { return $bad } } ; return act }
  proc ent_line {road key} { foreach l [lindex $::R($road) 1] { if {[lindex $l 0] eq {e} && [lindex $l 1] eq $key} { return $l } } ; return {} }

  # what a form that is left leaves: the comment of a door that did nothing with the entry's
  # own command, as one line
  set DECL {
    symw {{# declined: input_line "Enter Symbol width ($symbol_width)" "set symbol_width" $symbol_width}}
    snap {{# declined: input_line "Enter snap value (float):" "xschem set cadsnap" $cadsnap}}
    grid {{# declined: input_line "Enter grid spacing (float):" "xschem set cadgrid" $cadgrid}}
    lw   {{# declined: input_line "Enter linewidth (float):" "xschem line_width"}}
    gps  {{# declined: input_line "Enter Grid point size (int or -1: $grid_point_size)" "set grid_point_size" $grid_point_size}}
    xh   {{# declined: input_line "Enter crosshair size (int, 0 = full screen width):"  "set crosshair_size" $crosshair_size}}
    bus  {{# declined: input_line "Enter two characters to replace default bus \[\] delimiters:" "set bus_replacement_char"}}
    nn   {{# declined: input_line {Set netlist file name} {xschem set netlist_name} [xschem get netlist_name] 40}}
    prec {{# declined: set_ev_precision [input_line "Enter precision (int 1-71):" {} $ev_precision]}}
    dim  {{# declined: color_dim}}
    ndir {{set local_netlist_dir 0} {# declined: set_netlist_dir 1}}
    cmp  {{xschem compare_schematics <fx>/tbb.sch} {set compare_sch 1}}
  }
  foreach k $KEYS {
    lassign [dict get $ENT $k] menu label kind value lines
    set l [ent_line ok $k]
    check "A-2364-$k $label, ANSWERED ($value): the session log gains the value's own line and no other, and the value is set ({raised; the lines gained; the value})" \
      [list [lindex $l 2] [lindex $l 4] [lindex $l 5]] [list 0 [cut $lines] [dict get $VALS $k]]
    set got {} ; set exp {}
    foreach road $roads { lappend got [list [lindex [ent_line $road $k] 4] [ended [lindex [ent_line $road $k] 3]]] ; lappend exp [list [dict get $DECL $k] act] }
    check "L-2364-$k $label, LEFT ([join $roads {, }]): no live line of the form's opening on any of the roads[expr {$k eq {cmp} ? { (a compare with no file chosen is made with the sheet's own file: its line)} : {}}][expr {$k eq {ndir} ? { (the entry sets the folder's setting first: its line)} : {}}], and each form was ended by the road's own act, not by this suite's guard ({the lines gained; what ended the form}, road by road)" \
      $got $exp
  }
  set ENDOK [lrange [line_of $R(ok) end] 1 end]
  check "A-2364-mid after eleven answers, before the compare: the eleven values are the answers ({the twelve values})" \
    [lrange [line_of $R(ok) mid] 1 end] [list $NOCMP]
  check "A-2364-end the session that answered all twelve ends with the compare's file and its tick, the wire typed before the compare, and no error in the background ({the compare's file and tick; wires; errors})" \
    [list [dict get [lindex $ENDOK 0] cmp] [lindex $ENDOK 1] [lindex $ENDOK 2]] [list {<fx>/blk.sch 1} [list $W1] {}]
  set ENDC [lrange [line_of $R(cancel) end] 1 end]

  ## R: the logs given again
  set gok [given_again ok again_ok] ; set gcancel [given_again cancel again_cancel]
  set r [child rok gui 0 "rep \[list again {*}\[again\]\]\nleave" $gok]
  check "R-2364-1 THE LOG OF THE ANSWERED SESSION GIVEN AGAIN, WITH A DISPLAY: no form comes, the twelve values are the session's, the session's wire and the wire after the log's last line are there ({status; {raised; forms that came; the values; wires}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 {} [lindex $ENDOK 0] [list $W1 $W2]]]
  set r [child roknox nogui 0 "rep \[list again {*}\[again\]\]\nleave" $gok]
  check "R-2364-2 THE SAME LOG GIVEN AGAIN WHERE NO DISPLAY IS: eleven values are the session's and the wire before the compare is drawn; the compare is refused there as before (it draws) and the lines after it are not run ({status; {raised; forms; the values; wires}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 {} $NOCMP [list $W1]]]
  set r [child rcancel gui 0 "rep \[list again {*}\[again\]\]\nleave" $gcancel]
  check "R-2364-3 THE LOG OF THE SESSION THAT LEFT EVERY FORM BY ITS CANCEL, GIVEN AGAIN WITH A DISPLAY: no form comes, the values are that session's, its wire and the wire after the last line are there ({status; {raised; forms that came; the values; wires}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 {} [lindex $ENDC 0] [list $W1 $W2]]]

  ## X: the roads beside
  set xbody {
proc one {tag script} { set n0 [log_size] ; set ::tops0 [tops] ; set ::acted {} ; set g [after 9000 { lappend ::acted guard ; foreach w [newtops] { catch {destroy $w} } }] ; set rc [catch {uplevel #0 $script} e] ; after cancel $g ; update ; if {$rc} { lappend ::acted [string range $e 0 120] } ; rep [list $tag $rc [log_since $n0] [dict get [st] symw] [dict get [st] lw] [dict get [st] prec] $::acted] }
# OK on an emptied field
rep [list empty {*}[lrange [pick symw empty] 1 end]]
# another tab in front at OK
xschem new_schematic create {} [file join $fx blk.sch] ; update
set ::othertab {} ; foreach {w n} [xschem tab_list] { if {$w ne {.drw}} { set ::othertab $w } }
xschem new_schematic switch .drw ; update
rep [list other {*}[lrange [pick symw other] 1 end] [xschem get current_win_path]]
xschem new_schematic switch .drw ; update
# a line typed in the Command window, answered and left
one typed_ok { after 500 {act_on ok input 61 0} ; ciw_type {input_line "width" "set symbol_width" 5} }
one typed_left { after 500 {act_on cancel input 0 0} ; ciw_type {input_line "width" "set symbol_width" 5} }
# the key Alt-minus (the same form, opened by the engine), answered and left
one key_ok { after 500 {act_on ok input 2.5 0} ; xschem callback .drw 2 50 50 45 0 0 8 }
one key_left { after 500 {act_on cancel input 0 0} ; xschem callback .drw 2 50 50 45 0 0 8 }
# the Command palette's rule called by hand over an entry's command (the palette holds no
# row for the forms of one value; its own rows are driven in the rows Y)
proc pal {cmd} { set p [::palette_line_begin] ; set rc [catch {uplevel #0 [list by_hand $cmd]} e] ; ::palette_line_ran ; ::palette_line $p {} $cmd $rc }
one pal_ok { after 500 {act_on ok input 33 0} ; pal [.menubar.sym entrycget [.menubar.sym index {Set symbol width}] -command] }
one pal_left { after 500 {act_on cancel input 0 0} ; pal [.menubar.sym entrycget [.menubar.sym index {Set symbol width}] -command] }
one pal_prec_left { after 500 {act_on cancel input 0 0} ; pal [.menubar.simulation entrycget [.menubar.simulation index {Set netlist / graph / annotation precision}] -command] }
# a precision that is refused: the box that says so is answered by its own button
proc box_ok {try} { if {[winfo exists .alert.b1]} { lappend ::acted box ; .alert.b1 invoke } elseif {$try < 24} { after 250 [list box_ok [incr try]] } }
one prec_refused { after 500 {act_on ok input 99 0} ; after 700 {box_ok 0} ; .menubar.simulation invoke [.menubar.simulation index {Set netlist / graph / annotation precision}] }
# the form of the dimming amount keeps its own account
one dimpct_ok { after 500 {act_on ok input 40 0} ; selection_dim_percent_ask }
one dimpct_left { after 500 {act_on cancel input 0 0} ; selection_dim_percent_ask }
# Dim colors with its tick set and the scale moved
set n0 [log_size] ; set ::tops0 [tops] ; set ::acted {}
after 500 {act_on ok dimtick 1.5 0} ; .menubar.view invoke [.menubar.view index {Dim colors}] ; update
rep [list dimtick [log_since $n0] [list [num $::dim_value] [num $::dim_bg] $::enable_dim_bg]]
# a compare on a sheet with no file, the chooser left: given up
xschem new_schematic create {} {} ; update
catch {rename ::load_file_dialog ::load_file_dialog_real} ; proc ::load_file_dialog {args} { return {} }
set n0 [log_size]
.menubar.hilight invoke [.menubar.hilight index {Set schematic to compare and compare with}] ; update
rep [list cmp_nofile [log_since $n0] $::compare_sch [xschem get sch_to_compare]]
rep [list end $::bgerrs]
leave
}
  set X [child x gui 1 $xbody]
  proc xl {key} { return [lrange [line_of $::X $key] 1 end] }
  set SYMW {# declined: input_line "Enter Symbol width ($symbol_width)" "set symbol_width" $symbol_width}
  check "X-2364-1 OK ON AN EMPTIED FIELD sets nothing and is a form that did nothing: the comment, no live line ({raised; what was done; the lines gained; the value})" \
    [xl empty] [list 0 .dialog [list $SYMW] 150]
  check "X-2364-2 A SWITCH TO ANOTHER TAB ASKED FOR WHILE THE FORM WAITS IS NOT MADE (the engine keeps the tab of a command that waits in front), so OK sets the value in the tab the form was opened for and the value's line is that tab's ({raised; what was done: the form, {the switch: raised; the tab in front after it}; the lines gained; the value; the tab in front at the end})" \
    [xl other] [list 0 [list .dialog {switch 0 .drw}] [list {set symbol_width 77}] 77 .drw]
  check "X-2364-3 A LINE TYPED IN THE COMMAND WINDOW IS WRITTEN AS TYPED, answered and left: nothing is added ({raised; the lines gained; the width} of each)" \
    [list [lrange [xl typed_ok] 0 2] [lrange [xl typed_left] 0 2]] \
    [list [list 0 [list {input_line "width" "set symbol_width" 5} {#= 61}] 61] [list 0 [list {input_line "width" "set symbol_width" 5}] 61]]
  check "X-2364-4 THE KEY Alt-minus (the form opened by the engine, no wrapper around it): answered, the log gains the value's line, once; left, it gains nothing ({the lines gained; the line width} of each)" \
    [list [list [lindex [xl key_ok] 1] [lindex [xl key_ok] 3]] [list [lindex [xl key_left] 1] [lindex [xl key_left] 3]]] \
    [list [list [list {xschem line_width 2.5}] 2.5] [list {} 2.5]]
  check "X-2364-5 THE COMMAND PALETTE'S RULE, CALLED BY HAND over the same entry's command (the palette holds no row for it): answered, the value's line once and no line of the opening; left, the comment of a door that did nothing; the precision's entry left, whose command has comment lines of its own: one comment line, nothing live ({the lines gained} of each)" \
    [list [lindex [xl pal_ok] 1] [lindex [xl pal_left] 1] [lindex [xl pal_prec_left] 1]] \
    [list [list {set symbol_width 33}] [list $SYMW] [list {# declined: set_ev_precision [input_line "Enter precision (int 1-71):" {} $ev_precision]}]]
  check "X-2364-6 A PRECISION THAT IS REFUSED set nothing: the comment, no live line; the box that says so is answered by its own button ({raised; the lines gained; the precision; what was done: the form answered, the box answered})" \
    [list [lindex [xl prec_refused] 0] [lindex [xl prec_refused] 1] [lindex [xl prec_refused] 4] [lindex [xl prec_refused] 5]] \
    [list 0 [list {# declined: set_ev_precision [input_line "Enter precision (int 1-71):" {} $ev_precision]}] 4 {.dialog box}]
  check "X-2364-7 THE FORM OF THE DIMMING AMOUNT KEEPS ITS OWN ACCOUNT, as before: answered, its own line; left, its own comment ({the lines gained} of each)" \
    [list [lindex [xl dimpct_ok] 1] [lindex [xl dimpct_left] 1]] \
    [list [list {selection_dim_percent_set 40}] [list {# selection_dim_percent_ask: the amount was not changed}]]
  check "X-2364-8 `Dim colors` WITH ITS TICK SET AND THE SCALE MOVED: the tick's line, then the factor's ({the lines gained; {the factor; the background's factor; the tick}})" \
    [xl dimtick] [list [list {set enable_dim_bg 1} {xschem color_dim 1.5}] {1.5 1.5 1}]
  check "X-2364-9 A COMPARE ON A SHEET WITH NO FILE, THE CHOOSER LEFT, is given up (issue 2343): the comment of a door that did nothing, the compare off, no file set ({the lines gained; the tick; the file})" \
    [xl cmp_nofile] [list [list {# declined: compare_schematics_ask}] 0 {}]
  check "X-2364-10 no error in the background of that session" [xl end] [list {}]

  ## Y: an entry picked while a form stands, and the roads beside it
  set ypre {
# what a door asks to be brought to the front
set ::raised {} ; rename ::raise ::raise_child ; proc ::raise {args} { lappend ::raised $args ; ::raise_child {*}$args }
# what a door does to the keyboard and to the pointer: every call that gives the focus to a
# window or takes a grab (a call that only asks, and a grab let go, are left out)
set ::kbd {}
rename ::focus ::focus_child ; proc ::focus {args} { if {[llength $args] && [lindex $args 0] ni {-displayof -lastfor}} { lappend ::kbd [list focus {*}$args] } ; ::focus_child {*}$args }
rename ::grab ::grab_child ; proc ::grab {args} { if {[llength $args] && [lindex $args 0] ni {current status release}} { lappend ::kbd [list grab {*}$args] } ; ::grab_child {*}$args }
# a wire of this session, and a click on it as the drawing area gets it
xschem wire 0 50 100 50 ; xschem zoom_full ; update
proc click_wire {} {
  set z [xschem get zoom] ; set sx [expr {int(round((50 + [xschem get xorigin]) / $z))}] ; set sy [expr {int(round((50 + [xschem get yorigin]) / $z))}]
  xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 4 $sx $sy 0 1 0 0 ; xschem callback .drw 5 $sx $sy 0 1 0 256 ; update
}
}
  # `Dim colors` picked, picked AGAIN while its form is up, the scale moved, OK
  set G [child g gui 1 "$ypre\n[string map {} {
click_wire ; set c0 [xschem get lastsel] ; xschem unselect_all ; update
set n0 [log_size] ; set ::raised {} ; set ::g {}
set ::di [.menubar.view index {Dim colors}]
after 500 {
  set ::raised {} ; set ::kbd {}
  set rc2 [catch {.menubar.view invoke $::di} e2] ; set kbd2 $::kbd ; update
  set forms {} ; foreach w [winfo children .] { if {[string match .dim* $w] && [winfo toplevel $w] eq $w} { lappend forms $w } }
  lappend ::g $rc2 $forms $kbd2
  catch {.dim.scale set 2.0} ; update
  after 250 {catch {.dim.ok invoke}}
}
set guard [after 9000 { lappend ::g guard ; catch {destroy .dim} }]
set rc1 [catch {.menubar.view invoke $::di} e1]
after cancel $guard ; update ; pause 200
set lines [log_since $n0]
click_wire
rep [list dimtwice $c0 $rc1 $::g $lines [lsearch -all -inline $::raised .dim] [xschem get semaphore] [xschem get lastsel] [num $::dim_value]]
xschem unselect_all ; update
leave
}]"]
  check "Y-2364-1 `Dim colors` PICKED AGAIN WHILE ITS FORM IS UP: the second pick raises nothing, leaves the comment of a door that did nothing and no live `color_dim`, one form stands and is brought to the front, and the pick gives the focus to no window and takes no grab; the form goes on (the scale to 2.0, OK: the factor's line); after it is closed the busy mark reads 0 and a click on a wire selects it ({status; a click selected before; the first pick raised; {the second pick raised; the forms; its calls that give the focus or take a grab}; the lines gained; brought to the front; the mark; a click selected; the factor})" \
    [list [lindex $G 0] [lrange [line_of $G dimtwice] 1 end]] \
    [list 0 [list 1 0 {0 .dim {}} {{# declined: color_dim} {xschem color_dim 2.0}} .dim 0 1 2]]

  set ybody [string map [list @DIRANS@ [file join $S nets]] {
proc under {form picks closer} {
  # `form` (a command that brings up a form and waits) with the entries `picks` picked under it
  # ({key, menu under .menubar, label}; menu `ciw`: the label is a line typed in the Command window).
  # Answers the form's title, each pick, how often the form was brought to the front, the forms
  # that stand, and the calls of the menu's picks that give the focus to a window or take a grab
  set ::raised {} ; set ::f {} ; set ::picks $picks ; set ::closer $closer
  after 600 {
    set ::raised {} ; set ::kbds {}
    lappend ::f [expr {[winfo exists .dialog] ? [wm title .dialog] : {no form}}]
    foreach {key m label} $::picks {
      set z [log_size]
      # (a typed line's own helper gives the focus to the Command window: its calls are not read)
      if {$m eq {ciw}} { set rc [catch {ciw_type $label} e] } else { set ::kbd {} ; set rc [catch {.menubar.$m invoke [.menubar.$m index $label]} e] ; lappend ::kbds {*}$::kbd }
      update
      lappend ::f [list $key $rc [log_since $z]]
    }
    lappend ::f [llength [lsearch -all $::raised .dialog]] [llength [lsearch -all -glob [tops] .dialog*]] $::kbds
    uplevel #0 $::closer
  }
  set guard [after 9000 { lappend ::f guard ; catch {destroy .dialog} }]
  catch {uplevel #0 $form} ; after cancel $guard ; update
  return $::f
}
# under the property form of the wire
xschem select wire 0 ; update
rep [list underprop {*}[under {xschem edit_prop} {symw sym {Set symbol width} lw view {Set line width} prec simulation {Set netlist / graph / annotation precision} dimpct view.seldim {Other...} typed ciw {input_line "Enter Symbol width" "set symbol_width" 150}} {set b [btn .dialog Cancel] ; if {$b ne {}} { $b invoke } else { destroy .dialog }}] [dict get [st] symw]]
xschem unselect_all ; update
# under the form of Tools > Search
rep [list undersearch {*}[under {.menubar.tools invoke [.menubar.tools index Search]} {nn simulation {Set top level netlist name}} {catch {.dialog.but.cancel invoke}}]]
# the Command palette's own rows
catch {rename ::tk_chooseDirectory ::tk_chooseDirectory_real} ; proc ::tk_chooseDirectory {args} { return $::dirans }
proc palrow {id} {
  set label {} ; foreach r $::action_table { if {[dict get $r id] eq $id} { set label [dict get $r label] } }
  command_palette . ; update
  set ::palette_query $label ; palette_refilter
  set at -1 ; set i 0
  foreach r $::palette_rows { if {[dict get $r id] eq $id} { set at $i ; break } ; incr i }
  if {$at < 0} { error "the palette does not list $id" }
  .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $at ; .cmd_palette.l activate $at
  palette_run
}
proc palone {tag id script} {
  set n0 [log_size] ; set ::tops0 [tops] ; set ::acted {}
  set t [after 500 $script]
  set g [after 9000 { lappend ::acted guard ; foreach w [newtops] { catch {destroy $w} } }]
  set rc [catch {palrow $id} e]
  after cancel $t ; after cancel $g ; catch {destroy .cmd_palette} ; update
  rep [list $tag [expr {$rc ? $e : 0}] [log_since $n0] [expr {{guard} in $::acted}]]
}
palone pdim_ok view.dim_colors {act_on ok dim 1.2 0}
palone pdim_left view.dim_colors {act_on cancel dim 0 0}
set ::dirans {@DIRANS@} ; palone pdir_ok simulation.set_netlist_dir {}
set ::dirans {} ; palone pdir_left simulation.set_netlist_dir {}
# the radio entry `Use netlist directory`, picked while another of the three is set
proc radio {tag ans} {
  set ::dirans $ans ; set ::local_netlist_dir 1
  set n0 [log_size]
  set rc [catch {.menubar.simulation invoke [.menubar.simulation index {Use netlist directory}]} e] ; update
  rep [list $tag $rc [log_since $n0] $::local_netlist_dir]
}
radio radio_ok {@DIRANS@}
radio radio_left {}
# `Dim colors`: the tick alone; then both factors moved apart
proc dimform {tag steps} {
  set n0 [log_size] ; set ::tops0 [tops] ; set ::steps $steps
  after 500 { uplevel #0 $::steps ; update ; after 250 {catch {.dim.ok invoke}} }
  set g [after 9000 { catch {destroy .dim} }]
  set rc [catch {.menubar.view invoke [.menubar.view index {Dim colors}]} e]
  after cancel $g ; update
  rep [list $tag $rc [log_since $n0] [list [num $::dim_value] [num $::dim_bg] $::enable_dim_bg]]
}
dimform tickonly { set ::enable_dim_bg 1 }
dimform apart { .dim.scale set 1.5 ; update ; set ::enable_dim_bg 0 ; .dim.scale set 0.7 ; update }
rep [list end $::bgerrs]
leave
}]
  set Y [child y gui 1 "$ypre\n$ybody"]
  proc yl {key} { return [lrange [line_of $::Y $key] 1 end] }
  set LW [lindex [dict get $DECL lw] 0]
  set PREC {# declined: set_ev_precision [input_line "Enter precision (int 1-71):" {} $ev_precision]}
  check "Y-2364-2 ENTRIES OF ONE VALUE PICKED WHILE THE PROPERTY FORM OF A WIRE STANDS: no second form comes; `Set symbol width` and `Set line width` leave the comment of a door that did nothing and no live opening, and bring the form that stands to the front; the precision's entry (it passes no command) and the dimming amount's (it keeps its own account of the log) leave their ONE comment each, as before, and bring nothing to the front; the form's line TYPED in the Command window there is written as the comment of a typed line that did nothing; no pick of the menu gives the focus to a window or takes a grab; nothing is set ({status; a form stands; each pick: raised, the lines gained; times the form was brought to the front; forms; the menu picks' calls that give the focus or take a grab; the width})" \
    [list [lindex $Y 0] [expr {[lindex [yl underprop] 0] ne {no form}}] [lrange [yl underprop] 1 end]] \
    [list 0 1 [list [list symw 0 [list $SYMW]] [list lw 0 [list $LW]] [list prec 0 [list $PREC]] [list dimpct 0 [list {# selection_dim_percent_ask: the amount was not changed}]] [list typed 0 [list {# declined: input_line "Enter Symbol width" "set symbol_width" 150}]] 3 1 {} 150]]
  check "Y-2364-3 `Set top level netlist name` PICKED WHILE THE FORM OF Tools > Search STANDS: the comment, no live opening, the form that stands brought to the front, the focus given to no window and no grab taken ({the form; the pick: raised, the lines gained; times brought to the front; forms; the pick's calls that give the focus or take a grab})" \
    [yl undersearch] [list Search [list nn 0 [list {# declined: input_line {Set netlist file name} {xschem set netlist_name} [xschem get netlist_name] 40}]] 1 1 {}]
  check "Y-2364-4 THE COMMAND PALETTE'S OWN ROW `Dim colors`: answered, the factor's line as the menu's entry leaves it; left, the comment of a door that did nothing ({raised; the lines gained; ended by this suite's guard} of each)" \
    [list [yl pdim_ok] [yl pdim_left]] [list [list 0 [list {xschem color_dim 1.2}] 0] [list 0 [list {# declined: color_dim}] 0]]
  check "Y-2364-5 THE COMMAND PALETTE'S OWN ROW `Set netlist Dir`: answered, the setting's line and the folder's as the menu's entry leaves them; left, the setting's line and the comment ({raised; the lines gained; ended by this suite's guard} of each)" \
    [list [yl pdir_ok] [yl pdir_left]] [list [list 0 [list {set local_netlist_dir 0} {set_netlist_dir 1 <s>/nets}] 0] [list 0 [list {set local_netlist_dir 0} {# declined: set_netlist_dir 1}] 0]]
  check "Y-2364-6 THE RADIO ENTRY `Use netlist directory` writes the setting by both its writers (the folder's own and the radio's), the same value: answered, with the folder's line between; left, with the comment between ({raised; the lines gained; the setting} of each)" \
    [list [yl radio_ok] [yl radio_left]] \
    [list [list 0 [list {set local_netlist_dir 0} {set_netlist_dir 1 <s>/nets} {set ::local_netlist_dir 0}] 0] [list 0 [list {set local_netlist_dir 0} {# declined: set_netlist_dir 1} {set ::local_netlist_dir 0}] 0]]
  check "Y-2364-7 `Dim colors`, THE TICK ALONE SET (nothing moved): the tick's line ({raised; the lines gained; {the factor; the background's factor; the tick}})" \
    [yl tickonly] [list 0 [list {set enable_dim_bg 1}] {1.2 0 1}]
  check "Y-2364-8 `Dim colors`, BOTH FACTORS MOVED APART (the scale to 1.5 with the tick set, the tick taken off, the scale to 0.7): the background's factor, the tick off, the factor ({raised; the lines gained; {the factor; the background's factor; the tick}})" \
    [yl apart] [list 0 [list {xschem color_dim 1.5} {set enable_dim_bg 0} {xschem color_dim 0.7}] {0.7 1.5 0}]
  check "Y-2364-9 no error in the background of that session" [yl end] [list {}]
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2364 nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheets, and the fixture's files are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2364 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2364 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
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
