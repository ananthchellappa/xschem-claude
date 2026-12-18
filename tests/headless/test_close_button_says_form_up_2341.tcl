## test_close_button_says_form_up_2341.tcl -- issue 2341: the window frame's close button,
## where it closes the tab in front, is under the rule of a property form that is up.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_close_button_says_form_up_2341
##
## WHAT THE USER MET. Two tabs, a property form up (the key `q`), the close button of the
## window's frame. With an unsaved edit in the tab in front the button tried its question,
## which cannot come while the form holds its place, closed nothing and said nothing. With
## a value typed in the form and nothing unsaved it closed the tab, and what was typed was
## gone. The key Ctrl-w and File > `Quit Xschem` say one line there since issue 2265.
##
## The fixture is that issue's (fa.sch in the first tab, fb.sch in a second one, which is
## in front; its block xb1, a text, a wire). The door is `main_window_close`, the script of
## the frame's close button (`wm protocol . WM_DELETE_WINDOW`).
##
## N  on every arm: the button's script asks the rule; without a display no form is up.
## B  with a display: the tab edited and the form up, the button says the rule's line with
##    its own cure (`close the window again`), asks nothing, closes nothing, the form keeps
##    what was typed; the cure followed asks the question; a value typed and nothing
##    unsaved: the other line, nothing closes; a form that waits (`Enter text`) is named
##    the same way; nothing typed and nothing unsaved: the tab closes, as at the key; the
##    three doors (the button, File > `Quit Xschem`, Ctrl-q) each close nothing and name
##    the form; `u` after the refused press takes the tab's edit back.
## L  with the session log: a refused press writes no line.

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc t_finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
set scratch [test_scratch closebtn2341]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc t_rd {path} { set f [::open $path r] ; set d [read $f] ; ::close $f ; return $d }
## the sentences, as the product says them
proc SAYW {verb form again} { return "$verb: nothing was closed, because the question about the unsaved changes cannot be asked while the form `$form` is open. Close that form first, then $again." }
proc SAYS {verb form} { return "Close the form `$form` first: nothing was closed ($verb)" }
proc SAYTW {verb form again} { return "$verb: nothing was closed, because the form `$form` holds a change that was not applied. Press OK or Cancel in that form first, then $again." }
proc SAYT {verb form} { return "Press OK or Cancel in the form `$form` first: nothing was closed ($verb)" }

if {[catch {

check "N1-2341 the script of the frame's close button asks the rule of a property form that is up before it closes a tab" \
  [expr {[string first {form_holds_question close button} [info body main_window_close]] >= 0}] 1

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB sub.sch] "$head\nN 0 0 100 0 {lab=A}\n"
set FA [t_wr [file join $scratch fa.sch] "$head\nT {ALPHA} -200 -100 0 0 0.4 0.4 {}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=xa1 note=NOTE_A}\n"]
set FB [t_wr [file join $scratch fb.sch] "$head\nT {BETA} -200 -100 0 0 0.4 0.4 {}\nN -200 100 -100 100 {lab=WIRE_B}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=xb1 note=NOTE_B}\n"]
set md5 [list [t_rd $FA] [t_rd $FB]]

if {!$GUI} {
  xschem load $FA
  xschem wire 500 500 600 500
  check "N2-2341 without a display no form is up: the rule answers 0 at the button's door, with an unsaved edit on the sheet ({raised; answered}; the sheet is edited)" \
    [list [list [catch {form_holds_question close button} e] $e] [xschem get modified]] [list {0 0} 1]
  xschem set_modify 0
  puts "skip: B1-2341 B2-2341 B3-2341 B4-2341 B5-2341 B6-2341 B7-2341 B8-2341 L1-2341 L2-2341 the frame's close button while a property form is up (no display: no form comes up)"
} else {
  catch {wm geometry . 900x600+20+20} ; update
  proc t_desc {w} { set r [list $w] ; foreach c [winfo children $w] { set r [concat $r [t_desc $c]] } ; return $r }
  proc t_btn {top labels} {
    foreach w [t_desc $top] {
      if {[catch {$w cget -text} t] || [lsearch -exact {Button TButton} [winfo class $w]] < 0} continue
      if {[lsearch -exact $labels $t] >= 0} { $w invoke ; return 1 }
    }
    return 0
  }
  proc t_type {top old new} {
    set n 0
    foreach w [t_desc $top] {
      set c [winfo class $w]
      if {$c eq {Entry} || $c eq {TEntry}} {
        if {![catch {$w get} v] && [string first $old $v] >= 0} {
          set v [string map [list $old $new] $v] ; catch {$w configure -state normal} ; $w delete 0 end ; $w insert 0 $v ; incr n
        }
      } elseif {$c eq {Text}} {
        if {![catch {$w get 1.0 {end - 1 chars}} v] && [string first $old $v] >= 0} {
          set v [string map [list $old $new] $v] ; $w delete 1.0 end ; $w insert 1.0 $v ; incr n
        }
      }
    }
    return $n
  }
  proc t_holds {top word} {
    foreach w [t_desc $top] {
      set c [winfo class $w]
      if {($c eq {Entry} || $c eq {TEntry}) && ![catch {$w get} v] && [string first $word $v] >= 0} { return 1 }
      if {$c eq {Text} && ![catch {$w get 1.0 {end - 1 chars}} v] && [string first $word $v] >= 0} { return 1 }
    }
    return 0
  }
  proc menu_pick {top label} {
    set n [.menubar index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne $top} continue
      set m [.menubar entrycget $i -menu] ; catch {uplevel #0 [$m cget -postcommand]}
      set k [$m index end]
      for {set j 0} {$j <= $k} {incr j} {
        if {[$m type $j] eq {command} && [$m entrycget $j -label] eq $label} { $m invoke $j ; return picked }
      }
    }
    return no-entry
  }
  proc t_clean {} {
    catch {destroy .dialog} ; catch {slickprop::cancel}
    catch {xschem set semaphore 0} ; catch {xschem abort_operation}
    set guard 0
    while {[llength [xschem windows]] > 1 && [incr guard] < 12} {
      foreach e [xschem windows] {
        set w [lindex $e 0]
        if {$w eq {.drw}} { continue }
        catch {xschem new_schematic switch $w}
        catch {xschem set semaphore 0} ; catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $w {}} ; catch {update}
      }
    }
    catch {xschem new_schematic switch .drw} ; catch {xschem set semaphore 0}
    catch {xschem set_modify 0}
  }
  set tabs0 $::tabbed_interface
  set ::tabbed_interface 1
  setup_tabbed_interface ; update
  ## the question: over a form the product's own (it returns at once); else the row's answer
  set ::t_asked {} ; set ::t_answer {}
  rename ::ask_save ::t_real_ask_save
  proc ::ask_save {{ask {save file?}} {cancel 1}} {
    lappend ::t_asked [lindex [split $ask \n] 0]
    if {[winfo exists .dialog]} { return [::t_real_ask_save $ask $cancel] }
    set ::tctx::rcode $::t_answer
    return $::t_answer
  }
  ## the sentences the Command window is told while a door is pressed
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$tag in {error note} && ![string match {#*} $line]} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }
  ## the state after a door: {tabs beside the first; the tab in front is the second; the
  ## form's title ({} when none); the typed word is in the form; the status line; what the
  ## Command window was told; the questions asked; raised}
  proc t_state {raised} {
    set title {} ; set typed 0
    if {[winfo exists .dialog]} { set title [wm title .dialog] ; set typed [t_holds .dialog TYPED] }
    return [list [xschem get ntabs] [expr {[xschem get current_win_path] eq $::cv}] $title $typed \
      [xschem get statusmsg] $::t_ciw $::t_asked $raised]
  }
  ## the session log's live lines (no comment) from a byte on; {} with no log
  proc t_log_size {} {
    if {[catch {xschem get actionlog_filename} f] || $f eq {} || ![file exists $f]} { return -1 }
    catch {xschem log_action -flush}
    return [file size $f]
  }
  proc t_log_new {from} {
    if {$from < 0 || [catch {xschem get actionlog_filename} f] || $f eq {}} { return {} }
    set fd [::open $f r] ; seek $fd $from ; set d [read $fd] ; ::close $fd
    set o {}
    foreach l [split $d \n] { set l [string trim $l] ; if {$l ne {} && [string index $l 0] ne {#}} { lappend o $l } }
    return $o
  }
  ## While the form `.dialog` is up: `edit` is done in it, the status line is given a line
  ## of the row's own, `door` is pressed and the state is noted; `after` is run (the cure,
  ## followed: it leaves the form itself) or the form is left by Cancel. The poll takes its
  ## record's place when it starts on the form, so a second round cannot overtake it.
  proc t_poll {} {
    if {$::t_done ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog]} {
      set ::t_done BUSY
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      catch {uplevel #0 $::t_edit}
      catch {xschem statusmsg -hold {the line of the row}}
      set ::t_ciw {} ; set ::t_asked {}
      set ::t_log0 [t_log_size]
      set raised {}
      if {[catch {uplevel #0 $::t_door} e]} { set raised "RAISED:$e" }
      catch {update}
      set ::t_rec [t_state $raised]
      set ::t_lognew [t_log_new $::t_log0]
      set ::t_more {}
      if {$::t_after ne {}} { catch {uplevel #0 $::t_after} ::t_more }
      if {[winfo exists .dialog]} { t_btn .dialog Cancel }
      set ::t_done left
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 t_poll } else { set ::t_done NO-FORM }
  }
  ## One case: fa.sch in the first tab, fb.sch in a second one, which is in front. `edited`
  ## says which tab gets an unsaved edit (a wire drawn): A, B or none. Answers {how the case
  ## ended; the state after the door; what `after` answered; the two files are as they were}.
  proc t_case {edited sel opener edit door {after {}} {how create}} {
    global FA FB md5
    t_clean
    xschem load $FA ; catch {update}
    if {$edited eq {A}} { xschem wire 500 500 600 500 }
    xschem new_schematic $how {} $FB ; catch {update}
    set ::cv [xschem get current_win_path]
    if {$edited eq {B}} { xschem wire 500 500 600 500 }
    xschem unselect_all
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_more {} ; set ::t_lognew {}
    set ::t_edit $edit ; set ::t_door $door ; set ::t_after $after
    set ::t_answer {}
    after 30 t_poll
    catch {uplevel #0 $opener}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    set r [list $::t_done $::t_rec $::t_more [expr {[list [t_rd $FA] [t_rd $FB]] eq $md5}]]
    t_clean
    return $r
  }
  proc t_q {}     { catch {xschem callback $::cv 2 300 300 113 0 0 0} }
  proc t_ctrlq {} { catch {xschem callback $::cv 2 400 300 113 0 0 4} ; catch {update} }
  set E_inst {t_type .dialog NOTE_B NOTE_TYPED}
  set E_text {t_type .dialog BETA BETA_TYPED}
  set EP {Edit Properties}
  set headB {Schematic "fb.sch" has unsaved changes.}

  ## the tab in front edited, the form of its block up with a note typed, the frame's button
  set r [t_case B {xschem select instance xb1} t_q $E_inst main_window_close]
  set logB1 $::t_lognew
  check "B1-2341 the second tab is edited, the form of its block xb1 is up with a note typed, the\
 frame's close button: no question is tried, nothing closes, the form keeps what was typed,\
 the status line says `[SAYS Close $EP]` and the Command window the whole sentence with the\
 button's own cure, once ({how the case ended; {tabs beside the first; the second tab is in\
 front; the form's title; the typed note is in it; the status line; the Command window;\
 questions tried; raised}; -; the files are as they were})" \
    $r [list left [list 1 1 $EP 1 [SAYS Close $EP] [list [SAYW Close $EP {close the window again}]] {} {}] {} 1]

  ## the cure, followed in the state the refusal left: Cancel in the form, the button again
  set cure {
    t_btn .dialog Cancel ; catch {update}
    set ::t_ciw {} ; set ::t_asked {} ; set ::t_answer no
    main_window_close ; catch {update}
    list [winfo exists .dialog] $::t_asked [xschem get ntabs] [llength $::t_ciw]
  }
  set r [t_case B {xschem select instance xb1} t_q $E_inst main_window_close $cure]
  check "B2-2341 the line's cure, followed: Cancel in the form, the button again: the question is\
 asked as ever, and answered No the tab closes ({the form is gone; the question; tabs beside\
 the first; sentences in the Command window})" \
    [lindex $r 2] [list 0 [list $headB] 0 0]

  ## nothing unsaved, a note typed in the form: what was typed is not lost
  set r [t_case none {xschem select instance xb1} t_q $E_inst main_window_close]
  check "B3-2341 nothing unsaved, the form of xb1 up with a note typed, the frame's close button:\
 the tab is not closed, the form keeps the note, and one line says to press OK or Cancel in\
 the form first" \
    $r [list left [list 1 1 $EP 1 [SAYT Close $EP] [list [SAYTW Close $EP {close the window again}]] {} {}] {} 1]

  ## a form that waits: the text's `Enter text`
  set r [t_case B {xschem select text 0} t_q $E_text main_window_close]
  check "B4-2341 the form `Enter text` of a text waits in the edited tab, the frame's close button:\
 nothing closes, no question is tried, and the line names that form" \
    $r [list left [list 1 1 {Enter text} 1 [SAYS Close {Enter text}] [list [SAYW Close {Enter text} {close the window again}]] {} {}] {} 1]

  ## the form waits in a second WINDOW (tabs on), which is edited; the MAIN window's button:
  ## the editor stays on the window whose form waits, and the window whose button was pressed
  ## says the short line in its own status line too
  set ::t_b8 {}
  set r [t_case B {xschem select text 0} t_q $E_text \
    {main_window_close ; set ::t_b8 [list [.statusbar.1 cget -text] [llength [xschem windows]] [xschem get current_win_path]]} \
    {} create_window]
  set logB8 $::t_lognew
  check "B8-2341 the form `Enter text` waits in an edited second window, the main window's close button:\
 nothing closes, and the short line stands in the status line of the main window as well as\
 in the window of the form ({how the case ended; the main window's status line; windows; the\
 editor is on the form's window; that window's status line})" \
    [list [lindex $r 0] [lindex $::t_b8 0] [lindex $::t_b8 1] [expr {[lindex $::t_b8 2] ne {.drw}}] [lindex [lindex $r 1] 4]] \
    [list left [SAYS Close {Enter text}] 2 1 [SAYS Close {Enter text}]]

  ## nothing typed, nothing unsaved: the button closes the tab, as the key does. A record of
  ## what is left as it was (the form then stands over the sheet that is left), not a cure.
  set r [t_case none {xschem select instance xb1} t_q {} main_window_close]
  check "B5-2341 a record of what is left as it was: nothing unsaved and nothing typed in the form,\
 the frame's close button closes the tab in front under the form, as Ctrl-w does, with no\
 question and no sentence ({how the case ended; tabs beside the first; questions tried; the\
 Command window})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 6] [lindex [lindex $r 1] 5]] [list left 0 {} {}]

  ## the three doors with the form up and the tab in front edited: each closes nothing,
  ## asks nothing and names the form
  set three {}
  foreach door [list main_window_close {menu_pick File {Quit Xschem}} t_ctrlq] {
    set r [t_case B {xschem select instance xb1} t_q $E_inst $door]
    lassign [lindex $r 1] tabs front title typed line ciw asked
    lappend three [list [lindex $r 0] $tabs $title $typed [string match "Close the form `$EP` first: nothing was closed (*)" $line] [llength $ciw] $asked]
  }
  check "B6-2341 the frame's close button, File > Quit Xschem and Ctrl-q with the form up and the\
 tab in front edited end alike: nothing closes, nothing is asked, the form keeps the note,\
 and the status line names the form ({how the case ended; tabs beside the first; the form's\
 title; the typed note is in it; the line names the form; sentences in the Command window;\
 questions tried} of each)" \
    $three [lrepeat 3 [list left 1 $EP 1 1 1 {}]]

  ## one key further on: after the refused press the form is left and `u` takes the edit back
  set further {
    t_btn .dialog Cancel ; catch {update}
    set w0 [xschem get wires]
    catch {xschem undo} ; catch {update}
    set w1 [xschem get wires]
    catch {xschem redo} ; catch {update}
    list [winfo exists .dialog] [expr {$w0 - $w1}] [expr {[xschem get wires] - $w1}] [xschem get ntabs] [file tail [xschem get schname]]
  }
  set r [t_case B {xschem select instance xb1} t_q $E_inst main_window_close $further]
  check "B7-2341 after the refused press: Cancel in the form, `u` takes the tab's wire back and the\
 redo gives it again, in the same tab ({the form is gone; wires taken back; wires given\
 again; tabs beside the first; the sheet in front})" \
    [lindex $r 2] [list 0 1 1 1 fb.sch]

  if {[t_log_size] < 0} {
    puts "skip: L1-2341 L2-2341 the session log is off on this arm (run_suites.sh --logdir runs it)"
  } else {
    check "L1-2341 the refused press of the frame's close button writes no line into the session log" \
      $logB1 {}
    check "L2-2341 nor does the refused press with the form in a second window" \
      $logB8 {}
  }

  rename ::ask_save {} ; rename ::t_real_ask_save ::ask_save
  rename ::ciw_echo {} ; rename ::t_ciw_real ::ciw_echo
  t_clean
  set ::tabbed_interface $tabs0
}

} err]} {
  puts "FAIL: the suite raised: $err : FAIL"
  puts $::errorInfo
  incr fail
}
catch {test_scratch_drop $scratch}
t_finish
