# test_tall_question_box_scrolls_2269.tcl -- issue 2269: a question box whose text is taller
# than the screen shows the text in a field that scrolls, and its buttons stay in view.
#
# The boxes of alert_ and of ask_save show their text in a label and the window follows the
# label: with more lines than the screen is high the buttons, at the box's foot, were under
# the screen's lower edge. Now such a box is as tall as the screen allows and its text
# scrolls (box_text_lines, box_text_scrolls; alert_, ask_save). A box that fits is as it was.
#
#   P1   box_text_lines, the arithmetic (both arms)
#   A-<room>  a Yes/No question of alert_ with a long text, in a room of 1024x600, 1366x768
#        and 1920x1080: the field, the box inside the room, both buttons whole and on top,
#        the wheel, Page Down, the scrollbar to the text's end, the floor; Return is Yes
#   E-<room>  the same question, the keyboard in its text field, Escape is No
#   S-<room>  the box `Ask Save` with a long text: the same, three buttons, its floor as
#        built; Escape is Cancel
#   S2   that box dragged short: its buttons stay whole, the field gets shorter
#   F1 F2 F3  boxes that fit are as they were (controls); an alert with OK alone and a long text
#   G-<room>  the four ordinary boxes asked with the pointer by the room's lower right corner:
#        each takes the same road to the screen, to the pixel, as with the scrolling rule
#        taken out (placed before it is shown; where it ends)
#   H-<room>  a tall question and a tall `Ask Save` by the lower right corner, a tall question
#        by the upper left one: on the screen once, at the size they end with; buttons whole
#   U1   the tall question: Down and Up with the keyboard in its text field move the text one
#        line; Down with the keyboard on the scrollbar moves it ONE line
# A room smaller than the screen of the run is made by standing in for the product's one proc
# of the room (screen_room) for the row's length; a room larger than the screen is a `skip:`
# (run the suite with AUDIT_SCREEN=<size>x24 for the real one). With T_2269_SHOTS=<folder> a
# picture of the screen is taken at each box whose room is the real screen.
source [file join [file dirname [info script]] scratch.tcl]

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
set ::autosave_backup 0
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

# ---- P1: the arithmetic (both arms) ---------------------------------------------------
set p1 {}
foreach {boxh drawn top roomh most rest line} {
  300 22 0 600 522 60 15
  578 22 0 600 522 60 15
  579 22 0 600 522 60 15
  2000 0 30 768 682 60 15
  2000 22 0 600 30 60 15
  2000 22 0 600 522 60 0
} { if {[catch {box_text_lines $boxh $drawn $top $roomh $most $rest $line} r]} { set r "RAISED:[string range $r 0 60]" } ; lappend p1 $r }
check "P1 box_text_lines: a box that fits the room with what is drawn round it gets 0 (it is left as it is), one pixel more and it gets the lines that fit between what the box holds beside its text and the tallest it may be, never less than three (a box of 300 in a room of 600; of 578, with 22 drawn round it; of 579; of 2000 with 30 kept above in a room of 768; a room with no height left; a line of no height)" \
  $p1 {0 0 30 41 3 3}

if {!$GUI} {
  puts "skip: A-1024x600 A-1366x768 A-1920x1080 E-1024x600 E-1366x768 E-1920x1080 S-1024x600 S-1366x768 S-1920x1080 S2 F1 F2 F3 G-1024x600 G-1366x768 G-1920x1080 H-1024x600 H-1366x768 H-1920x1080 U1 the boxes on a screen (no display: no box comes up)"
  t_finish
}

set ::t_time 5000
proc t_key {k {state 0}} {
  lassign [winfo pointerxy .] X Y
  incr ::t_time 700
  event generate . <KeyPress> -keysym $k -state $state -rootx $X -rooty $Y -time $::t_time
  incr ::t_time 60
  event generate . <KeyRelease> -keysym $k -state $state -rootx $X -rooty $Y -time $::t_time
}
proc t_wait {ms} { set ::t_w 0 ; after $ms {set ::t_w 1} ; vwait ::t_w }
proc kbd_at {w} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 5000} {
    catch {focus -force $w} ; update
    if {[focus -displayof .] eq $w} { break }
    t_wait 150
  }
  return [focus -displayof .]
}
# the room: the product's own, or the row's
rename ::screen_room ::t_real_room
proc ::screen_room {win} { if {$::T_ROOM ne {}} { return $::T_ROOM } ; return [::t_real_room $win] }
set ::T_ROOM {}
proc room_now {} { if {$::T_ROOM ne {}} { return $::T_ROOM } ; return [::t_real_room .] }

proc box_w {} {
  if {[winfo exists .dialog] && [winfo ismapped .dialog] && [winfo exists .dialog.f1.b1]} { return .dialog }
  if {[winfo exists .alert] && [winfo ismapped .alert] && [winfo exists .alert.b1]} { return .alert }
  return {}
}
proc box_buttons {b} {
  set o {}
  foreach w [list $b.f1.b1 $b.f1.b2 $b.f1.b3 $b.b1 $b.b2] { if {[winfo exists $w]} { lappend o $w } }
  return $o
}
# the keyboard inside the box, waited for with a bound: the widget that had it at the end
proc box_kbd {b} {
  set t0 [clock milliseconds]
  while {[clock milliseconds] - $t0 < 3000} {
    set f [focus -displayof .]
    if {$f ne {} && [string match $b* $f]} { break }
    t_wait 100
  }
  return [focus -displayof .]
}
# What a row reads at a box: the scrolling field is there; the box's own area is inside the
# room; each button is on the screen, whole, its foot inside the room, and the window at its
# centre; the text scrolls (not all of it is in view); the field holds the label's text; the
# floor (`asks`: the size the box asks for now); the label is on the screen.
proc look {} {
  set b [box_w]
  lassign [room_now] x0 y0 x1 y1
  update
  set tall [winfo exists $b.tall.t]
  set inside [expr {[winfo rooty $b] >= $y0 && [winfo rooty $b] + [winfo height $b] <= $y1 ? 1 : 0}]
  set btns {}
  foreach w [box_buttons $b] {
    set fy [expr {[winfo rooty $w] + [winfo height $w]}]
    set cx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set cy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
    lappend btns [expr {[winfo ismapped $w] && [winfo height $w] >= [winfo reqheight $w] && $fy <= $y1 && [winfo containing $cx $cy] eq $w ? 1 : 0}]
  }
  set scrolls - ; set same -
  if {$tall} {
    set scrolls [expr {[lindex [$b.tall.t yview] 1] < 1.0 ? 1 : 0}]
    set same [expr {[$b.tall.t get 1.0 end-1c] eq [$b.l1 cget -text] ? 1 : 0}]
  }
  set floor [wm minsize $b]
  if {$floor eq [list [winfo reqwidth $b] [winfo reqheight $b]]} { set floor asks }
  if {$::SHOTS ne {} && $::T_ROOM eq {}} {
    catch {exec import -display $::env(DISPLAY) -window root [file join $::SHOTS "$::T_ROW-[winfo screenwidth .]x[winfo screenheight .].png"]}
  }
  return [list tall $tall inside $inside buttons $btns scrolls $scrolls text $same floor $floor label [winfo ismapped $b.l1]]
}
# the three ways to move the text: one notch of the wheel over it, Page Down where the box has
# the keyboard, the scrollbar to the end. {the wheel moved it, Page Down moved it, the
# scrollbar's command shows the text's end}
proc moves {} {
  set b [box_w] ; set t $b.tall.t
  if {![winfo exists $t]} { return {- - -} }
  set a [lindex [$t yview] 0]
  event generate $t <ButtonPress-5> -x 20 -y 20 ; event generate $t <ButtonRelease-5> -x 20 -y 20 ; update
  set wheel [expr {[lindex [$t yview] 0] > $a ? 1 : 0}]
  box_kbd $b
  set a [lindex [$t yview] 0]
  t_key Next ; update
  set next [expr {[lindex [$t yview] 0] > $a ? 1 : 0}]
  catch {uplevel #0 [concat [$b.tall.sb cget -command] moveto 1]} ; update
  set end [expr {[lindex [$t yview] 1] == 1.0 && [winfo ismapped $b.tall.sb] ? 1 : 0}]
  return [list $wheel $next $end]
}
# Every box that comes up runs the row's script once, 400 ms after it was first seen; a box
# still up 4 s after that is taken down by its last button and the row reads `clicked`.
set ::READ {} ; set ::T_AT {} ; set ::t_polling 0 ; set ::t_in 0
proc t_poll {t0} {
  if {!$::t_in} {
    set b [box_w]
    if {$b eq {}} {
      unset -nocomplain ::t_sight
    } else {
      set id [winfo id $b]
      if {![info exists ::t_sight] || $::t_boxid ne $id} {
        set ::t_boxid $id ; set ::t_sight [clock milliseconds] ; set ::t_done 0
      } elseif {!$::t_done && [clock milliseconds] - $::t_sight >= 400} {
        set ::t_done 1 ; set ::t_in 1
        if {[catch {uplevel #0 $::T_AT} e]} { lappend ::READ "RAISED: [string range $e 0 160]" }
        set ::t_in 0
        set ::t_sight [clock milliseconds]
      } elseif {$::t_done && [clock milliseconds] - $::t_sight > 4000} {
        lappend ::READ clicked
        set ::t_sight [clock milliseconds]
        catch {[lindex [box_buttons $b] end] invoke}
      }
    }
  }
  if {[clock milliseconds] - $t0 < 40000 && $::t_polling} { after 80 [list t_poll $t0] }
}
# a question asked with the script its box gets: {what was read at the box, the answer}
proc ask {at script} {
  set ::READ {} ; set ::T_AT $at ; set ::t_polling 1 ; set ::t_in 0
  unset -nocomplain ::t_sight
  after 80 [list t_poll [clock milliseconds]]
  if {[catch {uplevel #0 $script} r]} { set r "RAISED:[string range $r 0 160]" }
  set ::t_polling 0
  catch {update}
  return [list $::READ $r]
}
# THE ROAD OF A BOX TO THE SCREEN: every Configure and Map of a box is noted {what place size}
set ::EV {}
proc ev {what W x y w h} { if {$W eq {.alert} || $W eq {.dialog}} { lappend ::EV [list $what +$x+$y ${w}x$h] } }
bind Dialog <Map> {+ev Map %W - - - -}
bind Dialog <Configure> {+ev Cfg %W %x %y %w %h}
# the box's place and size once they have stood still (bounded): {wm geometry, rootx, rooty}
proc settled {b} {
  set g {}
  for {set k 0} {$k < 12} {incr k} {
    update ; set g0 [list [wm geometry $b] [winfo rootx $b] [winfo rooty $b]]
    t_wait 250 ; update
    set g [list [wm geometry $b] [winfo rootx $b] [winfo rooty $b]]
    if {$g eq $g0} { break }
  }
  return $g
}
# what the notes say: {how often it was put on the screen; its place and size when it was put
# there (the last Configure before the first Map); every other place and size it had after
# that, in order}; then where it stands
proc road {b} {
  set end [settled $b]
  set maps 0 ; set at {} ; set after {}
  foreach e $::EV {
    lassign $e what place size
    if {$what eq {Map}} { incr maps ; continue }
    if {!$maps} { set at [list $place $size] } elseif {[lindex $after end] ne [list $place $size] && [list $place $size] ne $at} { lappend after [list $place $size] }
  }
  return [list maps $maps at $at after $after ends $end]
}
# a tall box: {its field is there, it is inside the room, its buttons are whole, how often it
# was put on the screen, its size then (`as it ends` when that is the size it has now), how
# many other sizes it had afterwards, the side of the room it stands at: `left` (its left
# edge within 40 pixels of the room's), `right` (its right edge within 40 of the room's) or
# `between`}
proc tall_road {} {
  set b [box_w] ; set l [look] ; set rd [road $b]
  set at [lindex [dict get $rd at] 1]
  if {$at eq "[winfo width $b]x[winfo height $b]"} { set at {as it ends} }
  set other {}
  foreach e [dict get $rd after] { if {[lsearch -exact $other [lindex $e 1]] < 0 && [lindex $e 1] ne [lindex [dict get $rd at] 1]} { lappend other [lindex $e 1] } }
  lassign [room_now] x0 y0 x1 y1
  set side between
  if {[winfo rootx $b] - $x0 < 40} { set side left } elseif {$x1 - [winfo rootx $b] - [winfo width $b] < 40} { set side right }
  return [list [dict get $l tall] [dict get $l inside] [dict get $l buttons] [dict get $rd maps] $at [llength $other] $side]
}
proc ptr_to {X Y} { event generate . <Motion> -warp 1 -x [expr {$X - [winfo rootx .]}] -y [expr {$Y - [winfo rooty .]}] ; update }
set ::SHOTS {}
if {[info exists ::env(T_2269_SHOTS)] && [file isdirectory $::env(T_2269_SHOTS)]} { set ::SHOTS $::env(T_2269_SHOTS) }
set lines {}
for {set i 1} {$i <= 150} {incr i} { lappend lines "line $i of a question that is far too long for any screen" }
set LONG [join $lines \n]

if {[catch {

wm geometry . {}
update
set SW [winfo screenwidth .] ; set SH [winfo screenheight .]
puts "say: the screen ${SW}x${SH}"
# the pointer inside the smallest room, where the boxes are put up
event generate . <Motion> -warp 1 -x 120 -y 120 ; update
kbd_at .drw
set TALL {tall 1 inside 1 buttons {1 1} scrolls 1 text 1 floor asks label 0}

foreach {w h} {1024 600 1366 768 1920 1080} {
  set rm ${w}x${h}
  if {$w > $SW || $h > $SH} {
    puts "skip: A-$rm E-$rm S-$rm a room of $rm on a screen of ${SW}x${SH} (run the suite with AUDIT_SCREEN=${rm}x24)"
    continue
  }
  set ::T_ROOM {} ; if {$w != $SW || $h != $SH} { set ::T_ROOM [list 0 0 $w $h] }
  kbd_at .drw
  set ::T_ROW A-$rm
  set r [ask {set ::READ [concat [look] [list moves [moves]]] ; box_kbd [box_w] ; t_key Return} [list alert_ $LONG {} 0 1]]
  check "A-$rm A YES/NO QUESTION of alert_ whose text has 150 lines, in a room of $rm: the text is in a field that scrolls, the box's own area is inside the room, Yes and No are whole, inside the room and on top, not all of the text is in view, the field holds the question's text, the box cannot be dragged smaller than it asks now, the label is not shown; one notch of the wheel, Page Down and the scrollbar to its end move the text; Return answers Yes (read at the box; the answer)" \
    $r [list [concat $TALL [list moves {1 1 1}]] 1]
  set ::T_ROW E-$rm
  set r [ask {set ::READ [look] ; box_kbd [box_w] ; catch {focus [box_w].tall.t} ; update ; t_key Escape} [list alert_ $LONG {} 0 1]]
  check "E-$rm the same question in a room of $rm, the keyboard put into its text field (where a click into the text puts it), Escape: the answer is No (read at the box; the answer)" \
    $r [list $TALL 0]
  kbd_at .drw
  set ::T_ROW S-$rm
  set r [ask {set ::READ [concat [look] [list moves [moves]]] ; box_kbd [box_w] ; t_key Escape} [list ask_save $LONG]]
  check "S-$rm THE BOX `Ask Save` with a text of 150 lines, in a room of $rm: the text is in a field that scrolls, the box is inside the room, Yes, Cancel and No are whole, inside the room and on top, the field holds the box's text, its floor is the one it always had, the label is not shown; the wheel, Page Down and the scrollbar move the text; Escape answers Cancel (read at the box; the answer)" \
    $r [list {tall 1 inside 1 buttons {1 1 1} scrolls 1 text 1 floor {360 110} label 0 moves {1 1 1}} {}]
}
set ::T_ROOM {}

# ---- S2: the tall box `Ask Save` dragged short (its floor is the one it always had) ------
kbd_at .drw
set ::T_ROW S2
set r [ask {
  set b [box_w] ; update
  set h0 [winfo height $b.tall.t]
  wm geometry $b [winfo width $b]x260 ; update ; t_wait 300 ; update
  set l [look]
  set ::READ [list [dict get $l tall] [dict get $l buttons] [expr {[winfo height $b] <= 260 ? 1 : 0}] \
                   [expr {[winfo height $b.tall.t] < $h0 ? 1 : 0}] [dict get $l scrolls]]
  box_kbd $b ; t_key Escape
} [list ask_save $LONG]]
check "S2 THE TALL BOX `Ask Save` DRAGGED SHORT, to a height of 260 pixels, on the screen of the run: the field is still there, Yes, Cancel and No are whole and on top, the box is as short as it was dragged, the field is shorter than it was and still scrolls; Escape answers Cancel (read at the box: the field, the buttons, the box's height, the field's height, the text scrolls; the answer)" \
  $r [list {1 {1 1 1} 1 1 1} {}]

# ---- boxes that fit: as they were (controls) ------------------------------------------
kbd_at .drw
set ::T_ROW F1
set r [ask {set ::READ [look] ; box_kbd [box_w] ; t_key Return} [list alert_ {A short question?} {} 0 1]]
check "F1 A QUESTION THAT FITS the screen is as it was: no field, the label shown, the buttons whole, the floor is the size it asks for; Return answers Yes (read at the box; the answer)" \
  $r [list {tall 0 inside 1 buttons {1 1} scrolls - text - floor asks label 1} 1]
kbd_at .drw
set ::T_ROW F2
set r [ask {set ::READ [look] ; box_kbd [box_w] ; t_key n} [list ask_save {save file?}]]
check "F2 THE BOX `Ask Save` THAT FITS is as it was: no field, the label shown, three buttons whole, its floor; the key n answers No (read at the box; the answer)" \
  $r [list {tall 0 inside 1 buttons {1 1 1} scrolls - text - floor {360 110} label 1} no]
set ::T_ROW F3
set r [ask {set ::READ [concat [look] [list moves [moves]]] ; box_kbd [box_w] ; t_key Return} [list alert_ $LONG {}]]
check "F3 AN ALERT WITH `OK` ALONE and a text of 150 lines, on the screen of the run: the field, the box inside the screen, OK whole and on top, the text moves; Return closes it (read at the box; the answer)" \
  $r [list {tall 1 inside 1 buttons 1 scrolls 1 text 1 floor asks label 0 moves {1 1 1}} 1]

# ---- G: the ordinary boxes by the room's lower right corner: the road to the screen ----
# The scrolling rule taken out for the reference road, and put back. On a code that has no
# such rule (the code before issue 2269) nothing is taken out and nothing put back: rows G
# compare that code with itself, and the suite runs to its end, so that rows H and U1 are
# asked there (and are red there).
proc rule_out {} {
  if {![llength [info commands ::box_text_scrolls]]} { return 0 }
  rename ::box_text_scrolls ::t_real_bts ; proc ::box_text_scrolls {args} { return 0 }
  return 1
}
proc rule_back {} {
  if {![llength [info commands ::t_real_bts]]} { return 0 }
  rename ::box_text_scrolls {} ; rename ::t_real_bts ::box_text_scrolls
  return 1
}
# (the road without the scrolling rule is made by standing in for box_text_scrolls with a
# proc that does nothing, for one asking of each box: a box that fits was never its business)
set ORD [list \
  [list alert_ {The symbol was not found in the library path.} {}] Return \
  [list alert_ {The file on disk is newer. Reload it?} {} 0 1] Escape \
  [list ask_save] Escape \
  [list ask_save {Has been changed since opening. Save anyway?} 0] n]
foreach {w h} {1024 600 1366 768 1920 1080} {
  set rm ${w}x${h}
  if {$w > $SW || $h > $SH} {
    puts "skip: G-$rm H-$rm a room of $rm on a screen of ${SW}x${SH} (run the suite with AUDIT_SCREEN=${rm}x24)"
    continue
  }
  set ::T_ROOM {} ; if {$w != $SW || $h != $SH} { set ::T_ROOM [list 0 0 $w $h] }
  set ref {} ; set real {} ; set nref 0
  foreach how {ref real} {
    if {$how eq {ref}} { rule_out }
    foreach {call key} $ORD {
      kbd_at .drw ; ptr_to [expr {$w - 25}] [expr {$h - 25}]
      set ::EV {}
      set r [ask "set ::READ \[road \[box_w\]\] ; box_kbd \[box_w\] ; t_key $key" $call]
      lappend $how [lindex $r 0]
      if {$how eq {ref} && [dict exists [lindex $r 0] maps] && [dict get [lindex $r 0] maps] == 1 && [dict get [lindex $r 0] at] ne {}} { incr nref }
    }
    if {$how eq {ref}} { rule_back }
  }
  puts "say: G-$rm the roads without the rule: $ref"
  check "G-$rm THE FOUR ORDINARY BOXES (an alert with OK, a Yes/No question, `Ask Save`, `Ask Save` with two buttons) asked with the pointer 25 pixels from the lower right corner of a room of $rm: each is put on the screen once, at the same place and size, moves afterwards the same way and ends at the same pixel as with the scrolling rule taken out (the boxes whose road without the rule has one Map and a place; then per box: how often it was put on the screen, its place and size then, the places and sizes after, where it stands)" \
    [list $nref $real] [list 4 $ref]

  # ---- H: tall boxes by the corners: on the screen once, at the size they end with ----
  set tall {}
  foreach {call key X Y} [list \
      [list alert_ $LONG {} 0 1] Escape [expr {$w - 25}] [expr {$h - 25}] \
      [list ask_save $LONG] Escape [expr {$w - 25}] [expr {$h - 25}] \
      [list alert_ $LONG {} 0 1] Escape 5 5] {
    kbd_at .drw ; ptr_to $X $Y
    set ::EV {}
    set r [ask "set ::READ \[tall_road\] ; box_kbd \[box_w\] ; t_key $key" $call]
    lappend tall [lindex $r 0]
  }
  check "H-$rm TALL BOXES BY THE CORNERS of a room of $rm (a question of 150 lines and `Ask Save` with 150 lines, the pointer 25 pixels from the lower right corner; the question again, the pointer in the upper left corner): each has its field, is inside the room with its buttons whole, is put on the screen ONCE and at the size it ends with, has no other size afterwards, and stands at the side of the room where the pointer is (per box: the field, inside, the buttons, how often it was put on the screen, its size then, how many other sizes after, the side it stands at)" \
    $tall [list {1 1 {1 1} 1 {as it ends} 0 right} {1 1 {1 1 1} 1 {as it ends} 0 right} {1 1 {1 1} 1 {as it ends} 0 left}]
}
set ::T_ROOM {}
ptr_to 120 120

# ---- U1: the keys in the tall box, the keyboard in its text field and on its scrollbar ----
kbd_at .drw
set ::T_ROW U1
set r [ask {
  set b [box_w] ; set t $b.tall.t ; box_kbd $b
  focus $t ; update
  set a [lindex [$t yview] 0]
  t_key Down ; update ; set d1 [lindex [$t yview] 0]
  $t yview moveto $a ; $t yview scroll 1 units ; update ; set one [lindex [$t yview] 0]
  t_key Up ; update ; set u1 [lindex [$t yview] 0]
  focus $b.tall.sb ; update
  $t yview moveto $a ; update
  t_key Down ; update ; set d2 [lindex [$t yview] 0]
  set ::READ [list [expr {$one > $a}] [expr {$d1 == $one}] [expr {$u1 == $a}] [expr {$d2 == $one}] [focus -displayof .]]
  t_key Escape
} [list alert_ $LONG {} 0 1]]
check "U1 THE KEYS IN THE TALL QUESTION: with the keyboard in its text field (where a click into the text puts it) Down moves the text one line and Up moves it back; with the keyboard on its scrollbar one press of Down moves the text ONE line; Escape there answers No (one line is a move; Down in the field is one line; Up is back; Down on the scrollbar is one line; the widget with the keyboard; the answer)" \
  $r [list {1 1 1 1 .alert.tall.sb} 0]

} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }
catch { destroy .alert }
catch { destroy .dialog }
catch { xschem set_modify 0 }
t_finish
