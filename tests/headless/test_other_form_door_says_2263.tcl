## test_other_form_door_says_2263.tcl -- issue 2263: with the instance's form `Edit Properties`
## up, the door into the properties of a text, a wire or a shape says its line.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_other_form_door_says_2263
##
## WHAT THE USER MET (issue 2166, Open 1). The form `Edit Properties` of a device is up; it
## floats. A text, a wire or a rectangle is selected and `q` is pressed, or Properties >
## `Edit`: nothing comes and nothing is said in the windows. The form of that object is the
## same window as the one that is up, so it could not be made; the terminal got a raw line.
##
## THE CHOICE (the card's recommendation, taken under the user's words of 10 December 2026):
## "Say the same line there": the line of issue 2166, `Close the form that is open first`,
## in the status line and in the Command window. The door then asks for no form at all.
##
## Rows D drive the door for a text, a wire, a rectangle and the sheet's own property (nothing
## selected) with the instance's form up (D7 with another tab in front; D8 a line, an arc
## and a polygon); rows K the instance's own door (the form follows its
## device: as it was) and the doors with no form up; row U one key further on; row L the
## session log's line (with --logdir). Every form is answered from the event loop; every
## wait is a poll with a bound.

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
set scratch [test_scratch otherform2263]
set ::autosave_backup 0
set no_recent_files 1
set GUI [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
set SAY {Close the form that is open first}

proc t_wr {path text} {
  set f [::open $path w] ; puts -nonewline $f $text ; ::close $f
  return $path
}
## a key, as the canvas's binding hands it to the engine, the pointer at 300 300
proc t_key {keysym state} { catch {xschem callback .drw 2 300 300 $keysym 0 0 $state} }

if {[catch {

set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {GLOBAL_A}\nF {}\nE {}"
set LIB [file join $scratch lib]
file mkdir $LIB
t_wr [file join $LIB sub.sym] "v {xschem version=3.4.8RC file_version=1.3}\nG {}
K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1 note=N\"}
V {}\nS {}\nF {}\nE {}\nB 5 -10 -10 10 10 {name=A dir=in}\n"
t_wr [file join $LIB sub.sch] "$head\nN 0 0 100 0 {lab=A}\n"
set FA [t_wr [file join $scratch fa.sch] "$head\nN -200 100 -100 100 {lab=WIRE_A}\nT {ALPHA} -200 -100 0 0 0.4 0.4 {}\nT {BETA} 200 -100 0 0 0.3 0.3 {}\nB 4 300 100 400 200 {note=RECT_A}\nL 4 -300 200 -200 200 {note=LINE_A}\nA 4 -300 300 20 0 360 {note=ARC_A}\nP 4 3 100 300 150 350 100 350 {note=POLY_A}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=x1 note=NOTE_A}\nC {[file join $LIB sub.sym]} 300 0 0 0 {name=x2 note=NOTE_A2}\n"]

if {!$GUI} {
  ## without a display no form comes up: the doors answer nothing and raise nothing, as before
  xschem load $FA
  xschem select text 0
  set r {}
  foreach d {{xschem edit_prop} {form_up_say edit 1}} {
    lappend r [list [catch {uplevel #0 $d} e] $e]
  }
  check "N2263-0 without a display the door for a text opens nothing and raises nothing, the\
 door's question answers 0, and the text is as it was ({{raised; answered} of the door; of\
 its question}; the text)" \
    [list $r [xschem getprop text 0 txt_ptr]] \
    [list {{0 {}} {0 0}} ALPHA]
  foreach b {D1 D2 D3 D4 D5 D6 D7 D8 V1 K1 K2 K3 U1 L1} {
    puts "skip: $b-2263 the door of another object while the instance's form is up (no display: no form comes up)"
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
      }
    }
    return $n
  }
  proc t_fields {top} {
    set r {}
    foreach w [t_desc $top] {
      set c [winfo class $w]
      if {$c eq {Entry} || $c eq {TEntry} || $c eq {TCombobox}} {
        if {![catch {$w get} v] && $v ne {}} { lappend r $v }
      } elseif {$c eq {Text}} {
        if {![catch {$w get 1.0 {end - 1 chars}} v] && $v ne {}} { lappend r $v }
      }
    }
    return $r
  }
  proc t_menu {menu label} {
    set m .menubar.$menu
    if {![winfo exists $m]} { error "no menu $m" }
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
      if {![catch {$m entrycget $i -label} l] && $l eq $label} {
        if {[$m entrycget $i -state] eq {disabled}} { error "entry $label is disabled" }
        $m invoke $i ; return 1
      }
    }
    error "no entry $menu > $label"
  }
  proc t_tops {} {
    set r {}
    foreach c [winfo children .] {
      if {[winfo exists $c] && [winfo toplevel $c] eq $c && [winfo class $c] ne {Menu} && [winfo ismapped $c]} {
        lappend r $c
      }
    }
    return $r
  }
  ## {the two texts; the wire's note; the rectangle's note; the notes of x1 and x2; the
  ## sheet's own property; the edited mark}
  proc t_sheet {} {
    set r {}
    set nt [xschem get texts]
    for {set i 0} {$i < $nt} {incr i} { lappend r [xschem getprop text $i txt_ptr] }
    return [list $r [xschem getprop wire 0 note] [xschem getprop rect 4 0 note] [xschem getprop instance x1 note] \
      [xschem getprop instance x2 note] [string trim [xschem get schprop]] [xschem get modified]]
  }
  proc t_clean {} {
    catch {destroy .dialog} ; catch {slickprop::cancel}
    foreach c [winfo children .] { if {[string match {.view*} $c]} { catch {destroy $c} } }
    catch {xschem set semaphore 0} ; catch {xschem abort_operation}
    ## every tab but the first is closed (row D7 makes one)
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
  ## the forms the door asks the windows for: {times asked; times the asking failed}
  set ::t_forms {0 0}
  foreach p {enter_text text_line} {
    rename ::$p ::t_real_$p
    proc ::$p {args} [string map [list @P@ $p] {
      lset ::t_forms 0 [expr {[lindex $::t_forms 0] + 1}]
      set rc [catch {uplevel 1 [list ::t_real_@P@ {*}$args]} r opts]
      if {$rc == 1} { lset ::t_forms 1 [expr {[lindex $::t_forms 1] + 1}] }
      return -options $opts $r
    }]
  }
  ## the Command window's lines that are the item's line (the window itself may be closed)
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$line eq $::SAY} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }

  ## While the form `.dialog` is up: `edit` types into it, its fields are noted, the status
  ## line is given a line of the row's own, `door` is pressed, the fields are noted again
  ## with the status line and the windows that came, `after` is run (one key further on), and
  ## the form is left by `how` (a button's text). The record's place is taken when the poll
  ## starts.
  ## the form's own line as the eye has it (ruling R1): its text when the line is drawn, lies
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
  set ::t_flim {}
  proc t_poll {} {
    if {$::t_done ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog] && [llength [t_fields .dialog]] > 0} {
      set ::t_done BUSY
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      set ::t_title [wm title .dialog]
      catch {uplevel #0 $::t_edit}
      set r0 [t_fields .dialog]
      set tops0 [t_tops]
      catch {xschem statusmsg -hold {the line of the row}}
      set ::t_forms {0 0} ; set ::t_ciw {}
      set raised {}
      if {$::t_door ne {}} { if {[catch {uplevel #0 $::t_door} e]} { set raised "RAISED:$e" } }
      catch {update}
      if {![winfo exists .dialog]} { set ::t_rec [list $r0 FORM-GONE] ; set ::t_done FORM-GONE ; return }
      set r1 [t_fields .dialog]
      set came {}
      foreach w [t_tops] { if {[lsearch -exact $tops0 $w] < 0} { lappend came [wm title $w] ; catch {destroy $w} } }
      set ::t_rec [list [expr {$r0 eq $r1}] [xschem get statusmsg] $::t_ciw $::t_forms $came $raised [wm title .dialog]]
      set ::t_flim [t_formline]
      set ::t_more {}
      if {$::t_after ne {}} { catch {uplevel #0 $::t_after} ::t_more }
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE-AFTER ; return }
      if {[t_btn .dialog [list $::t_how]]} { set ::t_done left } else { set ::t_done "NO-BUTTON:$::t_how" ; catch {destroy .dialog} }
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 t_poll } else { set ::t_done NO-FORM }
  }
  ## One case on the sheet `fa.sch`: `sel` selects, the key `q` asks for the form. Answers
  ## {how the form was left; the form's title; the typed note is in the form; {the fields are
  ## as they were after the door; the status line; the line in the Command window; {forms
  ## asked for; failed}; windows that came; raised; the form's title after the door}; what
  ## `after` answered; the sheet afterwards}.
  proc t_case {sel edit door how {after {}}} {
    global FA
    t_clean
    xschem load $FA ; catch {update}
    xschem unselect_all
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_title {} ; set ::t_more {}
    set ::t_edit $edit ; set ::t_door $door ; set ::t_how $how ; set ::t_after $after
    after 30 t_poll
    catch {t_key 113 0}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    ## the sheet is read in the first tab, whatever tab the door left in front
    catch {xschem new_schematic switch .drw} ; catch {update}
    set r [list $::t_done $::t_title $::t_rec $::t_more [t_sheet]]
    t_clean
    return $r
  }
  set E_inst  {t_type .dialog NOTE_A NOTE_TYPED}
  set texts0  {ALPHA BETA}
  ## the sheet after OK wrote the typed note into x1, and nothing else
  set sheetOK [list $texts0 {} RECT_A NOTE_TYPED NOTE_A2 GLOBAL_A 1]
  set sheet0  [list $texts0 {} RECT_A NOTE_A NOTE_A2 GLOBAL_A 0]
  ## what the door leaves: the fields as they were, the line in the status line and once in the
  ## Command window, no form asked for, no window, nothing raised, the instance's form still up
  set said    [list 1 $SAY [list $SAY] {0 0} {} {} {Edit Properties}]
  set silent  [list 1 {the line of the row} {} {0 0} {} {} {Edit Properties}]

  ## ── D: THE INSTANCE'S FORM IS UP, AND THE DOOR IS PRESSED FOR ANOTHER KIND OF OBJECT ─────
  check "D1-2263 the form of the block x1 is up (q) with a note typed, the text ALPHA is selected\
 and q is pressed: no form of the text is asked for, the line `$SAY` is in the status line and\
 once in the Command window, the typed note stays, and OK writes it into x1 ({how the form was\
 left; its title; {the fields as before the door; the status line; the Command window; {forms\
 asked for; failed}; windows that came; raised; the form's title}; -; the sheet})" \
    [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select text 0 ; t_key 113 0} OK] \
    [list left {Edit Properties} $said {} $sheetOK]
  check "D2-2263 the same by Properties > Edit" \
    [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select text 0 ; t_menu prop Edit} OK] \
    [list left {Edit Properties} $said {} $sheetOK]
  check "D3-2263 the same for the wire, by q" \
    [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select wire 0 ; t_key 113 0} OK] \
    [list left {Edit Properties} $said {} $sheetOK]
  check "D4-2263 the same for the rectangle, by Properties > Edit" \
    [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select rect 4 0 ; t_menu prop Edit} OK] \
    [list left {Edit Properties} $said {} $sheetOK]
  check "D5-2263 the same with nothing selected (the sheet's own property), by q" \
    [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; t_key 113 0} OK] \
    [list left {Edit Properties} $said {} $sheetOK]
  check "D6-2263 the text and the wire selected together (no device among them), by q; Cancel\
 in the form leaves the sheet as it was" \
    [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select text 0 ; xschem select wire 0 ; t_key 113 0} Cancel] \
    [list left {Edit Properties} $said {} $sheet0]

  ## another tab in front: the ` + ` of the tab row makes one while the form is up; q there,
  ## with nothing selected, is the door of that sheet's own property
  set ::t_front {}
  set r [t_case {xschem select instance x1} $E_inst {.tabs.add invoke ; update ; set ::t_front [xschem get current_win_path] ; catch {xschem callback $::t_front 2 300 300 113 0 0 0}} Cancel]
  check "D7-2263 the form of x1 is up with a note typed, the ` + ` of the tab row brings a new tab\
 in front and q is pressed there: no form is asked for, the line is said in the window in\
 front and once in the Command window, and the form keeps what was typed ({a new tab was in\
 front; how the form was left; {the fields as before the door; the status line; the Command\
 window; {forms asked for; failed}; windows that came; raised; the form's title}})" \
    [list [expr {$::t_front ne {} && $::t_front ne {.drw}}] [lindex $r 0] [lindex $r 2]] \
    [list 1 left $said]

  ## the other shapes: a line, an arc and a polygon, each selected alone (the count of what
  ## is selected is read at the door, so that a selection that did not take is not read as
  ## the sheet's own property)
  set r8 {}
  foreach o {{line 4 0} {arc 4 0} {poly 4 0}} {
    set ::t_ns {}
    set r [t_case {xschem select instance x1} $E_inst "xschem unselect_all ; xschem select $o ; set ::t_ns \[xschem get lastsel\] ; t_key 113 0" Cancel]
    lappend r8 [list $::t_ns [lindex $r 0] [lindex $r 2] [lindex $r 4]]
  }
  check "D8-2263 the same for a line, an arc and a polygon, each selected alone, by q; Cancel in\
 the form leaves the sheet as it was ({selected at the door; how the form was left; {the\
 fields as before the door; the status line; the Command window; {forms asked for; failed};\
 windows that came; raised; the form's title}; the sheet} of each)" \
    $r8 [list [list 1 left $said $sheet0] [list 1 left $said $sheet0] [list 1 left $said $sheet0]]

  ## where the eye is (ruling R1): the status line can be under the screen's edge and the
  ## Command window under the main window; the form that is up is in view
  set r [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select text 0 ; t_key 113 0} Cancel]
  set fv1 $::t_flim
  set r2 [t_case {xschem select instance x1} $E_inst {t_key 113 0} Cancel]
  check "V1-2263 (ruling R1) the form of x1 is up and q is pressed for the text ALPHA: the line also\
 stands in the form's own line, drawn, inside the form and on the screen; q pressed on x1\
 itself (the form's own door) writes nothing there ({how the form was left; the form's own\
 line} of each)" \
    [list [list [lindex $r 0] $fv1] [list [lindex $r2 0] $::t_flim]] [list [list left $SAY] [list left {}]]

  ## ── K: WHAT THE DOOR DID BEFORE, IT DOES ──────────────────────────────────────────────
  check "K1-2263 the form of x1 is up with a note typed and q is pressed once more on x1 itself:\
 as before, nothing is said, the typed note stays, and OK writes it" \
    [t_case {xschem select instance x1} $E_inst {t_key 113 0} OK] \
    [list left {Edit Properties} $silent {} $sheetOK]
  check "K2-2263 the same with the text AND the device x1 selected: the door is the device's\
 (the form follows it), nothing is said" \
    [t_case {xschem select instance x1} $E_inst {xschem select text 0 ; t_key 113 0} OK] \
    [list left {Edit Properties} $silent {} $sheetOK]
  proc t_noform {sel} {
    global FA
    t_clean
    xschem load $FA ; catch {update}
    xschem unselect_all
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_title {} ; set ::t_more {}
    set ::t_edit {} ; set ::t_door {} ; set ::t_how Cancel ; set ::t_after {}
    after 30 t_poll
    catch {t_key 113 0}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    set r [list $::t_done $::t_title [lindex $::t_rec 1]]
    t_clean
    return $r
  }
  set kw [t_noform {xschem select wire 0}]
  check "K3-2263 no form up: q on the text opens `Enter text`, q on the wire its own form, and\
 nothing is said ({how the form was left; its title; the status line} of the text; {how; the\
 status line} of the wire)" \
    [list [t_noform {xschem select text 0}] [list [lindex $kw 0] [lindex $kw 2]]] \
    [list [list left {Enter text} {the line of the row}] [list left {the line of the row}]]

  ## ── U: ONE KEY FURTHER ON ─────────────────────────────────────────────────────────────
  ## after the door was refused for the text ALPHA: the Delete key takes ALPHA and nothing
  ## else (the selection is the text the door was pressed for), `u` brings it back, and the
  ## form's OK then writes the typed note into x1
  set A_more {
    set r {}
    t_key 65535 0 ; catch {update}
    set nt [xschem get texts] ; set l {}
    for {set i 0} {$i < $nt} {incr i} { lappend l [xschem getprop text $i txt_ptr] }
    lappend r $l [xschem getprop instance x1 note]
    t_key 117 0 ; catch {update}
    set nt [xschem get texts] ; set l {}
    for {set i 0} {$i < $nt} {incr i} { lappend l [xschem getprop text $i txt_ptr] }
    lappend r [lsort $l]
    set r
  }
  set r [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select text 0 ; t_key 113 0} OK $A_more]
  check "U1-2263 after the refused door for ALPHA: the Delete key takes ALPHA alone, `u` brings\
 it back, and the form's OK writes the typed note into x1 ({how the form was left; {the texts\
 after Delete; the note of x1 on the sheet then; the texts after u}; the note of x1 after OK;\
 of x2})" \
    [list [lindex $r 0] [lindex $r 3] [lindex [lindex $r 4] 3] [lindex [lindex $r 4] 4]] \
    [list left [list BETA NOTE_A {ALPHA BETA}] NOTE_TYPED NOTE_A2]

  ## ── L: THE SESSION LOG (with --logdir): the menu's refused press is a comment ─────────────
  set LOGF {} ; catch {set LOGF [xschem get actionlog_filename]}
  if {$LOGF eq {} || ![file exists $LOGF]} {
    puts "skip: L1-2263 the session log is off on this arm (run with --logdir)"
  } else {
    catch {xschem log_action {# s2263 mark}}
    set n0 [file size $LOGF]
    set r [t_case {xschem select instance x1} $E_inst {xschem unselect_all ; xschem select text 0 ; t_menu prop Edit} Cancel]
    set fd [open $LOGF r] ; seek $fd $n0 ; set added [split [read $fd] \n] ; close $fd
    set live 0 ; set comment 0
    foreach l $added {
      if {[string match {xschem edit_prop*} [string trim $l]]} { incr live }
      if {[string trim $l] eq {# declined: xschem edit_prop}} { incr comment }
    }
    check "L1-2263 Properties > Edit refused for the text with the instance's form up leaves no\
 live `xschem edit_prop` line in the session log and one comment `# declined: xschem\
 edit_prop`, which a replay skips ({how the form was left; live lines; comments})" \
      [list [lindex $r 0] $live $comment] [list left 0 1]
  }

  foreach p {enter_text text_line} { rename ::$p {} ; rename ::t_real_$p ::$p }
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
