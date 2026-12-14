## test_second_door_form_up_2166.tcl -- issue 2166: a second door into the properties does
## nothing while a form is up.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_second_door_form_up_2166
##
## WHAT THE USER MET (the look of the eleventh round, finding F4). With the form `Enter text`
## of a text up and a size typed in it, the menu's Properties > `Edit` and View
## (Ctrl+Shift+Q, Properties > `View`) put the size field back to the stored size, `Edit`
## also the ticks: `OK` then wrote the typed text at the old size.
##
## WHY. Both doors run edit_property() again; on its way to a second form it writes the
## variables the form that is up is bound to. The key `q` was refused before it got there.
##
## THE USER'S CHOICE (10 December 2026, the recommendation taken): "A second door does
## nothing while a form is up, and one line in the status line says `Close the form that is
## open first`".
##
## WHICH FORM STOPS WHICH DOOR. The text's form stops every second door: it is the one form
## a second door did harm to. With any other form of that window up (a wire's, a shape's,
## the sheet's own property, `Edit Pin`, `Search`) Properties > `Edit`, which did nothing and
## said nothing, is answered by the line; the view doors open `View data` beside the form as
## they did. The line goes to the Command window too: the status line of a window taller
## than the screen is under the screen's edge.
##
## Rows T drive the text's form (T8 with another tab in front, T9 with the mark of the
## instance's floating form left set), rows C the line in the Command window, rows W, R and
## G the forms of a wire, a rectangle and the sheet's own property, rows E the form `Edit
## Pin`, rows SR the form `Search`, rows I the instance's form (it floats and follows the
## selection: left as it was; row I4, the door of a text under it, says the line since issue
## 2263), rows N the doors with no form up (they open what they
## opened). Every form is answered from the event loop, as a hand does; every wait is a
## poll with a bound.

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
set scratch [test_scratch seconddoor2166]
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
set FA [t_wr [file join $scratch fa.sch] "$head\nN -200 100 -100 100 {lab=WIRE_A}\nT {ALPHA} -200 -100 0 0 0.4 0.4 {}\nT {BETA} 200 -100 0 0 0.3 0.3 {}\nB 4 300 100 400 200 {note=RECT_A}\nC {[file join $LIB sub.sym]} 0 0 0 0 {name=x1 note=NOTE_A}\nC {[file join $LIB sub.sym]} 300 0 0 0 {name=x2 note=NOTE_A2}\nC {devices/ipin.sym} -300 300 0 0 {name=p1 lab=PIN_A}\n"]

if {!$GUI} {
  ## without a display edit_property() opens no form at all: the doors answer nothing, as before
  xschem load $FA
  xschem select text 0
  set r {}
  foreach d {{xschem edit_prop} {xschem view_prop}} {
    lappend r [list [catch {uplevel #0 $d} e] $e]
  }
  check "N2166-0 without a display the two doors open nothing and raise nothing, and the text\
 is as it was ({{raised; answered} of Edit; of View}; the text; its size)" \
    [list $r [xschem getprop text 0 txt_ptr] [xschem getprop text 0 size]] \
    [list {{0 {}} {0 {}}} ALPHA 0.4]
  foreach b {T1 T2 T3 T4 T5 T6 T7 T8 T9 W0 W1 W2 R0 R1 G1 G2 G3 I1 I2 I3 I4 E1 E2 SR1 SR2 SR3 C1 C2 C3 N1 N2 N3 P1} {
    puts "skip: $b-2166 a second door while a form is up (no display: no form comes up)"
  }
} else {
  proc t_desc {w} { set r [list $w] ; foreach c [winfo children $w] { set r [concat $r [t_desc $c]] } ; return $r }
  ## a button of the form, by its text
  proc t_btn {top labels} {
    foreach w [t_desc $top] {
      if {[catch {$w cget -text} t] || [lsearch -exact {Button TButton} [winfo class $w]] < 0} continue
      if {[lsearch -exact $labels $t] >= 0} { $w invoke ; return 1 }
    }
    return 0
  }
  ## the user types in the form: what reads `old` in an entry or a text field reads `new`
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
  ## what the fields of the form read: every entry and text field that holds something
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
  ## the text's form: the text, the size field, the tick `Bold`
  proc t_textform {} {
    if {![winfo exists .dialog.f2.txt]} { return NO-TEXT-FORM }
    return [list [.dialog.f2.txt get 1.0 {end - 1 chars}] [.dialog.edit.sz.he get] $::slicktext::chk(weight)]
  }
  ## an entry of the menu bar, pressed as the menu presses it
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
  ## the windows of the session that are on the screen, the editor's own aside
  proc t_tops {} {
    set r {}
    foreach c [winfo children .] {
      if {[winfo exists $c] && [winfo toplevel $c] eq $c && [winfo class $c] ne {Menu} && [winfo ismapped $c]} {
        lappend r $c
      }
    }
    return $r
  }
  proc t_sheet {} {
    set r {}
    foreach i {0 1} { lappend r [list [xschem getprop text $i txt_ptr] [lindex [xschem getprop text $i size] 0] [xschem getprop text $i weight]] }
    lappend r [xschem getprop wire 0 note] [xschem getprop rect 4 0 note] [xschem getprop instance x1 note] \
      [xschem getprop instance x2 note] [string trim [xschem get schprop]] [xschem get modified]
    return $r
  }
  proc t_clean {} {
    catch {destroy .dialog} ; catch {slickprop::cancel}
    foreach c [winfo children .] { if {[string match {.view*} $c]} { catch {destroy $c} } }
    catch {xschem set semaphore 0} ; catch {xschem abort_operation}
    ## every tab but the first is closed (row T8 makes one)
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
  ## the editor that `Edit with editor` starts, stood in for: it counts and changes nothing
  set ::t_editor 0
  rename ::edit_vi_prop ::t_edit_vi_real
  proc ::edit_vi_prop {txtlabel} { incr ::t_editor ; set ::tctx::rcode {} ; return }
  rename ::edit_vi_netlist_prop ::t_edit_vin_real
  proc ::edit_vi_netlist_prop {txtlabel} { incr ::t_editor ; set ::tctx::rcode {} ; return }
  ## the Command window's lines that are the item's line (the window itself may be closed)
  set ::t_ciw {}
  rename ::ciw_echo ::t_ciw_real
  proc ::ciw_echo {line {tag {}}} {
    if {$line eq $::SAY} { lappend ::t_ciw $line }
    ::t_ciw_real $line $tag
    return
  }

  ## While the form `.dialog` is up: `edit` types into it, `read` is noted, the status line is
  ## given a line of the row's own, `door` is pressed, `read` is noted again with the status
  ## line and the windows that came, and the form is left by `how` (a button's text). The
  ## record's place is taken when the poll starts.
  proc t_poll {} {
    if {$::t_done ne {}} { return }
    if {[winfo exists .dialog] && [winfo viewable .dialog] && [llength [t_fields .dialog]] + [winfo exists .dialog.buttons.ok] + [winfo exists .dialog.but.cancel] > 0} {
      set ::t_done BUSY
      catch {update}
      if {![winfo exists .dialog]} { set ::t_done FORM-GONE ; return }
      set ::t_title [wm title .dialog]
      catch {uplevel #0 $::t_edit}
      set r0 [uplevel #0 $::t_read]
      set tops0 [t_tops]
      catch {xschem statusmsg -hold {the line of the row}}
      set raised {}
      if {$::t_door ne {}} { if {[catch {uplevel #0 $::t_door} e]} { set raised "RAISED:$e" } }
      catch {update}
      if {![winfo exists .dialog]} { set ::t_rec [list $r0 FORM-GONE] ; set ::t_done FORM-GONE ; return }
      set r1 [uplevel #0 $::t_read]
      set came {}
      foreach w [t_tops] { if {[lsearch -exact $tops0 $w] < 0} { lappend came [wm title $w] ; catch {destroy $w} } }
      set ::t_rec [list $r0 $r1 [xschem get statusmsg] $came $raised]
      if {[t_btn .dialog [list $::t_how]]} { set ::t_done left } else { set ::t_done "NO-BUTTON:$::t_how" ; catch {destroy .dialog} }
      return
    }
    if {[clock milliseconds] - $::t_t0 < 20000} { after 30 t_poll } else { set ::t_done NO-FORM }
  }
  ## One case on the sheet `fa.sch`: `sel` selects, `opener` asks for the form. Answers {how
  ## the form was left; the form's title; the fields after typing; the fields after the door;
  ## the status line after the door; the windows that came with the door (their titles); what
  ## the door raised; times the editor was started; the sheet afterwards}.
  proc t_case {sel opener edit read door how} {
    global FA
    t_clean
    xschem load $FA ; catch {update}
    xschem unselect_all
    uplevel #0 $sel
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_title {}
    set ::t_edit $edit ; set ::t_read $read ; set ::t_door $door ; set ::t_how $how
    set ::t_editor 0 ; set ::t_ciw {}
    after 30 t_poll
    catch {uplevel #0 $opener}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    catch {update}
    ## the sheet is read in the first tab, whatever tab the door left in front
    catch {xschem new_schematic switch .drw} ; catch {update}
    set r [list $::t_done $::t_title {*}$::t_rec $::t_editor [t_sheet]]
    t_clean
    return $r
  }
  set Q        {t_key 113 0}
  set D_edit   {t_menu prop Edit}
  set D_viewk  {t_key 81 5}
  set D_view   {t_menu prop View}
  set D_editor {t_menu prop {Edit with editor}}
  set E_text   {.dialog.f2.txt delete 1.0 end ; .dialog.f2.txt insert 1.0 {ALPHA typed}
                .dialog.edit.sz.he delete 0 end ; .dialog.edit.sz.he insert 0 0.7
                .dialog.edit.appear.r2.bold invoke}
  set typed   {{ALPHA typed} 0.7 1}
  set sheet0  [list {ALPHA 0.4 {}} {BETA 0.3 {}} {} RECT_A NOTE_A NOTE_A2 GLOBAL_A 0]
  set sheetT  [list {{ALPHA typed} 0.7 bold} {BETA 0.3 {}} {} RECT_A NOTE_A NOTE_A2 GLOBAL_A 1]

  ## ── N: NO FORM IS UP: THE DOORS OPEN WHAT THEY OPENED ─────────────────────────────────
  check "N1-2166 no form up, a text selected, Properties > Edit: the form `Enter text` comes,\
 and Cancel leaves the sheet as it was ({how the form was left; its title; the fields; the\
 fields; the status line; windows that came; raised; editor starts; the sheet})" \
    [t_case {xschem select text 0} $D_edit {} {t_textform} {} Cancel] \
    [list left {Enter text} {ALPHA 0.4 0} {ALPHA 0.4 0} {the line of the row} {} {} 0 $sheet0]
  proc t_view_case {door} {
    global FA
    t_clean
    xschem load $FA ; catch {update}
    xschem unselect_all ; xschem select text 0
    set tops0 [t_tops]
    catch {xschem statusmsg -hold {the line of the row}}
    set raised [catch {uplevel #0 $door} e]
    catch {update}
    set came {}
    foreach w [t_tops] { if {[lsearch -exact $tops0 $w] < 0} { lappend came [wm title $w] ; catch {destroy $w} } }
    return [list $raised $came [winfo exists .dialog] [xschem get statusmsg]]
  }
  check "N2-2166 no form up, a text selected, Ctrl+Shift+Q: the window `View data` comes and\
 nothing is said ({raised; windows that came; a form is up; the status line})" \
    [t_view_case $D_viewk] [list 0 {{View data}} 0 {the line of the row}]
  check "N3-2166 the same by Properties > View" \
    [t_view_case $D_view] [list 0 {{View data}} 0 {the line of the row}]

  ## ── T: THE TEXT'S FORM IS UP, SOMETHING TYPED, A SECOND DOOR ──────────────────────────
  check "T1-2166 the form of the text ALPHA is up (q), `ALPHA typed`, size 0.7 and Bold typed,\
 then Properties > Edit: the fields stay as typed, the status line says `$SAY`, nothing\
 else comes up, and OK writes the text, the size and the tick ({how the form was left; its\
 title; the fields typed; the fields after the door; the status line; windows that came;\
 raised; editor starts; the sheet})" \
    [t_case {xschem select text 0} $Q $E_text {t_textform} $D_edit OK] \
    [list left {Enter text} $typed $typed $SAY {} {} 0 $sheetT]
  check "T2-2166 the same with Ctrl+Shift+Q (View) on the sheet: no window `View data` comes" \
    [t_case {xschem select text 0} $Q $E_text {t_textform} $D_viewk OK] \
    [list left {Enter text} $typed $typed $SAY {} {} 0 $sheetT]
  check "T3-2166 the same with Properties > View" \
    [t_case {xschem select text 0} $Q $E_text {t_textform} $D_view OK] \
    [list left {Enter text} $typed $typed $SAY {} {} 0 $sheetT]
  check "T4-2166 the same with Properties > Edit with editor: no editor is started" \
    [t_case {xschem select text 0} $Q $E_text {t_textform} $D_editor OK] \
    [list left {Enter text} $typed $typed $SAY {} {} 0 $sheetT]
  check "T5-2166 the key q once more on the sheet: refused before it gets to the door, as\
 before: nothing is said and the fields stay" \
    [t_case {xschem select text 0} $Q $E_text {t_textform} $Q OK] \
    [list left {Enter text} $typed $typed {the line of the row} {} {} 0 $sheetT]
  check "T6-2166 the form opened from the menu (Properties > Edit), then Properties > Edit\
 once more: the same" \
    [t_case {xschem select text 0} $D_edit $E_text {t_textform} $D_edit OK] \
    [list left {Enter text} $typed $typed $SAY {} {} 0 $sheetT]
  ## another tab in front: the ` + ` of the tab row makes one while the form waits (issue 2078)
  set D_plus_edit {.tabs.add invoke ; update ; set ::t_front [xschem get current_win_path] ; t_menu prop Edit}
  set ::t_front {}
  set r [t_case {xschem select text 0} $Q $E_text {t_textform} $D_plus_edit Cancel]
  check "T8-2166 the same form, then the ` + ` of the tab row (a new tab comes in front) and\
 Properties > Edit there: the fields stay as typed and the line is said in the window in\
 front; Cancel leaves the sheet as it was ({a new tab was in front; how the form was left;\
 the fields typed; the fields after the door; the status line; windows that came; raised;\
 editor starts; the sheet})" \
    [list [expr {$::t_front ne {} && $::t_front ne {.drw}}] [lindex $r 0] {*}[lrange $r 2 end]] \
    [list 1 left $typed $typed $SAY {} {} 0 $sheet0]
  ## the mark of the floating form left set by a window taken away from outside
  proc t_stale_case {} {
    global Q E_text D_edit
    set ::slickprop_form_open 1
    set r [t_case {xschem select text 0 ; set ::slickprop_form_open 1} $Q $E_text {t_textform} $D_edit OK]
    set ::slickprop_form_open 0
    return $r
  }
  check "T9-2166 the same as T1 with the mark of the instance's floating form left set (its\
 window was taken away by something else): the door is stopped all the same" \
    [t_stale_case] [list left {Enter text} $typed $typed $SAY {} {} 0 $sheetT]
  ## the cure the line names, followed: the form is closed (Cancel), and the door opens it
  proc t_cure_case {} {
    global D_edit E_text Q
    set a [t_case {xschem select text 0} $Q $E_text {t_textform} $D_edit Cancel]
    ## the state the refusal left: the same sheet, the text still selected
    set ::t_done {} ; set ::t_t0 [clock milliseconds] ; set ::t_rec {} ; set ::t_title {}
    set ::t_edit {} ; set ::t_read {t_textform} ; set ::t_door {} ; set ::t_how Cancel
    xschem unselect_all ; xschem select text 0
    after 30 t_poll
    catch {uplevel #0 $D_edit}
    set t0 [clock milliseconds]
    while {$::t_done in {{} BUSY} && [clock milliseconds] - $t0 < 21000} { catch {update} ; after 20 }
    return [list [lindex $a 0] [lindex $a 4] [lindex $a end] $::t_done $::t_title [lindex $::t_rec 0]]
  }
  check "T7-2166 the line's cure, followed: Cancel in the form that is up (the sheet is as it\
 was), then Properties > Edit: the form comes with the stored text and size ({how the first\
 form was left; the status line at the door; the sheet; how the second form was left; its\
 title; its fields})" \
    [t_cure_case] [list left $SAY $sheet0 left {Enter text} {ALPHA 0.4 0}]

  ## ── W, R, G: THE FORMS OF A WIRE, A RECTANGLE AND THE SHEET'S OWN PROPERTY ─────────────
  proc t_typed_in {r old new} {
    ## {the typed word is in the fields after typing; and after the door; the old one is not}
    lassign $r how title f0 f1
    return [list [expr {[lsearch -glob $f0 *$new*] >= 0}] [expr {[lsearch -glob $f1 *$new*] >= 0}] \
              [expr {[lsearch -glob $f1 *$old*] < 0}]]
  }
  proc t_rest {r} { return [list [lindex $r 0] [lrange $r 4 7]] }
  ## the wire's form shows the label read-only: a hand types into `Other properties`
  set E_wire {.dialog.other.e delete 0 end ; .dialog.other.e insert 0 {note=WIRE_TYPED}}
  set r [t_case {xschem select wire 0} $Q $E_wire {t_fields .dialog} {} OK]
  check "W0-2166 the form of a wire (q), a note typed into `Other properties`, no second door,\
 OK: the note is written (the row beside W1 and W2: {typed is in the form; and at OK; 1};\
 {how the form was left; {the status line; windows that came; raised; editor starts}}; the\
 wire's note)" \
    [list [t_typed_in $r @none@ WIRE_TYPED] [t_rest $r] [lindex $r end 2]] \
    [list {1 1 1} [list left [list {the line of the row} {} {} 0]] WIRE_TYPED]
  set r [t_case {xschem select wire 0} $Q $E_wire {t_fields .dialog} $D_edit OK]
  check "W1-2166 the form of a wire is up (q), a note typed into `Other properties`, then\
 Properties > Edit: the typed note stays in the form, the line is said, nothing comes up, and\
 OK writes it ({typed is in the form; and after the door; 1}; {how the form was left; {the\
 status line; windows that came; raised; editor starts}}; the wire's note)" \
    [list [t_typed_in $r @none@ WIRE_TYPED] [t_rest $r] [lindex $r end 2]] \
    [list {1 1 1} [list left [list $SAY {} {} 0]] WIRE_TYPED]
  set r [t_case {xschem select wire 0} $Q $E_wire {t_fields .dialog} $D_viewk OK]
  check "W2-2166 the same with Ctrl+Shift+Q (View): as before the round, nothing comes and\
 nothing is said (a view door is stopped under the text's form only)" \
    [list [t_typed_in $r @none@ WIRE_TYPED] [t_rest $r] [lindex $r end 2]] \
    [list {1 1 1} [list left [list {the line of the row} {} {} 0]] WIRE_TYPED]
  set r [t_case {xschem select rect 4 0} $Q {t_type .dialog RECT_A RECT_TYPED} {t_fields .dialog} {} OK]
  check "R0-2166 the form of a rectangle (q), its note typed anew, no second door, OK: the note\
 is written (the row beside R1)" \
    [list [t_typed_in $r RECT_A RECT_TYPED] [t_rest $r] [lindex $r end 3]] \
    [list {1 1 1} [list left [list {the line of the row} {} {} 0]] RECT_TYPED]
  set r [t_case {xschem select rect 4 0} $Q {t_type .dialog RECT_A RECT_TYPED} {t_fields .dialog} $D_edit OK]
  check "R1-2166 the form of a rectangle is up (q), its note typed anew, then Properties >\
 Edit: the same ({typed is in the form; and after the door; the old note is not}; {how the\
 form was left; {the status line; windows that came; raised; editor starts}}; the note)" \
    [list [t_typed_in $r RECT_A RECT_TYPED] [t_rest $r] [lindex $r end 3]] \
    [list {1 1 1} [list left [list $SAY {} {} 0]] RECT_TYPED]
  set r [t_case {xschem unselect_all} $Q {t_type .dialog GLOBAL_A GLOBAL_TYPED} {t_fields .dialog} $D_edit OK]
  check "G1-2166 the form of the sheet's own property is up (q with nothing selected), typed\
 anew, then Properties > Edit: the same ({typed is in the form; and after the door; the old\
 text is not}; {how the form was left; {the status line; windows that came; raised; editor\
 starts}}; the sheet's property)" \
    [list [t_typed_in $r GLOBAL_A GLOBAL_TYPED] [t_rest $r] [lindex $r end 6]] \
    [list {1 1 1} [list left [list $SAY {} {} 0]] GLOBAL_TYPED]
  set r [t_case {xschem unselect_all} $Q {t_type .dialog GLOBAL_A GLOBAL_TYPED} {t_fields .dialog} $D_viewk OK]
  check "G2-2166 the same with Ctrl+Shift+Q (View): as before the round, the window `View\
 data` comes beside the form, nothing is said, the typed text stays and OK writes it" \
    [list [t_typed_in $r GLOBAL_A GLOBAL_TYPED] [t_rest $r] [lindex $r end 6]] \
    [list {1 1 1} [list left [list {the line of the row} {{View data}} {} 0]] GLOBAL_TYPED]
  set r [t_case {xschem unselect_all} $Q {t_type .dialog GLOBAL_A GLOBAL_TYPED} {t_fields .dialog} $D_view OK]
  check "G3-2166 the same with Properties > View" \
    [list [t_typed_in $r GLOBAL_A GLOBAL_TYPED] [t_rest $r] [lindex $r end 6]] \
    [list {1 1 1} [list left [list {the line of the row} {{View data}} {} 0]] GLOBAL_TYPED]

  ## ── I: THE INSTANCE'S FORM DOES NOT WAIT, AND ITS DOORS ARE AS THEY WERE ───────────────
  set r [t_case {xschem select instance x1} $Q {t_type .dialog NOTE_A NOTE_TYPED} {t_fields .dialog} $D_edit OK]
  check "I1-2166 the form of the block x1 is up (q; it does not wait), its note typed anew,\
 then Properties > Edit: as before, the typed note stays, nothing is said, and OK writes it\
 ({typed is in the form; and after the door; the old note is not}; {how the form was left;\
 {the status line; windows that came; raised; editor starts}}; the note of x1; of x2)" \
    [list [t_typed_in $r NOTE_A NOTE_TYPED] [t_rest $r] [lindex $r end 4] [lindex $r end 5]] \
    [list {1 1 1} [list left [list {the line of the row} {} {} 0]] NOTE_TYPED NOTE_A2]
  set r [t_case {xschem select instance x1} $Q {t_type .dialog NOTE_A NOTE_TYPED} {t_fields .dialog} $D_viewk OK]
  check "I2-2166 the same with Ctrl+Shift+Q (View): as before, the window `View data` comes\
 beside the form" \
    [list [t_typed_in $r NOTE_A NOTE_TYPED] [t_rest $r] [lindex $r end 4] [lindex $r end 5]] \
    [list {1 1 1} [list left [list {the line of the row} {{View data}} {} 0]] NOTE_TYPED NOTE_A2]
  set r [t_case {xschem select instance x1} $Q {t_type .dialog NOTE_A NOTE_TYPED} {t_fields .dialog} $Q OK]
  check "I3-2166 the same with the key q once more" \
    [list [t_typed_in $r NOTE_A NOTE_TYPED] [t_rest $r] [lindex $r end 4] [lindex $r end 5]] \
    [list {1 1 1} [list left [list {the line of the row} {} {} 0]] NOTE_TYPED NOTE_A2]

  set D_text_edit {xschem unselect_all ; xschem select text 0 ; t_menu prop Edit}
  set r [t_case {xschem select instance x1} $Q {t_type .dialog NOTE_A NOTE_TYPED} {t_fields .dialog} $D_text_edit OK]
  ## (issue 2263: this door said nothing; the form of the text is the window the instance's
  ## form holds and could not come. Now the line says why; the rest of the row is as it was.
  ## The door's own suite is test_other_form_door_says_2263.)
  check "I4-2166 the form of x1 is up with the typed note, a text is selected by a command and\
 Properties > Edit is pressed for it: no form of the text comes and the line says why (issue\
 2263), the typed note stays, and OK writes it into x1 ({typed is in the form; and after the\
 door; the old note is not}; {how the form was left; {the status line; windows that came;\
 raised; editor starts}}; the note of x1; the text; the line in the Command window)" \
    [list [t_typed_in $r NOTE_A NOTE_TYPED] [t_rest $r] [lindex $r end 4] [lindex $r end 0] $::t_ciw] \
    [list {1 1 1} [list left [list $SAY {} {} 0]] NOTE_TYPED {ALPHA 0.4 {}} [list $SAY]]

  ## ── E: THE FORM `Edit Pin` OF A PIN PLACED ON THE SHEET: IT DOES NOT WAIT, AND IT DOES NOT ──
  ## FOLLOW THE SELECTION EITHER: NO OTHER FORM COULD COME WHILE IT WAS UP, AND NOW THE LINE SAYS IT
  proc t_pin {} { return [xschem getprop instance p1 lab] }
  set E_pin {.dialog.f.en delete 0 end ; .dialog.f.en insert 0 PIN_TYPED}
  set r [t_case {xschem select instance p1} $Q $E_pin {t_fields .dialog} $D_text_edit OK]
  check "E1-2166 the form `Edit Pin` of the pin p1 is up (q), its name typed anew, a text is\
 selected by a command and Properties > Edit is pressed for it: no form of the text comes,\
 the line is said, the typed name stays, and OK writes it ({typed is in the form; and after\
 the door; the old name is not}; {how the form was left; its title; {the status line; windows\
 that came; raised; editor starts}}; the text)" \
    [list [t_typed_in $r PIN_A PIN_TYPED] [list [lindex $r 0] [lindex $r 1] [lrange $r 4 7]] [lindex $r end 0]] \
    [list {1 1 1} [list left {Edit Pin} [list $SAY {} {} 0]] {ALPHA 0.4 {}}]
  set r [t_case {xschem select instance p1} $Q $E_pin {t_fields .dialog} $D_viewk OK]
  check "E2-2166 the same with Ctrl+Shift+Q (View) on the pin itself: as before the round,\
 the window `View data` comes beside the form and nothing is said" \
    [list [t_typed_in $r PIN_A PIN_TYPED] [list [lindex $r 0] [lindex $r 1] [lrange $r 4 7]] [lindex $r end 0]] \
    [list {1 1 1} [list left {Edit Pin} [list {the line of the row} {{View data}} {} 0]] {ALPHA 0.4 {}}]

  ## ── S: THE FORM `Search` (Tools > Search): NO PROPERTY FORM, THE SAME WINDOW ──────────────
  set r [t_case {xschem select instance x1} {property_search} {} {t_fields .dialog} $D_view Cancel]
  check "SR1-2166 the form `Search` is up, the block x1 selected, Properties > View: as before\
 the round, the window `View data` comes beside the form and nothing is said ({how the form\
 was left; its title; {the status line; windows that came; raised; editor starts}}; the line\
 in the Command window)" \
    [list [lindex $r 0] [lindex $r 1] [lrange $r 4 7] $::t_ciw] \
    [list left {Search} [list {the line of the row} {{View data}} {} 0] {}]
  set r [t_case {xschem select instance x1} {property_search} {} {t_fields .dialog} $D_viewk Cancel]
  check "SR2-2166 the same with Ctrl+Shift+Q" \
    [list [lindex $r 0] [lindex $r 1] [lrange $r 4 7] $::t_ciw] \
    [list left {Search} [list {the line of the row} {{View data}} {} 0] {}]
  set r [t_case {xschem select instance x1} {property_search} {} {t_fields .dialog} $D_edit Cancel]
  check "SR3-2166 the same with Properties > Edit: nothing comes (as before the round), and the\
 line says why, in the status line and in the Command window" \
    [list [lindex $r 0] [lindex $r 1] [lrange $r 4 7] $::t_ciw] \
    [list left {Search} [list $SAY {} {} 0] [list $SAY]]

  ## ── C: THE LINE IS SAID IN THE COMMAND WINDOW TOO (THE STATUS LINE CAN BE UNDER THE SCREEN'S EDGE) ──
  set r [t_case {xschem select text 0} $Q $E_text {t_textform} $D_edit OK]
  check "C1-2166 the text's form, Properties > Edit: the line is given to the Command window\
 once ({how the form was left; the line in the Command window})" \
    [list [lindex $r 0] $::t_ciw] [list left [list $SAY]]
  set r [t_case {xschem select text 0} $Q $E_text {t_textform} $D_view OK]
  check "C2-2166 the same with Properties > View: once, and no window `View data` comes over the\
 text's form ({how the form was left; windows that came; the line in the Command window})" \
    [list [lindex $r 0] [lindex $r 5] $::t_ciw] [list left {} [list $SAY]]
  set r [t_case {xschem select text 0} $Q $E_text {t_textform} $Q OK]
  check "C3-2166 the key q, which is refused before the door: nothing is given to the Command\
 window" \
    [list [lindex $r 0] $::t_ciw] [list left {}]

  ## ── P: THE LINE IS WHOLE IN THE STATUS LINE AT THE EDITOR'S OWN WIDTH ───────────────────
  set sw .statusbar.1
  check "P1-2166 the line fits the status line of the editor's window, measured in pixels with\
 the line's own font ({the status line is there; the line is narrower than it})" \
    [list [winfo exists $sw] [expr {[winfo exists $sw] && [font measure [$sw cget -font] $SAY] < [winfo width $sw]}]] \
    [list 1 1]

  rename ::edit_vi_prop {} ; rename ::t_edit_vi_real ::edit_vi_prop
  rename ::edit_vi_netlist_prop {} ; rename ::t_edit_vin_real ::edit_vi_netlist_prop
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
