## test_left_form_and_thing_in_hand_2373.tcl -- issue 2373: a form that was left, and a pick
## that is back with a thing in hand, leave no line that opens the form again.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_left_form_and_thing_in_hand_2373
##
## WHAT THE USER MET. Tools > `Search` picked and left by Cancel: the session log held
## `property_search`, and the log given again stood at the Search form and waited. The same
## for the header's text, File > `Reload`, the layer's colour and `Make symbol from
## schematic`. Tools > `Insert text`, a text typed and put down: the log held `xschem
## place_text` before the text's own line, and given again it waited at the text's form; the
## same at the image's chooser and at File > `Merge`, and a net label's entry left a label on
## the pointer with nobody at it.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), started under `timeout`. The fixture is this suite's (a scratch folder).
##
## N  (every arm) the list of the commands that are measured, and the menu's wrapper given a
##    stand-in menu in a second xschem with no display
## C  the five forms picked in the menu bar and left (Cancel, the window's close, the real
##    key Escape), answered, and picked while another entry's form stands
## D  the entries that take a thing in hand or bring a placing form up: answered and put
##    down, left, given up by Escape, with a selection let go at the pick
## G  Tools > `Grab screen area` keeps its line
## T  the same commands typed in the Command window are written as typed
## K  the Command palette's rows: of two of them, and of three of the five forms and Reload
## R  the logs of C and D given again with a display, Q with none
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
set S [test_scratch left_form_2373]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2373_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2373_WHY)] || $::env(A2373_WHY) eq {}} { return }
  set f [open $::env(A2373_WHY) a] ; puts $f $s ; close $f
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

# THE FIXTURE: a bench tbb.sch with a wire and two resistors, a sheet to merge (one wire), an
# image of one pixel, and its own library list
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
wfile [file join $FX tbb.sch] "$head\nN 100 -300 300 -300 {lab=NA}\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 500 200 0 0 {name=R2 value=1k}"
wfile [file join $FX mrg.sch] "$head\nN 0 0 60 0 {lab=MRG}"
set f [open [file join $FX dot.png] w] ; fconfigure $f -translation binary
puts -nonewline $f [binary decode base64 {iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==}]
close $f
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]"
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# THE ENTRIES: {menu, label, the kind of form that comes, the value an answer puts in, the
# title of that form, the entry's command}
set ENT [string map [list @FX@ $FX] {
  hdr    {prop  {Edit Header/License text}    header {* hdr 2373}   {Text input}       update_schematic_header}
  reload {file  Reload                        alert  {}             Alert              action_reload}
  color  {view  {Change current layer color}  color  {}             Color              change_color}
  search {tools Search                        search R1             Search             property_search}
  mksym  {sym   {Make symbol from schematic}  symview {}            {Make symbol view} {make_symbol_dialog [xschem get schname]}}
  text   {tools {Insert text}                 text   hello          {Enter text}       {xschem place_text}}
  image  {tools {Insert JPG/PNG/SVG image}    file   @FX@/dot.png   Open               {xschem add_image}}
  merge  {file  Merge                         load   @FX@/mrg.sch   {Merge file}       {xschem merge}}
  lab0   {sym   {Place net wire label}        hand   {}             {}                 {xschem net_label 0}}
  lab2   {sym   {Place schematic input port}  hand   {}             {}                 {xschem net_label 2}}
  lab3   {sym   {Place schematic output port} hand   {}             {}                 {xschem net_label 3}}
  pin    {sym   {Place symbol pin}            hand   {}             {}                 {xschem add_symbol_pin}}
  wlab   {sym   {Add Wire Label}              hand   {}             {}                 {xschem add_wire_label}}
  grab   {tools {Grab screen area}            hand   {}             {}                 {xschem grabscreen}}
}]
proc title_of {k} { return [lindex [dict get $::ENT $k] 4] }
proc cmd_of {k} { return [lindex [dict get $::ENT $k] 5] }
proc declined {k} { return "# declined: [cmd_of $k]" }

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all), with a
# session log of its own in <folder>/logdir. Answers {status, report lines}.
set ::children {}
proc child {tag mode body} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home] ; file mkdir [file join $dir logdir]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @S@ $::S @RK@ [file join $::here real_keys.py] @ENT@ $::ENT] {
set d {@DIR@} ; set fx {@FX@} ; set S {@S@} ; set RK {@RK@} ; set ENT {@ENT@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
# (a report is one word of the file: a text of several lines stays whole)
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f [list $s] ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range $m 0 80] }
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
proc leave {} {
  catch {xschem abort_operation}
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
proc gained {n0} { set f [open [xschem get actionlog_filename] r] ; fconfigure $f -translation binary ; seek $f $n0 ; set t [read $f] ; close $f ; return $t }
# what a text of the log holds, command by command (a word that holds line ends makes one
# command of several lines); the lines the Command window adds for a result or an error are
# left out
proc cmds {t} {
  set o {} ; set cur {}
  foreach l [split $t \n] {
    if {$cur eq {}} {
      set s [string trim $l]
      if {$s eq {} || [string match {#=*} $s] || [string match {#!*} $s]} continue
      if {[string index $s 0] eq {#}} { lappend o $s ; continue }
    }
    append cur $l
    if {[info complete $cur]} { lappend o [string trim $cur] ; set cur {} } else { append cur \n }
  }
  if {$cur ne {}} { lappend o $cur }
  return $o
}
# the same in short: a device's line as its symbol, a text's as its text, a paste's as its
# file, a rectangle's as its two words; every other line whole
proc brief {ls} {
  set o {}
  foreach l $ls {
    if {[string index $l 0] eq {#} || [catch {llength $l}]} { lappend o [cut $l] ; continue }
    switch -glob -- $l {
      {xschem instance *} { lappend o [list xschem instance [file tail [lindex $l 2]]] }
      {xschem text *}     { lappend o [list xschem text [lindex $l 6] [lindex $l end]] }
      {xschem paste *}    { lappend o [list xschem paste [lindex $l end-1] [file tail [lindex $l end]]] }
      {xschem rect *}     { lappend o {xschem rect} }
      default             { lappend o [cut $l] }
    }
  }
  return $o
}
# what is in hand (the selection's bit left out); the sheet: texts, devices, wires, images;
# what is selected
proc hand {} { set h ? ; catch {set h [expr {[xschem get ui_state] & ~8}]} ; return $h }
proc st {} { set o {} ; foreach q {texts instances wires {rects 2}} { set v ? ; catch {set v [xschem get {*}$q]} ; lappend o $v } ; return $o }
proc sel {} { set o {} ; catch {set o [lsort [xschem selected_set]]} ; return $o }
# the fixture loaded anew: nothing in hand, nothing selected, no placing form up
proc fresh {} {
  catch {xschem abort_operation}
  catch {destroy .addpin} ; catch {destroy .addlabel} ; catch {destroy .cmd_palette}
  catch {xschem set_modify 0}
  xschem load [file join $::fx tbb.sch]
  catch {xschem unselect_all}
  catch {set ::addpin::name {}} ; catch {set ::addlabel::name {}}
  catch {xschem set cadsnap 10}
  unset -nocomplain ::ran_to_end
  catch {xschem set_modify 0}
  catch {update}
}
set ::GUIC [expr {[info commands winfo] ne {}}]
set ::acted {} ; set ::note {}
proc note {s} { lappend ::note $s }
# what the step's log holds so far, in short
proc sofar {} { return [brief [cmds [gained $::n0]]] }
if {$::GUIC} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { set m {} ; catch {set m [dict get $args -message]} ; lappend ::acted [list box $m] ; return ok }
  catch {rename ::ask_save ::ask_save_child}
  proc ::ask_save {args} { return no }
  # the windows on the screen (Tk's file chooser is kept, withdrawn, for its next use: a
  # window counts while it is mapped)
  proc tops {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && [winfo ismapped $w]} { lappend o $w } } ; return [lsort $o] }
  proc newtops {} { set o {} ; foreach w [tops] { if {$w ni $::tops0} { lappend o $w } } ; return $o }
  proc kids {w} { set o {} ; set q [list $w] ; while {[llength $q]} { set c [lindex $q 0] ; set q [lrange $q 1 end] ; foreach k [winfo children $c] { if {[winfo toplevel $k] eq $w} { lappend o $k ; lappend q $k } } } ; return $o }
  proc btn {w text} { foreach k [kids $w] { if {[winfo class $k] in {Button TButton}} { set t {} ; catch {set t [string trim [$k cget -text]]} ; if {$t eq $text} { return $k } } } ; return {} }
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } else { catch {destroy $w} } }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
  proc scr {x y} {
    set xo [xschem get xorigin]; set yo [xschem get yorigin]; set zm [xschem get zoom]
    list [expr {int(round(($x+$xo)/$zm))}] [expr {int(round(($y+$yo)/$zm))}]
  }
  # the pointer goes to a place of the sheet; a click there; the key Escape there
  proc hover {x y} { lassign [scr $x $y] sx sy ; xschem callback .drw 6 $sx $sy 0 0 0 0 ; catch {update} }
  proc click {x y} {
    lassign [scr $x $y] sx sy
    xschem callback .drw 6 $sx $sy 0 0 0 0 ; catch {update}
    xschem callback .drw 4 $sx $sy 0 1 0 0 ; catch {update}
    xschem callback .drw 5 $sx $sy 0 1 0 256 ; catch {update} ; pause 300
  }
  proc esc {x y} { lassign [scr $x $y] sx sy ; xschem callback .drw 6 $sx $sy 0 0 0 0 ; xschem callback .drw 2 $sx $sy 65307 0 0 0 ; catch {update} ; pause 200 }
  # an entry picked inside another entry's wait: the lines the log gained by it, in short
  proc inner {key} {
    lassign [dict get $::ENT $key] menu label
    set n0 [log_size]
    set m .menubar.$menu
    catch {$m invoke [$m index $label]} ; catch {update}
    return [brief [cmds [gained $n0]]]
  }
  # the form that came is answered or left, `road` says how
  proc act_on {road kind value try} {
    set w [lindex [newtops] end]
    if {$w eq {}} { if {$try < 14} { set ::act_timer [after 250 [list act_on $road $kind $value [incr try]]] } else { lappend ::acted noform } ; return }
    lappend ::acted [wm title $w]
    switch -- $road {
      ok {
        switch -- $kind {
          header { .dialog.textinput delete 1.0 end ; .dialog.textinput insert 1.0 $value ; .dialog.f1.b1 invoke }
          alert  { .alert.b1 invoke }
          color  { [btn $w OK] invoke }
          search {
            set ::search_select 1 ; set ::search_exact 0
            .dialog.custom.e delete 0 end ; .dialog.custom.e insert 0 name
            .dialog.val.e delete 0 end ; .dialog.val.e insert 0 $value
            .dialog.but.ok invoke
          }
          text   { .dialog.f2.txt delete 1.0 end ; .dialog.f2.txt insert 1.0 $value ; .dialog.buttons.ok invoke }
          file   { $w.contents.f2.ent delete 0 end ; $w.contents.f2.ent insert 0 $value ; $w.contents.f2.ok invoke }
          load   { .load.buttons_bot.entry delete 0 end ; .load.buttons_bot.entry insert 0 $value ; .load.buttons_bot.ok invoke }
          default { lappend ::acted noanswer ; destroy $w }
        }
      }
      cancel {
        set b [btn $w Cancel] ; if {$b eq {}} { set b [btn $w No] }
        if {$b eq {}} { lappend ::acted nocancel ; destroy $w } else { $b invoke }
      }
      escape { catch {raise $w} ; catch {focus -force $w} ; catch {update} ; rk k:Escape w:150 }
      close  { closew $w }
      inside { lappend ::acted [list hdr [inner hdr]] [list search [inner search]] ; .dialog.but.cancel invoke }
    }
  }
  # one entry of the menu bar picked, the form that comes met on `road` (none: no form is
  # waited for); answers what the pick raised
  proc pick {key {road none}} {
    lassign [dict get $::ENT $key] menu label kind value
    set ::tops0 [tops]
    set m .menubar.$menu ; set idx -1
    catch {set idx [$m index $label]}
    if {$idx < 0 || $idx eq {none}} { lappend ::acted noentry ; return 1 }
    set ::act_timer {}
    if {$road ne {none}} { set ::act_timer [after 400 [list act_on $road $kind $value 0]] }
    set guard [after 9000 { lappend ::acted guard ; foreach w [newtops] { catch {destroy $w} } }]
    set rc [catch {$m invoke $idx} e]
    catch {after cancel $::act_timer} ; after cancel $guard ; catch {update}
    if {$rc} { lappend ::acted [list raised [string range $e 0 60]] }
    return $rc
  }
  # a line typed in the Command window, the form that comes met on `road`
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
    catch {update}
  }
  proc typed {key {road none}} {
    lassign [dict get $::ENT $key] menu label kind value title cmd
    set ::tops0 [tops]
    set ::act_timer {}
    if {$road ne {none}} { set ::act_timer [after 400 [list act_on $road $kind $value 0]] }
    set guard [after 9000 { lappend ::acted guard ; foreach w [newtops] { catch {destroy $w} } }]
    ciw_type $cmd
    catch {after cancel $::act_timer} ; after cancel $guard ; catch {update}
  }
  # the Command palette's row of an entry, run
  proc palette {key {road none}} {
    lassign [dict get $::ENT $key] menu label kind value
    set ::tops0 [tops]
    set id {} ; foreach r $::action_table { if {[dict exists $r label] && [dict get $r label] eq $label} { set id [dict get $r id] } }
    command_palette . ; update
    set ::palette_query $label ; palette_refilter
    set at -1 ; set i 0
    foreach r $::palette_rows { if {[dict get $r id] eq $id} { set at $i ; break } ; incr i }
    if {$at < 0} { lappend ::acted norow ; return }
    .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $at ; .cmd_palette.l activate $at
    set ::tops0 [tops]
    set ::act_timer {}
    if {$road ne {none}} { set ::act_timer [after 400 [list act_on $road $kind $value 0]] }
    set guard [after 9000 { lappend ::acted guard ; foreach w [newtops] { catch {destroy $w} } }]
    catch {palette_run}
    catch {after cancel $::act_timer} ; after cancel $guard ; catch {destroy .cmd_palette} ; catch {update}
  }
  set ::came {}
  proc watch {} { foreach w [newtops] { lappend ::came [winfo name $w] ; catch {closew $w} } ; set ::watch [after 400 watch] }
  catch {ciw_create} ; update
}
# one step of a session on the fixture loaded anew: `before` is carried out first and is no
# part of what is read. Reported: {s, name, what was raised, what was done to a form, what
# the step noted on its way, the lines the log gained in short, what is in hand at the end,
# the sheet, the selection}. The lines are kept as a log of their own with one more line,
# which says that a replay came to its end.
proc step {name script {before {}}} {
  fresh
  if {$::GUIC} { set ::tops0 [tops] }
  catch {uplevel #0 $before} ; catch {update}
  set ::acted {} ; set ::note {}
  set ::n0 [log_size]
  set rc [catch {uplevel #0 $script} e]
  catch {update}
  set t [gained $::n0]
  wfile [file join $::d $name.log] "$t\nset ::ran_to_end $name"
  rep [list s $name [expr {$rc ? [string range $e 0 80] : 0}] $::acted $::note [brief [cmds $t]] [hand] [st] [sel]]
}
# logs given again, one after the other, on the fixture loaded anew, through the door's
# runner: {r, name, what the runner answered (1: it ran to the last line), whether the last
# line was reached, the windows that came or were left up (each is closed), what is in hand, the sheet, the
# selection}
proc again_all {files} {
  foreach p $files {
    set name [file rootname [file tail $p]]
    fresh
    set ::came {}
    if {$::GUIC} { set ::tops0 [tops] ; set ::watch [after 400 watch] }
    set rc [catch {replay_action_log_run $p} r]
    if {$::GUIC} { after cancel $::watch }
    catch {update}
    # a window that the log left up counts as one that came
    if {$::GUIC} { foreach w [newtops] { lappend ::came [winfo name $w] ; catch {closew $w} } ; catch {update} }
    rep [list r $name [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $name}] $::came [hand] [st] [sel]]
  }
}
xschem load [file join $fx tbb.sch]
catch {update}
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode ne {gui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 240 [info nameofexecutable]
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
proc n_of {r name} { foreach l [lindex $r 1] { if {[lindex $l 0] eq {n} && [lindex $l 1] eq $name} { return [lrange $l 2 end] } } ; return {no report} }
proc seg {tag name} { return [file join $::S $tag $name.log] }

set START {xschem unselect_all 1 start}
set SELR1 {xschem select instance R1}
set WIRE {xschem wire 0 -1000 100 -1000}
set IMGLINES [list {xschem unselect_all} {xschem set rectcolor 2} {xschem rect} {xschem set rectcolor 4} {xschem select rect 2 0}]

## N (every arm): the list, and the menu's wrapper given a stand-in menu where no display is.
## The stand-in answers the three questions the wrapper asks a menu (the entry's command, its
## kind, the pick itself); the wrapper, the engine and the log are the tree's own.
set rn [child n1 nogui {
set o {}
foreach c {{xschem place_text} {xschem add_image} {xschem merge} {xschem net_label 0} {xschem net_label 2} {xschem net_label 3}
           {xschem add_symbol_pin} {xschem add_wire_label} { xschem  net_label   0 }
           {xschem grabscreen} {xschem merge /a/file.sch} {xschem add_symbol_pin -place} {xschem add_wire_label -place}
           {xschem net_label} {xschem net_label 7} {xschem wire} {xschem place_text ; xschem wire 0 0 10 0} property_search {}} {
  set a ? ; catch {set a [::menu_pick_places $c]} ; lappend o $a
}
rep [list n list $o]
proc ::menu_real_.standin {sub args} {
  switch -- $sub {
    invoke    { return [uplevel #0 $::standin_cmd] }
    entrycget { return [expr {[lindex $args 1] eq {-command} ? $::standin_cmd : {}}] }
    type      { return command }
    default   { return 0 }
  }
}
proc spick {name cmd} {
  fresh
  set ::standin_cmd $cmd
  set n0 [log_size]
  set rc [catch {::menu_invoke_logged .standin ::menu_real_.standin invoke 0} e]
  rep [list n $name $rc [brief [cmds [gained $n0]]] [expr {[hand] != 0}] [lindex [st] 1]]
}
spick lab0 {xschem net_label 0}
spick lab3 {xschem net_label 3}
spick text {xschem place_text}
spick snap {xschem set cadsnap 20}
leave
}]
check "N1-2373 THE COMMANDS THAT ARE MEASURED WHERE THEY ARE BACK: the text's, the image's and the merge's opening, a net label of each of the four kinds, the pin's and the wire label's form, also with blanks around the words; and not a screen grab, a merge that names its file, a form's own `-place`, a label with no kind or an unknown one, a wire, two commands on one line, another proc, nothing (1 or 0 for each)" \
  [list [lindex $rn 0] [n_of $rn list]] [list 0 [list {1 1 1 1 1 1 1 1 1 0 0 0 0 0 0 0 0 0 0}]]
check "N2-2373 THE MENU'S WRAPPER WHERE NO DISPLAY IS, a net label's command: the pick is back with the label in hand and the log gains no line, for the wire label's kind and for the output port's ({raised; the lines; whether a thing is in hand; the sheet's devices} of each)" \
  [list [n_of $rn lab0] [n_of $rn lab3]] [list {0 {} 1 3} {0 {} 1 3}]
check "N3-2373 THE SAME WRAPPER, the text's command where no form can come: back with nothing in hand, it leaves the comment of a door that did nothing; a command that is not in the list and writes its own line leaves that line once ({raised; the lines; in hand; devices} of each)" \
  [list [n_of $rn text] [n_of $rn snap]] [list [list 0 [list {# declined: xschem place_text}] 0 2] [list 0 [list {xschem set cadsnap 20}] 0 2]]

if {!$GUI} {
  puts "skip: C-2373 D-2373 G-2373 T-2373 K-2373 R-2373 Q-2373 the entries picked in a second xschem on the display, and their logs given again (no display: a menu and a form are the display's)"
} elseif {[catch {
  set PC {hdr reload color search mksym}
  ## C: the five forms, left by Cancel and by the window's close; answered; inside another
  set body {}
  foreach k $PC { foreach road {cancel close} { append body "step c_${k}_$road { pick $k $road }\n" } }
  foreach k {hdr reload color search} { append body "step c_${k}_ok { pick $k ok }\n" }
  append body "step c_inside { pick search inside }\nrep \[list end \$::bgerrs\]\nleave\n"
  set rc [child c1 gui $body]
  foreach {id road how} {C1 cancel {LEFT BY ITS Cancel (the question of Reload by its No)} C2 close {LEFT BY ITS WINDOW'S CLOSE}} {
    set got {} ; set exp {}
    foreach k $PC { lappend got [s_of $rc c_${k}_$road 2 6] ; lappend exp [list 0 [list [title_of $k]] {} [list [declined $k]] 0] }
    check "$id-2373 EACH OF THE FIVE FORMS PICKED IN THE MENU BAR AND $how: the log holds the comment of a door that did nothing and no live line (the header's text, Reload, the layer's colour, Search, Make symbol: {raised; the form that came; -; the lines; in hand} of each)" \
      [list [lindex $rc 0] $got] [list 0 $exp]
  }
  check "C4-2373 ANSWERED, EACH WRITES WHAT IT WROTE: the header's text its own line, Reload the engine's, the layer's colour the entry's command, Search the search that was made ({the form; -; the lines} of each)" \
    [list [s_of $rc c_hdr_ok 3 5] [s_of $rc c_reload_ok 3 5] [s_of $rc c_color_ok 3 5] [s_of $rc c_search_ok 3 5]] \
    [list [list {{Text input}} {} [list {xschem set header_text {* hdr 2373}}]] [list Alert {} [list {xschem reload}]] [list Color {} [list change_color]] [list Search {} [list {xschem search regex 1 name R1}]]]
  check "C5-2373 PICKED WHILE THE SEARCH FORM STANDS (it holds no grab): the header's entry and the Search entry make no second form and each leaves its comment; the form that stands, left by Cancel after them, leaves its own ({the form, what each pick inside wrote; -; all the lines})" \
    [s_of $rc c_inside 3 5] \
    [list [list Search [list hdr [list [declined hdr]]] [list search [list [declined search]]]] {} [list [declined hdr] [declined search] [declined search]]]

  ## D: the entries that take a thing in hand or bring a placing form up
  set rd [child d1 gui {
step d_text_put     { pick text ok ; note [list [hand] [sofar]] ; click 480 -100 }
step d_text_cancel  { pick text cancel }
step d_text_close   { pick text close }
step d_image_put    { pick image ok ; note [list [hand] [sofar]] ; click 480 -100 }
step d_image_cancel { pick image cancel }
step d_merge_put    { pick merge ok ; note [list [hand] [sofar]] ; click 480 -100 }
step d_merge_cancel { pick merge cancel }
step d_lab0_put     { pick lab0 ; note [list [hand] [sofar]] ; click 480 -100 }
step d_lab2_put     { pick lab2 ; note [list [hand] [sofar]] ; click 480 -100 }
step d_lab3_put     { pick lab3 ; note [list [hand] [sofar]] ; click 480 -100 }
step d_lab0_esc     { pick lab0 ; hover 480 -100 ; esc 480 -100 }
step d_lab0_esc_sel { ciw_type {xschem select instance R1} ; pick lab0 ; hover 480 -100 ; esc 480 -100 ; ciw_type {xschem wire 0 -1000 100 -1000} }
step d_lab0_wait    { pick lab0 ; xschem set cadsnap 20 ; esc 480 -100 }
step d_pin_put      { pick pin ; note [list [hand] [sofar] [winfo exists .addpin]] ; set ::addpin::name PINX ; addpin::on_name_change ; catch {update} ; note [hand] ; click 480 -100 ; note [sofar] ; catch {.addpin.b.close invoke} ; catch {update} }
step d_pin_left     { pick pin ; note [list [hand] [sofar] [winfo exists .addpin]] ; closew .addpin ; catch {update} }
step d_wlab_put     { pick wlab ; note [list [hand] [sofar] [winfo exists .addlabel]] ; set ::addlabel::name LABX ; addlabel::on_name_change ; catch {update} ; note [hand] ; click 200 -300 ; note [sofar] ; catch {closew .addlabel} ; catch {update} }
step d_wlab_left    { pick wlab ; note [list [hand] [sofar] [winfo exists .addlabel]] ; closew .addlabel ; catch {update} }
step d_image_left_sel { ciw_type {xschem select instance R1} ; pick image cancel }
step d_image_put_sel  { ciw_type {xschem select instance R1} ; pick image ok ; click 480 -100 }
step g_grab         { pick grab ; note [list [hand] [sofar]] }
rep [list end $::bgerrs]
leave
}]
  check "D1-2373 Tools > `Insert text`, A TEXT TYPED AND PUT DOWN: the pick is back with the text in hand and has written no line; the log holds the text's own line and no line that opens the form ({raised; the form; in hand and the lines after the pick; the lines; in hand at the end; texts, devices, wires, images})" \
    [list [lindex $rd 0] [s_of $rd d_text_put 2 7]] [list 0 [list 0 [list {Enter text}] [list [list 1056 {}]] [list {xschem text hello selected}] 0 {1 2 1 0}]]
  check "D2-2373 THE TEXT'S FORM LEFT by Cancel and by its window's close: nothing in hand, and the log holds the comment of a door that did nothing ({the form; -; the lines; in hand} of each)" \
    [list [s_of $rd d_text_cancel 3 6] [s_of $rd d_text_close 3 6]] [list [list {{Enter text}} {} [list [declined text]] 0] [list {{Enter text}} {} [list [declined text]] 0]]
  check "D3-2373 Tools > `Insert JPG/PNG/SVG image`, A FILE CHOSEN AND THE IMAGE PUT DOWN: back with the image in hand and no line; the log holds the image's own lines; THE CHOOSER LEFT: the comment ({the form; in hand and the lines after the pick; the lines; in hand; the sheet}; {the form; -; the lines; in hand})" \
    [list [s_of $rd d_image_put 3 7] [s_of $rd d_image_cancel 3 6]] \
    [list [list Open [list [list 16416 {}]] $IMGLINES 0 {0 2 1 1}] [list Open {} [list [declined image]] 0]]
  check "D4-2373 File > `Merge`, A FILE CHOSEN AND THE SHEET PUT DOWN: back with the sheet in hand and no line; the log holds the paste's line with the file's name; THE FORM LEFT: the comment ({the form; in hand and the lines after the pick; the lines; in hand; the sheet}; {the form; -; the lines; in hand})" \
    [list [s_of $rd d_merge_put 3 7] [s_of $rd d_merge_cancel 3 6]] \
    [list [list {{Merge file}} [list [list 288 {}]] [list {xschem paste -file mrg.sch}] 0 {0 2 2 0}] [list {{Merge file}} {} [list [declined merge]] 0]]
  check "D5-2373 A NET LABEL OF THREE KINDS (Symbol > `Place net wire label`, `Place schematic input port`, `Place schematic output port`), PUT DOWN: each pick is back with the label in hand and no line; the log holds the label's own line ({in hand and the lines after the pick; the lines; in hand; the sheet} of each)" \
    [list [s_of $rd d_lab0_put 4 7] [s_of $rd d_lab2_put 4 7] [s_of $rd d_lab3_put 4 7]] \
    [list [list [list [list 16416 {}]] [list {xschem instance lab_wire.sym}] 0 {0 3 1 0}] [list [list [list 16416 {}]] [list {xschem instance ipin.sym}] 0 {0 3 1 0}] [list [list [list 16416 {}]] [list {xschem instance opin.sym}] 0 {0 3 1 0}]]
  check "D6-2373 A LABEL GIVEN UP BY Escape: the start is no line of the log, so the give-up writes none, as after the label's key; WITH R1 SELECTED BEFORE THE PICK, the selection that the pick let go has its line before the next line of the log ({the lines; in hand; the sheet; the selection} of each)" \
    [list [s_of $rd d_lab0_esc 5 8] [s_of $rd d_lab0_esc_sel 5 8]] \
    [list [list {} 0 {0 2 1 0} {}] [list [list $SELR1 $START $WIRE] 0 {0 2 2 0} {}]]
  check "D7-2373 THE WAIT FOR THE PICK'S OWN LINE ENDS WITH THE PICK: a command that writes its own line, given bare right after the pick with no event of the sheet between, is not taken for the label's start; Escape after it writes no line ({the lines; in hand})" \
    [s_of $rd d_lab0_wait 5 6] [list [list {xschem set cadsnap 20}] 0]
  check "D8-2373 Symbol > `Place symbol pin`: back with its form up, nothing in hand and no line; A NAME TYPED AND THE PIN PUT DOWN: the pin's own line; THE FORM CLOSED WITH NOTHING PUT DOWN: no line and nothing made ({what the step noted: {in hand, the lines, the form up}, in hand with the name typed, the lines after the click; the lines; the sheet} of each)" \
    [list [s_of $rd d_pin_put 4 5] [lindex [s_of $rd d_pin_put 7 7] 0] [s_of $rd d_pin_left 4 5] [lindex [s_of $rd d_pin_left 7 7] 0]] \
    [list [list [list [list 0 {} 1] 16416 [list {xschem instance iopin.sym}]] [list {xschem instance iopin.sym}]] {0 3 1 0} [list [list [list 0 {} 1]] {}] {0 2 1 0}]
  check "D9-2373 Symbol > `Add Wire Label`: back with its form up, nothing in hand and no line; A NAME TYPED AND THE LABEL PUT ON THE WIRE: the label's own line; THE FORM CLOSED WITH NOTHING PUT DOWN: no line and nothing made ({as for the pin} of each)" \
    [list [s_of $rd d_wlab_put 4 5] [lindex [s_of $rd d_wlab_put 7 7] 0] [s_of $rd d_wlab_left 4 5] [lindex [s_of $rd d_wlab_left 7 7] 0]] \
    [list [list [list [list 0 {} 1] 16416 [list {xschem instance lab_pin.sym}]] [list {xschem instance lab_pin.sym}]] {0 3 1 0} [list [list [list 0 {} 1]] {}] {0 2 1 0}]
  check "D10-2373 THE IMAGE'S PICK WITH R1 SELECTED lets R1 go before its chooser comes. THE CHOOSER LEFT: the line of the selection let go stands before the comment; THE IMAGE PUT DOWN: the image's own lines say it and no other line does ({the lines; in hand; the sheet; the selection}; {the lines})" \
    [list [s_of $rd d_image_left_sel 5 8] [s_of $rd d_image_put_sel 5 5]] \
    [list [list [list $SELR1 $START [declined image]] 0 {0 2 1 0} {}] [list [list $SELR1 {*}$IMGLINES]]]
  check "G1-2373 Tools > `Grab screen area` IS NOT IN THE LIST: its pick is back with the band armed and leaves its line as before ({in hand and the lines after the pick})" \
    [s_of $rd g_grab 4 4] [list [list [list 131072 [list {xschem grabscreen}]]]]

  ## the real key Escape on each form
  set body "if {!\[rk_ok\]} { rep norealkeys ; leave }\n"
  foreach k {hdr reload color search mksym text image merge} { append body "step e_$k { pick $k escape }\n" }
  append body "leave\n"
  set re [child e1 gui $body]
  if {[lsearch -exact [lindex $re 1] norealkeys] >= 0} {
    puts "skip: C3-2373 the forms left by the REAL key Escape -- no real keys on this display (python3 with XTEST): they are left by Cancel and by their window only"
  } else {
    set got {} ; set exp {}
    foreach k {hdr reload color search mksym text image merge} { lappend got [s_of $re e_$k 3 6] ; lappend exp [list [list [title_of $k]] {} [list [declined $k]] 0] }
    check "C3-2373 EACH FORM LEFT BY THE REAL KEY Escape (the five forms, the text's form, the image's chooser, the Merge form): the comment of a door that did nothing and no live line ({the form; -; the lines; in hand} of each)" \
      [list [lindex $re 0] $got] [list 0 $exp]
  }

  ## T: the same commands typed in the Command window
  set body {}
  foreach {k road} {hdr cancel reload cancel color cancel search cancel mksym cancel text cancel image cancel merge cancel lab0 none lab2 none pin none wlab none} {
    append body "step t_$k { typed $k $road }\n"
  }
  append body "leave\n"
  set rt [child t1 gui $body]
  set got {} ; set exp {}
  foreach k {hdr reload color search mksym text image merge lab0 lab2 pin wlab} { lappend got [s_of $rt t_$k 5 5] ; lappend exp [list [list [cmd_of $k]]] }
  check "T1-2373 THE SAME TWELVE COMMANDS TYPED IN THE COMMAND WINDOW (a form that comes is left by Cancel) are written as typed, each as its one line ({the lines} of each)" \
    [list [lindex $rt 0] $got] [list 0 $exp]

  ## K: the Command palette's row
  set rk [child k1 gui {
step k_image_cancel { palette image cancel }
step k_lab0         { palette lab0 ; note [hand] }
step k_hdr_cancel    { palette hdr cancel }
step k_color_cancel  { palette color cancel }
step k_search_cancel { palette search cancel }
step k_reload_cancel { palette reload cancel }
leave
}]
  check "K1-2373 THE COMMAND PALETTE'S ROW of the image's entry, the chooser left: the comment a pick of the menu's entry leaves; ITS ROW of a net label: the label in hand and no line ({the form; -; the lines}; {in hand; the lines})" \
    [list [lindex $rk 0] [s_of $rk k_image_cancel 3 5] [s_of $rk k_lab0 4 5]] [list 0 [list Open {} [list [declined image]]] [list 16416 {}]]
  set got {} ; set exp {}
  foreach k {hdr color search} { lappend got [s_of $rk k_${k}_cancel 3 5] ; lappend exp [list [list [title_of $k]] {} [list [declined $k]]] }
  check "K2-2373 THE COMMAND PALETTE'S ROWS of the header's text, the layer's colour and Search, each form left by Cancel: the comment a pick of the menu's entry leaves; ITS ROW of Reload, which the palette does not write, the question left by No: no line ({the form; -; the lines} of each)" \
    [list $got [s_of $rk k_reload_cancel 3 5]] [list $exp [list Alert {} {}]]

  ## R, Q: the logs given again
  set LEFT {} ; foreach k $PC { lappend LEFT [seg c1 c_${k}_cancel] } ; lappend LEFT [seg c1 c_inside]
  foreach n {d_text_cancel d_image_cancel d_merge_cancel d_pin_left d_wlab_left d_lab0_esc d_lab0_esc_sel d_image_left_sel} { lappend LEFT [seg d1 $n] }
  set PUT {} ; foreach n {d_text_put d_image_put d_merge_put d_lab0_put d_lab2_put d_lab3_put d_pin_put d_wlab_put d_image_put_sel} { lappend PUT [seg d1 $n] }
  set rr [child r1 gui "again_all {[concat $LEFT $PUT]}\nrep \[list end \$::bgerrs\]\nleave"]
  set rq [child q1 nogui "again_all {[concat $LEFT $PUT]}\nleave"]
  foreach {tag r how} [list R $rr {WITH A DISPLAY} Q $rq {WITH NO DISPLAY}] {
    set got {} ; set exp {}
    foreach p $LEFT {
      set n [file rootname [file tail $p]]
      lappend got [r_of $r $n 2 6]
      lappend exp [list 1 1 {} 0 [expr {$n eq {d_lab0_esc_sel} ? {0 2 2 0} : {0 2 1 0}}]]
    }
    check "${tag}1-2373 THE LOGS OF THE FORMS THAT WERE LEFT AND OF THE THINGS GIVEN UP, GIVEN AGAIN $how: each runs to its last line, no window comes, nothing is in hand and the sheet is the session's ({answer; the last line reached; the windows that came; in hand; the sheet} of each)" \
      [list [lindex $r 0] $got] [list 0 $exp]
    set got {} ; set exp {}
    foreach p $PUT {
      set n [file rootname [file tail $p]]
      lappend got [r_of $r $n 2 6]
      lappend exp [list 1 1 {} 0 [lindex [s_of $rd $n 7 7] 0]]
    }
    check "${tag}2-2373 THE LOGS OF THE THINGS PUT DOWN, GIVEN AGAIN $how (a text, an image, a merged sheet, a label of three kinds, a pin, a wire label, an image after a selection): each runs to its last line, waits nowhere, leaves nothing in hand and makes the session's sheet ({answer; the last line reached; the windows that came; in hand; the sheet} of each)" \
      [list [lindex $r 0] $got] [list 0 $exp]
    check "${tag}3-2373 THE SELECTION THAT A PICK LET GO IS LET GO AGAIN $how: after the label given up and after the image's chooser left, each begun with R1 selected, nothing is selected (the selection of each)" \
      [list [r_of $r d_lab0_esc_sel 7 7] [r_of $r d_image_left_sel 7 7]] {{{}} {{}}}
  }
} e]} {
  check "C-2373 D-2373 G-2373 T-2373 K-2373 R-2373 Q-2373 the rows on the display ran to their end" $e {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2373 nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheets, and the fixture's files are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2373 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2373 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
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
