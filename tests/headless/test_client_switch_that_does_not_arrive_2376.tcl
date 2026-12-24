# test_client_switch_that_does_not_arrive_2376.tcl -- issue 2376: a switch to a window that
# does not arrive is an ERROR where another program asked it, and where a script writes the
# word `-strict`; every other caller keeps the answer 1.
#
# `xschem new_schematic switch <window>` (and `xschem switch <window>`) answers 1 when the
# switch was not made and raises nothing. A program that sent ONE message to the command port
# (switch to window B, netlist, name the sheet) while window A waited for its simulator got
# A's netlist under the name it asked for B. Now a switch that is a command of a message a
# door evaluates (the command port: xschem_getdata; the pipe's reader of a session that keeps a
# session log: stdin_repl_read) raises an error with one sentence, and the rest of the message
# is not carried out. A script gets the same by the word `-strict`. What runs while a message
# waits (a timer, a window's close script) is not the message, whatever its text.
#
# Every arm (the port, the pipe and the stand-in simulator need no display). The client is a
# real socket of this process on a port the system gives; the pipe's client is a child xschem
# fed from a file. No simulator is started: the stand-in is a shell script of the suite's own
# that ends when the suite writes a file.
#   P   the command port: the report's case (one message of switch, netlist, name while window
#       A waits), for a tab and for a window of its own; the short form; no such window; the
#       same message once A is free; a message with no switch; a switch that arrives; a switch
#       to the window that is current; what a refused message leaves
#       P10: a switch written inside a command of the message
#       P11: the same with the switch on a continued line (a backslash at the line's end)
#       P12: a message with a lone brace in a comment line
#   S   a script: the word `-strict` (with it the error, without it the answer as before), in
#       every form of the call; S7: a name that is not there, asked while the window is busy
#   W   the word in a wrong place (an error that says where it goes), and what is not the word
#   T   a tab asked for while the tabbed interface is turned off (a display)
#   K   what stays: the program's own code and a timer's script during a client's message that
#       waits, with the message's own letters too; a second message inside the first one's
#       wait; a proc and a file the message uses; the next script after a message that failed;
#       K8: a timer's script that is a command of the message but for the message's continued line
#   C   the pipe's reader: in this process, and by a child xschem (with a session log, and with
#       none: Tcl's own reader takes the lines there, a limit); C6: a continued line in a body
#   R   the rule's proc not there, or failing: the old answer
#   X   a message that puts off its own switch and waits for it
#   F   the main window's close script of the windows interface during a message that waits
#       (a display)
#   L   the session log (needs the session log)
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc say {line} { ::__wd_real_puts stdout $line ; flush stdout }
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { say "ok:   $name"; incr npass } \
  else { say "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  catch {close $::xschem_server_getdata(server)} ; catch {unset ::xschem_server_getdata(server)}
  catch { foreach e [xschem windows] { catch { xschem new_schematic switch [lindex $e 0] ; xschem set_modify 0 } } }
  catch {xschem new_schematic destroy_all force}   ;# the tab and the window opened here are closed before the end: with no display xschem removes at its end the undo folder of the current window only
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    flush stdout
    exit 0
  }
  say "RESULT: $fail FAILED ($npass passed)"
  exit 1
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set S [test_scratch client_switch_2376]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc wfile {p body} { set f [open $p w]; ::__wd_real_puts $f $body; close $f }
proc rfile {p} {
  if {![file exists $p]} { return nofile }
  set f [open $p r]; set t [read $f]; close $f; return $t
}
proc ::store_geom {args} {}

# THE FIXTURE: three sheets of one resistor each, in the suite's own folder; one netlist folder
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
set SIM [file join $S sim] ; file mkdir $SIM
foreach n {A B C} {
  wfile [file join $FX sheet$n.sch] "$head\nN 100 -100 200 -100 {lab=NET$n}\nC {devices/res.sym} 100 -70 0 0 {name=R$n value=1k}\nC {devices/lab_pin.sym} 100 -40 0 0 {name=p1 lab=GND$n}\nC {devices/lab_pin.sym} 200 -100 0 1 {name=p2 lab=NET$n}"
  set F$n [file join $FX sheet$n.sch]
}
set ::netlist_dir $SIM ; set ::local_netlist_dir 0
# the resistors a netlist file names (RA is sheet A's, RB sheet B's, RC sheet C's)
proc devs {f} {
  if {![file exists $f]} { return nofile }
  set o {}
  foreach l [split [rfile $f] \n] { if {[regexp {^(R[A-Z]) } $l -> n]} { lappend o $n } }
  return $o
}
proc cur {} { return [xschem get current_win_path] }
proc sheet {} { return [file tail [xschem get schname]] }
proc hide_info {} { catch {if {[winfo exists .infotext]} { wm withdraw .infotext }} }
set ::nfile 0
proc newfile {tag} { return [file join $::SIM ${tag}_[incr ::nfile].spice] }

# THE SENTENCES, as the product says them
proc s_busy {form win curwin cursheet} {
  return "$form $win: the switch was not made, because a command is under way in the current window ($curwin, '$cursheet'). Ask again when that command has ended."
}
proc s_none {form win} {
  return "$form $win: the switch was not made, because no tab or window of that name is open. xschem windows lists the tabs and windows there are."
}
proc s_prev {form} {
  return "$form previous: the switch was not made, because there is no previous tab to go to. xschem windows lists the tabs and windows there are."
}
proc s_tab {form win} {
  return "$form $win: the switch was not made, because that name is a tab, and the tabbed interface is turned off. Turn it on again (set tabbed_interface 1) and ask again, or name a window. xschem windows lists the tabs and windows there are."
}
proc s_word {form shape} {
  return "$form: the word -strict is read only as the last word of the call, after the name of a tab or window, and once ($shape). A file that is really named -strict is given as ./-strict. Nothing was changed."
}
set NS {xschem new_schematic switch}
# Tk's own error box, were a script of the event loop to fail: seen, and closed so that nothing waits on it
set ::bg_seen 0
proc bg_watch {n} {
  catch { if {[winfo exists .bgerrorDialog]} { set ::bg_seen 1 ; .bgerrorDialog.ok invoke } }
  if {$n > 0} { set ::bg_after [after 100 [list bg_watch [incr n -1]]] }
}

# ---- the client: a socket of this process on the command port ---------------------------------
# a wait that runs the event loop, each with a variable of its own (a wait inside a wait)
set ::t_wn 0
proc t_wait {ms} { set v ::t_w_[incr ::t_wn] ; set $v 0 ; after $ms [list set $v 1] ; vwait $v ; unset $v }
proc port_send {text} {
  set c [socket 127.0.0.1 $::PORT] ; fconfigure $c -blocking 0 -buffering line
  ::__wd_real_puts $c $text ; flush $c
  return $c
}
# the answer on a client's socket, waited for with a bound (xschem closes the socket after it)
proc port_answer {c {ms 20000}} {
  set got {} ; set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < $ms} {
    if {[catch {append got [read $c]}]} { break }
    if {[eof $c]} { catch {close $c} ; return [string trim $got] }
    t_wait 30
  }
  catch {close $c}
  return "NO ANSWER within $ms ms: [string trim $got]"
}
proc port_ask {text} { return [port_answer [port_send $text]] }

# ---- window A waits for its simulator in the foreground ---------------------------------------
# The stand-in simulator ends when the file given to it is there (30 s at most). `simulate`
# marks the window busy and waits, as the Simulate button of a simulator that runs in the
# foreground does; `script` is evaluated inside that wait, from a timer, and the stand-in is let
# go after it. The answer: {simulate's catch code, 1 when the script ran inside the wait}.
wfile [file join $S standin.sh] "#!/bin/sh\ni=0\nwhile \[ ! -e \"\$1\" \] && \[ \$i -lt 300 \]; do sleep 0.1; i=\$((i+1)); done\necho simulated"
catch {set_sim_defaults}
set ::SIMD 0 ; catch {set ::SIMD $::sim(spice,default)}
set ::sim(spice,default) $::SIMD
set ::sim(spice,$::SIMD,name) standin
set ::sim(spice,$::SIMD,fg) 1
set ::sim(spice,$::SIMD,st) 0
set ::w_n 0
proc w_tick {} {
  if {[xschem get semaphore] == 0} {
    if {[incr ::W_TRIES] < 400} { set ::W_AFTER [after 25 w_tick] } else { wfile $::W_GO gaveup }
    return
  }
  set ::W_RAN 1
  if {[catch {uplevel #0 $::W_SCRIPT} e]} { set ::W_ERR $e }
  wfile $::W_GO go
}
proc while_a_waits {script} {
  set ::W_SCRIPT $script ; set ::W_RAN 0 ; set ::W_TRIES 0 ; set ::W_ERR {}
  set ::W_GO [file join $::S go_[incr ::w_n]]
  home_a   ;# first: the simulator's settings are each window's own
  set ::sim(spice,$::SIMD,cmd) "sh [file join $::S standin.sh] $::W_GO"
  set ::sim(spice,$::SIMD,fg) 1 ; set ::sim(spice,$::SIMD,st) 0
  set ::W_AFTER [after 25 w_tick]
  set rc [catch {simulate} id]
  catch {after cancel $::W_AFTER}
  hide_info
  return [list $rc $::W_RAN $::W_ERR]
}

# ---- the sheets: A in the main window, B in what `create` gives (a tab), C in a window ---------
xschem load $FA
catch {update}
set WA [cur]
proc other_than {known} {
  foreach e [xschem windows] { if {[lsearch -exact $known [lindex $e 0]] < 0} { return [lindex $e 0] } }
  return {}
}
catch {xschem new_schematic create {} $FB} ; catch {update}
set WB [other_than [list $WA]]
catch {xschem new_schematic switch $WA}
catch {xschem new_schematic create_window {} $FC} ; catch {update}
set WC [other_than [list $WA $WB]]
catch {xschem new_schematic switch $WA}
catch {update}
proc kind {w} {
  foreach e [xschem windows] { if {[lindex $e 0] eq $w} { return [expr {[lindex $e 1] eq {.} ? {tab} : {window}}] } }
  return none
}
# Window A is made the current one again. With a display the current window follows the
# pointer onto a drawing area, so the pointer is put on A's own first (the main window in
# front); the wait of a round then holds A: a busy window is not left.
proc home_a {} {
  if {$::GUI} { catch { raise . ; update ; event generate .drw <Motion> -warp 1 -x 30 -y 30 ; update } }
  if {[cur] ne $::WA} { catch {xschem new_schematic switch $::WA} }
  catch {update}
  return [cur]
}
home_a
say "note: the main window $WA shows [sheet]; `create` made {$WB} ([kind $WB]); `create_window` made {$WC} ([kind $WC]); display=$GUI; session log={$LOG}"

set ::PORT 0 ; catch {set ::PORT [setup_tcp_xschem 0]}
check "P0-2376 THE FIXTURE: the main window shows sheet A and is the current one, a second sheet is open in a tab or window of its own, and the command port is open on a port the system gave" \
  [list [cur] [sheet] [expr {$WB ne {} || $WC ne {}}] [expr {$::PORT > 0}]] [list $WA sheetA.sch 1 1]
if {$::PORT == 0 || ($WB eq {} && $WC eq {})} {
  say "skip: P1-2376 to L2-2376 the command port or a second tab or window could not be made here"
  t_finish
}

# ── L1: the session log of a message with no switch, asked first: before any message that ends
# with an error has been sent (the rest of L is at the end) ──
proc logtext {} { return [rfile $::LOG] }
proc logn {} { return [llength [split [string trimright [logtext] \n] \n]] }
proc lines_since {n0} {
  set o {}
  foreach l [lrange [split [logtext] \n] $n0 end] { if {$l ne {} && [string index $l 0] ne {#}} { lappend o $l } }
  return $o
}
proc comments_since {n0} {
  set o {}
  foreach l [lrange [split [logtext] \n] $n0 end] { if {[string match {# failed:*} $l] || [string match {# set ::l2*} $l]} { lappend o $l } }
  return $o
}
if {$LOG ne {}} {
  set n0 [logn]
  set a [port_ask "set ::l1_probe 2376"]
  set ls [lines_since $n0]
  check "L1-2376 A MESSAGE WITH NO SWITCH writes its line into the session log as before (control): the line is the last one, and what the log wrote before it is only its own line of the window in front, where it owed one" \
    [list $a [lindex $ls end] [lsearch -all -inline -not -glob [lrange $ls 0 end-1] "xschem new_schematic switch $WA *"]] [list 2376 {set ::l1_probe 2376} {}]
}

# ── P: the command port ──
# P1: THE REPORT'S CASE. One message: switch to the other window, netlist under a name of the
# client's, name the sheet; sent while window A waits for its simulator.
foreach {w tag rname} [list $WB B RB $WC C RC] {
  if {$w eq {}} { say "skip: P1$tag-2376 P3$tag-2376 no [expr {$tag eq {B} ? {tab from `create`} : {window from `create_window`}}] could be made here" ; continue }
  set f1 [newfile asked_for_$tag] ; set f2 [newfile no_switch_$tag]
  set ::p1 {} ; set ::p2 {}
  set r [while_a_waits [list apply {{w f1 f2} {
    set ::p1 [port_ask "xschem new_schematic switch $w\nxschem netlist -noalert $f1\nfile tail \[xschem get schname\]"]
    set ::p1cur [cur]
    set ::p2 [port_ask "xschem netlist -noalert $f2\nfile tail \[xschem get schname\]"]
  }} $w $f1 $f2]]
  check "P1$tag-2376 WINDOW A WAITS FOR ITS SIMULATOR (a stand-in, in the foreground) AND A CLIENT SENDS ONE MESSAGE TO THE COMMAND PORT: switch to $w (a [kind $w]), netlist under a name of the client's, name the sheet: the answer is the one sentence of a switch that was not made, NO FILE is written under the name asked, and window A is still the current one ({the wait: simulate's code, the message was sent inside it, no error of the suite's own}; the answer; the resistors in the file asked for; the current window after)" \
    [list $r $::p1 [devs $f1] $::p1cur] [list {0 1 {}} [s_busy $NS $w $WA sheetA.sch] nofile $WA]
  check "P2$tag-2376 IN THE SAME WAIT A MESSAGE WITH NO SWITCH is carried out as before, on the window that is current: its netlist names sheet A's resistor and the answer names sheet A (control)" \
    [list $::p2 [devs $f2]] [list sheetA.sch RA]
  set f3 [newfile asked_again_$tag]
  set a3 [port_ask "xschem new_schematic switch $w\nxschem netlist -noalert $f3\nfile tail \[xschem get schname\]"]
  hide_info
  check "P3$tag-2376 THE SAME MESSAGE ONCE WINDOW A IS FREE: the switch is made, the file asked for holds the resistor of the sheet in $w, the answer names that sheet and $w is the current window" \
    [list $a3 [devs $f3] [cur]] [list sheet$tag.sch $rname $w]
  home_a
}
set W2 [expr {$WB ne {} ? $WB : $WC}]
set T2 [expr {$WB ne {} ? {B} : {C}}]

# P4: the short form, in the same state
set ::p4 {}
set f4 [newfile short_form]
set r [while_a_waits [list apply {{w f} {
  set ::p4 [port_ask "xschem switch $w\nxschem netlist -noalert $f\nfile tail \[xschem get schname\]"]
}} $W2 $f4]]
check "P4-2376 THE SHORT FORM `xschem switch <window>` in a client's message while window A waits: the same sentence under its own words, no file" \
  [list $r $::p4 [devs $f4]] [list {0 1 {}} [s_busy {xschem switch} $W2 $WA sheetA.sch] nofile]

# P5: no such window (nothing waits)
home_a
set f5 [newfile no_such_window]
set a5 [port_ask "xschem new_schematic switch .x9.drw\nxschem netlist -noalert $f5\nfile tail \[xschem get schname\]"]
hide_info
check "P5-2376 A CLIENT'S MESSAGE SWITCHES TO A WINDOW THAT IS NOT THERE (.x9.drw), netlists, names the sheet: the answer is the sentence that no tab or window of that name is open and where the names are listed, and no file is written" \
  [list $a5 [devs $f5] [cur]] [list [s_none $NS .x9.drw] nofile $WA]
set a5b [port_ask "xschem switch .x9.drw\nset ::p5b carried_out"]
check "P5b-2376 the short form to a window that is not there: the sentence, and the command after it in the message is not carried out" \
  [list $a5b [info exists ::p5b]] [list [s_none {xschem switch} .x9.drw] 0]

# P6: the message after an error works; a message that catches the error itself goes on
set a6 [port_ask "file tail \[xschem get schname\]"]
set a6b [port_ask "list \[catch {xschem new_schematic switch .x9.drw} e\] \$e \[file tail \[xschem get schname\]\]"]
check "P6-2376 THE NEXT MESSAGE AFTER ONE THAT ENDED WITH THE ERROR is carried out; and a message that catches the error itself goes on with its own text (the catch code 1, the sentence, the sheet)" \
  [list $a6 $a6b] [list sheetA.sch [list 1 [s_none $NS .x9.drw] sheetA.sch]]

# P7: the cure the sentence names is followed (the names `xschem windows` lists, asked on the
# port, and a switch to one of them), and controls on the port
set names [port_ask "set o {} ; foreach e \[xschem windows\] { lappend o \[lindex \$e 0\] } ; set o"]
set a7 [port_ask "xschem new_schematic switch $W2"]
set c7 [cur]
set a7b [port_ask "xschem new_schematic switch $WA\nfile tail \[xschem get schname\]"]
check "P7-2376 THE CURE THE SENTENCE NAMES IS FOLLOWED, AND A SWITCH THAT ARRIVES ANSWERS AS BEFORE on the port (control): `xschem windows`, asked on the port, lists the main window and the second one by their names; a switch to the second one alone answers 0 and that window is the current one; the way back and the sheet's name in one message" \
  [list [expr {[lsearch -exact $names $WA] >= 0 && [lsearch -exact $names $W2] >= 0}] $a7 $c7 $a7b [cur]] [list 1 0 $W2 sheetA.sch $WA]
# P8: a switch to the window that is current, while it waits: the client is where it asked to be
set ::p8 {}
set f8 [newfile current_window]
set r [while_a_waits [list apply {{w f} {
  set ::p8 [port_ask "set ::p8sw \[xschem new_schematic switch $w\]\nxschem netlist -noalert $f\nfile tail \[xschem get schname\]"]
}} $WA $f8]]
check "P8-2376 A SWITCH TO THE WINDOW THAT IS CURRENT, sent while that window waits, raises nothing: the switch answers 1 as before, the message goes on and its netlist is the one of the sheet asked (control)" \
  [list $r $::p8 [expr {[info exists ::p8sw] ? $::p8sw : {unset}}] [devs $f8]] [list {0 1 {}} sheetA.sch 1 RA]

# P9: the refusal leaves everything as it was
proc fx_state {} {
  set o {}
  foreach f [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $f] [lindex [exec md5sum $f] 0] }
  return $o
}
home_a
set fx0 [fx_state]
xschem set_modify 1
set a9 [port_ask "xschem new_schematic switch .x9.drw\nxschem save"]
set m9 [xschem get modified]
xschem set_modify 0
check "P9-2376 THE REFUSAL LEAVES EVERYTHING AS IT WAS: with the sheet in the current window marked unsaved, a message of a switch to a window that is not there and a save: the sentence, the sheet still unsaved (the save after the switch was not carried out), the sheets' files as they were by their bytes and no file beside them" \
  [list $a9 $m9 [expr {[fx_state] eq $fx0}] [cur]] [list [s_none $NS .x9.drw] 1 1 $WA]

# P10: a switch written inside a command of the message is the message's own
unset -nocomplain ::p10
set a10 {}
foreach m [list \
  "if {\[xschem new_schematic switch .x9.drw\]} {set ::p10 carried_out}" \
  "foreach i {1} {xschem new_schematic switch .x9.drw}\nset ::p10 carried_out" \
  "eval {xschem new_schematic switch .x9.drw}\nset ::p10 carried_out" \
  "uplevel #0 {xschem new_schematic switch .x9.drw}\nset ::p10 carried_out" \
  "eval {if {1} {xschem new_schematic switch .x9.drw}}\nset ::p10 carried_out" ] {
  lappend a10 [port_ask $m]
}
check "P10-2376 A SWITCH WRITTEN INSIDE A COMMAND OF THE MESSAGE (the test of `if`, the body of `foreach`, of `eval {...}`, of `uplevel #0 {...}`, of an `if` inside `eval`) is the message's own: the sentence each time, and nothing after it is carried out" \
  [list $a10 [info exists ::p10]] [list [lrepeat 5 [s_none $NS .x9.drw]] 0]
# P11: the same with the switch on a CONTINUED LINE. Tcl reads a backslash, the line end and the
# blanks after it as one blank where it reads a braced body, so the body that runs no longer
# holds the letters the message holds. The shapes: the body of `if`, of `foreach`, of `catch`
# (the sentence is in its variable), a body inside another; the control with the switch on one
# line; a continued line at the message's top level.
unset -nocomplain ::p11
set a11 {}
foreach m [list \
  "if {1} {\n  xschem new_schematic switch \\\n      .x9.drw\n}\nset ::p11 carried_out" \
  "foreach w {.x9.drw} {\n  xschem new_schematic switch \\\n      \$w\n}\nset ::p11 carried_out" \
  "catch {\n  xschem new_schematic switch \\\n      .x9.drw\n} r\nset r" \
  "foreach w {.x9.drw} {\n  if {1} {\n    xschem new_schematic switch \\\n        \$w\n  }\n}\nset ::p11 carried_out" \
  "if {1} {\n  xschem new_schematic switch .x9.drw\n}\nset ::p11 carried_out" \
  "xschem new_schematic switch \\\n    .x9.drw\nset ::p11 carried_out" ] {
  lappend a11 [port_ask $m]
}
check "P11-2376 A SWITCH ON A CONTINUED LINE (a backslash at the line's end) INSIDE A BODY OF THE MESSAGE is the message's own like the same switch on one line: in the body of `if`, of `foreach`, of `catch` (the sentence in its variable), in a body inside another, on one line (control), and continued at the top level: the sentence each time, and nothing after it is carried out" \
  [list $a11 [info exists ::p11]] [list [lrepeat 6 [s_none $NS .x9.drw]] 0]
# P12: a message Tcl cannot hand on as one braced word (a lone brace in a comment line). The
# port's own command then holds the message in another spelling, and the message's frame is
# found by the message's text.
unset -nocomplain ::p12
set a12 {}
foreach m [list \
  "# a comment with a lone brace \{\nxschem new_schematic switch .x9.drw\nset ::p12 carried_out" \
  "# a comment with a lone brace \}\nxschem new_schematic switch .x9.drw\nset ::p12 carried_out" ] {
  lappend a12 [port_ask $m]
}
check "P12-2376 A MESSAGE WITH A LONE BRACE IN A COMMENT LINE (an open one; a close one) that then switches to a window that is not there: the sentence, and nothing after it is carried out" \
  [list $a12 [info exists ::p12]] [list [lrepeat 2 [s_none $NS .x9.drw]] 0]

# ── S: a script, and the word `-strict` ──
home_a
proc tryit {script} { set rc [catch {uplevel #0 $script} r] ; return [list $rc $r] }
check "S1-2376 IN A SCRIPT a switch to a window that is not there answers 1 and raises nothing, in both forms, as before (control)" \
  [list [tryit {xschem new_schematic switch .x9.drw}] [tryit {xschem switch .x9.drw}] [cur]] [list {0 1} {0 1} $WA]
check "S2-2376 THE WORD `-strict` LAST IN THE CALL: the same switch raises the sentence, in both forms and with the file and the draw word before it" \
  [list [tryit {xschem new_schematic switch .x9.drw -strict}] [tryit {xschem switch .x9.drw -strict}] \
        [tryit {xschem new_schematic switch .x9.drw {} 0 -strict}] [cur]] \
  [list [list 1 [s_none $NS .x9.drw]] [list 1 [s_none {xschem switch} .x9.drw]] [list 1 [s_none $NS .x9.drw]] $WA]
# busy, by the mark the wait of a foreground simulator puts on its window
set tok [xschem wait_mark]
set s3a [tryit [list xschem new_schematic switch $W2]]
set s3b [tryit [list xschem new_schematic switch $W2 -strict]]
set s3c [tryit [list xschem switch $W2 -strict]]
set s3d [tryit [list xschem new_schematic switch $WA -strict]]
set s3e [tryit [list xschem new_schematic switch sheetA.sch -strict]]
set s3cur [cur]
xschem wait_unmark $tok
check "S3-2376 THE CURRENT WINDOW IS BUSY (the mark of a wait): a script's switch to another window answers 1 as before; with `-strict` it raises the sentence of a command under way, in both forms; a switch to the window that is current, by its name or by its sheet's, answers 1 and raises nothing with the word too" \
  [list $s3a $s3b $s3c $s3d $s3e $s3cur] \
  [list {0 1} [list 1 [s_busy $NS $W2 $WA sheetA.sch]] [list 1 [s_busy {xschem switch} $W2 $WA sheetA.sch]] {0 1} {0 1} $WA]
set s4a [tryit [list xschem new_schematic switch $W2 -strict]] ; set s4cur [cur]
set s4b [tryit [list xschem new_schematic switch $WA {} 0 -strict]] ; set s4cur2 [cur]
set s4c [tryit [list xschem switch $W2 -strict]] ; set s4cur3 [cur]
home_a
check "S4-2376 WITH THE WORD A SWITCH THAT ARRIVES ANSWERS 0 AS BEFORE and is made: to the other window, back with the file and the draw word before the word, and in the short form" \
  [list $s4a $s4cur $s4b $s4cur2 $s4c $s4cur3] [list {0 0} $W2 {0 0} $WA {0 0} $W2]
proc s5_plain {} { return [xschem new_schematic switch .x9.drw] }
proc s5_word {} { return [xschem new_schematic switch .x9.drw -strict] }
check "S5-2376 INSIDE A PROC the word works the same: without it the answer 1, with it the sentence" \
  [list [tryit s5_plain] [tryit s5_word]] [list {0 1} [list 1 [s_none $NS .x9.drw]]]
# `previous` where the windows are no tabs: the setting of the windows interface for this one call
set ti $::tabbed_interface ; set ::tabbed_interface 0
set s6a [tryit {xschem new_schematic switch previous}]
set s6b [tryit {xschem new_schematic switch previous -strict}]
set ::tabbed_interface $ti
check "S6-2376 `previous` WHERE THERE IS NO PREVIOUS TAB (the windows interface, set for this one call): 1 as before, and with the word the sentence that there is no previous tab to go to" \
  [list $s6a $s6b [cur]] [list {0 1} [list 1 [s_prev $NS]] $WA]
# a busy current window AND a name that is not there: the switch's own first test is the busy window
set tok [xschem wait_mark]
set s7a [tryit {xschem new_schematic switch .x9.drw -strict}]
xschem wait_unmark $tok
set s7b [tryit {xschem new_schematic switch .x9.drw -strict}]
check "S7-2376 A NAME THAT IS NOT THERE, ASKED WHILE THE CURRENT WINDOW IS BUSY, is told of the command under way first (the switch's own first test), and that no tab or window has the name when it asks again with the window free" \
  [list $s7a $s7b] [list [list 1 [s_busy $NS .x9.drw $WA sheetA.sch]] [list 1 [s_none $NS .x9.drw]]]

# ── W: the word in a wrong place ──
set NSW [s_word $NS {xschem new_schematic switch <window> [file [draw]] -strict}]
set SW [s_word {xschem switch} {xschem switch <window> -strict}]
set w1 {}
foreach sc [list \
  {xschem new_schematic switch -strict} \
  {xschem new_schematic switch -strict .x9.drw} \
  {xschem new_schematic switch .x9.drw -strict 0} \
  {xschem new_schematic switch .x9.drw -strict -strict} \
  [list xschem new_schematic switch $W2 -strict 0] \
  {xschem new_schematic -strict switch .x9.drw} ] { lappend w1 [tryit $sc] }
set w1cur [cur]
set w1s {}
foreach sc [list {xschem switch -strict} {xschem switch .x9.drw -strict extra} [list xschem switch -strict $W2]] { lappend w1s [tryit $sc] }
check "W1-2376 THE WORD `-strict` IN ANY PLACE BUT THE LAST is an error that says where it goes, and nothing is switched: alone in the name's place, before the name, before the draw word, written twice, before the draw word with a window that is there, and before the sub-word; the short form: alone, before another word, before the name" \
  [list $w1 $w1cur $w1s [cur]] [list [lrepeat 6 [list 1 $NSW]] $WA [lrepeat 3 [list 1 $SW]] $WA]
home_a
check "W2-2376 WHAT IS NOT THE WORD stays as it was (controls): other spellings are words like any other (`-STRICT`, `--strict`: the answer 1, nothing raised); an empty name before the word is the older error of a name that is needed; a file named like the word is given as ./-strict, with the word after it too" \
  [list [tryit {xschem new_schematic switch .x9.drw -STRICT}] [tryit {xschem new_schematic switch .x9.drw --strict}] \
        [string match {*the name of a tab or window is needed*} [lindex [tryit {xschem new_schematic switch {} -strict}] 1]] \
        [tryit {xschem new_schematic switch ./-strict}] [lindex [tryit {xschem new_schematic switch ./-strict -strict}] 0] [cur]] \
  [list {0 1} {0 1} 1 {0 1} 1 $WA]

# ── T: a tab that is there, asked for while the tabbed interface is turned off ──
# The state arises where a script sets `tabbed_interface 0` while tabs are open: the menu entry
# View > Tabbed interface is grey as long as a tab or a second window is open, so the menu
# neither makes the state nor ends it. The sentence names what ends it, the variable; the row
# takes that command out of the sentence and carries it out as it is written.
if {$GUI && $WB ne {} && [kind $WB] eq {tab}} {
  home_a
  set ti $::tabbed_interface ; set ::tabbed_interface 0
  set t1a [tryit [list xschem new_schematic switch $WB -strict]]
  set t1b [tryit [list xschem new_schematic switch $WB]]
  set t1cur [cur]
  set ::tabbed_interface $ti
  set t1p [port_ask "set ::tabbed_interface 0\nset c \[catch {xschem new_schematic switch $WB} r\]\nset ::tabbed_interface $ti\nlist \$c \$r"]
  set ::tabbed_interface 0
  set t1cure {} ; regexp {Turn it on again \(([^()]*)\)} [lindex $t1a 1] -> t1cure
  catch {uplevel #0 $t1cure}
  set t1set $::tabbed_interface
  set t1c [tryit [list xschem new_schematic switch $WB -strict]] ; set t1cur2 [cur]
  set ::tabbed_interface $ti
  home_a
  check "T1-2376 A TAB THAT IS THERE, ASKED FOR WHILE THE TABBED INTERFACE IS TURNED OFF, is told so and how to reach it (not that it is gone): with the word, and in a client's message; without the word a script gets 1 as before; the cure the sentence names, carried out as it is written, turns the setting on and the same call is made" \
    [list $t1a $t1b $t1cur $t1p $t1cure $t1set $t1c $t1cur2] [list [list 1 [s_tab $NS $WB]] {0 1} $WA [list 1 [s_tab $NS $WB]] {set tabbed_interface 1} 1 {0 0} $WB]
} else {
  say "skip: T1-2376 a tab asked for while the tabbed interface is turned off (needs a display and a tab: with no display that switch is made)"
}

# ── K: what stays ──
home_a
# K1: a client's message that waits by itself. While it waits: a proc of the program's kind
# switches (a), a timer's own script switches at the top level (b), a timer's script whose
# command is, letter for letter, a command of the waiting message (s), a second client's message
# with a switch and a window name of its own arrives (c) and waits too, and while IT waits a
# timer's script with the command of the FIRST message runs (o); a timer's script again after
# it (d). Then the first message goes on, and its own switch after the wait is its own still (e).
unset -nocomplain ::k_in ::k_go ::k_a ::k_b ::k_c ::k_d ::k_s ::k_o ::k_i ::k_i_in ::k_after ::k_c_after ::k_after_wait
proc k_proc {} { return [list [catch {xschem new_schematic switch .x9.drw} r] $r] }
set ::k_o_n 0
set ::k_o_script {if {[info exists ::k_i_in]} {set ::k_o [list [catch {xschem new_schematic switch .x9.drw} r] $r] ; set ::k_i 1} elseif {[incr ::k_o_n] < 400} {after 25 $::k_o_script} else {set ::k_o gaveup ; set ::k_i 1}}
proc k_during {n} {
  if {![info exists ::k_in]} { if {$n < 400} { after 25 [list k_during [incr n]] } else { set ::k_go gaveup } ; return }
  set ::k_a [k_proc]
  after 1 {set ::k_b [list [catch {xschem new_schematic switch .x8.drw} r] $r] ; set ::k_bdone 1}
  vwait ::k_bdone
  after 1 {set ::k_s [list [catch {xschem new_schematic switch .x9.drw} r] $r] ; set ::k_sdone 1}
  vwait ::k_sdone
  after 25 $::k_o_script
  set ::k_c [port_ask "set ::k_i_in 1\nvwait ::k_i\nxschem new_schematic switch .x6.drw\nset ::k_c_after carried_out"]
  after 1 {set ::k_d [list [catch {xschem switch .x7.drw} r] $r] ; set ::k_ddone 1}
  vwait ::k_ddone
  set ::k_go 1
}
after 25 [list k_during 0]
set k1 [port_ask "set ::k_in 1\nvwait ::k_go\nset ::k_after_wait 1\nxschem new_schematic switch .x9.drw\nset ::k_after carried_out"]
proc kv {n} { return [expr {[info exists ::$n] ? [set ::$n] : {unset}}] }
check "K1-2376 A CLIENT'S MESSAGE WAITS BY ITSELF (vwait), and meanwhile the program's own code switches to a window that is not there: a proc's switch answers 1 (a), a timer's script at the top level answers 1 (b), and again after another client's message came and went (d): none of them is raised (controls)" \
  [list [kv k_a] [kv k_b] [kv k_d]] [list {0 1} {0 1} {0 1}]
check "K5-2376 A TIMER'S SCRIPT WHOSE COMMAND IS, LETTER FOR LETTER, A COMMAND OF THE MESSAGE THAT WAITS answers 1 and is not raised: it runs while the message waits and is not the message" \
  [kv k_s] {0 1}
check "K6-2376 A TIMER'S SCRIPT WITH A COMMAND OF THE FIRST MESSAGE, RUN WHILE A SECOND MESSAGE WAITS INSIDE THE FIRST ONE'S WAIT, answers 1 and is not raised" \
  [kv k_o] {0 1}
check "K2-2376 A SECOND CLIENT'S MESSAGE THAT ARRIVES INSIDE THE FIRST ONE'S WAIT, with a window name of its own, gets the error for its own switch after its own wait, and the command after it is not carried out (c); the first message goes on after its wait, and its own switch after the wait gets the error under its own name too (e: the command before the switch was carried out, the one after it not)" \
  [list [kv k_c] [info exists ::k_c_after] $k1 [info exists ::k_after_wait] [info exists ::k_after]] \
  [list [s_none $NS .x6.drw] 0 [s_none $NS .x9.drw] 1 0]
# K3: a proc the message calls, and a file the message reads
set kf [file join $S k3_file.tcl]
wfile $kf "set ::k3_sw \[xschem new_schematic switch .x9.drw\]\nset ::k3_after carried_out"
unset -nocomplain ::k3_sw ::k3_after
set k3a [port_ask "k_proc"]
set k3b [port_ask "source $kf\nlist \$::k3_sw \$::k3_after"]
set k3c [port_ask "namespace eval ::k3ns {xschem new_schematic switch .x9.drw}"]
set k3d [port_ask "apply {{} {xschem new_schematic switch .x9.drw}}"]
set k3e [port_ask "set t {xschem new_schematic } ; append t {switch .x9.drw} ; eval \$t"]
check "K3-2376 A PROC THE MESSAGE CALLS AND A FILE THE MESSAGE READS are not the message: their switch answers 1 as before and the file's next line is carried out; so does a switch inside `namespace eval`, inside `apply`, and in a text the message builds and then evaluates (controls; each of them uses the word `-strict`)" \
  [list $k3a $k3b $k3c $k3d $k3e] [list {0 1} {1 carried_out} 1 1 1]
set k7a [port_ask "proc k7p {} {uplevel #0 {xschem new_schematic switch .x9.drw}} ; k7p"]
set k7b [port_ask "proc k7c {body} {uplevel 1 \$body} ; k7c {xschem new_schematic switch .x9.drw}"]
set k7f [file join $S k7_file.tcl] ; wfile $k7f "xschem new_schematic switch .x9.drw"
set k7c [port_ask "source $k7f ; set z {xschem new_schematic switch .x9.drw}"]
check "K7-2376 A PROC THE MESSAGE DEFINES THAT EVALUATES A BODY AT THE TOP LEVEL, a body handed to such a proc, and a file whose line is letter for letter in the message: each is a proc's or a file's doing, the answer 1" \
  [list $k7a $k7b $k7c] [list 1 1 {xschem new_schematic switch .x9.drw}]
# K4: after a message that ended with the error, and after one that ended with an error of its own
set a [port_ask "xschem new_schematic switch .x9.drw"]
set k4a [tryit {xschem new_schematic switch .x9.drw}]
set b [port_ask "error boom_2376\nxschem new_schematic switch .x9.drw"]
set k4b [tryit {xschem new_schematic switch .x9.drw}]
check "K4-2376 AFTER A MESSAGE THAT ENDED WITH AN ERROR (the switch's own; an error of the message's own) the same command in a script of the session answers 1 and raises nothing: the message's mark is gone with it" \
  [list $a $k4a $b $k4b] [list [s_none $NS .x9.drw] {0 1} boom_2376 {0 1}]
# K8: a timer of the program's own whose script is a command of the waiting message as Tcl reads
# it: the message wrote that command on a continued line, the timer's text has the one blank
# Tcl makes of the backslash, the line end and the blanks. The timer is set off straight from
# the message's wait (no wait of the suite's own stands between) and is not the message.
unset -nocomplain ::k8_in ::k8_go ::k8_s ::k8_after
proc k8_during {n} {
  if {![info exists ::k8_in]} { if {$n < 400} { after 25 [list k8_during [incr n]] } else { set ::k8_go gaveup } ; return }
  after 1 {set ::k8_s [list [catch {xschem new_schematic switch  .x9.drw} r] $r] ; set ::k8_go 1}
}
after 25 [list k8_during 0]
set k8 [port_ask "set ::k8_in 1\nvwait ::k8_go\nxschem new_schematic switch \\\n    .x9.drw\nset ::k8_after carried_out"]
check "K8-2376 A TIMER'S SCRIPT THAT IS A COMMAND OF THE WAITING MESSAGE BUT FOR THE MESSAGE'S CONTINUED LINE answers 1 and is not raised; the message's own switch on that continued line, after its wait, gets the error" \
  [list [kv k8_s] $k8 [info exists ::k8_after]] [list {0 1} [s_none $NS .x9.drw] 0]

# ── C: the pipe's reader ──
home_a
# in this process: a line read from a channel, as --pipe hands it
proc pipe_line {line} {
  set pf [file join $::S pipe_line.txt]
  wfile $pf $line
  set ch [open $pf r]
  set rc [catch {stdin_repl_read $ch} r]
  catch {close $ch}
  return [list $rc $r]
}
unset -nocomplain ::c1_after ::c1_plain
set c1 [pipe_line "xschem new_schematic switch .x9.drw ; set ::c1_after carried_out"]
set c1b [pipe_line "set ::c1_plain \[file tail \[xschem get schname\]\]"]
set tok [xschem wait_mark]
unset -nocomplain ::c1_busy
set c1c [pipe_line "xschem new_schematic switch $W2 ; set ::c1_busy carried_out"]
xschem wait_unmark $tok
check "C1-2376 THE PIPE'S OWN READER (stdin_repl_read), fed a line from a channel: a switch to a window that is not there ends the line (the command after it is not carried out), so does a switch to another window while the current one is busy; the reader itself raises nothing and the next line is carried out" \
  [list $c1 [info exists ::c1_after] $c1b [expr {[info exists ::c1_plain] ? $::c1_plain : {unset}}] $c1c [info exists ::c1_busy] [cur]] \
  [list {0 {}} 0 {0 {}} sheetA.sch {0 {}} 0 $WA]
# C5: a line on the pipe that FAILED, taken in while a message on the port waits: the port's
# message is still the one under way when it goes on, and its own switch gets the error
unset -nocomplain ::c5_in ::c5_go ::c5_line ::c5_after ::c5_pipe_after
proc c5_during {n} {
  if {![info exists ::c5_in]} { if {$n < 400} { after 25 [list c5_during [incr n]] } else { set ::c5_go gaveup } ; return }
  set ::c5_line [pipe_line "xschem new_schematic switch .x6.drw ; set ::c5_pipe_after carried_out"]
  set ::c5_go 1
}
after 25 [list c5_during 0]
set c5 [port_ask "set ::c5_in 1\nvwait ::c5_go\nxschem new_schematic switch .x9.drw\nset ::c5_after carried_out"]
check "C5-2376 A LINE ON THE PIPE THAT ENDED WITH THE ERROR, TAKEN IN WHILE A MESSAGE ON THE PORT WAITS: the line ends at its switch; the port's message goes on after its wait as the message under way, and its own switch gets the error" \
  [list [kv c5_line] [info exists ::c5_pipe_after] $c5 [info exists ::c5_after]] [list {0 {}} 0 [s_none $NS .x9.drw] 0]
# C6: the switch on a continued line inside a body, on the pipe: a message of several lines
# (the pipe's reader takes lines until the command is whole), the same shapes as on the port
proc pipe_text {text} {
  set pf [file join $::S pipe_text.txt]
  wfile $pf $text
  set ch [open $pf r]
  foreach _ [split $text \n] { catch {stdin_repl_read $ch} }
  catch {close $ch}
}
unset -nocomplain ::c6 ::c6r
pipe_text "if {1} {\n  xschem new_schematic switch \\\n      .x9.drw\n  lappend ::c6 if_body\n}"
pipe_text "foreach w {.x9.drw} {\n  xschem new_schematic switch \\\n      \$w\n  lappend ::c6 foreach_body\n}"
pipe_text "catch {\n  xschem new_schematic switch \\\n      .x9.drw\n} ::c6r"
pipe_text "foreach w {.x9.drw} {\n  if {1} {\n    xschem new_schematic switch \\\n        \$w\n    lappend ::c6 inner_body\n  }\n}"
pipe_text "if {1} {\n  xschem new_schematic switch .x9.drw\n  lappend ::c6 one_line\n}"
pipe_text "xschem new_schematic switch \\\n    .x9.drw ; lappend ::c6 top_level"
check "C6-2376 ON THE PIPE A SWITCH ON A CONTINUED LINE INSIDE A BODY ends its message like the same switch on one line: in the body of `if`, of `foreach`, in a body inside another, on one line (control), continued at the top level: nothing after it is carried out; in the body of `catch` the sentence is in its variable" \
  [list [kv c6] [kv c6r]] [list unset [s_none $NS .x9.drw]]
# by a child xschem: lines on its standard input, a session log of its own. Started without -q
# (a child with no session log, as in C4, leaves at the end of its start with -q and reads
# nothing; with a session log the lines are read either way). Each child's last line is
# `exit 0`, and `timeout` bounds it.
proc child {tag opts lines} {
  set d [file join $::S child_$tag] ; file mkdir $d
  set in [file join $d in.txt] ; wfile $in [join $lines \n]
  set rc [catch {exec timeout 150 [info nameofexecutable] --nogui --pipe {*}$opts < $in > [file join $d out.txt] 2> [file join $d err.txt]} e]
  return $d
}
set cd [file join $S child_log] ; file mkdir [file join $cd logdir]
set o1 [file join $cd after_switch.txt] ; set o2 [file join $cd caught.txt] ; set o3 [file join $cd next_line.txt]
set d [child log [list --logdir [file join $cd logdir]] [list \
  "set ::autosave_backup 0" \
  "xschem new_schematic switch .x9.drw ; set f \[open {$o1} w\] ; close \$f" \
  "set f \[open {$o2} w\] ; puts \$f \[list \[catch {xschem new_schematic switch .x9.drw} r\] \$r\] ; close \$f" \
  "set f \[open {$o3} w\] ; puts \$f \[xschem new_schematic switch .drw\] ; close \$f" \
  "exit 0"]]
set err [rfile [file join $d err.txt]]
check "C2-2376 A CHILD XSCHEM READS ITS LINES FROM A PIPE (--pipe, a session log of its own): a line that switches to a window that is not there and then writes a file: the file is NOT written and the sentence is on the child's standard error; a line that catches the error has the sentence; the next line is carried out (a switch to the window that is current answers 0)" \
  [list [file exists $o1] [expr {[string first [s_none $NS .x9.drw] $err] >= 0}] [string trim [rfile $o2]] [string trim [rfile $o3]]] \
  [list 0 1 [list 1 [s_none $NS .x9.drw]] 0]
set clog [rfile [file join $cd logdir Xschem.log]]
check "C3-2376 THE CHILD'S SESSION LOG holds the line that ended with the error as a comment, by the pipe reader's own rule for a line that failed, and no live line of it" \
  [list [regexp -all -line {^# failed: xschem new_schematic switch \.x9\.drw ; set f } $clog] \
        [regexp -all -line {^xschem new_schematic switch \.x9\.drw ; set f } $clog]] {1 0}
set cn [file join $S child_nolog] ; file mkdir $cn
set o4 [file join $cn after_switch.txt]
set d [child nolog [list --nolog] [list \
  "xschem new_schematic switch .x9.drw ; set f \[open {$o4} w\] ; close \$f" \
  "exit 0"]]
check "C4-2376 A LIMIT, AS BEFORE: a child with NO session log (--nolog) has its pipe read by Tcl's own reader, where no message is marked: the line goes on after the switch that was not made and the file is written" \
  [file exists $o4] 1

# ── R: the rule's proc not there, or failing ──
home_a
unset -nocomplain ::r1_after
catch {rename switch_refused sr_kept_2376}
set r1a [tryit {xschem new_schematic switch .x9.drw -strict}]
set r1b [port_ask "xschem new_schematic switch .x9.drw\nset ::r1_after carried_out"]
proc switch_refused {args} { error rule_failed_2376 }
set r1c [tryit {xschem new_schematic switch .x9.drw -strict}]
set r1d [tryit {xschem switch .x9.drw -strict}]
rename switch_refused {} ; catch {rename sr_kept_2376 switch_refused}
check "R1-2376 WHERE THE RULE'S PROC IS NOT THERE, OR FAILS, the answer is the one every caller had and nothing is raised: with the word 1, and a client's message goes on after its switch; with a proc that fails 1, in both forms; with the proc put back the word raises again" \
  [list $r1a $r1b $r1c $r1d [tryit {xschem new_schematic switch .x9.drw -strict}]] [list {0 1} carried_out {0 1} {0 1} [list 1 [s_none $NS .x9.drw]]]

# ── X: a message that puts off its own switch and waits for it ──
unset -nocomplain ::x_idle ::x_next
set ::bg_seen 0 ; if {$GUI} { bg_watch 45 }
set xa [after 4000 {if {![info exists ::x_idle]} {set ::x_idle gave_up}}]
set x1 [port_ask "after idle {xschem new_schematic switch .x9.drw ; set ::x_idle done}\nvwait ::x_idle\nset ::x_next carried_out"]
after cancel $xa ; catch {after cancel $::bg_after}
check "X1-2376 A MESSAGE THAT PUTS OFF ITS OWN SWITCH (after idle) AND WAITS FOR IT is answered as it always was: the put-off script runs while the message waits, its switch answers 1 and it goes on; the message's wait ends, its next line is carried out and is the reply; no error box" \
  [list $x1 [kv x_idle] $::bg_seen] [list carried_out done 0]

# ── F: the main window's close script of the windows interface, during a message that waits ──
# The script is taken from the proc that sets it (setup_tabbed_interface), letter for letter, and
# run at the top level as the window manager's request runs it, with the windows interface set for
# that time. The close question is stood in for (it answers "do not close"), in this process only.
proc close_script_windows_interface {} {
  set b [info body setup_tabbed_interface] ; set key "wm protocol . WM_DELETE_WINDOW \{"
  set i [string first $key $b] ; if {$i < 0} { return {} }
  set j [expr {$i + [string length $key] - 1}]
  for {set e [string first "\}" $b $j]} {$e >= 0} {set e [string first "\}" $b [expr {$e + 1}]]} {
    if {[info complete [string range $b $j $e]]} { return [lindex [string range $b $j $e] 0] }
  }
  return {}
}
set ::CS [close_script_windows_interface]
if {$GUI && $WC ne {} && [kind $WC] eq {window} && [string first {xschem new_schematic switch .drw} $::CS] >= 0} {
  catch {rename session_close_ask sca_kept_2376}
  proc session_close_ask {} { incr ::f1_asked ; return 0 }
  # each window's own setting: 1 in the main window, 0 in the other one, which is made the current one
  catch {xschem new_schematic switch $WA} ; set ::auto_hilight 1
  catch {xschem new_schematic switch $WC} ; set ::auto_hilight 0
  catch { raise [winfo toplevel $WC] ; update ; event generate $WC <Motion> -warp 1 -x 30 -y 30 ; update }
  if {[cur] ne $WC} { catch {xschem new_schematic switch $WC} }
  unset -nocomplain ::f1_in ::f1_go ::f1_sw ::f1_rec ::f1_w
  set ::f1_asked 0 ; set ::bg_seen 0
  proc f1_during {n} {
    if {![info exists ::f1_in]} { if {$n < 400} { after 25 [list f1_during [incr n]] } else { set ::f1_go gaveup } ; return }
    set tok [xschem wait_mark]
    set ti $::tabbed_interface ; set ::tabbed_interface 0
    set before [list [cur] $::auto_hilight]
    after 1 $::CS
    bg_watch 18
    after 2000 {set ::f1_w 1} ; vwait ::f1_w
    catch {after cancel $::bg_after}
    set ::tabbed_interface $ti
    set ::f1_rec [list $before [cur] $::auto_hilight $::f1_asked $::bg_seen]
    xschem wait_unmark $tok
    set ::f1_go 1
  }
  after 25 [list f1_during 0]
  set f1 [port_ask "set ::f1_in 1\nvwait ::f1_go\nset ::f1_sw \[xschem new_schematic switch .drw\]\nset ::f1_done 1"]
  catch {xschem new_schematic switch $WC} ; set f1w $::auto_hilight
  catch {xschem new_schematic switch $WA} ; set f1m $::auto_hilight
  rename session_close_ask {} ; catch {rename sca_kept_2376 session_close_ask}
  home_a
  check "F1-2376 THE MAIN WINDOW'S CLOSE SCRIPT OF THE WINDOWS INTERFACE, RUN WHILE A CLIENT'S MESSAGE WAITS THAT HOLDS THE SAME SWITCH TEXT, another window current and busy: no error box, the close question is reached, the busy window stays the current one under its own setting, afterwards each window has its own setting, and the message's own switch after its wait is made" \
    [list [kv f1_rec] $f1 [kv f1_sw] $f1w $f1m] [list [list [list $WC 0] $WC 0 1 0] 1 0 0 1]
} else {
  say "skip: F1-2376 the main window's close script of the windows interface during a message that waits (needs a display and a window of its own)"
}

# ── L: the session log ──
if {$LOG eq {}} {
  say "skip: L1-2376 L2-2376 the session log's lines of a client's messages (no session log: run with --logdir)"
  t_finish
}
set n1 [logn]
set a [port_ask "xschem new_schematic switch .x9.drw\nset ::l2_after carried_out"]
set c2 [comments_since $n1] ; set l2 [lines_since $n1]
set n2 [logn]
set b [tryit {xschem new_schematic switch .x9.drw -strict}]
check "L2-2376 THE SESSION LOG OF A MESSAGE THAT ENDED WITH THE ERROR: every line of the message is a comment, by the port's own rule for a message that failed, and none of its lines is live (a replay carries none of it out); a script's own switch with the word, refused, writes no line" \
  [list $a $c2 $l2 [lindex $b 0] [lines_since $n2]] \
  [list [s_none $NS .x9.drw] [list {# failed: xschem new_schematic switch .x9.drw} {# set ::l2_after carried_out}] {} 1 {}]
t_finish
