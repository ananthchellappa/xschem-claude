## test_window_to_look_at_writes_no_line_2374.tcl -- issue 2374: the pick of an entry that
## only brings up a window to look at writes no line into the session log.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_window_to_look_at_writes_no_line_2374
##
## WHAT WAS MET. Properties > `View`, Tools > `Calculator`, `Results Display Window`, `Net
## highlight styles...`, `Execute TCL command` and `Library Manager`, Simulation > `List
## running sub-processes`, View > Show/Hide > `Visible layers`, Help > `Show Keybindings`,
## `Keybindings (from table)` and `Tip of the day (quiz)...` bring up a window and change
## nothing of the sheet, and the pick wrote the entry's command into the session log. Given
## again with a display that line brought the window up with nobody at it; with no display
## it ended the replay there for those whose command needs a display, so what the session did
## after it was not done. The Library Manager's line was the engine's own and stood in the
## log of every session that starts with the manager up. The key `=` wrote the opening of
## Execute TCL command, and the keys Shift-B, `p` and `l` the opening of their form.
## File > `Component browser` wrote the opening of its chooser before the line of the
## instance that was taken from it: given again with no display the replay ended at the
## opening and the instance was not made. Symbol > List of nets > `Print list of highlight
## nets` and the one with buses expanded wrote the engine's line, by the menu and by the
## key `j`: given again it left a `View data` window up. So did the line of Simulation >
## `Changelog from current hierarchy`; `View last job data` and `View last job errors` wrote
## their whole script.
##
## N  every arm: the one list of these commands, the switch of the menu's wrapper and of the
##    palette's row, and what a key leaves.
## M  with a display, in a second xschem with a session log of its own: each entry picked
##    brings its window up and writes no line; C the same line typed in the Command window
##    is written as typed, and so is one text of the bare launch and a second command, whose
##    log given again does the second; P the Command palette's row writes no line; K the keys.
## F  a session that picked every entry and then typed a wire: its log holds the wire's line
##    alone; R that log given to a fresh xschem with a display, Q with none.
## L  a start that opens the Library Manager writes no line; its log given again; the launch
##    with an empty name is the bare launch.
## T  a typed opening given again with no display ends the replay there (the issue's Limits).
## B  File > `Component browser`: a symbol taken and put down leaves the instance's line
##    alone, as its key does; that log given again makes the instance, no chooser left up.
## H  the lists of highlighted nets: the key `j` writes no line; the forms that make pins
##    and labels keep their line and the line of their put-down. The key of the labels with
##    a prefix, Alt-Shift-J, wrote the put-down alone: given again that line put down what
##    the clipboard of the replaying session held. It writes the form's line as the menu's
##    entry does, and its log given again makes the label.
## J  Simulation > `View last job data` and `View last job errors` show their text and
##    write no line (the changelog of the hierarchy is one of the entries of M). They are of
##    the list by their whole text: an entry of the designer's own that begins like one of
##    them and does more writes its line.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  catch { xschem set_modify 0 }
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set S [test_scratch look_2374]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc ::store_geom {args} {}

## the commands, as the menu's entries hold them, and as a person types them
set ENT {
  view   {xschem view_prop}                {xschem view_prop}
  calc   {calc::open}                      {calc::open}
  rdw    {rdw::open}                       {rdw::open}
  procs  "\n      list_running_cmds\n    " {list_running_cmds}
  bk     {show_bindkeys}                   {show_bindkeys}
  kbhelp {show_keybindings_help}           {show_keybindings_help}
  quiz   {startup_quiz::show}              {startup_quiz::show}
  nhse   {net_hilight_style_editor}        {net_hilight_style_editor}
  layers "\n          select_layers\n          xschem redraw\n       " {select_layers ; xschem redraw}
  tclcmd {tclcmd}                          {tclcmd}
  libmgr {xschem library_manager}          {xschem library_manager}
  cb     {action_component_browser}        {action_component_browser}
  hl1    {xschem print_hilight_net 1}      {xschem print_hilight_net 1}
  hl3    {xschem print_hilight_net 3}      {xschem print_hilight_net 3}
  chlog  "\n    viewdata \[list_hierarchy\]\n  " {viewdata [list_hierarchy]}
}
proc ans {p args} { if {[catch {$p {*}$args} r]} { return "raised: $r" } ; return $r }
set got {} ; set exp {}
foreach {n cmd typed} $ENT { lappend got [ans ::menu_pick_shows_window $cmd] ; lappend exp 1 }
check "N1-2374 THE ONE LIST OF THE COMMANDS THAT ONLY BRING UP A WINDOW TO LOOK AT answers 1 for each entry's command as its menu entry holds it (the View data window, the Calculator, the Results Display Window, the list of running commands, the two key windows, the tip of the day, the styles editor, Visible layers, Execute TCL command, the Library Manager, the Component browser's chooser, the two lists of highlighted nets, the changelog of the hierarchy), and 0 for a command that goes on after one, for the Library Manager's form that names a cell, for the door that edits, for the layers' command alone and for a command that only begins with one's name" \
  [list $got [ans ::menu_pick_shows_window {xschem view_prop ; xschem redraw}] [ans ::menu_pick_shows_window {xschem library_manager {devices res}}] \
        [ans ::menu_pick_shows_window {xschem edit_prop}] [ans ::menu_pick_shows_window {select_layers}] [ans ::menu_pick_shows_window {tclcmd_close}] [ans ::menu_pick_shows_window {calc::open_more}]] \
  [list $exp 0 0 0 0 0 0]
set got {}
foreach {n cmd typed} $ENT { lappend got [ans ::menu_pick_begins_gesture $cmd] }
check "N2-2374 THE SWITCH THAT THE MENU'S WRAPPER AND THE PALETTE'S ROW READ answers 1 for each of them, as before for a gesture's entry (1) and for an entry that acts (0)" \
  [list $got [ans ::menu_pick_begins_gesture {xschem wire}] [ans ::menu_pick_begins_gesture {xschem netlist -erc}]] [list $exp 1 0]
set d0 [ans ::palette_line_doors]
check "N4-2374 THE FORMS OF THE HIGHLIGHTED NETS' COMMAND THAT MAKE THINGS ARE NOT OF THE LIST, AND A KEY BOUND TO A COMMAND OF THE LIST LEAVES NOTHING: the forms that make pins and labels answer 0 and a key leaves their command; a key leaves nothing for the Component browser's command and for the two lists ({the list for the three forms that make things; what a key leaves for them; what a key leaves for the browser, the list, the list with buses expanded})" \
  [list [list [ans ::menu_pick_shows_window {xschem print_hilight_net 0}] [ans ::menu_pick_shows_window {xschem print_hilight_net 2}] [ans ::menu_pick_shows_window {xschem print_hilight_net 4}]] \
        [list [ans ::key_line_due {xschem print_hilight_net 0} $d0] [ans ::key_line_due {xschem print_hilight_net 2} $d0] [ans ::key_line_due {xschem print_hilight_net 4} $d0]] \
        [list [ans ::key_line_due action_component_browser $d0] [ans ::key_line_due {xschem print_hilight_net 1} $d0] [ans ::key_line_due {xschem print_hilight_net 3} $d0]]] \
  {{0 0 0} {1 1 1} {0 0 0}}
set got {}
foreach t [list \
    {if {[info exists execute(data,last)]} { xschem wire 0 -500 100 -500 }} \
    {if {[info exists execute(error,last)]} {} else { xschem wire 0 -500 100 -500 }} \
    {if { [info exists execute(data,last)] && $execute(data,last) ne {} } { viewdata $execute(data,last) } ; xschem wire 0 -500 100 -500} \
    "if { \[info exists execute(data,last)\] && \$execute(data,last) ne {} } { viewdata \$execute(data,last) }\nxschem wire 0 -500 100 -500" \
    {if {[info exists execute(data,last)] || 1} { xschem set_modify 1 }}] {
  lappend got [list [ans ::menu_pick_shows_window $t] [ans ::menu_pick_begins_gesture $t] [ans ::key_line_due $t $d0]]
}
check "N5-2374 A COMMAND THAT ONLY BEGINS LIKE THE SCRIPT OF `View last job data` OR `View last job errors` AND DOES MORE IS NOT OF THE LIST: the script's test with a body that draws a wire; with an empty body and a wire in its other arm; the script's first arm and a wire after it, on the same line and on a second line; the test widened and a body that marks the sheet ({the list; the switch of the menu's wrapper; what a key leaves} for each: not of the list, no gesture, the command)" \
  $got {{0 0 1} {0 0 1} {0 0 1} {0 0 1} {0 0 1}}
if {!$GUI} { puts "skip: K3-2374 H1-2374 H2-2374 H3-2374 B1-2374 B2-2374 J1-2374 J2-2374 the key of a list, the forms that make things and the key of the labels with a prefix, the Component browser's chooser, the last job's texts and an entry of the designer's own made from one of them (no display: no menu and no chooser is built)" }
check "N3-2374 WHAT A KEY LEAVES, BY THE SAME LISTS: nothing for a command that only brings up a window to look at; the command for a command outside the lists; the comment of a door that did nothing where a door said so while the command ran; for a command that brings a placing form up, the comment where it is back with no form and nothing in hand ({Execute TCL command; the tip of the day; a zoom; a zoom with a door that did nothing; the wire label's form, not up})" \
  [list [ans ::key_line_due tclcmd $d0] [ans ::key_line_due startup_quiz::show $d0] [ans ::key_line_due {xschem zoom_full} $d0] \
        [ans ::key_line_due {xschem zoom_full} [expr {[string is integer -strict $d0] ? $d0 - 1 : 0}]] [ans ::key_line_due {xschem add_wire_label} $d0]] \
  {0 0 1 2 2}

if {!$GUI} {
  puts "skip: M1-2374 C1-2374 C2-2374 P1-2374 K1-2374 K2-2374 F1-2374 R1-2374 Q1-2374 L1-2374 L2-2374 L3-2374 L4-2374 T1-2374 T2-2374 a pick of the menu bar and a key (no display: no menu is built)"
  t_finish
}

# THE FIXTURE: a sheet with one wire and one resistor
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
wfile [file join $FX t.sch] "$head\nN 0 0 100 0 {lab=A}\nC {devices/res.sym} 200 0 0 0 {name=R1 value=1k}"
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"
set RCL [file join $S rcl] ; wfile $RCL "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset launch_library_manager 1"

# A SECOND XSCHEM: `mode` gui (on this suite's display), nogui (no display at all) or start
# (on this suite's display, started as a person starts it, with the rc file that opens the
# Library Manager: the script runs once the start is over), each with a session log of its
# own in <folder>/logdir. Answers {status, report lines}.
proc child {tag mode body} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home] ; file mkdir [file join $dir logdir]
  set pre [string map [list @DIR@ $dir @FX@ $::FX @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1 ; set ::cli_opt_pipe 0
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f [list $s] ; close $f }
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range $m 0 80] }
proc wl {} { set o {} ; for {set i 0} {$i < [xschem get wires]} {incr i} { lappend o [lrange [xschem wire_coord $i] 0 3] } ; return [lsort $o] }
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
proc gained {n0} { set f [open [xschem get actionlog_filename] r] ; fconfigure $f -translation binary ; seek $f $n0 ; set t [read $f] ; close $f ; return $t }
# the lines of a text that are no comment (a result's and an error's lines are comments)
proc live {t} { set o {} ; foreach l [split $t \n] { set l [string trim $l] ; if {$l ne {} && [string index $l 0] ne {#}} { lappend o $l } } ; return $o }
proc comments {t} { set o {} ; foreach l [split $t \n] { set l [string trim $l] ; if {[string match {# declined:*} $l] || [string match {# failed:*} $l]} { lappend o $l } } ; return $o }
proc norm {s} { return [regsub -all {\s+} [string trim $s] { }] }
set ::GUIC [expr {[info commands winfo] ne {}}]
proc pause {ms} { set ::p_ 0 ; after $ms {set ::p_ 1} ; vwait ::p_ }
if {$::GUIC} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { return ok }
  proc tops {} { set o {} ; foreach w [winfo children .] { if {[winfo toplevel $w] eq $w && [winfo class $w] ne {Menu} && [winfo ismapped $w]} { lappend o $w } } ; return [lsort $o] }
  proc newtops {} { set o {} ; foreach w [tops] { if {$w ni $::tops0} { lappend o $w } } ; return $o }
  proc closew {w} { set h [wm protocol $w WM_DELETE_WINDOW] ; if {$h ne {}} { catch {uplevel #0 $h} } ; catch {destroy $w} }
  proc kids {w} { set o {} ; set q [list $w] ; while {[llength $q]} { set c [lindex $q 0] ; set q [lrange $q 1 end] ; foreach k [winfo children $c] { if {[winfo toplevel $k] eq $w} { lappend o $k ; lappend q $k } } } ; return $o }
  proc btn {w text} { foreach k [kids $w] { if {[winfo class $k] in {Button TButton}} { set t {} ; catch {set t [string trim [$k cget -text]]} ; if {$t eq $text} { return $k } } } ; return {} }
  # the entry of the menu bar whose command, its blanks made one, is `cmd`
  proc entry_by {cmd} {
    set q [list .menubar]
    while {[llength $q]} {
      set m [lindex $q 0] ; set q [lrange $q 1 end]
      catch {uplevel #0 [$m cget -postcommand]}
      set n [$m index end] ; if {$n eq {none}} continue
      for {set i 0} {$i <= $n} {incr i} {
        set ty [$m type $i]
        if {$ty eq {cascade}} { set sm [$m entrycget $i -menu] ; if {$sm ne {} && [winfo exists $sm]} { lappend q $sm } ; continue }
        if {$ty eq {command} && [norm [$m entrycget $i -command]] eq $cmd} { return [list $m $i] }
      }
    }
    return {}
  }
  proc pick {cmd} { lassign [entry_by $cmd] m i ; if {$m eq {}} { return {no entry} } ; catch {$m invoke $i} ; update ; return picked }
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
    update
    return typed
  }
  # the row of the Command palette whose command, its blanks made one, is `cmd`, run as Return runs it
  proc palette_pick {cmd} {
    set row {}
    foreach r $::action_table { if {[dict get $r type] eq {command} && [norm [dict get $r command]] eq $cmd} { set row $r ; break } }
    if {$row eq {}} { return {no row} }
    catch {command_palette .} ; update
    set ::palette_query [dict get $row label] ; catch {palette_refilter} ; update
    set i -1 ; set k 0
    foreach r $::palette_rows { if {[dict get $r id] eq [dict get $row id]} { set i $k ; break } ; incr k }
    if {$i < 0} { catch {destroy .cmd_palette} ; return {row not listed} }
    .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $i ; .cmd_palette.l activate $i
    catch {palette_run} ; update
    return row
  }
  # a key on the sheet, through the engine's own road of a key
  proc key {sym state} { focus -force .drw ; update ; xschem callback .drw 2 50 50 $sym 0 0 $state ; update ; return key }
  # a form that waits is left by its Cancel, once it is up
  proc leave_form {try} {
    set n [newtops]
    if {![llength $n]} { if {$try < 40} { set ::lf_timer [after 200 [list leave_form [incr try]]] } ; return }
    set w [lindex $n 0] ; lappend ::formsaw [wm title $w]
    set b [btn $w Cancel]
    if {$b ne {}} { catch {$b invoke} } else { closew $w }
  }
  # the form of a text that waits is answered: `text` put in and OK, once it is up
  proc answer_form {text try} {
    if {![winfo exists .dialog.f1.b1] || ![winfo ismapped .dialog]} { if {$try < 40} { set ::lf_timer [after 200 [list answer_form $text [incr try]]] } ; return }
    lappend ::formsaw [wm title .dialog]
    .dialog.textinput delete 1.0 end ; .dialog.textinput insert 1.0 $text ; update
    .dialog.f1.b1 invoke
  }
  catch {ciw_create} ; update
  set ::base_tops [tops]
}
# the fixture loaded anew, nothing selected, every window that came closed
proc fresh {} {
  if {$::GUIC} { catch {destroy .cmd_palette} ; foreach w [tops] { if {$w ni $::base_tops} { closew $w } } ; update }
  catch {xschem abort_operation}
  catch {xschem set_modify 0}
  xschem load [file join $::fx t.sch]
  catch {xschem set_modify 0} ; catch {xschem reload} ; catch {xschem set_modify 0} ; catch {xschem unselect_all}
  unset -nocomplain ::ran_to_end
  update
}
# one door: `before` is no part of what is read; then {what the door answered; how many
# windows came and stayed; the live lines the log gained; its comments of a door; what is in hand}
proc step {name script {before {}}} {
  fresh
  catch {uplevel #0 $before} ; update
  set ::tops0 [tops] ; set ::formsaw {}
  set n0 [log_size]
  set guard [after 9000 { lappend ::formsaw guard ; foreach w_ [newtops] { catch {destroy $w_} } }]
  set rc [catch {uplevel #0 $script} r]
  pause 350 ; after cancel $guard
  set t [gained $n0]
  rep [list s $name [expr {$rc ? "raised: [string range $r 0 60]" : $r}] [llength [newtops]] [live $t] [comments $t] [expr {[xschem get ui_state] & ~8}] $::formsaw]
}
# a log given again on the fixture loaded anew: {the runner's answer; whether the last line
# was reached; the windows that came; the wires; the sheet's mark; what is in hand}
proc again {name p} {
  fresh
  if {$::GUIC} { set ::tops0 [tops] }
  set rc [catch {replay_action_log_run $p} r]
  if {$::GUIC} { pause 500 } else { update }
  set came {} ; if {$::GUIC} { foreach w [newtops] { lappend came [winfo name $w] } }
  rep [list r $name [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $name}] $came [wl] [xschem get modified] [expr {[xschem get ui_state] & ~8}]]
}
xschem load [file join $fx t.sch]
update
# where the log stands once this session is set up
set ::n_pre [log_size]
}]
  wfile [file join $dir child.tcl] [expr {$mode eq {start} ? "$pre\nafter 1500 {\n$body\n}" : "$pre\n$body"}]
  set cmd [list exec env]
  if {$mode eq {nogui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 200 [info nameofexecutable]
  if {$mode eq {nogui}} { lappend cmd --nogui }
  lappend cmd --pipe
  if {$mode ne {start}} { lappend cmd -q }
  lappend cmd --norecent --rcfile [expr {$mode eq {start} ? $::RCL : $::RC}] --logdir [file join $dir logdir]
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [rbin [file join $dir report.txt]] ; llength $rep}
  if {[info exists ::env(A2374_WHY)] && $::env(A2374_WHY) ne {}} {
    set f [open $::env(A2374_WHY) a] ; puts $f "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-900 end]" ; close $f
  }
  return [list $st $rep]
}
proc s_of {r name {from 2} {to end}} { foreach l [lindex $r 1] { if {[lindex $l 0] eq {s} && [lindex $l 1] eq $name} { return [lrange $l $from $to] } } ; return {no report} }
proc r_of {r name {from 2} {to end}} { foreach l [lindex $r 1] { if {[lindex $l 0] eq {r} && [lindex $l 1] eq $name} { return [lrange $l $from $to] } } ; return {no report} }
proc v_of {r name} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $name} { return [lrange $l 1 end] } } ; return {no report} }
proc norm {s} { return [regsub -all {\s+} [string trim $s] { }] }

set WIRE {xschem wire 0 -700 100 -700}
set W0 {0 0 100 0} ; set WD {0 -700 100 -700}
if {[catch {
  ## M, C, P, K: every door of every command, in one session; F: the family's session
  set rs [child s1 gui [string map [list @ENT@ $ENT @WIRE@ $WIRE @HERE@ $here] {
foreach {n cmd typed} {@ENT@} {
  set c1 [norm $cmd]
  set before [expr {$n eq {view} ? {xschem select instance R1} : ($n in {hl1 hl3} ? {xschem select wire 0 ; xschem hilight ; xschem unselect_all} : {})}]
  step m_$n [list pick $c1] $before
  step c_$n [list ciw_type $typed] $before
  step p_$n [list palette_pick $c1] $before
}
# the keys: Ctrl-Shift-Q (View), `/` (Show Keybindings), `=` (Execute TCL command)
step k_view   {key 81 5} {xschem select instance R1}
step k_bk     {key 47 0}
step k_tclcmd {key 61 0}
# the lists of highlighted nets, the wire's net highlighted first: the key `j`, and
# Alt-Ctrl-J, which the engine carries out itself; then the forms that make pins and labels,
# by the menu's entry, put down by a click
set HI {xschem select wire 0 ; xschem hilight ; xschem unselect_all}
proc click {x y} { xschem callback .drw 6 $x $y 0 0 0 0 ; update ; xschem callback .drw 4 $x $y 0 1 0 0 ; update ; xschem callback .drw 5 $x $y 0 1 0 256 ; update }
proc put_down {} { pause 200 ; set h [expr {[xschem get ui_state] & ~8}] ; click 420 320 ; pause 300 ; xschem callback .drw 2 300 300 65307 0 0 0 ; update ; return $h }
step k_j    {key 106 0} $HI
step k_acj  {key 106 12} $HI
step m_pins {pick {xschem print_hilight_net 0} ; put_down} $HI
step m_labs {pick {xschem print_hilight_net 4} ; put_down} $HI
# the labels with a prefix: by the key Alt-Shift-J (its lines kept as a log of their own) and
# by the menu's entry, put down by a click; the answer is {what was in hand; the label of
# every instance after}
proc labs {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { set l ? ; catch {set l [xschem getprop instance $i lab]} ; lappend o $l } ; return [lsort $o] }
proc kept {name script before} {
  fresh
  catch {uplevel #0 $before} ; update
  set ::tops0 [tops] ; set ::formsaw {}
  set n0 [log_size]
  set rc [catch {uplevel #0 $script} r]
  pause 350
  set t [gained $n0]
  wfile [file join $::d $name.log] "[string trimright $t \n]\nset ::ran_to_end $name"
  rep [list s $name [expr {$rc ? "raised: [string range $r 0 60]" : $r}] [llength [newtops]] [live $t] [comments $t] [expr {[xschem get ui_state] & ~8}] $::formsaw]
}
kept k_ilabs {key 74 9 ; set h_ [put_down] ; list $h_ [labs]} $HI
step m_ilabs {pick {xschem print_hilight_net 2} ; set h_ [put_down] ; list $h_ [labs]} $HI
# File > `Component browser`: the resistor taken from the chooser and put down by a click,
# the chooser closed by its Escape; by the menu's entry (its lines kept as a log of their
# own), and by Shift-Ins, the engine's own key of the same chooser
proc cb_take {} {
  if {![winfo exists .load]} { return {no chooser} }
  set at -1
  for {set i 0} {$i < [.load.l.paneleft.list size]} {incr i} {
    .load.l.paneleft.list selection clear 0 end ; .load.l.paneleft.list selection set $i ; .load.l.paneleft.list activate $i
    event generate .load.l.paneleft.list <<ListboxSelect>> ; update
    set at [lsearch -exact [.load.l.paneright.f.list get 0 end] res.sym]
    if {$at >= 0} break
  }
  if {$at < 0} { return {no resistor in the chooser} }
  .load.l.paneright.f.list selection clear 0 end ; .load.l.paneright.f.list selection set $at ; .load.l.paneright.f.list activate $at
  file_dialog_right_listboxselect 1 ; update
  if {!([xschem get ui_state] & 8192)} { catch {file_dialog_place_symbol} ; update }
  set h [expr {([xschem get ui_state] & 8192) != 0}]
  click 420 320 ; pause 300 ; xschem callback .drw 2 300 300 65307 0 0 0 ; update
  if {[winfo exists .load]} { catch {uplevel #0 [bind .load <Escape>]} ; update }
  return [list $h [xschem get instances]]
}
# one door as `step` drives it, the lines it wrote kept as a log of their own
proc step_kept {name script} {
  fresh
  set ::tops0 [tops] ; set ::formsaw {}
  set n0 [log_size]
  set guard [after 9000 { lappend ::formsaw guard ; foreach w_ [newtops] { catch {destroy $w_} } }]
  set rc [catch {uplevel #0 $script} r]
  pause 350 ; after cancel $guard
  set t [gained $n0]
  wfile [file join $::d $name.log] "[string trimright $t \n]\nset ::ran_to_end $name"
  rep [list s $name [expr {$rc ? "raised: [string range $r 0 60]" : $r}] [llength [newtops]] [live $t] [comments $t] [expr {[xschem get ui_state] & ~8}] $::formsaw]
}
step_kept m_cbtake {pick action_component_browser ; pause 300 ; cb_take}
step k_cbtake {key 65379 1 ; pause 300 ; cb_take}
# Simulation > `View last job data` and `View last job errors`, with a text in the slot where
# a job leaves its data and its errors; picked by their label (their command is a script of
# the menu), the answer is what the one list says of that command
proc pick_label {label} {
  set q [list .menubar]
  while {[llength $q]} {
    set m [lindex $q 0] ; set q [lrange $q 1 end]
    catch {uplevel #0 [$m cget -postcommand]}
    set last [$m index end] ; if {$last eq {none}} continue
    for {set i 0} {$i <= $last} {incr i} {
      set ty [$m type $i]
      if {$ty eq {cascade}} { set sm [$m entrycget $i -menu] ; if {$sm ne {} && [winfo exists $sm]} { lappend q $sm } ; continue }
      if {$ty eq {command} && [$m entrycget $i -label] eq $label} {
        set held [$m entrycget $i -command]
        catch {$m invoke $i} ; update
        return [::menu_pick_shows_window $held]
      }
    }
  }
  return {no entry}
}
step m_jobdata {pick_label {View last job data}} {set ::execute(data,last) {the data of a job}}
step m_joberr  {pick_label {View last job errors}} {set ::execute(error,last) {the errors of a job}}
unset -nocomplain ::execute(data,last) ::execute(error,last)
# an entry of the designer's own, made from the stock one: it begins like `View last job data`
# and goes on with a second command. Picked as a hand picks it: a real click on the bar's
# word and a real click on the entry of the menu that comes; where no real click is to be
# had, by the entry's own invoke, and the answer says which
set ::RK [file join {@HERE@} real_keys.py]
proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; return $r }
proc menubar_win {} {
  if {[winfo exists .#menubar]} { return .#menubar }
  foreach w [winfo children .] { if {[winfo class $w] eq {Menu} && ![catch {$w cget -type} t] && $t eq {menubar}} { return $w } }
  return {}
}
proc posted {name} {
  set c [list .#menubar.#menubar#$name .menubar.$name]
  set mb [menubar_win] ; if {$mb ne {}} { foreach w [winfo children $mb] { if {[string match *#$name $w]} { lappend c $w } } }
  foreach m $c { if {[winfo exists $m] && [winfo ismapped $m]} { return $m } }
  return {}
}
proc real_pick {name label} {
  set mb [menubar_win] ; set i -1
  if {$mb ne {} && [string match {real_keys: ran*} [rk w:10]]} {
    set last [$mb index end]
    for {set k 0} {$k <= $last} {incr k} { if {![catch {$mb entrycget $k -menu} m] && [string match *$name $m]} { set i $k ; break } }
  }
  if {$i >= 0} {
    set x [expr {[winfo rootx $mb] + [$mb xposition $i] + 14}] ; set y [expr {[winfo rooty $mb] + [$mb yposition $i] + 9}]
    for {set k 0} {$k < 20 && [winfo containing $x $y] ne $mb} {incr k} { catch {raise .} ; update ; after 50 }
    if {[winfo containing $x $y] eq $mb} {
      rk m:$x,$y w:120 b:1 w:200 ; update
      for {set k 0} {$k < 20 && [posted $name] eq {}} {incr k} { update ; after 50 }
      set m [posted $name]
      if {$m ne {}} {
        set j [$m index $label]
        rk m:[expr {[winfo rootx $m] + 40}],[expr {[winfo rooty $m] + [$m yposition $j] + 9}] w:150 b:1 w:150 ; update
        for {set k 0} {$k < 20 && [posted $name] ne {}} {incr k} { update ; after 50 }
        if {[posted $name] eq {}} { return real }
      }
      rk k:Escape w:100 ; update
    }
  }
  .menubar.$name invoke $label ; update
  return invoke
}
set MINE {if {[info exists execute(data,last)]} { } ; set ::mine_2374 5}
.menubar.tools add command -label {Mine 2374} -command $MINE
step m_mine {set ::mine_2374 0 ; set how_ [real_pick tools {Mine 2374}] ; pause 300 ; list $how_ $::mine_2374}
catch {.menubar.tools delete {Mine 2374}}
# the keys of three forms: Shift-B (the header's form, left by its Cancel), `p` (the pin's
# placing form), `l` (the wire label's placing form)
step k_hdr    { set ::lf_timer [after 300 {leave_form 0}] ; key 66 1 ; after cancel $::lf_timer ; set ::r_ key }
step k_hdra   { set ::lf_timer [after 300 {answer_form {a header of 2374} 0}] ; key 66 1 ; after cancel $::lf_timer ; set ::r_ [xschem get header_text] }
step k_pin    {key 112 0}
step k_label  {key 108 0}
# the launch with an EMPTY name, as a script of the designer's own hands it
step e_libmgr {xschem library_manager {} ; set ::r_ run}
# THE FAMILY: every entry picked, its window left up, then a wire typed in the Command window
fresh
set ::tops0 [tops] ; set n0 [log_size] ; set cnt 0
foreach {n cmd typed} {@ENT@} {
  if {$n eq {view}} { catch {xschem select instance R1} }
  pick [norm $cmd] ; pause 200
}
set up [llength [newtops]]
ciw_type {@WIRE@}
set t [gained $n0]
wfile [file join $d fam.log] "[string trimright $t \n]\nset ::ran_to_end fam"
rep [list fam $up [live $t] [wl]]
# a typed opening and then a wire
fresh
set n0 [log_size]
ciw_type calc::open ; pause 200
ciw_type {@WIRE@}
wfile [file join $d typed.log] "[string trimright [gained $n0] \n]\nset ::ran_to_end typed"
rep [list typed [live [gained $n0]]]
# ONE typed text of two commands: the bare launch of the Library Manager, then a wire
fresh
set n0 [log_size]
ciw_type {xschem library_manager ; @WIRE@} ; pause 200
wfile [file join $d two.log] "[string trimright [gained $n0] \n]\nset ::ran_to_end two"
rep [list two [live [gained $n0]] [wl]]
rep [list end $::bgerrs]
leave
}]]
  set got {} ; set exp {}
  foreach {n cmd typed} $ENT { lappend got [s_of $rs m_$n 2 4] ; lappend exp [list picked 1 {}] }
  check "M1-2374 A PICK OF THE MENU'S ENTRY BRINGS ITS WINDOW UP AND WRITES NO LINE INTO THE SESSION LOG: Properties > View, Tools > Calculator, Results Display Window, Simulation > List running sub-processes, Help > Show Keybindings, Keybindings (from table), Tip of the day, Tools > Net highlight styles, View > Show/Hide > Visible layers, Tools > Execute TCL command, Tools > Library Manager, File > Component browser, Symbol > List of nets > Print list of highlight nets and the one with buses expanded, Simulation > Changelog from current hierarchy ({the entry was picked; the windows that came; the live lines} of each)" \
    [list [lindex $rs 0] $got] [list 0 $exp]
  set got {} ; set exp {}
  foreach {n cmd typed} $ENT { lappend got [s_of $rs c_$n 2 4] ; lappend exp [list typed 1 [list $typed]] }
  check "C1-2374 THE SAME LINE TYPED IN THE COMMAND WINDOW IS WRITTEN AS TYPED, and brings the window up ({typed; the windows that came; the live lines} of each)" \
    $got $exp
  set got {} ; set exp {}
  foreach {n cmd typed} $ENT {
    set v [s_of $rs p_$n 2 4]
    if {[lindex $v 0] eq {no row}} { lappend got {no row} ; lappend exp {no row} } else { lappend got $v ; lappend exp [list row 1 {}] }
  }
  check "P1-2374 THE COMMAND PALETTE'S ROW OF SUCH A COMMAND BRINGS THE WINDOW UP AND WRITES NO LINE, as before but for the two lists of highlighted nets, whose row left the engine's line ({the row was run; the windows that came; the live lines} of each; four of them have no row)" \
    [list $got [llength [lsearch -all -exact $got {no row}]]] [list $exp 4]
  check "K1-2374 THE KEYS OF SUCH A COMMAND WRITE NO LINE: Ctrl-Shift-Q brings `View data` up, `/` the key list, `=` Execute TCL command ({the windows that came; the live lines} of each)" \
    [list [s_of $rs k_view 3 4] [s_of $rs k_bk 3 4] [s_of $rs k_tclcmd 3 4]] [list {1 {}} {1 {}} {1 {}}]
  check "K2-2374 THE KEYS OF THREE FORMS LEAVE WHAT THE MENU'S ENTRY LEAVES: Shift-B with the header's form left by its Cancel leaves the comment of a door that did nothing and no live line; `p` and `l` bring their placing form up and write no line; Shift-B with the form answered writes the engine's line of the header alone, as it did ({the windows that stayed; the live lines; the comments of a door; what is in hand; the form that was left} of Shift-B; {the windows that stayed; the live lines; the comments} of `p`; of `l`; {the header; the windows that stayed; the live lines; the comments} of Shift-B answered)" \
    [list [s_of $rs k_hdr 3 7] [s_of $rs k_pin 3 5] [s_of $rs k_label 3 5] [s_of $rs k_hdra 2 5]] \
    [list [list 0 {} {{# declined: update_schematic_header}} 0 {{Text input}}] [list 1 {} {}] [list 1 {} {}] [list {a header of 2374} 0 {{xschem set header_text {a header of 2374}}} {}]]
  check "F1-2374 A SESSION THAT PICKED EVERY ONE OF THESE ENTRIES AND THEN TYPED A WIRE: every window is up, and the log holds the wire's line alone ({the windows that are up; the live lines; the wires})" \
    [v_of $rs fam] [list [expr {[llength $ENT] / 3}] [list $WIRE] [lsort [list $W0 $WD]]]

  ## L: a start that opens the Library Manager
  set rl [child l1 start [string map [list @WIRE@ $WIRE] {
set up0 [winfo exists .libmgr]
set t0 [gained $::n_pre]
ciw_type {@WIRE@}
wfile [file join $d start.log] "[string trimright [gained $::n_pre] \n]\nset ::ran_to_end start"
rep [list start $up0 [live $t0] [live [gained $::n_pre]] [wl]]
rep [list end $::bgerrs]
leave
}]]
  check "L1-2374 A START THAT OPENS THE LIBRARY MANAGER (the rc file's switch) WRITES NO LINE: the manager is up and the log of the start holds no live line; a wire typed then is the one live line ({the manager is up; the live lines of the start; the live lines after the wire; the wires})" \
    [list [lindex $rl 0] [v_of $rl start]] [list 0 [list 1 {} [list $WIRE] [lsort [list $W0 $WD]]]]

  ## H: the lists of highlighted nets by their keys; the forms that make things
  check "K3-2374 THE KEY OF THE LIST OF HIGHLIGHTED NETS WRITES NO LINE: `j` brings the `View data` window up and leaves no line; Alt-Ctrl-J, the list with buses expanded, which the engine carries out itself, leaves none as before ({the windows that came; the live lines} of each)" \
    [list [s_of $rs k_j 3 4] [s_of $rs k_acj 3 4]] [list {1 {}} {1 {}}]
  set got {}
  foreach {n form} {m_pins 0 m_labs 4} {
    set v [s_of $rs $n 2 4] ; set l [lindex $v 2]
    lappend got [list [expr {[lindex $v 0] ni {0 {}}}] [lindex $v 1] [lindex $l 0] [regexp {^xschem paste -?[0-9.]+ -?[0-9.]+$} [lindex $l 1]] [llength $l]]
  }
  check "H1-2374 THE FORMS THAT MAKE THINGS KEEP THEIR LINE: Create pins from highlight nets and Create labels from highlight nets, picked in the menu and put down by a click, write the engine's line of the form and then the line of the put-down, two lines ({a thing was in hand; the windows that came; the first line; the second is a paste at a point; how many lines} of each)" \
    $got [list [list 1 0 {xschem print_hilight_net 0} 1 2] [list 1 0 {xschem print_hilight_net 4} 1 2]]
  set got {}
  foreach n {k_ilabs m_ilabs} {
    set v [s_of $rs $n 2 4] ; set l [lindex $v 2]
    lappend got [list [expr {[lindex $v 0 0] ni {0 {}}}] [lindex $v 0 1] [lindex $v 1] [lindex $l 0] [regexp {^xschem paste -?[0-9.]+ -?[0-9.]+$} [lindex $l 1]] [llength $l]]
  }
  set KLABS [lindex $got 1 1]
  check "H2-2374 THE KEY OF THE LABELS WITH A PREFIX WRITES THE FORM'S LINE, AS THE MENU'S ENTRY DOES: Alt-Shift-J with a net highlighted, the label put down by a click, writes the engine's line of the form and then the line of the put-down, two lines, and leaves the sheet the menu's entry `Create labels with 'i' prefix from highlight nets` leaves ({a thing was in hand; the label of every instance after; the windows that came; the first line; the second is a paste at a point; how many lines} of the key; of the menu's entry; a label was made)" \
    [list [lindex $got 0] [expr {[lindex $got 0] eq [lindex $got 1]}] [lindex $got 1 0] [lrange [lindex $got 1] 2 end] [expr {[llength $KLABS] == 2 && [string match i* [lindex $KLABS 1]]}]] \
    [list [list 1 $KLABS 0 {xschem print_hilight_net 2} 1 2] 1 1 [list 0 {xschem print_hilight_net 2} 1 2] 1]

  ## B: File > Component browser
  set vm [s_of $rs m_cbtake 2 4] ; set lm [lindex $vm 2] ; set lk [lindex [s_of $rs k_cbtake 2 4] 2]
  check "B1-2374 A SYMBOL TAKEN FROM File > `Component browser` AND PUT DOWN LEAVES THE INSTANCE'S LINE ALONE: no line of the chooser's opening, the instance's line first, and the same lines as the chooser's own key Shift-Ins leaves ({the symbol was in hand, the instances after; the windows left up; where the opening's line stands; the first line is the instance's; the lines are the key's})" \
    [list [lindex $vm 0] [lindex $vm 1] [lsearch -exact $lm action_component_browser] [regexp {^xschem instance \S*res\.sym } [lindex $lm 0]] [expr {$lm ne {} && $lm eq $lk}]] \
    [list {1 2} 0 -1 1 1]
  set AGAINB [string map [list @CB@ [file join $S s1 m_cbtake.log] @KI@ [file join $S s1 k_ilabs.log]] {
# the log of the key of the labels with a prefix given again, the wire's net highlighted first
# as the session had it: {answer; the last line reached; the label of every instance; what
# is in hand}
proc again_labs {name p} {
  fresh
  catch {xschem select wire 0 ; xschem hilight ; xschem unselect_all} ; update
  set rc [catch {replay_action_log_run $p} r]
  if {$::GUIC} { pause 500 } else { update }
  set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { set l ? ; catch {set l [xschem getprop instance $i lab]} ; lappend o $l }
  rep [list r $name [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $name}] [lsort $o] [expr {[xschem get ui_state] & ~8}]]
}
again_labs k_ilabs {@KI@}
proc again_made {name p} {
  fresh
  if {$::GUIC} { set ::tops0 [tops] }
  set rc [catch {replay_action_log_run $p} r]
  if {$::GUIC} { pause 500 } else { update }
  set came {} ; if {$::GUIC} { foreach w [newtops] { lappend came [winfo name $w] } }
  rep [list r $name [expr {$rc ? "raised" : $r}] [expr {[info exists ::ran_to_end] && $::ran_to_end eq $name}] $came [xschem get instances] [expr {[xschem get ui_state] & ~8}]]
}
again_made m_cbtake {@CB@}
rep [list end $::bgerrs]
leave
}]
  set rb [child r2 gui $AGAINB]
  set qb [child q2 nogui $AGAINB]
  check "B2-2374 THAT LOG GIVEN AGAIN MAKES THE INSTANCE AND BRINGS NO CHOOSER UP, with a display and with none: it runs to its last line ({answer; the last line reached; the windows that came; the instances; what is in hand} with a display; with none)" \
    [list [lindex $rb 0] [r_of $rb m_cbtake] [lindex $qb 0] [r_of $qb m_cbtake]] [list 0 {1 1 {} 2 0} 0 {1 1 {} 2 0}]
  check "H3-2374 THE LOG OF THE KEY OF THE LABELS WITH A PREFIX, GIVEN AGAIN, MAKES THE LABEL THE SESSION MADE, with a display and with none: it runs to its last line, the sheet holds the label with its prefix and nothing is in hand (the put-down alone, as the key left it, put down what the clipboard of the replaying session held) ({answer; the last line reached; the label of every instance; what is in hand} with a display; with none)" \
    [list [r_of $rb k_ilabs] [r_of $qb k_ilabs]] [list [list 1 1 $KLABS 0] [list 1 1 $KLABS 0]]

  ## J: the texts of the last job
  check "J1-2374 Simulation > `View last job data` AND `View last job errors` SHOW THE TEXT A JOB LEFT AND WRITE NO LINE: each is of the one list by its command as the menu holds it, brings a `View data` window up and leaves no live line ({the list's answer for the entry's command; the windows that came; the live lines} of each)" \
    [list [s_of $rs m_jobdata 2 4] [s_of $rs m_joberr 2 4]] [list {1 1 {}} {1 1 {}}]
  set vm [s_of $rs m_mine 2 4]
  if {[lindex $vm 0 0] ne {real}} { puts "note: J2-2374 the entry was picked by its own invoke, not by a real click ([lindex $vm 0 0]: no real click was to be had on this display)" }
  check "J2-2374 AN ENTRY OF THE DESIGNER'S OWN THAT BEGINS LIKE `View last job data` AND GOES ON WITH A SECOND COMMAND WRITES ITS LINE: added to the Tools menu and picked by a click on the bar and a click on the entry, its command is carried out and the log holds it whole (the list took every command that began like the stock script, so the pick wrote nothing) ({the second command ran; the windows that came; the live lines})" \
    [list [lindex $vm 0 1] [lindex $vm 1] [lindex $vm 2]] [list 5 0 [list {if {[info exists execute(data,last)]} { } ; set ::mine_2374 5}]]

  check "L4-2374 THE LAUNCH WITH AN EMPTY NAME IS THE BARE LAUNCH (`xschem library_manager {}`, run as a script or a key of the designer's own runs it where no cell is named): the manager comes up and no line is written ({run; the windows that came; the live lines})" \
    [s_of $rs e_libmgr 2 4] [list run 1 {}]

  ## R, Q: the logs given again, with a display and with none
  set AGAIN [string map [list @FAM@ [file join $S s1 fam.log] @START@ [file join $S l1 start.log] @TYPED@ [file join $S s1 typed.log] @TWO@ [file join $S s1 two.log]] {
again fam {@FAM@}
again start {@START@}
again typed {@TYPED@}
again two {@TWO@}
rep [list end $::bgerrs]
leave
}]
  set SHEET [list [lsort [list $W0 $WD]] 1 0]
  set rr [child r1 gui $AGAIN]
  check "R1-2374 THE FAMILY'S LOG GIVEN TO A FRESH XSCHEM WITH A DISPLAY: it runs to its last line, no window comes, nothing is in hand, and the sheet holds the wire ({answer; the last line reached; the windows that came; the wires; the sheet's mark; what is in hand})" \
    [list [lindex $rr 0] [r_of $rr fam]] [list 0 [list 1 1 {} {*}$SHEET]]
  check "L2-2374 THE LOG OF THE START THAT OPENED THE LIBRARY MANAGER, GIVEN AGAIN WITH A DISPLAY: it goes on without the manager, and the wire is drawn ({answer; the last line reached; the windows that came; the wires; the sheet's mark; what is in hand})" \
    [r_of $rr start] [list 1 1 {} {*}$SHEET]
  check "T1-2374 A TYPED OPENING GIVEN AGAIN WITH A DISPLAY DOES WHAT IT DID: `calc::open` typed and then a wire: the Calculator comes up and the wire is drawn ({answer; the last line reached; the windows that came; the wires; the sheet's mark; what is in hand})" \
    [r_of $rr typed] [list 1 1 calc {*}$SHEET]
  set rq [child q1 nogui $AGAIN]
  check "Q1-2374 THE FAMILY'S LOG GIVEN TO A FRESH XSCHEM WITH NO DISPLAY: it runs to its last line and the sheet holds the wire ({answer; the last line reached; the windows that came; the wires; the sheet's mark; what is in hand})" \
    [list [lindex $rq 0] [r_of $rq fam]] [list 0 [list 1 1 {} {*}$SHEET]]
  check "L3-2374 THE LOG OF THAT START, GIVEN AGAIN WITH NO DISPLAY: the wire is drawn (the same)" \
    [r_of $rq start] [list 1 1 {} {*}$SHEET]
  check "T2-2374 A TYPED OPENING GIVEN AGAIN WITH NO DISPLAY ENDS THE REPLAY AT ITS LINE (the issue's Limits): the log of `calc::open` typed and then a wire: the last line is not reached and the wire is not drawn ({answer; the last line reached; the windows that came; the wires; the sheet's mark; what is in hand})" \
    [r_of $rq typed] [list 0 0 {} [list $W0] 0 0]
  check "C2-2374 ONE TYPED TEXT OF THE BARE LAUNCH AND A SECOND COMMAND IS WRITTEN AS TYPED (the launch of the Library Manager, a semicolon and a wire, typed in the Command window): the log holds the text and the wire is drawn; that log given again draws the wire, with a display (the manager comes up) and with none ({the live lines; the wires} of the session; {answer; the last line reached; the windows that came; the wires; the sheet's mark; what is in hand} of the log given again with a display; the same with none)" \
    [list [v_of $rs two] [r_of $rr two] [r_of $rq two]] \
    [list [list [list "xschem library_manager ; $WIRE"] [lsort [list $W0 $WD]]] [list 1 1 libmgr {*}$SHEET] [list 1 1 {} {*}$SHEET]]
} e]} {
  check "M-2374 C-2374 P-2374 K-2374 F-2374 L-2374 R-2374 Q-2374 T-2374 the rows on the display ran to their end" $e {}
}
t_finish
