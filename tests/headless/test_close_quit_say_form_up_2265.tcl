## test_close_quit_say_form_up_2265.tcl -- issue 2265: with a property form up, Ctrl-w on an
## edited tab and File > `Quit Xschem` with an unsaved edit say one line that names the form.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_close_quit_say_form_up_2265
##
## WHAT THE USER MET. The form `Edit Properties` of a device is up (it floats) and the tab
## holds an unsaved edit. Ctrl-w, or File > `Quit Xschem`: no question, nothing closed, not a
## word. The question `Ask Save` is the same window as the form that is up, so it could not
## be made, and the door took that for a Cancel.
##
## THE CHOICE (the card's recommendation, taken under the user's words of 10 December 2026):
## "The close and the Quit ask as ever, or say one line that names the form". Built: the
## line. A question over a form that holds unwritten text would save or drop the sheet
## without what was typed; the line loses nothing: the tab, the form and the typed text stay.
##
## Rows C drive Ctrl-w, rows Q File > `Quit Xschem` and Ctrl-q, rows K what the two doors did
## before and still do (no form up; nothing unsaved; the main window's close button, which
## this issue leaves as it was), row T the Quit typed into the Command window while the line's
## door is refused, row L the session log (with --logdir), row W separate windows instead of
## tabs, row N the arm without a display. Rows E drive the form of a pin placed on a sheet
## (`Edit Pin`, which does not wait), row G the line taken down when its door then goes
## through.
## `ask_save` is stood in for: with a form up it hands on to the product's own (which returns
## at once there), with none up it answers what the row gives it.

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
set scratch [test_scratch closequit2265]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
proc t_rd {path} { set f [::open $path r] ; set d [read $f] ; ::close $f ; return $d }
## the two sentences, as the product says them
proc SAYW {verb form again} { return "$verb: nothing was closed, because the question about the unsaved changes cannot be asked while the form `$form` is open. Close that form first, then $again." }
proc SAYS {verb form} { return "Close the form `$form` first: nothing was closed ($verb)" }
## the form holds a change that was not applied (the sheet has nothing unsaved)
proc SAYTW {verb form again} { return "$verb: nothing was closed, because the form `$form` holds a change that was not applied. Press OK or Cancel in that form first, then $again." }
proc SAYT {verb form} { return "Press OK or Cancel in the form `$form` first: nothing was closed ($verb)" }
## a question that could not be asked at another door (`ask` is its first line)
proc SAYAW {ask form} { return "The question `$ask` cannot be asked while the form `$form` is open, so nothing was done. Close that form first, then do it again." }
proc SAYA {form} { return "Close the form `$form` first: a question could not be asked, nothing was done" }

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB leaf.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=primitive\nformat=\"@name @pinlist @note\"\ntemplate=\"name=l1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB sub.sch] "$head\nN 0 0 100 0 {lab=A}\nC {[file join $LIB leaf.sym]} 300 0 0 0 {name=l1 note=NOTE_L}\n"
set FA [t_wr [file join $scratch fa.sch] "$head\nT {ALPHA} -200 -100 0 0 0.4 0.4 {}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=xa1 note=NOTE_A}\n"]
set FB [t_wr [file join $scratch fb.sch] "$head\nT {BETA} -200 -100 0 0 0.4 0.4 {}\nN -200 100 -100 100 {lab=WIRE_B}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=xb1 note=NOTE_B}\n"]
set md5 [list [t_rd $FA] [t_rd $FB]]

## The two procs that take the line off the status line WRITE A BLANK there. An empty text
## only releases the line's hold and leaves its words standing until something else is said
## (statusmsg(), src/scheduler.c): the form would be gone and the line still read. Row C7
## below reads the same after a real Cancel; this row does not wait for another writer.
set dn {}
foreach d [list [list form_line_down .dialog [SAYS Close {Edit Properties}]] form_line_gone] {
  catch {xschem statusmsg -hold [SAYS Close {Edit Properties}]}
  set was [expr {[xschem get statusmsg] eq [SAYS Close {Edit Properties}]}]
  catch {uplevel #0 $d}
  lappend dn [list $was [string trim [xschem get statusmsg]] [xschem get statusmsg_hold]]
}
check "D1-2265 the line is taken off the status line, not only released: with the line held\
 there, form_line_down (the form is closed) and form_line_gone (the door went through) each\
 leave a blank and no hold ({the line was there; what the status line reads, trimmed; held}\
 of each)" $dn {{1 {} 0} {1 {} 0}}

if {!$GUI} {
  xschem load $FA
  xschem wire 500 500 600 500
  set r {}
  foreach d {{form_holds_question close} {form_holds_question quit}} { lappend r [list [catch {uplevel #0 $d} e] $e] }
  check "N2265-0 without a display no form is up: the doors' question about a form answers 0 for\
 the close and for the Quit, with an unsaved edit on the sheet ({raised; answered} of each;\
 the sheet is edited)" \
    [list $r [xschem get modified]] [list {{0 0} {0 0}} 1]
  xschem set_modify 0
  foreach b {C1 C2 C3 C4 C5 C6 C7 C8 Q1 Q2 Q3 Q4 Q5 Q6 Q7 K1 K2 K3 K4 P1 P2 O1 O2 O3 E1 E2 E3 E4 E5 G1 V1 T1 L1 L2 W1 W2} {
    puts "skip: $b-2265 a close or a Quit while a property form is up (no display: no form comes up)"
  }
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
  ## is `word` in a field of the form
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
  ## the sentences the Command window is told while a door is pressed (its lines of the kind
  ## `error` and `note`; with the session log on, the log's own lines are shown there too,
  ## and a comment of the log is no sentence)
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$tag in {error note} && ![string match {#*} $line]} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }
  ## the form's own line as the eye has it: its text when the line is drawn, lies
  ## inside the form and on the screen; {} when the form has no line; a word when it has one
  ## that is not in view
  proc t_formline {} {
    set w .dialog.flim
    if {![winfo exists $w]} { return {} }
    catch {update idletasks}
    if {![winfo viewable $w]} { return NOT-DRAWN }
    set x [winfo rootx $w] ; set y [winfo rooty $w]
    if {$x < 0 || $y < 0 || $y + [winfo height $w] > [winfo screenheight $w] || $x >= [winfo screenwidth $w]} { return OFF-SCREEN }
    if {$y + [winfo height $w] > [winfo rooty .dialog] + [winfo height .dialog]} { return CUT-OFF }
    return [$w cget -text]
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
  ## While the form `.dialog` is up: `TYPED` is typed into it, the status line is given a line
  ## of the row's own, `door` is pressed and the state is noted; `after` is run (the cure,
  ## followed: it leaves the form itself) or the form is left by Cancel.
  proc t_poll {} {
    if {$::t_done ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog]} {
      set ::t_done BUSY
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      catch {uplevel #0 $::t_edit}
      catch {xschem statusmsg -hold {the line of the row}}
      set ::t_ciw {} ; set ::t_asked {}
      set raised {}
      if {[catch {uplevel #0 $::t_door} e]} { set raised "RAISED:$e" }
      catch {update}
      set ::t_rec [t_state $raised]
      set ::t_flim [t_formline]
      set ::t_more {}
      if {$::t_after ne {}} { catch {uplevel #0 $::t_after} ::t_more }
      if {[winfo exists .dialog]} { t_btn .dialog Cancel }
      set ::t_done left
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 t_poll } else { set ::t_done NO-FORM }
  }
  ## One case: fa.sch in the first tab, fb.sch in a second one, which is in front. `edited`
  ## says which tab gets an unsaved edit (a wire drawn): A, B or none. `sel` selects in the
  ## second tab and `opener` asks for the form there. Answers {how the case ended; the state
  ## after the door; what `after` answered; the two files on the disk are as they were}.
  proc t_case {edited sel opener edit door {after {}}} {
    global FA FB md5
    t_clean
    xschem load $FA ; catch {update}
    if {$edited eq {A}} { xschem wire 500 500 600 500 }
    xschem new_schematic create {} $FB ; catch {update}
    set ::cv [xschem get current_win_path]
    if {$edited eq {B}} { xschem wire 500 500 600 500 }
    xschem unselect_all
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_more {}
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
  ## the keys as the editor gets them, in the second tab's window
  proc t_q {}     { catch {xschem callback $::cv 2 300 300 113 0 0 0} }
  proc t_ctrlw {} { catch {xschem callback $::cv 2 400 300 119 0 0 4} ; catch {update} }
  proc t_ctrlq {} { catch {xschem callback $::cv 2 400 300 113 0 0 4} ; catch {update} }
  set E_inst {t_type .dialog NOTE_B NOTE_TYPED}
  set E_text {t_type .dialog BETA BETA_TYPED}
  set EP {Edit Properties}
  set row {the line of the row}
  set headB {Schematic "fb.sch" has unsaved changes.}
  
  ## ── C: Ctrl-w ───────────────────────────────────────────────────────────────────────
  set ::t_flim {}
  set r [t_case B {xschem select instance xb1} t_q $E_inst t_ctrlw]
  set fC1 $::t_flim
  check "C1-2265 the second tab is edited, the form of its block xb1 is up with a note typed,\
 Ctrl-w: no question is tried, nothing closes, the form keeps what was typed, the status line\
 says `[SAYS Close $EP]` and the Command window the whole sentence, once ({how the case ended;\
 {tabs beside the first; the second tab is in front; the form's title; the typed note is in\
 it; the status line; the Command window; questions tried; raised}; -; the files are as they\
 were})" \
    $r [list left [list 1 1 $EP 1 [SAYS Close $EP] [list [SAYW Close $EP {press Ctrl-w again}]] {} {}] {} 1]
  ## the cure, followed in the state the refusal left: Cancel in the form, then Ctrl-w again
  set A_cure {
    t_btn .dialog Cancel ; catch {update}
    set ::t_ciw {} ; set ::t_asked {} ; set ::t_answer no
    t_ctrlw
    list [winfo exists .dialog] $::t_asked [xschem get ntabs] [llength $::t_ciw]
  }
  set r [t_case B {xschem select instance xb1} t_q $E_inst t_ctrlw $A_cure]
  check "C2-2265 the line's cure, followed: Cancel in the form, Ctrl-w again: the question is\
 asked as ever (`$headB`), and answered No the tab closes ({how the case ended; {a form is up;\
 questions asked; tabs beside the first; lines in the Command window}; the files are as they\
 were})" \
    [list [lindex $r 0] [lindex $r 2] [lindex $r 3]] [list left [list 0 [list $headB] 0 0] 1]
  proc t_noform {edited door answer} {
    global FA FB md5
    t_clean
    xschem load $FA ; catch {update}
    if {$edited eq {A}} { xschem wire 500 500 600 500 }
    xschem new_schematic create {} $FB ; catch {update}
    set ::cv [xschem get current_win_path]
    if {$edited eq {B}} { xschem wire 500 500 600 500 }
    catch {xschem statusmsg -hold {the line of the row}}
    set ::t_ciw {} ; set ::t_asked {} ; set ::t_answer $answer
    set raised {}
    if {[catch {uplevel #0 $door} e]} { set raised "RAISED:$e" }
    catch {update}
    set r [list [xschem get ntabs] [xschem get statusmsg] $::t_ciw $::t_asked $raised]
    t_clean
    return $r
  }
  check "K1-2265 no form up, the second tab edited, Ctrl-w: the question is asked as ever, and\
 answered Cancel nothing closes and nothing is said ({tabs beside the first; the status line;\
 the Command window; questions asked; raised})" \
    [t_noform B t_ctrlw {}] [list 1 $row {} [list $headB] {}]
  set r [t_case none {xschem select instance xb1} t_q $E_inst t_ctrlw]
  set fC3 $::t_flim
  check "C3-2265 the second tab is NOT edited, the form of xb1 is up with a note typed\
 and not applied, Ctrl-w with the keyboard on the sheet: nothing closes and no question is\
 tried, the form keeps the note, and one line names the form and its cure: `[SAYT Close $EP]`\
 in the status line and in the form's own line, the whole sentence once in the Command window\
 ({how the case ended; {tabs beside the first; the second tab is in front; the form's title;\
 the typed note is in it; the status line; the Command window; questions tried; raised}; -;\
 the files}; the form's own line)" \
    [list $r $fC3] [list [list left [list 1 1 $EP 1 [SAYT Close $EP] [list [SAYTW Close $EP {press Ctrl-w again}]] {} {}] {} 1] [SAYT Close $EP]]
  set r [t_case none {xschem select instance xb1} t_q {} t_ctrlw]
  check "C5-2265 the second tab is NOT edited, the form of xb1 is up with NOTHING typed, Ctrl-w:\
 as before, the tab closes with no question and no line of this issue is said ({how the case\
 ended; tabs beside the first; this issue's lines; questions tried})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [llength [lsearch -all -glob [lindex [lindex $r 1] 5] {Close: nothing was closed*}]] [lindex [lindex $r 1] 6]] \
    [list left 0 0 {}]

  ## the form belongs to the FIRST tab; a second tab is made while it is up, edited, and closed by the key
  proc t_other_tab {{wire 1} {door t_ctrlw}} {
    global FA FB md5 E_inst
    t_clean
    xschem load $FA ; catch {update}
    xschem unselect_all ; xschem select instance xa1
    set ::cv .drw
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_more {}
    set ::t_edit {t_type .dialog NOTE_A NOTE_TYPED}
    set ::t_door "xschem new_schematic create {} \$::FB ; catch {update} ; set ::cv \[xschem get current_win_path\] ; [expr {$wire ? {xschem wire 500 500 600 500 ; } : {}}]$door"
    set ::t_after {} ; set ::t_answer {}
    after 30 t_poll
    catch {t_q}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    set r [list $::t_done $::t_rec [expr {[list [t_rd $FA] [t_rd $FB]] eq $md5}]]
    t_clean
    return $r
  }
  check "C4-2265 the form of xa1 is up in the FIRST tab with a note typed; a second tab is made,\
 edited, and Ctrl-w is pressed in it: the same line, in the window in front; nothing closes\
 and the form keeps what was typed ({how the case ended; {tabs beside the first; the second\
 tab is in front; the form's title; the typed note is in it; the status line; the Command\
 window; questions tried; raised}; the files are as they were})" \
    [t_other_tab] [list left [list 1 1 $EP 1 [SAYS Close $EP] [list [SAYW Close $EP {press Ctrl-w again}]] {} {}] 1]
  set r [t_other_tab 0]
  check "C6-2265 the form of xa1 is up in the FIRST tab with a note typed; a second tab is made,\
 NOT edited, and Ctrl-w is pressed in it: as before that tab closes with no question (what was\
 typed is of another tab and is not lost), and no line of this issue is said ({how the case\
 ended; tabs beside the first; the form's title; the typed note is in it; this issue's lines;\
 questions tried})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 2] [lindex [lindex $r 1] 3] [llength [lsearch -all -glob [lindex [lindex $r 1] 5] {Close: nothing was closed*}]] [lindex [lindex $r 1] 6]] \
    [list left 0 $EP 1 0 {}]

  ## ── Q: File > `Quit Xschem` AND Ctrl-q ────────────────────────────────────────────────
  set quitline [list 1 1 $EP 1 [SAYS Quit $EP] [list [SAYW Quit $EP {quit again}]] {} {}]
  set r [t_case B {xschem select instance xb1} t_q $E_inst {menu_pick File {Quit Xschem}}]
  set fQ1 $::t_flim
  check "Q1-2265 the second tab is edited, the form of xb1 is up with a note typed, File > Quit\
 Xschem: no question is tried, nothing closes, xschem lives, the form keeps what was typed,\
 the status line says `[SAYS Quit $EP]` and the Command window the whole sentence, once" \
    $r [list left $quitline {} 1]
  set r [t_case B {xschem select instance xb1} t_q $E_inst t_ctrlq]
  check "Q2-2265 the same by Ctrl-q" \
    $r [list left $quitline {} 1]
  set r [t_case A {xschem select instance xb1} t_q $E_inst {menu_pick File {Quit Xschem}}]
  check "Q3-2265 the unsaved edit is in the OTHER tab (the first), the form of xb1 is up in the\
 second, File > Quit Xschem: the same line, and the second tab stays in front" \
    $r [list left $quitline {} 1]
  set r [t_case B {xschem select text 0} t_q $E_text {menu_pick File {Quit Xschem}}]
  set fQ4 $::t_flim
  check "Q4-2265 the form `Enter text` of a text waits in the edited tab, File > Quit Xschem: the\
 line names that form ({how the case ended; {tabs; the second tab is in front; the form's\
 title; the typed text is in it; the status line; the Command window; questions tried;\
 raised}; -; the files})" \
    $r [list left [list 1 1 {Enter text} 1 [SAYS Quit {Enter text}] [list [SAYW Quit {Enter text} {quit again}]] {} {}] {} 1]
  set A_cureq {
    t_btn .dialog Cancel ; catch {update}
    set ::t_ciw {} ; set ::t_asked {} ; set ::t_answer {}
    menu_pick File {Quit Xschem} ; catch {update}
    list [winfo exists .dialog] $::t_asked [xschem get ntabs] [llength $::t_ciw]
  }
  set r [t_case B {xschem select instance xb1} t_q $E_inst {menu_pick File {Quit Xschem}} $A_cureq]
  check "Q5-2265 the line's cure, followed: Cancel in the form, File > Quit Xschem again: the\
 question is asked as ever, and answered Cancel nothing closes ({how the case ended; {a form\
 is up; questions asked; tabs beside the first; lines in the Command window}; the files})" \
    [list [lindex $r 0] [lindex $r 2] [lindex $r 3]] [list left [list 0 [list $headB] 1 0] 1]

  ## ── K: WHAT THE DOORS DID BEFORE, THEY DO ─────────────────────────────────────────────
  check "K2-2265 no form up, the second tab edited, File > Quit Xschem: the question is asked as\
 ever, and answered Cancel nothing closes and nothing is said" \
    [t_noform B {menu_pick File {Quit Xschem}} {}] [list 1 $row {} [list $headB] {}]
  set r [t_case B {xschem select instance xb1} t_q $E_inst {quit_xschem {} close}]
  check "K3-2265 (the issue's open point 1) the main window's close button where it ends xschem\
 (`quit_xschem {} close`) with the form up and the tab edited says the Quit's line with its own\
 cure (`close the window again`): no question is tried, nothing closes, the form keeps the\
 note" \
    $r [list left [list 1 1 $EP 1 [SAYS Quit $EP] [list [SAYW Quit $EP {close the window again}]] {} {}] {} 1]

  ## ── P: THE READ-ONLY VIEWER IN THE QUESTION'S PLACE ─────────────────────────
  set RO {Properties (read-only)}
  set r [t_case A {xschem set readonly 1 ; xschem select instance xb1} t_q {} {menu_pick File {Quit Xschem}}]
  set fP1 $::t_flim
  check "P1-2265 the unsaved edit is in the first tab; the second tab's sheet is\
 read-only and q on its block gives the viewer `$RO`; File > Quit Xschem: the line names the\
 viewer, in the status line, in the Command window and in the viewer's own line; nothing\
 closes ({how the case ended; {tabs beside the first; the second tab is in front; the form's\
 title}; {the status line; the Command window; questions tried; raised}; the viewer's line})" \
    [list [lindex $r 0] [lrange [lindex $r 1] 0 2] [lrange [lindex $r 1] 4 7] $fP1] \
    [list left [list 1 1 $RO] [list [SAYS Quit $RO] [list [SAYW Quit $RO {quit again}]] {} {}] [SAYS Quit $RO]]
  set r [t_case B {xschem set readonly 1 ; xschem select instance xb1} t_q {} t_ctrlw]
  check "P2-2265 the second tab is edited and then made read-only, the viewer `$RO` is\
 up, Ctrl-w: the line names the viewer and nothing closes" \
    [list [lindex $r 0] [lrange [lindex $r 1] 0 2] [lrange [lindex $r 1] 4 7]] \
    [list left [list 1 1 $RO] [list [SAYS Close $RO] [list [SAYW Close $RO {press Ctrl-w again}]] {} {}]]

  ## ── O: THE OTHER DOORS THAT MUST ASK ────────────────────────────────────────
  set saveq {save file?}
  set oline [list 1 1 $EP 1 [SAYA $EP] [list [SAYAW $saveq $EP]] [list $saveq] {}]
  set r [t_case B {xschem select instance xb1} t_q $E_inst {set ::t_pick [menu_pick File Open]}]
  set fO1 $::t_flim
  check "O1-2265 the second tab is edited, the form of xb1 is up with a note typed, File >\
 Open: its question `$saveq` cannot come: one line says so and names the form, in the status\
 line, in the Command window and in the form's own line; nothing is opened, nothing closes\
 ({the entry was found; how the case ended; the state; -; the files}; the form's own line)" \
    [list $::t_pick $r $fO1] [list picked [list left $oline {} 1] [SAYA $EP]]
  set r [t_case B {xschem select instance xb1} t_q $E_inst {set ::t_pick [menu_pick File {Clear Schematic}]}]
  check "O2-2265 the same at File > Clear Schematic: the sheet is not cleared" \
    [list $::t_pick $r] [list picked [list left $oline {} 1]]

  ## the way up from an edited block: the block of xb1 is entered, a wire is drawn in it, the
  ## form of its device l1 is up with a note typed; then the way up (`xschem go_back`)
  set r [t_case none {xschem select instance xb1 ; xschem descend ; catch {update} ; xschem wire 700 700 800 700 ; xschem unselect_all ; xschem select instance l1} \
    t_q {t_type .dialog NOTE_L NOTE_TYPED} {xschem go_back ; catch {update}} {xschem get currsch}]
  set q3 [lindex [lindex $r 1] 6]
  check "O3-2265 the same at the way up from an edited block (the block of xb1 entered,\
 a wire drawn in it, the form of its device up with a note typed): the question cannot come,\
 the line says so, and the window stays one level down ({how the case ended; one question was\
 tried; {tabs beside the first; the second tab is in front; the form's title; the typed note\
 is in it; the status line}; the Command window is told the one sentence, with the question's\
 own first line; raised; the level afterwards; the files})" \
    [list [lindex $r 0] [llength $q3] [lrange [lindex $r 1] 0 4] [expr {[lindex [lindex $r 1] 5] eq [list [SAYAW [lindex $q3 0] $EP]]}] [lindex [lindex $r 1] 7] [lindex $r 2] [lindex $r 3]] \
    [list left 1 [list 1 1 $EP 1 [SAYA $EP]] 1 {} 1 1]

  ## the main window's close button where it closes the TAB in front (another tab is open):
  ## since issue 2341 it is under this issue's rule, as the key is (the row held it "as it
  ## was: the question is tried and cannot come, nothing is said" until then)
  set r [t_case B {xschem select instance xb1} t_q $E_inst main_window_close]
  check "K4-2265 the main window's close button where it closes the tab in front (`main_window_close`,\
 issue 2050's road) with the form up and the tab edited says the close's line with the\
 button's own cure (issue 2341): no question is tried, nothing closes ({how the case ended;\
 tabs beside the first; the form's title; the typed note is in it; the status line; the\
 Command window; questions tried})" \
    [list [lindex $r 0] {*}[lrange [lindex $r 1] 0 0] {*}[lrange [lindex $r 1] 2 6]] \
    [list left 1 $EP 1 [SAYS Close $EP] [list [SAYW Close $EP {close the window again}]] {}]

  ## the status line's copy comes down with the form: Cancel in the form after
  ## the refused Ctrl-w
  set r [t_case B {xschem select instance xb1} t_q $E_inst t_ctrlw \
    {t_btn .dialog Cancel ; catch {update} ; list [winfo exists .dialog] [expr {[xschem get statusmsg] eq [SAYS Close {Edit Properties}]}]}]
  check "C7-2265 after the refused Ctrl-w the form is left by Cancel: the status line no\
 longer reads the line ({how the case ended; the line was in the status line; {a form is up;\
 the status line still reads the line}})" \
    [list [lindex $r 0] [expr {[lindex [lindex $r 1] 4] eq [SAYS Close $EP]}] [lindex $r 2]] [list left 1 {0 0}]

  ## ── E: THE FORM OF A PIN PLACED ON THE SHEET, `Edit Pin` ────
  ## The second sheet is a COPY of fb.sch with one pin added to the copy's file; `q` on the
  ## pin gives schpin::edit_form, whose title is `Edit Pin`. It does not wait.
  set PF {Edit Pin}
  set FP [t_wr [file join $scratch fp.sch] "[t_rd $FB]C {devices/ipin.sym} -300 300 0 0 {name=p1 lab=PIN_B}\n"]
  set E_pin {t_type .dialog PIN_B PIN_TYPED}
  set FB0 $FB ; set md50 $md5
  set FB $FP ; set md5 [list [t_rd $FA] [t_rd $FP]]
  set r [t_case B {xschem select instance p1} t_q $E_pin t_ctrlw]
  check "E1-2265 the second tab is edited, q on its pin p1 gives the form `$PF`, a name\
 is typed, Ctrl-w: no question is tried, nothing closes, the form keeps the name, and the line\
 names that form, in the status line and once in the Command window ({how the case ended;\
 {tabs beside the first; the second tab is in front; the form's title; the typed name is in\
 it; the status line; the Command window; questions tried; raised}; -; the files})" \
    $r [list left [list 1 1 $PF 1 [SAYS Close $PF] [list [SAYW Close $PF {press Ctrl-w again}]] {} {}] {} 1]
  set r [t_case B {xschem select instance p1} t_q $E_pin {menu_pick File {Quit Xschem}}]
  check "E2-2265 the same at File > Quit Xschem: the Quit's line names `$PF`, nothing\
 closes" \
    $r [list left [list 1 1 $PF 1 [SAYS Quit $PF] [list [SAYW Quit $PF {quit again}]] {} {}] {} 1]
  set r [t_case none {xschem select instance p1} t_q $E_pin t_ctrlw]
  check "E3-2265 (the sibling of row C3) the second tab is NOT edited, the form `$PF` of its\
 pin is up with a name typed and not applied, Ctrl-w: the sheet does not close under the form\
 and the name is kept; one line names the form and its cure" \
    $r [list left [list 1 1 $PF 1 [SAYT Close $PF] [list [SAYTW Close $PF {press Ctrl-w again}]] {} {}] {} 1]
  set r [t_case none {xschem select instance p1} t_q {} t_ctrlw]
  check "E4-2265 the form `$PF` is up with NOTHING typed on a sheet that is not edited, Ctrl-w: as\
 before, the tab closes with no question and no line of this issue ({how the case ended; tabs\
 beside the first; this issue's lines; questions tried})" \
    [list [lindex $r 0] [lindex [lindex $r 1] 0] [llength [lsearch -all -glob [lindex [lindex $r 1] 5] {Close: nothing was closed*}]] [lindex [lindex $r 1] 6]] \
    [list left 0 0 {}]
  set FB $FB0 ; set md5 $md50

  ## ── G: THE LINE GOES WHEN ITS DOOR GOES THROUGH ─────────────
  ## Ctrl-w refused for a typed note (row C3's state); the note is taken back in the field;
  ## Ctrl-w again closes the sheet under the form, as it does with nothing typed
  set r [t_case none {xschem select instance xb1} t_q $E_inst t_ctrlw \
    {t_type .dialog NOTE_TYPED NOTE_B ; catch {update} ; t_ctrlw
     list [xschem get ntabs] [winfo exists .dialog] [t_formline] [expr {[xschem get statusmsg] eq [SAYT Close {Edit Properties}]}]}]
  check "G1-2265 Ctrl-w refused for a typed note, the note taken back in the field,\
 Ctrl-w again: the tab closes under the form, and the line `nothing was closed` stands no\
 longer in the form's own line nor in the status line ({how the case ended; the line was in\
 the status line after the refusal; {tabs beside the first; the form is up; the form's own\
 line; the status line still reads the line}})" \
    [list [lindex $r 0] [expr {[lindex [lindex $r 1] 4] eq [SAYT Close $EP]}] [lindex $r 2]] [list left 1 [list 0 1 {} 0]]

  ## K11, once more, with the keyboard on the SHEET: the window of the sheet has the keyboard
  ## when the key comes (row C6 leaves it where the form put it)
  set ::t_kb {}
  set r [t_other_tab 0 {catch {focus -force .drw} ; catch {update} ; set ::t_kb [test_keyboard_where .drw] ; t_ctrlw}]
  check "C8-2265 (card K11) row C6 with the keyboard on the sheet: the form of xa1 is up in the FIRST\
 tab with a note typed; a second tab is made, NOT edited, the sheet's window is given the\
 keyboard and Ctrl-w is pressed: that tab closes with no question, the form keeps the note,\
 no line of this issue ({the window that had the keyboard; how the case ended; tabs beside the\
 first; the form's title; the typed note is in it; this issue's lines; questions tried})" \
    [list $::t_kb [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 2] [lindex [lindex $r 1] 3] [llength [lsearch -all -glob [lindex [lindex $r 1] 5] {Close: nothing was closed*}]] [lindex [lindex $r 1] 6]] \
    [list .drw left 0 $EP 1 0 {}]

  ## ── V: WHERE THE EYE IS ─────────────────────────────────────────────────────
  check "V1-2265 while the instance's form is up each sentence also stands in the form's\
 own line, drawn, inside the form and on the screen (after Ctrl-w of row C1; after File > Quit\
 Xschem of row Q1); the form `Enter text` has no line of its own (row Q4: the status line and\
 the Command window carry it)" \
    [list $fC1 $fQ1 $fQ4] [list [SAYS Close $EP] [SAYS Quit $EP] {}]

  ## ── T: THE SECOND DOOR TYPED WHILE THE LINE'S DOOR IS REFUSED ────────────────────────────
  catch {ciw_create} ; catch {update}
  if {![winfo exists .ciw.c.e]} {
    puts "skip: T1-2265 the Command window could not be opened"
  } else {
    proc t_typed {line} { .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $line ; catch {ciw_exec} ; catch {update} }
    set r [t_case B {xschem select instance xb1} t_q $E_inst {t_ctrlw ; t_typed quit_xschem}]
    check "T1-2265 the form of xb1 is up, the tab edited: Ctrl-w is refused with its line, then\
 `quit_xschem` is entered in the Command window: refused with the Quit's line; nothing closes\
 and no question is tried ({how the case ended; tabs beside the first; the form's title; the\
 typed note is in it; the status line; the two sentences are in the Command window, in order;\
 questions tried})" \
      [list [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 2] [lindex [lindex $r 1] 3] [lindex [lindex $r 1] 4] \
        [expr {[lsearch -exact [lindex [lindex $r 1] 5] [SAYW Close $EP {press Ctrl-w again}]] >= 0
          && [lsearch -exact [lindex [lindex $r 1] 5] [SAYW Quit $EP {quit again}]] > [lsearch -exact [lindex [lindex $r 1] 5] [SAYW Close $EP {press Ctrl-w again}]]}] \
        [lindex [lindex $r 1] 6]] \
      [list left 1 $EP 1 [SAYS Quit $EP] 1 {}]
  }

  ## ── L: THE SESSION LOG (with --logdir) ──────────────────────────────────────────────────
  set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
  if {$LOGF eq {} || ![file exists $LOGF]} {
    puts "skip: L1-2265 the session log is off on this arm (run with --logdir)"
  } else {
    catch {xschem log_action {# s2265 mark}}
    set n0 [file size $LOGF]
    set r [t_case B {xschem select instance xb1} t_q $E_inst {menu_pick File {Quit Xschem}}]
    set fd [open $LOGF r] ; seek $fd $n0 ; set added [split [read $fd] \n] ; close $fd
    set live 0 ; set comment 0
    foreach l $added {
      if {[string trim $l] eq {quit_xschem}} { incr live }
      if {[string trim $l] eq {# declined: quit_xschem}} { incr comment }
    }
    check "L1-2265 File > Quit Xschem refused with the line leaves no live `quit_xschem` in the\
 session log and one comment `# declined: quit_xschem`, which a replay skips ({how the case\
 ended; live lines; comments})" \
      [list [lindex $r 0] $live $comment] [list left 0 1]
    if {![winfo exists .ciw.c.e]} {
      puts "skip: L2-2265 the Command window could not be opened"
    } else {
      catch {xschem log_action {# s2265 mark 2}}
      set n0 [file size $LOGF]
      set r [t_case B {xschem select instance xb1} t_q $E_inst {t_typed close_schematic_window}]
      set fd [open $LOGF r] ; seek $fd $n0 ; set added [split [read $fd] \n] ; close $fd
      set live 0 ; set comment 0
      foreach l $added {
        if {[string trim $l] eq {close_schematic_window}} { incr live }
        if {[string trim $l] eq {# declined: close_schematic_window}} { incr comment }
      }
      check "L2-2265 `close_schematic_window` entered in the Command window and refused with the\
 line leaves no live line of it in the session log and one comment `# declined:\
 close_schematic_window` ({how the case ended; tabs beside the first; the status line; live\
 lines; comments})" \
        [list [lindex $r 0] [lindex [lindex $r 1] 0] [lindex [lindex $r 1] 4] $live $comment] [list left 1 [SAYS Close $EP] 0 1]
    }
  }

  ## ── W: SEPARATE WINDOWS INSTEAD OF TABS ─────────────────────────────────────────────
  ## the case of row C4 with the tabs off: the form is the first window's, a second window is
  ## made while it is up, edited, and Ctrl-w is pressed in it
  t_clean
  set ::tabbed_interface 0 ; setup_tabbed_interface ; update
  set rw [t_other_tab]
  set winw [expr {$::cv ne {.drw} && ![string match {.tabs*} $::cv]}]
  set rw2 [t_other_tab 1 {menu_pick File {Quit Xschem}}]
  t_clean
  set ::tabbed_interface 1 ; setup_tabbed_interface ; update
  check "W1-2265 separate windows instead of tabs: the form of xa1 is up in the first window with\
 a note typed; a second window is made, edited, and Ctrl-w is pressed in it: the same line, in\
 that window; nothing closes and the form keeps what was typed ({the second sheet was a window\
 of its own; how the case ended; {windows beside the first; the second window is in front; the\
 form's title; the typed note is in it; the status line; the Command window; questions tried;\
 raised}; the files are as they were})" \
    [list $winw {*}$rw] [list 1 left [list 1 1 $EP 1 [SAYS Close $EP] [list [SAYW Close $EP {press Ctrl-w again}]] {} {}] 1]
  check "W2-2265 separate windows, the same state, File > Quit Xschem picked in the FIRST window's\
 menu: the Quit's line in that window, nothing closes, no question is tried ({how the case\
 ended; {windows beside the first; the second window is in front (the menu's window is); the form's title; the typed note is in it; the status line; the Command\
 window; questions tried; raised}; the files})" \
    $rw2 [list left [list 1 0 $EP 1 [SAYS Quit $EP] [list [SAYW Quit $EP {quit again}]] {} {}] 1]

  ## ── Q6, Q7: NOTHING UNSAVED AND A FORM THAT HOLDS A CHANGE, AT THE DOORS THAT END XSCHEM ──
  ##. The code before ended xschem here with no word. For these rows the two
  ## commands of the Quit's last step are held back and counted, so that a red row is a row
  ## and not the suite's end.
  set ::t_exits {}
  rename ::xschem ::t_real_xschem
  proc ::xschem {args} {
    if {[lindex $args 0] eq {exit} || [lrange $args 0 1] eq {new_schematic destroy_all}} { lappend ::t_exits [lrange $args 0 1] ; return 1 }
    return [uplevel 1 [list ::t_real_xschem {*}$args]]
  }
  set r6 [t_case none {xschem select instance xb1} t_q $E_inst {menu_pick File {Quit Xschem}}]
  set e6 $::t_exits ; set f6 $::t_flim ; set ::t_exits {}
  set r7 [t_case none {xschem select instance xb1} t_q $E_inst {quit_xschem {} close}]
  set e7 $::t_exits ; set ::t_exits {}
  set FB $FP ; set md5 [list [t_rd $FA] [t_rd $FP]]
  set r8 [t_case none {xschem select instance p1} t_q $E_pin {menu_pick File {Quit Xschem}}]
  set e8 $::t_exits ; set ::t_exits {}
  set FB $FB0 ; set md5 $md50
  rename ::xschem {} ; rename ::t_real_xschem ::xschem
  check "Q6-2265 no sheet has an unsaved edit, the form of xb1 is up with a note typed and\
 not applied, File > Quit Xschem: xschem does not end and nothing closes; one line names the\
 form and its cure, in the status line, once in the Command window and in the form's own\
 line; the form keeps the note ({steps of the end that were taken; the case; the form's own\
 line})" \
    [list $e6 $r6 $f6] [list {} [list left [list 1 1 $EP 1 [SAYT Quit $EP] [list [SAYTW Quit $EP {quit again}]] {} {}] {} 1] [SAYT Quit $EP]]
  check "Q7-2265 the same at the main window's close button where it ends xschem\
 (`quit_xschem {} close`): the cure reads `close the window again`" \
    [list $e7 $r7] [list {} [list left [list 1 1 $EP 1 [SAYT Quit $EP] [list [SAYTW Quit $EP {close the window again}]] {} {}] {} 1]]
  check "E5-2265 (the sibling of row Q6) no sheet has an unsaved edit, the form `$PF` of the\
 pin is up with a name typed and not applied, File > Quit Xschem: xschem does not end, the\
 name is kept, the Quit's line names the form and its cure ({steps of the end that were taken;\
 the case})" \
    [list $e8 $r8] [list {} [list left [list 1 1 $PF 1 [SAYT Quit $PF] [list [SAYTW Quit $PF {quit again}]] {} {}] {} 1]]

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
