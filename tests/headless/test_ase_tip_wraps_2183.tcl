## Issue 2183 -- a tip of the ASE-L window that is wider than the screen wraps to the
## screen's width.
##
## The sentence of a Saves row that will hold nothing (issue 2129) stands in the row's
## `Save Options` cell and is read whole in the cell's tip. The tip was one line some
## 2500 pixels wide: its end, with the second cure in it, was off the screen at
## 1920x1080 and at 1366x768. The text of a tip is now given to the balloon with line
## ends put in at blanks, so that no line is wider than the screen; a tip that fits is
## given as it is (doc/claude/issues/2183-*.md; the card
## `the-tip-over-the-save-options-cell-is-one-line-wider-than-the-screen`, `repair`).
##
## Run:  tests/headless/run_suites.sh [--nogui] test_ase_tip_wraps_2183
##       (AUDIT_SCREEN=1366x768x24 in front for the smaller screen)
##
##   J2183-G1  with no window to ask for the screen's width the text is answered as it
##             is, and showing a tip on a window that is not there raises nothing (both arms)
##   J2183-W1  a tip that fits is answered as it is: one line, several lines, none
##   J2183-W2  the long sentence: every line fits the screen, and the lines put together
##             with blanks are the sentence, nothing lost and nothing added
##   J2183-W3  a path wider than the screen with no blank in it is cut where the room
##             ends: every line fits, and the lines put together are the path
##   J2183-W5  (the repair pass) a line of words parted by tabs, wider than the screen: the
##             wrapped lines hold no tab and a label draws them inside the screen
##   J2183-W6  (the last pass) a tabbed line of 20 words that the font measures as fitting:
##             its tabs are blanks too, and it is drawn inside the screen
##   J2183-W4  what the balloon is handed: the wrapped text for a table's cell (near the
##             pointer), for a label (under the label) and for the Results dialogs' path
##             tip; a short tip as it is
##   J2183-U1  the pointer over the `Save Options` cell of such a row: the tip that comes
##             up is whole inside the screen, of more than one line, clear of the
##             pointer, and reads the whole sentence
##   J2183-U2  (a guard) a short tip looks as it did: one line, the size of its text, at
##             its place beside the pointer
## RED FIRST on the code before the repair (this suite with a copy of that source folder
## as XSCHEM_SHAREDIR): G1 W1 W2 W3 (no such proc), W4 (the balloon was handed one
## line), U1 (the tip wider than the screen). U2 is a guard, green before and after.
## The rows W* and U* need a display; U* a pointer that can be put over the table.

source [file join [file dirname [info script]] scratch.tcl]
set suite_tag tipwrap2183
source [file join [file dirname [info script]] session_boxes_fixture_2130.tcl]

set BUS {i(@m.x1[1].m1[id])}
proc row {ex {save 0} {plot 0}} { return [dict create name {} expr $ex plot $plot save $save] }

if {[catch {
sb_setup
set LONG [t_ans ase::bus_save_why [list $BUS] cell]
puts "say: the sentence of the cell is [string length $LONG] characters long"

check "J2183-G1 with no window to ask for the screen's width (a window that is not there, a session\
 with no display) the tip's text is answered as it is, and a tip shown on a window that is\
 not there raises nothing (the text as it is; the showing raised)" \
  [list [expr {[t_ans ase::ui::tip_wrapped .nosuchwindow $LONG] eq $LONG}] \
        [string match RAISED* [t_ans ase::ui::tip_show .nosuchwindow $LONG]]] {1 0}

if {!$HAVEX} {
  puts "skip: J2183-W1 J2183-W2 J2183-W3 J2183-W4 J2183-W5 J2183-W6 J2183-U1 J2183-U2 the tip's lines measured in the balloon's font, and the tip on the screen (no DISPLAY)"
} else {
sb_window
## the widest line of a text, in the balloon's font
proc t_widest {txt} {
  set m 0
  foreach l [split $txt \n] { set w [font measure fixed $l] ; if {$w > $m} { set m $w } }
  return $m
}
set one [font measure fixed $LONG]
puts "say: the screen is $SW wide; the sentence on one line is $one pixels in the balloon's font"

set few "a tip of\nthree lines\nthat fit"
check "J2183-W1 a tip that fits the screen is answered as it is: one short line, three short\
 lines, an empty text" \
  [list [t_ans ase::ui::tip_wrapped $gtop {a short tip}] [expr {[t_ans ase::ui::tip_wrapped $gtop $few] eq $few}] [t_ans ase::ui::tip_wrapped $gtop {}]] \
  {{a short tip} 1 {}}

set wr [t_ans ase::ui::tip_wrapped $gtop $LONG]
puts "say: wrapped into [llength [split $wr \n]] lines, the widest [t_widest $wr] pixels"
check "J2183-W2 the sentence of a Saves row that will hold nothing, wider than the screen on one\
 line: it is answered in more than one line, every line fits the screen with the balloon's\
 border, and the lines put together with blanks are the sentence (wider than the screen on\
 one line; more than one line; the widest line fits; the same words)" \
  [list [expr {$one > $SW}] [expr {[llength [split $wr \n]] > 1}] [expr {[t_widest $wr] <= $SW - 16}] \
        [expr {[string map [list \n { }] $wr] eq $LONG}]] {1 1 1 1}

set PATHLONG /[string repeat averylongfoldername/ 60]result
set wp [t_ans ase::ui::tip_wrapped $gtop $PATHLONG]
check "J2183-W3 a path with no blank in it, wider than the screen: it is cut where the room ends:\
 every line fits the screen, and the lines put together are the path, nothing lost and\
 nothing added (wider than the screen on one line; more than one line; the widest line\
 fits; the same characters)" \
  [list [expr {[font measure fixed $PATHLONG] > $SW}] [expr {[llength [split $wp \n]] > 1}] [expr {[t_widest $wp] <= $SW - 16}] \
        [expr {[string map [list \n {}] $wp] eq $PATHLONG}]] {1 1 1 1}

## (the repair pass, the second reading's F6) a line of words parted by tabs
set TABBED {}
for {set i 0} {$i < 400} {incr i} { lappend TABBED word$i }
set TABLINE [join $TABBED \t]
set wt [t_ans ase::ui::tip_wrapped $gtop $TABLINE]
catch {destroy $gtop.t2183tab}
label $gtop.t2183tab -font fixed -justify left -text $wt
set drawn [winfo reqwidth $gtop.t2183tab]
destroy $gtop.t2183tab
puts "say: the tabbed line wrapped into [llength [split $wt \n]] lines; a label draws them $drawn pixels wide"
check "J2183-W5 a line of 400 words parted by tabs, wider than the screen: the wrapped lines\
 hold no tab (a tab is drawn wider than the font measures it), a label draws them no wider than\
 the screen, and the words are the same in the same order (no tab left; drawn inside the\
 screen; more than one line; the same words)" \
  [list [expr {[string first \t $wt] < 0}] [expr {$drawn <= $SW}] [expr {[llength [split $wt \n]] > 1}] \
        [expr {[split [string map [list \n { }] $wt] { }] eq $TABBED}]] {1 1 1 1}

## (the last pass, L3) a tabbed line that the font measures as fitting
set TAB20 {}
for {set i 0} {$i < 20} {incr i} { lappend TAB20 w$i }
set w20 [t_ans ase::ui::tip_wrapped $gtop [join $TAB20 \t]]
catch {destroy $gtop.t2183tab}
label $gtop.t2183tab -font fixed -justify left -text $w20
set drawn [winfo reqwidth $gtop.t2183tab]
destroy $gtop.t2183tab
puts "say: the line of 20 tabbed words: [llength [split $w20 \n]] line(s); a label draws it $drawn pixels wide on a screen of $SW"
check "J2183-W6 a line of 20 words parted by tabs, which the font measures as fitting: its tabs\
 are blanks before it is measured (a label drew it wider than a screen of 1366 pixels), it is\
 drawn inside the screen, and the words are the same in the same order (no tab left; drawn\
 inside the screen; the same words)" \
  [list [expr {[string first \t $w20] < 0}] [expr {$drawn <= $SW}] \
        [expr {[split [string map [list \n { }] $w20] { }] eq $TAB20}]] {1 1 1}

## what the balloon is handed (a stand-in for the balloon, which is put back after)
set st [ase::session_state $gkey]
dict set st outputs [list [row v(in) 0] [row $BUS 1]]
ase::session_update $gkey $st ; ase::ui::populate $gkey ; update
ase::ui::outputs_tab $gkey saves ; update
set tv $gtop.body.saves.tv
set ::t_bal {}
rename ::balloon_show ::t_balloon_real
proc ::balloon_show {w arg pos} { lappend ::t_bal [list $arg $pos] ; return }
ase::ui::tip_show $tv $LONG
ase::ui::tip_show $gtop.status.stat $LONG
ase::ui::tip_show $tv {a short tip}
ase::ui::rsel_tip_show $tv $PATHLONG
rename ::balloon_show {}
rename ::t_balloon_real ::balloon_show
set w4 {}
foreach b $::t_bal { lappend w4 [list [expr {[t_widest [lindex $b 0]] <= $SW - 16}] [lindex $b 1]] }
check "J2183-W4 what the balloon is handed: for a cell of a table the sentence in lines that fit\
 the screen, beside the pointer; for a label of the status bar the same, under the label; a\
 short tip as it is; the Results dialogs' path tip in lines that fit (for each: its lines\
 fit the screen, the place asked; then the texts are the wrapped ones and the short one)" \
  [list $w4 [expr {[lindex $::t_bal 0 0] eq $wr}] [expr {[lindex $::t_bal 1 0] eq $wr}] [lindex $::t_bal 2 0] [expr {[lindex $::t_bal 3 0] eq $wp}]] \
  {{{1 0} {1 1} {1 0} {1 0}} 1 1 {a short tip} 1}

## ── U: the tip on the screen ──────────────────────────────────────────────────────
wm geometry $gtop +40+60 ; raise $gtop ; update
t_settled $gtop
set b [$tv bbox 1 saveopts]
set onit 0
if {[llength $b] == 4} {
  lassign $b cx cy cw ch
  set x [expr {$cx + $cw / 2}] ; set y [expr {$cy + $ch / 2}]
  set rx [expr {[winfo rootx $tv] + $x}] ; set ry [expr {[winfo rooty $tv] + $y}]
  set onit [expr {[t_point $rx $ry] && [winfo containing $rx $ry] eq $tv}]
}
if {!$onit} {
  puts "skip: J2183-U1 J2183-U2 the pointer could not be put over the Save Options cell on this display (the cell's box {$b})"
} else {
  ## the balloon of the table `tv`: {whole inside the screen; its lines; clear of the
  ## pointer; its text with the line ends taken out as blanks}
  proc t_balloon {tv} {
    global SW SH
    set bl $tv.balloon
    if {![t_until [list winfo exists $bl.txt] 6000]} { return no-tip }
    update
    t_until [list winfo ismapped $bl] 3000
    set bx0 [winfo rootx $bl] ; set by0 [winfo rooty $bl]
    set bw [winfo width $bl] ; set bh [winfo height $bl]
    lassign [winfo pointerxy $tv] px py
    set txt [$bl.txt cget -text]
    puts "say: the tip at ${bw}x${bh}+$bx0+$by0 on a screen ${SW}x$SH, the pointer at $px,$py, [llength [split $txt \n]] line(s), asking for [winfo reqwidth $bl.txt] pixels across"
    return [list [expr {$bx0 >= 0 && $by0 >= 0 && $bx0 + $bw <= $SW && $by0 + $bh <= $SH && [winfo reqwidth $bl.txt] <= $SW}] \
                 [llength [split $txt \n]] \
                 [expr {!($px >= $bx0 && $px < $bx0 + $bw && $py >= $by0 && $py < $by0 + $bh)}] \
                 [string map [list \n { }] $txt]]
  }
  ase::ui::tip_cancel $tv
  set owed [ase::ui::tip_motion $tv $x $y]
  set u1 [t_balloon $tv]
  ase::ui::tip_cancel $tv ; update
  check "J2183-U1 the pointer held over the Save Options cell of a Saves row that will hold nothing:\
 the tip that comes up is whole inside the screen, of more than one line, clear of the\
 pointer, and reads the whole sentence (the tip owed is the sentence; inside the screen;\
 more than one line; clear of the pointer; the same words)" \
    [list [expr {$owed eq $LONG}] [lindex $u1 0] [expr {[lindex $u1 1] > 1}] [lindex $u1 2] [expr {[lindex $u1 3] eq $LONG}]] \
    {1 1 1 1 1}

  ## a short tip, as the same door shows it, against a label made as the balloon makes its own
  label .t_ref -justify left -takefocus 0 -fg black -background lightyellow -font fixed -text {a short tip}
  set ref [list [winfo reqwidth .t_ref] [winfo reqheight .t_ref]]
  destroy .t_ref
  ase::ui::tip_show $tv {a short tip}
  set u2 no-tip
  if {[t_until [list winfo exists $tv.balloon.txt] 6000]} {
    update
    lassign [winfo pointerxy $tv] px py
    set u2 [list [$tv.balloon.txt cget -text] [expr {[list [winfo reqwidth $tv.balloon.txt] [winfo reqheight $tv.balloon.txt]] eq $ref}] \
              [expr {[winfo rootx $tv.balloon] == $px + 20}] [expr {[winfo rooty $tv.balloon] == $py}]]
  }
  ase::ui::tip_cancel $tv ; update
  check "J2183-U2 (a guard) a short tip looks as it did: one line with its text, the size a label of\
 that text has, 20 pixels to the right of the pointer and level with it (the text; the size\
 of its text; across; down)" $u2 {{a short tip} 1 1 1}
}
}
catch {ase::ui::close $gkey}

} err]} {
  puts "FAIL: the suite raised -> $err : FAIL"
  puts $::errorInfo
  incr fail
}
t_finish
